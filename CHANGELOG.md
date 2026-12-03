## Free Threat 0.3.1

- **Details!** windows in the same look as the threat meter and the game's damage meter: dark flat background, orange line, flat bars in class colours, Arial Narrow. Set through Details!' own settings, on by default (option "Details! windows too", Damage meters page).

## Free Threat 0.3.0

- **Options window**: a side list (what to show, warning, window, the game's damage meter, profiles), one column, every control aligned.
- **The game's damage meter in the threat meter's look**: dark flat windows with the orange line, flat bars in class colours, Arial Narrow (option, on by default; off = the game's look after /reload).
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile; the Free UI layout could land on a profile shared by such characters.
- Fixed height option (rows that fit), used by the Free UI layout for a window the size of the chat; Free UI can place the meter in one go (LibFreeLayout 2).
- Options: the Rows, Width and Row height sliders now follow the number you type, and the value is kept when you leave the box (no need to press Enter).
- Characters are saved with their realm again (a first login could save them as "Name - ").

## Free Threat 0.2.0

- **Move mode** (`/fthreat move` or the button in the options): a grid, snapping (Shift = free), arrow keys to nudge. It also opens with the game's Edit Mode. Shared by every Free addon, works without Free Hub.
- **Tank mode**: while you hold aggro, the title shows how close the second is ("2nd 85%").
- **Threat per second**: yours, in the title, over the last 5 seconds.

## Free Threat 0.1.0

First version.

- A small threat meter: one bar per group member (class colour, pets dimmed, your row outlined, » on whoever holds aggro) with their share of the tank's threat.
- **Pull aggro line** in orange: where you take aggro (the game's melee and ranged rules included).
- **Warning** (red title and a sound) when your threat reaches 90% of that line (your choice), not while you tank.
- Follows your target or your focus; with a friendly target (a healer on the tank) it shows the mob your target fights.
- Shown in a group (or always, or never); hidden when there is nothing to show. `/fthreat test` shows sample rows to place it; drag it by its title, lock it in the options.
- Options in Free Hub (or `/fthreat`), per-character profiles.
