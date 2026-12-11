#!/usr/bin/env bash
# ==============================================================================
# tests/run.sh — the three test suites that matter, plus an optional fuzz pass.
#
#   tests/run.sh            regression suites (status2d, clipd JSON, profiles)
#   tests/run.sh --fuzz     ... plus a short libFuzzer run (clang required)
#   tests/run.sh --fuzz N   ... with N runs (default 10000)
#
# Everything is built and executed in a scratch directory removed on exit; no
# binary or temporary file is left in the repository.
# ==============================================================================
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FUZZ=0
RUNS=10000

case "${1:-}" in
    "") ;;
    --fuzz) FUZZ=1 ;;
    *) printf 'tests/run.sh: unknown option: %s\n' "$1" >&2; exit 2 ;;
esac
if [ "${2:-}" != "" ]; then
    RUNS="$2"
fi

make_workdir() {
    local base
    for base in "${XDG_RUNTIME_DIR:-}" "${XDG_CACHE_HOME:-$HOME/.cache}" "$HOME/.cache"; do
        [ -n "$base" ] || continue
        mkdir -p "$base" 2>/dev/null || continue
        if WORK="$(mktemp -d "$base/ka-tests.XXXXXX" 2>/dev/null)"; then
            return 0
        fi
    done
    return 1
}

make_workdir || { printf 'tests/run.sh: cannot create a scratch directory\n' >&2; exit 1; }
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT HUP INT TERM

fail() {
    printf 'tests: FAIL [%s] %s\n' "$1" "$2" >&2
    if [ -n "${3:-}" ] && [ -s "$3" ]; then
        tail -n 20 "$3" >&2
    fi
    exit 1
}

ASAN_OPTIONS="detect_leaks=0:abort_on_error=1"
export ASAN_OPTIONS
UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=1"
export UBSAN_OPTIONS

SAN=(-fsanitize=address,undefined -g -O1)
DWM="$ROOT/suckless/.local/src/dwm"
CLIP="$ROOT/suckless/.local/src/ka-clipd"

command -v cc >/dev/null 2>&1 || fail prereq "cc is required"
pkg-config --exists x11 xft xinerama || fail prereq "X11 development headers are required"

# ------------------------------------------------------------------------------
# 1. status2d parser (real drawstatusbar, stubbed drawing layer)
# ------------------------------------------------------------------------------
build_status2d() {
    local cc="$1" fuzz="$2" out="$3" extra=() common

    common=(-g -O1 -std=c99 -ffunction-sections -fdata-sections
            -D_DEFAULT_SOURCE -D_BSD_SOURCE -D_XOPEN_SOURCE=700L -DXINERAMA
            -DVERSION=\"6.8\"
            -I"$DWM" -I/usr/include/freetype2
            $(pkg-config --cflags x11 xft xinerama))

    if [ "$fuzz" = 1 ]; then
        extra=(-DSTATUS2D_FUZZ -fsanitize=fuzzer,address,undefined)
    else
        extra=("${SAN[@]}")
    fi

    "$cc" "${common[@]}" "${extra[@]}" -Dmain=dwm_main \
        -c "$ROOT/tests/status2d_test.c" -o "$WORK/status2d.o" 2>"$WORK/build-status2d.log" || return 1
    "$cc" "${common[@]}" "${SAN[@]}" \
        -Ddrw_text=drw_text_real -Ddrw_rect=drw_rect_real \
        -Ddrw_setscheme=drw_setscheme_real -Ddrw_clr_create=drw_clr_create_real \
        -Ddrw_fontset_getwidth=drw_fontset_getwidth_real \
        -c "$DWM/drw.c" -o "$WORK/drw.o" 2>>"$WORK/build-status2d.log" || return 1
    "$cc" "${common[@]}" "${SAN[@]}" \
        -c "$DWM/util.c" -o "$WORK/util.o" 2>>"$WORK/build-status2d.log" || return 1
    "$cc" "${extra[@]}" -Wl,--gc-sections \
        "$WORK/status2d.o" "$WORK/drw.o" "$WORK/util.o" -o "$out" \
        -lX11 -lXinerama -lfontconfig -lXft -lXrender -lX11-xcb -lxcb -lxcb-res -lImlib2 \
        2>>"$WORK/build-status2d.log"
}

build_status2d cc 0 "$WORK/status2d_test" || fail status2d "build failed" "$WORK/build-status2d.log"
"$WORK/status2d_test" >"$WORK/status2d.out" 2>&1 || fail status2d "regression suite crashed" "$WORK/status2d.out"
printf 'tests: %s\n' "$(cat "$WORK/status2d.out")"

# ------------------------------------------------------------------------------
# 2. ka-clipd history.json writer
# ------------------------------------------------------------------------------
if ! cc "${SAN[@]}" -std=c99 -ffunction-sections -fdata-sections \
        $(pkg-config --cflags x11 xfixes) -I"$CLIP" \
        "$ROOT/tests/kaclipd_json_test.c" -o "$WORK/kaclipd_json" \
        -Wl,--gc-sections $(pkg-config --libs x11 xfixes) \
        >"$WORK/build-clipd.log" 2>&1; then
    fail clipd "build failed" "$WORK/build-clipd.log"
fi
mkdir -p "$WORK/clipd"
"$WORK/kaclipd_json" "$WORK/clipd" >"$WORK/clipd.out" 2>&1 \
    || fail clipd "JSON suite failed" "$WORK/clipd.out"
printf 'tests: %s\n' "$(cat "$WORK/clipd.out")"

# ------------------------------------------------------------------------------
# 3. Hardware profile resolution
# ------------------------------------------------------------------------------
mkdir -p "$WORK/profile"
bash "$ROOT/tests/profile_test.sh" "$WORK/profile" >"$WORK/profile.out" 2>&1 \
    || fail profile "resolution failed" "$WORK/profile.out"
printf 'tests: %s\n' "$(cat "$WORK/profile.out")"

# ------------------------------------------------------------------------------
# 4. Optional short fuzz run
# ------------------------------------------------------------------------------
if [ "$FUZZ" -eq 1 ]; then
    command -v clang >/dev/null 2>&1 || fail fuzz "clang (libFuzzer) is required"
    build_status2d clang 1 "$WORK/status2d_fuzz" \
        || fail fuzz "fuzz target build failed" "$WORK/build-status2d.log"
    "$WORK/status2d_fuzz" "-runs=$RUNS" -max_len=64 -artifact_prefix="$WORK/" \
        >"$WORK/fuzz.out" 2>&1 \
        || fail fuzz "libFuzzer found a crash" "$WORK/fuzz.out"
    printf 'tests: fuzz %s runs, 0 crashes\n' "$RUNS"
fi

printf 'tests: 3/3 suites passed\n'
