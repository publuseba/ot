#!/usr/bin/env bash
# builds ot_<version>_all.deb; usage: bash build-deb.sh [output dir]
set -e
cd "$(dirname "$0")"
umask 022
VER="$(grep -m1 '^VERSION' ot | cut -d'"' -f2)"
OUT="${1:-..}"
P="$(mktemp -d)"; trap 'rm -rf "$P"' EXIT
chmod 755 "$P"

install -Dm755 ot         "$P/usr/bin/ot"
ln -s ot "$P/usr/bin/tetris"
ln -s ot "$P/usr/bin/snake"
install -Dm644 ot.desktop "$P/usr/share/applications/ot.desktop"
install -Dm644 ot.png     "$P/usr/share/icons/hicolor/96x96/apps/ot.png"
install -Dm644 ot.png     "$P/usr/share/pixmaps/ot.png"
install -Dm644 ../LICENSE "$P/usr/share/doc/ot/copyright"
mkdir -p "$P/DEBIAN"

cat > "$P/DEBIAN/control" <<CTL
Package: ot
Version: $VER
Architecture: all
Maintainer: publuseba <https://github.com/publuseba/ot>
Depends: python3, python3-gi, python3-gi-cairo, gir1.2-gtk-3.0, gir1.2-vte-2.91
Recommends: neofetch, fonts-noto-color-emoji
Conflicts: vitetris, nsnake
Section: x11
Priority: optional
Homepage: https://freesof.org/ot
Description: Orizon OS Terminal
 A minimalist terminal built on GTK3 and VTE, with built-in tetris and snake.
CTL

cat > "$P/DEBIAN/postinst" <<'SH'
#!/bin/sh
set -e
[ "$1" = configure ] || exit 0

# copies made by the old install.sh would shadow the package
update-alternatives --remove x-terminal-emulator /usr/local/bin/ot >/dev/null 2>&1 || true
rm -f /usr/local/bin/ot /usr/local/bin/ot-update /usr/local/share/ot/update.sh
rmdir /usr/local/share/ot 2>/dev/null || true
for g in tetris snake; do
  [ -L "/usr/local/bin/$g" ] && rm -f "/usr/local/bin/$g"
done

update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /usr/bin/ot 100

u="${SUDO_USER:-}"
KW="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
if [ -n "$u" ] && [ "$u" != root ] && [ -n "$KW" ]; then
  sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalApplication ot || true
  sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalService ot.desktop || true
  sudo -u "$u" -H "$KW" --file kglobalshortcutsrc --group services --group ot.desktop --key _launch "Ctrl+Alt+T,Ctrl+Alt+T,terminal" || true
  sudo -u "$u" -H "$KW" --file kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch "none,Ctrl+Alt+T,Konsole" || true
fi
exit 0
SH

cat > "$P/DEBIAN/prerm" <<'SH'
#!/bin/sh
set -e
if [ "$1" = remove ]; then
  update-alternatives --remove x-terminal-emulator /usr/bin/ot || true
  u="${SUDO_USER:-}"
  KW="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
  if [ -n "$u" ] && [ "$u" != root ] && [ -n "$KW" ]; then
    sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalApplication konsole || true
    sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalService org.kde.konsole.desktop || true
    sudo -u "$u" -H "$KW" --file kglobalshortcutsrc --group services --group ot.desktop --key _launch --delete || true
    sudo -u "$u" -H "$KW" --file kglobalshortcutsrc --group services --group org.kde.konsole.desktop --key _launch --delete || true
  fi
fi
exit 0
SH
chmod 755 "$P/DEBIAN/postinst" "$P/DEBIAN/prerm"

dpkg-deb --root-owner-group --build "$P" "$OUT/ot_${VER}_all.deb"
