# Dotfiles jj conventions

Read this reference only when working in `~/.dotfiles`, editing its jj config, or choosing a revision message for that repository.

## Config conventions

These match the repository owner's current setup and are worth preserving or extending:

```toml
[user]
name = "…"
email = "…"

[ui]
default-command = "log"         # bare `jj` shows log
bookmark-list-sort-keys = ["committer-date-"]
diff-editor = ":builtin"
pager = "less -FR"

[fsmonitor]
backend = "watchman"
watchman.register-snapshot-trigger = true

[revset-aliases]
# Revisions that are mine and still mutable — the daily working set.
'mine()' = 'mutable() & author.email(exact:"<my-email>")'
# Ready-to-push: mutable + has a local bookmark that's ahead of its remote.
'ready()' = 'bookmarks() & mutable() & ~remote_bookmarks()'

[aliases]
l     = ["log", "-r", "::@ | @::"]
tug   = ["bookmark", "move", "--from", "closest_bookmark(@-)", "--to", "@-"]
# `tug` moves the nearest bookmark to @- — handy after stacking commits.

[template-aliases]
'format_short_change_id(id)' = 'id.shortest(8)'

[git]
push-bookmark-prefix = ""
```

Only suggest config changes the user asked for; never rewrite `config.toml` merely because this reference lists conventions.

## Commit messages

Write commit messages and `jj describe` bodies as `type(scope): summary`.

- Scope is the top-level config directory: `hypr`, `nvim`, `zsh`, `zed`, `kitty`, `yazi`, `rofi`, `mpv`, `starship`, `ashell`, `mxbin`, `jj`, `latex`, `skills`, and so on.
- Hyprland-related changes use `hypr`, including supporting scripts that exist only for the Hyprland config.
- Neovim-related changes use `nvim`.
- Skill instruction changes use `docs(skills): ...`.
- Pure file reorganization uses `refactor(scope): ...`.
- One type and one scope describe one coherent purpose. Split unrelated changes.
- The summary is short English, describes what changed, and has no trailing period.

Examples:

- `refactor(hypr): migrate Hyprland config to Lua modules`
- `fix(nvim): improve LSP server detection and restart commands`
- `feat(zsh): add atuin history keybindings`
- `docs(skills): rewrite jujutsu-first workflow guidance`
