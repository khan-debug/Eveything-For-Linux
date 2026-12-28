#!/usr/bin/env bash
# Everything For Linux - installer (GNOME)
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/everything"
BIN="$HOME/.local/bin"
KEY="${1:-<Super>f}"

die() { echo "Error: $*" >&2; exit 1; }

[ "$EUID" -ne 0 ] || die "run as your normal user, not with sudo"
[ -f "$SRC" ] || die "'everything' not found next to install.sh"

echo "==> Installing dependencies"
if   command -v dnf     >/dev/null; then sudo dnf install -y kitty fzf fd-find file xdg-utils
elif command -v apt-get >/dev/null; then sudo apt-get update && sudo apt-get install -y kitty fzf fd-find file xdg-utils
elif command -v pacman  >/dev/null; then sudo pacman -S --needed --noconfirm kitty fzf fd file xdg-utils
elif command -v zypper  >/dev/null; then sudo zypper install -y kitty fzf fd file xdg-utils
else die "unsupported package manager; install kitty, fzf, fd and file manually"
fi

mkdir -p "$BIN"
# Debian/Ubuntu name the binary fdfind
if ! command -v fd >/dev/null && command -v fdfind >/dev/null; then
    ln -sf "$(command -v fdfind)" "$BIN/fd"
fi

ver="$(fzf --version | awk '{print $1}')"
[ "$(printf '%s\n' 0.58.0 "$ver" | sort -V | head -n1)" = "0.58.0" ] ||
    die "fzf $ver is too old (need 0.58+): https://github.com/junegunn/fzf"

echo "==> Installing everything"
install -m 755 "$SRC" "$BIN/everything"

for e in zed code codium gnome-text-editor gedit; do
    if PATH="$BIN:$PATH" command -v "$e" >/dev/null; then
        sed -i "s/^EDITOR_CMD=.*/EDITOR_CMD=$e/" "$BIN/everything"
        echo "Editor: $e"
        break
    fi
done

command -v nautilus >/dev/null || echo "Warning: nautilus not found, :d will not work"

echo "==> Adding shortcut $KEY"
if command -v gsettings >/dev/null && [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]]; then
    base=org.gnome.settings-daemon.plugins.media-keys
    path=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/everything/
    list="$(gsettings get $base custom-keybindings)"
    if [[ "$list" != *"$path"* ]]; then
        if [[ "$list" == "@as []" ]]; then list="['$path']"
        else list="${list%]}, '$path']"
        fi
        gsettings set $base custom-keybindings "$list"
    fi
    gsettings set "$base.custom-keybinding:$path" name "Everything For Linux"
    gsettings set "$base.custom-keybinding:$path" command "$BIN/everything"
    gsettings set "$base.custom-keybinding:$path" binding "$KEY"
else
    echo "Not GNOME: bind a key to $BIN/everything manually"
fi

echo "Done. Press $KEY to open Everything For Linux."