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
    windowManager.dwm = {
      enable = true;
      package = pkgs.callPackage ../../packages/dwm { };
    };
  };

  # Custom dwm/dwmblocks from this repo, not the nixpkgs defaults.
  environment.systemPackages = with pkgs; [
    (pkgs.callPackage ../../packages/dwm { })
    (pkgs.callPackage ../../packages/dwmblocks { })
    (pkgs.callPackage ../../packages/st { })
    (pkgs.callPackage ../../packages/setbg { })
    (pkgs.callPackage ../../packages/shot { })
    (pkgs.callPackage ../../packages/record { })
    (pkgs.callPackage ../../packages/ka-night { })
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
