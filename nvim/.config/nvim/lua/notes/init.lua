--- notes: personal zettelkasten integration (daily notes, inbox, wikilinks).
---
--- Replaces the two after/plugin files that used to hold this logic. It loads
--- on markdown buffers and on its own commands, so a Neovim session that never
--- touches a note never pays for it.
local vault = require("notes.vault")
local slug = require("notes.slug")
local index = require("notes.index")
local daily = require("notes.daily")
local links = require("notes.links")
local picker = require("notes.picker")

local M = {}

---@param opts? notes.Vault.Opts
function M.setup(opts)
  vault.setup(opts)
  index.defer_warm()
end

--- Keymaps that only make sense inside a markdown buffer.
---@param buf integer
function M.attach(buf)
  local map = function(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, desc = desc, silent = true })
  end

  map("<CR>", links.follow_under_cursor, "Follow link")
  map("<leader>ni", picker.create_and_link, "New note + link")
  map("<leader>jl", picker.insert_link, "Insert vault link")
end

return {
  setup = M.setup,
  attach = M.attach,
  -- exposed for tests and for anyone extending the plugin
  vault = vault,
  slug = slug,
  index = index,
  daily = daily,
  links = links,
  picker = picker,
}
