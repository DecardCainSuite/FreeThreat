-- Free Threat - settings shipped with the addon (Decard's choices). Used only for a new profile.

local ADDON, ns = ...

ns.DEFAULTS = {
    track = "target",        -- target | focus
    pets = true,             -- show pets' threat
    pullLine = true,         -- the line where you take aggro
    show = "GROUP",          -- GROUP (in a group) | ALWAYS | NEVER (only /fthreat test)
    hideEmpty = true,        -- hide the meter when there is no threat to show
    rows = 8,
    width = 240, rowHeight = 18,
    height = 0,              -- 0 = as tall as its rows; a number = fixed height (rows that fit), as in the Free UI layout
    pos = { x = 300, y = -120 },   -- centre offset from the screen's centre
    locked = false,
    warn = true, warnAt = 90,      -- warn when your threat reaches this % of the pull line (not while tanking)
    warnSound = true,
    tankMode = true,         -- while you tank: how close the second is ("2nd 85%")
    tps = true,              -- your threat per second in the title
    skinMeter = true,        -- the game's damage meter in this meter's look (Skin.lua)
    skinDetails = true,      -- Details! windows in the same look (DetailsSkin.lua)
}
