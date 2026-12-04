--- Lua language server.
---
--- Neovim 0.11+ reads lsp/<name>.lua and starts it with vim.lsp.enable().
--- Keeping each server in its own file means a broken entry cannot take the
--- others down, and there is no 300-line setup function.
---@type vim.lsp.Config
return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = {
        globals = { "vim" },
        disable = { "inject-field", "undefined-field", "missing-fields" },
      },
      workspace = {
        library = { vim.env.VIMRUNTIME },
        checkThirdParty = false,
      },
      telemetry = { enable = false },
    },
  },
}
