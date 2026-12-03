#!/usr/bin/env bash
# Updates ot to the latest version from GitHub (github.com/publuseba/ot).
# Usage: ot-update [--force] [--check]
set -e

REPO="publuseba/ot"
FORCE=0; CHECK=0
for a in "$@"; do
  case "$a" in
    -f|--force) FORCE=1 ;;
    -c|--check) CHECK=1 ;;
    -h|--help)
      echo "ot-update          update ot to the latest version from github.com/$REPO"
      echo "ot-update --check  only show installed and latest versions"
      echo "ot-update --force  reinstall even if the version is the same"
      exit 0 ;;
    *) echo "Unknown option: $a"; exit 1 ;;
  esac
done

main() {
  local tmp src cur new
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT

  echo "Downloading the latest ot from github.com/$REPO ..."
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh repo clone "$REPO" "$tmp/src" -- --depth 1 -q
  elif command -v git >/dev/null 2>&1; then
    git clone --depth 1 -q "https://github.com/$REPO.git" "$tmp/src"
  elif command -v curl >/dev/null 2>&1; then
    mkdir -p "$tmp/src"
    curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$tmp/src" --strip-components=1
  else
    echo "Need git or curl: sudo apt-get install git"; exit 1
  fi

  src="$tmp/src/code"
  [ -f "$src/install.sh" ] || src="$tmp/src"
  [ -f "$src/install.sh" ] && [ -f "$src/ot" ] || { echo "Downloaded repository looks wrong (no install.sh / ot)."; exit 1; }

  cur="$(grep -m1 '^VERSION' /usr/local/bin/ot 2>/dev/null | cut -d'"' -f2)"
  new="$(grep -m1 '^VERSION' "$src/ot" | cut -d'"' -f2)"
  echo "Installed: ${cur:-none}   Latest: ${new:-unknown}"

  [ "$CHECK" = 1 ] && exit 0
  if [ "$FORCE" = 0 ] && [ -n "$cur" ] && [ -n "$new" ]; then
    if [ "$cur" = "$new" ] && diff -q "$src/ot" /usr/local/bin/ot >/dev/null 2>&1; then
      echo "ot is already up to date."
      exit 0
    fi
    if [ "$cur" != "$new" ] && [ "$(printf '%s\n%s\n' "$cur" "$new" | sort -V | tail -1)" = "$cur" ]; then
      echo "Installed version is newer than GitHub. Use --force to downgrade."
      exit 0
    fi
  fi

  if [ "$(id -u)" -ne 0 ]; then
    echo "Root is required to install, asking for sudo..."
    sudo -v
    sudo bash "$src/install.sh"
  else
    bash "$src/install.sh"
  fi
  echo "ot updated to ${new:-the latest version}. Restart open terminals to apply."
}

# main runs fully before the script ends, so it is safe if install.sh replaces this file
main
exit $?
