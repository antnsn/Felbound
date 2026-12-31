<!-- summary (CurseForge "Summary" field, at most 256 characters):
Warlock helper for WoW: Forever: one-click cards to summon your demon, keep Demon Armor up and make a Healthstone or Soulstone, a warning when Soul Shards run low, and Ritual of Summoning and Unending Breath beside the Escape menu.
-->

# Felbound

**The warlock helper for World of Warcraft: Forever: your demon, your armor, your stones and shards, explained.**

Felbound reminds you of what a warlock needs between fights: a demon that isn't out, Demon Armor that ran out, a missing Healthstone or Soulstone, and Soul Shards running low. Every card is one click away from fixing it.

**Full guide:** https://antnsn.github.io/Felbound/

## Your demon
- **No demon out** (out of combat, not mounted): click the card to summon the one you chose. Auto summons the Voidwalker once you know it, else the Imp.
- Says when the summon needs a **Soul Shard** and you have none.

## Armor, stones and shards
- **Demon Armor** (Demon Skin before it): a card when it's missing or about to run out. Click to cast.
- **Healthstone** (and **Soulstone**, if you turn it on): a card when there's none in your bags. Click to make one.
- **Soul Shards**: a warning when you're down to a few (3 by default).

## Travel
- **Press Escape**: beside the game menu you get Ritual of Summoning, Unending Breath and your Hearthstone.

## Also in it
- **DoT timers** (DoTs page): your DoTs and curses on the target as bars, drawn by the game so they keep running in dungeons, and every mob you DoT in a frame of its own with a timer per DoT, your target framed.
- **Dismiss a card**: right-click it, and it stays away until the problem is fixed.
- **Riding or in town**: buff cards can wait while you're mounted or in a city or inn (Skin page, off by default).
- **Show when** (Reminders page): per buff reminder, always, only in a group, or not in a raid.
- **Nightfall**: Shadow Trance (an instant Shadow Bolt) as a painted fel flame that burns while you have it, in combat too (drawn by the game). Or the plain icon, and a sound when it comes if you like. Procs page.
- **Buff key** (Extras page): out of combat, each press casts the next thing a card asks for. In combat it casts Demon Armor.
- **Well Rested and Well Fed**: a countdown before they run out, with a sound if you like.
- **Camp Benefits**: a countdown before the campfire buff runs out, and which ticked camp features it lacks.
- **Stats** (Stats page): the stats your spec gears for in a panel beside the character sheet, hit shown as `5.0% / 8%` against the cap. Tick the rows you want, or turn it off.
- **Carrot on a Stick** (Extras page, off by default): worn while you ride, in the trinket slot you pick; your own trinket goes back on when you get off. Not in instances, and never in combat.
- **Explained**: hover over a card or button for a plain-word explanation of what it does and why (can be turned off).
- **Your layout**: every frame can be moved, snapped to a grid and scaled (`/fel unlock`).
- **Three skins**: the warlock look, Blizzard and Flat.
- Loads on warlocks only.

## Commands
- `/fel`: open the options
- `/fel help`: list every command
- `/fel unlock`: show every frame so you can drag it into place
- `/fel lock`: lock the frames again
- `/fel reset`: put every frame back where it started
- `/fel grid [size]`: snap to a grid while moving, or set its size
- `/fel minimap`: show or hide the minimap button
- `/fel explain`: turn the plain-word explanations in tooltips on or off

## Ideas and contributions
- **Missing something?** New features are added on request: leave a comment here.
- **Feel free to contribute**: the code is on GitHub, https://github.com/antnsn/Felbound (issues and pull requests welcome).
- **Want a Bound addon for another class?** The shared core, LibBound, has a guide and API reference: https://antnsn.github.io/LibBound/

## The Bound family
Felbound is one of the Bound addons, one per class, built on the same core: Lightbound (paladin), Chronobound (mage), Stormbound (shaman), Packbound (hunter), Spiritbound (priest), Felbound (warlock), Dreambound (druid), Ragebound (warrior) and Shadowbound (rogue). They look like their class but work the same way, so if you know one, you know them all.

## Changelog
<!-- changelog:start -->
### 0.4.0

- **Buff key in combat.** In a fight the key did nothing. Now each press casts Demon Armor (Demon Skin before you learn it) on you. The card goes away when the cast lands. From LibBound 97.
- **Show when, per reminder** (new **Reminders** page): **Always** (default), **Only in a group** (party or raid) or **Hide in raid**. While it says no there is no card, no warning, and the buff key skips it. For Demon Armor, Well-Rested, Well Fed and Camp Benefits. From LibBound 98.

### 0.3.0

- **Stats beside the character sheet** (new **Stats** page): a panel on the right of the character sheet with the stats your spec gears for (spell hit, Shadow and Fire spell power, spell crit, Stamina, Spirit, Intellect). It picks the spec from your talent points; on the page you can pick another, and tick any row on or off. Hit reads `5.0% / 8%`: what you have and the cap, green once you reach it (the caps are settings). The first switch on the page, or `/fel stats`, turns the whole panel off. From LibBound 94.
- **Your DoTs and curses on the target, with timers** (**DoTs** page): a bar per debuff. The game draws the timers, so they keep running in dungeon fights where addons can't read the target's debuffs. A debuff you haven't put on shows dim; the last 3 seconds pulse. From LibBound 81-82.
- **No reminders while you're dead.** Cards stay hidden while you're dead or running back as a spirit, and come back once you're alive. From LibBound 67.
- **Every mob you DoT, in a frame of its own.** Like DoTimer: a block per mob with a timer per DoT, your target framed, and a mob's raid mark and "focus" next to its name. Where Forever hides which mob is which (dungeons), it follows mobs by their nameplates: turn on enemy nameplates (V). `/fel dots` says for each DoT cast whether it was listed and why. Move it with the other frames; turn it off on the **DoTs** page. From LibBound 92-93.
- **A right-click doesn't minimize the DoT frames** unless you turn on **Can be minimized** on the **DoTs** page (off by default). From LibBound 93.
- **A tidier DoTs page.** The switch per debuff sits two to a row, only for debuffs you know. From LibBound 93.
- **Options pages fit.** The Camp page's Enchanted Lute switch fits on one line, and the fel skin's description is no longer cut off on the **Skin** page. From LibBound 93.

### 0.2.6

- **Options look clearer.** A choice with a few short values shows them side by side, a longer list opens as a dropdown. Sliders show their range, and a click on the number lets you type one. **Reset positions** asks for a second click. From LibBound 63-64.
- **Cards that need a click stand out; timers are quieter.** From LibBound 63.
- The minimap button no longer takes the place of EllesmereUI's minimap button collector. From LibBound 65.

### 0.2.5

- **Right-click a card to dismiss it** until it is fixed: it stays away through a fight or a ride, and comes back the next time it is needed. A right-click never casts. From LibBound 62.

### 0.2.4

- **Painted Nightfall shows in game now**: Forever blocked part of its setup (a script hook on the game's aura button), so the game's own icon showed instead. From LibBound.
- **/fel procs** prints what the proc watches set up, for bug reports. From LibBound.
- Option descriptions that wrap to a third line no longer run into the switch below. From LibBound.

### 0.2.3

- **Hide buff cards while mounted** and **in cities and inns** (Skin page, General; both off by default): the buff cards and their warnings wait until you get off or leave town. From LibBound.

### 0.2.2

- **Nightfall, painted**: Shadow Trance shows as a painted fel flame with purple flame wings, burning while you have it: a breathing glow, light streaming back through the flames, wisps peeling off. **Painted Nightfall (Shadow Trance)** on the Procs page switches back to the icon. From LibBound 49's proc art.
- **Sound when Nightfall (Shadow Trance) comes** (Procs page, off by default): a warning sound when you get Shadow Trance, in combat too. From LibBound 49.

### 0.2.2 beta 1

- **Unlock frames** in the options window steps the window aside so you can drag the frames; locking them brings it back. From LibBound.

### 0.2.1

- The proc switches have their own **Procs** page; on the Extras page the text ran into the buttons at the bottom.

### 0.2.0

- **Nightfall**: Shadow Trance (an instant Shadow Bolt) as a movable icon while you have it, in combat too (drawn by the game). Extras page. From LibBound's new proc watch.

### 0.1.0

- **Camp Benefits** (Forever's campfire buff, new **Camp** page): a warning before it runs out, and a chat line naming the camp features you ticked that the campfire lacks (Camp Chair, First Aid Kit, Mana Well, ...). From LibBound, the same in every Bound addon.

### 0.1.0 beta 6

- **Carrot on a Stick** (Extras page, off by default): put it on when you mount, in the trinket slot you pick, and your own trinket back when you get off. Not in instances; in combat it waits until the fight is over. From LibBound, the same as in Lightbound.
- The Extras page is tidier: the Well-Rested and Well Fed switches sit in one row each.

### 0.1.0 beta 5

- Built on the latest LibBound, the shared core of the Bound addons, with its small fixes. Published on CurseForge straight from GitHub now.

### 0.1.0 beta 4

- **Minimap button** works with minimap addons (EllesmereUI, SexyMap, ElvUI, MinimapButtonBag, broker bars): it is a LibDBIcon button now. Its place on the minimap is kept.

### 0.1.0 beta 3

- **New icon**: hand-painted class art for the icon, the emblem and the faint crest behind the cards.

### 0.1.0 beta 2

- **New look**: a painted icon and emblem, and a faint class crest behind every card and in the corner of the options window and the travel panel (the Blizzard and Flat skins stay plain).

### 0.1.0 beta 1

- First test build: demon card (click to summon the chosen demon, says when a Soul Shard is missing), Demon Armor / Demon Skin timer, Healthstone and Soulstone cards, a Soul Shard warning, Ritual of Summoning and Unending Breath beside the Escape menu, Well-Rested and Well Fed, explanations, movable frames, Fel, Blizzard and Flat skins. Built on LibBound-1.0.
<!-- changelog:end -->
