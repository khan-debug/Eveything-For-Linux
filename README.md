# Everything For Linux

A fast, keyboard-driven file search for your whole Linux system, inspired by Everything on Windows. Built with `fd`, `fzf` and `kitty`.

## Features

- Search every file and folder on your system
- Image previews in the terminal
- File details: size, type, dates, permissions, owner
- Vim-style command mode
- Multi-select with `Tab`

## Requirements

- Linux with GNOME (other desktops need a manual shortcut)
- `kitty`, `fzf` 0.58+, `fd`, `file`, `xdg-utils` (the installer handles these)
- `nautilus` for the `:d` command
- Package manager: `dnf`, `apt`, `pacman` or `zypper`

## Install

```bash
git clone https://github.com/khan-debug/<repo-name>.git
cd <repo-name>
bash install.sh              # shortcut: Super+F
bash install.sh '<Super>e'   # or choose your own
```

Run it as your normal user, not with `sudo`.

## Usage

Press `Super+F` and start typing.

| Key | Action |
|---|---|
| `Enter` | Open the file or folder |
| `Tab` | Select multiple items |
| `Esc` | Switch between search and command mode |
| `Esc` then `q` | Close |
| `Esc` then `→` | Search inside the selected folder |
| `Esc` then `←` | Go up to the parent folder |

### Commands

Press `Esc`, type a command, then press `Enter`.

| Command | Action |
|---|---|
| `:d` | Show in Files |
| `:c` | Open in code editor |
| `:mv <dir>` | Move to folder |
| `:cp <dir>` | Copy to folder |
| `:link <dir>` | Create a symlink in folder |
| `:q` | Quit |

`mv` and `cp` do not overwrite existing files.

### Search syntax

| Query | Matches |
|---|---|
| `.pdf$` | Files ending in `.pdf` |
| `'report` | Exact text `report` |
| `/Documents/ .py$` | Python files under Documents |
| `!node_modules` | Excludes matches |

## Configuration

Edit `~/.local/bin/everything`:

- **Editor:** change `EDITOR_CMD=` (use a GUI editor such as `zed` or `code`)
- **Window size:** change `initial_window_width` and `initial_window_height`
- **Excluded folders:** edit the `--exclude` options in the `--list` section

## Uninstall

```bash
rm ~/.local/bin/everything
```

Then delete the shortcut in Settings → Keyboard → Custom Shortcuts.
