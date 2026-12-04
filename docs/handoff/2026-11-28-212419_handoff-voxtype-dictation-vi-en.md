# Handoff — Voxtype Dictation (Vietnamese, local) on Omarchy

## Focus
Deploy local dictation with Voxtype on Omarchy so Vietnamese speech can be pasted into the DSH prompt at `http://127.0.0.1:3080`, instead of typing. English support is deferred by user decision.

## Handoff reason
`user-initiated` — user paused the work ("tạm thời để đó") with mic accuracy unresolved.

## Repo state
- **Branch**: `feature/omarchy-hybrid`
- **HEAD**: `19f7a83`
- **Dirty / untracked** (`git status --short`):
  - ` M git/.config/git/config` (pre-existing, not touched by this session)
  - ` M pipewire/.config/pipewire/pipewire.conf.d/99-input-denoising.conf` (changed in this session — RNNoise stereo → mono)
  - `?? .i915-issue/` (pre-existing)
  - `?? .tmp-audio/` (session scratch: ~35 MB of captured WAVs + one config backup; safe to delete)
- Nothing committed. No branch switched.

## State
Voxtype `1.3.1` is installed, running on the NVIDIA GPU through Vulkan, model `large-v3-turbo` downloaded (1.6 GB), `language = "vi"`, output `paste`, history disabled. Latency is excellent and the model quality is proven on clean audio, but the built-in microphone path produces poor transcripts, so end-to-end dictation is not yet acceptable. The last attempted fix (RNNoise filter chain switched from stereo to mono) is written to disk and the audio stack was restarted, but **no dictation has been tested against it yet**.

## Verification
Last known result: **partial pass**.

| Check | Result |
|---|---|
| `voxtype --version` | `voxtype 1.3.1` |
| `systemctl --user is-enabled voxtype` | `enabled` |
| `systemctl --user is-active voxtype` | `active` |
| `omarchy default dictation` | `voxtype` |
| `voxtype doctor` | no errors (2 benign warnings: `/dev/input` group, coding-agent skill) |
| Model present | `~/.local/share/voxtype/models/ggml-large-v3-turbo.bin` (1.6 GB) |
| GPU in use | `INFO Whisper is running on GPU: NVIDIA GeForce RTX 2070 Super with Max-Q Design` |
| History folder | `~/.local/share/voxtype/history` does not exist (criterion 6 pass) |
| Latency | `3.1s → 0.66s`, `27.4s → 1.09s`, clean 40s file → `1.41s` |
| Accuracy on clean audio | near-perfect Vietnamese from `/home/ka/Music/output.mp4` |
| Accuracy from internal mic | poor (wording drift, prompt echo on silence) |

Re-verify:
```bash
systemctl --user is-active voxtype
voxtype info accel
journalctl --user -u voxtype -n 20 --no-pager
voxtype config | grep -E 'model|language|threads|mode|paste_keys'
pactl get-default-source
```

## Constraints
- No `sudo` / `pacman` / installer without explicit user approval.
- Dictation must stay local; no audio may leave the machine.
- Never use `voxtype config set whisper.language` — edit `~/.config/voxtype/config.toml` directly.
- Never conclude anything about GPU from an agent shell: the sandbox hides `/dev/dri` and `/dev/nvidia*`. GPU facts must come from a real terminal or from `voxtype info accel` / journal on the live daemon.
- Do not change engine / model / language / output mode without user consent.
- Out of scope (phase 2): PhoWhisper, DSH mic bundle (`@deepseek-ai/dsh-experimental-voice-input-bundle`).
- User is fatigued by repeated re-testing: prefer one deterministic test over many trials.

## Risk context
Tier 2 — system-level configuration changes (pipewire filter chain, ALSA mixer, systemd user service, package install performed by the user with sudo). No destructive or irreversible operation was executed by the agent.

## Artifacts
- Plan (source of truth for commands/criteria): `/home/ka/Downloads/Telegram Desktop/ccc/ke-hoach-dictation-voxtype-vi-en.md` — **not** in this repo.
- Active config: `~/.config/voxtype/config.toml`; backup: `~/.config/voxtype/config.toml.bak`
- Running binary: `/usr/bin/voxtype -> /usr/lib/voxtype/voxtype-vulkan`
- Model: `~/.local/share/voxtype/models/ggml-large-v3-turbo.bin`
- Audio filter chain (changed): `pipewire/.config/pipewire/pipewire.conf.d/99-input-denoising.conf` (hardlinked to `~/.config/pipewire/pipewire.conf.d/99-input-denoising.conf`; original recoverable with `git show HEAD:pipewire/.config/pipewire/pipewire.conf.d/99-input-denoising.conf`)
- Installer used by user: `/usr/share/omarchy/bin/omarchy-install-dictation-voxtype`
- Keybindings (Omarchy defaults): `ALT + Alt_R` push-to-talk, `ALT + SPACE` toggle, defined in `/usr/share/omarchy/default/hypr/bindings/dictation.lua`
- Scratch/evidence: `.tmp-audio/` in this repo (`long-raw-clean.wav`, `long-rn-clean.wav`, `media30.wav`, `99-input-denoising.conf.bak`)

## Decisions
1. **User answers to the four open questions**: user runs A2 themselves in a real terminal; model `large-v3-turbo`; output `paste` + `Ctrl+V`; history off.
2. **Language forced to `"vi"`** (user: "mặc định nhận vào tiếng việt đi"). English is deferred; the option for later is `whisper.secondary_model` + `hotkey.model_modifier` with an English-only model, which requires consent + download.
3. **`whisper.language` is a string, comma-separated for constrained detection** (`"vi,en"`), not a TOML array. Array form resolves to `Multiple([...])` but the string `"vi,en"` produced `whisper_lang_id: unknown language 'vi,en'`.
4. **Keys unsupported by 1.3.1 for whisper**: `whisper.on_demand_loading`, `whisper.context_window_optimization` — dropped from the plan's config block.
5. **Pin the discrete GPU**: `whisper.gpu_device = 1`; without it Whisper ran on Intel UHD (`gpu_device = 0`) and was slower than CPU.
6. **Vulkan enabled** by user via `sudo voxtype setup gpu --enable`.
7. **RNNoise filter chain changed from `noise_suppressor_stereo` to `noise_suppressor_mono`** with `audio.position = [ MONO ]`, `audio.channels = 1`, VAD threshold 10 — rationale: a stereo suppressor on a near-mono mic array collapses the output to silence (`RMS -55 dB`), which made Whisper echo `initial_prompt`.
8. **Root causes already proven and fixed**: headphones cable in the combo jack disabled the internal mic array (`analog-input-mic` active, `analog-input-internal-mic` not available); ALC285 capture at +30 dB clipped at 0 dBFS; PipeWire adds its own source volume, so both must be calibrated together.

## Next steps
1. **Validate the mono RNNoise chain**: speak one Vietnamese sentence, then check
   ```bash
   journalctl --user -u voxtype -n 10 --no-pager
   timeout 5 pw-record --target rnnoise_source --rate 16000 --channels 1 /tmp/rn.wav
   ffmpeg -hide_banner -i /tmp/rn.wav -af astats=metadata=1 -f null /dev/null 2>&1 | grep -E 'RMS level dB|Peak level dB'
   ```
   Speech should reach roughly `peak -12..-6 dB`; if it stays near `-50 dB`, the gate is still closed.
2. **If RNNoise still fails**: stop tuning software and switch to an external mic (USB, or 4-pole headset). The clean-audio test proves the model/config are already correct, so a decent mic should be sufficient.
3. **Run acceptance D1–D5** from the plan, then dictate into the DSH prompt at `http://127.0.0.1:3080` (criterion 4) and record the measured latencies.
4. **Clean up**: delete `.tmp-audio/` (35 MB), keep or revert `99-input-denoising.conf`.
5. **Update the plan document** with the 1.3.1 schema differences (language string, dropped keys, `output.mode = "paste"` is real) and the mic findings.

## Blockers
- Internal mic SNR/quality is insufficient for `large-v3-turbo`: idle floor `peak ~-21 dB`, speech `peak ~-7 dB` at the calibrated gain, and the resulting text drifts badly. Likely needs hardware change.
- RNNoise mono fix is untested; its gate previously produced near-silence.
- English dictation remains unsupported while `language = "vi"` is forced.

## Prior handoff
N/A in this repo — `docs/handoff/latest.md` did not exist at session start. Note: the file at `/home/ka/Documents/docs/handoff/latest.md` covers an unrelated Debian/SSH task and was **not** the handoff for this work.

## Suggested skills
- `omarchy` — audio/PipeWire and desktop configuration changes on Omarchy.
- `git-guardian` — before committing the `pipewire` change or reverting it.
- `ka-handoff` — to write the next handoff in the same format.
