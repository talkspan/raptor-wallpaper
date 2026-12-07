# Raptor blueprint wallpaper

An animated live wallpaper: a hidden-line wireframe of a Raptor rocket engine on a dark engineering sheet, slowly turning, with six extra views (below, above, cut-away, side elevation, isometric, pump detail), a 15-part key, a spec table, and system drawings: a propellant-flow schematic of the full-flow cycle with moving flow marks, the injector face, a turbopump half-section and the gimbal envelope.

![Raptor blueprint wallpaper](screenshots/01-blueprint.jpg)

## Screenshots

| Engine | Extra views |
|---|---|
| ![Main engine view](screenshots/02-engine.jpg) | ![Below, above, cut-away, elevation, isometric and pump detail views](screenshots/04-views.jpg) |

**System drawings**

![Propellant-flow schematic, injector face, turbopump section and gimbal envelope](screenshots/03-systems.jpg)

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

It runs behind your desktop icons on every screen, with a flame icon in the menu bar for colour, stars, glow and battery mode. The sheet lines up with the menu bar, the Dock, third-party taskbars and desktop widgets. It drops to 30 fps on battery (24 in Low Power Mode) and stops drawing while the desktop is covered or the screen is locked, starting again as soon as the desktop shows.

## Other ways to use it

- **Browser:** open `index.html`.
- **Windows:** add it to Lively Wallpaper as a web wallpaper.

Fan-made illustration; not affiliated with SpaceX. Geometry is approximate, and the injector pattern, turbopump internals and gimbal range are illustrative.
