# Felbound: code map

Made by LibBound's `tools/codemap.py`; don't edit. Refresh: `python3 ../LibBound/tools/codemap.py`. Functions other files can call, with their line; names built at run time are not in it.

## Files (load order)

### Core.lua (47 lines)

Felbound: the Warlock addon of the Bound family, built on LibBound-1.0 (the shared core)

### Skin.lua (86 lines)

Felbound's look, "Fel": charcoal panels with a fel-green glow, smoke, fel runes in the corners, a slow green rim while a card needs you

### Help.lua (15 lines)

Every plain-word explanation in one place (tooltips show them while "Explain things" is on)

### Demon.lua (86 lines)

The demon card: no demon out (out of combat, not mounted) → click summons the chosen one ("Auto": the Voidwalker once known, else the Imp)

- Demon.lua:20 `ns.ChosenDemon()`
- Demon.lua:32 `ns.DemonNeed()`
- Events: BAG_UPDATE_DELAYED, PLAYER_ENTERING_WORLD, PLAYER_MOUNT_DISPLAY_CHANGED, PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED, SPELLS_CHANGED, UNIT_PET

### Armor.lua (29 lines)

The armor card (LibBound buff timer)

- Armor.lua:6 `ns.ArmorSpell()`

### Stones.lua (79 lines)

The stones card: no Healthstone in the bags (once Create Healthstone is known), or no Soulstone (once Create Soulstone is known, when turned on)

- Stones.lua:15 `ns.StoneToMake()`
- Events: BAG_UPDATE_DELAYED, PLAYER_ENTERING_WORLD, PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED, SPELLS_CHANGED

### Travel.lua (26 lines)

The travel panel (LibBound) beside the game menu

- Travel.lua:16 `ns.TravelRows()`

### Procs.lua (18 lines)

Procs shown while you have them, in combat too (LibBound ProcWatch: drawn by the game)

### Dots.lua (28 lines)

Your DoTs and curses on your target, with the time left drawn by the game (LibBound DotWatch)

### Stats.lua (13 lines)

The stats a warlock gears for, per spec, for the panel beside the character sheet (LibBound Stats). tree: the talent tree in the game's order; the...

### Options.lua (41 lines)

Felbound's option pages; LibBound adds Extras and Skin, and builds the window

- Options pages: Demon & armor (:7), Stones & shards (:24), Travel (:34)

## Slash commands

- `/fel`, `/felbound`, with LibBound's sub-commands (its own code map).

## Saved settings (FelboundDB)

Defaults: arPoint, armor, armorIcon, armorKeep, armorMinutes, armorSound, demon, demonChoice, dmPoint, healthstone, shPoint, shardLow, shards, skin, soulstone, stPoint, travel, wfPoint, wrPoint.

## LibBound parts used

- Core.lua: `LibBound.NewAddon`, `ns.ApplyPoint`, `ns.BestRank`, `ns.CastOverlay`, `ns.InCombat`, `ns.IsSecret`, `ns.MEDIA`, `ns.MakeMovable`, `ns.SpellName`, `ns.db`, `ns.disabled`, `ns.modules`, `ns.optionPages`, `ns.unlocked`
- Skin.lua: `LibBound.FONTS`, `LibBound.InstallSkin`, `LibBound.STOCK_TEX`
- Card.lua: `ns.MakeCard`
- Options.lua: `LibBound.InstallOptions`
- Minimap.lua: `LibBound.InstallMinimap`
- Travel.lua: `LibBound.InstallTravel`
- ProcWatch.lua: `LibBound.InstallProcWatch`
- DotWatch.lua: `LibBound.InstallDotWatch`
- Stats.lua: `ns.StatPresets`
- BuffTimer.lua: `LibBound.InstallBuffTimers`, `ns.MakeBuffTimer`, `ns.UpdateBuffTimers`
