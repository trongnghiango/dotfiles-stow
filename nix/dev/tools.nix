# Curated package sets for the dev/devops toolbox.
#
# Every attribute name below was evaluated against the pinned nixpkgs in
# flake.lock. Packages that are unfree (terraform, vault, packer) or missing
# (checkov, staticcheck, vercel) are intentionally replaced or omitted.
{ pkgs }:
let
  inherit (pkgs) beamPackages luaPackages phpPackages;
in
{
  # ── Core CLI: shell, git, search, network, backup, files ───────────────
  core = with pkgs; [
    git
    gh
    glab
    ripgrep
    fd
    fzf
    bat
    eza
    zoxide
    jq
    yq-go
    delta
    lazygit
    tmux
    zellij
    direnv
    nix-direnv
    just

    curl
    wget
    httpie
    xh
    grpcurl
    websocat
    socat
    inetutils
    nmap
    tcpdump
    mtr
    dnsutils
    whois
    openssl
    openssh
    mosh
    sshfs
    rsync
    rclone
    restic
    borgbackup
    aria2

    age
    sops
    gnupg
    pass

    unzip
    zip
    xz
    zstd
    p7zip
    file
    which
    psmisc
    util-linux
    coreutils
    findutils
    gnugrep
    gnused
    gawk
    less
    man-db

    glow
    pandoc
    poppler-utils
    imagemagick
    graphviz
    plantuml
    asciinema

    btop
    htop
    ncdu
    dust
    duf
    procs
    bottom
    tree
    lsof
    sysstat
    iotop
    strace
    ltrace
    gdb
    valgrind
    bpftrace
    hyperfine
    procps
    entr

    starship
    atuin
    carapace
    tealdeer
    hexyl
    bandwhich
    dog
    doggo
    curlie
    termshark
    wireshark-cli
    iftop
    nethogs
    speedtest-cli
  ];

  # ── Languages, compilers, LSP and Nix tooling ───────────────────────────
  dev =
    (with pkgs; [
      nodejs
      pnpm
      yarn
      bun
      deno

      python3
      uv
      poetry
      pipx
      ruff
      mypy
      black
      isort

      go
      gopls
      gotools
      golangci-lint

      rustc
      cargo
      rustfmt
      clippy
      rust-analyzer

      zig
      zls

      php
      phpstan
      ruby
      bundler
      rubocop

      jdk21
      gradle
      maven
      kotlin
      scala
      sbt

      lua5_1
      luajit
      luarocks
      lua-language-server
      stylua

      dotnet-sdk
      dart
      cabal-install
      stack
      ocaml
      dune
      opam

      gcc
      clang
      clang-tools
      llvm
      cmake
      gnumake
      pkg-config
      ninja
      meson
      autoconf
      automake
      libtool
      bison
      flex
      gperf
      re2c
      ccache
      sccache
      bear
      rr

      nil
      nixd
      nixfmt
      statix
      deadnix
      alejandra

      terraform-ls
      ansible-language-server
      buf
      protolint
      openapi-generator-cli
      hurl
      spectral
    ])
    ++ [
      phpPackages.composer
      luaPackages.luacheck
      pkgs.protobuf
      beamPackages.elixir
      beamPackages.erlang
    ];

  # ── Containers and Kubernetes ───────────────────────────────────────────
  containers = with pkgs; [
    docker-client
    docker-compose
    podman
    buildah
    skopeo
    dive
    nerdctl
    cni-plugins
    runc
    crun
    slirp4netns
    fuse-overlayfs
    shadow
    cri-tools
  ];

  kubernetes = with pkgs; [
    kubectl
    kubectx
    k9s
    kubernetes-helm
    kustomize
    kind
    minikube
    k3d
    talosctl
    argocd
    fluxcd
    stern
    kubeseal
    velero
    kubeconform
    kube-linter
    kubectl-tree
    kubectl-neat
    helmfile
    helm-docs
    kubent
    popeye
    kubescape
    kube-bench
    kubesec
    polaris
  ];

  # ── Infrastructure as code ──────────────────────────────────────────────
  # OpenTofu replaces Terraform: same workflow, MPL-2.0 instead of BUSL.
  iac = with pkgs; [
    opentofu
    terragrunt
    tflint
    terraform-docs
    terraform-ls
    ansible
    ansible-lint
    pulumi
    kustomize
    helmfile
  ];

  # ── Cloud providers (optional profile) ─────────────────────────────────
  cloud = with pkgs; [
    awscli2
    azure-cli
    google-cloud-sdk
    oci-cli
    doctl
    flyctl
    hcloud
    vultr-cli
    linode-cli
    wrangler
    aws-sam-cli
    supabase-cli
  ];

  # ── Supply chain, secrets and scanners ─────────────────────────────────
  security = with pkgs; [
    trivy
    cosign
    syft
    grype
    crane
    regctl
    gitleaks
    trufflehog
    semgrep
    hadolint
    shellcheck
    shfmt
    tfsec

    nuclei
    httpx
    subfinder
    amass
    ffuf
    gobuster
    nikto
    sqlmap

    bandit
    pip-audit
    cargo-audit
    cargo-deny
    osv-scanner
    conftest
    open-policy-agent

    openbao
    ssh-to-age
    step-cli
    cfssl
    mkcert
  ];

  # ── Observability, load and gRPC/API testing ───────────────────────────
  observability = with pkgs; [
    prometheus
    prometheus-alertmanager
    otel-cli
    k6
    vegeta
    hey
    wrk
    oha
    bombardier
    ghz
    evans
    grpcui
  ];

  # ── Databases, queues and data CLIs ─────────────────────────────────────
  data = with pkgs; [
    postgresql
    mariadb.client
    redis
    mongosh
    sqlite
    duckdb
    kcat
    natscli
    kafkactl
    etcd
    mc
    pgcli
    mycli
    litecli
    usql
    flyway
    q
    visidata
  ];

  # ── Nix operations ──────────────────────────────────────────────────────
  nix = with pkgs; [
    nix-tree
    nix-diff
    nvd
    nh
    cachix
    nix-prefetch-git
    nurl
    nix-output-monitor
  ];

  # ── Code quality ────────────────────────────────────────────────────────
  quality = with pkgs; [
    actionlint
    shellcheck
    shfmt
    hadolint
    revive
    govulncheck
    gosec
    go-tools
    regal
    redocly
    newman
    yamllint
    markdownlint-cli
    prettier
  ];
}
