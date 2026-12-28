#!/usr/bin/env bash
# Everything For Linux - installer (GNOME)
set -euo pipefail

REPO_SLUG="khan-debug/Eveything-For-Linux"
BRANCH="main"
RAW_BASE="https://raw.githubusercontent.com/$REPO_SLUG/$BRANCH"

APP_DIR="$HOME/.local/bin/Everything"
BIN_LINK="$HOME/.local/bin/everything"
DESKTOP_DIR="$HOME/.local/share/applications"
KEY="${1:-<Super>f}"

die() { echo "Error: $*" >&2; exit 1; }

[ "$EUID" -ne 0 ] || die "run as your normal user, not with sudo"

# Determine source directory: local repo if files exist, otherwise download to temp dir
TMP_DIR=""
cleanup() {
    if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
        rm -rf "$TMP_DIR"
    fi
}
trap cleanup EXIT INT TERM

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-}")" 2>/dev/null && pwd || true)"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/everything" ] && [ -f "$SCRIPT_DIR/logo.png" ]; then
    SRC_DIR="$SCRIPT_DIR"
else
    echo "==> Downloading Everything For Linux files..."
    command -v curl >/dev/null || die "curl is required for remote installation"
    TMP_DIR="$(mktemp -d)"
    curl -fsSL "$RAW_BASE/everything" -o "$TMP_DIR/everything" || die "failed to download 'everything'"
    curl -fsSL "$RAW_BASE/logo.png" -o "$TMP_DIR/logo.png" || die "failed to download 'logo.png'"
    SRC_DIR="$TMP_DIR"
fi

SRC="$SRC_DIR/everything"
LOGO="$SRC_DIR/logo.png"

echo "==> Installing dependencies"
if   command -v dnf     >/dev/null; then sudo dnf install -y kitty fzf fd-find file xdg-utils
elif command -v apt-get >/dev/null; then sudo apt-get update && sudo apt-get install -y kitty fzf fd-find file xdg-utils
elif command -v pacman  >/dev/null; then sudo pacman -S --needed --noconfirm kitty fzf fd file xdg-utils
elif command -v zypper  >/dev/null; then sudo zypper install -y kitty fzf fd file xdg-utils
else die "unsupported package manager; install kitty, fzf, fd and file manually"
fi

mkdir -p "$APP_DIR" "$DESKTOP_DIR"

# Debian/Ubuntu name the binary fdfind
if ! command -v fd >/dev/null && command -v fdfind >/dev/null; then
    ln -sf "$(command -v fdfind)" "$APP_DIR/fd"
fi

ver="$(fzf --version | awk '{print $1}')"
[ "$(printf '%s\n' 0.58.0 "$ver" | sort -V | head -n1)" = "0.58.0" ] ||
    die "fzf $ver is too old (need 0.58+): https://github.com/junegunn/fzf"

echo "==> Installing Everything into $APP_DIR"
install -m 755 "$SRC" "$APP_DIR/everything"
install -m 644 "$LOGO" "$APP_DIR/logo.png"
ln -sf "$APP_DIR/everything" "$BIN_LINK"

for e in zed code codium gnome-text-editor gedit; do
    if PATH="$APP_DIR:$HOME/.local/bin:$PATH" command -v "$e" >/dev/null; then
        sed -i "s|^EDITOR_CMD=.*|EDITOR_CMD=$e|" "$APP_DIR/everything"
        echo "Editor: $e"
        break
    fi
done

echo "==> Creating desktop entry"
cat > "$DESKTOP_DIR/everything.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Everything
Comment=Fast file search utility
Exec=$APP_DIR/everything %u
Icon=$APP_DIR/logo.png
Terminal=false
Categories=Utility;FileTools;
StartupNotify=true
EOF

command -v update-desktop-database >/dev/null && update-desktop-database "$DESKTOP_DIR" || true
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
    gsettings set "$base.custom-keybinding:$path" command "$APP_DIR/everything"
    gsettings set "$base.custom-keybinding:$path" binding "$KEY"
else
    echo "Not GNOME: bind a key to $APP_DIR/everything manually"
fi

echo "Done. Press $KEY to open Everything For Linux."