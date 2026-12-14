{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Host key already exists on a NixOS install; sops-nix can derive an age key
  # from it. Add secrets/thinkbox.yaml and sops.secrets entries when needed.
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  environment.systemPackages = with pkgs; [
    sops
    age
    ssh-to-age
  ];
}
