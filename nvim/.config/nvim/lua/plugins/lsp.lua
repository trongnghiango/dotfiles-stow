---@type LazySpec
-- LSP: Neovim 0.11+ native configuration.
--
-- mason-lspconfig no longer accepts `handlers` (removed upstream), so the old
-- setup function here was silently doing nothing and no server ever started.
-- Servers now live in lsp/*.lua and are enabled with vim.lsp.enable(), which is
-- what mason-lspconfig's automatic_enable already expects.
return {
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "saghen/blink.cmp" },
    config = function()
      -- Blink is already loaded here (it is a dependency), so its capabilities
      -- are cheap to add and mean LSP knows the completion provider upfront.
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok, blink = pcall(require, "blink.cmp")
      if ok then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end
      vim.lsp.config("*", { capabilities = capabilities })

      local function map(bufnr, mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end

          map(bufnr, "n", "K", function()
            vim.lsp.buf.hover({ border = "rounded", max_height = 25, max_width = 120 })
          end, "Hover")
          map(bufnr, { "n", "i" }, "<C-k>", vim.lsp.buf.signature_help, "Signature Help")
          map(bufnr, "n", "[d", function()
            vim.diagnostic.jump({ count = -1 })
          end, "Prev Diagnostic")
          map(bufnr, "n", "]d", function()
            vim.diagnostic.jump({ count = 1 })
          end, "Next Diagnostic")
          map(bufnr, { "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
          map(bufnr, "n", "<leader>cr", vim.lsp.buf.rename, "Rename Symbol")
          map(bufnr, "n", "<leader>cd", vim.diagnostic.open_float, "Line Diagnostic")
          map(bufnr, "n", "<leader>cv", "<cmd>vsplit | lua vim.lsp.buf.definition()<cr>",
            "Definition in Vsplit")
          map(bufnr, "n", "<leader>li", "<cmd>LspInfo<cr>", "LSP Info")
          map(bufnr, "n", "<leader>lr", "<cmd>LspRestart<cr>", "LSP Restart")
          map(bufnr, "n", "<leader>lh", function()
            vim.lsp.inlay_hint.enable(
              not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
              { bufnr = bufnr }
            )
          end, "Toggle Inlay Hints")

          if client.server_capabilities.documentHighlightProvider then
            local group = vim.api.nvim_create_augroup("LspDocumentHighlight_" .. bufnr, { clear = true })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
              buffer = bufnr,
              group = group,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
              buffer = bufnr,
              group = group,
              callback = vim.lsp.buf.clear_references,
            })
          end
        end,
      })

      vim.diagnostic.config({
        virtual_text = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = true, header = "", prefix = "" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN] = "󰀪 ",
            [vim.diagnostic.severity.INFO] = "󰋽 ",
            [vim.diagnostic.severity.HINT] = "󰌶 ",
          },
        },
      })
    end,
  },
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonUninstallAll", "MasonLog" },
    config = function()
      require("mason").setup()
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    event = "BufReadPre",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      -- automatic_enable is on by default: any server installed through Mason
      -- is enabled with vim.lsp.enable() and configured from lsp/*.lua.
      require("mason-lspconfig").setup({
        ensure_installed = { "lua_ls", "ts_ls", "pyright", "bashls", "jsonls", "yamlls", "cssls", "html" },
      })
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "eslint_d", "luacheck", "golangci-lint", "shellcheck", "markdownlint",
          "yamllint", "jsonlint", "htmlhint", "stylelint", "ruff", "mypy",
          "stylua", "prettier", "black", "isort", "shfmt",
        },
      })
    end,
  },
}
