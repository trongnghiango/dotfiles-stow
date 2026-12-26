# Context Handoff — Create remote-dwm branch and implement minimal dwm remote access on vios

## Focus

Next session creates branch `remote-dwm` from `server-minimal@9452dbb` in the dotfiles-stow
workspace and implements a minimal X11/dwm environment for headless remote access to `vios`
(`100.102.164.93`, Ubuntu 26.04.1). Target: a new stow package built from `main`'s
`dwm`/`dmenu`/`st` sources with desktop daemons stripped, launched through TigerVNC (Xvnc)
bound to localhost and reached via the existing `ssh vios` key tunnel. `server-minimal` and
`main` stay untouched; the existing Docker CE bot, SSH access and netplan networking on vios
must keep working.

## Handoff reason

`user-initiated`

## Repo state

- **Branch**: `server-minimal` — ahead `0`, behind `0` vs upstream
- **HEAD**: `9452dbba88cc7625cf8d7a5bad141371971df628` — `docs(handoff): rewrite handoff for Debian server open decisions`
- **Tree SHA**: `573a9270b44ef37a034924a57db2fd5071356c42`
- **Dirty**: `clean` when anchors were captured; after this handoff was written, `git status --porcelain` shows `?? docs/handoff/2026-12-26-130656_handoff-remote-dwm.md` and ` M docs/handoff/latest.md`

## State

The workspace repo is on `server-minimal`, clean, and has no `remote-dwm` branch yet. The audit
is complete and recorded in
`/home/ka/Repos/github.com/trongnghiango/quan-ly-may-chu/docs/audit-vios-dwm-remote.md`;
no implementation has started and vios was not modified. On vios, `/home/vios/.dotfiles` is a
clone of `server-minimal` at `9452dbb`, SSH key login via local alias `vios` works
(`~/.ssh/id_ed25519_vios`), the host is headless (no display manager, Xorg or Wayland), and the
Docker CE container `deepseek-agent` is running. Ubuntu 26.04 has `dwm 6.8-1`,
`tigervnc-standalone-server 1.15.0`, `xrdp`, `xorg` and fonts; a simulated minimal
TigerVNC+dwm+xterm+font install adds 59 packages with 0 removals.

## Contract & Invariants

- `server-minimal` is CLI-only; its `AGENTS.md` rule 7 forbids X11/window managers on that
  branch — adding dwm there breaks the branch contract and the audit/guard expectations.
- `main` owns the dwm/dmenu/st/x11 desktop assets and must not be modified — remote-dwm
  cherry-picks only the minimal subset from it.
- `remote-dwm` starts from `server-minimal@9452dbb` (tree
  `573a9270b44ef37a034924a57db2fd5071356c42`) — a different base or tree means stop and
  reconcile before editing.
- Stow changes are made in repo files and reapplied with `stow-safe`; never edit stow symlinks
  in `$HOME` directly — that breaks the stow invariant.
- On vios, keep `docker-ce*`, `containerd.io` and the running `deepseek-agent` container;
  `ka-setup-server` must not be run unmodified — its package list replaces Docker CE with
  `docker.io` and disables `docker.service`.
- On vios, preserve tailnet/SSH reachability first: never run `install_debian.sh` (it wipes the
  target disk), and do not enable UFW without keeping SSH/22 and `tailscale0` allowed —
  otherwise remote access can be lost.
- Remote desktop transport is bound to localhost/Tailscale only; no public VNC/RDP ports —
  exposing VNC/RDP to LAN/Internet is forbidden.
- No commits or pushes without explicit user consent — repo history and remote branch state
  must stay reversible.
- Secrets (vios password, private keys) never go into the repo or handoff — use the `vios` SSH
  alias and existing key.

## Verification

- **Last known result**: `PASS` — preflight `git switch server-minimal`; tree SHA matched
  `573a9270b44ef37a034924a57db2fd5071356c42`; no code tests were run (audit-only session).
- **Re-verify command**: `cd /home/ka/Repos/github.com/trongnghiango/dotfiles-stow && git rev-parse --abbrev-ref HEAD && git rev-parse HEAD && git rev-parse HEAD^{tree} && git status --porcelain=v1 --untracked-files=all` — expect branch `server-minimal`, HEAD/tree above, clean before the next edit; then `ssh -F ~/.ssh/config vios 'git -C ~/.dotfiles rev-parse --short HEAD; docker ps --format "{{.Names}} {{.Status}}"'` — expect `9452dbb` and `deepseek-agent Up ...`.
- **Not run this session**: implementation, package installs, VNC/X11 tests, `ks` and
  `install_debian.sh` (audit-only; vios untouched).

## Constraints

- Local SSH must use `ssh -F ~/.ssh/config vios` while
  `/etc/ssh/ssh_config.d/20-omarchy-keepalive.conf` is owned by `nobody`; plain `ssh vios` fails
  with a bad-owner/permissions error.
- On vios, sudo requires an interactive password; it is not stored here, so the user must be
  available for install steps.
- Do not run `install_debian.sh` or unmodified `ka-setup-server` on vios; see the audit report.
- Keep `server-minimal` and `main` untouched; do not push or deploy without user consent.
- Vios is shared into the user's Tailscale account from another account; do not alter its
  Tailscale sharing.
- Keep `deepseek-agent`, Docker and netplan networking intact; verify them after every
  provisioning step.

## Risk context

- **Current operation**: Tier 1 — handoff docs and branch switch; no service changes.
- **Next risky operation**: Tier 2 — installing X11/TigerVNC packages and enabling VNC on vios;
  review the package plan with `apt-get -s` first, keep SSH/Docker/netplan healthy, and use
  sudo only for apt.

## Artifacts

- `/home/ka/Repos/github.com/trongnghiango/quan-ly-may-chu/docs/audit-vios-dwm-remote.md` —
  deep audit: evidence, package simulations, options.
- `ssh vios` alias (`~/.ssh/config`, key `~/.ssh/id_ed25519_vios`) — key-only SSH access to the
  target.
- `/home/vios/.dotfiles` on vios — deployed `server-minimal` clone at `9452dbb`.
- `suckless/.local/src/{dwm,dmenu,st}` and `x11/.config/x11/xinitrc*` on `main` — source assets
  to port minimally.
- `pkgs/debian.csv` on `main` — X11/dwm dev-dependency reference.

## Decisions

- **Branch topology**: implement on a new branch `remote-dwm` started from
  `server-minimal@9452dbb`; do not modify `server-minimal` or `main`. Reason: the CLI-only
  contract explicitly forbids X11/dwm on server-minimal, and main is a full desktop.
- **Access method**: use TigerVNC standalone (Xvnc) bound to localhost with SSH tunneling.
  Reason: vios has all DRM outputs disconnected; Xvnc works headless; the package simulation
  adds 59 packages with no removals and SSH key login already exists.
- **Session content**: port main's `dwm`, `dmenu`, `st` sources into a new minimal session;
  keep only window-manager and terminal keybindings; exclude PipeWire, dunst, picom, fcitx5,
  GTK, rofi, ka-pop, ka-clipd, dwmblocks and the full main xinitrc. Reason: minimal footprint
  and no desktop-only dependencies on vios.
- **Setup path**: keep the remote-dwm package/install path separate from `ka-setup-server`; add
  a branch-local package list and build/install documentation; do not let `ks` pull X11 or
  replace Docker CE. Reason: server-minimal remains CLI-only and vios must stay stable.
- **Secrets**: use the existing SSH alias/key and interactive sudo; store no password or private
  key in the repo. Reason: security and portability.

## Dead ends (Do NOT retry)

- `main`'s full `x11` xinitrc on vios — it launches PipeWire, dunst, picom, fcitx5 and other
  desktop daemons that are out of scope and add heavy GUI dependencies.
- Running `ka-setup-server` unmodified on vios — its package CSV replaces Docker CE with
  `docker.io`, disables `docker.service` (stopping `deepseek-agent`), and installs
  `network-manager` on a netplan host; it has no dry-run.
- Reinstalling vios with `install_debian.sh` — it wipes the target disk and is only for fresh
  OS installs; vios already holds the bot and network config.
- Using main's dwm config unchanged — its keybindings spawn `rofi`, `ka-pop`, `dwmblocks`,
  `shot` and other tools absent from the minimal server session.

## Next steps

1. **Ready-to-Execute**
   - **Target files**: `N/A (git branch creation only)`
   - **Action**: Create the target branch: `git switch -c remote-dwm server-minimal`
   - **Verify command**: `git rev-parse --abbrev-ref HEAD && git rev-parse HEAD^{tree} && git status --porcelain=v1 --untracked-files=all` — expect `remote-dwm`, tree `573a9270b44ef37a034924a57db2fd5071356c42`, and only the two handoff files as pending changes.
   - **Risk Tier**: `1`
2. Read the audit report and `main` assets; choose the exact package/file layout for
   `remote-dwm` (dwm/dmenu/st sources, build script, VNC xstartup/systemd user service,
   branch-local package CSV) while keeping `server-minimal` and `main` untouched.
3. Copy the minimal sources and config into the new branch, prune keybindings/daemons that
   need unavailable helpers, add build/install instructions and branch docs; update
   `AGENTS.md`/README for remote-dwm scope only.
4. On vios, make an `apt-get -s` plan first, then install minimal X11/TigerVNC/font/build
   dependencies (sudo only for apt), configure localhost VNC and xstartup, and verify `dwm`
   through an SSH tunnel while checking SSH, Docker/bot and netplan health after each step.
5. Commit/push only after explicit user consent; update this handoff and verification.

## Blockers

- `vios` requires an interactive sudo password for package installation; it is not recorded in
  this repo or handoff.

## Prior handoff

`docs/handoff/latest.md` (previous content: "Handoff — Debian server baseline: open decisions
after the \"one config\" experiment")

## Suggested skills

- `git-guardian` — branch creation, checkout and commit/push safety for step 1.
- `ka-ops` — package install, systemd user service and VNC/SSH-tunnel deployment.
- `ka-review` — review the remote-dwm diff for security and minimality before commit.
