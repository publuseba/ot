# ot (Orizon OS Terminal)

A minimalist terminal for Debian 12 and Orizon OS, built on GTK3 + VTE.

![ot](https://i.imgur.com/JtlUkoM.png)

## Features

- Plain bash inside, with `neofetch` on startup (in every window and tab)
- Tabs placed right in the window title bar (like ChromeOS Terminal): `+` after the last tab, `⋮` settings button and window buttons on the right

## Installation

```bash
git clone https://github.com/publuseba/ot.git
cd ot
sudo bash install.sh
```

The script installs the dependencies (`python3-gi`, `gir1.2-vte-2.91`, `neofetch`),
copies `ot` to `/usr/local/bin`, and puts the launcher and icon into the system directories.
After installation, run it with the `ot` command or from the application menu (it appears there as `terminal`).
ot becomes the default terminal (KDE/Dolphin and `x-terminal-emulator`); uninstalling switches the default back to konsole.

## Usage

```bash
ot                  # with neofetch
ot --no-neofetch    # without neofetch
```

## Keyboard shortcuts

| Keys | Action |
|---|---|
| Ctrl+Shift+C / V | copy / paste |
| Ctrl+Shift+T | new tab (also the `+` after the last tab) |
| Ctrl+, | settings (also the `⋮` button) |
| Ctrl+Shift+W | close tab |
| Ctrl+PgUp / PgDn, Ctrl+Tab / Ctrl+Shift+Tab | previous / next tab |
| Alt+1…8 / Alt+9 | go to tab N / last tab |
| Ctrl + / − / 0 | font size |

## Uninstallation

```bash
sudo bash uninstall.sh            # remove ot
sudo bash uninstall.sh -Purge     # + remove neofetch, python3-gi, gir1.2-vte-2.91
bash uninstall.sh -WhatIf         # show what would be removed, without touching anything
```

The scripts do not modify your `~/.bashrc`.

## Requirements

Debian 12 (or derivatives, e.g. Orizon OS), Python 3, GTK 3, VTE 2.91.

## License

GNU GPL-3.0 (see LICENSE file)
