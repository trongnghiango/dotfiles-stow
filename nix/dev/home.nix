{ self }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.devEnv;
  system = pkgs.stdenv.hostPlatform.system;
  pkg = self.packages.${system}.${"toolbox-${cfg.profile}"};
in
{
  options.devEnv = {
    enable = lib.mkEnableOption "the dotfiles dev/devops toolbox";
    profile = lib.mkOption {
      type = lib.types.enum [
        "core"
        "dev"
        "devops"
        "cloud"
        "full"
      ];
      default = "dev";
      description = "Toolbox profile to install into the home profile.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkg ];

    programs.direnv = {
      enable = lib.mkDefault true;
      nix-direnv.enable = lib.mkDefault true;
    };
  };
}
