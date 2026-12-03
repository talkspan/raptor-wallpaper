# Raptor blueprint wallpaper

An animated live wallpaper: a hidden-line wireframe of a Raptor rocket engine on a dark engineering sheet, slowly turning, with five extra views (below, above, cut-away, side elevation, isometric, pump detail), a key, a spec table and a firing exhaust with shock structure and a Mach disk.

![Raptor blueprint wallpaper](screenshots/01-blueprint.jpg)

## Screenshots

| Engine | Extra views |
|---|---|
| ![Main engine view](screenshots/02-engine.jpg) | ![Below, above, cut-away, elevation, isometric and pump detail views](screenshots/04-views.jpg) |

**Exhaust styles** (menu bar → Exhaust)

| Realistic (default) | Plasma knots | Sharp jet |
|---|---|---|
| ![Realistic exhaust with Mach disk](screenshots/03-exhaust.jpg) | ![Plasma knots exhaust](screenshots/07-exhaust-plasma.jpg) | ![Sharp jet exhaust](screenshots/08-exhaust-jet.jpg) |

**Colour themes** (menu bar → Colour)

| Amber | Green phosphor |
|---|---|
| ![Amber theme](screenshots/05-amber.jpg) | ![Green phosphor theme](screenshots/06-green.jpg) |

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
