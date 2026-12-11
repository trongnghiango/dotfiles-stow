# Roadmap

Open work only. Details and evidence for each item live in
`docs/audit-2026-12-12.md`.

## Done

- **GĐ4 — tests where the risk is** (2026-12-12): `tests/run.sh` runs three suites and is
  wired into `ka-verify` as the sixth check in full mode:
  1. status2d parser regression (15 cases + long buffer) with the real `drawstatusbar` and a
     stubbed drawing layer, ASan/UBSan; `tests/run.sh --fuzz [N]` adds a libFuzzer pass
     (10 000 runs, 0 crashes).
  2. `ka-clipd` `history.json` writer: empty, truncated, `}`/`"` inside strings, long and
     escape-heavy strings. This suite found a real truncation bug in `new_obj[1024]`; the
     object length is now checked and the escaped path capped.
  3. Hardware-profile resolution through `ka-profile` in a temporary HOME (x230 → alsa/none,
     t480 + generic → pipewire/glx).

## Open

- Decide `state.json`: add a consumer or remove it together with `AGENTS.md` rule 5.
- Delete the 7 dead profile keys, or wire them to real behaviour.
- Fix `ka-night status` (`local` outside a function).
- Fix the `stow-safe` package-prefix comparison.
- Debian installer: add `wpasupplicant`, `firmware-iwlwifi`, verify `initramfs-tools`.
- Add `--check` to `install_arch.sh`.
- Replace `ka-profile`'s `source` with a key/value parser.
- Verify the dunst drop-in on the desktop; replace the `sleep 0.1` restart with a wait.
- Wi-Fi PSK via stdin; check `mimeapps.list` handlers.
- Deferred: history weight (32 MB video, ~48 MB fonts) — needs a deliberate rewrite, not a
  cleanup commit.
