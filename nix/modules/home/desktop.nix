{
  config,
  lib,
  pkgs,
  ...
}:
{
  xdg.configFile."rofi/config.rasi".source = ../../../rofi/.config/rofi/config.rasi;
  xdg.configFile."rofi/gruvbox-vintage.rasi".source = ../../../rofi/.config/rofi/gruvbox-vintage.rasi;
  xdg.configFile."rofi/handlers.rasi".source = ../../../rofi/.config/rofi/handlers.rasi;
  xdg.configFile."rofi/launcher.rasi".source = ../../../rofi/.config/rofi/launcher.rasi;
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
