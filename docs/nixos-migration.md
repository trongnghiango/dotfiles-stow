# NixOS migration plan

Branch: `feature/nixos`. Nguồn cũ: `main` (stow) giữ nguyên để rollback.

## Inventory

| Stow package | Đích NixOS | Cách |
| --- | --- | --- |
| `nvim` | `nix/nvim` | nixvim, đã xong |
| `dev` (toolbox) | `nix/dev` | home-manager, đã xong |
| `zsh`, `shell` | `nix/modules/home/shell.nix` | `programs.zsh`, `home.sessionVariables` |
| `git` | `programs.git` | option |
| `tmux`, `lf`, `nsxiv`, `rofi`, `picom`, `dunst`, `gtk`, `opencode`, `brave` | `nix/modules/home/*` | `xdg.configFile` |
| `desktop` | `xdg.mimeApps`, `xdg.userDirs` | option |
| `media` | home config + service | `services.mpd` nếu cần |
| `pipewire`, `input-method`, `fontconfig` | `nix/modules/nixos/*` | module hệ thống |
| `x11` | `nix/modules/nixos/desktop.nix` | `services.xserver`, systemd user |
| `hardware` | `nix/hosts/thinkbox`, `nix/modules/nixos/hardware-thinkpad.nix` | host module, udev |
| `theme` | `nix/modules/home/theme.nix` + `assets/` | option + activation |
| `suckless` | `nix/packages/*` | derivation |
| `scripts` | `nix/packages/scripts` | `writeShellApplication` |
| `yay`, `pkgs` | — | xóa khỏi NixOS branch |
| `docs`, `tests` | giữ repo | không phải runtime config |

## Phase status

- [x] Phase 0 — inventory, baseline
- [x] Phase 1 — host skeleton, common/hardware/audio, flake `nixosConfigurations`
- [x] Phase 2 — fonts, input method, desktop services, power/udev
- [x] Phase 3 — X11 + dwm; dwmblocks/dunst/picom/udiskie/fcitx5/ka-clipd/remaps qua systemd user
- [ ] Phase 4 — shell/terminal/desktop initial mapping done; mime/user-dirs/services pending
- [ ] Phase 5 — dwm/dwmblocks/st/ka-clipd/remaps/setbg/shot packaged; remaining scripts pending
- [x] Phase 6 — declarative theme (xresources, rofi, dunst, GTK), rebuild-only
- [ ] Phase 7 — cutover
- [ ] Phase 8 — GC/optimise + GitHub Actions flake check; sops pending

## Quyết định

- Host: `thinkbox` (Lenovo ThinkPad T480, UEFI, LUKS + btrfs).
- Audio: PipeWire (T480).
- Display: X11 + dwm, `startx`; daemon chuyển sang systemd user service.
- Theme: rebuild-only, `theme.name`; hot-switch là ngoại lệ.
- Secrets: `sops-nix`/`agenix` ở phase 8; không commit key.
- Stow chỉ bị xóa sau khi phase 7 ổn định.

## Rollback

- `main` + tag `stow-legacy`.
- Mỗi phase một commit trên `feature/nixos`.
- `nixos-rebuild switch --rollback` hoặc chọn generation cũ.
