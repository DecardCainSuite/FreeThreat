# Free Threat — CurseForge

## Fields

- **Project name:** Free Threat
- **Summary:** A small threat meter: everyone's threat on your target, the line where you pull aggro, and a warning before you do.
- **Main category:** Combat
- **Extra categories:** Raid Frames, Miscellaneous
- **Logo:** `images/FreeThreat-logo-1024.png` (the 400 px version is there if needed)

## Gallery (title — description)

1. `images/fthreat_1.png` — **Free Threat** — Know who the mob will hit next.
2. `images/fthreat_2.png` — **The line you must not cross** — The orange line is where you take aggro, with the game's own melee and ranged rules.
3. `images/fthreat_3.png` — **Placed in a second** — /fthreat test shows sample rows: drag the meter by its title, then lock it.

The slides have dashed frames waiting for screenshots: see `curseforge/shots/README.md`, then run `python3 curseforge/build_gallery.py` from the repo root.

---

## Description (paste into the Markdown editor)

# Free Threat

Know who the mob will hit next.

- One bar per group member, in class colour (pets dimmed), with their share of the tank's threat. Your row is outlined; » marks who holds aggro.
- The **pull aggro line** in orange: where you take aggro, with the game's own melee and ranged rules.
- A **warning** (red title and a sound) when your threat reaches 90% of that line (your choice), not while you tank.
- Follows your target or your focus. With a friendly target (a healer on the tank) it shows the mob your target fights.
- Shown in a group, always or never; hidden when there is nothing to show. `/fthreat test` shows sample rows so you can place it.
- When the game hides a player's threat, the row stays in the meter, without a percentage.
- The game's damage meter and **Details!** windows can take the same look.

Part of the **Free suite**: options open in Free Hub when it is installed.
