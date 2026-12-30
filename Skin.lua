-- Free Threat - the game's damage meter (Blizzard_DamageMeter) in the look of the threat meter: dark flat window
-- with the orange line on top, the title in Arial Narrow, flat bars in class colours on a faint row, no gloss.
-- Only looks change: textures, colours and fonts of the game's windows, set again after the game builds a window
-- or refreshes its rows (post-hooks). Nothing is moved, nothing of the game is replaced, its numbers are never read
-- (they are secret values). Option "skinMeter" (on by default); switching it off takes effect after a /reload.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local C = UI.C
local FLAT = "Interface\\Buttons\\WHITE8x8"

local done = setmetatable({}, { __mode = "k" })
local lines = setmetatable({}, { __mode = "k" })   -- our orange lines, kept here: no field written on the game's frames
local sized = setmetatable({}, { __mode = "k" })   -- fontstring -> size already set by us
local pending = setmetatable({}, { __mode = "k" }) -- scroll box -> a row pass is queued
local function T(x) return type(x) == "table" and x or nil end

local function On()
    local ok, p = pcall(ns.P)
    return ok and type(p) == "table" and p.skinMeter ~= false
end

-- write only what differs: the game refreshes rows often, and each write costs. A value that cannot be read or
-- compared (hidden by the game) counts as different, so it is written as before.
local flatId = setmetatable({}, { __mode = "k" })  -- texture -> what GetTexture gives once FLAT is set (a path or a file id)
local function Near(a, b) return math.abs(a - b) < 0.002 end   -- the game stores colours with less precision than Lua

local function IsFlat(tex)
    local cur = tex:GetTexture()
    return cur ~= nil and cur == flatId[tex]
end
local function IsColour(tex, r, g, b, a)
    local cr, cg, cb, ca = tex:GetVertexColor()
    return Near(cr, r) and Near(cg, g) and Near(cb, b) and Near(ca, a)
end

local function FlatBar(tex)
    local ok, same = pcall(IsFlat, tex)
    if ok and same then return false end
    if not pcall(tex.SetTexture, tex, FLAT) then return false end
    local read, id = pcall(function() return tex:GetTexture() end)
    if read and not ns.IsSecret(id) then flatId[tex] = id end
    return true
end

local function Flat(tex, r, g, b, a)
    if type(tex) ~= "table" or not tex.SetTexture then return end
    if FlatBar(tex) then pcall(tex.SetTexCoord, tex, 0, 1, 0, 1) end
    local ok, same = pcall(IsColour, tex, r, g, b, a)
    if not (ok and same) then pcall(tex.SetVertexColor, tex, r, g, b, a) end
end

local function Font(fs, size)
    if not (type(fs) == "table" and fs.SetFont and fs.GetFont) then return end
    size = size or 12
    if sized[fs] == size then return end   -- already set at this size: the game's rows are reused, not rebuilt
    if pcall(UI.SetFont, fs, size, "OUTLINE") then sized[fs] = size end
end

-- every text of a frame (not its children)
local function Texts(f, size)
    if type(f) ~= "table" or not f.GetRegions then return end
    for _, rg in ipairs({ f:GetRegions() }) do
        if rg.IsObjectType and rg:IsObjectType("FontString") then Font(rg, size) end
    end
end

-- one row (an entry of the list, or the "you" row under it)
local function SkinEntry(entry)
    if type(entry) ~= "table" then return end
    local bar = T(entry.StatusBar)
    if bar then
        local t = bar.GetStatusBarTexture and bar:GetStatusBarTexture()
        if t then FlatBar(t) end                                -- the class colour the game gives stays
        if T(bar.Background) then Flat(bar.Background, 1, 1, 1, 0.04) end
        if T(bar.BackgroundEdge) then pcall(bar.BackgroundEdge.SetAlpha, bar.BackgroundEdge, 0) end
        Texts(bar, 12)
    end
    Texts(entry, 12)
    if T(entry.Icon) and entry.Icon.SetTexCoord then pcall(entry.Icon.SetTexCoord, entry.Icon, 0.08, 0.92, 0.08, 0.92) end
end

local function SkinRows(scrollBox)
    if scrollBox and scrollBox.ForEachFrame then pcall(scrollBox.ForEachFrame, scrollBox, SkinEntry) end
end

local function SkinList(win)
    local box = type(win.GetScrollBox) == "function" and win:GetScrollBox() or nil
    if box and not done[box] then
        done[box] = true
        -- the row pass runs on a timer, out of the game's own call stack (no taint on its frames); one pass is queued at a time
        hooksecurefunc(box, "Update", function(self)
            if pending[self] then return end
            pending[self] = true
            C_Timer.After(0, function()
                pending[self] = nil
                if On() then ns.Safe("skin.rows", SkinRows, self) end
            end)
        end)
    end
    SkinRows(box)
end

local function SkinWindow(win)
    if type(win) ~= "table" or not On() then return end
    local cont = T(win.MinimizeContainer)
    -- the window: dark flat background with the orange line on top (the threat meter's)
    if cont and cont.Background then Flat(cont.Background, C.bg[1], C.bg[2], C.bg[3], 0.85) end
    if T(win.Header) then Flat(win.Header, C.bg[1], C.bg[2], C.bg[3], 0) end
    if not lines[win] then
        local line = win:CreateTexture(nil, "OVERLAY")
        line:SetHeight(2)
        line:SetColorTexture(C.accent[1], C.accent[2], C.accent[3], 1)
        local anchor = (cont and T(cont.Background)) or win
        line:SetPoint("TOPLEFT", anchor, "TOPLEFT", 0, 0)
        line:SetPoint("TOPRIGHT", anchor, "TOPRIGHT", 0, 0)
        lines[win] = line
    end
    -- title and the other texts of the header
    local dd = T(win.DamageMeterTypeDropdown)
    if dd then
        if T(dd.TypeName) then Font(dd.TypeName, 12); pcall(dd.TypeName.SetTextColor, dd.TypeName, C.text[1], C.text[2], C.text[3]) end
        if T(dd.Arrow) then pcall(dd.Arrow.SetAlpha, dd.Arrow, 0.6) end
    end
    if T(win.SessionTimer) then Font(win.SessionTimer, 11) end
    if T(win.SessionDropdown) then Texts(win.SessionDropdown, 11) end
    -- the breakdown window that opens from a row
    local src = cont and T(cont.SourceWindow)
    if src then
        if T(src.Background) then Flat(src.Background, C.bg[1], C.bg[2], C.bg[3], 0.92) end
        SkinList(src)
    end
    SkinList(win)
    if cont and T(cont.LocalPlayerEntry) then SkinEntry(cont.LocalPlayerEntry) end
    if not done[win] then
        done[win] = true
        if type(win.ShowLocalPlayerEntry) == "function" then
            hooksecurefunc(win, "ShowLocalPlayerEntry", function(self)
                C_Timer.After(0, function()
                    ns.Safe("skin.entry", function()
                        if On() and self.MinimizeContainer then SkinEntry(self.MinimizeContainer.LocalPlayerEntry) end
                    end)
                end)
            end)
        end
    end
end

function ns.SkinGameMeter()
    local M = _G.DamageMeter
    if not (M and M.ForEachSessionWindow) or not On() then return end
    local ok, err = pcall(M.ForEachSessionWindow, M, SkinWindow)
    if not ok and ns.Debug then ns.Debug("skin: " .. tostring(err)) end
end

local hookedMeter = false
local function Hook()
    local M = _G.DamageMeter
    if hookedMeter or not (M and M.SetupSessionWindow) then return end
    hookedMeter = true
    hooksecurefunc(M, "SetupSessionWindow", function()
        C_Timer.After(0, function() ns.Safe("skin.setup", ns.SkinGameMeter) end)
    end)
    ns.SkinGameMeter()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name ~= "Blizzard_DamageMeter" then return end
    Hook()
    C_Timer.After(1, function() ns.SkinGameMeter() end)
end)
