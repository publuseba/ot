#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo: sudo ./install.sh"; exit 1; }

apt-get update
apt-get install -y python3 python3-gi gir1.2-gtk-3.0 gir1.2-vte-2.91 neofetch vitetris nsnake fonts-noto-color-emoji

install -Dm755 ot        /usr/local/bin/ot
install -Dm644 ot.desktop /usr/share/applications/ot.desktop
install -Dm644 ot.png    /usr/share/icons/hicolor/96x96/apps/ot.png
install -Dm644 ot.png    /usr/share/pixmaps/ot.png
rm -f /usr/share/kio/servicemenus/ot-here.desktop

install -Dm755 update.sh /usr/local/share/ot/update.sh
install -Dm755 ot-update /usr/local/bin/ot-update

link_game() {
  local name="$1" c; shift
  for c in "$@"; do
    if [ -x "$c" ] && [ "$c" != "/usr/local/bin/$name" ]; then
      ln -sf "$c" "/usr/local/bin/$name"
      return 0
    fi
  done
  echo "Warning: could not find the binary for '$name'"
}
link_game tetris /usr/games/tetris /usr/games/vitetris /usr/bin/tetris /usr/bin/vitetris /usr/local/games/tetris
link_game snake  /usr/games/nsnake /usr/bin/nsnake /usr/local/games/nsnake

update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/local/bin/ot 100 2>/dev/null || true
update-alternatives --set x-terminal-emulator /usr/local/bin/ot 2>/dev/null || true

gtk-update-icon-cache -f /usr/share/icons/hicolor 2>/dev/null || true
update-desktop-database 2>/dev/null || true

TARGET_USER="${SUDO_USER:-}"
if [ -n "$TARGET_USER" ] && [ "$TARGET_USER" != root ]; then
  KW="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
  if [ -n "$KW" ]; then
    sudo -u "$TARGET_USER" -H "$KW" --file kdeglobals --group General --key TerminalApplication ot || true
    sudo -u "$TARGET_USER" -H "$KW" --file kdeglobals --group General --key TerminalService ot.desktop || true
    # Ctrl+Alt+T opens ot: take the shortcut away from konsole and give it to ot
    sudo -u "$TARGET_USER" -H "$KW" --file kglobalshortcutsrc --group services --group ot.desktop --key _launch "Ctrl+Alt+T,Ctrl+Alt+T,terminal" || true
    sudo -u "$TARGET_USER" -H "$KW" --file kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch "none,Ctrl+Alt+T,Konsole" || true
  fi
fi
kbuildsycoca6 2>/dev/null || kbuildsycoca5 2>/dev/null || true
echo "Ctrl+Alt+T opens ot (KDE: takes effect after you log out and in again)."
echo "Ready. Now start with 'ot'. Update later with 'ot-update'. Games: 'tetris' and 'snake'."
