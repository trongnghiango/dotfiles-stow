--- notes.vault: locate and describe the zettelkasten vault.
---
--- The vault path comes from $MY_VAULT_PATH when set (Bash launcher), otherwise
--- from the configured default. Everything else in notes.* resolves paths
--- through here, so there is exactly one place that knows where the vault is.
local M = {}

local DEFAULT_PATH = vim.fn.expand("~/Repos/github.com/trongnghiango/zettelkasten-notes-sync-git")

---@type notes.Vault.Opts
M.opts = {
  path = nil,
  daily_dir = "1-Journal",
  inbox_dir = "0-Inbox",
}

---@param opts? notes.Vault.Opts
function M.setup(opts)
  M.opts = vim.tbl_extend("force", M.opts, opts or {})
end

---@return string
function M.root()
  if M.opts.path and M.opts.path ~= "" then
    return M.opts.path
  end
  local env = os.getenv("MY_VAULT_PATH")
  if env and env ~= "" then
    return env
  end
  return DEFAULT_PATH
end

--- Absolute path from a vault-relative one.
---@param rel? string
---@return string
function M.resolve(rel)
  if not rel or rel == "" then
    return M.root()
  end
  if rel:sub(1, 1) == "/" then
    return rel
  end
  return M.root() .. "/" .. rel
end

--- Vault-relative path for an absolute one, or nil when outside the vault.
---@param abs string
---@return string?
function M.relative(abs)
  local root = M.root()
  if abs:sub(1, #root) ~= root then
    return nil
  end
  local rel = abs:sub(#root + 2)
  if rel == "" then
    return nil
  end
  return rel
end

---@return boolean
function M.exists()
  return vim.fn.isdirectory(M.root()) == 1
end

---@param note notes.Note
---@return boolean
function M.is_note(note)
  return note ~= nil and note.abs ~= nil and vim.fn.filereadable(note.abs) == 1
end

return M
