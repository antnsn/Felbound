--@moods: bars unlock ooc notarget secret switch unknown nocontainer reloadcombat group timelineH timelineV long pulse pulseoff castgroup spellbook options report castids secretguid bookcombat castswitch parked parkedearly mouseover rankdur samename grouptarget focusgroup minimized rank1 seconds refused minimizefade mouseblocked initfail placefail owner ownerH locked
-- Your DoTs on the target (Dots.lua, LibBound DotWatch): the game's aura container on "target"
local T = dofile(wb.dir .. "/tests/_warlock.lua")
local m = wb.mood
T.warlock({ 688 })
local s = wb.state
s.spells[172], s.spells[348], s.spells[980] = "Corruption", "Immolate", "Curse of Agony"
if m ~= "rank1" and m ~= "rankdur" then s.spells[25311] = "Corruption" end -- the top rank: 18 s
s.target = { name = "Defias Thug", enemy = true, guid = "Creature-0-1-1-1-100-1" }
-- nocontainer logs in during a fight, so the build waits until the client has lost AuraContainer
if m == "reloadcombat" or m == "nocontainer" or m == "bookcombat" or m == "parkedearly" or m == "rankdur" or m == "initfail" or m == "owner" or m == "ownerH" then s.inCombat = true end
if m == "long" then s.spells[1490] = "Curse of the Elements"; s.spells[980] = nil end
if m == "castids" then s.spells[172] = nil; s.spells[555] = "Corruption" end
if m == "castgroup" or m == "grouptarget" or m == "focusgroup" or m == "placefail" or m == "locked" then s.spells[1490] = "Curse of the Elements" end
local look = (m == "timelineH" or m == "long" or m == "parked" or m == "parkedearly" or m == "rankdur" or m == "placefail" or m == "ownerH" or m == "locked") and "timelineH" or m == "timelineV" and "timelineV" or nil
local saved = {}
if look then saved.dotLook = look end
if m == "pulseoff" then saved.dotPulse = 0 end
wb.login({ saved = { FelboundDB = saved } })
wb.advance(1)
if m == "nocontainer" then
	local CF = wb.G.CreateFrame
	rawset(wb.G, "CreateFrame", function(kind, ...)
		if kind == "AuraContainer" then error("no AuraContainer") end
		return CF(kind, ...)
	end)
	wb.combat(false); wb.advance(0.5)
end
if m == "rankdur" then -- a per-rank duration table, as an addon may give it
	local slot = wb.ns.dotWatch.slots[1]
	slot.members[1].duration = { [172] = 12, [25311] = 18 }
	slot.duration = slot.members[1].duration
	wb.combat(false); wb.advance(0.5)
end
if m == "initfail" then -- the game's button refuses a child frame (seen in combat by ForeverAuras)
	local CF = wb.G.CreateFrame
	rawset(wb.G, "CreateFrame", function(kind, n, parent, ...)
		if kind == "Frame" and parent and rawget(parent, "__kind") == "AuraButton" then error("refused") end
		return CF(kind, n, parent, ...)
	end)
	wb.combat(false); wb.advance(0.5)
end
-- is obj inside frame (parent chain)?
local function inside(obj, frame)
	local p = obj and obj:GetParent()
	for _ = 1, 20 do
		if not p then return false end
		if p == frame then return true end
		p = p:GetParent()
	end
	return false
end
if m == "owner" or m == "ownerH" then -- the client's rule: what the button drives must be inside it
	local CF = wb.G.CreateFrame
	rawset(wb.G, "CreateFrame", function(kind, ...)
		local f = CF(kind, ...)
		if kind ~= "AuraContainer" then return f end
		local add = f.AddAuraSlot
		f.AddAuraSlot = function(c, key, filter, o)
			local init = o and o.initializeFrame
			if init then
				o.initializeFrame = function(ab)
					local function guard(obj)
						if not inside(obj, ab) then error("bad object in function call (must be the owner or a direct or indirect descendant of owner)") end
					end
					ab.SetDurationBar = function(_, sb) guard(sb) end
					ab.SetDurationText = function(_, fs) guard(fs) end
					return init(ab)
				end
			end
			return add(c, key, filter, o)
		end
		return f
	end)
	wb.combat(false); wb.advance(0.5)
end
if m == "parkedearly" then -- the game hands over no button until the debuff first comes
	local CF = wb.G.CreateFrame
	rawset(wb.G, "CreateFrame", function(kind, ...)
		local f = CF(kind, ...)
		if kind == "AuraContainer" then f.AddAuraSlot = function() end end
		return f
	end)
	wb.combat(false); wb.advance(0.5)
end
local ns = wb.ns
local name = "FelboundDots"
-- in combat the frame shows and hides by alpha (the game's containers inside may hold hidden values)
local function visible() return wb.shown(name) and (wb.frame(name):GetAlpha() or 1) > 0 end
-- the real C_SpellBook: item info has the spell ID, the name comes from GetSpellBookItemName
local function FakeBook()
	rawset(wb.G, "C_SpellBook", {
		GetNumSpellBookSkillLines = function() return 1 end,
		GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 2 } end,
		GetSpellBookItemInfo = function(i) return { spellID = i == 1 and 999001 or 999002 } end,
		GetSpellBookItemName = function(i) return i == 1 and "Corruption" or "Fireball" end,
	})
end
local function keys()
	local out = {}
	for _, slot in ipairs(ns.DotSlots()) do out[#out + 1] = slot.key end
	return table.concat(out, ",")
end

if m == "bars" then
	wb.combat(true); wb.advance(0.5)
	wb.check(visible(), "in combat with a hostile target: shown")
	wb.expect("slots: Corruption, Immolate, the curse group", keys(), "corruption,immolate,curse")
	for _, slot in ipairs(ns.DotSlots()) do
		wb.check(slot.container and slot.filter, slot.key .. ": a container slot was added")
		wb.check(slot.bar and slot.bound, slot.key .. ": the game's button got our bar")
	end
	local corr = ns.DotSlots()[1]
	wb.check(corr.iconBound, "the game writes the debuff's icon (SetIcon): a group's icon follows the cast in combat")
	local _, mrel = corr.mover:GetPoint(1)
	wb.check(mrel == corr.button and corr.mover:IsShown(), "bars: that icon sits on the button over the row's icon")
elseif m == "unlock" then
	wb.slash("/fel unlock"); wb.advance(0.5)
	wb.check(visible(), "unlocked out of combat: shown to place it")
	wb.check(ns.DotSlots()[1].sample:IsShown(), "with sample bars")
elseif m == "ooc" then
	wb.check(not visible(), "out of combat: hidden")
	local f = wb.frame(name)
	wb.check(not f.__mouse and not f.__motion and not f.__clicks, "and lets the mouse through (no right-click to minimize it)")
elseif m == "notarget" then
	s.target = nil; wb.fire("PLAYER_TARGET_CHANGED")
	wb.combat(true); wb.advance(0.5)
	wb.check(not visible(), "no target in combat: hidden")
elseif m == "secret" then
	rawset(wb.G, "UnitCanAttack", function() return wb.SECRET end)
	s.secret = true
	wb.combat(true); wb.advance(0.5)
	wb.check(visible(), "hidden hostility counts as hostile: shown")
elseif m == "switch" then
	local n = 0
	for _, slot in ipairs(ns.DotSlots()) do
		local orig = slot.container.SetUnit
		slot.container.SetUnit = function(c, u) if u == "target" then n = n + 1 end return orig(c, u) end
	end
	wb.combat(true)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.2)
	wb.expect("every container re-pointed at the new target", n, #ns.DotSlots())
elseif m == "unknown" then
	wb.check(not keys():find("siphon"), "Siphon Life not known: no slot")
elseif m == "nocontainer" then
	wb.combat(true); wb.advance(0.5)
	wb.expect("no AuraContainer: not native", ns.dotWatchNative, false)
	wb.check(not visible(), "and never shown")
elseif m == "reloadcombat" then
	local loaded
	rawset(wb.G, "C_AddOns", setmetatable({ IsAddOnLoaded = function() return false end,
		LoadAddOn = function(n) loaded = n end }, { __index = wb.G.C_AddOns }))
	wb.check(ns.DotSlots()[1] == nil or not ns.DotSlots()[1].container, "logged in during a fight: nothing built yet")
	wb.combat(false); wb.advance(0.5)
	wb.check(ns.DotSlots()[1] and ns.DotSlots()[1].container, "built when the fight ends")
	wb.expect("after loading the game's aura container", loaded, "Blizzard_AuraContainer")
elseif m == "group" then
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	wb.check(curse, "one slot for the curses")
	wb.check(curse.idSet[980] and curse.idSet[1490] and curse.idSet[18223], "holding every curse's ranks")
	wb.expect("named by the first curse until one is cast", curse.name, "Curse of Agony")
elseif m == "timelineH" or m == "timelineV" then
	local len, sec = ns.dotWatch.scalePx, ns.dotWatch.scaleSec -- pixels for the scale's seconds (fits the longest DoT since LibBound 89)
	wb.check(len <= (m == "timelineH" and ns.dotWatch.strip:GetWidth() or ns.dotWatch.strip:GetHeight()), "the scale fits the strip")
	local corr = ns.DotSlots()[1]
	wb.expect("Corruption's bar is 18 s of the strip's scale", m == "timelineH" and corr.bar:GetWidth() or corr.bar:GetHeight(), len * 18 / sec)
	local p, rel, rp = corr.mover:GetPoint(1)
	wb.check(rel == corr.bar:GetStatusBarTexture(), "the icon rides the end of the fill")
	wb.expect("at the fill's end", rp, m == "timelineH" and "RIGHT" or "TOP")
	local _, srel, sp = corr.bar:GetPoint(1)
	wb.check(srel == corr.clip, "the bar starts in its clip")
	wb.expect("from now", sp, m == "timelineH" and "LEFT" or "BOTTOM")
	wb.check(inside(corr.bar, corr.button), "inside the game's button (the client drives only what it owns)")
	wb.check(inside(corr.timeText, corr.button), "the seconds too")
	local _, brel = corr.button:GetPoint(1)
	wb.check(brel == ns.dotWatch.strip, "the button sits at now on the strip")
	wb.slash("/fel unlock"); wb.advance(0.3)
	wb.check(visible() and corr.sampleIcon and corr.sampleIcon:IsShown(), "unlocked: sample icons on the strip")
	wb.slash("/fel lock"); wb.advance(0.3)
	wb.check(not corr.sampleIcon:IsShown(), "locked again: gone")
elseif m == "long" then
	local W = ns.dotWatch.scalePx
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	wb.expect("named by the known curse", curse.name, "Curse of the Elements")
	wb.expect("a 300 s curse keeps its true length (not capped)", curse.bar:GetWidth(), W * 300 / ns.dotWatch.scaleSec)
	wb.check(curse.marker, "a static icon past the strip's end")
	local _, mrel, mrp = curse.marker:GetPoint(1)
	wb.check(mrel == curse.clip and mrp == "RIGHT", "just past the far end")
	wb.check(inside(curse.marker, curse.button), "shown by the game with the debuff (no Lua in combat)")
	wb.check(inside(curse.timeText, curse.clip), "its seconds are cut with the icon, not drawn past the strip")
	wb.check(not ns.DotSlots()[1].marker:IsShown(), "an 18 s DoT shows none")
elseif m == "pulse" or m == "pulseoff" then
	local corr = ns.DotSlots()[1]
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 172)
	wb.advance(10)
	wb.check(not corr.pulse:IsPlaying(), "8 s left: no pulse")
	wb.advance(5.5)
	if m == "pulse" then
		wb.check(corr.pulse:IsPlaying(), "under 3 s left (from your cast) while the game shows it: pulses")
		corr.watch:Hide(); wb.advance(0.5)
		wb.check(not corr.pulse:IsPlaying(), "the game no longer shows it on the target: no pulse")
	else
		wb.check(not corr.pulse:IsPlaying(), "pulse set to 0: never")
	end
elseif m == "castids" then s.spells[172] = nil; s.spells[555] = "Corruption" end
if m == "castgroup" then
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	wb.expect("before a cast: the first curse you know", curse.name, "Curse of Agony")
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-2", 1490)
	wb.expect("after casting it: named by Curse of the Elements", curse.name, "Curse of the Elements")
	wb.expect("with its icon", curse.iconTex:GetTexture(), 136130)
	wb.expect("and its duration", curse.duration, 300)
elseif m == "spellbook" then
	local corr = ns.DotSlots()[1]
	local got
	corr.container.SetAuraSlotCandidateFilters = function(_, _, f) got = f end
	FakeBook()
	wb.fire("SPELLS_CHANGED"); wb.advance(0.3)
	wb.check(corr.idSet[999001], "a rank found in the spellbook joins Corruption's slot")
	wb.check(got and got.includeSpellIDs and got.includeSpellIDs[999001] and got.includeSpellIDs[172], "and the game's filter")
	wb.check(not corr.idSet[999002], "other spells don't")
elseif m == "options" then
	wb.slash("/fel")
	local found
	for i, p in ipairs(ns.optionsState.pages) do if p.title == "DoTs" then ns.optionsState.Select(i); found = true end end
	wb.check(found, "a DoTs page")
	local seen = {}
	for _, f in ipairs(wb.frames()) do
		for _, r in ipairs(f.__regions or {}) do
			if r.__text and r:IsVisible() then seen[r.__text] = true end
		end
	end
	for _, t in ipairs({ "Show DoT timers", "Corruption", "Immolate", "Curses", "Look", "Bars", "Timeline across", "Timeline up" }) do
		wb.check(seen[t], "the page shows " .. t)
	end
	local slider = false
	for t in pairs(seen) do if t:find("^Pulse in the last") then slider = true end end
	wb.check(slider, "the page shows the pulse slider")
	ns.db.dot_curse = false
	wb.fire("SPELLS_CHANGED"); wb.advance(0.2)
	wb.expect("curses switched off: their slot goes", keys(), "corruption,immolate")
elseif m == "report" then
	wb.slash("/fel dots")
	wb.check(wb.printed("corruption: native true, filter HARMFUL|PLAYER, up"), "one line per slot with native, filter and up")
	wb.check(wb.printed("curse: .*last cast none"), "and the last cast")
elseif m == "castids" then
	-- the aura's ID isn't a spell you learn; the cast's is (castIDs)
	local corr = ns.dotWatch.slots[1]
	corr.members[1].castIDs = { 555 }
	wb.fire("SPELLS_CHANGED"); wb.advance(0.2)
	wb.check(keys():find("corruption"), "known through its cast ID: shown")
elseif m == "secretguid" then
	rawset(wb.G, "UnitGUID", function() return wb.SECRET end)
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-3", 172)
	wb.check(ns.DotSlots()[1].casts["?"], "a hidden target GUID: the cast is kept under the shared key")
elseif m == "bookcombat" then
	FakeBook()
	wb.fire("SPELLS_CHANGED") -- in combat: the scan waits
	wb.combat(false); wb.advance(0.3)
	wb.check(ns.dotWatch.slots[1].idSet[999001], "the spellbook scan put off by the fight runs when it ends")
elseif m == "castswitch" then
	local corr = ns.DotSlots()[1]
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-9", 172)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-9", 172)
	wb.check(corr.casts["Creature-0-1-1-1-100-1"], "the cast counts for the mob it was sent at")
	wb.check(not corr.casts["Creature-0-1-1-1-101-2"], "not for the target picked while it flew")
elseif m == "parked" then
	-- since LibBound 87 the parked icons show only while placing the frame: in game the button's
	-- show/hide never reached Lua, so they sat dim under live icons
	local corr = ns.DotSlots()[1]
	wb.combat(true); wb.advance(0.3)
	wb.check(not (corr.parked and corr.parked:IsShown()), "in a fight: no parked icon")
	wb.combat(false); wb.advance(0.3)
	wb.slash("/fel unlock"); wb.advance(0.5)
	corr.watch:Hide() -- the debuff is missing
	wb.check(corr.parked and corr.parked:IsShown() and corr.parked:GetAlpha() > 0, "unlocked: a dim icon parked at now")
	local _, rel = corr.parked:GetPoint(1)
	wb.check(rel == ns.dotWatch.strip, "beside the strip")
elseif m == "parkedearly" then
	local corr = ns.DotSlots()[1]
	wb.check(not corr.bar, "no button from the game yet")
	wb.combat(false); wb.advance(0.3)
	wb.slash("/fel unlock"); wb.advance(0.5)
	wb.check(corr.parked and corr.parked:IsShown(), "unlocked: parked even with no button from the game")
elseif m == "mouseover" then
	local corr = ns.DotSlots()[1]
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Pillager", "cast-7", 172) -- on the mouseover
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-7", 172)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.advance(15.5)
	wb.check(corr.pulse:IsPlaying(), "a mouseover cast's timer is found once that mob is the target")
elseif m == "rankdur" then
	local corr = ns.dotWatch.slots[1]
	wb.check(not corr.initErr, "the button was taken without an error")
	wb.expect("the known rank's seconds", corr.duration, 12)
	wb.check(corr.up, "and the debuff is seen")
elseif m == "samename" then
	-- another "Defias Thug" under the mouse, not the target: the cast can't be told apart
	local UN, UG, UU = wb.G.UnitName, wb.G.UnitGUID, wb.G.UnitIsUnit
	rawset(wb.G, "UnitName", function(u) if u == "mouseover" then return "Defias Thug" end return UN(u) end)
	rawset(wb.G, "UnitGUID", function(u) if u == "mouseover" then return "Creature-0-1-1-1-100-3" end return UG(u) end)
	rawset(wb.G, "UnitIsUnit", function(a, b) if a == "mouseover" or b == "mouseover" then return false end return UU(a, b) end)
	local corr = ns.DotSlots()[1]
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Thug", "cast-8", 172)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-8", 172)
	wb.check(not corr.casts["Creature-0-1-1-1-100-1"], "not credited to the target of the same name")
	wb.check(not corr.casts["Creature-0-1-1-1-100-3"], "nor to the one under the mouse")
elseif m == "grouptarget" then
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	local thug, pillager = s.target, { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-a", 980) -- Agony on the Thug
	s.target = pillager; wb.fire("PLAYER_TARGET_CHANGED")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-b", 1490) -- Elements on the Pillager
	wb.expect("on the Pillager: Elements", curse.duration, 300)
	s.target = thug; wb.fire("PLAYER_TARGET_CHANGED")
	wb.expect("back on the Thug: Agony's 24 s", curse.duration, 24)
	wb.expect("and its name", curse.name, "Curse of Agony")
elseif m == "focusgroup" then
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	wb.combat(true)
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-a", 980) -- Agony on the target
	wb.fire("UNIT_SPELLCAST_SENT", "player", "Defias Pillager", "c-f", 1490) -- Elements on another mob
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-f", 1490)
	wb.expect("the target's slot still shows Agony", curse.name, "Curse of Agony")
	wb.expect("with Agony's duration", curse.duration, 24)
	wb.check(curse.casts["name:Defias Pillager"], "the other mob's cast is kept")
elseif m == "minimized" then
	local f = wb.frame(name)
	f.IsProtected = function() return true end -- in game the containers may make it protected
	wb.combat(true); wb.advance(0.5)
	wb.check(visible(), "in combat: shown")
	f:Dismiss(); wb.advance(1)
	wb.check(not visible(), "minimized in combat: stays out of sight")
	wb.combat(false); wb.advance(0.5)
	wb.check(not wb.shown(name), "hidden for good once the fight ends")
elseif m == "rank1" then
	wb.expect("Corruption rank 1 (the only one known) lasts 12 s", ns.DotSlots()[1].duration, 12)
elseif m == "seconds" then
	local corr = ns.DotSlots()[1]
	wb.check(corr.timeText and corr.timeBound, "the game writes the seconds into the bar (SetDurationText)")
elseif m == "refused" then
	local corr = ns.DotSlots()[1]
	local fail = 1
	local orig = corr.container.SetEnabled
	corr.container.SetEnabled = function(c, on)
		if on and fail > 0 then fail = fail - 1; error("refused") end
		return orig(c, on)
	end
	wb.combat(true)
	s.target = { name = "Defias Pillager", enemy = true, guid = "Creature-0-1-1-1-101-2" }
	wb.fire("PLAYER_TARGET_CHANGED")
	wb.check(corr.off and corr.retargetErr, "a refused enable is noted")
	wb.advance(0.5)
	wb.check(not corr.off, "and tried again until it works")
elseif m == "minimizefade" then
	local f = wb.frame(name)
	wb.combat(true); wb.advance(0.5)
	f:Dismiss(); wb.advance(0.5)
	wb.check(wb.shown(name) and not visible(), "minimized in combat: faded, not hidden (it holds the game's containers)")
	wb.combat(false); wb.advance(0.5)
	wb.check(not wb.shown(name), "hidden once the fight ends")
elseif m == "mouseblocked" then
	local f = wb.frame(name)
	wb.combat(true); wb.advance(0.5)
	local function blocked() error("Interface action failed because of an AddOn") end
	f.EnableMouse, f.SetMouseMotionEnabled, f.SetMouseClickEnabled = blocked, blocked, blocked
	s.target = nil; wb.fire("PLAYER_TARGET_CHANGED"); wb.advance(0.5)
	wb.check(not visible(), "the target gone: hidden, without an error from blocked mouse calls")
elseif m == "initfail" then
	local corr = ns.dotWatch.slots[1]
	wb.check(corr.initErr, "the failed hand-over is noted")
	wb.check(not corr.bar, "and leaves no bar behind that could stay full")
elseif m == "placefail" then
	local curse
	for _, slot in ipairs(ns.DotSlots()) do if slot.key == "curse" then curse = slot end end
	wb.combat(true)
	curse.bar.SetParent = function() error("refused") end
	curse.bar.SetSize = function() error("refused") end
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-p", 1490)
	wb.expect("relabelled without an error", curse.name, "Curse of the Elements")
elseif m == "owner" or m == "ownerH" then
	for _, slot in ipairs(ns.DotSlots()) do
		wb.check(not slot.initErr, slot.key .. ": the client takes the bar (" .. tostring(slot.initErr) .. ")")
		wb.check(slot.bar and slot.timeBound, slot.key .. ": bar and seconds bound")
	end
elseif m == "locked" then
	-- in combat the client refuses every call from us into the button's subtree
	local function locked() error("locked: auras are restricted") end
	wb.combat(true); wb.advance(0.5)
	local curse
	for _, slot in ipairs(ns.DotSlots()) do
		if slot.key == "curse" then curse = slot end
		for _, k in ipairs({ "bar", "mover", "marker", "timeText", "clip", "root", "button" }) do
			local o = slot[k]
			if o then
				for _, fn in ipairs({ "SetAlpha", "SetTexture", "SetPoint", "ClearAllPoints", "SetSize", "Show", "Hide", "SetShown", "SetParent", "SetAllPoints", "SetOrientation" }) do
					o[fn] = locked
				end
			end
		end
	end
	local corr = ns.DotSlots()[1]
	corr.watch:Hide(); wb.advance(0.2)
	wb.check(not corr.up, "the game hides the button: noted, without touching it")
	corr.watch:Show(); wb.advance(0.2)
	wb.check(corr.up, "and shows it again")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-l", 1490)
	wb.expect("relabelled in combat without an error", curse.name, "Curse of the Elements")
	wb.fire("UNIT_SPELLCAST_SUCCEEDED", "player", "c-k", 172); wb.advance(17)
end
