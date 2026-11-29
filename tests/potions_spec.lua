-- PaTiHeal potion buttons (Potions.lua) with stand-in frames. Run via PaTiAdmin/tools/check.sh.
local wow = require("wow_api")

local function fakeFrame()
    local frame = { attributes = {}, shown = false }
    function frame:SetAttribute(key, value) self.attributes[key] = value end
    function frame:SetShown(shown) self.shown = shown end
    function frame:Hide() self.shown = false end
    return setmetatable(frame, { __index = function(_, key)
        if type(key) == "string" and key:match("^%u") then return function() return frame end end
        return nil
    end })
end

-- Returns Potions, db, setCombat(on), the five potion buttons.
local function setup(bag)
    wow.install()
    local combat = false
    _G.InCombatLockdown = function() return combat end
    local made = {}
    _G.CreateFrame = function(_, name)
        local frame = fakeFrame()
        if name then made[#made + 1] = frame end -- the named secure buttons, not their cooldown clocks
        return frame
    end
    _G.C_Item, _G.C_Container = nil, nil
    _G.GetItemCount = function(id) return bag[id] or 0 end
    _G.GetItemIcon = function() return 134853 end
    _G.GetItemInfo = function() return nil end
    _G.GetItemCooldown = function() return 0, 0, 1 end
    local ns = { UI = { Sizes = { HeaderHeight = 22 }, Spacing = { XS = 2, SM = 4, MD = 8 }, Fonts = { Text = "x" }, L = {},
        ApplyBackdrop = function() end, SetTooltip = function() end } }
    wow.loadAddonFile("Logic.lua", ns)
    wow.loadAddonFile("Potions.lua", ns)
    local db = { showPotions = true, showHealPotions = true, showRejuvPotions = true }
    ns.Potions.Init({ db = function() return db end, testMode = function() return false end,
        hasMana = function() return true end, window = fakeFrame(), toolbar = { left = 14, top = 30, height = 22 },
        manaButton = function() return nil end })
    return ns.Potions, db, function(on) combat = on end, made
end

describe("Potions.Apply (owner 2026-11-23, healing potions 2026-11-29)", function()
    it("two mana kinds, then two healing kinds; each drinks exactly that potion; changes wait for combat end", function()
        local bag = { [3385] = 3, [2455] = 1, [6149] = 2, [929] = 4, [118] = 2, [858] = 1 }
        local Potions, db, setCombat, buttons = setup(bag)
        assert.equal(5, #buttons)
        assert.equal(4, Potions.Apply()) -- two mana + two healing, the third kind of each is left out; no rejuvenation
        assert.equal("item:6149", buttons[1].attributes.item)
        assert.equal("item", buttons[1].attributes.type)
        assert.equal("item:3385", buttons[2].attributes.item)
        assert.equal("item:929", buttons[3].attributes.item)
        assert.equal("item:858", buttons[4].attributes.item)
        assert.equal("potions: 6149 x2 3385 x3 929 x4 858 x1 -", Potions.Describe())

        setCombat(true)
        bag[13443] = 2 -- looted in combat: the buttons keep their potion until combat ends
        Potions.BagsChangedInCombat()
        assert.equal("item:6149", buttons[1].attributes.item)
        assert.is_false(Potions.Apply())
        setCombat(false)
        assert.equal(4, Potions.Apply()) -- after combat (PaTiHeal updateLayout)
        assert.equal("item:13443", buttons[1].attributes.item)
        assert.equal("item:6149", buttons[2].attributes.item)

        db.showPotions = false -- healing potions only: they move to the front
        assert.equal(2, Potions.Apply())
        assert.equal("item:929", buttons[1].attributes.item)
        assert.is_false(buttons[3].shown)
        assert.is_nil(buttons[3].attributes.item)

        db.showHealPotions = false
        assert.equal(0, Potions.Apply())
        assert.is_false(buttons[1].shown)
        assert.is_nil(buttons[1].attributes.type)
    end)

    it("rejuvenation: the best one after the healing potions; its own setting", function()
        local bag = { [3385] = 1, [929] = 1, [2456] = 2, [18253] = 1 }
        local Potions, db, _, buttons = setup(bag)
        assert.equal(3, Potions.Apply())
        assert.equal("item:3385", buttons[1].attributes.item)
        assert.equal("item:929", buttons[2].attributes.item)
        assert.equal("item:18253", buttons[3].attributes.item) -- Major before Minor, only one
        assert.is_false(buttons[4].shown)
        db.showRejuvPotions = false
        assert.equal(2, Potions.Apply())
        assert.is_false(buttons[3].shown)
    end)

    it("one kind each → one button each; no potions → no buttons", function()
        local bag = { [3385] = 1, [118] = 1 }
        local Potions, _, _, buttons = setup(bag)
        assert.equal(2, Potions.Apply())
        assert.equal("item:3385", buttons[1].attributes.item)
        assert.equal("item:118", buttons[2].attributes.item)
        bag[3385], bag[118] = 0, 0
        assert.equal(0, Potions.Apply())
    end)
end)

describe("Logic.WithToolbar", function()
    it("moves the rows down by the toolbar and leaves the original geometry alone", function()
        local Logic = wow.loadAddonFile("Logic.lua", {}).Logic
        local size = { top = 30, row = 39, gap = 4, targetGap = 20, bottom = 8, header = 22, rowX = 14 }
        local moved = Logic.WithToolbar(size, 28)
        assert.equal(58, moved.top)
        assert.equal(30, size.top)
        assert.equal(Logic.HealLayout(size, 1, false).height + 28, Logic.HealLayout(moved, 1, false).height)
        assert.equal(30, Logic.WithToolbar(size, 0).top)
    end)
end)
