EVERYTHING FOR LINUX
====================

A fast, keyboard-driven file search utility for Linux inspired by
Voidtools' Everything -- powered by fd, fzf, and kitty.


REQUIREMENTS
------------
The installer automatically installs these packages on Fedora (dnf),
Debian/Ubuntu (apt), Arch (pacman), and openSUSE (zypper):

  - kitty
  - fzf (0.58.0 or newer)
  - fd (fd-find)
  - file
  - xdg-utils
  - nautilus (optional, required for :d)


INSTALLATION
------------
Note: Run as your normal user, NOT with sudo.

1. Remote (One-Line Install, No Clone Required)
   Downloads the required files into a temporary directory, installs
   them, and cleans up automatically when finished:

   curl -fsSL https://raw.githubusercontent.com/khan-debug/Eveything-For-Linux/main/install.sh | bash

   To use a custom GNOME shortcut (default is <Super>f):

   curl -fsSL https://raw.githubusercontent.com/khan-debug/Eveything-For-Linux/main/install.sh | bash -s -- "<Super>space"

2. Local (From Cloned Repo)

   git clone https://github.com/khan-debug/Eveything-For-Linux.git
   cd Eveything-For-Linux
   chmod +x install.sh
   ./install.sh


WHAT GETS INSTALLED
-------------------
  - App & Icon:     ~/.local/bin/Everything/ (everything and logo.png)
  - CLI Symlink:    ~/.local/bin/everything
  - Desktop Entry:  ~/.local/share/applications/everything.desktop
  - GNOME Shortcut: Bound to <Super>f (or your custom keybinding)


USAGE
-----
  - Press Super + F (or launch "Everything" from your application menu).
  - Or run "everything" from a terminal (if ~/.local/bin is in your PATH).

Non-GNOME users:
  Bind your preferred keyboard shortcut manually to:
  ~/.local/bin/Everything/everything


UNINSTALL
---------
  rm -rf ~/.local/bin/Everything ~/.local/bin/everything ~/.local/share/applications/everything.desktop
  update-desktop-database ~/.local/share/applications 2>/dev/null || true

On GNOME, remove the "Everything For Linux" shortcut under:
  Settings -> Keyboard -> Keyboard Shortcuts -> Custom Shortcuts