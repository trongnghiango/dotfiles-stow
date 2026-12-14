# Secrets với sops-nix

Đã import `sops-nix` và dùng host SSH key làm age key. Chưa có secret nào
được khai báo, nên activation không đọc file nào.

## Thêm secret

1. Lấy age public key từ host key:

   ```bash
   ssh-to-age -i /etc/ssh/ssh_host_ed25519_key.pub
   ```

2. Tạo `.sops.yaml` ở root repo:

   ```yaml
   keys:
     - &thinkbox age1...
   creation_rules:
     - path_regex: secrets/thinkbox\.yaml$
       key_groups:
         - age:
             - *thinkbox
   ```

3. Tạo file mã hoá:

   ```bash
   mkdir -p secrets
   sops secrets/thinkbox.yaml
   ```

4. Khai báo trong host/module:

   ```nix
   sops.defaultSopsFile = ../../secrets/thinkbox.yaml;

   sops.secrets."ka-password" = {
     neededForUsers = true;
   };

   users.users.ka.hashedPasswordFile =
     config.sops.secrets."ka-password".path;
   ```

5. Nếu dùng cho user password, thay `hashedPasswordFile` hiện tại
   `/var/lib/nixos/ka.passwd` bằng secret path. `neededForUsers = true`
   bảo đảm secret được cài trước khi user được tạo.

## Lưu ý

- Không commit plaintext secret; chỉ commit file đã mã hoá.
- `.sops.yaml` chỉ chứa public key, được commit.
- `sops`/`age`/`ssh-to-age` đã có trong `environment.systemPackages`.
- Nếu mất host key, secret không giải mã được; backup host key riêng.
