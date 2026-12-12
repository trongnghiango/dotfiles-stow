---@type LazySpec
-- Notes: personal zettelkasten integration.
--
-- Local plugin kept inside this config so it ships with the dotfiles and needs
-- no extra repo. It stays unloaded until a markdown buffer appears or one of
-- its commands / keymaps is used.
return {
  {
    dir = vim.fn.stdpath("config") .. "/lua/notes",
    name = "notes",
    lazy = true,
    ft = "markdown",
    cmd = { "Daily", "NoteNew" },
    keys = {
      { "<leader>jn", "<cmd>NoteNew<cr>", desc = "New note in 0-Inbox" },
    },
    config = function()
      local notes = require("notes")
      notes.setup()
      local vault = notes.vault

      vim.api.nvim_create_user_command("NoteNew", function()
        require("notes.picker").create_and_link()
      end, { desc = "Create a note in 0-Inbox and link it" })

      vim.api.nvim_create_user_command("Daily", function()
        require("notes.daily").open_today()
      end, { desc = "Open today's journal note" })

      local group = vim.api.nvim_create_augroup("NotesPlugin", { clear = true })

      vim.api.nvim_create_autocmd("BufNewFile", {
        group = group,
        pattern = "*/" .. vault.opts.daily_dir .. "/*.md",
        callback = function(args)
          notes.daily.fill_if_empty(args.buf)
        end,
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "markdown",
        callback = function(args)
          -- Buffer-local so a code buffer in the same window is unaffected.
          vim.opt_local.conceallevel = 2
          notes.attach(args.buf)
        end,
      })
    end,
  },
}
