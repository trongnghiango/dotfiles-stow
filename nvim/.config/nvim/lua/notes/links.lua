--- notes.links: parse, jump to, and insert wikilinks / markdown links.
---
--- Parsing works on the cursor line only, which keeps it O(line) and means it
--- cannot be confused by unrelated links elsewhere in the file.
local vault = require("notes.vault")
local slug = require("notes.slug")
local index = require("notes.index")
local frontmatter = require("notes.frontmatter")

local M = {}

---@class notes.Link
---@field start integer 1-based byte column of the opening bracket
---@field stop integer 1-based byte column of the closing bracket
---@field kind "wiki"|"markdown"
---@field target string
---@field label string

--- All links on a line, in order.
---@param line string
---@return notes.Link[]
function M.parse(line)
  local found = {}

  for s, inner, e in line:gmatch("()%[%[(.-)%]%]()") do
    local target, label = inner:match("^(.-)|(.*)$")
    found[#found + 1] = {
      start = s,
      stop = e - 1,
      kind = "wiki",
      target = target or inner,
      label = label or (target or inner),
    }
  end

  for s, label, target, e in line:gmatch("()%[([^%]]*)%]%((.-)%)()") do
    found[#found + 1] = {
      start = s,
      stop = e - 1,
      kind = "markdown",
      target = target,
      label = label,
    }
  end

  table.sort(found, function(a, b)
    return a.start < b.start
  end)
  return found
end

--- Link under a 1-based byte column.
---@param line string
---@param col integer
---@return notes.Link?
function M.under_cursor(line, col)
  for _, link in ipairs(M.parse(line)) do
    if col >= link.start and col <= link.stop then
      return link
    end
  end
end

--- Create a note in the inbox and return it.
---@param title string
---@return notes.Note?
function M.create_inbox_note(title)
  local ts = slug.timestamp()
  local full_id = ts .. "-" .. slug.make(title)
  local abs = vault.resolve(vault.opts.inbox_dir .. "/" .. full_id .. ".md")

  if vim.fn.filereadable(abs) == 1 then
    vim.notify("Note already exists: " .. full_id, vim.log.levels.WARN)
    return nil
  end

  local header = frontmatter.render({
    id = full_id,
    aliases = { title },
    fields = {
      date = os.date("%Y-%m-%d"),
      summary = '""',
      keywords = {},
      status = '"raw"',
      type = "inbox-note",
    },
  })

  local lines = vim.list_extend(header, {
    "",
    "# " .. title,
    "",
    "## 🤖 AI Summary",
    "> ",
    "",
    "## 📝 Notes",
    "- ",
  })

  if not frontmatter.write(abs, lines) then
    vim.notify("Could not write " .. abs, vim.log.levels.ERROR)
    return nil
  end

  index.invalidate()
  return { abs = abs, rel = vault.relative(abs) or "", filename = full_id, title = title }
end

--- Insert text at the cursor without clobbering the user's undo history more
--- than necessary, and leave the cursor after it.
---@param text string
function M.insert_at_cursor(text)
  vim.api.nvim_put({ text }, "c", true, true)
end

--- Open the note a link points at, creating it when it does not exist yet.
---@param target string
---@return boolean handled
function M.follow(target)
  local clean = target:gsub("%%20", " "):gsub("%s+$", "")
  local name = clean:gsub("%.md$", "")
  if name == "" then
    return false
  end

  local note = index.find(name)
  if note and vim.fn.filereadable(note.abs) == 1 then
    vim.cmd.edit(vim.fn.fnameescape(note.abs))
    return true
  end

  local direct = vault.resolve(clean)
  if vim.fn.filereadable(direct) == 1 then
    vim.cmd.edit(vim.fn.fnameescape(direct))
    return true
  end

  -- Nothing on disk: create it in the inbox so the link is never dangling.
  local created = M.create_inbox_note(name)
  if not created then
    return false
  end
  vim.cmd.edit(vim.fn.fnameescape(created.abs))
  pcall(vim.api.nvim_win_set_cursor, 0, { 15, 2 })
  vim.cmd.startinsert()
  return true
end

--- Jump to the link under the cursor, or pass <CR> through when there is none.
function M.follow_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local link = M.under_cursor(line, col)

  if link and M.follow(link.target) then
    return
  end
  local key = vim.api.nvim_replace_termcodes("<CR>", true, false, true)
  vim.api.nvim_feedkeys(key, "n", false)
end

return M
