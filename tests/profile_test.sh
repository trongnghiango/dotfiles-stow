#!/usr/bin/env bash
# Hardware-profile resolution test: runs ka-profile against a temporary HOME so
# the real profile state is never touched. Invoked by tests/run.sh.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="${1:?usage: profile_test.sh <scratch-dir>}"

export HOME="$WORK/home"
export XDG_CONFIG_HOME="$WORK/config"
export XDG_STATE_HOME="$WORK/state"
mkdir -p "$HOME" "$XDG_CONFIG_HOME/hardware" "$XDG_STATE_HOME" "$WORK/bin"
cp -r "$ROOT/hardware/.config/hardware/profiles" "$XDG_CONFIG_HOME/hardware/profiles"

# Never let the tuning step touch the host's services.
printf '#!/bin/sh\nexit 0\n' >"$WORK/bin/systemctl"
chmod +x "$WORK/bin/systemctl"
export PATH="$WORK/bin:$PATH"

KA_PROFILE="$ROOT/scripts/.local/bin/ka-profile"

fail() { echo "profile: FAIL $*" >&2; exit 1; }

check() {
    local name="$1" audio="$2" picom="$3" browser="$4" conf

    "$KA_PROFILE" set "$name" >/dev/null 2>&1 || fail "ka-profile set $name"
    conf="$XDG_STATE_HOME/ka/hardware.conf"
    [ -L "$conf" ] || fail "$name: hardware.conf is not a symlink"
    [ "$(basename "$(readlink -f "$conf")")" = "$name.conf" ] || fail "$name: symlink points elsewhere"

    (
        # shellcheck source=/dev/null
        . "$conf"
        [ "${AUDIO_BACKEND:-}" = "$audio" ] || fail "$name: AUDIO_BACKEND=${AUDIO_BACKEND:-}"
        [ "${PICOM_BACKEND:-}" = "$picom" ] || fail "$name: PICOM_BACKEND=${PICOM_BACKEND:-}"
        [ "${DEFAULT_BROWSER:-}" = "$browser" ] || fail "$name: DEFAULT_BROWSER=${DEFAULT_BROWSER:-}"
    )
}

check thinkpad-x230 alsa none firefox-esr
check thinkpad-t480 pipewire glx brave
check generic pipewire glx brave

if "$KA_PROFILE" set no-such-profile >/dev/null 2>&1; then
    fail "unknown profile was accepted"
fi

echo "profile: 3 profiles + 1 rejection OK"
