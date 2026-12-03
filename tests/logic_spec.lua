-- PaTiHeal pure logic. Run via PaTiAdmin/tools/check.sh.
local wow = require("wow_api")

local function load()
    return wow.loadAddonFile("Logic.lua", {}).Logic
end

local function attributeMap(attributes)
    local map, seen = {}, {}
    for _, attribute in ipairs(attributes) do
        map[attribute.name] = attribute.value
        seen[#seen + 1] = attribute.name
    end
    return map, seen
end

describe("Logic.Migrate", function()
    it("creates defaults for a new character", function()
        local db = load().Migrate(nil)
        assert.same({}, db.bindings)
        assert.is_false(db.locked)
        assert.is_false(db.collapsed)
        assert.equal("auto", db.language)
        assert.equal(2, db.schema)
        assert.same({}, db.bindingRanks)
        assert.is_true(db.showDispels)
    end)

    it("moves the single 0.6.0 click binding and keeps position and lock", function()
        local db = load().Migrate({ x = 12, y = -40, locked = true, collapsed = true,
            clickSpellID = 331, clickButton = "RightButton", clickModifier = "ctrl-" })
        assert.same({ CTRL_RIGHT = 331 }, db.bindings)
        assert.is_nil(db.clickSpellID)
        assert.is_nil(db.clickButton)
        assert.is_nil(db.clickModifier)
        assert.equal(12, db.x)
        assert.equal(-40, db.y)
        assert.is_true(db.locked)
        assert.is_true(db.collapsed)
    end)

    it("treats a 0.6.0 save without button/modifier as a plain left click", function()
        assert.same({ LEFT = 8004 }, load().Migrate({ clickSpellID = 8004 }).bindings)
    end)

    it("upgrades schema 1 (0.7 development) without touching its settings", function()
        local db = load().Migrate({ schema = 1, bindings = { ALT_LEFT = 331 }, locked = false, collapsed = false, language = "deDE" })
        assert.equal(2, db.schema)
        assert.same({ ALT_LEFT = 331 }, db.bindings)
        assert.same({}, db.bindingRanks)
        assert.equal("deDE", db.language)
    end)

    it("keeps chosen ranks and a switched-off dispel display", function()
        local db = load().Migrate({ schema = 2, bindings = {}, bindingRanks = { LEFT = 3 }, showDispels = false })
        assert.is_false(db.showDispels)
        assert.same({ LEFT = 3 }, db.bindingRanks)
    end)
end)

describe("Logic.ClickAttributes", function()
    it("sets the chosen combinations and clears all others (FOLLOW_UPS F1)", function()
        local map, names = attributeMap(load().ClickAttributes({ LEFT = "Heilende Welle", SHIFT_RIGHT = "Springflut" }))
        assert.equal("spell", map["type1"])
        assert.equal("Heilende Welle", map["spell1"])
        assert.equal("spell", map["shift-type2"])
        assert.equal("Springflut", map["shift-spell2"])
        assert.is_nil(map["ctrl-type1"])
        assert.is_nil(map["ctrl-spell1"])
        -- Every combination and every 0.6.0 leftover is present in the list, so it gets reset.
        local all = {}
        for _, name in ipairs(names) do all[name] = true end
        for _, name in ipairs({ "type", "spell", "ctrl-spell", "type3", "spell3", "alt-type2", "alt-spell2" }) do
            assert.is_true(all[name], name .. " is not reset")
        end
    end)
end)

describe("Five mouse buttons with selectable modifiers", function()
    it("writes all 20 unique combinations and clears unused attributes", function()
        local Logic = load()
        assert.equal(20, #Logic.BINDINGS)
        local map, names = attributeMap(Logic.ClickAttributes({
            BUTTON4 = "Heal", BUTTON5 = "Cleanse", SHIFT_BUTTON4 = "Fast Heal",
            CTRL_MIDDLE = "Shield", ALT_BUTTON5 = "Cure",
        }))
        assert.equal("Heal", map.spell4)
        assert.equal("Cleanse", map.spell5)
        assert.equal("Fast Heal", map["shift-spell4"])
        assert.equal("Shield", map["ctrl-spell3"])
        assert.equal("Cure", map["alt-spell5"])
        assert.equal("spell", map["alt-type5"])
        local seen = {}
        for _, name in ipairs(names) do
            assert.is_nil(seen[name])
            seen[name] = true
        end
        assert.is_true(seen["ctrl-spell5"])
        assert.is_nil(map["ctrl-spell5"])
        local cleared = attributeMap(Logic.ClickAttributes({}))
        assert.is_nil(cleared.spell4)
        assert.is_nil(cleared["alt-type5"])
    end)

    it("preserves old and new assignments and resolves their ranks", function()
        local Logic = load()
        local db = Logic.Migrate({ schema = 2, bindings = { LEFT = 331, BUTTON4 = 331, ALT_BUTTON5 = 526 },
            bindingRanks = { BUTTON4 = 2 } })
        assert.same({ LEFT = 331, BUTTON4 = 331, ALT_BUTTON5 = 526 }, db.bindings)
        assert.same({ BUTTON4 = 2 }, db.bindingRanks)
        local names = Logic.SpellNames(db.bindings, db.bindingRanks,
            function(id, rank) return tostring(id) .. ":" .. tostring(rank or 0) end)
        assert.equal("331:2", names.BUTTON4)
        assert.equal("526:0", names.ALT_BUTTON5)
        assert.equal("331:0", names.LEFT)
    end)
end)

describe("Logic.SpellNames", function()
    it("keeps only spells the resolver can cast", function()
        local names = load().SpellNames({ LEFT = 331, RIGHT = 999 }, {}, function(id) return id == 331 and "Heilende Welle" or nil end)
        assert.same({ LEFT = "Heilende Welle" }, names)
    end)

    it("passes the chosen rank to the resolver", function()
        local names = load().SpellNames({ LEFT = 331 }, { LEFT = 3 }, function(_, rank) return "Heilende Welle(Rang " .. rank .. ")" end)
        assert.same({ LEFT = "Heilende Welle(Rang 3)" }, names)
    end)
end)

describe("Logic.RestoreDefaults", function()
    it("resets settings but keeps click bindings, ranks and the position", function()
        local db = load().RestoreDefaults({ x = 5, y = 6, locked = true, language = "koKR", bindings = { LEFT = 331 },
            bindingRanks = { LEFT = 2 }, showDispels = false })
        assert.same({ LEFT = 331 }, db.bindings)
        assert.same({ LEFT = 2 }, db.bindingRanks)
        assert.is_true(db.showDispels)
        assert.is_false(db.locked)
        assert.equal("auto", db.language)
        assert.equal(5, db.x)
    end)
end)

describe("Logic.Darken", function()
    it("keeps the hue and lowers the brightness by the outline shade", function()
        local Logic = load()
        local r, g, b = Logic.Darken(0.5, 1, 0.25)
        local f = Logic.OUTLINE_SHADE
        assert.equal(0.5 * f, r)
        assert.equal(1 * f, g)
        assert.equal(0.25 * f, b)
        assert.is_true(f > 0 and f < 1) -- darker than the bar, never black
    end)

    it("uses an explicit factor", function()
        assert.same({ 0.25, 0.5, 0 }, { load().Darken(0.5, 1, 0, 0.5) })
    end)
end)

describe("Logic.BarWidths", function()
    it("gives both bars the same width, ending before the wider icon block", function()
        local Logic = load()
        assert.same({ 168, 168 }, { Logic.BarWidths(236, 68, 49) }) -- HoTs right are wider than the dispels
        assert.same({ 187, 187 }, { Logic.BarWidths(236, 0, 49) }) -- HoTs below: the dispel block decides
    end)

    it("the heal target's mana bar keeps its inset and the same right edge", function()
        assert.same({ 187, 156 }, { load().BarWidths(236, 0, 49, 31) })
    end)
end)

describe("Logic.HealthPercent", function()
    local never = function() return false end
    it("rounds to whole percent", function()
        local Logic = load()
        assert.equal("48%", Logic.HealthPercent(4812, 10000, never))
        assert.equal("100%", Logic.HealthPercent(100, 100, never))
        assert.equal("0%", Logic.HealthPercent(0, 100, never))
    end)

    it("never calculates with secret or unusable values", function()
        local Logic = load()
        local secret = {}
        local isSecret = function(value) return value == secret end
        assert.is_nil(Logic.HealthPercent(secret, 100, isSecret))
        assert.is_nil(Logic.HealthPercent(50, secret, isSecret))
        assert.is_nil(Logic.HealthPercent(50, 0, never))
        assert.is_nil(Logic.HealthPercent(nil, 100, never))
    end)
end)

describe("Logic.ValueOr and Logic.Flag (secret values)", function()
    local SECRET = setmetatable({}, { __eq = function() error("secret compared") end })
    local function isSecret(value) return rawequal(value, SECRET) end

    it("passes a secret value through for the widget and replaces only a readable nil", function()
        local Logic = load()
        assert.is_true(rawequal(SECRET, Logic.ValueOr(SECRET, 0, isSecret)))
        assert.equal(0, Logic.ValueOr(nil, 0, isSecret))
        assert.equal(42, Logic.ValueOr(42, 0, isSecret))
    end)

    it("reads true/1 as yes, nil/false as no and a secret flag as unknown (nil)", function()
        local Logic = load()
        assert.is_true(Logic.Flag(true, isSecret))
        assert.is_true(Logic.Flag(1, isSecret))
        assert.is_false(Logic.Flag(nil, isSecret))
        assert.is_false(Logic.Flag(false, isSecret))
        assert.is_nil(Logic.Flag(SECRET, isSecret))
    end)
end)

describe("HoT & shield settings", function()
    it("get defaults on an existing schema-2 save without touching bindings, ranks or position", function()
        local db = load().Migrate({ schema = 2, x = 7, y = 8, collapsed = true, language = "deDE",
            bindings = { ALT_RIGHT = 51886, LEFT = 331 }, bindingRanks = { LEFT = 2 } })
        assert.same({}, db.hots)
        assert.equal("RIGHT", db.hotPosition)
        assert.is_true(db.showHotTimers)
        assert.is_true(db.showHotCharges)
        assert.same({ ALT_RIGHT = 51886, LEFT = 331 }, db.bindings)
        assert.same({ LEFT = 2 }, db.bindingRanks)
        assert.equal(7, db.x)
        assert.is_true(db.collapsed)
        assert.equal("deDE", db.language)
    end)

    it("keep saved choices, including false, and repair an unknown position", function()
        local Logic = load()
        local db = Logic.Migrate({ schema = 2, hots = { RIPTIDE = false }, hotPosition = "BELOW",
            showHotTimers = false, showHotCharges = false })
        assert.same({ RIPTIDE = false }, db.hots)
        assert.equal("BELOW", db.hotPosition)
        assert.is_false(db.showHotTimers)
        assert.is_false(db.showHotCharges)
        assert.equal("RIGHT", Logic.Migrate({ schema = 2, hotPosition = "LEFT" }).hotPosition)
    end)

    it("are reset by Restore Defaults, while bindings and the collapsed state stay", function()
        local db = load().RestoreDefaults({ collapsed = true, bindings = { ALT_RIGHT = 51886 }, bindingRanks = {},
            hots = { EARTH_SHIELD = false }, hotPosition = "BELOW", showHotTimers = false, showHotCharges = false })
        assert.same({}, db.hots)
        assert.equal("RIGHT", db.hotPosition)
        assert.is_true(db.showHotTimers)
        assert.is_true(db.showHotCharges)
        assert.same({ ALT_RIGHT = 51886 }, db.bindings)
        assert.is_true(db.collapsed)
    end)
end)

describe("Scale setting", function()
    it("defaults to 100 %, keeps a saved scale and is reset by Restore Defaults", function()
        local Logic = load()
        assert.equal(1, Logic.Migrate({ schema = 2, bindings = { LEFT = 331 } }).scale)
        assert.equal(1.25, Logic.Migrate({ schema = 2, scale = 1.25 }).scale)
        local db = Logic.RestoreDefaults({ scale = 0.8, bindings = { LEFT = 331 }, bindingRanks = {} })
        assert.equal(1, db.scale)
        assert.same({ LEFT = 331 }, db.bindings)
    end)
end)

describe("Logic.DispelAlerts (for the optional PaTiAlerts)", function()
    local SECRET = setmetatable({}, { __eq = function() error("secret compared") end })
    local function isSecret(value) return rawequal(value, SECRET) end

    it("sends one INFO alert per member with a dispellable debuff, none for the others", function()
        local alerts = load().DispelAlerts({ { unit = "party1", name = "Tank", dispels = 1 },
            { unit = "party2", name = "Mage", dispels = 0 }, { unit = "party3", name = "Priest" } }, "can be dispelled", isSecret)
        assert.same({ { id = "dispel:party1", priority = "INFO", kind = "DISPELLABLE", name = "Tank",
            detail = "can be dispelled" } }, alerts)
    end)

    it("passes a secret name for display only and falls back to the unit without a name", function()
        local alerts = load().DispelAlerts({ { unit = "party1", name = SECRET, dispels = 2 }, { unit = "party2", dispels = 1 } },
            "x", isSecret)
        assert.is_true(rawequal(SECRET, alerts[1].name))
        assert.equal("party2", alerts[2].text)
    end)
end)

describe("Window settings (panel opacity)", function()
    it("old saves get 75 %; a saved value stays; Restore Defaults resets it; an old snapWindows is ignored", function()
        local M = load()
        local db = M.Migrate({ x = 12, y = 34 })
        assert.equal(0.75, db.opacity)
        assert.equal(12, db.x)
        db = M.Migrate({ opacity = 0.4, snapWindows = false })
        assert.equal(0.4, db.opacity)
        db = M.RestoreDefaults({ opacity = 0.4, snapWindows = false, bindings = {}, bindingRanks = {}, watch = {} })
        assert.equal(0.75, db.opacity)
    end)
end)

describe("Logic.RowCount (window height follows the group)", function()
    it("solo: only your own row", function()
        assert.equal(1, load().RowCount({ true, false, false, false, false }, 5))
    end)

    it("party of 3 and full party of 5", function()
        local M = load()
        assert.equal(3, M.RowCount({ true, true, true, false, false }, 5))
        assert.equal(5, M.RowCount({ true, true, true, true, true }, 5))
    end)

    it("keeps a gap row instead of cutting off a later member; unreadable counts as present", function()
        local M = load()
        assert.equal(4, M.RowCount({ true, false, false, true, false }, 5))
        assert.equal(2, M.RowCount({ [1] = true, [2] = nil, [3] = false, [4] = false, [5] = false }, 5))
        assert.equal(1, M.RowCount({}, 0))
    end)
end)

describe("Heal target row (Logic.TargetMode / HealLayout / LevelText)", function()
    local SIZE = { top = 26, row = 39, gap = 4, targetGap = 4, bottom = 8, header = 22, rowX = 14 }

    it("mode: WoW decides normally; test mode shows the example; collapsed hides it", function()
        local M = load()
        assert.equal("auto", M.TargetMode(false, false))
        assert.equal("show", M.TargetMode(true, false))
        assert.equal("hide", M.TargetMode(false, true))
        assert.equal("hide", M.TargetMode(true, true))
    end)

    it("a group member or you as the target already has a row; someone outside the group not (owner 2026-11-17)",
        function()
        local M = load()
        local target = "party2"
        local function same(a, b) return a == "target" and b == target end
        assert.is_true(M.TargetHasRow(M.ROW_UNITS, same))
        target = "player"
        assert.is_true(M.TargetHasRow(M.ROW_UNITS, same))
        target = "npc" -- a friendly NPC or a player outside your group
        assert.is_false(M.TargetHasRow(M.ROW_UNITS, same))
        assert.is_false(M.TargetHasRow(M.ROW_UNITS, function() return false end)) -- unreadable: never hidden by guess
    end)

    it("you as the target: hidden out of combat, back at combat start; friends and test mode unchanged", function()
        local M = load()
        assert.is_false(M.TargetRowShown("auto", true, true, true)) -- out of combat, you targeted
        assert.is_true(M.TargetRowShown("auto", true, true, false)) -- combat starts: the driver decides again
        assert.is_true(M.TargetRowShown("auto", true, false, true)) -- a friend stays shown
        assert.is_false(M.TargetRowShown("auto", false, false, true)) -- enemy / no target: as the driver says
        assert.is_true(M.TargetRowShown("show", true, true, true)) -- test mode keeps its example target
        assert.is_false(M.TargetRowShown("hide", false, true, true)) -- collapsed
    end)

    it("solo without target stays as compact as before: the same height as one row", function()
        local layout = load().HealLayout(SIZE, 1, false)
        assert.equal(26, layout.playerTop)
        assert.equal(26 + 43 + 8, layout.height)
    end)

    it("a shown heal target adds exactly one row (plus its small gap) above you; the party follows", function()
        local M = load()
        local solo, party = M.HealLayout(SIZE, 1, false), M.HealLayout(SIZE, 5, false)
        assert.equal(26, solo.targetTop)
        assert.equal(26 + 47, solo.playerTopShifted)
        assert.equal(solo.height + 47, solo.heightShifted)
        assert.equal(party.height + 47, party.heightShifted)
        assert.equal(14, party.rowX)
    end)

    it("the group size still decides the height (dynamic height kept)", function()
        local M = load()
        assert.equal(43 * 2, M.HealLayout(SIZE, 3, false).height - M.HealLayout(SIZE, 1, false).height)
    end)

    it("collapsed: only the header, with or without target", function()
        local layout = load().HealLayout(SIZE, 5, true)
        assert.same({ 22, 22 }, { layout.height, layout.heightShifted })
    end)

    it("level text: number, ?? for boss/unknown, nothing for a secret value (never guessed)", function()
        local M = load()
        local secret = {}
        local function isSecret(value) return value == secret end
        assert.equal("42", M.LevelText(42, isSecret))
        assert.equal("??", M.LevelText(-1, isSecret))
        assert.equal("??", M.LevelText(0, isSecret))
        assert.is_nil(M.LevelText(secret, isSecret))
        assert.is_nil(M.LevelText(nil, isSecret))
    end)
end)

describe("Heal target set apart from the group: 12 px target gap (owner wish 2026-10-03)", function()
    -- The real geometry: header 22, top 26, rows 39 + 4 gap, target gap 12, bottom 8.
    local SIZE = { top = 26, row = 39, gap = 4, targetGap = 12, bottom = 8, header = 22, rowX = 14 }
    local ROW, TARGET_STEP = 39 + 4, 39 + 4 + 12

    for _, members in ipairs({ 1, 3, 5 }) do
        it(members .. " member(s): without target exactly the rows, with target exactly one row + the target gap", function()
            local layout = load().HealLayout(SIZE, members, false)
            assert.equal(26 + members * ROW + 8, layout.height)
            assert.equal(layout.height + TARGET_STEP, layout.heightShifted)
            assert.equal(26 + TARGET_STEP, layout.playerTopShifted)
        end)
    end

    it("no target: no extra space at all (the player row starts where it always did)", function()
        local layout = load().HealLayout(SIZE, 1, false)
        assert.equal(26, layout.playerTop)
        assert.equal(26 + ROW + 8, layout.height)
    end)

    it("test mode shows the example target (mode show); collapsed shows only the header", function()
        local M = load()
        assert.equal("show", M.TargetMode(true, false))
        assert.same({ 22, 22 }, { M.HealLayout(SIZE, 5, true).height, M.HealLayout(SIZE, 5, true).heightShifted })
    end)
end)

describe("Logic.RowUnits (tank on top, owner 2026-10-14)", function()
    local function tanks(set) return function(unit) return set[unit] == true end end

    it("puts the tank above you, the others keep their party order", function()
        local Logic = wow.loadAddonFile("Logic.lua", {}).Logic
        assert.same({ "party2", "player", "party1", "party3", "party4" }, Logic.RowUnits(tanks({ party2 = true })))
    end)

    it("keeps you first without a tank, and when you are the tank", function()
        local Logic = wow.loadAddonFile("Logic.lua", {}).Logic
        assert.same(Logic.ROW_UNITS, Logic.RowUnits(tanks({})))
        assert.same(Logic.ROW_UNITS, Logic.RowUnits(tanks({ player = true })))
    end)
end)

describe("Mana call (owner 2026-10-14)", function()
    local function secret(value) return value == "SECRET" end
    local function plain() return false end

    it("defaults: button shown, lights up below 30 %; a broken threshold is repaired, a saved choice kept", function()
        local Logic = load()
        local db = Logic.Migrate(nil)
        assert.is_true(db.showManaButton)
        assert.equal(30, db.manaWarn)
        db = Logic.Migrate({ showManaButton = false, manaWarn = 0 })
        assert.is_false(db.showManaButton)
        assert.equal(0, db.manaWarn)
        assert.equal(30, Logic.Migrate({ manaWarn = "x" }).manaWarn)
        assert.equal(30, Logic.Migrate({ manaWarn = 150 }).manaWarn)
    end)

    it("message language: English by default, the interface language kept, anything else back to English", function()
        local Logic = load()
        assert.equal("en", Logic.Migrate(nil).manaLanguage)
        assert.equal("ui", Logic.Migrate({ manaLanguage = "ui" }).manaLanguage)
        assert.equal("en", Logic.Migrate({ manaLanguage = "deDE" }).manaLanguage)
        assert.equal("en", Logic.RestoreDefaults({ manaLanguage = "ui", bindings = {}, bindingRanks = {} }).manaLanguage)
    end)

    it("restore defaults switches the button back on", function()
        local db = load().RestoreDefaults({ showManaButton = false, manaWarn = 50, bindings = {}, bindingRanks = {} })
        assert.is_true(db.showManaButton)
        assert.equal(30, db.manaWarn)
    end)

    it("percent only from readable numbers; nil without mana", function()
        local Logic = load()
        assert.equal(23, Logic.ManaPercent(230, 1000, plain))
        assert.is_nil(Logic.ManaPercent("SECRET", 1000, secret))
        assert.is_nil(Logic.ManaPercent(0, 0, plain))
        assert.is_nil(Logic.ManaPercent(nil, 100, plain))
    end)

    it("lights up only below a switched-on threshold", function()
        local Logic = load()
        assert.is_true(Logic.ManaLow(29, 30))
        assert.is_false(Logic.ManaLow(30, 30))
        assert.is_false(Logic.ManaLow(5, 0))
        assert.is_false(Logic.ManaLow(nil, 30))
    end)

    it("raid, then party; alone no channel (never SAY)", function()
        local Logic = load()
        assert.equal("RAID", Logic.ManaChannel({ inRaid = true, inGroup = true }))
        assert.equal("PARTY", Logic.ManaChannel({ inRaid = false, inGroup = true }))
        assert.is_nil(Logic.ManaChannel({ inRaid = false, inGroup = false }))
    end)

    it("a second click within the cooldown sends nothing", function()
        local Logic = load()
        assert.is_true(Logic.ManaCallReady(100, nil))
        assert.is_false(Logic.ManaCallReady(103, 100))
        assert.is_true(Logic.ManaCallReady(100 + Logic.MANA_CALL_COOLDOWN, 100))
    end)
end)

describe("Logic.DispelSpells (fixed type slots)", function()
    local PRIEST = { { spellID = 527, types = { "Magic" } }, { spellID = 528, types = { "Disease" } },
        { spellID = 552, types = { "Disease" } } }
    local SHAMAN = { { spellID = 526, types = { "Poison", "Disease" } }, { spellID = 2870, types = { "Disease" } },
        { spellID = 51886, types = { "Poison", "Disease", "Curse" } } }
    local function knows(...)
        local set = {}
        for _, id in ipairs({ ... }) do set[id] = true end
        return function(id) return set[id] == true end
    end

    it("assigns the priest's learned magic and best disease spells", function()
        local Logic = load()
        assert.same({ Magic = 527, Disease = 552 }, Logic.DispelSpells(PRIEST, knows(527, 528, 552)))
        assert.same({ Magic = 527, Disease = 528 }, Logic.DispelSpells(PRIEST, knows(527, 528)))
        assert.same({ Disease = 528 }, Logic.DispelSpells(PRIEST, knows(528)))
    end)

    it("assigns distinct shaman poison and disease slots only when learned", function()
        local Logic = load()
        -- 526 alone (Cure Toxins as in WotLK) keeps both types; with 2870 the types are split
        assert.same({ Poison = 526, Disease = 526 }, Logic.DispelSpells(SHAMAN, knows(526)))
        assert.same({ Poison = 526, Disease = 2870 }, Logic.DispelSpells(SHAMAN, knows(526, 2870)))
        assert.same({ Poison = 526, Disease = 2870, Curse = 51886 },
            Logic.DispelSpells(SHAMAN, knows(526, 2870, 51886)))
        assert.same({ Poison = 51886, Disease = 51886, Curse = 51886 }, Logic.DispelSpells(SHAMAN, knows(51886)))
    end)

    it("the real profiles map every dispel spell to known types", function()
        local Logic = load()
        local ns = { HealProfiles = {} }
        for _, class in ipairs({ "Shaman", "Priest" }) do
            local chunk = assert(loadfile("Profiles/" .. class .. ".lua"))
            chunk("PaTiHeal", ns)
        end
        local valid = { Magic = true, Curse = true, Disease = true, Poison = true }
        for _, profile in pairs(ns.HealProfiles) do
            for _, entry in ipairs(profile.dispels or {}) do
                assert.equal("number", type(entry.spellID))
                for _, kind in ipairs(entry.types) do assert.is_true(valid[kind], kind) end
            end
        end
        local shaman = ns.HealProfiles.SHAMAN.dispels
        assert.same({ Poison = 526, Disease = 526 }, Logic.DispelSpells(shaman, knows(526)))
        assert.same({ Poison = 526, Disease = 2870 }, Logic.DispelSpells(shaman, knows(526, 2870)))
    end)

    it("no known dispel or no profile: no click", function()
        local Logic = load()
        assert.same({}, Logic.DispelSpells(PRIEST, knows()))
        assert.same({}, Logic.DispelSpells(nil, knows(527)))
    end)
end)

describe("Logic.RowAttributes (resurrection on a dead member, nothing on an offline one)", function()
    it("a dead member's left click casts the resurrection; the other clicks keep their bindings", function()
        local M = load()
        local base = M.ClickAttributes({ LEFT = "Heilende Welle", SHIFT_LEFT = "Springflut" })
        local map = attributeMap(M.RowAttributes(base, "DEAD", "Geist der Ahnen"))
        assert.equal("spell", map["type1"])
        assert.equal("Geist der Ahnen", map["spell1"])
        assert.equal("Springflut", map["shift-spell1"])
        assert.equal("Heilende Welle", attributeMap(base)["spell1"]) -- the shared list stays unchanged
    end)

    it("also without a left binding; alive or without a known resurrection nothing changes", function()
        local M = load()
        local base = M.ClickAttributes({})
        assert.equal("Auferstehung", attributeMap(M.RowAttributes(base, "DEAD", "Auferstehung"))["spell1"])
        assert.equal(base, M.RowAttributes(base, nil, "Auferstehung"))
        assert.equal(base, M.RowAttributes(base, "DEAD", nil))
    end)

    it("an offline member's frame casts nothing (no self-cast fallback)", function()
        local M = load()
        local base = M.ClickAttributes({ LEFT = "Heilende Welle", SHIFT_LEFT = "Springflut" })
        local map = attributeMap(M.RowAttributes(base, "OFFLINE", "Geist der Ahnen"))
        assert.same({}, map)
        assert.equal("Heilende Welle", attributeMap(base)["spell1"])
    end)
end)

describe("Potions (mana owner 2026-11-23, healing potions owner 2026-11-29)", function()
    it("best kinds first, only the ones you carry, at most two", function()
        local Logic = load()
        local bag = { [2455] = 4, [3827] = 2, [13443] = 1, [6149] = 0, [3385] = 7 }
        local function count(id) return bag[id] end
        assert.same({ 13443, 3827 }, Logic.PotionChoice(count, Logic.MANA_POTIONS))
        assert.same({ 13443, 3827 }, Logic.PotionChoice(count)) -- mana is the default list
        bag = { [3385] = 2 }
        assert.same({ 3385 }, Logic.PotionChoice(count)) -- one kind → one button
        assert.same({}, Logic.PotionChoice(function() return nil end))
    end)

    it("healing potions: the two best kinds, mana potions do not count", function()
        local Logic = load()
        local bag = { [118] = 5, [929] = 2, [858] = 3, [13444] = 9 }
        local function count(id) return bag[id] end
        assert.same({ 929, 858 }, Logic.PotionChoice(count, Logic.HEAL_POTIONS))
    end)

    it("rejuvenation potions: only the best one; five buttons in all", function()
        local Logic = load()
        local bag = { [2456] = 3, [18253] = 1 }
        local function count(id) return bag[id] end
        assert.same({ 18253 }, Logic.PotionChoice(count, Logic.REJUV_POTIONS, 1))
        bag = { [2456] = 3 }
        assert.same({ 2456 }, Logic.PotionChoice(count, Logic.REJUV_POTIONS, 1))
        local total = 0
        for _, group in ipairs(Logic.POTION_GROUPS) do total = total + group.max end
        assert.equal(total, Logic.POTION_BUTTONS)
        assert.equal(5, Logic.POTION_BUTTONS)
    end)

    it("both potion settings default to on and keep a saved false", function()
        local Logic = load()
        assert.is_true(Logic.Migrate({}).showPotions)
        assert.is_true(Logic.Migrate({}).showHealPotions)
        assert.is_true(Logic.Migrate({}).showRejuvPotions)
        assert.is_false(Logic.Migrate({ showRejuvPotions = false }).showRejuvPotions)
        assert.is_false(Logic.Migrate({ showPotions = false }).showPotions)
        assert.is_false(Logic.Migrate({ showHealPotions = false }).showHealPotions)
        local db = Logic.RestoreDefaults(Logic.Migrate({ showPotions = false, showHealPotions = false,
            showRejuvPotions = false }))
        assert.is_true(db.showRejuvPotions)
        assert.is_true(db.showPotions)
        assert.is_true(db.showHealPotions)
    end)
end)
