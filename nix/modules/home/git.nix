{
  config,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile."git/config".source = ../../../git/.config/git/config;
  xdg.configFile."git/ignore".source = ../../../git/.config/git/ignore;
}
