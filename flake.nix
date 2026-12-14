{
  description = "dotfiles-stow — Neovim (nixvim) plus reproducible dev/devops toolboxes";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.11";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Themes that are not packaged in nixpkgs/nixvim. Pinned to the same
    # commits as nvim/.config/nvim/lazy-lock.json.
    yukinord = {
      url = "github:adibhanna/yukinord.nvim/baa6d12e2b5d5be5618c67fb5835b35f0ab205ec";
      flake = false;
    };
    forest-night = {
      url = "github:adibhanna/forest-night.nvim/d4cbe768d5044c06fbb9c0987d0518bac2699aae";
      flake = false;
    };
    aether = {
      url = "github:bjarneo/aether.nvim/02af9ba1ef9d6f136a6b20404d39f2a4e3857e16";
      flake = false;
    };
    ethereal = {
      url = "github:bjarneo/ethereal.nvim/a0ec73332e537228981b6a4f465cef82bb3e1d36";
      flake = false;
    };
    hackerman = {
      url = "github:bjarneo/hackerman.nvim/d7699ce7639686b8f3a5ae108b496a32ee5c076d";
      flake = false;
    };
    vantablack = {
      url = "github:bjarneo/vantablack.nvim/8a05ea96343914f1001e937b4fa7d9d44b51d221";
      flake = false;
    };
    white = {
      url = "github:bjarneo/white.nvim/e3c3c3cc4b943b521032299e4f9b0d84a02e06d1";
      flake = false;
    };
    flexoki = {
      url = "github:kepano/flexoki-neovim/c3e2251e813d29d885a7cbbe9808a7af234d845d";
      flake = false;
    };
    ashen = {
      url = "github:ficcdaf/ashen.nvim/bfb04bd50b69d863469b2deb9fb361cf0d945ba7";
      flake = false;
    };
    retro-82 = {
      url = "github:OldJobobo/retro-82.nvim/41b8c42ed0099eb43824903ef606a6b051d33505";
      flake = false;
    };
    lumon = {
      url = "github:omacom-io/lumon.nvim/f8ce95213e57b379089da23abc36a1fc39936b63";
      flake = false;
    };
    matteblack = {
      url = "github:tahayvr/matteblack.nvim/a8a039f5d6189b28d76fa0221e64965efec7e996";
      flake = false;
    };
    vscode-diff = {
      url = "github:esmuellert/vscode-diff.nvim/7608f3b436ce1f84a4888f75e53079caa981a2e9";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      homeManagerModules.default = import ./nix/nvim { inherit inputs; };
      homeManagerModules.nvim = self.homeManagerModules.default;
      homeManagerModules.dev = import ./nix/dev/home.nix { inherit self; };
      nixosModules.dev = import ./nix/dev/nixos.nix { inherit self; };

      nixosConfigurations.thinkbox = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          home-manager.nixosModules.home-manager
          inputs.sops-nix.nixosModules.sops
          ./nix/hosts/thinkbox
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.ka = {
              imports = [
                self.homeManagerModules.default
                (import ./nix/dev/home.nix { inherit self; })
                ./nix/modules/home/shell.nix
                ./nix/modules/home/terminal.nix
                ./nix/modules/home/desktop.nix
                ./nix/modules/home/git.nix
                ./nix/modules/home/session.nix
                ./nix/modules/home/theme.nix
              ];
              home = {
                username = "ka";
                homeDirectory = "/home/ka";
                stateVersion = "26.11";
              };
              devEnv = {
                enable = true;
                profile = "dev";
              };
            };
          }
        ];
      };

      packages = forAllSystems (
        pkgs:
        (import ./nix/dev {
          inherit pkgs;
          lib = nixpkgs.lib;
        }).packages
        // {
          dwm = pkgs.callPackage ./nix/packages/dwm { };
          dwmblocks = pkgs.callPackage ./nix/packages/dwmblocks { };
          st = pkgs.callPackage ./nix/packages/st { };
          ka-clipd = pkgs.callPackage ./nix/packages/ka-clipd { };
          remaps = pkgs.callPackage ./nix/packages/remaps { };
          setbg = pkgs.callPackage ./nix/packages/setbg { };
          shot = pkgs.callPackage ./nix/packages/shot { };
          record = pkgs.callPackage ./nix/packages/record { };
          ka-night = pkgs.callPackage ./nix/packages/ka-night { };
        }
      );

      devShells = forAllSystems (
        pkgs:
        (import ./nix/dev {
          inherit pkgs;
          lib = nixpkgs.lib;
        }).devShells
      );

      # Evaluating the package derivation forces every nixvim option and
      # catches typos without building neovim itself.
      checks = forAllSystems (
        pkgs:
        let
          hm = home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
              self.homeManagerModules.default
              {
                home = {
                  username = "nixvim-check";
                  homeDirectory = "/home/nixvim-check";
                  stateVersion = "26.11";
                };
              }
            ];
          };
          hmDev = home-manager.lib.homeManagerConfiguration {
            inherit pkgs;
            modules = [
              self.homeManagerModules.dev
              {
                home = {
                  username = "nixvim-check";
                  homeDirectory = "/home/nixvim-check";
                  stateVersion = "26.11";
                };
                devEnv = {
                  enable = true;
                  profile = "devops";
                };
              }
            ];
          };
        in
        {
          nixvim-eval = builtins.seq hm.config.programs.nixvim.build.package.drvPath (
            pkgs.runCommand "nixvim-eval" { } "touch $out"
          );
          toolbox-eval =
            builtins.seq
              (import ./nix/dev {
                inherit pkgs;
                lib = nixpkgs.lib;
              }).packages.toolbox-full.drvPath
              (pkgs.runCommand "toolbox-eval" { } "touch $out");
          dev-env-eval = builtins.seq (map (p: p.drvPath) hmDev.config.home.packages) (
            pkgs.runCommand "dev-env-eval" { } "touch $out"
          );
        }
        // nixpkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
          nixos-eval = builtins.seq self.nixosConfigurations.thinkbox.config.system.build.toplevel.drvPath (
            pkgs.runCommand "nixos-eval" { } "touch $out"
          );
        }
      );

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
