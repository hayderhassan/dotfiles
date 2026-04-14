# ⚡ Dotfiles

Minimal, fast, and portable terminal-focused dotfiles for macOS and Linux.

No frameworks. No bloat. Just clean, modular config.

---

## ✨ Features

- ⚡ Fast modular Zsh with vi mode and custom prompt (gitstatus)
- 🔍 `fzf` + `zoxide` for fuzzy finding and smart directory jumping
- 🖥️ `tmux` with catppuccin theme, resurrect, and continuum
- 🐱 Kitty terminal config
- ✏️ Vim with catppuccin, fern.vim explorer, fzf.vim, and ALE linting
- 📦 Single installer with backup, rollback, and dry-run support
- 🗂️ XDG-first layout throughout
- 🔌 Runtime/plugin state kept out of the repo

---

## 📁 Structure

```text
.
├── install.sh       # Entry point
├── scripts/         # Installer modules + utility scripts
├── zsh/             # Shell config
├── vim/             # Editor config
├── tmux/            # Multiplexer config
└── kitty/           # Terminal config
```

---

## 🐚 Zsh

Custom modular shell config with vi mode, async git prompt, and fast startup.

### Features

- Vi mode with instant escape and full backspace support
- Custom two-line prompt: hostname, path, git branch/status, timestamp
- Async git status via [gitstatus](https://github.com/romkatv/gitstatus)
- `fzf` integration (file finder, history search, directory jump)
- `zoxide` as `cd` replacement
- Autosuggestions, syntax highlighting, fzf-tab completion
- Compiled plugins for faster load
- History stored in XDG state, shared across sessions

### Structure

```text
zsh/
├── .zshenv              # XDG paths, PATH, environment
├── .zprofile            # Login shell: SSH agent, brew, pyenv, rust
├── .zshrc               # Module loader
├── zshenv.sh            # Bootstrap (copied to ~/.zshenv)
├── local.zsh.example    # Machine-specific overrides template
├── modules/
│   ├── core.zsh         # Sources all core/* files
│   ├── completion.zsh   # compinit + styles
│   ├── keybinds.zsh     # Vi mode + backspace fixes
│   ├── tools.zsh        # fzf + zoxide
│   ├── prompt.zsh       # Custom prompt with gitstatus
│   └── plugins.zsh      # fzf-tab, autosuggestions, syntax highlighting
├── core/
│   ├── options.zsh      # setopts
│   ├── history.zsh      # History config
│   ├── functions.zsh    # Utility functions
│   ├── env.zsh          # Tool init (pyenv, fnm)
│   ├── colors.zsh       # Colour palette constants
│   ├── editors.zsh      # EDITOR, PAGER, bat
│   └── aliases.zsh      # All aliases
├── completion/          # Completion styles
└── tools/               # fzf and zoxide config
```

### Load order

`.zshenv` → `.zprofile` (login only) → `.zshrc` → core → completion → keybinds → tools → prompt → plugins

---

## ✏️ Vim

Lightweight editor config used primarily as `$EDITOR` for git commits and quick edits. Catppuccin theme consistent with tmux.

### Features

- Catppuccin macchiato theme
- File explorer sidebar (fern.vim) with create, rename, delete
- Fuzzy file/buffer finder (fzf.vim)
- Buffer tabline with dirty indicators
- ALE linting with lightline integration
- Git signs in the gutter (gitgutter)
- Smart save (prompts for filename on unnamed buffers)
- Persistent undo across sessions
- XDG-compliant plugin/data paths

### Key bindings

| Key | Action |
|-----|--------|
| `Space e` | Toggle file explorer |
| `Space f` | Fuzzy find files |
| `Space b` | Fuzzy find buffers |
| `Space g` | Ripgrep search |
| `Tab` / `Shift+Tab` | Next / previous buffer |
| `Space x` | Close buffer |
| `Space \|` | Vertical split |
| `Space -` | Horizontal split |
| `Ctrl+h/j/k/l` | Navigate splits (wraps) |
| `Ctrl+s` | Save (prompts if unnamed) |
| `Ctrl+q` | Quit |

### Structure

```text
vim/
├── vimrc                # Entry point
├── settings/
│   ├── configs.vim      # Options, display, explorer
│   ├── plugins.vim      # vim-plug + plugin list + theme
│   └── mappings.vim     # Keybindings, fern, buffers, splits
└── plugins/
    ├── lightline.vim    # Statusline + buffer tabline
    ├── ale.vim          # Linter config
    └── gitgutter.vim    # Git sign config
```

---

## 🖥️ Tmux

Multiplexer with catppuccin theme, session persistence, and SSH host detection.

### Features

- `Ctrl+a` prefix (nested session support via `Ctrl+b`)
- Catppuccin macchiato status bar with session, command, path, date/time
- SSH hostname detection in status bar
- Prefix/copy/zoom mode indicators
- `tmux-resurrect` + `tmux-continuum` for session persistence
- `tmux-yank` for clipboard integration
- `tmux-fzf` for fuzzy session/window/pane search (`prefix + F`)
- Mouse support, focus events, instant escape
- Splits and new windows preserve working directory

### Key bindings

| Key | Action |
|-----|--------|
| `prefix + \|` | Vertical split |
| `prefix + -` | Horizontal split |
| `prefix + c` | New window (preserves cwd) |
| `prefix + x` | Kill pane |
| `prefix + X` | Kill window |
| `prefix + r` | Reload config |
| `Shift + arrows` | Navigate panes (stays zoomed) |
| `prefix + h/j/k/l` | Resize panes |
| `prefix + Left/Right` | Previous/next window |
| `prefix + F` | Fuzzy search (tmux-fzf) |

### Structure

```text
tmux/
├── tmux.conf            # Main config
├── catppuccin.conf      # Theme + status bar
└── scripts/
    └── ssh-host.sh      # Detects SSH hostname for status bar
```

---

## 🐱 Kitty

Minimal terminal config with catppuccin theme.

### Features

- Native `xterm-kitty` terminfo (true colour, undercurl, hyperlinks)
- JetBrainsMono Nerd Font
- Beam cursor with blink
- Powerline tab bar
- macOS-native keybindings (`Cmd+T`, `Cmd+W`, `Cmd+C/V`)
- Remote control enabled (for scripting)

### Structure

```text
kitty/
├── kitty.conf           # Terminal config
└── current-theme.conf   # Catppuccin theme colours
```

---

## 📦 Scripts

Installer modules and utility commands.

### Structure

```text
scripts/
├── common.sh           # Installer core (symlinks, backup, rollback, packages)
├── zsh.sh              # Zsh installer (plugins, history migration, compile)
├── vim.sh              # Vim installer (vim-plug, headless PlugInstall)
├── tmux.sh             # Tmux installer (TPM, plugin cleanup)
├── kitty.sh            # Kitty installer
└── bin/                # Utility scripts (symlinked to ~/.local/bin)
    ├── dotfiles-backup
    └── dotfiles-restore
```

### Installer features

- Atomic symlinks (temp file + mv) prevent broken links
- Automatic backup before overwriting anything
- Rollback on failure (reverse-ordered undo log)
- Dry-run mode (`-d` flag or `DRY_RUN=1` env var)
- Idempotent — re-running skips already-correct state
- Platform detection (brew on macOS, apt on Ubuntu)
- Compatibility shims (`bat` → `batcat`, `fd` → `fdfind`)

---

## 🚀 Installation

```sh
git clone https://github.com/hayderhassan/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
sh install.sh
```

### Specific targets

```sh
sh install.sh zsh vim tmux kitty
```

### Dry run

```sh
sh install.sh -d
# or
DRY_RUN=1 sh install.sh
```

---

## 🗂️ Machine-specific config

Copy the example and edit for your machine:

```sh
cp ~/.config/zsh/local.zsh.example ~/.config/zsh/local.zsh
```

This file is gitignored and sourced early (from `.zshenv`) for variables needed by the login shell. Use it for:

- `PROMPT_HOSTNAME` — short name shown in the prompt
- `SSH_KEY` — path to your SSH private key
- `NODE_EXTRA_CA_CERTS` — corporate proxy cert path

---

## 🧠 Design principles

- Speed first — lazy-load where possible, compile plugins
- Clean separation between config, cache, state, and plugins
- XDG-compliant wherever practical
- Portable across macOS and Linux (Ubuntu)
- No secrets or machine-specific hardcoding in the repo
- Keep generated/vendor/runtime files out of the repo

---

## 🛠️ Utilities

### Backup

```sh
dotfiles-backup              # backup all configs
dotfiles-backup zsh tmux     # backup specific targets
```

### Restore

```sh
dotfiles-restore                         # list available backups
dotfiles-restore 20260710T001234         # restore all from timestamp
dotfiles-restore 20260710T001234 zsh     # restore specific component
```

Backups are stored in `~/.local/state/dotfiles/backups/`.

---

## 🧪 Quick checks

```sh
exec zsh                              # reload shell
zsh -i -c exit                        # verify startup has no errors
time zsh -i -c exit                   # measure startup time
tmux source-file ~/.tmux.conf         # reload tmux
```

---

## 📄 License

Use freely.
