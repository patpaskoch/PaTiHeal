-- PaTiHeal: settings modal (built on first open, when the DB exists). Moved out of PaTiHeal.lua (FOLLOW_UPS F13).
-- PaTiHeal.lua hands over what the modal needs via Settings.Init; nothing here runs before the first open.
local _, ns = ...
local UI, L, Logic, Spells, HoTs = ns.UI, ns.UI.L, ns.Logic, ns.Spells, ns.HoTs

local Settings = {}
ns.Settings = Settings

local DB, window, applyBindings, refresh, knownSpells, say, hotsChanged, applyScale, manaChanged
local spellName, spellIcon = Spells.Name, Spells.Icon

-- app = { db = function() return PaTiHealDB end, window, applyBindings, refresh, knownSpells, say, hotsChanged,
--   applyScale, manaChanged }
local app
function Settings.Init(callbacks) app = callbacks end

local modal

local EDIT_WIDTH, ICON = 128, 18

-- One binding row: [icon][spell name or ID ……][▾][rank ▾] — PaTiShared's spell field (owner 2026-10-07:
-- type, drag from the spellbook or pick, as in PaTiRota and PaTiAuras). The rank is active only for several ranks.
local function bindingControls(getKey, onChanged)
    local holder = CreateFrame("Frame", nil, modal)
    local changed = function()
        if InCombatLockdown() then say("APPLY_AFTER_COMBAT") end
        applyBindings()
        onChanged()
    end
    local icon = holder:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON, ICON)
    icon:SetPoint("LEFT")
    local field = UI.CreateSpellField(holder, {
        width = EDIT_WIDTH,
        get = function() return DB.bindings[getKey()] or 0 end,
        set = function(id)
            DB.bindings[getKey()] = id ~= 0 and id or nil
            icon:SetTexture(id ~= 0 and spellIcon(id) or nil)
            changed()
        end,
        choices = function() return knownSpells() end,
        name = spellName,
        icon = spellIcon,
        resolve = Spells.Resolve,
        fromCursor = Spells.FromCursor,
        notFound = function(text) say("SPELL_NOT_FOUND", text) end,
        ranks = Spells.Ranks,
        getRank = function() return DB.bindingRanks[getKey()] or 0 end,
        setRank = function(value)
            if (DB.bindingRanks[getKey()] or 0) == value then return end
            DB.bindingRanks[getKey()] = value ~= 0 and value or nil
            changed()
        end,
    })
    field:SetPoint("LEFT", icon, "RIGHT", UI.Spacing.SM, 0)
    holder:SetSize(ICON + UI.Spacing.SM + field:GetWidth(), UI.Sizes.ButtonHeight)
    function holder:Refresh()
        field.edit:ClearFocus()
        local id = DB.bindings[getKey()]
        icon:SetTexture(id and spellIcon(id) or nil)
        field:Refresh()
    end
    holder:SetScript("OnShow", function(self) self:Refresh() end)
    return holder
end

-- Pick a mouse button, then a modifier. One editor shows the selected combination.
-- The modifier menu also shows its current spell, so no empty binding rows are needed.
local function addBindingEditor()
    local selectedButton, selectedModifier = "LEFT", Logic.MODIFIERS[1]
    local editor, modifierDropdown
    local function getKey() return selectedModifier.prefix .. selectedButton end
    local function refreshEditor()
        if editor then editor:Refresh() end
        if modifierDropdown then modifierDropdown:Refresh() end
    end
    modal:AddRow("BIND_MOUSE_BUTTON", UI.CreateDropdown(modal, 244, {
        items = function()
            local items = {}
            for _, button in ipairs(Logic.MOUSE_BUTTONS) do
                items[#items + 1] = { value = button, text = button }
            end
            return items
        end,
        get = function() return selectedButton end,
        set = function(button)
            selectedButton = button
            refreshEditor()
        end,
    }))
    modifierDropdown = UI.CreateDropdown(modal, 244, {
        items = function()
            local items = {}
            for _, modifier in ipairs(Logic.MODIFIERS) do
                local id = DB.bindings[modifier.prefix .. selectedButton]
                local name = id and spellName(id)
                local text = L["BIND_MOD_" .. modifier.key]
                if name then text = text .. " — " .. name end
                local label = text
                items[#items + 1] = { value = modifier, text = function() return label end }
            end
            return items
        end,
        get = function() return selectedModifier end,
        set = function(modifier)
            selectedModifier = modifier
            refreshEditor()
        end,
    })
    modal:AddRow("BIND_MODIFIER", modifierDropdown)
    editor = bindingControls(getKey, function() modifierDropdown:Refresh() end)
    modal:AddRow("BIND_SPELL_RANK", editor)
    modal:AddNote("BIND_EDITOR_TITLE", nil, "BIND_EDITOR_HELP", 3)
end

local function buildSettings()
    modal = UI.CreateModal("PaTiHealSettings", function() return "PaTiHeal " .. L.SETTINGS end, 440)
    modal:AddSection("CLICK_CASTING")
    addBindingEditor()
    -- Click dispel is an ordinary binding: the dispel spells are in the spell list, no combination is preset.
    modal:AddNote("CLICK_DISPEL_TITLE", nil, "CLICK_DISPEL_TEXT", 2)

    -- HoTs & shields of your class profile (names from the client; unknown IDs are simply not listed).
    modal:AddSection("HOTS_SHIELDS")
    local profile, boxes = HoTs.Profile(false), {}
    for _, def in ipairs(profile and profile.auras or {}) do
        local name = Spells.Name(def.spellID)
        if name then
            boxes[#boxes + 1] = UI.CreateCheckbox(modal, function() return name end, {
                get = function() return DB.hots[def.key] ~= false end,
                set = function(value) DB.hots[def.key] = value; hotsChanged() end,
            })
        end
    end
    if #boxes == 0 then modal:AddLabel("NO_HEAL_PROFILE") end
    for index = 1, #boxes, 2 do modal:AddControls(boxes[index], boxes[index + 1]) end
    local function hotBox(label, key)
        return UI.CreateCheckbox(modal, label, {
            get = function() return DB[key] end,
            set = function(value) DB[key] = value; hotsChanged() end,
        })
    end
    modal:AddControls(hotBox("SHOW_HOT_TIMERS", "showHotTimers"), hotBox("SHOW_HOT_CHARGES", "showHotCharges"))
    local positions = {}
    for _, position in ipairs(HoTs.POSITIONS) do positions[#positions + 1] = { value = position, text = "HOT_POSITION_" .. position } end
    modal:AddRow("HOT_POSITION", UI.CreateDropdown(modal, 200, {
        items = function() return positions end,
        get = function() return DB.hotPosition end,
        set = function(position) DB.hotPosition = position; hotsChanged() end,
    }))

    -- Mana call (owner 2026-10-14): show the header button, and when it lights up.
    modal:AddSection("MANA_CALL")
    local steps = {}
    for _, step in ipairs(Logic.MANA_WARN_STEPS) do
        steps[#steps + 1] = { value = step, text = step == 0 and "MANA_WARN_OFF"
            or function() return L.MANA_WARN_BELOW:format(step) end }
    end
    modal:AddControls(UI.CreateCheckbox(modal, "SHOW_MANA_BUTTON", {
        get = function() return DB.showManaButton end,
        set = function(show) DB.showManaButton = show; manaChanged() end,
    }))
    modal:AddControls(UI.CreateCheckbox(modal, "SHOW_POTIONS", {
        get = function() return DB.showPotions end,
        set = function(show) DB.showPotions = show; manaChanged() end,
    }))
    modal:AddControls(UI.CreateCheckbox(modal, "SHOW_HEAL_POTIONS", {
        get = function() return DB.showHealPotions end,
        set = function(show) DB.showHealPotions = show; manaChanged() end,
    }))
    modal:AddControls(UI.CreateCheckbox(modal, "SHOW_REJUV_POTIONS", {
        get = function() return DB.showRejuvPotions end,
        set = function(show) DB.showRejuvPotions = show; manaChanged() end,
    }))
    modal:AddRow("MANA_WARN", UI.CreateDropdown(modal, 200, {
        items = function() return steps end,
        get = function() return DB.manaWarn end,
        set = function(step) DB.manaWarn = step; manaChanged() end,
    }))
    modal:AddRow("MANA_LANGUAGE", UI.CreateDropdown(modal, 200, {
        items = function() return { { value = "en", text = "MANA_LANGUAGE_EN" }, { value = "ui", text = "MANA_LANGUAGE_UI" } } end,
        get = function() return DB.manaLanguage end,
        set = function(language) DB.manaLanguage = language end,
    }))
    modal:AddNote("MANA_CALL_NOTE_TITLE", nil, "MANA_CALL_NOTE", 2)

    modal:AddSection("GENERAL")
    modal:AddRow("LANGUAGE", UI.CreateLanguageDropdown(modal, DB, 200))
    local scales = {}
    for _, scale in ipairs(Logic.SCALES) do
        scales[#scales + 1] = { value = scale, text = function() return ("%d %%"):format(scale * 100 + 0.5) end }
    end
    modal:AddRow("SCALE", UI.CreateDropdown(modal, 200, {
        items = function() return scales end,
        get = function() return DB.scale end,
        set = function(scale)
            DB.scale = scale
            if InCombatLockdown() then say("SCALE_AFTER_COMBAT") end
            applyScale()
        end,
    }))
    modal:AddControls(UI.CreateCheckbox(modal, "LOCK_WINDOW", {
        get = function() return window:IsLocked() end,
        set = function(locked) window:SetLocked(locked) end,
    }), UI.CreateCheckbox(modal, "SHOW_DISPELS", {
        get = function() return DB.showDispels end,
        set = function(show) DB.showDispels = show; applyBindings(); refresh() end, -- also the click area
    }))
    UI.AddWindowSettings(modal, window) -- panel opacity + snapping (PaTiShared)
    modal:Finish(function()
        Logic.RestoreDefaults(DB)
        window:ApplyTheme() -- Restore Defaults: theme back to default
        window:ApplyOpacity()
        UI.SetLanguage(DB.language)
        window:SetLocked(DB.locked)
        applyScale()
        applyBindings()
        hotsChanged()
        manaChanged()
    end)
end

function Settings.Open()
    DB = app.db()
    if not DB then return end
    window, applyBindings, refresh, knownSpells, say = app.window, app.applyBindings, app.refresh, app.knownSpells, app.say
    hotsChanged, applyScale, manaChanged = app.hotsChanged, app.applyScale, app.manaChanged
    if not modal then buildSettings() end
    modal:Show()
end
