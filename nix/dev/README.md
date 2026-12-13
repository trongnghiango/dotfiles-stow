# Môi trường dev + devops bằng Nix

Mục tiêu: một bộ toolchain **tái lập, pin theo `flake.lock`, không cài runtime
lung tung**, dùng được ngay sau `nix build` hoặc `nix develop`, và không tự bật
daemon/không nhúng secret.

## Kết luận thiết kế

Chọn **flake `devShells` + `buildEnv`** thay vì `nix-shell` ad-hoc hay framework
bên ngoài:

| Cách | Ưu | Nhược | Chọn |
| --- | --- | --- | --- |
| `nix-shell -p` | nhanh | không pin, lệch máy | Không |
| flake `devShell` + `buildEnv` | pin, cache, không framework, build ra `result/bin` | phải tự chia profile | **Có** |
| `devenv.sh` | service/task/secrets tích hợp | thêm framework, state `.devenv/` | Tuỳ chọn |
| devcontainer | cách ly tốt | trùng toolchain với host | Không |

Tham khảo:
[nix.dev — declarative shell](https://nix.dev/tutorials/first-steps/declarative-shell),
[nix.dev — direnv](https://nix.dev/guides/recipes/direnv),
[the-nix-way/dev-templates](https://github.com/the-nix-way/dev-templates),
[nixpkgs `buildEnv`](https://nixos.org/manual/nixpkgs/stable/#sec-building-environment),
[nix-direnv](https://github.com/nix-community/nix-direnv).

## Profile

| Profile | Nội dung chính | Dùng khi |
| --- | --- | --- |
| `slim` | 14 lệnh thiết yếu: git, jq, curl, rg, tmux, kubectl, helm, tofu, trivy, sops | CI, máy tối giản, smoke test |
| `core` | shell, git, search, network, backup, process/debug, archive | máy mới, CI tối thiểu |
| `dev` | `core` + ngôn ngữ, compiler, LSP, Nix tooling, quality | lập trình đa ngôn ngữ |
| `devops` | `core` + container, Kubernetes, IaC, security, observability, data | vận hành, platform, SRE |
| `cloud` | `core` + AWS/Azure/GCP/DO/Fly/Hetzner/Vultr/Linode/Cloudflare/Supabase | làm cloud CLI |
| `full` | hợp của tất cả | máy dev kiêm ops, chấp nhận closure lớn |

`devops` **không** gồm `cloud` để giữ closure gọn và tránh kéo SDK lớn.
`full` mới gồm cloud.

## Dùng ngay

> Flake chỉ thấy file do Git track. Trong repo chưa commit, chạy
> `git add flake.nix flake.lock nix` trước.

```bash
# Shell tương tác (khuyến nghị)
nix develop .#slim
nix develop .#dev
nix develop .#devops
nix develop .#full
nix develop .#minimal

# Build ra thư mục binary dùng trực tiếp
nix build .#toolbox-slim
nix build .#toolbox-core
nix build .#toolbox-dev
nix build .#toolbox-devops
nix build .#toolbox-cloud
nix build .#toolbox-full

export PATH="$PWD/result/bin:$PATH"
git --version
kubectl version --client
tofu version
trivy --version
```

Hoặc cài vào profile cá nhân:

```bash
nix profile install .#toolbox-dev
```

Kiểm tra eval toàn bộ (không build):

```bash
nix eval .#checks.x86_64-linux.toolbox-eval.drvPath
```

## Gắn vào home-manager

```nix
{
  imports = [ inputs.dotfiles.homeManagerModules.dev ];
  devEnv = {
    enable = true;
    profile = "devops"; # core | dev | devops | cloud | full
  };
}
```

Module đặt `home.packages` và bật `direnv` + `nix-direnv`; không bật service.

## Gắn vào NixOS

```nix
{
  imports = [ inputs.dotfiles.nixosModules.dev ];
  devEnv = {
    enable = true;
    profile = "dev"; # hoặc devops/full
  };
}
```

Module chỉ thêm `environment.systemPackages`. Không tự bật Docker, Kubernetes,
Postgres hay Prometheus.

## Vì sao an toàn và sạch

- **Không unfree**: bỏ `terraform`, `packer`, `vault` (BUSL). Dùng `opentofu`,
  `openbao` thay thế. Không đặt `allowUnfree`.
- **Không daemon**: chỉ cài client. Muốn Docker:
  `virtualisation.docker.enable = true;` và thêm user vào group `docker`
  (cảnh báo: group `docker` tương đương quyền root). Cách sạch hơn: rootless
  `podman` đã có trong profile `devops`.
- **Không secret/credential**: `sops`, `age`, `gnupg`, `pass`, `openbao` chỉ là
  công cụ. Không có key, kubeconfig hay cloud token trong store.
- **Không cài runtime**: không `krew`, `asdf`, `npm -g`, `pip install --user`,
  `curl | sh`. Mọi thứ đến từ nixpkgs đã pin.
- **Không gói `nix` CLI**: tránh shadow Nix của host/daemon; chỉ có
  `nixfmt`, `nil`, `nixd`, `statix`, `deadnix`.
- **Không ghi bừa**: `buildEnv` chỉ tạo symlink trong store; `shellHook` chỉ
  export biến môi trường.
- **Một nguồn pin**: `flake.lock`; `nix develop` và CI dùng cùng revision.

## Ghi chú package

Một số tên đã đổi trong nixpkgs 26.11 và được xử lý sẵn:

| Nhu cầu | Dùng |
| --- | --- |
| Kubernetes Helm | `kubernetes-helm` (không dùng `helm` — đó là synth) |
| Terraform | `opentofu` (`tofu`) |
| Vault | `openbao` |
| `mysql-client` | `mariadb.client` |
| `minio-client` | `mc` |
| `composer` | `phpPackages.composer` |
| `luacheck` | `luaPackages.luacheck` |
| `protoc` | `protobuf` |
| `crictl` | `cri-tools` |
| `newuidmap` | `shadow` |
| `prometheus-alertmanager` | `promtool`/`amtool` |
| `staticcheck` | `go-tools` |
| `poppler_utils` | `poppler-utils` |

Không đưa vào vì không eval được/không có trong nixpkgs 26.11:
`checkov`, `serverless`, `vercel`, `safety`, `fortio`, `rabbitmq`,
`mysql-client`, `minio-client`, `staticcheck`.

## Giới hạn

- Chỉ Linux (`x86_64-linux`, `aarch64-linux`), không Darwin.
- Không kèm GUI app, không kèm driver, không kèm kernel tool đặc thù
  (`perf` lấy từ `linuxPackages` nếu cần).
- `full` rất lớn; nên dùng `dev`/`devops`/`cloud` theo nhu cầu.
- Kubernetes plugin qua `krew` không dùng; các plugin phổ biến đã đóng gói
  (`kubectx`, `kubectl-tree`, `kubectl-neat`, `stern`, `kubeseal`, ...).
- Cloud CLI vẫn cần đăng nhập/credential do người dùng quản lý ngoài Nix.

## Kiểm chứng

Đã chạy trong Docker `nixos/nix` với `nixpkgs` 26.11:

```bash
nix flake check                                        # PASS: x86_64-linux
nix eval .#checks.x86_64-linux.toolbox-eval.drvPath   # PASS: eval toàn bộ toolbox-full
nix eval .#checks.x86_64-linux.dev-env-eval.drvPath   # PASS: module home-manager
nix build .#toolbox-slim                              # PASS: build + smoke test
```

Smoke test `toolbox-slim`:

```text
git 2.56.1       kubectl v1.37.2     tofu v1.13.11
jq 1.8.2         helm v4.3.2         trivy 0.76.2
sops 3.13.3      age, yq, rg, fd, fzf, tmux, curl
```

`toolbox-core`/`toolbox-devops`/`toolbox-full` đã eval thành công; chưa build
toàn bộ vì closure rất lớn (JDK, LLVM, cloud SDK). Chạy `nix build` profile bạn
cần để tải phần còn lại từ cache.
