# Neovim bằng Nix (nixvim) cho NixOS + home-manager

> Môi trường dev/devops đầy đủ: xem [dev/README.md](dev/README.md).

Chuyển `nvim/.config/nvim` từ lazy.nvim/Mason sang **nixvim**: plugin, LSP,
formatter, linter, parser Treesitter và keymap đều do Nix khai báo. Không còn
`git clone` plugin, `:Lazy sync`, `:MasonInstall` hay `:TSUpdate` lúc chạy.

## Vì sao chọn nixvim?

NixOS không có module Neovim riêng. Có hai cách chính:

| Cách | Đặc điểm |
| --- | --- |
| `programs.neovim` của home-manager (nixpkgs) | Chính thức, không thêm flake input. Nhưng chỉ quản lý gói; cấu hình vẫn là Lua trong `extraConfigLua`. |
| **nixvim** | Chuyên cho khai báo Neovim bằng Nix. Có module home-manager/NixOS, option cho hàng trăm plugin, LSP, keymap, autocmd. |

Với yêu cầu "khai báo thuần Nix" và giữ parity, module này dùng
`inputs.nixvim.homeModules.nixvim`, gắn vào home-manager trong NixOS.

## Cấu trúc

```
flake.nix
nix/nvim/
├── default.nix     # bật nixvim, khai báo theme không có trong nixpkgs
├── options.nix     # vim.opt / vim.g / filetype
├── keymaps.nix     # toàn bộ keymap (core + plugin)
├── autocmds.nix    # autocmd (core, Treesitter, notes, theme reload)
├── plugins.nix     # plugin, settings, formatter, linter, theme
├── lsp.nix         # lsp.servers + lsp.keymaps + onAttach
├── tools.nix       # extraPackages: LSP, formatter, linter, CLI
└── files.nix       # Lua/ftplugin/doc còn lại, nạp qua extraFiles
```

Phần Lua còn lại là logic runtime không thể biểu diễn bằng option Nix:

- `lua/notes/*` — zettelkasten, đọc/ghi vault, index, wikilink.
- `ftplugin/{go,rust,zig,python}.lua` — user command theo buffer.
- `lua/utils/web_dev.lua` — command theo `package.json`.
- `lua/core/{clipboard,transparency}.lua` — chọn clipboard backend và xoá nền highlight.
- `lua/plugins/colorschemes.lua` — hàm `highlight_overrides.all(colors)` của catppuccin.
- `lua/plugins/python_dev.lua` — command Python, nạp lazy qua `FileType python`.

Chúng được khai báo trong `files.nix` bằng `programs.nixvim.extraFiles`, nên
vẫn nằm trong flake và không phụ thuộc `~/.config/nvim`.

## Dùng trong NixOS

Thêm flake này làm input:

```nix
{
  inputs.dotfiles.url = "github:trongnghiango/dotfiles-stow";
  inputs.dotfiles.inputs.nixpkgs.follows = "nixpkgs";

  outputs = { self, nixpkgs, home-manager, dotfiles, ... }: {
    nixosConfigurations.ka = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        home-manager.nixosModules.home-manager
        {
          home-manager.users.ka = {
            imports = [ dotfiles.homeManagerModules.nvim ];
            home.stateVersion = "26.11";
          };
        }
      ];
    };
  };
}
```

Hoặc home-manager standalone:

```nix
{
  imports = [ inputs.dotfiles.homeManagerModules.nvim ];
}
```

Module tự đặt `programs.nixvim.enable = true`, `defaultEditor = true`,
`viAlias = true`, `vimAlias = true`.

Áp dụng:

```bash
sudo nixos-rebuild switch --flake .#ka
# hoặc
home-manager switch --flake .#ka
```

Kiểm tra:

```bash
nix flake check
nvim --headless "+checkhealth" +qa
```

## Điểm khác so với config cũ

- **Không còn Mason.** LSP server, formatter, linter lấy từ `nixpkgs` qua
  `lsp.servers.*.package` và `extraPackages` trong `tools.nix`.
- **Không còn lazy.nvim.** Mọi plugin được nạp từ Nix. Muốn lazy-load thì bật
  `plugins.lz-n` và thêm `lazyLoad` cho từng plugin.
- **Treesitter parser** do `plugins.treesitter.grammarPackages` quyết định,
  không chạy `:TSUpdate`.
- **Theme** có trong nixpkgs dùng `colorschemes.*`; theme không có
  (`yukinord`, `forest-night`, `aether`, `ethereal`, `hackerman`,
  `vantablack`, `white`, `flexoki`, `ashen`, `retro-82`, `lumon`,
  `matteblack`, `vscode-diff`) là flake input pin đúng commit trong
  `lazy-lock.json`.
- **Catppuccin** vẫn dùng nguyên hàm `highlight_overrides` gốc; Nix bật
  package nhưng không gọi setup để tránh chạy hai lần.

## Thêm tool còn thiếu

Một số linter cũ chưa có trong `tools.nix` vì tên package khác hoặc không có
trong nixpkgs (`eslint_d`, `jsonlint`, `htmlhint`, `stylelint`, `phpstan`,
`erb_lint`, `checkmake`, `tfsec`). nvim-lint tự bỏ qua linter không có trên
`PATH`. Thêm vào `extraPackages` khi cần:

```nix
programs.nixvim.extraPackages = with pkgs; [
  nodePackages.eslint_d
  nodePackages.jsonlint
];
```

`intelephense` (PHP LSP) không được bật vì package là **unfree**. Nếu chấp nhận:

```nix
nixpkgs.config.allowUnfree = true;

programs.nixvim = {
  extraPackages = [ pkgs.intelephense ];
  lsp.servers.intelephense.enable = true;
};
```

## Ghi chú

- Flake dùng nhánh `nixos-26.11` cho cả `nixpkgs` và `nixvim`; đổi cả hai cùng
  lúc khi lên bản NixOS mới.
- `nixvim` tự pin nixpkgs riêng. Không thêm `inputs.nixvim.inputs.nixpkgs.follows`
  để tránh cảnh báo lệch phiên bản.
- Không commit `flake.lock` nếu repo chưa từng dùng flake; chạy
  `nix flake lock` một lần để tạo.
