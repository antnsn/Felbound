---
title: Nightfall
parent: Features
nav_order: 4.5
description: Shadow Trance (instant Shadow Bolt) shown while you have it, in combat too.
---

# Nightfall

With the Nightfall talent, Corruption and Drain Life can give you **Shadow Trance**: your next Shadow Bolt is instant. Felbound shows it while you have it, **in combat too**.

## What it shows

**A painted fel flame** (on by default), only while you have Shadow Trance: a green head with purple flame wings that burns, with a glow that breathes, light streaming back through the flames and wisps peeling off.

**The plain look** (untick **Painted Nightfall (Shadow Trance)**): the Shadow Trance icon with a swipe for the time left.

Forever hides your buffs from addons in combat. Felbound doesn't read the buff itself: it hands it to the game's own aura display, and the game draws the flame (or the icon) into Felbound's frame.
{: .note }
Felbound never reads the buff. The sound comes from the game showing the flame: that moment reaches Felbound in combat too.

It shows only when you have the talent. Move it with `/fel unlock`.

## Settings

In `/fel`, page **Procs**: **Show Nightfall (Shadow Trance)** and **Painted Nightfall (Shadow Trance)** (both on by default), and **Sound when Nightfall (Shadow Trance) comes** (off by default).

The flame is a Felbound painting; its glow, light and wisps are laid on in `tools/nightfall_art`.
