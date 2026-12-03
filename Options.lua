-- Free Threat - options window (LibFreeUI): free-standing (/fthreat) or inside Free Hub.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local kit = UI:New({ name = "FreeThreatOptions", title = "Free Threat", sub = "Threat meter", addon = ADDON,
                     icon = MEDIA .. "icon", circle = MEDIA .. "circle", shadow = MEDIA .. "shadow", w = 860, h = 640 })
kit.o.tabs = { { "main", "Meter" }, { "profiles", "Profiles" } }

local function P() return ns.P() end
local function Get(k) return function() return P()[k] end end
local function Set(k) return function(v) P()[k] = v; ns.Changed(); kit:Refresh() end end

local function Build()
    local pages = kit:Build()
    local LX, RX, COLW = kit.LX, kit.RX, kit.COLW
    local p = pages.main
    kit:Caption(p, "What to show", LX, 0)
    kit:Segmented(p, { { "GROUP", "In a group" }, { "ALWAYS", "Always" }, { "NEVER", "Never" } }, LX, kit:Y(1), COLW, Get("show"), Set("show"))
    kit:Segmented(p, { { "target", "My target" }, { "focus", "My focus" } }, LX, kit:Y(2), COLW, Get("track"), Set("track"))
    kit:SwitchRow(p, "Pets", LX, kit:Y(3), COLW, Get("pets"), Set("pets"))
    kit:SwitchRow(p, "Pull aggro line", LX, kit:Y(4), COLW, Get("pullLine"), Set("pullLine"))
    kit:SwitchRow(p, "Hide when there is nothing to show", LX, kit:Y(5), COLW, Get("hideEmpty"), Set("hideEmpty"))
    kit:Hint(p, "When your target is friendly (a healer on the tank), the meter shows the mob your target fights.", LX, kit:Y(6) + 4, COLW)
    kit:Caption(p, "Warning", LX, kit:Y(7))
    kit:SwitchRow(p, "Warn before you pull aggro", LX, kit:Y(8), COLW, Get("warn"), Set("warn"))
    kit:SliderRow(p, "Warn at (% of the pull line)", LX, kit:Y(9), COLW, Get("warnAt"), function(v) P().warnAt = math.floor(v) end,
        { lo = 50, hi = 100, step = 5, min = 10, max = 100 })
    kit:SwitchRow(p, "Sound", LX, kit:Y(10), COLW, Get("warnSound"), Set("warnSound"))

    kit:Caption(p, "Window", RX, 0)
    kit:SliderRow(p, "Rows", RX, kit:Y(1), COLW, Get("rows"), function(v) P().rows = math.floor(v); ns.Changed() end, { lo = 3, hi = 20, step = 1, min = 1, max = 40 })
    kit:SliderRow(p, "Width", RX, kit:Y(2), COLW, Get("width"), function(v) P().width = math.floor(v); ns.Changed() end, { lo = 150, hi = 400, step = 10, min = 100, max = 800 })
    kit:SliderRow(p, "Row height", RX, kit:Y(3), COLW, Get("rowHeight"), function(v) P().rowHeight = math.floor(v); ns.Changed() end, { lo = 12, hi = 30, step = 1, min = 10, max = 40 })
    kit:SwitchRow(p, "Locked", RX, kit:Y(4), COLW, Get("locked"), Set("locked"))
    kit:SwitchRow(p, "Tanking: show the second (\"2nd 85%\")", LX, kit:Y(11), COLW, Get("tankMode"), Set("tankMode"))
    kit:SwitchRow(p, "My threat per second", LX, kit:Y(12), COLW, Get("tps"), Set("tps"))
    local bTest = kit:Button(p, "Show test rows", 150, false, function() ns.ToggleTest() end)
    bTest:SetPoint("TOPLEFT", RX, kit:Y(5)); kit:Flow(bTest, "TOPLEFT", RX, kit:Y(5))
    local bMove = kit:Button(p, "Move (grid)", 130, true, function() ns.Move() end)
    bMove:SetPoint("TOPLEFT", RX + 160, kit:Y(5)); kit:Flow(bMove, "TOPLEFT", RX + 160, kit:Y(5))
    kit:Hint(p, "Move: grid, Shift = free, arrow keys = 1 px (Shift 10). Also opens with the game's Edit Mode. Unlocked: drag the meter by its title. The yellow » marks who holds aggro; your own row is outlined.", RX, kit:Y(6) + 4, COLW)
    kit:Caption(p, "The game's damage meter", RX, kit:Y(8))
    kit:SwitchRow(p, "In this meter's look", RX, kit:Y(9), COLW, Get("skinMeter"), function(v) Set("skinMeter")(v); if v and ns.SkinGameMeter then ns.SkinGameMeter() end end)
    kit:Hint(p, "Flat dark windows with the orange line, flat bars in class colours. Switched off: the game's look again after /reload.", RX, kit:Y(10) + 4, COLW)

    local pp = pages.profiles
    local PM = function() return ns.profiles end
    local function items(except)
        local out, m = {}, PM()
        if not m then return out end
        for _, name in ipairs(m:List()) do if not (except and name == m:Current()) then out[#out + 1] = { key = name, label = name } end end
        return out
    end
    kit:Caption(pp, "Profile", LX, 0)
    kit:Dropdown(pp, "This character", LX, kit:Y(1), COLW, function() return items(false) end,
        function() return PM() and PM():Current() end, function(v) if PM() then PM():Set(v); ns.Changed(); kit:Refresh() end end)
    kit:Dropdown(pp, "Copy settings", LX, kit:Y(2), COLW, function() return items(true) end,
        function() return "from another profile..." end, function(v) if PM() then PM():CopyFrom(v); ns.Changed(); kit:Refresh() end end)
    kit:Dropdown(pp, "Delete", LX, kit:Y(3), COLW, function() return items(true) end,
        function() return "choose a profile..." end, function(v) if PM() then PM():Delete(v); kit:Refresh() end end)
end

local function DoBuild() if not kit.frame then Build() end end
kit:RegisterHub("FreeThreat", DoBuild, function(show) if ns.ApplyMinimapVisibility then ns.ApplyMinimapVisibility(show) end end)
function ns.Toggle()
    if not ns.GetDB() then return end
    kit:Toggle("FreeThreat", DoBuild)
    kit:Refresh()
end
