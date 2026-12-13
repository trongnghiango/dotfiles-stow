{
  programs.nixvim.lsp = {
    servers = {
      "*" = {
        config.capabilities = {
          __raw = ''
            (function()
              local capabilities = vim.lsp.protocol.make_client_capabilities()
              local ok, blink = pcall(require, "blink.cmp")
              if ok then
                capabilities = blink.get_lsp_capabilities(capabilities)
              end
              return capabilities
            end)()
          '';
        };
      };

      lua_ls = {
        enable = true;
        config.settings = {
          Lua = {
            runtime.version = "LuaJIT";
            diagnostics = {
              globals = [ "vim" ];
              disable = [
                "inject-field"
                "undefined-field"
                "missing-fields"
              ];
            };
            workspace = {
              library = [
                {
                  __raw = "vim.env.VIMRUNTIME";
                }
              ];
              checkThirdParty = false;
            };
            telemetry.enable = false;
          };
        };
      };

      ts_ls = {
        enable = true;
        config.settings = {
          completions.completeFunctionCalls = false;
          typescript.suggest = {
            completeFunctionCalls = false;
            includeCompletionsForModuleExports = true;
          };
          javascript.suggest = {
            completeFunctionCalls = false;
            includeCompletionsForModuleExports = true;
          };
        };
      };

      pyright = {
        enable = true;
        config = {
          before_init = {
            __raw = ''
              function(_, config)
                local root = (config and config.root_dir) or vim.fn.getcwd()
                local venv = vim.fs.find(
                  { ".venv", "venv", "env" },
                  { path = root, type = "directory", upward = false }
                )[1]

                config.settings = config.settings or {}
                config.settings.python = config.settings.python or {}
                config.settings.python.pythonPath = venv and (venv .. "/bin/python")
                  or vim.fn.exepath("python3")
              end
            '';
          };
          settings.python.analysis = {
            autoSearchPaths = true;
            useLibraryCodeForTypes = true;
            diagnosticMode = "workspace";
          };
        };
      };

      bashls.enable = true;
      jsonls.enable = true;
      yamlls.enable = true;
      cssls.enable = true;
      html.enable = true;
      gopls.enable = true;
      zls.enable = true;
      rust_analyzer.enable = true;

    };

    keymaps = [
      {
        key = "K";
        action = {
          __raw = ''
            function()
              vim.lsp.buf.hover({ border = "rounded", max_height = 25, max_width = 120 })
            end
          '';
        };
      }
      {
        key = "<C-k>";
        mode = [
          "n"
          "i"
        ];
        action = {
          __raw = "vim.lsp.buf.signature_help";
        };
      }
      {
        key = "[d";
        action = {
          __raw = ''
            function()
              vim.diagnostic.jump({ count = -1 })
            end
          '';
        };
      }
      {
        key = "]d";
        action = {
          __raw = ''
            function()
              vim.diagnostic.jump({ count = 1 })
            end
          '';
        };
      }
      {
        key = "<leader>ca";
        mode = [
          "n"
          "v"
        ];
        action = {
          __raw = "vim.lsp.buf.code_action";
        };
      }
      {
        key = "<leader>cr";
        action = {
          __raw = "vim.lsp.buf.rename";
        };
      }
      {
        key = "<leader>cd";
        action = {
          __raw = "vim.diagnostic.open_float";
        };
      }
      {
        key = "<leader>cv";
        action = "<cmd>vsplit | lua vim.lsp.buf.definition()<cr>";
      }
      {
        key = "<leader>li";
        action = "<cmd>LspInfo<cr>";
      }
      {
        key = "<leader>lr";
        action = "<cmd>LspRestart<cr>";
      }
      {
        key = "<leader>lh";
        action = {
          __raw = ''
            function()
              vim.lsp.inlay_hint.enable(
                not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }),
                { bufnr = 0 }
              )
            end
          '';
        };
      }
    ];

    onAttach = ''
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
    '';
  };
}
