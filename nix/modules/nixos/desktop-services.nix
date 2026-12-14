{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.dconf.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = true;
}
