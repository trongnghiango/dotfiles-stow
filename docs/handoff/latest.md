# Handoff — Debian server baseline: open decisions after the "one config" experiment

## Focus

Next session **decides**, it does not implement. Open questions on the Debian 13 server
(HP ProDesk 400 G5, `192.168.1.56`): one shell for both machines (bash vs zsh), one neovim
baseline (full everywhere vs runtime gates), whether tmux belongs on the server, and which
automation is worth keeping. The user explicitly rejected further config churn and adopted
the Unix philosophy as the design rule: fix the machine, not the config.

## Handoff reason

`user-initiated`

## Repo state

- Repo: `~/Repos/github.com/trongnghiango/dotfiles-stow`
- Branch: `server-minimal`, HEAD: `18d3945` (`chore(scripts): add nvim-sync-check and document single-source nvim rule`)
- `git status --short --branch` → `## server-minimal...origin/server-minimal` (clean, synced, nothing staged)
- Target host `~/.dotfiles` also at `18d3945` (pulled with `--ff-only --no-rebase`)
- `stash@{0}` exists but belongs to `phase4-bulletproof-updates` — out of scope, do not touch

## State

The ProDesk runs Debian 13 (kernel `6.12.118+deb13-amd64`, root `/dev/sda2`, no swap partition)
with `ks` applied: 91 packages installed, zRAM 15.5 GiB zstd active, sysctl/THP/I-O scheduler
written and applied, `docker.socket` enabled (daemon on demand), UFW active (22/80/443),
fail2ban `sshd` jail active, dotfiles stowed from `~/.dotfiles`. Neovim uses a single shared
config now: `nvim/.config/nvim/lua/core/env.lua` derives `remote` (SSH/headless), `full`
(desktop vs server) and `use_osc52`; verified on host as `remote=true full=false osc52=true`.
The user then stopped implementation: the gates that made one config fit both machines are
seen as cognitive load, and the preferred fix is to remove the machine difference itself
(install `nodejs`/`npm`, put `nvim` in `/usr/local/bin`, pick one shell) rather than keep
branching logic. Nothing was changed after that decision.

## Verification

Last known result: **PASS**

```bash
cd ~/Repos/github.com/trongnghiango/dotfiles-stow
git rev-parse --short HEAD              # 18d3945
git status --short                      # (empty)
./scripts/.local/bin/agent-guard        # All agent-safety checks passed (0 warning(s))
bash -n scripts/.local/bin/*            # OK for agent-guard, ka-setup-server, ks, nvim-sync-check, stow-safe

# target host (agent must NOT run these; user runs them)
ssh prodesk 'uname -r; findmnt -no SOURCE /; free -h | sed -n 3p'          # 6.12.118+deb13-amd64 | /dev/sda2 | Swap 15Gi (zram)
ssh prodesk 'systemctl --failed --no-legend; systemctl is-active docker.socket fail2ban'
ssh prodesk 'nvim --headless -u NONE --cmd "set rtp^=$HOME/.config/nvim" -c "lua local e=require(\"core.env\"); print(e.remote, e.full, e.use_osc52)" -c q'
# expected: true false true
```

## Constraints

- **Guide-only for the ProDesk from now on**: the agent must not run commands on the host,
  only supply commands/scripts and interpret real output pasted back.
- **CẤM ghi BIOS từ xa** (`/sys/class/firmware-attributes/hp-bioscfg/**`): a write triggers
  Physical Presence, the next boot asks for a 4-digit code and halts without a human.
- **CẤM** `parted`/`wipefs`/`mkfs`/`sgdisk --zap-all` unless the user names the exact target
  disk and accepts data loss explicitly.
- **Do not reinstall this host with `install_debian.sh`**; the standard path is
  `docs/manual-install-debian.md`.
- **No commit and no push without explicit consent**; branch `main` must not be touched
  without an explicit request (git-guardian R1).
- **No new abstraction layers** to paper over machine differences (user decision):
  prefer changing the machine over adding gates, env vars or sync scripts.
- Never edit files that are stow symlinks; change the repo file and re-stow.
- Replies to the user in Vietnamese; code, commits and this document in English.

## Risk context

Tier 3 for anything touching partitions, bootloader, NVRAM or BIOS on this host (no IPMI, no
KVM; recovery depends on WoL + `After Power Loss = Power On` + a human on site). The work in
this handoff is Tier 1–2 only: documentation and user-space config. Do not escalate the tier
without an explicit request.

## Artifacts

- `docs/manual-install-debian.md` — manual A→Z Debian install (the standard path)
- `docs/homelab-prodesk-400-g5.md` — hardware profile, UEFI decision, BIOS settings table
- `AGENTS.md` — branch contract; rule 9 currently mandates the single-source `nvim/` + `nvim-sync-check`
- `nvim/.config/nvim/lua/core/env.lua` — the runtime gates (`remote`, `full`, `use_osc52`)
- `scripts/.local/bin/nvim-sync-check` — branch-drift guard (may become unnecessary)
- `scripts/.local/bin/ka-setup-server` (`ks`) — post-install steps, 7 functions
- `pkgs/server.csv` — 56 packages (still lists `zsh`, `zsh-autosuggestions`, `zsh-syntax-highlighting`)
- Commits in play: `fdbb96d`, `8d8a22c` (ks PATH + zRAM fixes), `4e69104`, `c8466d2`, `df9bf39`
  (cleanup, zsh package removed), `dd6e2d0`, `18d3945` (single-source nvim + guard)

## Decisions

1. **Manual Debian install is the standard**; `install_debian.sh` stays only as reference.
2. **No swap partition**, zRAM instead; user chose to keep `ks` defaults (15.5 GiB zstd).
   Running Kubernetes later requires `swapoff` + removing `/etc/systemd/zram-generator.conf`.
3. **UFW stays active** with 22/80/443 + fail2ban `sshd`; SSH port is 22.
4. **Minimal cleanup level 1 is done**: `zsh/` package, `nvim.log`, duplicate handoff,
   `lf` upstream README removed; `AGENTS.md`/`README.md` updated.
5. **One neovim config for both machines** via `lua/core/env.lua`; verified, pushed.
6. **PAUSED — removing those gates**: plan was `nodejs`/`npm`/`python3-pip`/`python3-venv` on the
   server + `nvim` in `/usr/local/bin` + deleting `full`/`remote`/`KA_NVIM_FULL` and
   `nvim-sync-check`. User answered "không cần sửa lung tung nữa" — do not resume unprompted.
7. **DEFERRED — tmux**: user chose to skip it until the problem it solves is understood
   (no server-side session model adopted yet; `tmux.conf` has no TPM/plugins and is shared).
8. **Guide-only interaction** with the ProDesk (user wants to build the skill themselves).
9. **Unix philosophy is the design rule**: one job per script, silence on success, fail fast
   and loud, parsimony (no big program/logic when a small fix exists).

## Next steps

Ordered, all require the user's go-ahead before any edit:

1. **Decide one shell** — (a) zsh everywhere: `apt install zsh` on host, restore `zsh/` package,
   `chsh -s "$(command -v zsh)"`; or (b) bash everywhere: drop the desktop zsh workflow.
   Everything shared already lives in `shell/.config/shell/{profile,aliasrc}`.
2. **Decide the neovim baseline** — one full config everywhere (needs the 4 packages above and
   `nvim` in `/usr/local/bin`) vs keeping the current gates. If (1) picks zsh, do this in the
   same pass: both remove a "remember this" rule.
3. **Silence the `starship … at 'mise': Unknown key` warning** — either upgrade starship on the
   host (`curl -sS https://starship.rs/install.sh | sh -s -- -y`, lands in `/usr/local/bin`) or
   drop `[mise]` (lines 82–84) and `$mise` from `format` in `shell/.config/starship.toml`.
4. **Fix non-interactive PATH/LANG once** — `sudo ln -sfn /home/user/.local/bin/nvim
   /usr/local/bin/nvim` and `sudo update-locale LANG=en_US.UTF-8`; only affects
   `ssh host 'nvim …'`, which is where the `Neovim v0.11 or higher` and locale errors came from.
5. **Optional level-2 cleanup** (only if the user asks): remove the 3 zsh rows from
   `pkgs/server.csv`, fix the zsh comments in `ks`, drop `<leader>…`/`Ecfz` binding in `lfrc`,
   delete `install_debian.sh`/`INSTALL_DOCKER.md`/`fix-gpt.sh`, shrink `nvim/`.
6. **Practice item, no repo change**: `~/bin/reachable` (ping + exit 0/1/2, silent on success),
   then `ssh-run HOST CMD` with `-o BatchMode=yes -o ConnectTimeout=5`.
7. **On site, once**: `F10` → `Security` → `Physical Presence Interface = Disable`; remove the
   Ventoy USB; replace the DIY 5 V SATA power feed from the slim-DVD connector.

## Blockers

- No hard blocker. Open questions are decisions 6 (neovim baseline) and 7 (tmux), plus shell
  choice in step 1 — the user wants to settle them by reasoning, not by more edits.
- On-site items (PPI, USB, SATA power) cannot be done remotely: no IPMI, no KVM.
- Known cosmetic issues left as-is by user decision: starship `mise` warning on every login;
  `fd`/`bat` not resolvable in non-interactive shells; `WRN` about optional toolchains
  (Go/cargo/node/npm/java/ruby/php/julia/pip) in `:checkhealth`.

## Prior handoff

`docs/handoff/latest.md` (overwritten by this file). Its previous content described the state
as of HEAD `d74c8ba`, still listed the `zsh/` package, and listed "clone dotfiles + run `ks`"
as a next step — all superseded.

## Suggested skills

- `ka-plan` — to lock decisions 1/2 (shell, neovim baseline) with explicit trade-offs before
  any edit; this handoff is a decision backlog, not an implementation plan.
- `git-guardian` — mandatory before any `git` action; `main` is off-limits without a request.
- `ka-ops` — only if the user moves to Docker/Kubernetes on this host (zRAM must be disabled first).
