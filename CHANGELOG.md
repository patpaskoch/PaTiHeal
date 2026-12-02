# Changelog

Format: `## [Unreleased]` / `## [x.y.z] - YYYY-MM-DD` with Added, Changed, Fixed, Removed, Known Issues.
History before this file: `git log`.

## [Unreleased]
### Added
- Freely select a mouse button (1–5) and optional Shift, Ctrl or Alt modifier, then the spell and rank.
  The compact editor replaces the nine fixed rows; all old bindings and ranks remain unchanged.
- Fixed clickable poison, disease, magic and curse slots beside each member's bars (only learned cleanses).
  Blizzard-managed aura slots render debuffs by type; readable-data fallback and manual Forever tests are required.
  Existing healing bindings remain unchanged.
- Rejuvenation potions (owner 2026-11-29): right of the healing potions, set a little apart, the best rejuvenation
  potion in your bags (Major before Minor). Setting "Show rejuvenation potions next to the Mana button". To fit the
  row, the Mana button and the potion buttons are now 28 px instead of 32 px tall.
- Healing potions (owner 2026-11-29): right of the mana potions, set a little apart, one button per kind of healing
  potion in your bags, the best first, at most two. Same rules as the mana potions (a click drinks exactly that
  potion; changes only out of combat). Setting "Show healing potions next to the Mana button".
- Mana potions (owner 2026-11-23): a toolbar row at the top inside the window holds the Mana button and, right of it,
  one button per kind of mana potion in your bags, the best first, at most two (owner 2026-11-29; one kind → one button). A click drinks exactly that potion; the
  count and the shared potion cooldown show on the icon. The buttons change only out of combat; a potion used up in
  combat stays grey until combat ends. Setting "Show mana potions next to the Mana button".
### Changed
- The Mana button moved from the header into that toolbar row inside the window (owner 2026-11-23); the rows start
  below it. It now shows a speech-bubble icon and the word "Mana", as tall as the potion buttons (28 px since 2026-11-29).
- You as the heal target no longer get a second row (owner 2026-11-07): your own row is already there. Out of combat
  the target row stays hidden while you target yourself. In combat WoW decides alone and cannot tell you apart from a
  friend, so there the row shows as before.
- Health and mana bars: the thin outline now has the bar's own colour, only darker (owner 2026-11-07), so you always
  see the edge and whether the bar is full. It follows the theme and the bar (red for a dead/offline member);
  2 px wide so it stands out.
- Health and mana bar are equally long (owner 2026-11-07): both end before the wider of the icon blocks on the right
  (your HoTs, the dispel icons). The heal target's mana bar still starts after its "TARGET" mark.
- The heal target row is only for someone outside your group (owner 2026-11-17): a group member already has a row,
  so out of combat the target row stays hidden while you target one (in combat WoW decides alone, as for you).
- The heal target row is set further apart from your group (owner 2026-11-17): 20 px instead of 12 px gap and a
  divider line across the row width between the target and your row.

### Added
- Locking or unlocking the window (••• menu, slash command or settings) now answers with a chat line,
  e.g. "Window locked." (PaTiShared, owner 2026-11-07).

### Fixed
- The heal-target row follows the dead/alive state of the new target on every target change (out of combat), so a dead target keeps the resurrection click and a living one the bound spells; the role lookup is existence-guarded (audit 2026-11-08).
- A click on an offline member cast the spell on you (owner 2026-10-19: "Healing Wave lands on me when the target
  is offline" — WoW's auto self-cast). Out of combat an offline member's frame now casts nothing; the tooltip says so.
  A member who goes offline during combat keeps the clicks until combat ends (WoW allows no click change in combat).

### Added
- Theme **Soft Fantasy** (PaTiShared, owner wish 2026-10-19): calm slate blue, grey and violet with a muted
  lavender accent — the fourth choice in the settings and in PaTiSuite.
- Mana message language (owner 2026-10-17: "more international"): the group line is in English by default ("Mana 23% –
  I need to drink soon"), so everyone in a random group understands it; Settings → Mana call → Message language →
  Interface language sends it as before. Saved as `manaLanguage` ("en" | "ui").
- The Mana button click also plays the voice emote `/oom` (owner 2026-10-17): everyone reads it in their own language
  and hears it; the chat line with the percentage stays. One click, both parts, same 5-second lock.
- Resurrect with a click (owner 2026-10-17): out of combat, the plain left click on a dead member casts the class
  profile's resurrection (Priest: Resurrection, Shaman: Ancestral Spirit; highest known rank); the other clicks keep
  their bindings, the row tooltip names it. Set out of combat when the dead state changes and again after combat.
  Paladin and Druid have no PaTiHeal profile yet, so nothing changes for them.
- Click dispel on the debuff icons (owner 2026-10-16): a click on a frame's debuff icons dispels that player — left
  click your main dispel (the known one that removes the most types), right click a second one that removes other
  types (priest: Dispel Magic / Abolish or Cure Disease). One secure button per frame, set up out of combat; in combat
  the icon area stays clickable even without an icon. Hidden when you know no dispel, with dispels switched off and
  in test mode.
- **Mana button** (owner 2026-10-14): a small "Mana" button in the header. One click sends one line to your group
  ("Mana 23% – I need to drink soon"; raid chat in a raid, never alone or in /say), at most once per 5 seconds. It
  lights up below a threshold you choose in Settings → Mana Call (never, 20–50 %, default 30 %); it never sends by
  itself. Can be hidden; hidden automatically without mana. Macro: `/click PaTiHealManaButton`. Test mode only prints
  the message.
- Themes (owner wish 2026-10-03): Settings → Window → Theme — Default (the PaTi look as before), WoForever (warm brown, gold/bronze) or Dracula (dark, purple/pink/cyan accents). Colours only; layout, secure buttons and behaviour are unchanged. Saved per character in this addon (`theme`, unknown values → Default); Restore Defaults returns to Default. PaTiSuite can switch all PaTi windows at once.
- **Heal target frame** (owner wish 2026-10-02): a fixed secure frame for your current target directly above your own
  frame (`PaTiHealTarget`, SecureUnitButtonTemplate, unit = "target"): name, level ("??" for boss/unknown, nothing
  when unreadable), health, mana, your HoTs/shields and dispellable debuffs, a small "Target" tag. The same click
  bindings as every frame (one click = exactly the assigned spell). Shown only for a friendly, living target
  (player or NPC); visibility, the shift of your frame and the window height come from WoW's secure state driver
  (`TargetFrame.lua`, `[@target,help,nodead]`), so they also follow target changes in combat. Without that driver
  (not yet confirmed in the Forever client) the frame updates only out of combat. No target: the window stays as
  compact as before; the height still follows the group (party rows now hang below your frame). Test mode shows a
  wounded NPC. The heal target never sends PaTiAlerts alerts. `/ph debug` reports the driver.
- Window settings (PaTiShared): panel opacity 30–100 % (default 75 %, the header stays opaque). The window registers
  itself for the optional PaTiSuite control panel, which shows/hides it with this addon's own rules. (Snapping to
  other PaTi windows was tried and removed again: it did not work in the client.)
- Optional PaTiAlerts report: party members with a debuff you can dispel (note), only while the dispel display is on.
  A state, not a decision. Nothing changes without PaTiAlerts; while it is installed, a collapsed window keeps scanning.
- AddOns list icon from the PaTiSuite icon set (`Media/icon.tga`, `## IconTexture`); platform images in `assets/`.
- MIT license (`LICENSE`, not part of the release zip).
- Scale setting (80–150 %); changed in combat it is applied after combat (the window holds secure rows).
- Click casting for nine combinations (left, right, middle; Shift/Ctrl/Alt + left/right), chosen per dropdown with spell icons.
- Header menu (•••): Settings, Lock/Unlock, Collapse/Expand, Test Mode, Hide.
- Settings modal with language choice (Automatic, English, Deutsch, 简体中文, 繁體中文, 한국어) and window lock; ESC closes it.
- `/ph settings`; `/ph debug` also shows the PaTiShared UI version.
- Spell rank per click binding in its own column (Click · Spell · Rank; "Highest" = always the highest known rank, as before); needs a client that lists ranks.
- Dispellable debuffs: up to two small icons per party frame, coloured by debuff type (display only; can be switched off).
- Menus and dropdowns: roomier rows with an icon or dot in front (PaTiShared 0.2.0).
- HoTs & shields on the party frames: your own (filter HELPFUL|PLAYER) Earth Shield and Riptide (Shaman) or
  Renew, Power Word: Shield and Prayer of Mending (Priest), with charges and remaining time; up to three icons,
  right of the health bar (default) or in the bottom line. Settings section "HoTs & shields": each aura on/off,
  timers, charges, position. Class profiles in `Profiles/`; spell IDs are not yet confirmed in this client.
- Click dispel: your class's dispel spells are in the click-casting list; a "Click dispel" note explains it.
  No combination is preset.
- `/ph auras` lists what the client reports for the profile's spell IDs.
- English UI texts; German translation. Chinese and Korean fall back to English except for shared menu texts.
### Changed
- Mana message shorter (owner 2026-10-18): "Low on mana (23%)" instead of "Mana 23% – I need to drink soon"
  (German: "Wenig Mana (23 %)"); without a readable percentage just "Low on mana".
- Heal target and tank no longer look alike (owner 2026-10-18): the accent stripe and accent colour are only the
  tank's (stripe a little wider); the heal target keeps its own panel with an outline on all four sides and a neutral
  "TARGET" mark.
- In a group the tank's row moves to the top, above yours, then the others (owner 2026-10-14). Only a role WoW
  assigned counts (no guessing); the order changes out of combat (roster or role check), the rows' clicks stay.
- Health and mana bars get a lighter background for the missing part and a thin outline (owner 2026-10-14): you see
  at a glance where a full bar ends and when to stop healing. Kept subtle (owner 2026-10-16): the theme's light
  Border colour and a half-transparent PanelHover track.
- Click-casting rows use PaTiShared's spell field (owner 2026-10-07: same as PaTiRota/PaTiAuras): type a spell name
  or ID + Enter, drag a spell from the spellbook, or pick it from the small arrow inside the name field (your heal spells); rank as before.
- Heal target set apart from your group (owner wish 2026-10-03, visual only): its own subtle panel (other shade,
  outline, thin accent stripe), the "TARGET" mark in the accent colour and 12 px instead of 4 px to your own frame.
  Plain textures of the target frame itself — no new frame, no attribute, nothing new in the secure driver (only the
  value of its existing gap). Without a friendly target nothing of it remains and your frame moves up as before.
- Diagnostics (hardening 2026-10-02): errors that are caught so the addon keeps running are no longer silent — the debug command shows the last caught error per source (no chat spam, nothing saved).
- AddOns list description in English with a German translation (`## Notes-deDE`); README rewritten for players
  (features, installation, first steps, commands, known limitations).
- `/ph` alone shows/hides the window; new `/ph reset` (position, blocked in combat) and `/ph version`.
- Party frames: only the name (in class colour) and health in percent; the class is in the unit tooltip.
  Tanks get an accent stripe on the left edge instead of "(Tank)". Secret health values are shown raw, never calculated.
- Restore Defaults keeps your click bindings, ranks, position and collapsed state; it resets language, lock,
  dispel display and the HoT settings.
- Settings modal moved to `Settings.lua` (no behaviour change).
- Health, power, connection and aura events repaint only the affected frame.
- New PaTiShared look: flat dark window, TEST badge instead of the yellow test label; the window moves by its header.
- Settings are no longer shown inside the party window.
- The saved click binding of 0.6.0 is converted automatically (SavedVariables schema 2).
- A binding whose spell is currently unknown is kept and applied again when the spell is available (0.6.0 deleted it).
### Fixed
- The unit tooltip of a frame showed the player who sat there before the rows were re-ordered (tank on top, owner
  2026-10-14); it now always shows the player on that frame.
- Heal target: Lua error "RestrictedFrames.lua:478: Invalid relative frame handle" (owner, Forever client) when the
  secure driver registered or a friendly target was selected. The restricted snippet anchored your row to the PaTiHeal
  window and resized it — the window is no protected frame. Now your row hangs on the target row (its top while
  hidden, below it while shown) and the snippet only shows/hides and anchors the two secure rows. The window height
  follows out of combat (target change, end of combat); in combat the bottom row can stick out or a gap remain until
  combat ends. The out-of-combat layout uses the driver's own condition (`SecureCmdOptionParse`).
- Hardening: a broken SavedVariables save (not a table, a broken schema or scale) no longer breaks the login; only the broken value is replaced, every valid setting (also `false`) stays, and the migration is idempotent (tests/robustness_spec.lua).
- The window kept the height of five frames when solo or in a small group (owner 2026-10-02): it is now only as
  tall as the members that are there (up to the last one; a gap stays rather than cutting a frame off). Changed out
  of combat only, like the rows: a member joining in combat appears at once and the window grows after combat.
- Dispellable debuffs are no longer re-read on every health/power event of a party member (only on aura,
  connection and flag changes).
- Secret values: name, health, mana, power type and the offline/dead flags are now checked for secrecy before any
  nil test or comparison (`Logic.ValueOr`, `Logic.Flag`); the dispel scan checks the debuff name before its nil test.
- Changing the click binding left the previous binding active (stale secure attributes).
- Party rows were shown/hidden in combat (blocked action); rows now follow their unit via RegisterUnitWatch.
- The window could jump after /reload because the saved anchor was not restored.
### Removed
- Healing Rain from the click-casting list (ground-targeted, cannot be cast on a clicked unit) and the second
  2061 entry labelled Greater Heal (2061 is Flash Heal; Greater Heal returns once its ID is confirmed in this client).
- Gear, chevron and close buttons in the header (replaced by the ••• menu).
### Known Issues
- The automatic window height (2026-10-02) is not tested in game yet (PT-HEAL-057–059, 079).
- Owner-tested in game before ranks/dispels: bindings, migration, settings, language. Ranks, dispel icons, HoTs &
  shields and click dispel not yet tested in game; the HELPFUL|PLAYER filter is assumed to work in this client.
