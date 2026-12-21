-- Free Threat - the meter window: one bar per player (class colour; yours outlined), the pull line in orange, a
-- warning (sound + red title) when your threat reaches the chosen share of the pull line. Refreshed on the game's
-- threat events, at most 5 times a second. Movable by its title (unless locked).

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C

local win, rows = nil, {}
local dirty, acc = false, 0
local warned = false
local test = false
local history = {}      -- [unit] = { {t, raw}, ... } for threat per second

-- pure: threat per second from samples { {t, raw}, ... } over the last `window` seconds
function ns.TPS(samples, now, window)
    if not samples or #samples < 2 then return nil end
    local first
    for _, s in ipairs(samples) do if now - s[1] <= window then first = s; break end end
    local last = samples[#samples]
    if not first or last[1] - first[1] < 0.5 then return nil end
    return math.max(0, (last[2] - first[2]) / (last[1] - first[1]))
end
-- pure: as the tank, the second highest (not the pull line) and its share of your threat
function ns.Second(list)
    for _, e in ipairs(list) do
        if not e.pull and not e.tanking then return e end
    end
end

local SAMPLE = {
    { name = "Megas Magisos", class = "WARRIOR", raw = 12400, tanking = true },
    { name = "Decard", class = "ROGUE", raw = 10300, own = true, scaled = 85 },
    { name = "Cold", class = "MAGE", raw = 8200 },
    { name = "Wolf", class = "HUNTER", raw = 3100, isPet = true },
    { name = "Healbot", class = "PRIEST", raw = 2400 },
}

local function P() return ns.P() end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Frame", nil, win)
    r.bg = r:CreateTexture(nil, "BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetColorTexture(1, 1, 1, 0.04)
    r.fill = r:CreateTexture(nil, "BORDER"); r.fill:SetPoint("TOPLEFT"); r.fill:SetPoint("BOTTOMLEFT")
    r.edge = r:CreateTexture(nil, "ARTWORK"); r.edge:SetPoint("TOPLEFT"); r.edge:SetPoint("BOTTOMLEFT"); r.edge:SetWidth(2)
    r.name = r:CreateFontString(nil, "OVERLAY"); UI.SetFont(r.name, 12, "OUTLINE"); r.name:SetPoint("LEFT", 6, 0); r.name:SetJustifyH("LEFT")
    r.value = r:CreateFontString(nil, "OVERLAY"); UI.SetFont(r.value, 12, "OUTLINE"); r.value:SetPoint("RIGHT", -6, 0); r.value:SetJustifyH("RIGHT")
    r.name:SetPoint("RIGHT", r.value, "LEFT", -6, 0); r.name:SetWordWrap(false)
    rows[i] = r
    return r
end

local function Paint(list, me, mobName)
    local p = P()
    local rh = tonumber(p.rowHeight) or 18
    local w = tonumber(p.width) or 240
    local fixed = tonumber(p.height) or 0      -- 0.4: a fixed height (the Free UI layout's square), rows that fit
    local maxRows = fixed > 0 and ns.RowsFor(fixed, rh) or (tonumber(p.rows) or 8)
    local n = math.min(#list, maxRows)
    win:SetSize(w, fixed > 0 and fixed or (24 + math.max(1, n) * (rh + 1) + 4))
    local extra = ""
    -- plain numbers only: a secret value is shown as it is, never read or compared here
    local myRaw, myScaled = me and ns.Plain(me.raw), me and ns.Plain(me.scaled)
    if me and myRaw and P().tps then
        local now = GetTime()
        local h = history[me.unit or "player"] or {}
        history[me.unit or "player"] = h
        if not h[#h] or h[#h][2] ~= myRaw then h[#h + 1] = { now, myRaw } end
        while #h > 40 do table.remove(h, 1) end
        local tps = ns.TPS(h, now, 5)
        if tps then extra = extra .. "  |cff9a9fb0" .. ns.Short(tps) .. "/s|r" end
    end
    if me and me.tanking and P().tankMode then
        local s = ns.Second(list)
        if s and s.pct then extra = extra .. "  |cffffd25a2nd " .. math.floor(s.pct + 0.5) .. "%|r" end
    end
    win.title:SetText((mobName and ("Threat  |cff9a9fb0" .. mobName .. "|r") or "Threat") .. extra)
    -- the top threat among the readable values (the list is sorted, but a secret row has no number to sort by)
    local top = 0
    for _, e in ipairs(list) do local v = ns.Plain(e.raw); if v and v > top then top = v end end
    for i = 1, n do
        local e, r = list[i], Row(i)
        r:SetSize(w - 8, rh); r:ClearAllPoints(); r:SetPoint("TOPLEFT", 4, -24 - (i - 1) * (rh + 1))
        local raw = ns.Plain(e.raw)
        -- a secret value has no share we may compute: the bar is drawn full but faint, so it does not read as a share
        local frac
        if raw then frac = top > 0 and math.min(1, raw / top) or 0 end
        local known = frac ~= nil and 1 or 0.4
        r.fill:SetWidth(math.max(1, (w - 8) * (frac or 1)))
        if e.pull then
            r.fill:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 0.35); r.edge:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
            r.name:SetText("|cffff8a3dPull aggro|r")
        else
            local c = e.class and RAID_CLASS_COLORS[e.class] or { r = 0.6, g = 0.6, b = 0.6 }
            r.fill:SetColorTexture(c.r, c.g, c.b, (e.isPet and 0.35 or 0.6) * known)
            r.edge:SetColorTexture(1, 1, 1, e.own and 0.9 or 0)
            local nm = (e.name or "?"):match("^([^%-]+)") or e.name
            r.name:SetText((e.tanking and "|cffffd25a» |r" or "") .. nm .. (e.isPet and " |cff9a9fb0(pet)|r" or ""))
        end
        if raw then
            r.value:SetText((e.pct and string.format("%d%%", math.floor(e.pct + 0.5)) or "") .. "  |cff9a9fb0" .. ns.Short(raw) .. "|r")
        else
            -- the secret value goes to the text whole (no concatenation, no formatting); an error is logged once
            local ok, err = pcall(r.value.SetText, r.value, e.raw)
            if not ok then ns.LogError("meter.secret", err) end
        end
        r:Show()
    end
    for i = n + 1, #rows do rows[i]:Hide() end
    -- warning (readable values only)
    local over = me and not me.tanking and myScaled and myScaled >= (tonumber(p.warnAt) or 90)
    if over and p.warn then
        win.title:SetTextColor(1, 0.42, 0.38)
        if not warned and p.warnSound and PlaySound and SOUNDKIT then pcall(PlaySound, SOUNDKIT.RAID_WARNING or 8959, "Master") end
        warned = true
    else
        win.title:SetTextColor(unpack(C.text))
        if not me or (myScaled or 0) < (tonumber(p.warnAt) or 90) - 10 then warned = false end
    end
end

local function ShouldShow()
    local s = P().show
    if test then return true end
    if s == "NEVER" then return false end
    if s == "GROUP" and not IsInGroup() then return false end
    return true
end

local function Update()
    if not win then return end
    if test then
        local list, me = ns.Build(ns.Copy(SAMPLE), P().pullLine)
        Paint(list, me, "Defias Thug (test)"); win:Show(); return
    end
    if not ShouldShow() then win:Hide() return end
    if not InCombatLockdown() then wipe(history) end
    local list, me, mob = ns.Collect()
    if (not list or #list == 0) and P().hideEmpty and not win.unlocked and not (Layout and Layout.unlocked) then win:Hide() return end
    Paint(list or {}, me, mob)
    win:Show()
end
ns.UpdateMeter = Update

function ns.ToggleTest() test = not test; Update(); ns.Print(test and "test rows on (/fthreat test again to stop)." or "test rows off.") end
function ns.ToggleUnlock()
    P().locked = not P().locked
    win.unlocked = not P().locked
    ns.Print(P().locked and "meter locked." or "drag the meter by its title; /fthreat unlock again to lock it.")
    Update()
end

-- pure: how many rows fit in a window of height h (title 24, 4 at the bottom)
function ns.RowsFor(h, rh) return math.max(1, math.floor((h - 28) / (rh + 1))) end

local Layout = LibStub and LibStub("LibFreeLayout-1.0", true)
local DEFAULT_POS = { point = "CENTER", x = 0, y = 0 }
local function Pos() local p = P().pos; return p and { point = p.point or "CENTER", x = p.x or 0, y = p.y or 0 } or DEFAULT_POS end
local function Place()
    local pos = Pos()
    win:ClearAllPoints()
    win:SetPoint(pos.point, UIParent, pos.point, pos.x, pos.y)
end
function ns.Move() if Layout then Layout:Toggle(ADDON); dirty = true end end

ns.Module("meter", function()
    win = CreateFrame("Frame", "FreeThreatMeter", UIParent)
    win:SetFrameStrata("MEDIUM"); win:SetClampedToScreen(true); win:SetMovable(true); win:EnableMouse(true)
    local bg = win:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(C.bg[1], C.bg[2], C.bg[3], 0.85)
    local top = win:CreateTexture(nil, "BORDER"); top:SetHeight(2); top:SetPoint("TOPLEFT"); top:SetPoint("TOPRIGHT"); top:SetColorTexture(unpack(C.accent))
    win.title = win:CreateFontString(nil, "OVERLAY"); UI.SetFont(win.title, 12); win.title:SetPoint("TOPLEFT", 6, -6); win.title:SetPoint("RIGHT", -6, 0)
    win.title:SetJustifyH("LEFT"); win.title:SetWordWrap(false)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", function(self) if not P().locked then self:StartMoving() end end)
    win:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local cx, cy = self:GetCenter()
        if Layout then
            P().pos = Layout.Normalize(cx, cy, self:GetWidth(), self:GetHeight(), UIParent:GetWidth(), UIParent:GetHeight())
        else
            local ux, uy = UIParent:GetCenter()
            P().pos = { point = "CENTER", x = math.floor(cx - ux + 0.5), y = math.floor(cy - uy + 0.5) }
        end
        Place()
    end)
    win.unlocked = not P().locked
    win:Hide()
    Place()
    if Layout then
        Layout:Register(win, { key = "FreeThreat.meter", addon = ADDON, label = "Free Threat",
            get = Pos, set = function(pos) P().pos = pos end, default = DEFAULT_POS })
        -- Free UI layout: a profile "Free UI", the meter in its place and size (FT:meter)
        if Layout.RegisterApplier then
            Layout:RegisterApplier(ADDON, function(layout)
                local e = layout and layout["FT:meter"]
                if not e then return end
                if ns.profiles then ns.profiles:Set("Free UI", ns.profiles:Current()) end
                local p = P()
                p.pos = { point = e.point, x = e.x, y = e.y }
                p.width, p.height = e.w, e.h
                p.show = "GROUP"
                Place(); dirty = true
            end)
        end
    end
    for _, e in ipairs({ "UNIT_THREAT_LIST_UPDATE", "UNIT_THREAT_SITUATION_UPDATE", "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
                         "GROUP_ROSTER_UPDATE", "UNIT_PET", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do
        ns.On(e, function() dirty = true end)
    end
    local driver = CreateFrame("Frame")
    driver:SetScript("OnUpdate", function(_, el)
        -- Hidden and nothing to repaint: leave at once, no timer work every frame.
        if not dirty and not win:IsShown() then acc = 0; return end
        acc = acc + el
        if acc < 0.2 then return end
        acc = 0
        if dirty or (win:IsShown() and InCombatLockdown()) then dirty = false; ns.Safe("meter", Update) end
    end)
    ns.OnSetting(function() Place(); win.unlocked = not P().locked; Update() end)
end)
