-- Free Threat: a made-up group on a mob, read by the addon's own code through the game's threat calls; then the options.

SlashCmdList, UISpecialFrames = SlashCmdList or {}, UISpecialFrames or {}
local G = {}          -- unit -> { name, class, threat, percent of the pull line, tanking }
GROUP, COMBAT = false, false
function IsInGroup() return GROUP end
function GetNumSubgroupMembers() return GROUP and 4 or 0 end
function GetNumGroupMembers() return GROUP and 5 or 0 end
function UnitExists(u) return G[u] ~= nil or u == "target" and GROUP end
function UnitCanAttack(_, u) return u == "target" end
function UnitName(u) return u == "target" and "Fel Steed" or G[u] and G[u][1] or "Decard" end
function UnitClass(u) local g = G[u]; return g and g[2] or "Hunter", g and g[2] or "HUNTER" end
function UnitIsUnit(a, b) return a == b end
function UnitDetailedThreatSituation(u) local g = G[u]; return g[5] or false, g[5] and 3 or 0, g[4], g[4], g[3] end

-- the player's threat grows from `from` to `to` in five seconds: the title shows threat per second
local function Fight(me, from, to, others)
    G = others; G.player = me
    GROUP, COMBAT = true, true
    for i = 0, 10 do
        me[3] = from + (to - from) * i / 10
        me[4] = math.floor(me[3] / others.pull * 100 + 0.5)
        Fire("UNIT_THREAT_LIST_UPDATE", "target"); Advance(0.5)
    end
    return FreeThreatMeter
end
local function Page(p) if not FreeThreatOptions or not FreeThreatOptions:IsShown() then ns.Toggle() end; Press(FreeThreatOptions, p); Advance(0.5); return FreeThreatOptions end

SCENES = {
    { "meter", function()
        return Fight({ "Decard", "HUNTER", 0, 0 }, 4700, 6240, { pull = 12100 * 1.3,
            pet = { "Ashpaw", "HUNTER", 2150, 18 }, party1 = { "Brannok", "WARRIOR", 12100, 100, true }, party2 = { "Velisse", "MAGE", 8450, 54 },
            party3 = { "Tarvek", "ROGUE", 7380, 55 }, party4 = { "Elowen", "PRIEST", 3920, 25 } })
    end },
    { "warning", function()
        Fire("PLAYER_REGEN_ENABLED")
        return Fight({ "Decard", "HUNTER", 0, 0 }, 11200, 14750, { pull = 12100 * 1.3,
            pet = { "Ashpaw", "HUNTER", 2150, 14 }, party1 = { "Brannok", "WARRIOR", 12100, 100, true }, party2 = { "Velisse", "MAGE", 8450, 54 },
            party3 = { "Tarvek", "ROGUE", 7380, 55 }, party4 = { "Elowen", "PRIEST", 3920, 25 } })
    end },
    { "tank", function()
        local me = { "Brannok", "WARRIOR", 0, 100, true }
        return Fight(me, 9800, 12100, { pull = 12100,
            party1 = { "Decard", "HUNTER", 10300, 65 }, party2 = { "Velisse", "MAGE", 8450, 54 },
            party3 = { "Tarvek", "ROGUE", 7380, 55 }, party4 = { "Elowen", "PRIEST", 3920, 25 } })
    end },
    { "options", function() GROUP, COMBAT = false, false; return Page("What to show") end },
    { "window", function() return Page("Window") end },
}
