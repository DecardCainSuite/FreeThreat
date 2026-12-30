local ns = NS
local pass, fail = 0, 0
local function eq(n, g, w) if g == w then pass = pass + 1 else fail = fail + 1; io.write("FAIL " .. n .. "\n   got:  " .. tostring(g) .. "\n   want: " .. tostring(w) .. "\n") end end
UnitExists = function(u) return u == "target" or u == "player" or u == "party1" end
UnitCanAttack = function(_, u) return u == "target" end
THREAT = { player = { false, 2, 80, 70, 8000 }, party1 = { true, 3, 100, 255, 10000 } }
UnitDetailedThreatSituation = function(u) local t = THREAT[u]; if t then return unpack(t) end end
UnitName = function(u) return ({ player = "Decard", party1 = "Megas Magisos", target = "Defias Thug" })[u] end
UnitClass = function(u) return "x", u == "party1" and "WARRIOR" or "ROGUE" end
UnitIsUnit = function(a, b) return a == b end
IsInRaid = function() return false end
GetNumSubgroupMembers = function() return 1 end
IsInGroup = function() return true end

FIRE("ADDON_LOADED", "FreeThreat"); FIRE("PLAYER_LOGIN")
eq("no init error", #(FreeThreatDB.errors or {}), 0)
for _, e in ipairs(FreeThreatDB.errors or {}) do io.write("  init error: " .. e.where .. ": " .. e.msg .. "\n") end
local list, me, mob = ns.Collect()
eq("mob", mob, "Defias Thug")
eq("rows with pull", #list, 3)
eq("tank first", list[1].name, "Megas Magisos"); eq("tank 100", list[1].pct, 100)
eq("pull line second", list[2].pull, true); eq("pull raw", list[2].raw, 10000)
eq("me", me and me.name, "Decard"); eq("my pct", list[3].pct, 80)
-- healer: friendly target -> its target
UnitCanAttack = function(_, u) return u == "targettarget" end
UnitExists = function(u) return u == "target" or u == "targettarget" or u == "player" end
eq("mob through target", ns.Mob("target"), "targettarget")
-- secret threat value: the row stays (value unread, sorted last), no percent, no pull line
UnitCanAttack = function(_, u) return u == "target" end
UnitExists = function(u) return u == "target" or u == "player" or u == "party1" end
THREAT.player = { false, 2, SECRET, 70, 8000 }
local l2 = ns.Collect()
eq("secret row kept", #l2, 2)
eq("readable row first", l2[1].name, "Megas Magisos")
eq("secret row last", l2[2].name, "Decard"); eq("secret flagged", l2[2].secret, true)
eq("percent from the readable raw value", l2[2].pct, 80)
-- the meter paints it without any maths on the secret value
ns.UpdateMeter()
eq("secret paint: no error", #(FreeThreatDB.errors or {}), 0)
-- raw itself secret: no percent, no pull line, the row still shows
THREAT.player = { false, 2, 80, 70, SECRET }
local l3 = ns.Collect()
eq("secret raw kept", #l3, 2)
eq("secret raw: no percent", l3[2].pct, nil)
eq("secret raw: pull line left out", #l3, 2)
ns.UpdateMeter()
eq("secret raw paint: no error", #(FreeThreatDB.errors or {}), 0)
THREAT.player = { false, 2, 80, 70, 8000 }
eq("short", ns.Short(12400), "12.4k")
ns.ToggleTest()
eq("test shows", FreeThreatMeter._shown, true)
eq("no runtime error", #(FreeThreatDB.errors or {}), 0)
for _, e in ipairs(FreeThreatDB.errors or {}) do io.write("  error: " .. e.where .. ": " .. e.msg .. "\n") end
io.write(string.format("%d passed, %d failed\n", pass, fail))
pass, fail = 0, 0
eq("tps", ns.TPS({ { 0, 0 }, { 2, 1000 }, { 4, 2000 } }, 4, 5), 500)
eq("tps too short", ns.TPS({ { 0, 0 } }, 1, 5), nil)
local s = ns.Second({ { name = "Me", tanking = true, raw = 100 }, { pull = true, raw = 90 }, { name = "B", raw = 80, pct = 80 } })
eq("second", s and s.name, "B")
io.write(string.format("0.2: %d passed, %d failed\n", pass, fail))

-- 0.4: Free UI layout
pass, fail = 0, 0
eq("rows in 231", ns.RowsFor(231, 18), 10)
eq("rows in 210", ns.RowsFor(210, 18), 9)
local LFL = LibStub("LibFreeLayout-1.0")
local done, failed = LFL:ApplyLayout({ ["FT:meter"] = { point = "BOTTOMRIGHT", x = -4, y = 4, w = 178, h = 231 } })
eq("applier ran", done[1], "FreeThreat")
eq("profile", ns.profiles and ns.profiles:Current() or "Free UI", "Free UI")
eq("pos", ns.P().pos.point .. ns.P().pos.x, "BOTTOMRIGHT-4")
eq("size", ns.P().width .. "x" .. ns.P().height, "178x231")
io.write(string.format("0.4: %d passed, %d failed\n", pass, fail))

-- 0.3: the game's damage meter in the meter's look
do
    local ok0, bad0 = pass, fail
    local set = {}
    local function tex(name) return { SetTexture = function(_, t) set[name] = t end, SetTexCoord = function() end,
        SetVertexColor = function() end, SetAlpha = function() end } end
    local entry = { StatusBar = { GetStatusBarTexture = function() return tex("bar") end, Background = tex("rowbg"),
        BackgroundEdge = tex("edge"), GetRegions = function() return end }, GetRegions = function() return end }
    local box = { ForEachFrame = function(_, f) f(entry) end, Update = function() end }
    local win = CreateFrame("Frame")
    win.MinimizeContainer = { Background = tex("bg") }
    win.Header = tex("header")
    win.GetScrollBox = function() return box end
    DamageMeter = { ForEachSessionWindow = function(_, f) f(win) end, SetupSessionWindow = function() end }
    ns.Debug = function(m) io.write(m, "\n") end
    ns.SkinGameMeter()
    eq("skin: window background flat", set.bg, "Interface\\Buttons\\WHITE8x8")
    eq("skin: bar flat", set.bar, "Interface\\Buttons\\WHITE8x8")
    eq("skin: no field written on the game's window", rawget(win, "freeLine"), nil)
    -- a second pass writes nothing when nothing changed, and writes again when the game changed something.
    -- like the client: GetTexture gives a file id, colours come back rounded
    local n, id, col = { tex = 0, col = 0 }, nil, { 1, 1, 1, 1 }
    local bg = { SetTexture = function() n.tex = n.tex + 1; id = 130871 end, GetTexture = function() return id end, SetTexCoord = function() end,
        SetVertexColor = function(_, r, g, b, a) n.col = n.col + 1; col = { r + 1e-7, g, b, a - 1e-7 } end,
        GetVertexColor = function() return unpack(col) end }
    entry.StatusBar.Background = bg
    ns.SkinGameMeter(); eq("skin: first pass writes", n.tex .. "/" .. n.col, "1/1")
    ns.SkinGameMeter(); eq("skin: second pass writes nothing", n.tex .. "/" .. n.col, "1/1")
    col = { 1, 0, 0, 1 }; id = 5
    ns.SkinGameMeter(); eq("skin: written again after the game's change", n.tex .. "/" .. n.col, "2/2")
    bg.GetVertexColor = function() error("secret") end
    ns.SkinGameMeter(); eq("skin: unreadable colour is written", n.col, 3)
    io.write(string.format("0.3 skin: %d passed, %d failed\n", pass - ok0, fail - bad0))
end
