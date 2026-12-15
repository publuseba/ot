# ot (Orizon OS Terminal)

A minimalist terminal for Debian 12 and Orizon OS, built on GTK3 + VTE.

![ot](https://i.imgur.com/Vl3moCz.png)

## Features

It just works, ok? It is just a minimalistic terminal


## Installation

```bash
git clone https://github.com/publuseba/ot.git
cd ot
sudo bash code/install.sh
```

The script installs the dependencies (`python3-gi`, `gir1.2-vte-2.91`, `neofetch`, `vitetris`, `nsnake`, `fonts-noto-color-emoji` for language flags),
copies `ot` to `/usr/local/bin`, and puts the launcher and icon into the system directories.
After installation, run it with the `ot` command or from the application menu (it appears there as `terminal`).
ot becomes the default terminal (KDE/Dolphin and `x-terminal-emulator`); uninstalling switches the default back to konsole.

## Updating

```bash
ot-update           # update ot to the latest version from GitHub
ot-update --check   # only show installed and latest versions
ot-update --force   # reinstall even if the version is the same
```

`ot-update` runs `update.sh`, which downloads the latest `publuseba/ot` and runs its `install.sh` (asks for sudo if needed).

## Usage

```bash
ot                  # with neofetch
ot --no-neofetch    # without neofetch
tetris              # Tetris (vitetris)
snake               # Snake (nsnake)
```

## Keyboard shortcuts

| Keys | Action |
|---|---|
| Ctrl+Shift+C / V | copy / paste |
| Ctrl+Shift+T | new tab (also the `+` after the last tab) |
| Ctrl+, | settings (also the `⋮` button) |
| Ctrl+Shift+W | close tab |
| Ctrl+Shift+F | search |
| Ctrl+PgUp / PgDn, Ctrl+Tab / Ctrl+Shift+Tab | previous / next tab |
| Alt+1…8 / Alt+9 | go to tab N / last tab |
| Ctrl + / − / 0 | font size |
| F11 | fullscreen on / off |

## Uninstallation

```bash
sudo bash uninstall.sh            # remove ot
sudo bash uninstall.sh -Purge     # + remove neofetch, vitetris, nsnake, python3-gi, gir1.2-vte-2.91
bash uninstall.sh -WhatIf         # show what would be removed, without touching anything
```

The scripts do not modify your `~/.bashrc`.

## Requirements

Debian 12 (or derivatives, e.g. Orizon OS), Python 3, GTK 3, VTE 2.91.

## License

GNU GPL-3.0 (see LICENSE file)
