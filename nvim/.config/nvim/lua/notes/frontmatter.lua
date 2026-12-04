--- notes.frontmatter: YAML front matter for the note templates.
---
--- Only the shapes this vault actually uses are produced -- no YAML parser.
--- Reading aliases happens in notes.index through rg, not here.
local M = {}

---@class notes.Frontmatter
---@field id string
---@field aliases string[]
---@field fields table<string, string|string[]>

---@param fields notes.Frontmatter
---@return string[]
function M.render(fields)
  local lines = { "---" }
  if fields.id then
    lines[#lines + 1] = "id: " .. fields.id
  end
  if fields.aliases and #fields.aliases > 0 then
    lines[#lines + 1] = "aliases:"
    for _, alias in ipairs(fields.aliases) do
      lines[#lines + 1] = "  - " .. alias
    end
  end
  local ordered = vim.tbl_keys(fields.fields or {})
  table.sort(ordered)
  for _, key in ipairs(ordered) do
    local value = fields.fields[key]
    if type(value) == "table" then
      if #value == 0 then
        lines[#lines + 1] = key .. ": []"
      else
        lines[#lines + 1] = key .. ":"
        for _, item in ipairs(value) do
          lines[#lines + 1] = "  - " .. item
        end
      end
    else
      lines[#lines + 1] = key .. ": " .. value
    end
  end
  lines[#lines + 1] = "---"
  return lines
end

--- Write a note, creating parent directories first.
---@param abs string
---@param lines string[]
---@return boolean ok
function M.write(abs, lines)
  local dir = vim.fn.fnamemodify(abs, ":h")
  if vim.fn.isdirectory(dir) == 0 then
    vim.fn.mkdir(dir, "p")
  end
  return (vim.fn.writefile(lines, abs) == 0)
end

return M
