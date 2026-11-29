-- PaTiHeal: the "Mana" button in the header (owner 2026-10-14). One click sends one line to your group ("Low on mana
-- (23%)"); below a threshold you choose, the button lights up as a reminder. It never sends by itself
-- (AGENTS.md §8: one click = one action). A plain button (no secure template): SendChatMessage runs in its click, a
-- hardware event, like PaTiSocial. Named PaTiHealManaButton so a macro "/click PaTiHealManaButton" can bind it to a key.
local _, ns = ...
local UI, L, Logic = ns.UI, ns.UI.L, ns.Logic

local ManaCall = {}
ns.ManaCall = ManaCall

local TEST_MANA = 25 -- test mode: low enough to show the lit button
local OOM_EMOTE = "OOM" -- WoW emote token of /oom ("out of mana", a voice emote)
local BUBBLE_ICON = "Interface\\GossipFrame\\GossipGossipIcon" -- WoW's speech bubble (the NPC chat icon)
local app, button, lastSent

local function isSecret(value) return issecretvalue ~= nil and issecretvalue(value) == true end
local function flag(value) return not isSecret(value) and (value == true or value == 1) end

-- Your mana in percent, nil when unreadable or you have no mana. Power type 0 = mana (also read in druid forms).
local function manaPercent()
    if app.testMode() then return TEST_MANA end
    return Logic.ManaPercent(UnitPower("player", 0), UnitPowerMax("player", 0), isSecret)
end

local function hasMana()
    if app.testMode() then return true end
    local maximum = UnitPowerMax("player", 0)
    return isSecret(maximum) or (type(maximum) == "number" and maximum > 0) -- unreadable: keep the button
end

-- The group may speak other languages (owner 2026-10-17): English by default, the interface language on request.
local function message(percent)
    local db = app.db()
    local texts = db and db.manaLanguage == "ui" and L or ns.Locales.enUS
    if percent then return texts.MANA_CALL_TEXT:format(percent) end
    return texts.MANA_CALL_TEXT_LOW
end

-- Exactly one chat line per click; nothing alone, nothing twice within the cooldown, test mode only prints.
local function send()
    local db = app.db()
    if not db then return end
    local text = message(manaPercent())
    if app.testMode() then app.say("MANA_CALL_TEST", text .. " + /oom"); return end
    local channel = Logic.ManaChannel({ inGroup = IsInGroup ~= nil and flag(IsInGroup()),
        inRaid = IsInRaid ~= nil and flag(IsInRaid()) })
    if not channel then app.say("MANA_CALL_NO_GROUP"); return end
    if not Logic.ManaCallReady(GetTime(), lastSent) then return end
    if not SendChatMessage then return end
    local ok, err = pcall(SendChatMessage, text, channel)
    if not ok then app.say("MANA_CALL_FAILED", tostring(err)); return end
    lastSent = GetTime()
    -- The same click also plays the voice emote /oom (owner 2026-10-17): everyone reads it in their own language
    -- and hears it. Part of this one call for help, never on its own; an unknown token does nothing (pcall).
    if DoEmote then pcall(DoEmote, OOM_EMOTE) end
end

-- callbacks = { db = function() return PaTiHealDB end, testMode = function() return testMode end, say, window }
function ManaCall.Init(callbacks)
    app = callbacks
    -- Top left inside the window, first in the toolbar row (owner 2026-11-23: not in the header any more): a speech
    -- bubble icon and the word "Mana", as tall as the potion buttons.
    button = UI.StyleButton(CreateFrame("Button", "PaTiHealManaButton", app.window, "BackdropTemplate"))
    button:SetHeight(app.toolbar.height)
    button:SetPoint("TOPLEFT", app.window, "TOPLEFT", app.toolbar.left, -app.toolbar.top)
    local iconSize, inset = app.toolbar.height - 8, 4
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(iconSize, iconSize)
    button.icon:SetTexture(BUBBLE_ICON)
    button.LayoutLabel = function(self, dx, dy) -- icon left, word right of it (moves 1 px while pressed)
        self.icon:ClearAllPoints()
        self.icon:SetPoint("LEFT", inset + dx, dy)
        self.label:ClearAllPoints()
        self.label:SetPoint("LEFT", self.icon, "RIGHT", UI.Spacing.SM, 0)
    end
    button:LayoutLabel(0, 0)
    button.label.patiAfterText = function(label) -- width follows the word in every language
        button:SetWidth(inset + iconSize + UI.Spacing.SM + math.ceil(UI.TextWidth(label)) + UI.Spacing.MD)
    end
    UI.BindText(button.label, "MANA_BUTTON")
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick", send)
    -- Lit state: a warning tint over the button background, below icon and word.
    button.low = button:CreateTexture(nil, "BORDER")
    button.low:SetPoint("TOPLEFT", UI.Sizes.Border, -UI.Sizes.Border)
    button.low:SetPoint("BOTTOMRIGHT", -UI.Sizes.Border, UI.Sizes.Border)
    UI.Paint(button.low, "SetColorTexture", "Warning", 0.35)
    button.low:Hide()
    UI.SetTooltip(button, function()
        local lines, percent = { L.MANA_BUTTON_TIP }, manaPercent()
        if percent then lines[#lines + 1] = L.MANA_BUTTON_NOW:format(percent) end
        lines[#lines + 1] = L.MANA_BUTTON_MACRO
        return lines
    end)
    button:Hide()
end

-- Whether you have mana at all (the potion buttons follow the Mana button).
function ManaCall.HasMana()
    return app ~= nil and hasMana()
end

-- The Mana button while it is shown (the potion buttons follow right of it), else nil.
function ManaCall.Button()
    return button and button:IsShown() and button or nil
end

-- Shows/hides the button and lights it below the threshold. Cheap: called on your own power changes and refresh.
function ManaCall.Update()
    local db = app and app.db()
    if not button or not db then return end
    local shown = db.showManaButton and hasMana() and not db.collapsed
    button:SetShown(shown)
    button.low:SetShown(shown and Logic.ManaLow(manaPercent(), db.manaWarn))
end

-- /ph debug
function ManaCall.Describe()
    return ("mana call: button %s · percent %s · warn below %s · last sent %s"):format(
        tostring(button and button:IsShown()), tostring(app and manaPercent()),
        tostring(app and app.db() and app.db().manaWarn), tostring(lastSent))
end
