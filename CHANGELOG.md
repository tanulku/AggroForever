# Changelog

## 1.0.5 - Secret Nameplate Taint Fix (2026-12-30)

### Fixed
- **Proximity Bar Secret-Name Taint (`Aggro.lua`):** Fixed `attempt to compare local 'nameKey' (a secret string value)` when a restricted nameplate unit becomes the active threat after a readable mob; `lastBarName` now caches plain strings only while secret nameplate names refresh via a plain integer scan sequence counter (`triggerNameSeq` / `lastBarNameSeq`), and bar sample/clear paths reset cached text state cleanly.

## 1.0.4 - Scan Fast Paths & Cleanup (2026-12-29)

### Optimized & Cleaned Up
- **Threat Scan (`Aggro.lua`):** Hoisted `HasTarget()` to skip `pcall(UnitIsUnit, unit, "target")` when untargeted, added per-scan `scanNilSteps` item skipping in `CheckStep()`, and removed unused locals (`BAR_H_MIN`, `scanAcc`).
- **Tooling:** Added `.luacheckrc`, `.github/workflows/ci.yml`, and updated `.pkgmeta` ignores.

## 1.0.3 - Performance & Idle Backoff (2026-12-29)

### Optimized
- **Idle Backoff (`Aggro.lua`):** Moved the `0.20 s` threat scan to a `C_Timer` ticker and attached `OnUpdate` only while visuals need animation (0 per-frame wakeups when idle).
- **Caching & Gating (`Aggro.lua`):** Added secret-safe static per-GUID caching (`isPlayer`, `pc`, `level`) on readable GUIDs (keeping dynamic combat/death/faction checks live and clearing on plate removal/`UNIT_LEVEL`/world enter), gated out PvP/Arena instances (keeping dungeons/raids active), and added `0.008` `SetAlpha` delta guards on vignette, soft-frame, and proximity-bar renderers.

## 1.0.2 - Cleanup & Options Refresh (2026-12-29)

### Changed & Cleaned Up
- **Aggro & Options (`Aggro.lua`, `Items.lua`, `Core.lua`, `Options.lua`):** Simplified `seg.cols` to `seg.face`, removed unused `ns.FRIEND_ITEMS`, dead `GetTargetDistance` Path A, and unused `DEFAULTS.scale`, updated stale comments, and wired `O:Refresh()` from `SetUnlocked` and `ApplySettings`.
- **CI Hygiene:** Upgraded workflow to `actions/checkout@v5`.

## 1.0.1 - Performance, Coexistence & UI Polish (2026-12-29)

### Changed
- **Paused Settings Opacity (`Options.lua`):** Removed whole-page `0.65` dimming when paused under **Arsenal Forever** (the gold paused header subtitle stays intact) and moved the settings window from `DIALOG` to `MEDIUM` strata.

### Fixed & Optimized
- **Aggro Scanner (`Aggro.lua`):** Added idle `OnUpdate` sleep, friendly nameplate filtering with `UNIT_FACTION` updates, 5 Hz Proximity Bar text caching, `IsForbidden()` nameplate checks, guarded `CreateColor`, and `TRILINEAR` texture filtering.
- **Coexistence & Minimap (`Core.lua`, `Options.lua`, `Minimap.lua`):** Switched to dynamic `IsArsenalAggroActive()` coexistence checks, guarded `HideUIPanel` during combat lockdown, added `DragOnUpdate`/`OnHide` minimap cleanup, dynamic pause guard on minimap click, and hidden-button AddOn Compartment anchoring.

## 1.0.0 - Initial standalone release (2026-12-24)

Standalone extraction of the Aggro Proximity Glow module from Arsenal Forever v1.3.0 for WoW Forever (`Interface: 16001`).

### Added
- **Aggro Proximity Glow (`Aggro.lua`, `Items.lua`):** Out-of-combat warning when approaching a hostile NPC's estimated aggro radius (amber approaching, pulsing red inside), watching your current target and visible enemy nameplates while skipping players, pets, and in-combat mobs and hiding immediately when combat starts.
- **Five display styles:** **Vignette**, **Soft Frame**, **Proximity Bar** (movable 5-block triangle meter lighting up green → yellow → red with mob name and `distance / radius`), **Vignette + Bar**, and **Soft Frame + Bar**, with **Opacity** (`20%–100%`), 6-second **Test** preview, and Shift+Drag / unlock / reset positioning.
- **Standalone Settings UI & Packaging (`Options.lua`, `Minimap.lua`):** Compact parchment settings window (`/aggro`) with top-right header **Minimap button** toggle, Blizzard **Options → AddOns → Aggro Forever** panel, AddOn Compartment entry, finalized Aggro bell branding assets (`Media/icon.tga`, `Media/minimap.tga`), `AggroForeverDB` SavedVariables, `.pkgmeta`, and BigWigs packager workflow.
- **Arsenal Forever coexistence:** Checks if Arsenal Forever is loaded with Aggro Proximity Glow enabled at login; if so, prints a one-time reminder and pauses standalone Aggro Forever cleanly with zero events registered.
- **WoW Forever (`16001`) compliance:** Preserves secret-value (`issecretvalue`) guards, never uses `COMBAT_LOG_EVENT_UNFILTERED` or `C_DeathRecap`, and unregisters all game events (0% CPU) when disabled.
