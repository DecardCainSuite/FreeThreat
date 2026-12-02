local pass, fail = 0, 0
FIRE("ADDON_LOADED", "FreeThreat"); FIRE("PLAYER_LOGIN")
local function eq(n, a, b) if a == b then pass = pass + 1 else fail = fail + 1; print("FAIL " .. n .. ": " .. tostring(a) .. " ~= " .. tostring(b)) end end
local L = LibStub("LibFreeLayout-1.0")
-- 1365 x 768 screen (16:9 pixel perfect)
local p = L.Normalize(1250, 650, 200, 200, 1365, 768)   -- top right corner area
eq("tr point", p.point, "TOPRIGHT"); eq("tr x", p.x, -15); eq("tr y", p.y, -18)
p = L.Normalize(682.5, 100, 300, 40, 1365, 768)
eq("bottom point", p.point, "BOTTOM"); eq("bottom x", p.x, 0); eq("bottom y", p.y, 80)
p = L.Normalize(700, 400, 100, 100, 1365, 768)
eq("centre", p.point, "CENTER"); eq("centre x", p.x, 18); eq("centre y", p.y, 16)
p = L.Normalize(100, 400, 100, 100, 1365, 768)
eq("left", p.point, "LEFT"); eq("left x", p.x, 50)
-- 32:9 (2731 wide) keeping the UI in a 16:9 zone
local z = L.ToZone({ point = "TOPRIGHT", x = -15, y = -18 }, 2731, 1365)
eq("zone right", z.x, -698); eq("zone y", z.y, -18)
eq("zone left", L.ToZone({ point = "LEFT", x = 50, y = 0 }, 2731, 1365).x, 733)
eq("zone centre", L.ToZone({ point = "BOTTOM", x = 10, y = 80 }, 2731, 1365).x, 10)
eq("zone narrower screen", L.ToZone({ point = "LEFT", x = 50, y = 0 }, 1229, 1365).x, 50)
eq("snap", L.Snap(13, 8), 16); eq("snap free", L.Snap(13.4, 8, true), 13)
-- registry with FreeThreat
eq("registered", L.entries["FreeThreat.meter"] ~= nil, true)
local ex = L:Export()
eq("export", ex["FreeThreat.meter"].point, "CENTER")
L:Import({ ["FreeThreat.meter"] = { point = "TOPLEFT", x = 20, y = -30 } })
eq("import sets profile", NS.P().pos.point, "TOPLEFT")
eq("unlock", L:Unlock("FreeThreat"), true); eq("unlocked", L.unlocked, "FreeThreat"); L:Lock(); eq("locked", L.unlocked, false)
io.write(string.format("layout: %d passed, %d failed\n", pass, fail))
