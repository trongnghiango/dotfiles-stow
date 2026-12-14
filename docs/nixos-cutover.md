# NixOS cutover — thinkbox

Chỉ chạy sau khi `nix flake check` và `nixos-rebuild build-vm` pass.

## 0. Chuẩn bị

```bash
git status                     # phải sạch
nix flake check
sudo lsblk -f                  # xác nhận LUKS + btrfs UUID
```

- Backup `/etc/nixos` và `~/.config` nếu còn dữ liệu chưa đưa vào Nix.
- Tạo password hash trước khi switch:

  ```bash
  sudo mkpasswd -m sha-512 > /var/lib/nixos/ka.passwd
  sudo chmod 600 /var/lib/nixos/ka.passwd
  ```
- Giữ `main` (stow) và tag `stow-legacy` để rollback.
- Không xóa package stow trước khi chạy ổn định 1–2 tuần.

## 1. Build VM

```bash
sudo nixos-rebuild build-vm --flake .#thinkbox
./result/bin/run-thinkbox-vm
```

Kiểm tra trong VM:

- boot, login, `systemctl --user status dwm-session.target`
- `dwm`, `st`, `dwmblocks`, `dunst`, `picom`, `ka-clipd`
- âm thanh, Wi-Fi, Bluetooth, fcitx5
- theme: `xrdb -query | grep dwm`

## 2. Switch

```bash
sudo nixos-rebuild switch --flake .#thinkbox
```

Nếu lỗi ở activation: dừng, đọc log, không chạy `reset` hay xóa generation.

## 3. Reboot & kiểm tra

```bash
sudo reboot
```

Checklist:

- [ ] login được bằng user `ka`
- [ ] `startx` vào dwm
- [ ] `dwmblocks` hiển thị
- [ ] `dunst`, `picom`, `fcitx5`, `ka-clipd`, `remaps` chạy
- [ ] âm thanh, pin, Wi-Fi, Bluetooth
- [ ] `shot area`, `setbg`, `st`
- [ ] theme đúng, `xrdb -query`
- [ ] `nixos-rebuild switch` lần hai không đổi gì

## 4. Rollback

Từ boot menu: chọn generation cũ.

Hoặc:

```bash
sudo nixos-rebuild switch --rollback
```

Home-manager:

```bash
home-manager generations
```

## 5. Sau cutover

- Xóa stow packages khỏi nhánh NixOS.
- Giữ `docs/nixos-migration.md` cập nhật.
- Bật `sops-nix`/`agenix` nếu cần secret.
