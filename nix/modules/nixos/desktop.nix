{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.xserver = {
    enable = true;
    xkb.layout = "us";
    dpi = 141;
    videoDrivers = [ "modesetting" ];

    displayManager.startx.enable = true;
    windowManager.dwm.enable = true;
  };

  # Temporary: the custom dwm/dwmblocks packages replace these in Phase 5.
  environment.systemPackages = with pkgs; [
    xrandr
    xsetroot
    xrdb
    xclip
    maim
    slop
    brightnessctl
    libnotify
  ];
}
