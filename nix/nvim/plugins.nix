{
  lib,
  config,
  ...
}:
let
  raw = lua: { __raw = lua; };
in
{
  programs.nixvim = {
    colorscheme = "catppuccin-mocha";

    # ══════════════════════════════════════════════════════════════════════
    # Completion / treesitter
    # ══════════════════════════════════════════════════════════════════════
    plugins.blink-cmp = {
      enable = true;
      settings = {
        snippets = {
          preset = "default";
        };
        signature = {
          enabled = true;
        };
        appearance = {
          use_nvim_cmp_as_default = false;
          nerd_font_variant = "normal";
        };
        sources = {
          default = [
            "lazydev"
            "lsp"
            "path"
            "buffer"
            "snippets"
          ];
          providers = {
            lazydev = {
              name = "LazyDev";
              module = "lazydev.integrations.blink";
              score_offset = 100;
            };
            cmdline = {
              min_keyword_length = 2;
            };
          };
        };
        keymap = {
          preset = "default";
          "<CR>" = [
            "accept"
            "fallback"
          ];
          "<Tab>" = [
            "select_next"
            "fallback"
          ];
          "<S-Tab>" = [
            "select_prev"
            "fallback"
          ];
          "<C-f>" = [ ];
        };
        cmdline = {
          enabled = false;
          completion.menu.auto_show = true;
          keymap."<CR>" = [
            "accept_and_enter"
            "fallback"
          ];
        };
        completion = {
          menu = {
            border = "rounded";
            scrolloff = 1;
            scrollbar = false;
            draw = {
              padding = 1;
              gap = 1;
              columns = [
                [ "kind_icon" ]
                {
                  __unkeyed-1 = "label";
                  __unkeyed-2 = "label_description";
                  gap = 1;
                }
                [ "kind" ]
                [ "source_name" ]
              ];
            };
          };
          documentation = {
            window = {
              border = "rounded";
              scrollbar = false;
              winhighlight = "Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:BlinkCmpDoc";
            };
            auto_show = true;
            auto_show_delay_ms = 500;
          };
        };
      };
    };

    plugins.treesitter = {
      enable = true;
      highlight.enable = true;
      indent.enable = true;
      settings = {
        auto_install = false;
      };
      grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
        bash
        c
        css
        go
        gomod
        gosum
        gowork
        html
        javascript
        json
        latex
        lua
        luadoc
        luap
        markdown
        markdown_inline
        php
        proto
        python
        query
        regex
        rust
        scss
        svelte
        terraform
        tsx
        typescript
        vim
        vimdoc
        vue
        yaml
        zig
      ];
    };

    plugins.lazydev = {
      enable = true;
      settings.library = [
        {
          path = "\${3rd}/luv/library";
          words = [ "vim%.uv" ];
        }
      ];
    };

    plugins.ts-autotag = {
      enable = true;
      settings = { };
    };

    # ══════════════════════════════════════════════════════════════════════
    # Editor
    # ══════════════════════════════════════════════════════════════════════
    plugins.flash.enable = true;

    plugins.mini = {
      enable = true;
      modules = {
        ai.n_lines = 500;
        surround = { };
        pairs = { };
        statusline = {
          use_icons = true;
          set_vim_settings = false;
        };
      };
    };

    plugins.mini-icons = {
      enable = true;
      mockDevIcons = true;
    };

    plugins.persistence.enable = true;

    # ══════════════════════════════════════════════════════════════════════
    # Git
    # ══════════════════════════════════════════════════════════════════════
    plugins.gitsigns = {
      enable = true;
      settings = {
        signs = {
          add = {
            text = "┃";
          };
          change = {
            text = "┃";
          };
          delete = {
            text = "_";
          };
          topdelete = {
            text = "‾";
          };
          changedelete = {
            text = "~";
          };
          untracked = {
            text = "┆";
          };
        };
        signs_staged = {
          add = {
            text = "┃";
          };
          change = {
            text = "┃";
          };
          delete = {
            text = "_";
          };
          topdelete = {
            text = "‾";
          };
          changedelete = {
            text = "~";
          };
          untracked = {
            text = "┆";
          };
        };
        signcolumn = true;
        numhl = false;
        linehl = false;
        word_diff = false;
        watch_gitdir = {
          interval = 1000;
          follow_files = true;
        };
        attach_to_untracked = true;
        current_line_blame = false;
        current_line_blame_opts = {
          virt_text = true;
          virt_text_pos = "eol";
          delay = 1000;
          ignore_whitespace = false;
        };
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>";
        sign_priority = 6;
        update_debounce = 200;
        max_file_length = 40000;
        preview_config = {
          border = "rounded";
          style = "minimal";
          relative = "cursor";
          row = 0;
          col = 1;
        };
      };
    };

    plugins.diffview.enable = true;
    plugins.fugitive.enable = true;
    plugins.rhubarb.enable = true;
    plugins.nui.enable = true;

    # ══════════════════════════════════════════════════════════════════════
    # Formatting
    # ══════════════════════════════════════════════════════════════════════
    plugins.conform-nvim = {
      enable = true;
      settings = {
        formatters_by_ft = {
          go = [
            "goimports"
            "gofmt"
          ];
          lua = [ "stylua" ];
          javascript = [ "prettier" ];
          typescript = [ "prettier" ];
          javascriptreact = [ "prettier" ];
          typescriptreact = [ "prettier" ];
          json = [ "prettier" ];
          jsonc = [ "prettier" ];
          yaml = [ "prettier" ];
          markdown = [ "prettier" ];
          html = [ "prettier" ];
          css = [ "prettier" ];
          scss = [ "prettier" ];
          python = [
            "isort"
            "black"
          ];
          php = [ "pint" ];
          sh = [ "shfmt" ];
          bash = [ "shfmt" ];
          rust = [ "rustfmt" ];
        };
        default_format_opts = {
          lsp_format = "fallback";
        };
        format_on_save = {
          timeout_ms = 500;
          lsp_format = "fallback";
        };
      };
    };

    # ══════════════════════════════════════════════════════════════════════
    # Linting (nvim-lint). Numeric data lives here; the debounce and the
    # commands live in extraConfigLua below.
    # ══════════════════════════════════════════════════════════════════════
    plugins.lint = {
      enable = true;
      lintersByFt = {
        go = [ "golangcilint" ];
        javascript = [ "eslint_d" ];
        typescript = [ "eslint_d" ];
        javascriptreact = [ "eslint_d" ];
        typescriptreact = [ "eslint_d" ];
        vue = [ "eslint_d" ];
        svelte = [ "eslint_d" ];
        html = [ "htmlhint" ];
        css = [ "stylelint" ];
        scss = [ "stylelint" ];
        less = [ "stylelint" ];
        lua = [ "luacheck" ];
        python = [
          "ruff"
          "mypy"
        ];
        sh = [ "shellcheck" ];
        bash = [ "shellcheck" ];
        zsh = [ "shellcheck" ];
        fish = [ "fish" ];
        php = [ "phpstan" ];
        blade = [ "phpstan" ];
        ruby = [ "rubocop" ];
        eruby = [ "erb_lint" ];
        rust = [ "clippy" ];
        yaml = [ "yamllint" ];
        "yaml.docker-compose" = [ "yamllint" ];
        json = [ "jsonlint" ];
        jsonc = [ "jsonlint" ];
        markdown = [ "markdownlint" ];
        dockerfile = [ "hadolint" ];
        terraform = [
          "tflint"
          "tfsec"
        ];
        tf = [
          "tflint"
          "tfsec"
        ];
        sql = [ "sqlfluff" ];
        proto = [ "buf_lint" ];
        make = [ "checkmake" ];
        c = [
          "cppcheck"
          "cpplint"
        ];
        cpp = [
          "cppcheck"
          "cpplint"
        ];
      };
      linters.golangcilint = raw ''
        function()
          local ok, l = pcall(require, "lint.linters.golangcilint")
          if not ok or not l then
            return nil
          end
          l.ignore_exitcode = true
          l.args = {
            "run",
            "--out-format=json",
            "--issues-exit-code=0",
          }
          return l
        end
      '';
      linters.luacheck = raw ''
        function()
          local ok, l = pcall(require, "lint.linters.luacheck")
          if not ok or not l then
            return nil
          end
          l.args = {
            "--formatter",
            "plain",
            "--codes",
            "--ranges",
            "--filename",
            function()
              return vim.api.nvim_buf_get_name(0)
            end,
            "-",
          }
          l.stdin = true
          return l
        end
      '';
      linters.eslint_d = raw ''
        function()
          local ok, l = pcall(require, "lint.linters.eslint_d")
          if not ok or not l then
            return nil
          end
          l.args = {
            "--format",
            "json",
            "--stdin",
            "--stdin-filename",
            function()
              return vim.api.nvim_buf_get_name(0)
            end,
          }
          return l
        end
      '';
      customLinters.pint = raw ''
        {
          name = "pint",
          cmd = "pint",
          stdin = false,
          args = { "--test", "--json" },
          stream = "stdout",
          ignore_exitcode = true,
          parser = function(output, bufnr)
            local diagnostics = {}
            if not output or output == "" then
              return diagnostics
            end

            local ok, decoded = pcall(vim.json.decode, output)
            if ok and decoded and decoded.files then
              for file, issues in pairs(decoded.files) do
                if type(issues) == "table" and #issues > 0 then
                  for _, issue in ipairs(issues) do
                    table.insert(diagnostics, {
                      lnum = issue.line and (issue.line - 1) or 0,
                      col = issue.column or 0,
                      message = issue.message or "Style issue",
                      severity = vim.diagnostic.severity.WARN,
                      source = "pint",
                    })
                  end
                end
              end
            elseif string.find(output, "FAIL") or string.find(output, "differs") then
              table.insert(diagnostics, {
                lnum = 0,
                col = 0,
                message = "Code style issues found - run formatter to fix",
                severity = vim.diagnostic.severity.WARN,
                source = "pint",
              })
            end
            return diagnostics
          end,
        }
      '';
    };

    plugins.lspconfig.enable = true;

    # ══════════════════════════════════════════════════════════════════════
    # Snacks
    # ══════════════════════════════════════════════════════════════════════
    plugins.snacks = {
      enable = true;
      settings = {
        bigfile.enabled = true;
        dashboard.enabled = true;
        explorer.enabled = true;
        image.enabled = false;
        indent.enabled = false;
        input.enabled = true;
        notifier = {
          enabled = true;
          timeout = 3000;
        };
        picker = {
          enabled = true;
          sources = {
            files.hidden = true;
            gh_issue = { };
            gh_pr = { };
          };
        };
        quickfile.enabled = true;
        scope.enabled = true;
        scroll.enabled = false;
        statuscolumn.enabled = true;
        words.enabled = true;
        styles.notification = { };
        gh = { };
      };
    };

    # ══════════════════════════════════════════════════════════════════════
    # UI
    # ══════════════════════════════════════════════════════════════════════
    plugins.which-key = {
      enable = true;
      settings = {
        preset = "helix";
        delay = 250;
        sort = [
          "alphanum"
          "local"
          "order"
          "group"
          "mod"
        ];
        icons = {
          mappings = false;
          rules = false;
          breadcrumb = "»";
          separator = "→";
          group = "+";
        };
        plugins = {
          marks = true;
          registers = true;
          spelling.enabled = false;
        };
        win = {
          border = "rounded";
          padding = [
            1
            2
          ];
        };
        spec = [
          {
            __unkeyed-1 = "<leader><space>";
            desc = "Find Files";
          }
          {
            __unkeyed-1 = "<leader>/";
            desc = "Grep";
          }
          {
            __unkeyed-1 = "<leader>,";
            desc = "Buffers";
          }
          {
            __unkeyed-1 = "<leader>.";
            desc = "Scratch";
          }
          {
            __unkeyed-1 = "<leader>e";
            desc = "Explorer";
          }
          {
            __unkeyed-1 = "<leader>q";
            desc = "Quit";
          }
          {
            __unkeyed-1 = "<leader>Q";
            desc = "Quit All";
          }
          {
            __unkeyed-1 = "<leader>b";
            group = "Buffers";
          }
          {
            __unkeyed-1 = "<leader>c";
            group = "Code";
          }
          {
            __unkeyed-1 = "<leader>d";
            group = "Diagnostics";
          }
          {
            __unkeyed-1 = "<leader>f";
            group = "Files";
          }
          {
            __unkeyed-1 = "<leader>g";
            group = "Git";
          }
          {
            __unkeyed-1 = "<leader>gh";
            group = "Hunks";
          }
          {
            __unkeyed-1 = "<leader>l";
            group = "LSP";
          }
          {
            __unkeyed-1 = "<leader>m";
            group = "Markdown";
          }
          {
            __unkeyed-1 = "<leader>j";
            group = "Journal/Notes";
          }
          {
            __unkeyed-1 = "<leader>n";
            group = "Notifications";
          }
          {
            __unkeyed-1 = "<leader>s";
            group = "Search";
          }
          {
            __unkeyed-1 = "<leader>u";
            group = "UI/Toggle";
          }
          {
            __unkeyed-1 = "<leader>w";
            group = "Windows";
          }
          {
            __unkeyed-1 = "[";
            group = "Prev";
          }
          {
            __unkeyed-1 = "]";
            group = "Next";
          }
          {
            __unkeyed-1 = "g";
            group = "Goto";
          }
          {
            __unkeyed-1 = "gs";
            group = "Surround";
          }
        ];
      };
    };

    plugins.tiny-inline-diagnostic = {
      enable = true;
      settings = {
        preset = "classic";
        transparent_bg = false;
        transparent_cursorline = false;
        hi = {
          error = "DiagnosticError";
          warn = "DiagnosticWarn";
          info = "DiagnosticInfo";
          hint = "DiagnosticHint";
          arrow = "NonText";
          background = "CursorLine";
          mixing_color = "None";
        };
        options = {
          show_source = {
            enabled = false;
            if_many = false;
          };
          use_icons_from_diagnostic = false;
          set_arrow_to_diag_color = false;
          add_messages = true;
          throttle = 20;
          softwrap = 30;
          multilines = {
            enabled = false;
            always_show = false;
          };
          show_all_diags_on_cursorline = false;
          enable_on_insert = false;
          enable_on_select = false;
          overflow = {
            mode = "wrap";
            padding = 0;
          };
          break_line = {
            enabled = false;
            after = 30;
          };
          virt_texts.priority = 2048;
        };
        disabled_ft = { };
      };
    };

    plugins.fidget = {
      enable = true;
      settings.notification.window.winblend = 0;
    };

    plugins.markdown-preview = {
      enable = true;
      settings = {
        filetypes = [ "markdown" ];
        auto_close = 1;
        theme = "dark";
        preview_options = {
          mermaid.theme = "dark";
          katex = [ ];
          disable_sync_scroll = 0;
          sync_scroll_type = "middle";
          hide_yaml_meta = 1;
          sequence_diagrams = [ ];
          flowchart_diagrams = [ ];
        };
      };
    };

    plugins.render-markdown = {
      enable = true;
      settings = {
        heading = {
          enabled = true;
          sign = false;
          icons = [
            "# "
            "## "
            "### "
            "#### "
            "##### "
            "###### "
          ];
        };
        code = {
          enabled = true;
          sign = false;
          style = "full";
          left_pad = 1;
          right_pad = 1;
          border = "thin";
          language_pad = 1;
        };
        bullet = {
          enabled = true;
          icons = [
            "●"
            "○"
            "◆"
            "◇"
          ];
        };
        checkbox = {
          enabled = true;
          unchecked.icon = "☐ ";
          checked.icon = "☑ ";
        };
        quote = {
          enabled = true;
          icon = "▎";
        };
        pipe_table = {
          enabled = true;
          style = "full";
        };
        callout = {
          note = {
            raw = "[!NOTE]";
            rendered = " Note";
            highlight = "RenderMarkdownInfo";
          };
          tip = {
            raw = "[!TIP]";
            rendered = " Tip";
            highlight = "RenderMarkdownSuccess";
          };
          important = {
            raw = "[!IMPORTANT]";
            rendered = " Important";
            highlight = "RenderMarkdownHint";
          };
          warning = {
            raw = "[!WARNING]";
            rendered = " Warning";
            highlight = "RenderMarkdownWarn";
          };
          caution = {
            raw = "[!CAUTION]";
            rendered = " Caution";
            highlight = "RenderMarkdownError";
          };
        };
      };
    };

    plugins.trouble = {
      enable = true;
      settings = {
        mode = "workspace_diagnostics";
        position = "bottom";
        height = 15;
        padding = false;
        action_keys = {
          close = "q";
          cancel = "<esc>";
          refresh = "r";
          jump = [
            "<cr>"
            "<tab>"
          ];
          open_split = [ "<c-x>" ];
          open_vsplit = [ "<c-v>" ];
          open_tab = [ "<c-t>" ];
          jump_close = [ "o" ];
          toggle_mode = "m";
          toggle_preview = "P";
          hover = "K";
          preview = "p";
          close_folds = [ "zM" ];
          open_folds = [ "zR" ];
          toggle_fold = [ "za" ];
        };
        auto_jump = true;
        use_diagnostic_signs = true;
      };
    };

    # ══════════════════════════════════════════════════════════════════════
    # Themes that have a nixvim module
    # ══════════════════════════════════════════════════════════════════════
    colorschemes.catppuccin = {
      enable = true;
      # The original highlight_overrides function is loaded from
      # `custom/colorschemes.lua` below, so nixvim must not call setup twice.
      callSetup = false;
    };

    colorschemes.bamboo.enable = true;
    colorschemes.everforest.enable = true;
    colorschemes.kanagawa.enable = true;
    colorschemes.nightfox.enable = true;
    colorschemes.rose-pine.enable = true;
    colorschemes.tokyonight.enable = true;
    colorschemes.github-theme = {
      enable = true;
      settings.options = {
        hide_end_of_buffer = true;
        hide_nc_statusline = true;
        transparent = false;
        terminal_colors = true;
        dim_inactive = false;
        module_default = true;
        styles = {
          comments = "NONE";
          functions = "NONE";
          keywords = "NONE";
          variables = "NONE";
          conditionals = "NONE";
          constants = "NONE";
          numbers = "NONE";
          operators = "NONE";
          strings = "NONE";
          types = "NONE";
        };
        inverse = {
          match_paren = false;
          visual = false;
          search = false;
        };
        darken = {
          floats = true;
          sidebars = {
            enable = true;
            list = [ ];
          };
        };
      };
    };

    colorschemes.gruvbox-material = {
      enable = true;
      settings = {
        foreground = "mix";
        background = "hard";
        ui_contrast = "high";
        float_style = "bright";
        statusline_style = "mix";
        cursor = "auto";
        enable_bold = 1;
        enable_italic = 1;
      };
    };

    diagnostic.settings = {
      virtual_text = false;
      underline = true;
      update_in_insert = false;
      severity_sort = true;
      float = {
        border = "rounded";
        source = true;
        header = "";
        prefix = "";
      };
      signs = {
        # Severity order: 1=ERROR, 2=WARN, 3=INFO, 4=HINT.
        text = [
          "󰅚 "
          "󰀪 "
          "󰋽 "
          "󰌶 "
        ];
      };
    };

    extraConfigLua = ''
      local function safe_require(module)
        local ok, value = pcall(require, module)
        if ok then
          return value
        end
        vim.notify("Missing Lua module: " .. module, vim.log.levels.WARN)
        return nil
      end

      -- ── Custom theme overrides + colourscheme ────────────────────────
      local theme_spec = safe_require("custom.colorschemes")
      if theme_spec then
        for _, entry in ipairs(theme_spec) do
          if entry.name == "catppuccin" and entry.config then
            entry.config()
            break
          end
        end
      end

      local yukinord = safe_require("yukinord")
      if yukinord then
        yukinord.setup({ transparent = true, transparent_sidebar = true })
      end

      local nordic = safe_require("nordic")
      if nordic then        nordic.setup({
          bold_keywords = false,
          italic_comments = false,
          transparent = { bg = false, float = false },
          bright_border = false,
          reduced_blue = true,
          swap_backgrounds = false,
          cursorline = {
            bold = false,
            bold_number = true,
            theme = "dark",
            blend = 0.85,
          },
          noice = { style = "flat" },
          telescope = { style = "flat" },
          leap = { dim_backdrop = false },
          ts_context = { dark_background = true },
        })
      end

      -- ── VSCode-style diff viewer (custom extraPlugin) ───────────────
      local codediff = safe_require("codediff")
      if codediff then
        codediff.setup({
          highlights = {
            line_insert = "#2a3325",
            line_delete = "#362c2e",
            char_insert = "#3d4f35",
            char_delete = "#4d3538",
          },
          keymaps = {
            view = {
              next_hunk = "]c",
              prev_hunk = "[c",
              next_file = "]f",
              prev_file = "[f",
            },
            explorer = {
              select = "<CR>",
              hover = "K",
              refresh = "R",
            },
          },
        })
      end

      -- ── Clipboard + transparency ────────────────────────────────────
      local clipboard = safe_require("core.clipboard")
      if clipboard then
        clipboard.setup()
      end

      local transparency = safe_require("core.transparency")
      if transparency then
        transparency.setup()
      end

      -- ── mini.statusline location section ────────────────────────────
      -- Deferred so it lands after mini.nvim's own setup().
      vim.schedule(function()
        local statusline = safe_require("mini.statusline")
        if statusline then
          statusline.section_location = function()
            return "%2l:%-2v"
          end
        end
      end)

      -- ── Notes (local plugin) ────────────────────────────────────────
      local notes = safe_require("notes")
      if notes then
        notes.setup()
        vim.api.nvim_create_user_command("NoteNew", function()
          require("notes.picker").create_and_link()
        end, { desc = "Create a note in 0-Inbox and link it" })
        vim.api.nvim_create_user_command("Daily", function()
          require("notes.daily").open_today()
        end, { desc = "Open today's journal note" })
      end

      -- ── Snacks: debug helpers and <leader>u toggles ─────────────────
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          _G.dd = function(...)
            Snacks.debug.inspect(...)
          end
          _G.bt = function()
            Snacks.debug.backtrace()
          end
          vim.print = _G.dd

          Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
          Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
          Snacks.toggle.option("relativenumber", { name = "Relative Number" }):map("<leader>ur")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.diagnostics():map("<leader>uD")
          Snacks.toggle
            .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
            :map("<leader>uc")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle
            .option("background", { off = "light", on = "dark", name = "Dark Background" })
            :map("<leader>ub")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.indent():map("<leader>ui")
          Snacks.toggle.dim():map("<leader>ud")
        end,
      })

      -- ── nvim-lint: debounce, auto-lint and commands ─────────────────
      local lint = require("lint")
      local debounce_timer = nil

      local function debounce_lint(ms)
        if debounce_timer then
          debounce_timer:stop()
          debounce_timer:close()
          debounce_timer = nil
        end
        debounce_timer = vim.uv.new_timer()
        debounce_timer:start(
          ms or 250,
          0,
          vim.schedule_wrap(function()
            debounce_timer:close()
            debounce_timer = nil
            lint.try_lint()
          end)
        )
      end

      local function is_file_too_large()
        local max_size = 1024 * 1024
        local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(0))
        return ok and stats and stats.size > max_size
      end

      local function should_lint(bufnr)
        bufnr = bufnr or 0
        local buftype = vim.bo[bufnr].buftype
        if buftype ~= "" and buftype ~= "acwrite" then
          return false
        end
        if is_file_too_large() then
          return false
        end
        local ft = vim.bo[bufnr].filetype
        local linters = lint.linters_by_ft[ft]
        return linters and #linters > 0
      end

      local lint_augroup = vim.api.nvim_create_augroup("nvim_lint", { clear = true })

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
        group = lint_augroup,
        callback = function(args)
          if should_lint(args.buf) then
            if args.event == "BufWritePost" then
              lint.try_lint()
            else
              debounce_lint(100)
            end
          end
        end,
      })

      vim.api.nvim_create_autocmd({ "TextChanged" }, {
        group = lint_augroup,
        callback = function(args)
          if should_lint(args.buf) and vim.bo.filetype ~= "TelescopePrompt" then
            debounce_lint(1000)
          end
        end,
      })

      vim.api.nvim_create_user_command("LintInfo", function()
        local ft = vim.bo.filetype
        local linters = lint.linters_by_ft[ft] or {}

        print(string.format("Filetype: %s", ft))
        print(string.format(
          "Configured linters: %s",
          #linters > 0 and table.concat(linters, ", ") or "none"
        ))

        local installed, missing = {}, {}
        for _, linter in ipairs(linters) do
          local cmd = lint.linters[linter] and lint.linters[linter].cmd
          if cmd then
            if vim.fn.executable(cmd) == 1 then
              table.insert(installed, linter)
            else
              table.insert(missing, linter)
            end
          end
        end
        if #installed > 0 then
          print(string.format("Installed: %s", table.concat(installed, ", ")))
        end
        if #missing > 0 then
          print(string.format("Missing: %s", table.concat(missing, ", ")))
        end
      end, { desc = "Show linting information" })

      vim.api.nvim_create_user_command("LintToggle", function()
        local bufnr = vim.api.nvim_get_current_buf()
        vim.b[bufnr].lint_enabled = not vim.b[bufnr].lint_enabled
        vim.notify(
          string.format("Linting %s", vim.b[bufnr].lint_enabled and "enabled" or "disabled"),
          vim.log.levels.INFO
        )
      end, { desc = "Toggle linting" })
    '';
  };
}
