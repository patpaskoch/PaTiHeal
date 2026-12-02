-- PaTiHeal: readable debuff fallback and Blizzard-managed aura visuals. No casting here.
local _, ns = ...
local Dispels = {}
ns.Dispels = Dispels

Dispels.TYPES = { "Poison", "Disease", "Magic", "Curse" }
local FILTER = "HARMFUL|RAID"
local function isSecret(value)
    return issecretvalue ~= nil and issecretvalue(value) == true
end

local function debuffAt(unit, index)
    if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
        local data = C_UnitAuras.GetAuraDataByIndex(unit, index, FILTER)
        if isSecret(data) then return true end
        if not data then return false end
        return true, data.name, data.icon, data.dispelName
    end
    if UnitAura then
        local name, icon, _, kind = UnitAura(unit, index, FILTER)
        return isSecret(name) or name ~= nil, name, icon, kind
    end
    return false
end

local function readable(value)
    if not isSecret(value) then return value end
end

-- Keep one readable debuff per type; a secret name or texture must not hide a readable type.
local function read(unit)
    local found = {}
    for index = 1, 40 do
        local present, name, icon, kind = debuffAt(unit, index)
        if not present then break end
        kind = readable(kind)
        if kind == "Poison" or kind == "Disease" or kind == "Magic" or kind == "Curse" then
            if not found[kind] then found[kind] = { name = readable(name), icon = readable(icon) } end
        end
    end
    return found
end

function Dispels.Read(unit)
    local ok, found = pcall(read, unit)
    if not ok then Dispels.lastError = tostring(found):sub(1, 120) end
    return ok and found or {}
end

function Dispels.Color(kind)
    local color = DebuffTypeColor and DebuffTypeColor[kind]
    return color and { color.r, color.g, color.b }
end

-- The client owns these icons and applies the type filter even when aura data is secret.
-- Interface 16001 source: Blizzard_CustomAuraContainer.lua, includeDispelTypes.
-- No inspecting managed frames, no reading their visibility, no changing casts from aura data.
local function initManagedIcon(frame, button, kind)
    frame:SetAllPoints(button)
    frame:EnableMouse(false)
    local texture = frame:CreateTexture(nil, "ARTWORK")
    texture:SetPoint("TOPLEFT", 1, -1)
    texture:SetPoint("BOTTOMRIGHT", -1, 1)
    frame:SetIcon(texture)
    local color = Dispels.Color(kind)
    if color then
        local border = frame:CreateTexture(nil, "BACKGROUND")
        border:SetAllPoints()
        border:SetColorTexture(color[1], color[2], color[3], 1)
    end
end

local function managedFailed(row, err)
    Dispels.managedError = tostring(err):sub(1, 120)
    if row.dispelManaged then pcall(row.dispelManaged.Hide, row.dispelManaged) end
    row.dispelManaged = nil
end

-- Configure only out of combat; the fallback remains available if any API is missing.
function Dispels.ConfigureManaged(row, enabled)
    if InCombatLockdown() then return end
    if not row.dispelManagedAttempted then
        row.dispelManagedAttempted = true
        local ok, err = pcall(function()
            local container = CreateFrame("AuraContainer", nil, row, "CustomAuraContainerTemplate")
            row.dispelManaged = container
            container:SetAllPoints(row)
            container:EnableMouse(false)
            container:SetFrameLevel(row:GetFrameLevel() + 6)
            container:SetUnit(row.unit)
            for _, kind in ipairs(Dispels.TYPES) do
                local button, slotKind = row.dispelButtons[kind], kind
                container:AddAuraSlot(slotKind, FILTER, {
                    candidateFilters = { includeDispelTypes = { [slotKind] = true } },
                    initializeFrame = function(frame) initManagedIcon(frame, button, slotKind) end,
                })
            end
        end)
        if not ok then managedFailed(row, err) end
    end
    local container = row.dispelManaged
    if not container then return end
    local ok, err = pcall(function()
        container:SetUnit(row.unit)
        local any = false
        for _, kind in ipairs(Dispels.TYPES) do
            local show = enabled[kind] == true
            container:SetAuraSlotEnabled(kind, show)
            any = any or show
        end
        container:SetShown(any)
    end)
    if not ok then managedFailed(row, err) end
end

Dispels.TEST = {
    party1 = { Poison = { name = "Poison", icon = "Interface\\Icons\\Spell_Nature_CorrosiveBreath" } },
    party2 = { Disease = { name = "Disease", icon = "Interface\\Icons\\Spell_Shadow_PlagueCloud" } },
    party3 = { Magic = { name = "Polymorph", icon = "Interface\\Icons\\Spell_Nature_Polymorph" } },
    party4 = { Curse = { name = "Curse", icon = "Interface\\Icons\\Spell_Shadow_CurseOfMannoroth" } },
}
