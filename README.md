# Aggro Forever

**Version:** `1.0.0`  
**Target Client:** World of Warcraft Forever (`Interface: 16001`)  
**Author:** tanulku  
**License:** MIT (see [LICENSE](LICENSE))  
**Support / Donations:** [Buy me a coffee on Ko-fi](https://ko-fi.com/tanulku)

The **Aggro Proximity Glow** from **Arsenal Forever**, packaged as a lightweight standalone addon.

## Features
- **Out-of-Combat Aggro Warning:** Warns you as you approach a hostile NPC's estimated aggro radius — **amber** when close, **pulsing red** once inside.
- **Five Display Styles:** **Vignette**, **Soft Frame**, **Proximity Bar** (a movable 5-block triangle meter lighting up green → yellow → red with the mob's name and `distance / radius` in yards), **Vignette + Bar**, and **Soft Frame + Bar**.
- **Smart Filtering:** Watches your current target and visible enemy nameplates (turn on enemy nameplates with `V` for best coverage). Skips players, pets, and mobs already in combat, and hides instantly the moment combat begins.
- **Tunable & Previewable:** Adjustable **Opacity** (`20%–100%`), a 6-second **Test** preview, and Shift+Drag / **Unlock bar** / **Reset bar** positioning.
- **0% CPU When Off:** Strictly event-isolated — disabling Aggro Forever unregisters all game events, and scanning auto-sleeps when no hostile units are visible or during combat.

## Using with Arsenal Forever
Aggro Forever uses its own folder, SavedVariables (`AggroForeverDB`), frames, and slash commands so it never conflicts with **Arsenal Forever**. If Arsenal Forever is enabled **with Aggro Proximity Glow turned on**, standalone Aggro Forever prints a one-time login reminder and automatically pauses itself so warnings never double up.

## Controls & Commands
| Input | Action |
|---|---|
| `/aggro` | Open or close Aggro Forever settings |
| `/aggro on` / `off` | Enable or disable the warning (0% CPU when off) |
| `/aggro test` | Play the 6-second preview for the active style |
| `/aggro unlock` / `lock` / `reset` | Move or reset the Proximity Bar |
| Minimap **Left-click** | Open or close settings |
| Minimap **Shift + Left-click** | Unlock or lock the Proximity Bar |
| Minimap **Right-click** | Play the 6-second preview |
| Minimap **Drag** | Move the button around the minimap |

Also registered in Blizzard's **Options → AddOns → Aggro Forever** and the **AddOn Compartment** menu.

## Install
1. Copy or extract the `AggroForever` folder into `World of Warcraft/_forever_/Interface/AddOns/`.
2. Launch the game or type `/reload`.

## Releasing
Releases are built by [BigWigs' packager](https://github.com/BigWigsMods/packager) (`.github/workflows/release.yml`, `.pkgmeta`) whenever a `v*` tag is pushed.
