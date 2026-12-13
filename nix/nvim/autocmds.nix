{
  programs.nixvim.autoGroups = {
    CursorLine.clear = true;
    close_with_q.clear = true;
    FixTerraformCommentString.clear = true;
  };

  programs.nixvim.autoCmd = [
    {
      event = [ "BufEnter" ];
      command = "set formatoptions-=cro";
    }
    {
      event = [ "FileType" ];
      pattern = [ "mail" ];
      command = "setlocal textwidth=0 wrapmargin=0 wrap linebreak colorcolumn=80";
    }
    {
      event = [ "TextYankPost" ];
      command = "lua vim.hl.on_yank()";
    }
    {
      event = [ "BufReadPost" ];
      callback = {
        __raw = ''
          function()
            local mark = vim.api.nvim_buf_get_mark(0, '"')
            local lcount = vim.api.nvim_buf_line_count(0)
            if mark[1] > 0 and mark[1] <= lcount then
              pcall(vim.api.nvim_win_set_cursor, 0, mark)
            end
          end
        '';
      };
    }
    {
      event = [
        "InsertLeave"
        "WinEnter"
      ];
      pattern = [ "*" ];
      group = "CursorLine";
      command = "set cursorline";
    }
    {
      event = [
        "InsertEnter"
        "WinLeave"
      ];
      pattern = [ "*" ];
      group = "CursorLine";
      command = "set nocursorline";
    }
    {
      event = [
        "BufRead"
        "BufNewFile"
      ];
      pattern = [
        "*.txt"
        "*.md"
        "*.tex"
      ];
      command = "setlocal spell spelllang=en";
    }
    {
      event = [ "FileType" ];
      pattern = [
        "PlenaryTestPopup"
        "help"
        "lspinfo"
        "man"
        "notify"
        "qf"
        "spectre_panel"
        "startuptime"
        "tsplayground"
        "neotest-output"
        "checkhealth"
        "neotest-summary"
        "neotest-output-panel"
      ];
      group = "close_with_q";
      callback = {
        __raw = ''
          function(args)
            vim.bo[args.buf].buflisted = false
            vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = args.buf, silent = true })
          end
        '';
      };
    }
    {
      event = [ "VimResized" ];
      command = "wincmd =";
    }
    {
      event = [ "FileType" ];
      pattern = [
        "terraform"
        "hcl"
      ];
      group = "FixTerraformCommentString";
      callback = {
        __raw = ''
          function(args)
            vim.bo[args.buf].commentstring = "# %s"
          end
        '';
      };
    }
    {
      event = [
        "FocusGained"
        "CursorHold"
      ];
      callback = {
        __raw = ''
          function()
            if vim.fn.mode() ~= "c" then
              vim.cmd("checktime")
            end
          end
        '';
      };
    }

    # ── Treesitter: start only for real, small files ──────────────────────
    {
      event = [ "FileType" ];
      callback = {
        __raw = ''
          function()
            local buf = vim.api.nvim_get_current_buf()
            local filepath = vim.api.nvim_buf_get_name(buf)

            if filepath == "" then
              return
            end

            local max_filesize = 100 * 1024
            local ok, stats = pcall(vim.uv.fs_stat, filepath)

            if ok and stats and stats.size < max_filesize then
              pcall(vim.treesitter.start)
            else
              vim.cmd("syntax on")
            end
          end
        '';
      };
    }

    # ── Notes (local zettelkasten plugin) ────────────────────────────────
    {
      event = [ "BufNewFile" ];
      pattern = [ "*/1-Journal/*.md" ];
      callback = {
        __raw = ''
          function(args)
            require("notes.daily").fill_if_empty(args.buf)
          end
        '';
      };
    }
    {
      event = [ "FileType" ];
      pattern = [ "markdown" ];
      callback = {
        __raw = ''
          function(args)
            vim.opt_local.conceallevel = 2
            require("notes").attach(args.buf)
          end
        '';
      };
    }

    # ── Python tooling that used to be a lazy.nvim `dir` plugin ──────────
    {
      event = [ "FileType" ];
      pattern = [ "python" ];
      callback = {
        __raw = ''
          function()
            if vim.g.python_dev_loaded then
              return
            end
            vim.g.python_dev_loaded = true
            local ok, spec = pcall(require, "plugins.python_dev")
            if ok and spec[1] and spec[1].config then
              spec[1].config()
            end
          end
        '';
      };
    }

    # ── Omarchy theme hot-reload ──────────────────────────────────────────
    {
      event = [ "User" ];
      pattern = [ "LazyReload" ];
      callback = {
        __raw = ''
          function()
            vim.schedule(function()
              vim.cmd("redraw!")
              require("core.transparency").apply()
            end)
          end
        '';
      };
    }
  ];
}
