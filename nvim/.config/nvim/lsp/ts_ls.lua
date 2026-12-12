--- TypeScript / JavaScript.
---@type vim.lsp.Config
return {
  settings = {
    -- These used to sit under a dead mason-lspconfig handler, so they were
    -- never applied. completeFunctionCalls inserts "()" after a completion and
    -- breaks React.useEffect-style chains.
    completions = { completeFunctionCalls = false },
    typescript = {
      suggest = {
        completeFunctionCalls = false,
        includeCompletionsForModuleExports = true,
      },
    },
    javascript = {
      suggest = {
        completeFunctionCalls = false,
        includeCompletionsForModuleExports = true,
      },
    },
  },
}
