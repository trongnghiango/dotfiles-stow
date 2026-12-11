#!/usr/bin/env bash
# ==============================================================================
# lib.sh — shared helpers for installers and setup drivers.
#
# Sourced, never executed. Provides:
#   log_* / step / die      one logging contract (die = log_error + exit 1)
#   guard_install_target    refusal to touch the running root/boot disk or live medium
#   csv_rows / csv_pkgs_by_tag   single CSV parser (no eval, while IFS= read -r)
# ==============================================================================

if ! type -t log_info >/dev/null 2>&1; then
  log_info()    { printf '%s \033[0;32m[INFO]\033[0m  %s\n' "$(date '+%H:%M:%S')" "$*"; }
  log_warn()    { printf '%s \033[1;33m[WARN]\033[0m  %s\n' "$(date '+%H:%M:%S')" "$*"; }
  log_error()   { printf '%s \033[0;31m[ERROR]\033[0m %s\n' "$(date '+%H:%M:%S')" "$*" >&2; }
  log_success() { printf '%s \033[0;32m[OK]\033[0m    %s\n' "$(date '+%H:%M:%S')" "$*"; }
  log_dim()     { printf '\033[2m  %s\033[0m\n' "$*"; }
  step()        { printf '\n\033[1;34m>>> %s\033[0m\n' "$*"; }
fi

die() { log_error "$@"; exit 1; }

# ------------------------------------------------------------------------------
# Disk safety
# ------------------------------------------------------------------------------
is_partition_device() {
  [ -e "/sys/class/block/$(basename "$1")/partition" ]
}

# guard_install_target DISK — aborts unless DISK is a whole disk that is neither
# the running root/boot device nor the live medium.
guard_install_target() {
  local disk="$1" mount_point src ancestor

  [ -n "$disk" ] || die "Chưa chỉ định ổ đĩa đích"
  [ -b "$disk" ] || die "Ổ đĩa '$disk' không tồn tại trên hệ thống!"
  if is_partition_device "$disk"; then
    die "'$disk' là một phân vùng, không phải ổ đĩa nguyên. Hãy chọn ổ đĩa (ví dụ /dev/sda)."
  fi

  for mount_point in / /boot /boot/efi; do
    src="$(findmnt -n -o SOURCE "$mount_point" 2>/dev/null || true)"
    [ -n "$src" ] || continue
    for ancestor in $(lsblk -snpo NAME,TYPE "$src" 2>/dev/null | awk '$2 == "disk" { print $1 }'); do
      if [ "$ancestor" = "$disk" ]; then
        die "Ổ đĩa '$disk' đang chứa hệ điều hành đang chạy ($mount_point)! Không thể cài đè lên chính nó."
      fi
    done
  done

  for mount_point in /run/live/medium /cdrom /run/archiso/bootmnt /run/initramfs/live; do
    mountpoint -q "$mount_point" 2>/dev/null || continue
    src="$(findmnt -n -o SOURCE "$mount_point" 2>/dev/null || true)"
    [ -n "$src" ] || continue
    for ancestor in $(lsblk -snpo NAME,TYPE "$src" 2>/dev/null | awk '$2 == "disk" { print $1 }'); do
      if [ "$ancestor" = "$disk" ]; then
        die "Ổ đĩa '$disk' là thiết bị Live USB/CD đang khởi động! Không thể chọn làm đích cài đặt."
      fi
    done
  done
}

# ------------------------------------------------------------------------------
# Package CSV (format: TAG,NAME,TIER,DEPS,PURPOSE)
# ------------------------------------------------------------------------------
# csv_rows FILE — emit one TAB-separated row per package, header/comments skipped.
csv_rows() {
  local file="$1" line tag name tier deps purpose

  [ -f "$file" ] || return 1
  while IFS= read -r line || [ -n "$line" ]; do
    case "$line" in
      ''|\#*) continue ;;
    esac
    IFS=',' read -r tag name tier deps purpose <<< "$line"
    tag="${tag//[[:space:]]/}"
    name="${name//[[:space:]]/}"
    tier="${tier//[[:space:]]/}"
    deps="${deps//[[:space:]]/}"
    printf '%s\t%s\t%s\t%s\t%s\n' "$tag" "$name" "$tier" "$deps" "$purpose"
  done <"$file"
}

# csv_pkgs_by_tag FILE TAG — package names carrying that TAG (e.g. B = build deps).
csv_pkgs_by_tag() {
  local file="$1" want="$2" tag name tier deps purpose

  csv_rows "$file" | while IFS=$'\t' read -r tag name tier deps purpose; do
    if [ "$tag" = "$want" ] && [ -n "$name" ]; then
      printf '%s\n' "$name"
    fi
  done
}
