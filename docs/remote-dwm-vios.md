# Remote dwm trên vios — RustDesk + Xvfb (nhánh `remote-dwm`)

## Mục tiêu

Dựng phiên X11 tối giản trên vios (`100.102.164.93`, Ubuntu 26.04.1) theo layout module
của `main` (`x11`, `suckless`, `rofi`, `input-method`) và truy cập từ xa ưu tiên **RustDesk**.
Hiển thị ảo dùng `Xvfb :1` chạy `dwm`; không dùng TigerVNC/VNC, không mở port VNC/RDP public.

Thành phần tối thiểu:

- `suckless/` — `dwm` (patch như `main`, config remote gọn), `dmenu`, `st`, `dwmblocks`;
- `x11/` — `xinitrc`, `xprofile`, `xresources` từ `main`, bổ sung env fcitx5/firefox;
- `rofi/` — config + palette tĩnh `colors.rasi`, dùng `rofi-launcher`;
- `input-method/` — `fcitx5` + `fcitx5-bamboo` (Telex, Unicode) và profile mặc định;
- `remote-dwm/` — systemd user unit cho `Xvfb+dwm` và RustDesk `--server`;
- `fontconfig/` — map `monospace` sang `JetBrainsMono Nerd Font` (module layout từ `main`);
- `scripts/` — thêm `rofi-launcher`, `fcitx-toggle`, `remote-dwm-build`, `remote-dwm-session`, `remote-dwm-setup`, `remote-dwm-direct-ip`, `remote-dwm-font`;
- `firefox-esr` (Mozilla `.deb`, không dùng snap) để dùng DSH Web GUI;
- `rustdesk` — RustDesk 1.5.5 `.deb` chính thức, ưu tiên kết nối direct IP qua Tailscale.

`server-minimal` (Docker CE, container `deepseek-agent`, SSH, netplan, Tailscale) không bị sửa.
Không chạy `install_debian.sh`; không chạy `ka-setup-server` nguyên bản trên vios.
Không commit/push nếu chưa có xác nhận của chủ repo.

## Chạy tuần tự bằng script an toàn (khuyến nghị)

```bash
cd ~/.dotfiles   # nhánh remote-dwm
./scripts/.local/bin/remote-dwm-setup --check
./scripts/.local/bin/remote-dwm-setup
```

- `--check`: kiểm tra sức khỏe Docker/SSH/Tailscale/netplan, tải + verify SHA256 2 `.deb` vào
  `~/.cache/remote-dwm/pkgs`, chạy `apt-get -s`; từ chối nếu có gỡ gói, upgrade lạ, quá 296 gói
  mới, hoặc đụng Docker/containerd/network-manager. Không cài/stow/build/bật service.
- Run thật: hỏi xác nhận, `sudo -v`, cài gói + 2 `.deb`, tắt `rustdesk.service` root, stow 7 module,
  cài 4 biến thể JetBrainsMono Nerd Font, build 4 tool, bật 2 user service, `enable-linger`, rồi
  kiểm tra lại health.
- Có thể dùng `--yes` để bỏ prompt xác nhận (vẫn cần nhập mật khẩu `sudo`).
- Script phải chạy bởi user vios (không root), từ chối nếu branch không phải `remote-dwm` hoặc
  health check trước/sau lỗi.

Các lệnh thủ công bên dưới là chi tiết từng bước tương ứng để đối chiếu/debug.

## Font chữ & biểu tượng (tối giản)

Font trong ảnh là **JetBrainsMono Nerd Font** (bản Nerd Fonts `v3.5.1`, cùng font local
`ttf-jetbrains-mono-nerd-basic`). Không cài cả 98 biến thể; chỉ lấy 4 biến thể phổ biến:
`Regular`, `Bold`, `Italic`, `BoldItalic` từ raw Nerd Fonts v3.5.1 (SHA256 được pin trong
script), cài vào `~/.local/share/fonts/JetBrainsMonoNerdFont`.

```bash
cd ~/.dotfiles
./scripts/.local/bin/remote-dwm-font --check
./scripts/.local/bin/remote-dwm-font --yes
```

Script không cần sudo: tải 4 TTF, verify SHA256, stow module `fontconfig`, chạy `fc-cache`,
kiểm tra `fc-match monospace` ra `JetBrainsMono Nerd Font`, rồi restart
`remote-dwm-display.service` + `rustdesk-headless.service` để session lấy font mới (RustDesk
sẽ ngắt kết nối tạm thời khi restart).

## Bật direct IP qua Tailscale + UFW an toàn (khuyến nghị)

```bash
cd ~/.dotfiles
./scripts/.local/bin/remote-dwm-direct-ip --check
./scripts/.local/bin/remote-dwm-direct-ip
```

- Bước apply cần terminal tương tác để nhập mật khẩu `sudo`.
- Trước khi mở port, script thêm rule UFW theo thứ tự: `allow 22/tcp`, `allow in on tailscale0`,
  `default deny incoming`, `default allow outgoing`, rồi `--force enable`; từ chối nếu UFW không
  active hoặc thiếu rule SSH/tailscale0.
- Sau đó backup `RustDesk2.toml`, bật `direct-server='Y'`, `direct-access-port='21118'`,
  restart `rustdesk-headless.service`, kiểm tra TCP `21118` listen và reachable qua
  `100.102.164.93:21118`.
- Trên client local: tắt SOCKS proxy trong RustDesk (config hiện tại từng có
  `socks5://127.0.0.1:1055`), bật Direct IP Access và nhập `100.102.164.93:21118`.
- Không dùng RustDesk qua proxy SOCKS local khi đích là IP Tailscale (`100.102.x.x`).

## Tệp ngoài APT (tải và kiểm SHA256 trước khi cài)

```bash
mkdir -p "$HOME/.cache/remote-dwm/pkgs"
curl -fL -o "$HOME/.cache/remote-dwm/pkgs/rustdesk.deb" \
  https://github.com/rustdesk/rustdesk/releases/download/1.5.5/rustdesk-1.5.5-x86_64.deb
curl -fL -o "$HOME/.cache/remote-dwm/pkgs/firefox-esr.deb" \
  https://packages.mozilla.org/apt/pool/mozilla/firefox-esr_153.9.0esr~build1_amd64_29415b408ad68558ecf4dc0726f2539a.deb
cd "$HOME/.cache/remote-dwm/pkgs"
sha256sum -c <<'EOF'
351ad84e10042e061170287ef5332c9fd8d2c8a41596441ea1fefbc452f4f26f  rustdesk.deb
e021b1d30e3f6ec584c39a468d6ad79ba391d8c221e7e4de6db371e7ce660a8e  firefox-esr.deb
EOF
```

## Lập kế hoạch APT trước khi cài (bắt buộc chờ xác nhận)

```bash
cd ~/.dotfiles-remote-dwm   # hoặc ~/.dotfiles sau khi checkout nhánh remote-dwm
mapfile -t pkgs < <(awk -F, '!/^#/ && NF >= 2 && $1 != "E" && $2 != "" {print $2}' pkgs/remote-dwm.csv)
apt-get -s install --no-install-recommends "${pkgs[@]}" \
  "$HOME/.cache/remote-dwm/pkgs/rustdesk.deb" \
  "$HOME/.cache/remote-dwm/pkgs/firefox-esr.deb"
```

Phải thấy **0 gói bị gỡ**, không có `docker-ce`/`containerd.io`/`network-manager` bị gỡ.
Trên vios Ubuntu 26.04.1 lúc lập kế hoạch: **296 gói mới, 0 gỡ**.

## Cài đặt (sau khi xác nhận)

```bash
sudo apt-get update
sudo apt-get install -y --no-install-recommends "${pkgs[@]}" \
  "$HOME/.cache/remote-dwm/pkgs/rustdesk.deb" \
  "$HOME/.cache/remote-dwm/pkgs/firefox-esr.deb"
# Gói RustDesk tự bật service root; tắt để dùng user service trên Xvfb
sudo systemctl disable --now rustdesk.service 2>/dev/null || true
```

Sau cài, kiểm tra nhanh: `command -v Xvfb xvfb-run xauth rofi fcitx5 firefox-esr rustdesk`.

## Stow các module

Tạo sẵn các thư mục đích để GNU Stow không gộp thư mục thành symlink (vì rofi/fcitx5/systemd ghi
file runtime vào các thư mục này):

```bash
install -d -m 700 ~/.local/src ~/.local/bin ~/.config/x11 ~/.config/rofi \
  ~/.config/fcitx5 ~/.config/fcitx5/conf ~/.config/fontconfig ~/.config/fontconfig/conf.d ~/.config/systemd/user
cd ~/.dotfiles-remote-dwm   # hoặc ~/.dotfiles trên nhánh remote-dwm
for pkg in suckless x11 rofi input-method fontconfig remote-dwm scripts; do
  ./scripts/.local/bin/stow-safe "$pkg"
done
```

Kiểm tra `~/.config/x11/xinitrc`, `~/.config/fcitx5/profile`, `~/.local/bin/remote-dwm-session`
là symlink hoặc file đúng package, không có symlink lạ.

## Build dwm/dmenu/st/dwmblocks

```bash
~/.local/bin/remote-dwm-build --check
~/.local/bin/remote-dwm-build    # chỉ sudo cho make install vào /usr/local/bin
command -v dwm dmenu st dwmblocks
```

## Phiên Xvfb + dwm + RustDesk

```bash
~/.local/bin/remote-dwm-session --check
systemctl --user daemon-reload
systemctl --user enable --now remote-dwm-display.service
systemctl --user status remote-dwm-display.service --no-pager
# Kiểm tra display :1
DISPLAY=:1 XAUTHORITY="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/remote-dwm/Xauthority" \
  xprop -root _NET_SUPPORTING_WM_CHECK
pgrep -a dwm; pgrep -a dwmblocks; pgrep -a fcitx5

systemctl --user enable --now rustdesk-headless.service
systemctl --user status rustdesk-headless.service --no-pager
sudo loginctl enable-linger "$USER"   # để user service chạy tiếp sau logout/reboot
```

RustDesk cần được cấu hình kết nối (ID/relay hoặc direct IP qua Tailscale) và mật khẩu riêng;
không ghi secret vào repo. Kiểm tra cổng đang bind:

```bash
ss -ltnup | grep -E 'rustdesk|2111[0-9]' || true
```

Không mở UFW/VNC/RDP public. Nếu dùng direct IP, chỉ dùng địa chỉ Tailscale `100.102.164.93`
và giới hạn firewall/ACL chỉ cho `tailscale0`; nếu dùng relay mặc định của RustDesk thì chỉ
cần kết nối outbound, không mở port inbound.

## Xác minh sau mỗi bước

```bash
docker ps --format '{{.Names}} {{.Status}}'      # deepseek-agent phải còn Up
systemctl is-active docker; systemctl is-active ssh || systemctl is-active sshd
ip -brief addr show tailscale0
DISPLAY=:1 XAUTHORITY="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/remote-dwm/Xauthority" \
  xprop -root _NET_SUPPORTING_WM_CHECK
ss -ltnup | grep -E 'rustdesk|2111[0-9]|5901'   # không được có 0.0.0.0:5901 VNC
```

## Rollback

```bash
systemctl --user disable --now rustdesk-headless.service remote-dwm-display.service
cd ~/.dotfiles-remote-dwm   # hoặc ~/.dotfiles
for pkg in scripts remote-dwm input-method rofi x11 suckless; do
  ./scripts/.local/bin/stow-safe --unstow "$pkg"
done
```

Không xóa `docker-ce`, `containerd.io`, không `apt autoremove`, không sửa netplan/SSH.
File `.deb` và gói apt đã cài có thể giữ lại hoặc gỡ thủ công sau khi xác nhận.
