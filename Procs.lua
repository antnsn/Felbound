-- Procs shown while you have them, in combat too (LibBound ProcWatch: drawn by the game).
-- Nightfall: your Corruption and Drain Life can give Shadow Trance, an instant Shadow Bolt.
local _, ns = ...
if ns.disabled then return end
local Bound = LibStub("LibBound-1.0")

Bound.InstallProcWatch(ns, {
	{ key = "nightfall", spell = 17941, talent = 18094, name = "Nightfall (Shadow Trance)",
		icon = "Interface\\Icons\\Spell_Shadow_Twilight",
		explain = "Corruption and Drain Life can give Shadow Trance: your next Shadow Bolt is instant. The icon shows while you have it, with its time left.",
		point = { "CENTER", "UIParent", "CENTER", 0, -120 },
		-- the painted fel flame with its life laid on top (tools/nightfall_art): plays while you have it
		art = {
			size = 64, still = ns.MEDIA .. "Nightfall",
			loop = { file = ns.MEDIA .. "NightfallLoop", cols = 16, rows = 8, frames = 96, duration = 4 },
			explain = "A painted fel flame, burning while you have Shadow Trance. Untick for the game's icon with its time left.",
		} },
})
