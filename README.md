# Raptor blueprint wallpaper

An animated live wallpaper: a hidden-line wireframe of a Raptor rocket engine on a dark engineering sheet, slowly turning, with five extra views (below, above, cut-away, side elevation, isometric, pump detail), a key, a spec table and a firing exhaust with shock structure and a Mach disk.

![preview](preview.png)

Everything is in one self-contained file, `index.html` (WebGL2, no dependencies, no network access).

## Install on macOS (live desktop wallpaper)

Needs macOS 13+ and the Xcode Command Line Tools (`xcode-select --install`).

```sh
git clone https://github.com/talkspan/raptor-wallpaper.git
cd raptor-wallpaper
./install.sh            # build into ~/Applications and start it
./install.sh --login    # ...and start it automatically at login
./install.sh --uninstall
```

It runs behind your desktop icons on every screen, with a flame icon in the menu bar for exhaust style, colour, stars, glow and battery mode. The sheet lines up with the menu bar, Dock and desktop widgets. It drops to 30 fps on battery (24 in Low Power Mode) and stops drawing while the desktop is covered or the screen is locked.

## Other ways to use it

- **Browser:** open `index.html`.
- **Windows:** add it to Lively Wallpaper as a web wallpaper.

Optional query switch: `?thrust=` with `real` (default), `plasma`, `jet`, `glow`, `ribbons` or `rings` picks the exhaust style.

Fan-made illustration; not affiliated with SpaceX. Geometry is approximate.
