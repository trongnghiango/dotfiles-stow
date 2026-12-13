{
  programs.nixvim = {
    globals = {
      mapleader = " ";
      maplocalleader = " ";

      # Built-in plugin/provider toggles (same values as core/options.lua).
      loaded_netrw = 0;
      loaded_netrwPlugin = 1;
      loaded_node_provider = 0;
      loaded_perl_provider = 0;
      loaded_python3_provider = 0;
      loaded_ruby_provider = 0;

      # Used by mini.statusline.
      have_nerd_font = true;
    };

    opts = {
      background = "dark";
      mouse = "a";
      clipboard = "unnamedplus";
      undofile = true;
      updatetime = 300;
      timeoutlen = 1000;
      confirm = true;
      autoread = true;
      smoothscroll = true;

      termguicolors = true;
      number = true;
      relativenumber = true;
      numberwidth = 4;
      signcolumn = "yes:1";
      cursorline = false;
      wrap = false;
      breakindent = true;
      showmode = false;
      showcmd = false;
      ruler = true;
      showtabline = 0;
      cmdheight = 1;
      pumheight = 10;
      fillchars = {
        eob = " ";
      };
      winborder = "rounded";

      hlsearch = true;
      incsearch = true;
      ignorecase = true;
      smartcase = true;

      expandtab = true;
      shiftwidth = 2;
      smartindent = true;

      splitbelow = true;
      splitright = true;

      fileencoding = "utf-8";
      backup = false;
      writebackup = false;
      swapfile = false;

      completeopt = [
        "menu"
        "menuone"
        "noselect"
      ];
      conceallevel = 0;

      title = true;
      guifont = "monospace:h17";
    };

    filetype = {
      extension = {
        env = "dotenv";
      };
      filename = {
        ".env" = "dotenv";
        env = "dotenv";
        ".envrc" = "sh";
      };
      pattern = {
        "[jt]sconfig.*.json" = "jsonc";
        "%.env%.[%w_.-]+" = "dotenv";
        ".*%.envrc" = "sh";
      };
    };

    extraConfigLua = ''
      -- Undo directory lives under stdpath("data"), so it must be created at
      -- runtime instead of being a Nix store path.
      local undo_dir = vim.fn.stdpath("data") .. "/undo"
      vim.fn.mkdir(undo_dir, "p")
      vim.opt.undodir = undo_dir

      -- conform.nvim is the formatter provider for formatexpr.
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    '';
  };
}
