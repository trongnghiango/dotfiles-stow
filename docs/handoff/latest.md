# Handoff — dotfiles after GĐ0–GĐ3 (audit, gate, single source of truth, cleanup)

## Focus

The repository is on `main` with a large but coherent uncommitted change set: the GĐ0–GĐ4
remediation from the 2026-12-12 audit, including the test suites. Everything still open
lives in `docs/ROADMAP.md` and `docs/audit-2026-12-12.md`.

## Repo state

- Repo: `~/Repos/github.com/trongnghiango/dotfiles-stow`
- Branch: `main`, HEAD `bccbf7b`
- Working tree: GĐ0–GĐ3 changes present, partly staged (a `git add -A` was run by the user),
  not committed. `scripts/.local/bin/setup-drivers/lib.sh` is new and untracked.
- `docs/handoff/2026-11-27-101654_handoff-debian-server-decisions.md` is untracked on purpose
  (server-side handoff, out of scope for this branch); do not edit or delete it.
- `.tmp/` is session scratch and is now gitignored; its contents are never committed.

## State

GĐ0 fixed the P0 defects: the status2d parser no longer reads past its buffer (bounds on `^`
and `,` scans, negative colour indices clamped, `oldfg/oldbg` initialised), `shortcuts`
generates into `$XDG_STATE_HOME/ka/shortcuts` instead of writing through stow symlinks, the
`hardware` package is actually stowed with `hardware.conf` in the state dir, the Arch
installer refuses the running root/boot disk and the live medium and only deactivates the VGs
on the target disk, every `/tmp` PID/state/cache path was replaced with an XDG location, and
the dwmblocks PID is verified through `/proc/<pid>/comm` before signalling.

GĐ1 added the single gate: `scripts/.local/bin/ka-verify` runs syntax checks, `agent-guard`,
a 24-package stow dry-run, the six C builds (full mode) and an `AGENTS.md` file:line check,
and `.githooks/pre-commit` calls it with `--fast`. `agent-guard` now catches unquoted and
fallback `/tmp` paths.

GĐ2 removed duplicated glue: `setup-drivers/lib.sh` owns logging, the disk guard and the CSV
parser; the drivers' build dependencies and the kernel choice come from `pkgs/*.csv`;
Fedora/Void are marked experimental; `install_debian.sh --check` no longer installs host
packages; `stow-safe --diff` is read-only; the OS adapter is independent of the audio
backend; `ka-pop` spawns `xclip` with an argv array instead of `system()`; a single-file web
share is served from a private staging directory.

GĐ3 deleted the 10 scripts with no callers, removed the stale 881-line `AUDIT.md`, and
replaced it with `docs/audit-2026-12-12.md` plus `docs/ROADMAP.md`.

GĐ4 added `tests/run.sh`: the status2d parser regression (plus an optional libFuzzer pass via
`tests/run.sh --fuzz [N]`), the `ka-clipd` history writer (empty, truncated, embedded braces
and quotes, long and escape-heavy strings) and hardware-profile resolution through
`ka-profile` in a temporary HOME. It is the sixth check of `ka-verify` in full mode; the
clipd suite found and fixed a real JSON truncation bug.

## Verification

Last known result: **PASS** (run on this machine, no X session required).

```bash
cd ~/Repos/github.com/trongnghiango/dotfiles-stow
./scripts/.local/bin/ka-verify            # OK (full, 6 checks)  ~20 s
./scripts/.local/bin/ka-verify --fast     # OK (fast, 4 checks)  ~1.6 s
./tests/run.sh --fuzz 10000               # optional, needs clang: 0 crashes
./scripts/.local/bin/agent-guard          # 0 errors, 1 pre-existing warning (install_arch sed -i)
```

`ka-verify` needs a writable scratch dir: it uses `$XDG_RUNTIME_DIR`, falls back to
`$XDG_CACHE_HOME`, and removes the directory on exit. On a sandbox where both are read-only,
point `XDG_RUNTIME_DIR` at a writable path before running it.

## Constraints

- No commit or push without explicit consent; `main` must not be rewritten.
- Never edit files that are stow symlinks: change the repo file and re-stow.
- No `/tmp` for state, sockets, PIDs or caches; `agent-guard` enforces it.
- One tool per job: `ka-verify` is the only gate, `lib.sh` the only shared shell library.
- The two untracked items above must stay untouched.

## Next steps

1. The P1 list in `docs/audit-2026-12-12.md` (state.json consumer, dead profile keys,
   `ka-night status`, `stow-safe` prefix, Debian Wi-Fi/initramfs packages, Arch `--check`).
2. Then the P2 items and the deferred history-weight decision.
