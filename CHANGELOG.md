# Changelog

## 1.0.0 - Initial standalone release (2026-12-24)

Standalone extraction of the Aggro Proximity Glow module from Arsenal Forever v1.3.0 for WoW Forever (`Interface: 16001`).

### Added
- **Aggro Proximity Glow (`Aggro.lua`, `Items.lua`):** Out-of-combat warning when approaching a hostile NPC's estimated aggro radius (amber approaching, pulsing red inside), watching your current target and visible enemy nameplates while skipping players, pets, and in-combat mobs and hiding immediately when combat starts.
- **Five display styles:** **Vignette**, **Soft Frame**, **Proximity Bar** (movable 5-block triangle meter lighting up green → yellow → red with mob name and `distance / radius`), **Vignette + Bar**, and **Soft Frame + Bar**, with **Opacity** (`20%–100%`), 6-second **Test** preview, and Shift+Drag / unlock / reset positioning.
- **Standalone Settings UI & Packaging (`Options.lua`, `Minimap.lua`):** Compact parchment settings window (`/aggro`) with top-right header **Minimap button** toggle, Blizzard **Options → AddOns → Aggro Forever** panel, AddOn Compartment entry, finalized Aggro bell branding assets (`Media/icon.tga`, `Media/minimap.tga`), `AggroForeverDB` SavedVariables, `.pkgmeta`, and BigWigs packager workflow.
- **Arsenal Forever coexistence:** Checks if Arsenal Forever is loaded with Aggro Proximity Glow enabled at login; if so, prints a one-time reminder and pauses standalone Aggro Forever cleanly with zero events registered.
- **WoW Forever (`16001`) compliance:** Preserves secret-value (`issecretvalue`) guards, never uses `COMBAT_LOG_EVENT_UNFILTERED` or `C_DeathRecap`, and unregisters all game events (0% CPU) when disabled.
