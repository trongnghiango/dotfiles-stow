--- Python (Pyright), with automatic virtualenv discovery.
---
--- before_init runs once per server start with the resolved root, which is the
--- supported replacement for the old on_new_config hook: it can still rewrite
--- settings.python.pythonPath before the process launches.
---@type vim.lsp.Config
local function project_python(root)
  local venv = vim.fs.find({ ".venv", "venv", "env" }, {
    path = root,
    type = "directory",
    upward = false,
  })[1]

  if venv then
    return venv .. "/bin/python"
  end
  return vim.fn.exepath("python3")
end

return {
  before_init = function(_, config)
    local root = (config and config.root_dir) or vim.fn.getcwd()
    config.settings = config.settings or {}
    config.settings.python = config.settings.python or {}
    config.settings.python.pythonPath = project_python(root)
  end,
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "workspace",
      },
    },
  },
}
