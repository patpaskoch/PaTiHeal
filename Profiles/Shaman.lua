-- PaTiHeal profile: Shaman. Only what matters on a party frame: your HoTs/shields on members and your dispels.
-- Self buffs and procs (Water Shield, Tidal Waves) belong to PaTiAuras, not here.
-- spellID = base/rank-1 ID; other ranks match by the name the client returns for it. An ID the client does
-- not know hides its entry. Status: IDs from classic/WotLK data, NOT yet confirmed in the Interface 16001
-- client — `/ph auras` lists what the client reports (PaTiAdmin/docs/WOW_API_COMPAT.md).
local _, ns = ...
ns.HealProfiles = ns.HealProfiles or {}

ns.HealProfiles.SHAMAN = {
    name = "Shaman",
    resurrect = 2008, -- Ancestral Spirit: a click on a dead member out of combat (owner 2026-10-17)
    auras = {
        { key = "EARTH_SHIELD", spellID = 974, showCount = true }, -- charges
        { key = "RIPTIDE", spellID = 61295 },
    },
    -- Offered in the click-casting list and fixed type slots. IDs/capabilities need confirmation via /ph auras.
    -- Blizzard filters the displayed auras; each button has a fixed learned spell.
    dispels = {
        { spellID = 526, types = { "Poison", "Disease" } },           -- Cure Toxins (WotLK) / Cure Poison; with
                                                                      -- 2870 known, Disease goes to 2870
        { spellID = 2870, types = { "Disease" } },                    -- Cure Disease (classic)
        { spellID = 51886, types = { "Poison", "Disease", "Curse" } }, -- Cleanse Spirit
    },
}
