{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.file.".zshenv".text = ''
    export ZDOTDIR="$HOME/.config/zsh"
  '';

  xdg.configFile."zsh".source = ../../../zsh/.config/zsh;
  xdg.configFile."shell".source = ../../../shell/.config/shell;

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/bin/dmenu-scripts"
    "$HOME/Applications/bin"
  ];
}
