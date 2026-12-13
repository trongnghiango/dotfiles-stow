let
  cfg = ../../nvim/.config/nvim;
in
{
  programs.nixvim.extraFiles = {
    # ── Custom runtime Lua ────────────────────────────────────────────────
    "lua/core/clipboard.lua".source = cfg + "/lua/core/clipboard.lua";
    "lua/core/transparency.lua".source = cfg + "/lua/core/transparency.lua";
    "lua/core/utils.lua".source = cfg + "/lua/core/utils.lua";
    "lua/utils/web_dev.lua".source = cfg + "/lua/utils/web_dev.lua";

    # The catppuccin highlight_overrides function is kept verbatim: Nix
    # cannot express a function that receives the resolved palette.
    "lua/custom/colorschemes.lua".source = cfg + "/lua/plugins/colorschemes.lua";

    # ── Local notes plugin (zettelkasten) ────────────────────────────────
    "lua/notes/init.lua".source = cfg + "/lua/notes/init.lua";
    "lua/notes/daily.lua".source = cfg + "/lua/notes/daily.lua";
    "lua/notes/frontmatter.lua".source = cfg + "/lua/notes/frontmatter.lua";
    "lua/notes/index.lua".source = cfg + "/lua/notes/index.lua";
    "lua/notes/links.lua".source = cfg + "/lua/notes/links.lua";
    "lua/notes/picker.lua".source = cfg + "/lua/notes/picker.lua";
    "lua/notes/slug.lua".source = cfg + "/lua/notes/slug.lua";
    "lua/notes/vault.lua".source = cfg + "/lua/notes/vault.lua";

    # Python commands: the file is a lazy.nvim spec, loaded on demand by the
    # FileType autocmd in autocmds.nix.
    "lua/plugins/python_dev.lua".source = cfg + "/lua/plugins/python_dev.lua";

    # ── ftplugin: language-specific commands ─────────────────────────────
    "ftplugin/go.lua".source = cfg + "/ftplugin/go.lua";
    "ftplugin/rust.lua".source = cfg + "/ftplugin/rust.lua";
    "ftplugin/zig.lua".source = cfg + "/ftplugin/zig.lua";
    "ftplugin/python.lua".source = cfg + "/ftplugin/python.lua";
    "ftplugin/javascript.lua".source = cfg + "/ftplugin/javascript.lua";
    "ftplugin/javascriptreact.lua".source = cfg + "/ftplugin/javascriptreact.lua";
    "ftplugin/typescript.lua".source = cfg + "/ftplugin/typescript.lua";
    "ftplugin/typescriptreact.lua".source = cfg + "/ftplugin/typescriptreact.lua";

    # ── Help tags ────────────────────────────────────────────────────────
    "doc/go.txt".source = cfg + "/doc/go.txt";
    "doc/rust.txt".source = cfg + "/doc/rust.txt";
    "doc/zig.txt".source = cfg + "/doc/zig.txt";
  };
}
