{
  lib,
  pkgs,
  ...
}:
{
  programs.nixvim.extraPackages = lib.filter (p: p != null) [
    # Core CLI used by the picker, git UI and shell tools.
    pkgs.ripgrep
    pkgs.fd
    pkgs.lazygit
    pkgs.gnumake
    pkgs.nodejs

    # Language servers. nixvim already wires the package for each enabled
    # server; these keep the binaries on PATH for :! and external tools.
    (pkgs.lua-language-server or null)
    (pkgs.typescript-language-server or null)
    (pkgs.pyright or null)
    (pkgs.bash-language-server or null)
    (pkgs.vscode-json-languageserver or null)
    (pkgs.yaml-language-server or null)
    (pkgs.vscode-css-languageserver or null)
    (pkgs.vscode-html-languageserver or null)
    (pkgs.gopls or null)
    (pkgs.zls or null)
    (pkgs.rust-analyzer or null)

    # Toolchains.
    pkgs.go
    pkgs.rustc
    pkgs.cargo
    pkgs.rustfmt
    pkgs.zig
    pkgs.python3
    pkgs.php
    (pkgs.composer or null)

    # Formatters.
    pkgs.stylua
    pkgs.prettier
    pkgs.black
    pkgs.isort
    pkgs.shfmt
    (pkgs.gotools or null)
    pkgs.pint

    # Linters.
    pkgs.golangci-lint
    (pkgs.luaPackages.luacheck or null)
    pkgs.shellcheck
    pkgs.markdownlint-cli
    pkgs.yamllint
    pkgs.ruff
    pkgs.mypy
    pkgs.phpstan
    (pkgs.rubyPackages.rubocop or null)
    (pkgs.rubyPackages.erb_lint or null)
    (pkgs.clippy or null)
    (pkgs.hadolint or null)
    (pkgs.tflint or null)
    (pkgs.sqlfluff or null)
    (pkgs.buf or null)
    (pkgs.cppcheck or null)
    (pkgs.cpplint or null)
    (pkgs.checkmake or null)

    # Clipboard bridges, image/markdown extras.
    pkgs.wl-clipboard
    pkgs.xclip
    pkgs.imagemagick
    pkgs.ghostscript
    (pkgs.tectonic or null)
  ];
}
