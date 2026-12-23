# Project Context: WoW 5.4.8 (Mists of Pandaria) Raid Frames Addon (Cell-style)

## Target Environment
- Game: World of Warcraft 5.4.8 (Build 18414, Interface: 50400).
- Language: Lua 5.1 (WoW MoP API).
- Embedded Libraries (already present in `Libs\` and loaded via `Libs\embeds.xml`):
  - `AceAddon-3.0`, `AceEvent-3.0`, `AceTimer-3.0`, `AceHook-3.0`, `AceConsole-3.0`, `AceLocale-3.0`
  - `AceDB-3.0`, `AceDBOptions-3.0`, `LibDualSpec-1.0`
  - `AceConfig-3.0`, `AceGUI-3.0`, `LibSharedMedia-3.0`, `AceGUI-3.0-SharedMediaWidgets`
  - `LibDataBroker-1.1`, `LibDBIcon-1.0`
  - `LibSpellRange-1.0`, `LibCustomGlow-1.0`


## STRICT API Constraints (WoW 5.4.8 Rules)
1. **NO Retail APIs**: NEVER use `C_UnitAuras`, `C_Spell`, `C_Timer`, `PixelUtil`, `Settings.RegisterCanvasLayoutCategory`, or `BackdropTemplateMixin`. They DO NOT EXIST in 5.4.8.
2. **Auras**: Use classic `UnitBuff(unit, index, filter)` and `UnitDebuff(unit, index, filter)` loops.
3. **Timers**: Use `AceTimer-3.0` (`self:ScheduleTimer`, `self:ScheduleRepeatingTimer`) instead of `C_Timer`.
4. **Backdrops**: Frames in 5.4.8 natively support `frame:SetBackdrop(...)` and `frame:SetBackdropColor(...)` directly without any template.
5. **Options & Media**: Register options via `LibStub("AceConfigDialog-3.0"):AddToBlizOptions(...)`. Use `AceGUI-3.0-SharedMediaWidgets` (`dialogControl = "LSM30_Statusbar"` and `"LSM30_Font"`) for texture/font dropdowns.
6. **Profiles & Dual Spec**: Enhance `AceDB-3.0` with `LibStub("LibDualSpec-1.0"):EnhanceDatabase(self.db, "MyRaidFrames")` and `EnhanceOptions(profileOptions, self.db)`.
7. **Range Check**: Use `LibStub("LibSpellRange-1.0").IsSpellInRange(spellName, unit)` for accurate 40-yard healer range checks instead of `UnitInRange`.
8. **Glows**: Use `LibStub("LibCustomGlow-1.0")` (`PixelGlow_Start` / `PixelGlow_Stop`) for highlighting dispellable debuffs or tracked buffs.
9. **Minimap Icon**: Register a DataObject via `LibDataBroker-1.1` and render the minimap button using `LibDBIcon-1.0`.

## Architecture & Performance
1. **Taint Prevention**: NEVER call `SetAttribute`, `Show`, `Hide`, or modify `SecureGroupHeaderTemplate` during `InCombatLockdown()`. Queue updates for `PLAYER_REGEN_ENABLED`.
2. **Health, Heals & Absorbs**: Use `UnitHealth`, `UnitHealthMax`, `UnitGetIncomingHeals`, and `UnitGetTotalAbsorbs`.
3. **Zero Garbage**: Reuse tables and frames inside frequent combat events (`UNIT_HEALTH`, `UNIT_AURA`).
4. **Addon & Repository Naming**: Always detect the root repository/folder name (`<RepoName>`) and use it consistently for `<RepoName>.toc`, `SavedVariables: <RepoName>DB`, `AceAddon:NewAddon("<RepoName>", ...)`, `LibDualSpec-1.0`, and `AceConfig` registration.

