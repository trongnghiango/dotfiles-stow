-- ============================================================================
-- Leader Keys
-- ============================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ============================================================================
-- Disable Built-in Plugins
-- ============================================================================
vim.g.loaded_netrw = 0 -- on: 1 ; off: 0
vim.g.loaded_netrwPlugin = 1

-- ============================================================================
-- Disable Providers (silence health check warnings)
-- ============================================================================
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- ============================================================================
-- PATH
-- ============================================================================
-- Mason installs its tools (stylua, prettier, linters, language servers) into
-- stdpath("data")/mason/bin, which is not on PATH by default. Without this,
-- conform and nvim-lint cannot find anything Mason installed.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
if vim.fn.isdirectory(mason_bin) == 1 and not (vim.env.PATH or ""):find(mason_bin, 1, true) then
  vim.env.PATH = mason_bin .. ":" .. vim.env.PATH
end

-- ============================================================================
-- Editor Behavior
-- ============================================================================
vim.o.background = "dark"
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("data") .. "/undo"
vim.opt.updatetime = 300
vim.opt.timeoutlen = 1000
vim.opt.confirm = true
vim.opt.autoread = true
vim.opt.smoothscroll = true -- Cuộn mượt hơn

-- ============================================================================
-- UI/Display
-- ============================================================================
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.numberwidth = 4
vim.opt.signcolumn = "yes:1"
vim.opt.cursorline = false
vim.opt.wrap = false
vim.opt.breakindent = true
vim.opt.showmode = false
vim.opt.showcmd = false
vim.opt.ruler = true
vim.opt.showtabline = 0
vim.opt.cmdheight = 1
vim.opt.pumheight = 10
vim.opt.fillchars = { eob = " " }
vim.o.winborder = "rounded"

-- ============================================================================
-- Search
-- ============================================================================
vim.opt.hlsearch = true
vim.opt.incsearch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- ============================================================================
-- Indentation
-- ============================================================================
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.smartindent = true

-- ============================================================================
-- Splits
-- ============================================================================
vim.opt.splitbelow = true
vim.opt.splitright = true

-- ============================================================================
-- Files
-- ============================================================================
vim.opt.fileencoding = "utf-8"
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.swapfile = false

-- ============================================================================
-- Completion
-- ============================================================================
vim.opt.completeopt = { "menu", "menuone", "noselect" }
-- conceallevel stays global at 0: render-markdown sets 3 in the windows it
-- renders, and markdown/ftplugin sets 2 per buffer. Anything higher here would
-- hide concealed text in every other filetype.
vim.opt.conceallevel = 0

-- ============================================================================
-- Other
-- ============================================================================
vim.opt.title = true
vim.opt.guifont = "monospace:h17"

-- ============================================================================
-- Filetype Detection
-- ============================================================================
vim.filetype.add({
  extension = {
    env = "dotenv",
  },
  filename = {
    [".env"] = "dotenv",
    ["env"] = "dotenv",
    [".envrc"] = "sh",
  },
  pattern = {
    ["[jt]sconfig.*.json"] = "jsonc",
    ["%.env%.[%w_.-]+"] = "dotenv",
    [".*%.envrc"] = "sh",
  },
})
