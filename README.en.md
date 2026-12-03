# Dotfiles

> English translation of [README.md](./README.md), which is the canonical
> (Chinese) version.

Personal dotfiles for a Hyprland-based Wayland environment on Arch Linux.
Configuration is managed in this repository (with [Jujutsu](https://github.com/martinvonz/jj))
and symlinked into place by `mxbin/deploy.py`. A small amount of per-machine
runtime state is copied from an example only on first deployment.

## Overview

The desktop itself is intentionally small — three pieces for the environment,
and everything else is just normal application config:

- **Desktop environment (minimal)**: Hyprland (window manager), Rofi (launcher),
  Noctalia (bar, wallpaper, lockscreen, etc.)
- **Text editing**: Neovim (LazyVim), Zed
- **Terminal & shell**: Kitty, Zsh, Starship
- **Media**: mpv
- **Input method**: Fcitx5 + Metasequoia IME
- **Version control**: Jujutsu
- **Other tools**: Yazi (file manager), Omasnap (screenshot), Cava (audio
  visualizer)

## Installation

```bash
# Clone the repository
git clone <your-repo-url> ~/.dotfiles
cd ~/.dotfiles

# Deploy (creates symlinks into your home directory)
uv run mxbin/deploy.py
```

`deploy.py` never overwrites an existing non-symlink file; it prints a warning
and skips those entries instead. The Noctalia state file is likewise initialized
only when absent and is never overwritten.

## Directory guide

Config directories, grouped by what they configure. “Deployed to” is where
`deploy.py` places them in your home directory. Static configuration is
symlinked, while runtime state is copied only once.

### Desktop environment

| Path | Deployed to | Purpose |
|---|---|---|
| `hypr/` | `~/.config/hypr` | Hyprland config: `hyprland.lua`, Lua modules in `configs/`, and plugin configs in `plugins/` |
| `misc/hyprwarp/` | `~/.config/hyprwarp` | Hyprwarp pointer-selection grid and callback config |
| `rofi/` | `~/.config/rofi` | Rofi launcher themes and config |
| `fuzzel/` | `~/.config/fuzzel` | Fuzzel launcher config and theme |
| `noctalia/` | `~/.config/noctalia/{config.toml,templates/}`, `~/.local/share/dbus-1/services/org.freedesktop.Notifications.service`; `settings.example.toml` is copied to `~/.local/state/noctalia/settings.toml` on first deployment | Noctalia static config, notification bus activation, theme templates, and local-state initialization |

`org.freedesktop.Notifications.service` is a per-user D-Bus activation override.
If a notification arrives while Noctalia is restarting, D-Bus starts Noctalia
instead of mako, swaync, or the KDE notification component taking the bus.

### Text editing

| Path | Deployed to | Purpose |
|---|---|---|
| `nvim/` | `~/.config/nvim` | Neovim configuration (LazyVim-based); see `nvim/README.md` |
| `zed/` | `~/.config/zed` | Zed editor settings |

### Terminal & shell

| Path | Deployed to | Purpose |
|---|---|---|
| `kitty/` | `~/.config/kitty` | Kitty terminal config and themes |
| `zsh/` | `~/.zshrc` + `~/.config/zsh` | Zsh rc file and module config |
| `starship/` | `~/.config/starship` | Starship prompt configuration |

### Media

| Path | Deployed to | Purpose |
|---|---|---|
| `mpv/` | `~/.config/mpv` | mpv media player config |

### Input method (Fcitx5 + Metasequoia)

No dedicated config directory here. Fcitx5 is started from the Hyprland
autostart, while Metasequoia manages its dictionaries, themes, and user settings
through its own first-run setup and settings application.

### Other tools

| Path | Deployed to | Purpose |
|---|---|---|
| `yazi/` | `~/.config/yazi` | Yazi file manager config |
| `flameshot/` | `~/.config/flameshot` | Legacy Flameshot screenshot tool settings (Omasnap is the current screenshot tool) |
| `cava/` | `~/.config/cava` | Cava audio visualizer config |

### Repository automation & meta

| Path | Deployed to | Purpose |
|---|---|---|
| `mxbin/` | `~/.mxbin` | Personal scripts and tools (deploy.py, …) |
| `systemd/` | `~/.config/systemd/user` | systemd user units (see “systemd user units” below) |
| `misc/patch/` | `~/.config/qq-flags.conf` + `~/.local/share/applications` | Program patches: launch flags and `.desktop` overrides (see below) |
| `skills/` | installed via `mxbin/deploy-skills` | Codex/agent skill packages (jujutsu-first, obsidian, system-security-health, image-ocr) |
| `jj/` | `~/.config/jj/config.toml` | Jujutsu version-control config |
| `latex/` | `~/.latexmkrc` | LaTeX build settings (latexmk) |

### `misc/patch/` — program patches

`misc/patch/` collects small overrides that tweak how third-party programs run,
instead of holding their full config trees:

- `qq-flags.conf` adds command-line flags to Linux QQ. Note: this file is only
  read by the Arch AUR `linuxqq` launcher wrapper (`/usr/bin/linuxqq`, shipped
  as `linuxqq.sh` in the PKGBUILD); official .deb/.rpm packages and other AUR
  variants may not honor it. See the header inside the file for details.
- `applications/*.desktop` are user-level `.desktop` patches, deployed to
  `~/.local/share/applications` so they show up in the app menu.

### `_deprecated/` — archived configs

Configs that are no longer used live here for reference instead of being
deleted: notification daemon `dunst`, status bar `waybar`, an older Hyprland
config layout, the `ashell` shell-scripting library config, and the
hyprlock/hyprlauncher pair (screen lock, notifications, and launcher are
provided by Noctalia). The idle lock timer is still driven by hypridle,
configured in `hypr/hypridle.conf`. These deprecated files are intentionally
**not** in `deploy.py`.

## Custom scripts (mxbin)

Highlights; the full inventory lives in `mxbin/`:

- `deploy.py` — symlink deployment script (see above)
- `deploy-skills` — installs the `skills/` packages
- `screenShot.sh`, `flameshot-gui`, `flameshot-full`, `clipimg`, `clipboard.sh` —
  legacy Flameshot screenshot helpers and clipboard helpers
- `pdf2png` — renders every PDF page to PNG (300 DPI, next to the source file)
- `chwp`, `noctalia-wallpaper-sync` — wallpaper tooling
- `hyprsunsetctl`, `log-health` — Hyprland session helpers and diagnostics
- `caps_use_for_shurufa.sh` — Caps Lock remapping for input methods

## systemd user units

Units under `systemd/user/` are symlinked to `~/.config/systemd/user` by
`deploy.py` and work together with the scripts in `mxbin/`:

| Unit | Type | Purpose |
|---|---|---|
| `wallpaper-link-sync.path` | path | Watches Noctalia state files (`~/.local/state/noctalia/settings.toml`, `wallpaper_shuffle.json`) for changes |
| `wallpaper-link-sync.service` | oneshot | Runs `noctalia-wallpaper-sync` on change to point Hyprland’s `wallpaper.link` at Noctalia’s current wallpaper |

Enable them with:

```bash
systemctl --user enable --now wallpaper-link-sync.path
```

## Configuration details

### Hyprland

- Located in `hypr/`
- Main config is Lua-driven (`hyprland.lua` + `configs/*.lua`), covering
  autostart, binds, monitors, window rules, workspaces, and gestures
- Autostart includes fcitx5 and the cliphist text/image watchers

### Neovim

- LazyVim-based configuration, located in `nvim/`
- See `nvim/README.md` for editor-specific details

### Kitty

- Multiple theme support (current, dank), located in `kitty/`

## Notes

- Configuration files are managed via symbolic links
- Existing files will not be overwritten (check deployment script output)
- Tested on Arch Linux with a Wayland session

## License

[MIT](./LICENSE)
