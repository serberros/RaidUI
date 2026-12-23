# Project Context: WoW 5.4.8 (Mists of Pandaria) Raid Frames Addon (Cell-style)

## Target Environment
- Game: World of Warcraft 5.4.8 (Build 18414, Interface: 50400).
- Language: Lua 5.1 (WoW MoP API).
- Frameworks: AceAddon-3.0, AceEvent-3.0, AceDB-3.0, AceConfig-3.0, LibSharedMedia-3.0.

## STRICT API Constraints (WoW 5.4.8 Rules)
1. **NO Retail APIs**: NEVER use `C_UnitAuras`, `C_Spell`, `C_Timer`, `PixelUtil`, `Settings.RegisterCanvasLayoutCategory`, or `BackdropTemplateMixin`. They DO NOT EXIST in 5.4.8.
2. **Auras**: Use classic `UnitBuff(unit, index, filter)` and `UnitDebuff(unit, index, filter)` loops.
3. **Timers**: Use `AceTimer-3.0` (`self:ScheduleTimer`, `self:ScheduleRepeatingTimer`) instead of `C_Timer`.
4. **Backdrops**: Frames in 5.4.8 natively support `frame:SetBackdrop(...)` and `frame:SetBackdropColor(...)` without needing `BackdropTemplate`.
5. **Options Registration**: Use `LibStub("AceConfigDialog-3.0"):AddToBlizOptions("MyRaidFrames", "MyRaidFrames")` to add settings to the standard MoP Interface Options window.
6. **Health & Heals**: Use `UnitHealth`, `UnitHealthMax`, `UnitGetIncomingHeals`, and `UnitGetTotalAbsorbs` (available in 5.4.8).

## Architecture & Performance
1. **Taint Prevention**: NEVER call `SetAttribute`, `Show`, `Hide`, or modify `SecureGroupHeaderTemplate` during `InCombatLockdown()`. Queue updates for `PLAYER_REGEN_ENABLED`.
2. **Pixel Perfection**: Calculate exact scale factor using `768 / string.match(({GetScreenResolutions()})[GetCurrentResolution()], "%d+x(%d+)")` or `UIParent:GetEffectiveScale()` for clean 1px borders.
3. **Zero Garbage**: Reuse tables and frames inside `UNIT_HEALTH` and `UNIT_AURA` events.
