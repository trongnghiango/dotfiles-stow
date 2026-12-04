--- PHP (Intelephense), with an optional license key.
---@type vim.lsp.Config
return {
  cmd = { "intelephense", "--stdio" },
  filetypes = { "php", "blade" },
  root_markers = { "composer.json", ".git" },
  init_options = {
    licenceKey = (function()
      local path = vim.fs.joinpath(vim.env.HOME or "~", "intelephense", "license.txt")
      local f = io.open(path, "rb")
      if not f then
        return nil
      end
      local content = f:read("*a")
      f:close()
      return (content:gsub("%s+", ""))
    end)(),
  },
}
