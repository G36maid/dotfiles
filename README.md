# dotfiles

My Arch Linux + Hyprland dotfiles, managed with [GNU Stow](https://www.gnu.org/software/stow/).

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
sudo pacman -S --needed stow zsh tmux vim kitty hyprland uwsm waybar wofi \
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

```bash
git clone git@github.com:G36maid/dotfiles.git ~/Code/github/dotfiles
cd ~/Code/github/dotfiles

# Stow every package (symlinks into $HOME).
# --target="$HOME" is required because the repo isn't cloned directly
# under $HOME (it's at ~/Code/github/dotfiles); stow's default target is
# the repo's parent dir (~/Code/github), which is wrong.
# --no-folding forces file-level symlinks (real dirs at ~/.pi, ~/.local/share/opencode,
# ...) so apps can't write runtime state through a folded dir symlink into the repo.
stow --no-folding --target="$HOME" */

# Or pick individual packages
stow --no-folding --target="$HOME" zsh hypr kitty waybar
```

To remove a package: `stow --no-folding --target="$HOME" -D <package>`

> **Never stow without `--no-folding`.** Without it, when a target dir like `~/.pi` doesn't exist yet, stow "tree-folds": it creates a single symlink `~/.pi → dotfiles/pi/.pi`. The app then writes ALL of its runtime state (pi: `npm/` packages, `sessions/`, `bin/`, caches; opencode: `opencode.db`, `storage/`, logs) through that symlink straight into the repo working tree. With `--no-folding` only the config files are symlinked; runtime state lands in real dirs under `$HOME`.

> If `stow */` reports conflicts, real (non-symlink) files already exist at the target paths — see [Pre-install: back up existing dotfiles](#pre-install-back-up-existing-dotfiles).

## Structure

Each top-level directory is a Stow package that mirrors its target path under `$HOME`.

| Package | Contents |
|---|---|
| `zsh/` | `.zshrc` (zim), `.zimrc` (zimfw modules) |
| `bash/` | `.bashrc`, `.bash_profile` |
| `tmux/` | `.tmux.conf` (dracula theme via TPM) |
| `vim/` | `.vimrc` |
| `git/` | `.gitconfig` (+ `.gitconfig.local.example` → copy to untracked `~/.gitconfig.local` for host-specific settings such as credential helpers) |
| `gdb/` | `.gdbinit` |
| `starship/` | `.config/starship.toml` |
| `hypr/` | `.config/hypr/` (`hyprland.lua` + `modules/*.lua`, hypridle, hyprlock, hyprpaper) |
| `kitty/` | `.config/kitty/kitty.conf` |
| `wofi/` | `.config/wofi/` (launcher + menus) |
| `waybar/` | `.config/waybar/` (bar + power menu) |
| `fastfetch/` | `.config/fastfetch/` (with lain logos) |
| `fcitx5/` | `.config/fcitx5/` (mcbopomofo + classicui) |
| `zellij/` | `.config/zellij/config.kdl` |
| `yazi/` | `.config/yazi/` |
| `zed/` | `.config/zed/` (settings, keymap, tasks) |
| `monitors/` | `.config/{btop,htop,bottom,bashtop}/` |
| `lazytuis/` | `.config/{lazygit,lazydocker}/` |
| `opencode/` | `.config/opencode/{opencode.jsonc,package.json,rate-limit-fallback.json}`, `.config/opencode/{agents,commands}/` (custom subagents + slash commands) |
| `pi/` | `.pi/agent/{settings.json,models.json,mcp.json}` + `.pi/agent/prompts/{init,init-deep,review}.md` + `.pi/agent/agents/*.md` (subagent definitions) + `.pi/agent/extensions/{subagent-tool-bridges.ts,subagents.json}` (pi-subagents extension + its config; layout/status prefs, safe to commit) + `.pi/agent/extensions/read-edit-hint/` (extension folder: bash cat/python → read/edit reminder, with its own package.json + vitest suite; nested-agents-md no longer lives here — it installs from git via `pi install git:github.com/G36maid/pi-nested-agents-md`, declared in settings.json) (pi coding agent config; `~/.pi` path is hardcoded by pi, so the stow package adopts it. `auth.json` and `web-search.json` (both can hold API keys) are stowed but gitignored — dangling symlinks until recreated per host. pi's runtime state (`npm/`, `sessions/`, `bin/`, caches) is written to the real `~/.pi` at run time and never lives in the repo) |
| `agents/` | `.agents/skills/{convert-documents-to-markdown,ghidra,git-master,playwright-cli,staying-current}/` + 59 vendored pstack skills (poteto's engineering workflow: `poteto-mode` entry point + playbooks, `tdd`, `architect`, `why`, `how`, `arena`, `swarm`, `interrogate`, `unslop`, `no-comments`, 24 `principle-*` leaves, etc. — vendored from `cursor/plugins` `pstack/skills/` @ `c6a1d764ee9eb0308ee099e17c04e566c76128b9` (main, Dec 2026); `statechart/scripts/test/` TLA+/Lean fixtures trimmed; re-sync with `rsync -a --exclude 'statechart/scripts/test/' <upstream>/pstack/skills/ agents/.agents/skills/`) (Agent Skills in the cross-agent standard location — read natively by both pi and opencode ≥ 1.18, no per-agent symlinks needed) |
| `misc/` | `.config/`: `hyfetch.json`, `dolphinrc`, `mimeapps.list`, `code-flags.conf` |

> Two user-level configs are deliberately **not** stowed or tracked: `~/.config/btop/btop.conf` and `~/.config/QtProject.conf`. Both are rewritten by their own applications at runtime (btop persists its full state whenever you change theme/settings in the TUI; Qt apps continuously update window geometry and dialog state), so a symlink into this repo would produce endless noise diffs. They live as real files in `$HOME` (gitignored here); on a fresh machine just launch each app once and it regenerates sensible defaults.

> Since Hyprland 0.55 the config is **Lua**: `hyprland.lua` requires per-concern files under `.config/hypr/modules/` (`monitors`, `env`, `look`, `input`, `binds`, `rules`, `autostart` — all `.lua`). Edit one concern without touching the rest. Per-host differences (monitors, env, sensitivity, binds, …) live in `modules/machine.lua` as profiles — a `default` base plus named overrides (`archfw13`, `g36archpc`, …); set `current` there per host and the rest of the tree stays identical across machines.

## Post-install steps

### TPM (tmux plugin manager)

`.tmux.conf` references TPM. After stowing:

```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
tmux source ~/.tmux.conf
# Press prefix + I (capital i) inside tmux to install plugins
# (prefix is Ctrl+b — see `set -g prefix C-b` in .tmux.conf)
```

### Zim (zsh framework)

`.zshrc` bootstraps zim automatically on first login. The bootstrap prefers the pacman-installed `/usr/share/zimfw/zimfw.zsh` and falls back to the official installer's `${ZIM_HOME}/zimfw.zsh` (user-installed), so it works on both Arch and distros where zim is installed via the official installer. Just make sure the `zimfw` package (listed in [Requirements](#requirements)) is installed — zim will self-initialize on first shell launch. On Debian/Ubuntu, also set `skip_global_compinit=1` in `~/.zshenv` to avoid double `compinit` with the distro's `/etc/zsh/zshrc`.

### AI agents (opencode + pi)

Both agents are configured through stowed files; the heavy lifting happens on first launch.

Prerequisites:

```bash
paru -S --needed uv github-cli   # uv (ghidra MCP) + gh (reviewer subagent)
```

**opencode** — plugins (`opencode-mermaid-renderer`, rate-limit fallback, todo-enforcer) auto-install from `opencode.jsonc` on first launch (needs network). Provider auth: run `opencode auth login` once — keys land in the native store at `~/.local/share/opencode/auth.json` (untracked).

**pi** — after stowing, `~/.pi/agent/auth.json` is a **dangling symlink** until you create the gitignored repo file with your own keys:

```bash
cat > ~/Code/github/dotfiles/pi/.pi/agent/auth.json <<'EOF'
{
  "zai": { "type": "api_key", "key": "..." }
}
EOF
chmod 600 ~/Code/github/dotfiles/pi/.pi/agent/auth.json
```

`~/.pi/web-search.json` (pi-web-access config) is stowed the same way but also **gitignored** — its schema takes provider API keys (`jinaApiKey`, `openaiApiKey`, …), so on a fresh machine recreate it after stowing:

```bash
cat > ~/Code/github/dotfiles/pi/.pi/web-search.json <<'EOF'
{
  "provider": "all",
  "allowBrowserCookies": true
}
EOF
```

Then install the packages listed in `settings.json`:

```bash
pi install npm:pi-web-access npm:pi-tool-display npm:@juicesharp/rpiv-ask-user-question npm:pi-tps-meter git:github.com/G36maid/pi-interactive-subagents
```

`/init` is a global prompt template (stowed at `~/.pi/agent/prompts/init.md`) ported from opencode's native init: it analyzes the repo and creates or improves `AGENTS.md` in place. Run `/init` inside pi, optionally with a focus (e.g. `/init testing setup`).

`/init-deep` is a global prompt template (stowed at `~/.pi/agent/prompts/init-deep.md`) ported from opencode's `/init-deep` command: the deep variant of `/init` that delegates discovery to 4 parallel `explore` subagents (structure/stack, commands/toolchain, conventions/quirks, anti-patterns/gotchas — auto-scaled to repo size) and synthesizes their reports into `AGENTS.md`, keeping the main session's context lean. Same usage: `/init-deep [focus]`.

`/review` is a global prompt template (stowed at `~/.pi/agent/prompts/review.md`) integrating opencode's `reviewer` subagent and `/review` command into one: a read-only deep review (goal/constraint verification, 10 quality dimensions, 10 security checks, git/gh context mining) with a PASS/FAIL verdict, saved to `review-output.md` for pasting back into the original session. Run it in a dedicated session, optionally with a focus (e.g. `/review error handling`).

**playwright-cli** (shared browser skill for both agents):

```bash
npm install -g --prefix ~/.local @playwright/cli
playwright-cli install --skills agents --global   # → ~/.agents/skills, scanned by both agents
```

Firefox-only setup: always `playwright-cli open --browser=firefox <url>` (also noted inside the installed skill).

### opencode provider keys

Two per-host patterns exist — either way, no secret is ever committed:

1. **Native (default)**: run `opencode auth login` — keys land in the untracked store at `~/.local/share/opencode/auth.json`.
2. **Stowed copy** (used on some hosts): keys live in the **stowed**, **gitignored** file
   `opencode/.local/share/opencode/auth.json`, symlinked to
   `~/.local/share/opencode/auth.json`. The repo is public, so secret content is never committed
   (`.gitignore` rule: `**/.local/share/opencode/auth.json`); stow only maintains the file's
   *location*, and each machine must supply its own keys. Format (as written by
   `opencode auth login` / `/connect`):

```json
{
  "zai-coding-plan": { "type": "api", "key": "..." },
  "opencode":        { "type": "api", "key": "..." }
}
```

`opencode.jsonc` references keys only via the auth store — no `{env:...}` and
no inline `apiKey`, so nothing secret lives in a tracked file. To use on a
fresh machine, place your own `auth.json` at that path (or run
`opencode auth login`), then `stow opencode`.

### System-level configs (not stowed)

`pacman.conf` and `paru.conf` live under `/etc/` and are not tracked here — they're upstream-managed (pacman ships `.pacnew` updates) and not worth fighting stow's `$HOME` model for. Reproduce the customizations manually:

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

`stow */` symlinks these files into `$HOME`. If real (non-symlink) versions already exist at the target paths, stow will refuse with a conflict. Move them aside first:

```bash
mkdir -p ~/.config-backup
mv ~/.zshrc ~/.zimrc ~/.tmux.conf ~/.vimrc ~/.gitconfig ~/.gdbinit \
   ~/.bashrc ~/.bash_profile ~/.config-backup/ 2>/dev/null
stow --target="$HOME" */
```

Alternatively, `stow --target="$HOME" --adopt */` overwrites the stow package's copy with your existing files (useful if you want to capture your current setup into this repo).

## Secrets policy

This repo is **public**. The `.gitignore` blocks known secret-bearing files (`hosts.yml`, `development_credentials`, `*.session`, SSH/GPG/Docker/K8s dirs, `.npmrc`, `.claude.json`, etc.). Verify with:

```bash
git ls-files | xargs grep -Eni 'gh[ops]_|sk-or-|api_key|token|password|SECRET' || echo clean
```

## License

No license file is included. These are personal configs shared publicly for reference; default copyright applies — fork and adapt for your own use, but no rights are formally granted.
