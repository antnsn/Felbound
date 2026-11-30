--@moods: talent notalent unlock art plain sound lateart report
-- Nightfall (Procs.lua, LibBound ProcWatch): Shadow Trance drawn by the game, no stack pips
local T = dofile(wb.dir .. "/tests/_warlock.lua")
local m = wb.mood
T.warlock({ 688 })
if m ~= "notalent" then wb.state.spells[18094] = "Nightfall" end
wb.login(m == "plain" and { saved = { FelboundDB = { nightfallArt = false } } } or nil)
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
	wb.check(w.sample:GetTexture() == ns.MEDIA .. "Nightfall", "the sample is the painted still")
elseif m == "art" then
	-- no stacks: one picture, the flame loop on the aura button itself (shown with the buff by the game)
	wb.check(w.artOK and w.artStages[1] and not w.artStages[2], "one picture, set up")
	wb.check(w.artHolder:IsShown() and not w.classic:IsShown(), "the flame shows, the plain icon doesn't")
	wb.expect("the art frame is 64 px", (wb.frame(name):GetWidth()), 64)
	wb.slash("/fel")
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "Procs" then ns.optionsState.Select(i) end end
	local art = false
	for _, f in ipairs(wb.frames()) do
		for _, r in ipairs(f.__regions or {}) do
			if r.__text == "Painted Nightfall (Shadow Trance)" and r:IsVisible() then art = true end
		end
	end
	wb.check(art, "the Procs page has the Painted switch")
	ns.db.nightfallArt = false
	wb.fire("SPELLS_CHANGED")
	wb.check(w.classic:IsShown() and not w.artHolder:IsShown(), "switched off: back to the icon")
	wb.expect("the plain frame is 44 px", (wb.frame(name):GetWidth()), 44)
	ns.db.nightfallArt = true
	w.artOK, w.artDone = false, false -- the setup failed (not only late)
	wb.fire("SPELLS_CHANGED")
	wb.check(w.classic:IsShown() and not w.artHolder:IsShown(), "art setup failed: the icon stays")
elseif m == "sound" then
	-- the game shows the button when Shadow Trance comes: a sound if ticked (off by default)
	local played = 0
	rawset(wb.G, "PlaySound", function() played = played + 1 end)
	wb.expect("the sound is off by default", ns.db.nightfallSound, false)
	local ab = w.artStages[1]
	ab:Hide(); ab:Show(); wb.advance(0.5)
	wb.expect("off: no sound", played, 0)
	ns.db.nightfallSound = true
	ab:Hide(); ab:Show(); wb.advance(0.5)
	wb.expect("on: the buff came, one sound", played, 1)
	-- our own frame appearing with the button already in it is not the buff coming
	wb.frame(name):Hide(); wb.frame(name):Show(); ab:Hide(); ab:Show(); wb.advance(0.5)
	wb.expect("the frame shown in the same moment: quiet", played, 1)
	w.classic:Show(); w.artHolder:Hide(); wb.advance(0.5)
	local ib = w.iconButton
	ib:Hide(); ib:Show(); wb.advance(0.5)
	wb.expect("the plain icon plays it too", played, 2)
elseif m == "plain" then
	wb.check(w.classic:IsShown() and not w.artHolder:IsShown(), "Painted off in the settings: the icon")
end
if m == "lateart" then
	-- the game hands the picture's button over only later (when the buff first comes)
	local ab = w.artStages[1]
	w.artStages, w.artOK = {}, false
	ns.modules[1]:Update()
	for _, mod in ipairs(ns.modules) do if mod.Update then mod:Update() end end
	wb.check(w.classic:IsShown() and w.artHolder:IsShown(), "waiting: the plain icon, the art shown so the game can fill it")
	w.artStages[1] = ab; w.relayout()
	wb.check(w.artOK and not w.classic:IsShown() and w.artHolder:IsShown(), "handed over: the art takes over")
elseif m == "report" then
	wb.slash("/fel procs")
	wb.check(wb.printed("nightfall: native true, art true"), "/fel procs reports the setup")
	ns.procWatches[1].initErr = "boom"
	wb.slash("/fel procs")
	wb.check(wb.printed("initErr: boom"), "and an init error, even when the other errors are empty")
end
