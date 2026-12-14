{
  config,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile."rofi".source = ../../../rofi/.config/rofi;
  xdg.configFile."picom/picom.conf".source = ../../../picom/.config/picom/picom.conf;
  xdg.configFile."dunst/dunstrc".source = ../../../dunst/.config/dunst/dunstrc;

  xdg.configFile."gtk-3.0/settings.ini".source = ../../../gtk/.config/gtk-3.0/settings.ini;
  xdg.configFile."gtk-4.0/settings.ini".source = ../../../gtk/.config/gtk-4.0/settings.ini;

  xdg.configFile."brave-flags.conf".source = ../../../brave/.config/brave-flags.conf;
  xdg.configFile."opencode".source = ../../../opencode/.config/opencode;
  xdg.dataFile."applications".source = ../../../desktop/.local/share/applications;

  xdg.configFile."mpd".source = ../../../media/.config/mpd;
  xdg.configFile."mpv".source = ../../../media/.config/mpv;
  xdg.configFile."ncmpcpp".source = ../../../media/.config/ncmpcpp;

  home.packages = with pkgs; [
    rofi
    picom
    dunst
    mpv
    ncmpcpp
    mpc
  ];
}
