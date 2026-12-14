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
  xdg.configFile."x11".source = ../../../x11/.config/x11;
  home.file.".xprofile".source = ../../../x11/.xprofile;

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.local/bin/dmenu-scripts"
    "$HOME/Applications/bin"
  ];
}
