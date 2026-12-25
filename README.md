# dotfiles

My Arch Linux + Hyprland dotfiles, managed with [chezmoi](https://www.chezmoi.io/).

## screenshots

![Desktop screenshot](screenshot.png)

## Contents

- [System](#system)
- [Requirements](#requirements)
  - [Core (pacman)](#core-pacman)
  - [Runtime deps](#runtime-deps)
  - [Fonts](#fonts)
- [Install](#install)
- [Structure](#structure)
- [Post-install steps](#post-install-steps)
  - [TPM (tmux plugin manager)](#tpm-tmux-plugin-manager)
  - [Zim (zsh framework)](#zim-zsh-framework)
  - [AI agents (opencode + pi)](#ai-agents-opencode--pi)
  - [opencode provider keys](#opencode-provider-keys)
  - [System-level configs (not stowed)](#system-level-configs-not-stowed)
- [Pre-install: back up existing dotfiles](#pre-install-back-up-existing-dotfiles)
- [Secrets policy](#secrets-policy)
- [License](#license)

## System

- **OS**: Arch Linux
- **WM**: Hyprland 0.55+ (Wayland, Lua config)
- **Shell**: zsh (zim framework)
- **Terminal**: kitty
- **Editor**: vim + zed
- **Input method**: fcitx5 (mcbopomofo)

## Requirements

### Core (pacman)

```bash
sudo pacman -S --needed chezmoi zsh tmux vim kitty hyprland uwsm waybar wofi \
  fastfetch fcitx5 zellij yazi btop htop bottom bashtop lazygit lazydocker \
  starship gdb zimfw zoxide
```

### Runtime deps

Additional binaries referenced by Hyprland keybinds and `modules/autostart.lua`. Without these, the corresponding keys / tray icons will silently do nothing:

```bash
sudo pacman -S --needed hyprshot hypridle hyprlock hyprpaper playerctl \
  brightnessctl wireplumber network-manager-applet blueman
```

| Tool | Where it's used |
|---|---|
| `hyprshot` | Screenshot binds — `Print` (output), `Super+Print` (window), `Shift+Print` (region) |
| `playerctl` | Media keys (`XF86AudioNext/Play/Prev`) |
| `brightnessctl` | Brightness + keyboard-backlight keys |
| `wireplumber` (`wpctl`) | Volume up/down/mute + mic mute keys |
| `nm-applet` / `blueman-applet` | Autostart tray icons (network / bluetooth) |
| `hypridle` / `hyprlock` / `hyprpaper` | Autostart (idle daemon, screen locker, wallpaper) |
| `uwsm` / `uwsm-app` | App-scoping: keybinds launch dolphin/wofi/firefox via `uwsm-app`, autostart launches firefox via `uwsm app` — each app gets its own systemd scope so an OOM kill can't take down the desktop unit. The SDDM-launched session itself runs under uwsm (`wayland-wm@hyprland.desktop.service`); an `OOMPolicy=continue` drop-in under `hypr/.config/systemd/user/` keeps it alive if a resident process ever gets OOM-killed |

### Fonts

A **Nerd Font** is required — kitty, starship, waybar, and yazi all render Nerd Font glyphs, and kitty is pinned to `FiraCode Nerd Font`:

```bash
sudo pacman -S --needed ttf-firacode-nerd
```

> TPM (tmux plugin manager) is installed via git clone — see [Post-install steps](#tpm-tmux-plugin-manager).

## Install

Fresh machine (clones the repo into chezmoi's default source dir and applies):

```bash
chezmoi init --apply git@github.com:G36maid/dotfiles.git
```

Machine that keeps the repo at `~/Code/github/dotfiles` (like the existing hosts):

```bash
git clone git@github.com:G36maid/dotfiles.git ~/Code/github/dotfiles
mkdir -p ~/.config/chezmoi
# point chezmoi at the clone, then apply:
printf 'sourceDir = "/home/%s/Code/github/dotfiles"\n' "$USER" > ~/.config/chezmoi/chezmoi.toml
chezmoi init   # regenerates per-host data from .chezmoi.toml.tmpl (hostname-driven)
chezmoi diff   # review, then:
chezmoi apply
```

`.chezmoi.toml.tmpl` fills in per-host values by hostname (`profile`, `gui`, `kittyFontSize`, idle timeouts, …). Add a new machine by copying one if/else branch there.

> The repo root is a plain home mirror with chezmoi naming: `dot_zshrc` → `~/.zshrc`, `dot_config/...` → `~/.config/...`. Files ending in `.tmpl` are Go templates rendered at apply time.

> chezmoi never symlinks: every target is a real file, so apps can never write runtime state into the repo. Anything under `$HOME` not present in the source tree (pi `sessions/`, opencode db, caches) is simply not managed.

To un-manage a path later: remove it from the source tree and run `chezmoi apply` again (chezmoi only touches what it manages).

## Structure

The repo root mirrors `$HOME` with chezmoi naming. Highlights:

| Source path | Applies to |
|---|---|
| `dot_zshrc`, `dot_zimrc` | zsh (zim) |
| `dot_bashrc`, `dot_bash_profile` | bash |
| `dot_tmux.conf`, `dot_vimrc`, `dot_gdbinit`, `dot_gitconfig`, `dot_gitconfig.local.example` | tmux (dracula via TPM), vim, gdb, git (+ copy the example to untracked `~/.gitconfig.local` for host-specific settings such as credential helpers) |
| `dot_config/hypr/` | `hyprland.lua` + `modules/*.lua`, hypridle (tmpl), hyprlock, hyprpaper, backup |
| `dot_config/kitty/kitty.conf.tmpl` | kitty (per-host font size) |
| `dot_config/waybar/` | bar (`config.jsonc.tmpl`, `style.css.tmpl` — per-host module/layout variants) + power menu |
| `dot_config/wofi/`, `dot_config/fcitx5/`, `dot_config/fastfetch/`, `dot_config/zellij/`, `dot_config/yazi/` | launcher, mcbopomofo input, fastfetch (lain logos), zellij, yazi |
| `dot_config/{btop,htop,bottom,bashtop}/`, `dot_config/{lazygit,lazydocker}/` | monitor + lazy TUI configs |
| `dot_config/opencode/` | opencode: `opencode.jsonc`, `package.json`, `agents/` + `commands/` (custom subagents + slash commands) |
| `dot_pi/agent/` | pi: `settings.json`, `models.json`, `mcp.json`, `prompts/{init,init-deep,review}.md`, `agents/*.md` (subagent definitions), `extensions/` (`subagent-tool-bridges.ts` + `subagents.json` for the pi-subagents extension). Extension *packages* (pi-web-access, pi-tool-display, pi-unhappy-index, …) are declared in `settings.json` and installed by pi into the per-host `~/.pi/agent/npm/` — not tracked here |
| `dot_agents/skills/` | Agent Skills in the cross-agent standard location — read natively by both pi and opencode ≥ 1.18: playwright-cli, ghidra, git-master, convert-documents-to-markdown, staying-current + 59 vendored pstack skills (poteto's engineering workflow: `poteto-mode` entry point + playbooks, `tdd`, `architect`, `why`, `how`, `arena`, `swarm`, `interrogate`, `unslop`, `no-comments`, 24 `principle-*` leaves, etc. — vendored from `cursor/plugins` `pstack/skills/` @ `c6a1d764ee9eb0308ee099e17c04e566c76128b9` (main, Dec 2026); `statechart/scripts/test/` TLA+/Lean fixtures trimmed; re-sync with `rsync -a --exclude 'statechart/scripts/test/' <upstream>/pstack/skills/ dot_agents/skills/`) |
| `dot_config/hyfetch.json`, `dot_config/{dolphinrc,mimeapps.list,code-flags.conf}` | misc GUI prefs |
| `.chezmoi.toml.tmpl` | per-host data: profile key, `gui` flag, kitty font size, idle timeouts — **the only place host differences live** |
| `.chezmoiignore` | never-applied paths (repo docs/assets); on headless hosts (`gui = false`) also skips all GUI paths — replaces the old generated `headless` branch |

> Two user-level configs are deliberately **not** tracked: `~/.config/btop/btop.conf` and `~/.config/QtProject.conf`. Both are rewritten by their own applications at runtime (btop persists its full state whenever you change theme/settings in the TUI; Qt apps continuously update window geometry and dialog state), so tracking them would produce endless noise diffs. On a fresh machine just launch each app once and it regenerates sensible defaults.

> Since Hyprland 0.55 the config is **Lua**: `hyprland.lua` requires per-concern files under `.config/hypr/modules/` (`monitors`, `env`, `look`, `input`, `binds`, `rules`, `autostart` — all `.lua`). Edit one concern without touching the rest. Per-host differences (monitors, env, sensitivity, binds, …) live in `modules/machine.lua.tmpl` as profiles — a `default` base plus named overrides (`archfw13`, `g36archpc`, …); chezmoi renders the active `current` key from the host's `profile` data, and the rest of the tree stays identical across machines.

## Post-install steps

### TPM (tmux plugin manager)

``.tmux.conf` references TPM. After applying:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source ~/.tmux.conf
# Press prefix + I (capital i) inside tmux to install plugins
# (prefix is Ctrl+b — see `set -g prefix C-b` in .tmux.conf)
```

### Zim (zsh framework)

`.zshrc` bootstraps zim automatically on first login. The bootstrap prefers the pacman-installed `/usr/share/zimfw/zimfw.zsh` and falls back to the official installer's `${ZIM_HOME}/zimfw.zsh` (user-installed), so it works on both Arch and distros where zim is installed via the official installer. Just make sure the `zimfw` package (listed in [Requirements](#requirements)) is installed — zim will self-initialize on first shell launch. On Debian/Ubuntu, also set `skip_global_compinit=1` in `~/.zshenv` to avoid double `compinit` with the distro's `/etc/zsh/zshrc`.

### AI agents (opencode + pi)

Both agents are configured through applied files; the heavy lifting happens on first launch.

Prerequisites:

```bash
paru -S --needed uv github-cli   # uv (ghidra MCP) + gh (reviewer subagent)
```

**opencode** — plugins (`opencode-mermaid-renderer`, rate-limit fallback, todo-enforcer) auto-install from `opencode.jsonc` on first launch (needs network). Provider auth: run `opencode auth login` once — keys land in the native store at `~/.local/share/opencode/auth.json` (untracked).

**pi** — chezmoi does NOT manage the secret files; they live as real files in `$HOME` (never in the repo). Create them once per host:

`~/.pi/agent/auth.json` (chmod 600) holds your provider keys, e.g.:

```json
{
  "zai": { "type": "api_key", "key": "..." }
}
```

`~/.pi/web-search.json` (pi-web-access config) likewise — its schema takes provider API keys (`jinaApiKey`, `openaiApiKey`, …):

```json
{
  "provider": "all",
  "allowBrowserCookies": true
}
```

pi's runtime state (`npm/`, `sessions/`, `bin/`, caches) is written to the real `~/.pi` at run time and is never managed by chezmoi.

Then install the packages listed in `settings.json`:

```bash
pi install npm:pi-web-access npm:pi-tool-display npm:@juicesharp/rpiv-ask-user-question npm:pi-tps-meter git:github.com/G36maid/pi-interactive-subagents
```

`/init` is a global prompt template (applied at `~/.pi/agent/prompts/init.md`) ported from opencode's native init: it analyzes the repo and creates or improves `AGENTS.md` in place. Run `/init` inside pi, optionally with a focus (e.g. `/init testing setup`).

`/init-deep` is a global prompt template (applied at `~/.pi/agent/prompts/init-deep.md`) ported from opencode's `/init-deep` command: the deep variant of `/init` that delegates discovery to 4 parallel `explore` subagents (structure/stack, commands/toolchain, conventions/quirks, anti-patterns/gotchas — auto-scaled to repo size) and synthesizes their reports into `AGENTS.md`, keeping the main session's context lean. Same usage: `/init-deep [focus]`.

`/review` is a global prompt template (applied at `~/.pi/agent/prompts/review.md`) integrating opencode's `reviewer` subagent and `/review` command into one: a read-only deep review (goal/constraint verification, 10 quality dimensions, 10 security checks, git/gh context mining) with a PASS/FAIL verdict, saved to `review-output.md` for pasting back into the original session. Run it in a dedicated session, optionally with a focus (e.g. `/review error handling`).

**playwright-cli** (shared browser skill for both agents):

```bash
npm install -g --prefix ~/.local @playwright/cli
playwright-cli install --skills agents --global   # → ~/.agents/skills, scanned by both agents
```

Firefox-only setup: always `playwright-cli open --browser=firefox <url>` (also noted inside the installed skill).

### opencode provider keys

Two per-host patterns exist — either way, no secret is ever committed:

1. **Native (default)**: run `opencode auth login` — keys land in the untracked store at `~/.local/share/opencode/auth.json`.
2. **Manual copy**: place your own real `auth.json` at `~/.local/share/opencode/auth.json` (same store, just without the interactive login). Format (as written by `opencode auth login` / `/connect`):

```json
{
  "zai-coding-plan": { "type": "api", "key": "..." },
  "opencode":        { "type": "api", "key": "..." }
}
```

`opencode.jsonc` references keys only via the auth store — no `{env:...}` and
no inline `apiKey`, so nothing secret lives in a tracked file. To use on a
fresh machine, place your own `auth.json` at that path (or run
`opencode auth login`), then `chezmoi apply`.

### System-level configs (not managed by chezmoi)

`pacman.conf` and `paru.conf` live under `/etc/` and are not tracked here — they're upstream-managed (pacman ships `.pacnew` updates) and outside chezmoi's `$HOME` model. Reproduce the customizations manually:

**`/etc/pacman.conf`** — enable `Color`, `ParallelDownloads`, and `[multilib]`:

```bash
sudo sed -i \
  -e 's/^#Color$/Color/' \
  -e 's/^#ParallelDownloads = 5$/ParallelDownloads = 5/' \
  -e '/^\[multilib\]$/,/^Include = \/etc\/pacman.d\/mirrorlist$/ s/^#//' \
  /etc/pacman.conf
```

**`/etc/paru.conf`** — restore via paru's own save flag (preferred over editing by hand):

```bash
paru --bottomup --devel --provides --pgpfetch --fm yazi --save
```

## Pre-install: back up existing dotfiles

chezmoi refuses to clobber unmanaged files at target paths. If real versions already exist, move them aside first:

```bash
mkdir -p ~/.config-backup
mv ~/.zshrc ~/.zimrc ~/.tmux.conf ~/.vimrc ~/.gitconfig ~/.gdbinit \
   ~/.bashrc ~/.bash_profile ~/.config-backup/ 2>/dev/null
chezmoi init --apply git@github.com:G36maid/dotfiles.git
```

Alternatively, adopt your current files into the source first: run `chezmoi add <path>` for anything worth keeping (it copies the file into the source tree), then let the repo's versions win elsewhere.

## Secrets policy

This repo is **public**. Secret-bearing files (`~/.pi/agent/auth.json`, `~/.pi/web-search.json`, `~/.local/share/opencode/auth.json`, `hosts.yml`, `development_credentials`, `*.session`, SSH/GPG/Docker/K8s dirs, `.npmrc`, …) are never in the source tree. Verify with:

```bash
git ls-files | xargs grep -Eni 'gh[ops]_|sk-or-|api_key|token|password|SECRET' || echo clean
```

## License

No license file is included. These are personal configs shared publicly for reference; default copyright applies — fork and adapt for your own use, but no rights are formally granted.
