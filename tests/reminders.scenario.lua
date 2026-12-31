--@moods: armor page
-- "Show when" per reminder (LibBound 98): Always, Only in a group, Hide in raid. It gates the card, its
-- warning and what the buff key casts; the Reminders page has a row per reminder.
local T = dofile(wb.dir .. "/tests/_warlock.lua")
local R = dofile(wb.dir .. "/Libs/LibBound/tests/reminders.lua")
local m = wb.mood
local KNOWN = { armor = { 706 } }
T.warlock(KNOWN[m] or {})
wb.login()
local ns = wb.ns
wb.advance(7)
if m == "armor" then
	R.Card(ns, "armor", "FelboundArmorFrame", { spell = "Demon Armor", key = "FelboundBuffKey" })
elseif m == "page" then
	R.Rows(ns, { "Demon Armor", "Well-Rested", "Well Fed", "Camp Benefits" })
end
