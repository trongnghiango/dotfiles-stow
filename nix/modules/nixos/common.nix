{
  config,
  lib,
  pkgs,
  ...
}:
{
  time.timeZone = "Asia/Ho_Chi_Minh";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  services.fwupd.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.ka = {
    isNormalUser = true;
    description = "Ka";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "storage"
      "render"
    ];
    shell = pkgs.zsh;
    # Bootstrap only. Change immediately after the first login with `passwd`.
    initialPassword = "changeme";
  };

  programs.zsh.enable = true;
  environment.shells = [ pkgs.zsh ];
  security.sudo.wheelNeedsPassword = true;

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    vim
    htop
    pciutils
    usbutils
    file
    unzip
  ];
}
