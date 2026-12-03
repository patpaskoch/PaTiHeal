-- PaTiHeal: potion buttons in the toolbar row at the top of the window, right of the Mana button (owner
-- 2026-11-23; healing and rejuvenation potions owner 2026-11-29). One button per kind of potion in your bags, the best
-- first: at most two kinds of mana potion, then — each group set a little apart — at most two kinds of healing potion
-- and the best rejuvenation potion (Logic.POTION_GROUPS). One kind → one button.
-- A click drinks exactly that potion (one fixed SecureActionButtonTemplate each, type "item"; PaTiAdmin AGENTS.md §8
-- exception).
-- Which potion a button holds changes only out of combat; in combat only the counts and cooldown clocks repaint.
local _, ns = ...
local UI, L, Logic = ns.UI, ns.UI.L, ns.Logic

local Potions = {}
ns.Potions = Potions

local TEST = { { id = 13444, count = 3, kind = "MANA" }, { id = 13443, count = 5, kind = "MANA" },
    { id = 13446, count = 4, kind = "HEAL" }, { id = 3928, count = 1, kind = "HEAL" },
    { id = 18253, count = 2, kind = "REJUV" } }
local FALLBACK_NAME = { MANA = "POTION", HEAL = "HEAL_POTION", REJUV = "REJUV_POTION" } -- name not cached yet
local app, pending = nil, false
local buttons = {}
local current = {} -- per button: the item ID it holds (as last applied), nil = hidden
local kinds = {} -- per button: "MANA" or "HEAL" (as last applied)

local function isSecret(value) return issecretvalue ~= nil and issecretvalue(value) == true end

-- Item API adapters (C_Item / C_Container when the client has them, classic globals otherwise) -------------------

local function itemCount(id)
    local fn = (C_Item and C_Item.GetItemCount) or _G.GetItemCount
    if not fn then return 0 end
    local ok, count = pcall(fn, id)
    if not ok or isSecret(count) or type(count) ~= "number" then return 0 end
    return count
end

local function itemIcon(id)
    if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
    if _G.GetItemIcon then return _G.GetItemIcon(id) end
    return nil
end

local function itemName(id)
    local fn = (C_Item and C_Item.GetItemNameByID) or _G.GetItemInfo
    local name = fn and fn(id)
    return type(name) == "string" and name or nil -- not in the item cache yet: nil
end

local function itemCooldown(id)
    local fn = (_G.C_Container and _G.C_Container.GetItemCooldown) or _G.GetItemCooldown
    if not fn then return nil end
    local ok, start, duration, enabled = pcall(fn, id)
    if not ok or isSecret(start) or isSecret(duration) then return nil end
    return start, duration, enabled
end

local function shownCount(index, id)
    if app.testMode() then return TEST[index] and TEST[index].count or 0 end
    return itemCount(id)
end

-- Buttons ----------------------------------------------------------------------------------------------------------

local function makeButton(index)
    local button = CreateFrame("Button", "PaTiHealPotion" .. index, app.window,
        "SecureActionButtonTemplate,BackdropTemplate")
    button:RegisterForClicks("AnyUp", "AnyDown") -- down or up, whichever ActionButtonUseKeyDown says
    button:SetSize(app.toolbar.height, app.toolbar.height)
    UI.ApplyBackdrop(button, "Panel", "Border")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetPoint("TOPLEFT", 1, -1)
    button.icon:SetPoint("BOTTOMRIGHT", -1, 1)
    button.clock = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
    button.clock:SetAllPoints(button.icon)
    button.clock:EnableMouse(false) -- clicks belong to the secure button
    button.count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormal") -- WoW's item count font
    button.count:SetPoint("BOTTOMRIGHT", -2, 2)
    UI.SetTooltip(button, function()
        local id = current[index]
        if not id then return nil end
        local name = itemName(id) or L[FALLBACK_NAME[kinds[index]] or "POTION"]
        local lines = { name, L.POTION_COUNT:format(shownCount(index, id)) }
        lines[#lines + 1] = app.testMode() and L.POTION_TEST or L.POTION_TIP
        if InCombatLockdown() then lines[#lines + 1] = L.POTION_COMBAT end
        return lines
    end)
    button:Hide()
    return button
end

-- callbacks = { db, testMode, hasMana, window, toolbar = { left, top, height }, manaButton() -> shown Mana button }
function Potions.Init(callbacks)
    app = callbacks
    for index = 1, Logic.POTION_BUTTONS do buttons[index] = makeButton(index) end
end

-- Counts and cooldown clocks (plain regions: fine in combat).
function Potions.Paint()
    if not app then return end
    for index, button in ipairs(buttons) do
        local id = current[index]
        if id then
            local count = shownCount(index, id)
            button.icon:SetTexture(itemIcon(id))
            button.icon:SetDesaturated(count == 0) -- used up in combat: the button stays grey until combat ends
            button.count:SetText(count > 1 and tostring(count) or "")
            local start, duration, enabled = itemCooldown(id)
            if not app.testMode() and type(start) == "number" and type(duration) == "number" and duration > 0
                and enabled ~= 0 and enabled ~= false then
                button.clock:SetCooldown(start, duration)
            elseif button.clock.Clear then
                button.clock:Clear()
            end
        end
    end
end

-- Out of combat only (PaTiHeal updateLayout): which potion each button holds and where it sits, left to right after
-- the Mana button. Returns how many potion buttons are shown, or false if combat blocked it.
function Potions.Apply()
    local db = app and app.db()
    if not db then return true end
    if InCombatLockdown() then pending = true; return false end
    pending = false
    local ids, kindOf = {}, {}
    local function add(kind, list)
        for _, id in ipairs(list) do ids[#ids + 1] = id; kindOf[#ids] = kind end
    end
    if not db.collapsed then
        for _, group in ipairs(Logic.POTION_GROUPS) do
            -- Mana potions only for a character with mana; healing and rejuvenation potions for everyone.
            if db[group.setting] and (group.kind ~= "MANA" or app.hasMana()) then
                if app.testMode() then
                    for _, fake in ipairs(TEST) do
                        if fake.kind == group.kind then add(fake.kind, { fake.id }) end
                    end
                else
                    add(group.kind, Logic.PotionChoice(itemCount, group.list, group.max))
                end
            end
        end
    end
    -- Left to right: Mana button, the best mana potions, then (each group a little apart) healing, rejuvenation.
    local previous, previousKind = app.manaButton(), "MANA"
    for index = 1, Logic.POTION_BUTTONS do
        local button, id = buttons[index], ids[index]
        local drink = id and not app.testMode() -- test mode: the buttons never drink
        current[index], kinds[index] = id, kindOf[index]
        button:SetAttribute("type", drink and "item" or nil)
        button:SetAttribute("item", drink and ("item:" .. id) or nil)
        button:ClearAllPoints()
        if id then
            if previous then
                local gap = kindOf[index] ~= previousKind and UI.Spacing.MD or UI.Spacing.SM -- mana | heal
                button:SetPoint("LEFT", previous, "RIGHT", gap, 0)
            else
                button:SetPoint("TOPLEFT", app.window, "TOPLEFT", app.toolbar.left, -app.toolbar.top)
            end
            previous, previousKind = button, kindOf[index]
        end
        button:SetShown(id ~= nil)
    end
    Potions.Paint()
    return #ids
end

-- Bags changed in combat: only the counts now, the buttons follow after combat (PaTiHeal updateLayout).
function Potions.BagsChangedInCombat()
    pending = true
    Potions.Paint()
end

-- /ph debug
function Potions.Describe()
    local list = {}
    for index = 1, Logic.POTION_BUTTONS do
        local id = current[index]
        list[#list + 1] = id and ("%d x%d"):format(id, itemCount(id)) or "-"
    end
    return ("potions: %s%s"):format(table.concat(list, " "), pending and " (change waits for combat end)" or "")
end
