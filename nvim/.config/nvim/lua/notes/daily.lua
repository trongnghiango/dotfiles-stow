--- notes.daily: the :Daily journal note.
---
--- Filenames encode the date ("YYYY-MM-DD-Weekday.md") under a per-month
--- directory, so everything here is derived from the date rather than stored.
local vault = require("notes.vault")
local frontmatter = require("notes.frontmatter")
local slug = require("notes.slug")

local M = {}

---@param t integer epoch seconds
---@return string vault-relative path
function M.path_for(t)
  local dir = string.format(
    "%s/%s/%s",
    vault.opts.daily_dir,
    os.date("%Y", t),
    os.date("%m", t)
  )
  return string.format("%s/%s.md", dir, os.date("%Y-%m-%d-%A", t))
end

---@param t integer
---@return string markdown link to that day
local function link_to(t)
  return string.format("[%s](%s)", os.date("%Y-%m-%d", t), M.path_for(t))
end

---@param t integer
---@return string[] lines
function M.template(t)
  local date_label = os.date("%Y-%m-%d-%A", t)
  local header = frontmatter.render({
    id = slug.timestamp() .. "-" .. date_label,
    aliases = { date_label },
    fields = {
      date = os.date("%Y-%m-%d", t),
      tags = { "daily" },
    },
  })

  local body = {
    "",
    "# " .. os.date("%A, %d %B %Y", t),
    "",
    "<< " .. link_to(t - 86400) .. " | " .. link_to(t + 86400) .. " >>",
    "",
    "## 📝 Notes",
    "- ",
    "",
    "## ✅ Tasks",
    "- [ ] ",
  }

  return vim.list_extend(header, body)
end

--- Open (or create) today's journal note.
function M.open_today()
  if not vault.exists() then
    vim.notify("Vault not found: " .. vault.root(), vim.log.levels.ERROR)
    return
  end

  local abs = vault.resolve(M.path_for(os.time()))
  if vim.fn.filereadable(abs) == 0 then
    frontmatter.write(abs, M.template(os.time()))
    require("notes.index").invalidate()
  end
  vim.cmd.edit(vim.fn.fnameescape(abs))
end

--- Fill an empty journal file that was just opened with `:e`.
---@param buf integer
function M.fill_if_empty(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  if #lines > 1 or (lines[1] and lines[1] ~= "") then
    return
  end

  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t:r")
  local y, m, d = name:match("^(%d+)-(%d+)-(%d+)$")
  if not y then
    return
  end

  local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d) })
  if not t then
    return
  end

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, M.template(t))
  vim.cmd("normal! G$")
end

return M
