-- Your DoTs and curses on your target, with the time left drawn by the game (LibBound DotWatch).
-- Spell IDs and durations are Classic values, placeholders until checked in game (bead); every known
-- rank is also found by name in your spellbook. Curses: one at a time, so one slot for the group.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallDotWatch(ns, {
	{ key = "corruption", name = "Corruption", icon = 136118, -- 12 s at rank 1, 15 s at rank 2
		duration = { [172] = 12, [6222] = 15, [6223] = 18, [7648] = 18, [11671] = 18, [11672] = 18, [25311] = 18 },
		ids = { 172, 6222, 6223, 7648, 11671, 11672, 25311 } },
	{ key = "immolate", name = "Immolate", icon = 135817, duration = 15,
		ids = { 348, 707, 1094, 2941, 11665, 11667, 11668, 25309 } },
	{ key = "siphon", name = "Siphon Life", icon = 136188, duration = 30, talent = 18265,
		ids = { 18265, 18879, 18880, 18881 } },
	{ key = "agony", group = "curse", groupName = "Curses", name = "Curse of Agony", icon = 136139, duration = 24,
		ids = { 980, 1014, 6217, 11711, 11712, 11713 } },
	{ key = "elements", group = "curse", name = "Curse of the Elements", icon = 136130, duration = 300,
		ids = { 1490, 11721, 11722 } },
	{ key = "reckless", group = "curse", name = "Curse of Recklessness", icon = 136225, duration = 120,
		ids = { 704, 7658, 7659, 11717 } },
	{ key = "weakness", group = "curse", name = "Curse of Weakness", icon = 136138, duration = 120,
		ids = { 702, 1108, 6205, 7646, 11707, 11708 } },
	{ key = "tongues", group = "curse", name = "Curse of Tongues", icon = 136140, duration = 30,
		ids = { 1714, 11719 } },
	{ key = "exhaustion", group = "curse", name = "Curse of Exhaustion", icon = 136162, duration = 12, talent = 18223,
		ids = { 18223 } },
})
