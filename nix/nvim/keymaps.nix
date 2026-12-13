{ lib, ... }:
let
  raw = lua: { __raw = lua; };

  # A raw keymap action must evaluate to a function. Bare calls such as
  # `require("flash").jump()` are wrapped; explicit functions are kept as-is.
  wrap =
    lua:
    let
      s = lib.strings.trim lua;
    in
    if builtins.substring 0 8 s == "function" then s else "function() ${s} end";

  mk = key: action: desc: {
    inherit key action;
    options.desc = desc;
  };

  mkRaw =
    key: lua: desc:
    mk key (raw (wrap lua)) desc;

  mkMode = mode: key: action: desc: {
    inherit mode key action;
    options.desc = desc;
  };

  mkRawMode =
    mode: key: lua: desc:
    mkMode mode key (raw (wrap lua)) desc;

  snack =
    key: expr: desc:
    mkRaw key "function() ${expr} end" desc;
  snackMode =
    mode: key: expr: desc:
    mkRawMode mode key "function() ${expr} end" desc;
in
{
  programs.nixvim.keymaps = [
    # ── Essential ─────────────────────────────────────────────────────────
    (mk "<C-s>" "<cmd>w<cr>" "Save File")
    (mkMode [
      "i"
      "x"
    ] "<C-s>" "<Esc><cmd>w<cr>" "Save File")
    (mk "<leader>q" "<cmd>q<cr>" "Quit")
    (mk "<leader>Q" "<cmd>qa<cr>" "Quit All")
    {
      key = "<Esc>";
      action = "<cmd>nohlsearch<cr>";
      options = {
        desc = "Clear Highlight";
        silent = true;
      };
    }

    # ── Window navigation ────────────────────────────────────────────────
    (mk "<C-h>" "<C-w>h" "Go Left")
    (mk "<C-j>" "<C-w>j" "Go Down")
    (mk "<C-k>" "<C-w>k" "Go Up")
    (mk "<C-l>" "<C-w>l" "Go Right")
    (mk "<C-Up>" "<cmd>resize +2<cr>" "Increase Height")
    (mk "<C-Down>" "<cmd>resize -2<cr>" "Decrease Height")
    (mk "<C-Left>" "<cmd>vertical resize -2<cr>" "Decrease Width")
    (mk "<C-Right>" "<cmd>vertical resize +2<cr>" "Increase Width")

    # ── Line movement ────────────────────────────────────────────────────
    (mkMode [ "v" ] "J" ":m '>+1<CR>gv=gv" "Move Lines Down")
    (mkMode [ "v" ] "K" ":m '<-2<CR>gv=gv" "Move Lines Up")

    # ── Navigation ───────────────────────────────────────────────────────
    {
      key = "k";
      action = "v:count == 0 ? 'gk' : 'k'";
      options = {
        expr = true;
        desc = "Up (wrapped)";
      };
    }
    {
      key = "j";
      action = "v:count == 0 ? 'gj' : 'j'";
      options = {
        expr = true;
        desc = "Down (wrapped)";
      };
    }
    (mkMode [
      "n"
      "x"
      "o"
    ] "H" "^" "Start of Line")
    (mkMode [
      "n"
      "x"
      "o"
    ] "L" "g_" "End of Line")
    (mk "n" "nzzzv" "Next Match (centered)")
    (mk "N" "Nzzzv" "Prev Match (centered)")
    (mk "*" "*zzzv" "Search Word (centered)")
    (mk "#" "#zzzv" "Search Word Back (centered)")
    (mk "<S-h>" "<cmd>bprevious<cr>" "Prev Buffer")
    (mk "<S-l>" "<cmd>bnext<cr>" "Next Buffer")
    (mk "[b" "<cmd>bprevious<cr>" "Prev Buffer")
    (mk "]b" "<cmd>bnext<cr>" "Next Buffer")

    # ── Editing ──────────────────────────────────────────────────────────
    (mkMode [ "v" ] "<" "<gv" "Indent Left")
    (mkMode [ "v" ] ">" ">gv" "Indent Right")
    (mkMode [ "v" ] "p" ''"_dP'' "Paste (no yank)")
    (mk "YY" "va{Vy" "Yank Block {}")
    (mk "X" ":keeppatterns substitute/\\s*\\%#\\s*/\\r/e <bar> normal! ==^<cr>" "Split Line")
    (mk "<C-a>" "ggVG" "Select All")
    (mkMode [ "i" ] "kj" "<Esc>" "Exit Insert")
    (mkMode [ "i" ] "jk" "<Esc>" "Exit Insert")

    # ── Terminal mode ────────────────────────────────────────────────────
    (mkMode [ "t" ] "<Esc><Esc>" "<C-\\><C-n>" "Exit Terminal Mode")
    (mkMode [ "t" ] "<C-h>" "<cmd>wincmd h<cr>" "Go Left")
    (mkMode [ "t" ] "<C-j>" "<cmd>wincmd j<cr>" "Go Down")
    (mkMode [ "t" ] "<C-k>" "<cmd>wincmd k<cr>" "Go Up")
    (mkMode [ "t" ] "<C-l>" "<cmd>wincmd l<cr>" "Go Right")

    # ── Flash ────────────────────────────────────────────────────────────
    (mkRawMode [
      "n"
      "x"
      "o"
    ] "s" ''require("flash").jump()'' "Flash")
    (mkRawMode [
      "n"
      "x"
      "o"
    ] "S" ''require("flash").treesitter()'' "Flash Treesitter")
    (mkRawMode [ "o" ] "r" ''require("flash").remote()'' "Remote Flash")
    (mkRawMode [
      "o"
      "x"
    ] "R" ''require("flash").treesitter_search()'' "Treesitter Search")
    (mkRawMode [ "c" ] "<c-s>" ''require("flash").toggle()'' "Toggle Flash Search")

    # ── Gitsigns ─────────────────────────────────────────────────────────
    (mkRaw "]h" ''require("gitsigns").next_hunk()'' "Next Hunk")
    (mkRaw "[h" ''require("gitsigns").prev_hunk()'' "Prev Hunk")
    (mkRaw "<leader>ghp" ''require("gitsigns").preview_hunk()'' "Preview Hunk")
    (mkRaw "<leader>ghP" ''require("gitsigns").preview_hunk_inline()'' "Preview Hunk Inline")
    (mkRaw "<leader>ghs" ''require("gitsigns").stage_hunk()'' "Stage Hunk")
    (mkRaw "<leader>ghu" ''require("gitsigns").undo_stage_hunk()'' "Undo Stage Hunk")
    (mkRaw "<leader>ghr" ''require("gitsigns").reset_hunk()'' "Reset Hunk")
    (mkRaw "<leader>gR" ''require("gitsigns").reset_buffer()'' "Reset Buffer")
    (mkRaw "<leader>gS" ''require("gitsigns").stage_buffer()'' "Stage Buffer")
    (mkRaw "<leader>gb" ''require("gitsigns").blame_line()'' "Blame Line")
    (mkRaw "<leader>gB" ''require("gitsigns").blame()'' "Blame Buffer")
    (mkRaw "<leader>gD" ''vim.cmd("Gitsigns diffthis HEAD")'' "Diff HEAD")

    # ── Formatting ───────────────────────────────────────────────────────
    (mkRawMode
      [
        "n"
        "v"
      ]
      "<leader>cf"
      ''
        function()
          require("conform").format({ async = true }, function(err, did_edit)
            if not err and did_edit then
              vim.notify("Formatted", vim.log.levels.INFO)
            end
          end)
        end
      ''
      "Format"
    )

    # ── Lint ─────────────────────────────────────────────────────────────
    (mkRaw "<leader>ll" ''
      function()
        local lint = require("lint")
        lint.try_lint()
        vim.notify("Linting...", vim.log.levels.INFO)
      end
    '' "Lint")
    (mk "<leader>lI" "<cmd>LintInfo<cr>" "Lint Info")
    (mk "<leader>lL" "<cmd>LintToggle<cr>" "Toggle Lint")
    (mkRaw "<leader>lC" ''
      function()
        local ns = require("lint").get_namespace(vim.bo.filetype)
        vim.diagnostic.reset(ns)
        vim.notify("Lint cleared", vim.log.levels.INFO)
      end
    '' "Clear Lint")

    # ── Which-key ────────────────────────────────────────────────────────
    (mkRaw "<leader>?" ''require("which-key").show({ global = false })'' "Buffer Keymaps")
    (mkRaw "<leader>K" ''require("which-key").show({ global = true })'' "All Keymaps")

    # ── Snacks: top level ────────────────────────────────────────────────
    (snack "<leader><space>" "Snacks.picker.files()" "Find Files")
    (snack "<leader>/" "Snacks.picker.grep()" "Grep")
    (snack "<leader>." "Snacks.scratch()" "Scratch Buffer")
    (snack "<leader>e" "Snacks.explorer()" "Explorer")
    (snack "<leader>," "Snacks.picker.buffers()" "Buffers")
    (snackMode [
      "n"
      "t"
    ] "<C-/>" "Snacks.terminal()" "Terminal")
    (snackMode [
      "n"
      "t"
    ] "<C-_>" "Snacks.terminal()" "Terminal")
    (snackMode [
      "n"
      "t"
    ] "]]" "Snacks.words.jump(vim.v.count1)" "Next Reference")
    (snackMode [
      "n"
      "t"
    ] "[[" "Snacks.words.jump(-vim.v.count1)" "Prev Reference")

    # ── Snacks: buffers ──────────────────────────────────────────────────
    (snack "<leader>bb" "Snacks.picker.buffers()" "Switch Buffer")
    (snack "<leader>bd" "Snacks.bufdelete()" "Delete Buffer")
    (snack "<leader>bo" "Snacks.bufdelete.other()" "Delete Other Buffers")
    (snack "Q" "Snacks.bufdelete()" "Delete Buffer")

    # ── Snacks: diagnostics ──────────────────────────────────────────────
    (snack "<leader>dd" "Snacks.picker.diagnostics()" "Workspace Diagnostics")
    (snack "<leader>db" "Snacks.picker.diagnostics_buffer()" "Buffer Diagnostics")
    (snack "<leader>dq" "Snacks.picker.qflist()" "Quickfix List")
    (snack "<leader>dl" "Snacks.picker.loclist()" "Location List")

    # ── Snacks: files ────────────────────────────────────────────────────
    (snack "<leader>ff" "Snacks.picker.files()" "Find Files")
    (snack "<leader>fr" "Snacks.picker.recent()" "Recent Files")
    (snack "<leader>fc" ''Snacks.picker.files({ cwd = vim.fn.stdpath("config") })'' "Config Files")
    (snack "<leader>fg" "Snacks.picker.git_files()" "Git Files")
    (snack "<leader>fp" "Snacks.picker.projects()" "Projects")
    (snack "<leader>fR" "Snacks.rename.rename_file()" "Rename File")

    # ── Snacks: git ──────────────────────────────────────────────────────
    (snack "<leader>gg" "Snacks.lazygit()" "Lazygit")
    (snack "<leader>gl" "Snacks.picker.git_log()" "Log")
    (snack "<leader>gL" "Snacks.picker.git_log_line()" "Log (line)")
    (snack "<leader>gf" "Snacks.picker.git_log_file()" "Log (file)")
    (snack "<leader>gs" "Snacks.picker.git_status()" "Status")
    (snack "<leader>gS" "Snacks.picker.git_stash()" "Stash")
    (snack "<leader>gd" "Snacks.picker.git_diff()" "Diff (picker)")
    (snack "<leader>gc" "Snacks.picker.git_branches()" "Checkout Branch")
    (snackMode [
      "n"
      "v"
    ] "<leader>go" "Snacks.gitbrowse()" "Open in Browser")
    (snack "<leader>gi" "Snacks.picker.gh_issue()" "Issues")
    (snack "<leader>gI" ''Snacks.picker.gh_issue({ state = "all" })'' "Issues (all)")
    (snack "<leader>gp" "Snacks.picker.gh_pr()" "Pull Requests")
    (snack "<leader>gP" ''Snacks.picker.gh_pr({ state = "all" })'' "Pull Requests (all)")

    # ── Snacks: LSP ──────────────────────────────────────────────────────
    (snack "<leader>ls" "Snacks.picker.lsp_symbols()" "Document Symbols")
    (snack "<leader>lS" "Snacks.picker.lsp_workspace_symbols()" "Workspace Symbols")

    # ── Snacks: notifications ────────────────────────────────────────────
    (snack "<leader>nn" "Snacks.notifier.show_history()" "Notification History")
    (snack "<leader>nd" "Snacks.notifier.hide()" "Dismiss All")

    # ── Snacks: search ───────────────────────────────────────────────────
    (snack "<leader>sg" "Snacks.picker.grep()" "Grep")
    (snackMode [
      "n"
      "x"
    ] "<leader>sw" "Snacks.picker.grep_word()" "Word")
    (snack "<leader>sb" "Snacks.picker.lines()" "Buffer Lines")
    (snack "<leader>sB" "Snacks.picker.grep_buffers()" "Grep Buffers")
    (snack "<leader>sh" "Snacks.picker.help()" "Help")
    (snack "<leader>sm" "Snacks.picker.marks()" "Marks")
    (snack "<leader>sj" "Snacks.picker.jumps()" "Jumps")
    (snack "<leader>sk" "Snacks.picker.keymaps()" "Keymaps")
    (snack "<leader>sc" "Snacks.picker.commands()" "Commands")
    (snack "<leader>s:" "Snacks.picker.command_history()" "Command History")
    (snack "<leader>s/" "Snacks.picker.search_history()" "Search History")
    (snack "<leader>sr" "Snacks.picker.registers()" "Registers")
    (snack "<leader>sR" "Snacks.picker.resume()" "Resume Last")
    (snack "<leader>su" "Snacks.picker.undo()" "Undo History")
    (snack "<leader>sM" "Snacks.picker.man()" "Man Pages")
    (snack "<leader>si" "Snacks.picker.icons()" "Icons")

    # ── Snacks: UI ───────────────────────────────────────────────────────
    (snack "<leader>uC" "Snacks.picker.colorschemes()" "Colorschemes")
    (snack "<leader>uz" "Snacks.zen()" "Zen Mode")
    (snack "<leader>uZ" "Snacks.zen.zoom()" "Zoom")
    (snack "<leader>uN" ''
      Snacks.win({
        file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
        width = 0.6,
        height = 0.6,
        wo = {
          spell = false,
          wrap = false,
          signcolumn = "yes",
          statuscolumn = " ",
          conceallevel = 3,
        },
      })
    '' "Neovim News")

    # ── Snacks: windows ──────────────────────────────────────────────────
    (mk "<leader>wd" "<C-w>c" "Close Window")
    (mk "<leader>ws" "<C-w>s" "Split Horizontal")
    (mk "<leader>wv" "<C-w>v" "Split Vertical")
    (mk "<leader>ww" "<C-w>w" "Other Window")
    (mk "<leader>w=" "<C-w>=" "Equal Size")
    (snack "<leader>wm" "Snacks.zen.zoom()" "Maximize")

    # ── Snacks: goto ─────────────────────────────────────────────────────
    (snack "gd" "Snacks.picker.lsp_definitions()" "Definition")
    (snack "gD" "Snacks.picker.lsp_declarations()" "Declaration")
    (snack "gr" "Snacks.picker.lsp_references()" "References")
    (snack "gi" "Snacks.picker.lsp_implementations()" "Implementation")
    (snack "gy" "Snacks.picker.lsp_type_definitions()" "Type Definition")

    # ── Markdown ─────────────────────────────────────────────────────────
    (mk "<leader>mp" "<cmd>MarkdownPreviewToggle<cr>" "Markdown Preview")
    (mk "<leader>mr" "<cmd>RenderMarkdown toggle<cr>" "Render Markdown Toggle")

    # ── Trouble ──────────────────────────────────────────────────────────
    (mk "<leader>dt" "<cmd>Trouble diagnostics toggle<cr>" "Trouble (workspace)")
    (mk "<leader>dT" "<cmd>Trouble diagnostics toggle filter.buf=0<cr>" "Trouble (buffer)")
    (mk "<leader>dL" "<cmd>Trouble loclist toggle<cr>" "Location List")
    (mk "<leader>dQ" "<cmd>Trouble qflist toggle<cr>" "Quickfix List")
    (mk "<leader>lt" "<cmd>Trouble lsp toggle focus=false win.position=right<cr>"
      "LSP References (Trouble)"
    )
    (mk "<leader>lT" "<cmd>Trouble symbols toggle focus=false<cr>" "Symbols (Trouble)")

    # ── Notes ────────────────────────────────────────────────────────────
    (mk "<leader>jn" "<cmd>NoteNew<cr>" "New note in 0-Inbox")
  ];
}
