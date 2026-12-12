--- notes.index: one cached scan of the vault, shared by every feature.
---
--- A naive implementation opens every note with io.open to read its aliases.
--- At ~600 notes that is fine, but it repeats on every picker open and every
--- link jump. Here the whole vault is scanned once with a single rg call that
--- also extracts the first alias, and the result is cached on disk so a fresh
--- Neovim does not rescan either.
local vault = require("notes.vault")

local M = {}

---@class notes.Note
---@field rel string      vault-relative path, e.g. "0-Inbox/1748-foo.md"
---@field abs string      absolute path
---@field filename string basename without .md
---@field title string    first alias when present, else the basename
---@field slug string     slug form of filename and title, used for link lookup

local cache = {
  ---@type notes.Note[]
  notes = {},
  ---@type table<string, notes.Note>
  by_key = {},
  scanned_at = 0,
  ttl = 300,
  ---@type table<string, true>
  dirty = {},
  persist_path = vim.fn.stdpath("cache") .. "/notes-index.json",
}

local function load_persisted(root)
  local ok, raw = pcall(vim.fn.readfile, cache.persist_path)
  if not ok or not raw or #raw == 0 then
    return nil
  end
  local ok2, data = pcall(vim.json.decode, table.concat(raw, "\n"))
  if not ok2 or type(data) ~= "table" then
    return nil
  end
  if data.root ~= root or type(data.notes) ~= "table" then
    return nil
  end
  return data.notes
end

local function persist(root, notes)
  local dir = vim.fn.fnamemodify(cache.persist_path, ":h")
  if vim.fn.isdirectory(dir) == 0 then
    vim.fn.mkdir(dir, "p")
  end
  pcall(vim.fn.writefile, {
    vim.json.encode({ root = root, notes = notes, scanned_at = os.time() }),
  }, cache.persist_path)
end

--- Read the first alias of each note in one pass.
--- rg prints "path:line" pairs; a note without an alias simply never matches.
---@param root string
---@return table<string, string> abs path -> alias
local function scan_aliases(root)
  local found = {}
  local cmd = {
    "rg",
    "--no-heading",
    "--with-filename",
    "--null",
    "--no-messages",
    "--multiline",
    "--max-count=1",
    "-U",
    "-e",
    "^aliases:\\s*\\n\\s*-\\s*(.+)$",
    "-e",
    "^aliases:\\s*\\[\\s*(.+?)\\s*\\]",
    "-g",
    "*.md",
    "-g",
    "!.obsidian/**",
    "-g",
    "!.git/**",
    root,
  }

  local ok, stdout = pcall(function()
    local out = vim.system(cmd, { text = true }):wait().stdout
    return out or ""
  end)
  if not ok or stdout == "" then
    return found
  end

  for entry in stdout:gmatch("[^\n]+") do
    local path, alias = entry:match("^(.-)%z(.+)$")
    if not path then
      path, alias = entry:match("^(.-):(.+)$")
    end
    if path and alias and found[path] == nil then
      found[path] = vim.trim(alias):gsub("^['\"]", ""):gsub("['\"]$", "")
    end
  end
  return found
end

--- List every markdown file in the vault.
---@param root string
---@return string[]
local function list_notes(root)
  local files = {}
  local ok, stdout = pcall(function()
    return vim
      .system({
        "fd",
        "-e",
        "md",
        ".",
        "--exclude",
        ".git",
        "--exclude",
        ".obsidian",
        root,
      }, { text = true })
      :wait().stdout
  end)
  if ok and stdout then
    -- table.concat-free split: one pass, no intermediate per-line tables.
    for line in stdout:gmatch("([^\n]+)") do
      files[#files + 1] = line
    end
  end
  if #files > 0 then
    return files
  end

  -- fd is required by the setup check, but fall back so the plugin degrades
  -- to "no notes" instead of erroring on a fresh machine.
  for rel in
    io.popen(
      string.format("find '%s' -name '*.md' -not -path '*/.git/*' -not -path '*/.obsidian/*'", root)
    ):lines()
  do
    files[#files + 1] = rel
  end
  return files
end

local function build(root, note_list, aliases)
  local notes, by_key = {}, {}
  -- Hoisted: a require inside the loop is 1200 lookups on a 600-note vault.
  local slugify = require("notes.slug").key
  local root_len = #root + 2

  for _, abs in ipairs(note_list) do
    local rel = abs:sub(root_len)
    if rel ~= "" then
      local slash = abs:find("/[^/]*$") or 0
      local filename = abs:sub(slash + 1, -4)
      local title = aliases[abs] or filename
      local note = {
        rel = rel,
        abs = abs,
        filename = filename,
        title = title,
        slug = slugify(filename),
        title_slug = slugify(title),
      }
      notes[#notes + 1] = note
      by_key[note.slug] = by_key[note.slug] or note
      if note.title_slug ~= "" then
        by_key[note.title_slug] = by_key[note.title_slug] or note
      end
    end
  end
  table.sort(notes, function(a, b)
    return a.rel < b.rel
  end)
  return notes, by_key
end

---@param force? boolean
---@return notes.Note[]
function M.notes(force)
  local root = vault.root()
  local fresh = not force
    and cache.scanned_at > 0
    and (os.time() - cache.scanned_at) < cache.ttl
  if fresh and next(cache.dirty) == nil then
    return cache.notes
  end

  local note_list = list_notes(root)
  local aliases = scan_aliases(root)
  local notes, by_key = build(root, note_list, aliases)

  cache.notes = notes
  cache.by_key = by_key
  cache.scanned_at = os.time()
  cache.dirty = {}
  persist(root, notes)
  return notes
end

--- Resolve a wikilink target to a note. Tries the exact filename, then slug.
---@param target string
---@return notes.Note?
function M.find(target)
  if not target or target == "" then
    return nil
  end
  local notes = M.notes()
  local name = target:gsub("%.md$", "")
  local direct = vim.fs.joinpath(vault.root(), name .. ".md")
  if vim.fn.filereadable(direct) == 1 then
    for _, note in ipairs(notes) do
      if note.abs == direct then
        return note
      end
    end
  end

  local key = require("notes.slug").key(name)
  return cache.by_key[key]
end

--- Mark the index stale; called after creating a note.
function M.invalidate()
  cache.scanned_at = 0
end

--- Warm the cache after startup without blocking the UI.
---
--- The persisted copy is a fallback only: it lets a link jump work immediately
--- after a restart, and the first real scan replaces it. A scan of this vault
--- takes ~10 ms, so there is no reason to trust stale data for long.
function M.defer_warm()
  if cache.scanned_at > 0 then
    return
  end

  local persisted = load_persisted(vault.root())
  if persisted then
    cache.notes = persisted
    cache.scanned_at = os.time()
    cache.dirty = { persisted = true }
  end

  vim.defer_fn(function()
    if vault.exists() then
      M.notes(true)
    end
  end, 2000)
end

return M
