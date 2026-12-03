#!/usr/bin/env bash

WHATIF=0; PURGE=0; COLOR=1
for a in "$@"; do
  case "$a" in
    -WhatIf|--whatif) WHATIF=1 ;;
    -Purge|--purge)   PURGE=1 ;;
    -NoColor|--no-color) COLOR=0 ;;
    -h|-\?|--help|-Help)
      printf '%s\n' "sudo bash uninstall.sh              delete ot" \
        "sudo bash uninstall.sh -Purge       + delete neofetch, vitetris, nsnake, python3-gi, gir1.2-vte-2.91" \
        "bash uninstall.sh -WhatIf           show, what the script does, but deletes nothing" \
        "bash uninstall.sh -NoColor          no color"
      exit 0 ;;
  esac
done
[ -t 1 ] || COLOR=0

if [ "$COLOR" = 1 ]; then
  BG=$'\e[48;2;1;36;86m'; FG=$'\e[97m'; YEL=$'\e[93m'; GRN=$'\e[92m'; RED=$'\e[91m'
  CYN=$'\e[96m'; GRY=$'\e[37m'; RST=$'\e[0m'
  printf '%s%s\e[H\e[2J' "$BG" "$FG"
  trap 'printf "%s\e[0m\n" "$RST"' EXIT
else
  BG=; FG=; YEL=; GRN=; RED=; CYN=; GRY=; RST=
fi

say()  { printf '%s%s%s\n' "$FG" "$*" "$BG$FG"; }
ps()   { printf '%sPS %s>%s %s%s%s %s\n' "$FG" "$PWD" "$FG" "$YEL" "$1" "$FG" "$2"; }
ok()   { printf '%s%s%s\n' "$GRN" "$*" "$FG"; }
err()  { printf '%s%s%s\n' "$RED" "$*" "$FG"; }
progress() {
  local p=$1 w=30 f e
  f=$(( p * w / 100 )); e=$(( w - f ))
  printf '\r%s%-22s%s [%s%s%s%s] %3d%%' "$CYN" "$2" "$FG" \
    "$GRN" "$(printf '#%.0s' $(seq 1 $f) 2>/dev/null)" "$GRY" "$(printf '.%.0s' $(seq 1 $e) 2>/dev/null)" "$p"
  printf '%s' "$FG"
}

say "ot Uninstall-Package v1.0"
[ "$WHATIF" = 1 ] && say "What if: -WhatIf mode, nothing will be deteled."
say ""

if [ "$WHATIF" = 0 ] && [ "$(id -u)" -ne 0 ]; then
  err "Remove-Item : Access to the path is denied."
  err "    + CategoryInfo : PermissionDenied: (ot:String) [Remove-Item]"
  err "    + Hint         : run with sudo ./uninstall.sh"
  exit 1
fi

TARGETS=(
  /usr/local/bin/ot
  /usr/local/bin/ot-update
  /usr/local/share/ot
  /usr/share/applications/ot.desktop
  /usr/share/icons/hicolor/96x96/apps/ot.png
  /usr/share/pixmaps/ot.png
  /usr/share/kio/servicemenus/ot-here.desktop
)
for g in tetris snake; do
  [ -L "/usr/local/bin/$g" ] && TARGETS+=("/usr/local/bin/$g")
done
HOMES=("$HOME")
[ -n "$SUDO_USER" ] && HOMES+=("$(getent passwd "$SUDO_USER" | cut -d: -f6)")
for h in "${HOMES[@]}"; do [ -n "$h" ] && TARGETS+=("$h/.cache/ot" "$h/.config/ot"); done

mapfile -t TARGETS < <(printf '%s\n' "${TARGETS[@]}" | awk '!s[$0]++')

pkill -x ot 2>/dev/null && say "Stop-Process -Name ot" 

removed=0; total=${#TARGETS[@]}; i=0
for t in "${TARGETS[@]}"; do
  i=$((i+1))
  ps "Remove-Item" "-Path $t"
  if [ -e "$t" ]; then
    if [ "$WHATIF" = 1 ]; then
      say "What if: Performing the operation \"Remove File\" on target \"$t\"."
    else
      if rm -rf -- "$t"; then removed=$((removed+1)); ok "True"; else err "False"; fi
    fi
  else
    printf '%sSkipped: route not found.%s\n' "$GRY" "$FG"
  fi
  progress $(( i * 100 / total )) "Removing files"; echo
done

if [ "$WHATIF" = 0 ]; then
  ps "Update-IconCache" "-Path /usr/share/icons/hicolor"
  gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 && ok "True" || say "Skipped"
  update-desktop-database >/dev/null 2>&1
  ps "Set-DefaultTerminal" "-Name konsole"
  update-alternatives --remove x-terminal-emulator /usr/local/bin/ot >/dev/null 2>&1
  [ -x /usr/bin/konsole ] && update-alternatives --set x-terminal-emulator /usr/bin/konsole >/dev/null 2>&1
  RESTORE_USERS=()
  [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != root ] && RESTORE_USERS+=("$SUDO_USER")
  for u in "${RESTORE_USERS[@]}"; do
    KW="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
    if [ -n "$KW" ]; then
      sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalApplication konsole
      sudo -u "$u" -H "$KW" --file kdeglobals --group General --key TerminalService org.kde.konsole.desktop
    else
      h="$(getent passwd "$u" | cut -d: -f6)"
      [ -f "$h/.config/kdeglobals" ] && sed -i 's/^TerminalApplication=ot$/TerminalApplication=konsole/; s/^TerminalService=ot\.desktop$/TerminalService=org.kde.konsole.desktop/' "$h/.config/kdeglobals"
    fi
  done
  ok "True"
fi

if [ "$PURGE" = 1 ]; then
  ps "Uninstall-Package" "-Name neofetch, vitetris, nsnake, python3-gi, gir1.2-vte-2.91"
  if [ "$WHATIF" = 1 ]; then
    say "What if: apt-get remove neofetch vitetris nsnake python3-gi gir1.2-vte-2.91"
  else
    apt-get remove -y neofetch vitetris nsnake python3-gi gir1.2-vte-2.91 && ok "True" || err "False"
  fi
fi

say ""
if [ "$WHATIF" = 1 ]; then
  say "Done. (WhatIf) Nothing changed."
else
  say "Done. Removed: $removed of $total."
  say "Ot deleted."
fi
