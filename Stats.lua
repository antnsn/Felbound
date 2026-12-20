-- The stats a warlock gears for, per spec, for the panel beside the character sheet (LibBound Stats).
-- tree: the talent tree in the game's order; the tree with the most points picks the preset, the
-- Stats options page can pick another and tick rows on or off. Row ids: lib.STAT_ROWS in LibBound.
local _, ns = ...
if ns.disabled then return end

-- one list for the three trees: Shadow and Fire spell power side by side, Spirit for Life Tap
local function Rows() return { "spellhit", "spShadow", "spFire", "scrit", "sta", "spi", "int" } end
ns.StatPresets({
	{ key = "affliction", name = "Affliction", tree = 1, default = true, rows = Rows() },
	{ key = "demonology", name = "Demonology", tree = 2, rows = Rows() },
	{ key = "destruction", name = "Destruction", tree = 3, rows = Rows() },
})
