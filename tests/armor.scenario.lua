--@moods: fresh skin armor up combat
local T = dofile(wb.dir .. "/tests/_warlock.lua")
local m = wb.mood
T.warlock(({ fresh = {}, skin = { 687 }, armor = { 687, 706 }, up = { 687, 706 }, combat = { 687, 706 } })[m])
if m == "up" then wb.state.auras.player = { wb.aura("Demon Armor", 706, 1800) } end
wb.login()
wb.advance(7)
local shown = wb.shown("FelboundArmorFrame")
if m == "combat" then
	-- in combat the buff key casts the armor on you (LibBound 97), and the cast takes the card away
	local key = wb.frame("FelboundBuffKey")
	wb.expect("armor card", shown, true)
	wb.combat(true)
	wb.advance(2)
	wb.expect("in combat the key casts the armor", key:GetAttribute("macrotext"), "/cast [@player] Demon Armor")
	wb.expect("as a macro", key:GetAttribute("type"), "macro")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 706)
	wb.advance(1)
	wb.expect("Demon Armor cast in combat: the card goes", wb.shown("FelboundArmorFrame"), false)
	wb.combat(false)
	wb.advance(1)
	wb.expect("fight over and it is not there: the card again", wb.shown("FelboundArmorFrame"), true)
elseif m == "fresh" or m == "up" then
	wb.expect("no armor card", shown, false)
else
	wb.expect("armor card", shown, true)
	local want = m == "skin" and "Demon Skin" or "Demon Armor"
	wb.expect("title", wb.frame("FelboundArmorFrame").titleText:GetText(), want)
end
