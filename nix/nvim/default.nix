{
  inputs,
}:
{
  lib,
  pkgs,
  ...
}:
let
  themeFromInput =
    name: input:
    pkgs.vimUtils.buildVimPlugin {
      inherit name;
      src = inputs.${input};
    };
in
{
  imports = [
    inputs.nixvim.homeModules.nixvim

    ./options.nix
    ./keymaps.nix
    ./autocmds.nix
    ./plugins.nix
    ./lsp.nix
    ./tools.nix
    ./files.nix
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    nixpkgs.source = pkgs.path;
    viAlias = true;
    vimAlias = true;

    # Nix manages every plugin. Nothing is fetched at runtime: no lazy.nvim,
    # no Mason, no :TSUpdate.
    extraPlugins = [
      # Themes present in nixpkgs but without a nixvim module.
      pkgs.vimPlugins.nordic-nvim
      pkgs.vimPlugins.miasma-nvim
      pkgs.vimPlugins.monokai-pro-nvim

      # Themes absent from nixpkgs: sourced from the pinned flake inputs.
      (themeFromInput "yukinord.nvim" "yukinord")
      (themeFromInput "forest-night.nvim" "forest-night")
      (themeFromInput "aether.nvim" "aether")
      (themeFromInput "ethereal.nvim" "ethereal")
      (themeFromInput "hackerman.nvim" "hackerman")
      (themeFromInput "vantablack.nvim" "vantablack")
      (themeFromInput "white.nvim" "white")
      (themeFromInput "flexoki" "flexoki")
      (themeFromInput "ashen.nvim" "ashen")
      (themeFromInput "retro-82.nvim" "retro-82")
      (themeFromInput "lumon.nvim" "lumon")
      (themeFromInput "matteblack.nvim" "matteblack")

      # Keep the VSCode-style diff viewer used by :CodeDiff.
      (pkgs.vimUtils.buildVimPlugin {
        name = "vscode-diff.nvim";
        src = inputs.vscode-diff;
      })
    ];
  };
}
