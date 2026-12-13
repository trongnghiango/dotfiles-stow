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
      description = "Toolbox profile to install system-wide.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkg ];
  };
}
