--@moods: talent notalent unlock
-- Nightfall (Procs.lua, LibBound ProcWatch): Shadow Trance drawn by the game, no stack pips
local T = dofile(wb.dir .. "/tests/_warlock.lua")
local m = wb.mood
T.warlock({ 688 })
if m ~= "notalent" then wb.state.spells[18094] = "Nightfall" end
wb.login()
wb.advance(3)
local ns = wb.ns
local name = "FelboundNightfallWatch"
local w = ns.procWatches[1]
wb.check(ns.procWatchNative and w.iconButton, "the native container was set up")
wb.check(not w.pips and not w.glow, "a proc without stacks: no pips, no glow")
if m == "talent" then
	wb.check(wb.shown(name), "Nightfall known: shown")
elseif m == "notalent" then
	wb.check(not wb.shown(name), "no Nightfall talent: hidden")
elseif m == "unlock" then
	wb.slash("/fel unlock")
	wb.check(wb.shown(name) and w.sample:IsShown(), "unlocked: the sample icon to place it")
end
