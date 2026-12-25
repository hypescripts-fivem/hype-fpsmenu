<div align="center">

<img src=".github/assets/thumbnail-1920x1080.png" alt="hype-fpsmenu" width="100%">

# hype-fpsmenu

**FPS and graphics menu for FiveM**

Players choose between better looks and more FPS in their own game, with four presets, eleven settings
and a live FPS chart. The time and weather of the server are never touched.

![FiveM](https://img.shields.io/badge/FiveM-cerulean-f40552?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.4-2c2d72?style=flat-square&logo=lua)
![Framework](https://img.shields.io/badge/framework-standalone-3b82f6?style=flat-square)
![Version](https://img.shields.io/badge/version-1.0.0-22c55e?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-eab308?style=flat-square)

[Features](#features) · [Screenshots](#screenshots) · [Installation](#installation) · [Configuration](#configuration) · [Controls](#controls) · [Developers](#developers)

</div>

---

## Features

| | |
| --- | --- |
| **Four presets** | *Best looking*, *Balanced*, *Most FPS* and *Potato PC*. Best looking keeps the normal look of the server. |
| **Live FPS chart** | Current, average and lowest FPS with a chart of the last minute, updated every second while the menu is open. |
| **Measured preset FPS** | After about 35 seconds on a preset, the menu shows the average FPS the player really got with it on their own PC. |
| **Performance settings** | View distance, light distance, traffic, pedestrians and shadows. |
| **Graphics settings** | Warm, cold and movie color filters, sun glare, vehicle and character detail, blood and bullet marks, and automatic cleanup of broken glass. |
| **FPS & ping counter** | A small counter in the corner of the screen. The FPS number turns red when it is low. |
| **Low FPS message** | If the FPS stays below 50 for 15 seconds, the player can switch to *Most FPS* with one key. Shown once per session. |
| **Works with traffic scripts** | `qbx_density`, `qb-smallresources` and `es_extended` are detected automatically. Others can be added in the config. |
| **Remembered settings** | Saved on the player's PC and applied again on the next join. The game goes back to normal when the resource stops. |
| **Your server color** | Set one hex color and the menu follows it. Text on top of it turns dark or white to stay readable. |

## Screenshots

<table>
  <tr>
    <td width="50%"><img src=".github/assets/screenshots/01-performance.png" alt="Performance tab"></td>
    <td width="50%"><img src=".github/assets/screenshots/02-graphics.png" alt="Graphics tab"></td>
  </tr>
  <tr>
    <td align="center"><sub>Performance tab</sub></td>
    <td align="center"><sub>Graphics tab</sub></td>
  </tr>
  <tr>
    <td align="center"><img src=".github/assets/screenshots/03-low-fps.png" alt="Low FPS message" width="340"></td>
    <td align="center"><img src=".github/assets/screenshots/04-counter.png" alt="FPS and ping counter" width="192"></td>
  </tr>
  <tr>
    <td align="center"><sub>Low FPS message</sub></td>
    <td align="center"><sub>FPS and ping counter</sub></td>
  </tr>
</table>

## Requirements

| Type | Supported | Notes |
| --- | --- | --- |
| Required | [`ox_lib`](https://github.com/overextended/ox_lib/releases/latest) | The only dependency |
| Framework | Any | Standalone, no database needed |
| Traffic script | `qbx_density`, `qb-smallresources`, `es_extended` | Optional. Without one, the menu sets the amounts itself |

> [!NOTE]
> A traffic script that is not listed in `config/density.lua` and writes its own amounts every frame can override the traffic and pedestrian settings.
> The same can happen on older ESX versions without `esx:populationDensity`.

## Installation

**1. Download** the [latest release](https://github.com/hypescripts-fivem/hype-fpsmenu/releases/latest) and place the `hype-fpsmenu` folder in your `resources` folder.

> [!IMPORTANT]
> The built interface (`web/dist`) is not part of this repository. If you clone it instead, [build the UI](#developers) first, otherwise the menu does not open.

**2. Start it** in `server.cfg`, after `ox_lib`:

```cfg
ensure ox_lib
ensure hype-fpsmenu
```

**3. Set the language** (`en` and `tr` included, add more in `locales/`):

```cfg
setr ox:locale "en"
```

**4. Configure** `config/config.lua` if you want to change the key, color or presets (see below).

## Configuration

The main options are in [`config/config.lua`](config/config.lua):

| Option | Description |
| --- | --- |
| `Commands` | Names and descriptions of the two commands, and the default menu key |
| `CounterDefault` | Whether new players see the counter |
| `PrimaryColor` | Main color of the menu (hex). An invalid value falls back to the default yellow |
| `DefaultPreset` | Preset for new players: `best`, `balanced`, `most` or `potato` |
| `CleanupMinutes` | Minutes between two cleanups of broken glass |
| `Warning` | Low FPS message: on or off, FPS limit, time and keys |
| `Presets` | Values of the four presets |

Traffic scripts are listed in [`config/density.lua`](config/density.lua), and the color filter and sun glare values are in [`config/visuals.lua`](config/visuals.lua).

<details>
<summary><b>Example: a preset</b></summary>

```lua
balanced = {
    viewDistance = 60, lights = 70, shadows = 'low', traffic = 50, pedestrians = 50,
    vehicleDetail = true, characterDetail = true, cleanup = true,
},
```

`viewDistance`, `lights`, `traffic` and `pedestrians` go from 0 to 100, where 100 is the server's normal amount.

</details>

<details>
<summary><b>Good to know</b></summary>

- Fewer pedestrians also means fewer NPCs for jobs that need them, such as robberies or street sales. *Potato PC* sets traffic and pedestrians to 0, raise them in `Presets` if you don't want that.
- NPCs are created by the players' games, so players near someone with low settings may see fewer NPCs too.
- The traffic setting does not hide the vehicles of other players.
- No preset turns off blood and bullet marks, players do that themselves. It also hides decals drawn by other scripts.

</details>

## Controls

| Command / Key | Action |
| --- | --- |
| `/fps` or <kbd>F7</kbd> | Open the menu |
| <kbd>ESC</kbd> | Close the menu |
| `/fpscounter` | Show or hide the FPS and ping counter |
| <kbd>O</kbd> | Low FPS message: switch to *Most FPS* |
| <kbd>U</kbd> | Low FPS message: not now |

Players can change the keys in **Settings > Key Bindings > FiveM**.

## Developers

<details>
<summary><b>Building the UI</b></summary>

Edit the Vue source in `web/` and rebuild:

```bash
cd web
pnpm install
pnpm build
```

For a preview in the browser, run `pnpm dev` and open `?view=game` or `?tab=graphics&lang=tr&color=1E3A8A`.

</details>

## Support

This project is free and will stay that way. If it saved you some time and you'd like to say thanks, you can buy me a coffee. Most of what comes in is passed on to stray animals, children fighting cancer and women affected by violence, so even a small coffee goes a long way.

<a href="https://buymeacoffee.com/vezironidev"><img src=".github/assets/bmc-button.svg" alt="Buy me a coffee" height="48"></a>

## License

Released under the [MIT License](LICENSE).

<div align="center">
<sub>Made by <b>HypeScripts</b></sub>
</div>
