# AGENTS.md

Dotfiles repo managed with **chezmoi**. The repo root IS the chezmoi source dir: files use chezmoi naming (`dot_zshrc` → `~/.zshrc`, `dot_config/...` → `~/.config/...`); `*.tmpl` files are Go templates. Repo lives at `~/Code/github/dotfiles` (config `sourceDir` points here); on fresh machines cloned via `chezmoi init` it lives at `~/.local/share/chezmoi` — both work, the config remembers.

## Core commands

```bash
chezmoi diff          # preview (ALWAYS run before apply)
chezmoi apply         # materialize source → $HOME
chezmoi re-add <path> # absorb runtime-modified targets back into source
chezmoi edit          # open the source file for a target
```

## Host data — the ONLY place per-host differences live

`.chezmoi.toml.tmpl` selects values by hostname (`profile`, `gui`, `kittyFontSize`, `idleLockSeconds`, `idleDpmsSeconds`, …). Add/port a machine = copy one branch of the if/else there and adjust. Templates consume them: `machine.lua.tmpl` (Hyprland profile key), `kitty.conf.tmpl`, `hypridle.conf.tmpl`, waybar `config.jsonc.tmpl` + `style.css.tmpl`. **Never hardcode a host-specific value in a shared file.**

Hyprland's `machine.lua` still holds all hosts' *profiles* (monitors, sensitivity, env, binds…); chezmoi only renders its `current` key.

## Headless machines

No generated branch anymore. A headless host sets `gui = false`; `.chezmoiignore` (a template) then skips all GUI paths (hypr, waybar, wofi, kitty, fcitx5, zed, the Hyprland systemd drop-in, misc GUI files). The old `headless` branch and `sync-headless.yml` are retired — don't recreate them.

## Sync workflow between hosts

```bash
git pull && chezmoi diff && chezmoi apply   # bring a host up to date
# runtime-modified files (pi rewrites settings.json, models.json…):
chezmoi re-add .pi/agent/settings.json      # absorb, review diff, commit
```

No host branches. No manual flipping. Conflicts happen only in git, and `chezmoi diff` shows exactly what would change before anything is touched.

## Hard rules

- **Repo is public — never commit secrets.** Secret-bearing files are NOT in the source tree and live as real files per host: `~/.pi/agent/auth.json`, `~/.pi/web-search.json`, `~/.local/share/opencode/auth.json`. They are gitignored-here leftovers only if an old clone still has them. Check with:
  `git ls-files | xargs grep -Eni 'gh[ops]_|sk-or-|api_key|token|password|SECRET' || echo clean`
- **Never `chezmoi apply` blindly on a machine with unmanaged real files at target paths** — move them to `~/.config-backup` first (chezmoi refuses to clobber unmanaged files, but check `chezmoi diff` anyway).

## Gotchas

- Keybinds reference runtime binaries (`hyprshot`, `playerctl`, `wpctl`, `brightnessctl`, `uwsm`, `uwsm-app`, …); missing binaries fail **silently** — key does nothing. `uwsm` is required since the uwsm launch routing landed.
- `hypr/modules/binds.lua` binds `SUPER+N` twice; the center-window bind wins (later binding takes precedence).
- Screenshot key is profile-dependent (`F11` desktop, `PRINT` laptop) — still defined per profile in `machine.lua`, don't hardcode.
- Extension *packages* are installed per host by pi into `~/.pi/agent/npm/` (declared in `settings.json`); after changing the package list or upgrading, pi rewrites `settings.json` — absorb it with `chezmoi re-add .pi/agent/settings.json`.
- `~/.pi/agent/extensions/` also holds tool-generated per-host files (`magpie.ts` written by the magpie gateway, `herdr-agent-state.ts` managed by herdr) — **never** `chezmoi add` them; they're rewritten by their own tools.
- chezmoi only manages what's in the source tree; runtime state under `$HOME` (pi `npm/`, `sessions/`, opencode db, caches) is untouched by `apply`. Still, run `chezmoi diff` before `apply`.

No build/test/lint tooling

Full package/deps documentation: `README.md` (canonical — keep it in sync when adding packages).
