-- Free Threat - options window (LibFreeUI): free-standing (/fthreat) or inside Free Hub.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local kit = UI:New({ name = "FreeThreatOptions", title = "Free Threat", sub = "Threat meter", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 780, h = 600,
                     nav = {
                         { "Meter", { { "show", "What to show" }, { "warning", "Warning" }, { "window", "Window" }, { "damage", "Damage meters" } } },
                         { false, { { "profiles", "Profiles" } } },
                     } })
-- kit.o.tabs = { { "main", "Meter" }, { "profiles", "Profiles" } }   -- 0.3: two tabs; 0.4: side list (LibFreeUI 6)

local function P() return ns.P() end
local function Get(k) return function() return P()[k] end end
local function Set(k) return function(v) P()[k] = v; ns.Changed(); kit:Refresh() end end

local function Build()
    local pages = kit:Build()
    local c = kit:Column(pages.show)
    c:Section("What to show")
    c:Choice("Shown", { { "GROUP", "In a group" }, { "ALWAYS", "Always" }, { "NEVER", "Never" } }, Get("show"), Set("show"))
    c:Choice("Threat on", { { "target", "My target" }, { "focus", "My focus" } }, Get("track"), Set("track"))
    c:Switch("Pets", Get("pets"), Set("pets"))
    c:Switch("Pull aggro line", Get("pullLine"), Set("pullLine"))
    c:Switch("Hide when there is nothing to show", Get("hideEmpty"), Set("hideEmpty"))
    c:Hint("When your target is friendly (a healer on the tank), the meter shows the mob your target fights.", true)
    c:Section("Extra lines")
    c:Switch("Tanking: show the second (\"2nd 85%\")", Get("tankMode"), Set("tankMode"))
    c:Switch("My threat per second", Get("tps"), Set("tps"))

    c = kit:Column(pages.warning)
    c:Section("Warning")
    c:Switch("Warn before you pull aggro", Get("warn"), Set("warn"))
    c:Slider("Warn at (% of pull line)", Get("warnAt"), function(v) P().warnAt = math.floor(v) end, { lo = 50, hi = 100, step = 5, min = 10, max = 100 })
    c:Switch("Sound", Get("warnSound"), Set("warnSound"))

    c = kit:Column(pages.window)
    c:Section("Window")
    c:Slider("Rows", Get("rows"), function(v) P().rows = math.floor(v); ns.Changed() end, { lo = 3, hi = 20, step = 1, min = 1, max = 40 })
    c:Slider("Width", Get("width"), function(v) P().width = math.floor(v); ns.Changed() end, { lo = 150, hi = 400, step = 10, min = 100, max = 800 })
    c:Slider("Row height", Get("rowHeight"), function(v) P().rowHeight = math.floor(v); ns.Changed() end, { lo = 12, hi = 30, step = 1, min = 10, max = 40 })
    c:Section("Place")
    c:Switch("Locked", Get("locked"), Set("locked"))
    c:ButtonRow("Move", { { "Move (grid)", function() ns.Move() end, true, 130 }, { "Show test rows", function() ns.ToggleTest() end, false, 140 } })
    c:Hint("Move: grid, Shift = free, arrow keys = 1 px (Shift 10). Also opens with the game's Edit Mode. Unlocked: drag the meter by its title. The yellow » marks who holds aggro; your own row is outlined.")

    c = kit:Column(pages.damage)
    c:Section("Damage meters")
    c:Switch("In this meter's look", Get("skinMeter"), function(v) Set("skinMeter")(v); if v and ns.SkinGameMeter then ns.SkinGameMeter() end end)
    c:Switch("Details! windows too", Get("skinDetails"), function(v) Set("skinDetails")(v); if ns.SkinDetails then ns.SkinDetails() end end)
    c:Hint("Flat dark windows with the orange line, flat bars in class colours. The game's meter: switched off, its own look again after /reload. Details!: set through its own settings (skin, bars, font), kept in its profile; switched off, choose another skin in Details!.", true)

    kit:ProfilesPage(pages.profiles, { mgr = function() return ns.profiles end, title = "Free Threat", switched = function() ns.Changed() end })
end

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeThreat", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
function ns.Toggle()
    if not ns.GetDB() then return end
    kit:Toggle("FreeThreat", DoBuild)
    kit:Refresh()
end
