# Free Threat — changelog

Newest first. Each release's notes come from `CHANGELOG.md` at the time it was published.

## Free Threat 0.3.7

- **New icon**: the whole Free suite has new icons, one object per addon in the same colours, easier to tell apart in the AddOns list and in Free Hub.

## Free Threat 0.3.6

- **Damage meter skin**: the game's meter is re-skinned only where something differs, so a repeated pass writes nothing new.
- **Drop-down lists in Free Hub**: clicking a line of an open list works again.

## Free Threat 0.3.5

- **Narrower options**: rows, tabs and the side list are tighter, so the options fit in a much smaller Free Hub window.

## Free Threat 0.3.4

- **Hidden values keep their row**: when the game hides a player's threat value, the row stays in the meter (sorted last, without a percentage) instead of disappearing. The meter does no maths on a hidden value.
- **Lighter damage meter skin**: the game's meter is re-skinned on a timer after its own refresh, and textures, colours and fonts are only written when they differ.

## Free Threat 0.3.3

- **Lighter when hidden**: the meter no longer runs its refresh timer every frame while its window is closed.

## Free Threat 0.3.2

- **Profiles under your full name**: names have a space on this server and the game gave the first name only, so two characters with the same first name (Decard Exe, Decard Cainn) shared their profile. Each character is now known by its full name and takes over the profile it had (its own copy when it was its old personal profile).
- **Windows in combat**: the options window closes when a fight starts and opens again when it ends (open in a fight, it could not be closed and Escape only emptied it).
- **Unlock all**: the threat meter's mover also opens and closes with Free Hub's "Unlock all frames" button (or /free unlock).

## Free Threat 0.3.1

- **Details!** windows in the same look as the threat meter and the game's damage meter: dark flat background, orange line, flat bars in class colours, Arial Narrow. Set through Details!' own settings, on by default (option "Details! windows too", Damage meters page).

## Free Threat 0.3.1

- **Details!** windows in the same look as the threat meter and the game's damage meter: dark flat background, orange line, flat bars in class colours, Arial Narrow. Set through Details!' own settings, on by default (option "Details! windows too", Damage meters page).

## Free Threat 0.3.0

- **Options window**: a side list (what to show, warning, window, the game's damage meter, profiles), one column, every control aligned.
- **The game's damage meter in the threat meter's look**: dark flat windows with the orange line, flat bars in class colours, Arial Narrow (option, on by default; off = the game's look after /reload).
- Profiles: a character whose realm the game never gives (seen on this server) keeps its own profile; the Free UI layout could land on a profile shared by such characters.
- Fixed height option (rows that fit), used by the Free UI layout for a window the size of the chat; Free UI can place the meter in one go (LibFreeLayout 2).
- Options: the Rows, Width and Row height sliders now follow the number you type, and the value is kept when you leave the box (no need to press Enter).
- Characters are saved with their realm again (a first login could save them as "Name - ").
