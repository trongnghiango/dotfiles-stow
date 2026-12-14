{
  config,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile."tmux/tmux.conf".source = ../../../tmux/.config/tmux/tmux.conf;
  xdg.configFile."lf".source = ../../../lf/.config/lf;
  xdg.configFile."nsxiv".source = ../../../nsxiv/.config/nsxiv;

  home.packages = with pkgs; [
    tmux
    lf
    nsxiv
  ];
}
