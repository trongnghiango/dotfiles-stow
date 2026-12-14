{
  config,
  lib,
  pkgs,
  ...
}:
let
  dwmblocks = pkgs.callPackage ../../packages/dwmblocks { };
  ka-clipd = pkgs.callPackage ../../packages/ka-clipd { };
  remaps = pkgs.callPackage ../../packages/remaps { };
in
{
  xdg.configFile."x11/xresources".source = ../../../x11/.config/x11/xresources;
  xdg.configFile."x11/xprofile".source = ../../../x11/.config/x11/xprofile;
  home.file.".xprofile".source = ../../../x11/.xprofile;

  home.file.".config/x11/xinitrc" = {
    executable = true;
    text = ''
      #!/bin/sh
      # Minimal NixOS X session. Daemons are systemd user services.
      [ -f "$HOME/.config/x11/xprofile" ] && . "$HOME/.config/x11/xprofile"

      if command -v xrdb >/dev/null 2>&1 && [ -f "$HOME/.config/x11/xresources" ]; then
        xrdb -merge "$HOME/.config/x11/xresources" || true
      fi
      command -v xrandr >/dev/null 2>&1 && xrandr --auto || true
      command -v xset >/dev/null 2>&1 && xset dpms 600 900 1200 || true

      if command -v dbus-update-activation-environment >/dev/null 2>&1; then
        dbus-update-activation-environment --systemd --all || true
      fi
      if command -v systemctl >/dev/null 2>&1; then
        systemctl --user import-environment DISPLAY XAUTHORITY || true
        systemctl --user start dwm-session.target || true
      fi

      exec dwm
    '';
  };

  systemd.user.targets.dwm-session = {
    Unit.Description = "dwm graphical session";
  };

  systemd.user.services = {
    dunst = {
      Unit = {
        Description = "Dunst notification daemon";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.dunst}/bin/dunst";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    picom = {
      Unit = {
        Description = "Picom compositor";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.picom}/bin/picom";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    udiskie = {
      Unit = {
        Description = "Udiskie removable media automount";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.udiskie}/bin/udiskie";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    fcitx5 = {
      Unit = {
        Description = "Fcitx5 input method";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${pkgs.fcitx5}/bin/fcitx5";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    dwmblocks = {
      Unit = {
        Description = "dwmblocks status bar";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${dwmblocks}/bin/dwmblocks";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    ka-clipd = {
      Unit = {
        Description = "Ka clipboard daemon";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        ExecStart = "${ka-clipd}/bin/ka-clipd";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };

    remaps = {
      Unit = {
        Description = "X11 key remaps";
        PartOf = [ "dwm-session.target" ];
        After = [ "dwm-session.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${remaps}/bin/remaps";
        RemainAfterExit = true;
      };
      Install.WantedBy = [ "dwm-session.target" ];
    };
  };
}
