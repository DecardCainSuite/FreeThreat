-- Free Threat - Details! windows in the look of the threat meter (and of the game's damage meter, Skin.lua):
-- dark flat background, the orange line on top, flat bars in class colours on a faint row, Arial Narrow with an
-- outline. Done through Details!' own settings (skin, bar and text settings of each window), so Details! keeps them in
-- its profile; nothing of Details! is copied or replaced. Option "skinDetails" (on by default), applied at login,
-- when Details! makes its windows and when the option is switched on. Switched off: Details! keeps what it has, choose
-- another skin in Details!' options.

local ADDON, ns = ...
local FLAT = "Interface\\Buttons\\WHITE8x8"
local lines = setmetatable({}, { __mode = "k" })   -- our orange lines (no field written on Details!' frames)

local function On()
    local ok, p = pcall(ns.P)
    return ok and type(p) == "table" and p.skinDetails ~= false
end

-- a flat bar texture for every addon that reads LibSharedMedia (Details! does)
local function FlatName()
    local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
    if not LSM then return nil end
    pcall(LSM.Register, LSM, "statusbar", "Free Flat", FLAT)
    return "Free Flat"
end

local function SkinInstance(inst)
    if type(inst) ~= "table" or not inst.baseframe then return end
    local flat = FlatName()
    -- a dark, borderless base skin first (only when another one is set: changing skin rebuilds the window)
    if inst.skin ~= "Minimalistic" and inst.ChangeSkin then pcall(inst.ChangeSkin, inst, "Minimalistic") end
    if inst.SetBarSettings then
        -- height, texture, class colours, fixed colour, background texture, background in class colour,
        -- background colour, alpha, icon file, bar start, spacing, custom texture
        pcall(inst.SetBarSettings, inst, 18, flat, true, nil, flat, false, { 1, 1, 1, 0.04 }, 1, nil, nil, 1, nil)
    end
    if inst.SetBarTextSettings then
        -- size, font, fixed colour, left text in class colour, right text in class colour, left outline, right outline
        pcall(inst.SetBarTextSettings, inst, 12, "Arial Narrow", nil, false, false, true, true)
    end
    if inst.SetBackgroundColor then pcall(inst.SetBackgroundColor, inst, 0.070, 0.074, 0.085) end
    if inst.SetBackgroundAlpha then pcall(inst.SetBackgroundAlpha, inst, 0.85) end
    -- the orange line on top of the title bar (Details!' title sits above its window, about 20 px)
    local f = inst.baseframe
    local line = lines[f]
    if not line then
        line = f:CreateTexture(nil, "OVERLAY", nil, 7)
        line:SetTexture(FLAT); line:SetVertexColor(1, 0.54, 0.24, 1); line:SetHeight(2)
        line:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 20); line:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 0, 20)
        lines[f] = line
    end
    line:Show()
end

function ns.SkinDetails()
    if not On() then for _, l in pairs(lines) do l:Hide() end return end
    local D = _G.Details
    if not (D and D.GetInstance) then return end
    for i = 1, 10 do
        local inst = D:GetInstance(i)
        if inst and inst.baseframe and (inst.ativa or (inst.IsEnabled and inst:IsEnabled())) then
            local ok, err = pcall(SkinInstance, inst)
            if not ok and ns.LogError then ns.LogError("details skin", err) end
        end
    end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name ~= "Details" then return end
    -- Details! makes its windows a little after it loads
    C_Timer.After(4, ns.SkinDetails)
    C_Timer.After(10, ns.SkinDetails)
end)
