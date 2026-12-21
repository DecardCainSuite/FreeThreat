-- Free Threat - reading threat. Read in EllesmereUI's ForeverEssentials ThreatData (no code copied):
--   * Forever gives the threat API readable (UnitDetailedThreatSituation), but every value is still tested for
--     secrecy before any comparison - comparing a secret, even with nil, is an error;
--   * the mob shown: your target (or focus) when you can attack it, else what it is fighting (a healer on the tank);
--   * the unit holding aggro is the tank = 100 %: the game's own percent for it can be stale or capped;
--   * where you pull aggro: your threat x 100 / your scaled percent (the game already knows the melee 110 % /
--     ranged 130 % rule, so nothing is guessed).

local ADDON, ns = ...

-- secret values are tested first: comparing one with nil (or with anything) is an error in Forever
local function Readable(v) return not ns.IsSecret(v) and v ~= nil end
local function Missing(v) return not ns.IsSecret(v) and v == nil end
-- a plain number we may do maths on, or nil; a secret value is never read
local function Plain(v)
    if ns.IsSecret(v) or type(v) ~= "number" then return nil end
    return v
end
ns.Plain = Plain

local RAID, RAIDPET, PARTY, PARTYPET = {}, {}, {}, {}
local OWNER = { pet = "player" }
for i = 1, 40 do RAID[i], RAIDPET[i] = "raid" .. i, "raidpet" .. i; OWNER["raidpet" .. i] = "raid" .. i end
for i = 1, 4 do PARTY[i], PARTYPET[i] = "party" .. i, "partypet" .. i; OWNER["partypet" .. i] = "party" .. i end

local TARGET_OF = { target = "targettarget", focus = "focustarget" }
function ns.Mob(unit)
    if UnitExists(unit) and UnitCanAttack("player", unit) then return unit end
    local t = TARGET_OF[unit]
    if t and UnitExists(t) and UnitCanAttack("player", t) then return t end
end

function ns.ClassOf(unit)
    local _, file = UnitClass(OWNER[unit] or unit)
    if Readable(file) then return file end
end

-- pure: entries -> sorted list with the pull line added; returns list, my entry
-- entry: { unit, name, raw, scaled, tanking, isPet, own, secret }
-- A secret raw/scaled value (the game hides it) keeps its row: it is never read here, so its percent and its
-- pull line are left out, and the row sorts after the readable ones, in the game's order.
function ns.Build(entries, withPull)
    local list, me, tankRaw = {}, nil, nil
    for i, e in ipairs(entries) do
        e.order = i
        if e.tanking then e.pct = 100; tankRaw = Plain(e.raw) end
        list[#list + 1] = e
        if e.own then me = e end
    end
    for _, e in ipairs(list) do
        if not e.tanking then
            local raw = Plain(e.raw)
            e.pct = (raw and tankRaw and tankRaw > 0) and (raw * 100 / tankRaw) or nil
        end
    end
    if withPull and me and not me.tanking then
        local raw, scaled = Plain(me.raw), Plain(me.scaled)
        if raw and scaled and scaled > 0 then
            local pull = raw * 100 / scaled
            list[#list + 1] = { pull = true, name = "Pull aggro", raw = pull, pct = (tankRaw and tankRaw > 0) and pull * 100 / tankRaw or nil, order = math.huge }
        end
    end
    local function key(e) return Plain(e.raw) or -1 end
    table.sort(list, function(a, b) local ka, kb = key(a), key(b); if ka ~= kb then return ka > kb end return a.order < b.order end)
    return list, me
end

local function Add(out, unit, mob, isPet, own)
    if not UnitExists(unit) then return end
    local tanking, _, scaled, _, raw = UnitDetailedThreatSituation(unit, mob)
    -- no threat entry at all, or a tank flag we cannot read: nothing to show
    if Missing(raw) or Missing(scaled) or not Readable(tanking) then return end
    local secret = ns.IsSecret(raw) or ns.IsSecret(scaled)
    if not secret and raw <= 0 then return end
    local name = UnitName(unit)
    if not Readable(name) then name = "?" end
    out[#out + 1] = { unit = unit, name = name, raw = raw, scaled = scaled, tanking = tanking and true or false, isPet = isPet,
                      own = own or (not isPet and not ns.IsSecret(UnitIsUnit(unit, "player")) and UnitIsUnit(unit, "player")) or false,
                      class = ns.ClassOf(unit), secret = secret }
end

-- the group's threat on the tracked mob: list (sorted, pull line included), me, mob name
function ns.Collect()
    local P = ns.P()
    local mob = ns.Mob(P.track or "target")
    if not mob or not UnitDetailedThreatSituation then return nil end
    local out = {}
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            Add(out, RAID[i], mob, false)
            if P.pets then Add(out, RAIDPET[i], mob, true) end
        end
    else
        Add(out, "player", mob, false, true)
        if P.pets then Add(out, "pet", mob, true) end
        for i = 1, GetNumSubgroupMembers() do
            Add(out, PARTY[i], mob, false)
            if P.pets then Add(out, PARTYPET[i], mob, true) end
        end
    end
    local list, me = ns.Build(out, P.pullLine)
    local mobName = UnitName(mob)
    return list, me, Readable(mobName) and mobName or "?"
end

-- pure: short number (12 400 -> 12.4k)
function ns.Short(n)
    n = n or 0
    if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
    if n >= 1e4 then return string.format("%.1fk", n / 1e3) end
    return tostring(math.floor(n + 0.5))
end
