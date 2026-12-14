{
  config,
  lib,
  pkgs,
  ...
}:
{
  # ThinkPad T480 / Intel UHD 620.
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libva
      libva-utils
    ];
  };

  services.libinput.enable = true;
  hardware.bluetooth.enable = true;

  services.tlp.enable = true;
  services.thermald.enable = true;
  powerManagement.cpuFreqGovernor = "powersave";

  # ThinkPad battery charge thresholds: start 75%, stop 80%.
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", KERNEL=="BAT[0-9]", ATTR{charge_control_start_threshold}="75", ATTR{charge_control_end_threshold}="80"
  '';

  boot.kernelModules = [ "thinkpad_acpi" ];
}
