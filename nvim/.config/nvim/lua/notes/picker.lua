--- notes.picker: choose an existing note or a new link target, then insert it.
---
--- Uses vim.ui.select / vim.ui.input so it works with the built-in prompt or
--- any picker that overrides them (snacks, fzf-lua, telescope).
local index = require("notes.index")
local links = require("notes.links")

local M = {}

local FORMATS = {
  { key = "wiki", label = "Wikilink  →  [[file|title]]" },
  { key = "markdown", label = "Markdown  →  [title](path)" },
}

---@param note notes.Note
---@param kind string
---@param title string
---@return string
local function render(note, kind, title)
  if kind == "wiki" then
    return string.format("[[%s|%s]]", note.filename, title)
  end
  return string.format("[%s](%s)", title, (note.rel:gsub(" ", "%%20")))
end

--- Insert a link to an existing note.
function M.insert_link()
  local notes = index.notes()
  if #notes == 0 then
    vim.notify("Vault is empty: " .. require("notes.vault").root(), vim.log.levels.WARN)
    return
  end

  vim.ui.select(notes, {
    prompt = "🔗 Chọn note:",
    format_item = function(note)
      return string.format("%-40s │ %s", note.title, note.rel)
    end,
  }, function(note)
    if not note then
      return
    end
    vim.ui.select(FORMATS, {
      prompt = "Định dạng link:",
      format_item = function(f)
        return f.label
      end,
    }, function(chosen)
      if not chosen then
        return
      end
      vim.ui.input({ prompt = "Tiêu đề hiển thị: ", default = note.title }, function(title)
        if not title or title == "" then
          return
        end
        links.insert_at_cursor(render(note, chosen.key, title))
        vim.cmd.startinsert()
      end)
    end)
  end)
end

--- Create a new inbox note and insert a link to it at the cursor.
function M.create_and_link()
  vim.ui.input({ prompt = "Tiêu đề ghi chú mới: " }, function(title)
    if not title or title == "" then
      return
    end

    local note = links.create_inbox_note(title)
    if not note then
      return
    end

    local line = vim.api.nvim_get_current_line()
    local needs_space = line:match("%S%s*$") ~= nil
    local text = string.format("[[%s|%s]]", note.filename, title)
    links.insert_at_cursor((needs_space and " " or "") .. text)
    vim.cmd.startinsert()
  end)
end

return M
