{ pkgs, lib }:
let
  tools = import ./tools.nix { inherit pkgs; };

  slim = lib.unique (
    with pkgs;
    [
      git
      jq
      yq-go
      curl
      ripgrep
      fd
      fzf
      tmux
      sops
      age
      kubectl
      kubernetes-helm
      opentofu
      trivy
    ]
  );

  core = lib.unique tools.core;

  dev = lib.unique (core ++ tools.dev ++ tools.quality);

  devops = lib.unique (
    core
    ++ tools.containers
    ++ tools.kubernetes
    ++ tools.iac
    ++ tools.security
    ++ tools.observability
    ++ tools.data
    ++ tools.nix
    ++ tools.quality
  );

  cloud = lib.unique (core ++ tools.cloud);

  full = lib.unique (
    core
    ++ tools.dev
    ++ tools.containers
    ++ tools.kubernetes
    ++ tools.iac
    ++ tools.cloud
    ++ tools.security
    ++ tools.observability
    ++ tools.data
    ++ tools.nix
    ++ tools.quality
  );

  mkToolbox =
    name: paths:
    pkgs.buildEnv {
      inherit name;
      paths = lib.unique paths;
      pathsToLink = [
        "/bin"
        "/lib"
        "/libexec"
        "/man"
        "/share"
      ];
      # Several tools ship the same generic file name (LICENSE, README, ...).
      # Bin collisions are still deterministic: the first path wins.
      ignoreCollisions = true;
    };

  mkShell =
    name: paths:
    pkgs.mkShell {
      inherit name;
      packages = lib.unique paths;
      shellHook = ''
        export DEV_ENV_PROFILE="${name}"
        echo "[dev-env] profile=${name}; run 'nix develop' per project." >&2
      '';
    };
in
{
  packages = {
    toolbox-slim = mkToolbox "dev-toolbox-slim" slim;
    toolbox-core = mkToolbox "dev-toolbox-core" core;
    toolbox-dev = mkToolbox "dev-toolbox-dev" dev;
    toolbox-devops = mkToolbox "dev-toolbox-devops" devops;
    toolbox-cloud = mkToolbox "dev-toolbox-cloud" cloud;
    toolbox-full = mkToolbox "dev-toolbox-full" full;
  };

  devShells = {
    default = mkShell "dev" dev;
    slim = mkShell "slim" slim;
    minimal = mkShell "minimal" core;
    dev = mkShell "dev" dev;
    devops = mkShell "devops" devops;
    cloud = mkShell "cloud" cloud;
    full = mkShell "full" full;
  };
}
