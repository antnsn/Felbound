--@moods: presets off
-- the stats panel beside the character sheet (LibBound Stats, tests/stats.lua): each spec shows
-- its rows in order and is never empty, rows are switched on the Stats page, hit reads "x% / cap",
-- the master switch turns it all off, and the text stays inside the box
local T = dofile(wb.dir .. "/tests/_warlock.lua")
T.warlock({ 688 })
if wb.mood == "off" then
	wb.login({ saved = { FelboundDB = { stats = false } } })
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Off(wb.ns)
else
	wb.login()
	wb.advance(7)
	local S = dofile(wb.dir .. "/Libs/LibBound/tests/stats.lua")
	S.Fake()
	local rows = { "spellhit", "spShadow", "spFire", "scrit", "sta", "spi", "int" }
	S.Run(wb.ns, {
		{ trees = { 0, 0, 0 }, name = "Affliction", rows = rows }, -- no talent point yet
		{ trees = { 31, 0, 20 }, name = "Affliction", rows = rows },
		{ trees = { 0, 31, 20 }, name = "Demonology", rows = rows },
		{ trees = { 5, 10, 36 }, name = "Destruction", rows = rows },
	})
end
