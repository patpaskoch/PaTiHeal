# Ingame Testing – PaTiHeal

World of Warcraft: Forever
Interface: 16001

Diese Datei dokumentiert ausschließlich Tests im echten WoW-Client.

Automatisierte Tests, CI und Code Review zählen NICHT als Ingame-Verifikation.
Regeln und Eintragen von Ergebnissen: [PaTiAdmin/docs/TESTING.md](https://github.com/patpaskoch/PaTiAdmin/blob/main/docs/TESTING.md#in-game-test-files).

Die Bestätigungen vom 2026-09-28 stammen aus einem Build vor HoTs/Schilden, Dispels und Größe; beim nächsten
Fresh-Install-Test (PT-HEAL-001) werden sie ohnehin mitgeprüft.

## Legende

- [ ] offen / noch nicht bestätigt
- [x] vom Owner im echten Client bestätigt
- ❌ FAIL = im echten Client fehlgeschlagen
- 🔧 FIX IMPLEMENTED = Codefix vorhanden, Retest noch offen
- ✅ VERIFIED = erfolgreich im echten Client bestätigt
- MANUAL RETEST REQUIRED = erneuter Test notwendig

## Installation / Laden

- [x] PT-HEAL-001 Fresh Install aus dem Release-ZIP: genau ein Ordner `PaTiHeal/`, Addon lädt allein
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-002 PaTiHeal erscheint in der AddOn-Liste mit Beschreibung
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-003 Icon in der AddOn-Liste korrekt, keine weiße oder fehlende Textur
  - ✅ VERIFIED 2026-10-02
  - Owner: die Icons erscheinen im Spiel in der AddOn-Liste korrekt.
- [x] PT-HEAL-004 Login ohne Lua-Fehler
  - ✅ VERIFIED 2026-09-28
- [x] PT-HEAL-005 `/reload` ohne Lua-Fehler
  - ✅ VERIFIED 2026-10-03
  - Owner: nach `/reload` kommt keine Lua-Fehlermeldung mehr (auch nicht der frühere Heal-Ziel-Fehler).

## Fenster

- [x] PT-HEAL-010 `/ph` bzw. `/patiheal` blendet das Fenster ein und aus; `/ph show`, `/ph hide`
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-011 Fenster am Header verschieben (entsperrt)
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-012 Position bleibt nach `/reload`
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-013 Lock/Unlock (••• und `/ph lock` / `unlock`): gesperrt nicht verschiebbar
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-014 Größe (Scale) wirkt; im Kampf geändert → erst nach dem Kampf angewendet
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-015 Einstellungen öffnen (`/ph settings` und •••) und speichern
  - ✅ VERIFIED 2026-09-28
- ~~PT-HEAL-016 Collapse/Expand über •••, Zustand bleibt nach `/reload`~~
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
  - RETIRED 2026-11-29 – Owner: Einklappen/Ausklappen nicht mehr im •••-Menü, nur über den Pfeil oben rechts (seit 2026-11-25); geprüft durch PT-SUITE-170
- [x] PT-HEAL-017 Test Mode `/ph test` zeigt Beispielrahmen; Klicks im Test Mode zaubern nichts
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-018 Panel-Deckkraft 30–100 %: nur der Hintergrund ändert sich, Balken und Texte bleiben
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-019 Keine Einrast-Einstellung mehr, Fenster frei verschiebbar
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-020 `/ph reset` setzt die Position zurück
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-021 `/ph spells` listet bekannte Heilzauber mit ID; `/ph auras` listet HoT-, Schild- und Dispel-Zauber
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-165 Einstellungen passen auf den Bildschirm: Titel und Knöpfe unten immer sichtbar, Inhalt mit dem Mausrad
  scrollbar (dünner Balken rechts), öffnet oben; „Befehle“ eingeklappt, Klick auf „BEFEHLE +“ klappt auf/zu;
  Dropdowns und Zauberfelder funktionieren auch nach dem Scrollen (gilt für die Einstellungen aller PaTi-Addons)
  - Owner 2026-10-16: Einstellungen zu groß, oben und unten abgeschnitten → scrollbar, Befehle eingeklappt
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-166 Außerhalb des Kampfes: Linksklick auf ein totes Gruppenmitglied wirkt die Wiederbelebung (Priester:
  Auferstehung, Schamane: Geist der Ahnen) auf genau diesen Spieler; Tooltip zeigt „Linksklick: … (tot, außerhalb des
  Kampfes)“; Shift-/Rechtsklick usw. wirken weiter ihre Zauber
  - Owner 2026-10-17: Klick auf einen Toten soll den Rez wirken
  - ✅ VERIFIED 2026-10-17
  - Owner: „das rezzen von toten … funktioniert wie ne eins“
- [x] PT-HEAL-167 Spieler stirbt im Kampf: nach dem Kampf wirkt der Linksklick die Wiederbelebung ohne `/reload`;
  wiederbelebt → Linksklick heilt wieder; als Geist (freigelassen) ebenso; kein Lua-Fehler, kein „Aktion blockiert“
  - ✅ VERIFIED 2026-10-18
  - Owner: in der Abhak-Liste als „Geht“ markiert
- [x] PT-HEAL-168 Tank oben (Reihenfolge geändert) und ein anderer Toter: der Rez trifft den Spieler, den man anklickt
  - 🔧 FIX IMPLEMENTED 2026-10-16
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-10-18
  - Owner: in der Abhak-Liste als „Geht“ markiert
- [x] PT-HEAL-172 Außerhalb des Kampfes: ein Mitglied ist offline — Klick (alle Kombinationen) auf seinen Rahmen wirkt
  nichts, nichts landet bei dir; Tooltip „Offline: Klicks zaubern nichts“; wieder online → der Klick heilt ihn wieder
  - ❌ FAIL 2026-10-19 (Owner: „Welle der Heilung geht auf mich, wenn das Ziel offline ist“)
  - 🔧 FIX IMPLEMENTED 2026-10-19 (offline: keine Klick-Zauber, außerhalb des Kampfes gesetzt)
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-173 Außerhalb des Kampfes: ein totes Ziel anvisieren, dann ein lebendes (und zurück) — die Heilziel-Zeile benutzt jeweils die passende Klickbelegung (tot = Wiederbeleben, lebend = deine Zauber) (Fix 2026-11-08)
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.

## SavedVariables

- [x] PT-HEAL-030 Einstellungen (Klickbelegung, HoTs, Größe, Sprache) bleiben nach `/reload`
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-031 Einstellungen bleiben nach Relog
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-032 Update mit alten Einstellungen: bisherige Klickbelegung wird übernommen
  - ✅ VERIFIED 2026-09-28
- [x] PT-HEAL-033 „Standard wiederherstellen“ behält Klickbelegung und Position
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).

## Sprachen

- [x] PT-HEAL-040 deDE: alle Texte deutsch
  - ✅ VERIFIED 2026-11-07
  - Owner: auf der Ingame-Test-Seite „Geht“ (2026-11-07).
- [x] PT-HEAL-041 Sprachwahl in den Einstellungen gilt nach `/reload`
  - ✅ VERIFIED 2026-09-28
- [x] PT-HEAL-042 zhCN/zhTW/koKR: Englisch als Rückfall, keine Schlüsselnamen oder Kästchen
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-043 Keine abgeschnittenen wichtigen Texte (deDE), auch in der Klickbelegung
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.

## Party Frames

- [x] PT-HEAL-050 Spieler und party1–4 sichtbar, Name in Klassenfarbe
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-051 Leben in Prozent aktualisiert sich
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-052 Mana aktualisiert sich
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [ ] PT-HEAL-053 Tank hat den Akzentstreifen
- [ ] PT-HEAL-054 Mitglied tritt bei / verlässt die Gruppe (auch im Kampf: Rahmen stimmen spätestens nach dem Kampf)
- [ ] PT-HEAL-055 Offline-Mitglied wird als offline angezeigt
- [ ] PT-HEAL-056 Totes Mitglied wird als tot angezeigt
- [x] PT-HEAL-057 Solo: Fenster nur so hoch wie der eigene Rahmen, kein Leerraum darunter
  - ❌ FAIL 2026-10-02
  - Solo nur der eigene Balken, das Fenster blieb aber so hoch wie für fünf Rahmen.
  - 🔧 FIX IMPLEMENTED 2026-10-02
  - Höhe folgt den vorhandenen Gruppenmitgliedern (`Logic.RowCount`), außerhalb des Kampfes.
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-058 Gruppe mit 2, 3 und 5: Fenster wächst und schrumpft mit, kein Rahmen abgeschnitten
- [x] PT-HEAL-059 Beitritt/Verlassen im Kampf: Rahmen erscheint/verschwindet, die Höhe passt sich nach dem Kampf
  an; kein Lua-Fehler, kein ADDON_ACTION_BLOCKED
  - ✅ VERIFIED 2026-11-24
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-079 Test Mode zeigt weiterhin alle fünf Beispielrahmen in voller Höhe; Einklappen = nur Header
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [x] PT-HEAL-154 Lebens- und Manabalken mit hellerem Hintergrund und dünnem Rahmen: auch bei fast vollem Leben/Mana
  sieht man, wo „voll“ ist (in allen drei Themes, auch beim Heal-Ziel)
  - Owner 2026-10-14: im schwarzen Balken nicht erkennbar, wann das Leben voll ist → Rahmen + heller Hintergrund
  - 🔧 FIX IMPLEMENTED 2026-10-14
  - Owner 2026-10-14: Rahmen auch für Mana → 🔧 FIX IMPLEMENTED 2026-10-14
  - Owner 2026-10-16: zu viele, zu kräftige Rahmen → dezenter (helle Rahmenfarbe, halb durchsichtiger Hintergrund)
  - 🔧 FIX IMPLEMENTED 2026-10-16
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-11-08
  - Owner: auf der Testseite mit „Geht“ bestätigt.
  - Rahmenfarbe ab 2026-11-07: siehe PT-HEAL-180 (der Hintergrund bleibt Teil dieses Tests)
- [ ] PT-HEAL-180 Rahmen der Lebens- und Manabalken in der Balkenfarbe, etwas dunkler: immer sichtbar, man sieht,
  ob der Balken voll ist — in allen vier Themes (Theme im Spiel umschalten), auch beim Heal-Ziel und bei einem
  toten/offline Mitglied (dann roter Balken mit dunkelrotem Rahmen)
  - Owner 2026-11-07: Rahmen in der Balkenfarbe, nur etwas dunkler, je Theme passend
  - 🔧 FIX IMPLEMENTED 2026-11-07
  - Owner 2026-11-07: Rahmen noch besser sichtbar → 2 px statt 1 px
  - 🔧 FIX IMPLEMENTED 2026-11-07
  - MANUAL RETEST REQUIRED
  - Owner 2026-11-07 (Teilbefund): „passt alles“ — Rahmen in Balkenfarbe sichtbar (2 px); alle vier Themes und tot/offline noch offen.
- [x] PT-HEAL-155 In der Gruppe mit zugewiesenem Tank: Tank-Rahmen ganz oben, darunter du, dann die anderen; Klick-Heilung
  heilt auf jedem Rahmen genau den angezeigten Spieler; ohne Rollen bleibt die Reihenfolge (du oben); `/ph test`: Tank oben
  - Owner 2026-10-14: Wunsch Tank ganz oben
  - 🔧 FIX IMPLEMENTED 2026-10-14
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [ ] PT-HEAL-176 Lebens- und Manabalken gleich lang mit gemeinsamer rechter Kante — HoTs rechts und HoTs unten,
  mit und ohne Bann-Symbole; Heal-Ziel: Manabalken beginnt nach „ZIEL“, endet wie der Lebensbalken; nichts überlappt
  - Owner 2026-11-07: Lebens- und Manabalken sollen gleich lang sein
  - 🔧 FIX IMPLEMENTED 2026-11-07
  - MANUAL RETEST REQUIRED
  - Owner 2026-11-07 (Teilbefund): „passt alles“ — Balken gleich lang; HoTs unten, Bann-Symbole und Heal-Ziel noch offen.

## Click Healing

Jeweils: Zauber landet auf der angeklickten Einheit, das eigene Ziel ändert sich nicht unerwartet, gewählter Rang.

- [x] PT-HEAL-060 Linksklick zaubert den gewählten Zauber
  - ✅ VERIFIED 2026-09-28
- [x] PT-HEAL-061 Rechtsklick
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [x] PT-HEAL-062 Mittelklick
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [ ] PT-HEAL-063 Shift + Linksklick
- [x] PT-HEAL-064 Shift + Rechtsklick
  - ✅ VERIFIED 2026-09-28
- [ ] PT-HEAL-065 Strg + Linksklick
- [ ] PT-HEAL-066 Strg + Rechtsklick
- [ ] PT-HEAL-067 Alt + Linksklick
- [ ] PT-HEAL-068 Alt + Rechtsklick
- [x] PT-HEAL-069 Rangwahl: gewählter Rang wird gezaubert (nicht immer der höchste)
  - ✅ VERIFIED 2026-11-10
  - Owner: Testseite „Geht“
- [ ] PT-HEAL-070 Klick-Heilung umstellen, Schritt für Schritt: 1. PaTiHeal ••• → Einstellungen → Klick-Heilung. 2.
  Bei „Shift + Linksklick“ einen Heilzauber auswählen. 3. Bei „Strg + Linksklick“ die Auswahl leeren. 4. Shift
  gedrückt halten und auf deinen eigenen Balken klicken → der Zauber kommt. 5. Strg gedrückt halten und auf deinen
  Balken klicken → nichts passiert
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
  - Owner 2026-11-24: auf der Testseite „Verstehe ich nicht“ → in einfachen Schritten neu formuliert.
- [x] PT-HEAL-071 Belegung im Kampf geändert → gilt nach dem Kampf
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-072 Linksklick auf den eigenen Spielerframe führt den konfigurierten Heal aus
  - ✅ VERIFIED 2026-09-30
  - Nur Linksklick auf den eigenen Frame bestätigt (nicht party1–4, keine anderen Kombinationen).
- [x] PT-HEAL-161 In der Instanz im Kampf: Klick auf einen Gruppenrahmen (party1–4) heilt genau den angeklickten Spieler
  - Owner 2026-10-14: in der Instanz mit Klick-Heilung Gruppenmitglieder geheilt
  - ✅ VERIFIED 2026-10-14

- [x] PT-HEAL-153 Einstellungen → Klick-Heilung: jede Zeile hat Icon, Namensfeld, Pfeil-Knopf und Rang; Zauber eintippen + Enter,
  aus dem Zauberbuch ziehen oder über den Pfeil-Knopf auswählen; leeren + Enter entfernt die Belegung; Rang nur bei
  mehreren Rängen aktiv; der Klick auf einen Gruppenbalken wirkt danach genau diesen Zauber (außerhalb des Kampfs)
  - 🔧 FIX IMPLEMENTED 2026-10-07 (Owner-Wunsch: gleiche Zauber-Eingabe wie in PaTiRota/PaTiAuras)
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.

## HoTs / Shields

Jeweils: erscheint nur bei eigenem Cast, Timer, Aufladungen (falls vorhanden), verschwindet, Position rechts/unten.

- [ ] PT-HEAL-080 Schamane: Erdschild mit Aufladungen
- [ ] PT-HEAL-081 Schamane: Springflut (Riptide) mit Timer
- [ ] PT-HEAL-082 Priester: Erneuerung (Renew) mit Timer
- [ ] PT-HEAL-083 Priester: Machtwort: Schild mit Timer
- [ ] PT-HEAL-084 Priester: Gebet der Besserung mit Aufladungen
- [ ] PT-HEAL-085 HoT/Schild eines anderen Heilers erscheint nicht
- [ ] PT-HEAL-086 Einstellung „rechts vom Lebensbalken“ / „unter dem Lebensbalken“ wirkt
- [ ] PT-HEAL-087 Einzelne Auren abschaltbar; Timer- und Aufladungs-Schalter wirken

- [ ] PT-HEAL-203 Klickbelegung: Maustaste 4 und 5 einzeln und mit Shift/Strg/Alt auswählen, Zauber und Rang wählen;
  auf Gruppen- und Zielrahmen im und außerhalb des Kampfes genau diesen Zauber wirken, ohne Zielwechsel.
- [ ] PT-HEAL-204 Alte Belegungen nach Update unverändert; eine neue Belegung ändern/löschen, danach `/reload`;
  kein alter Zauber beim gelöschten Klick. Testmodus und Offline-Regel gelten auch für Taste 4/5.
- [ ] PT-HEAL-205 Deutsche und englische Klickbelegung: Taste/Modifikator wechseln, Zauberfeld zeigt den richtigen
  Zauber und Rang; kein Überschreiben anderer Kombinationen, Dropdowns passen auf den Bildschirm.

## Dispels

- [ ] PT-HEAL-090 Bannbarer Debuff erscheint als kleines Icon am Mitglied
- [ ] PT-HEAL-091 Icon-Farbe entspricht dem Typ (Magie, Krankheit, Gift, Fluch)
- [ ] PT-HEAL-092 Schalter „bannbare Debuffs“ aus → keine Icons
- [ ] PT-HEAL-093 Klick-Reinigen: Dispel-Zauber auf einer Kombination entfernt den Debuff am angeklickten Mitglied
- [ ] PT-HEAL-094 Mit PaTiAlerts: Mitglied mit bannbarem Debuff erscheint dort (Hinweis), nach dem Bannen weg
- [ ] PT-HEAL-162 Klick auf das Debuff-Icon eines Mitglieds: Linksklick wirkt deinen Haupt-Reinigungszauber genau auf
  diesen Spieler, Debuff weg; Tooltip zeigt Debuff-Typ und „Linksklick: …“; jedes Typsymbol hat seinen eigenen Zauber
  - Owner 2026-10-16: Wunsch, direkt aufs Icon zu klicken statt Alt-Klick
  - 🔧 FIX IMPLEMENTED 2026-10-16
  - MANUAL RETEST REQUIRED
- [ ] PT-HEAL-163 Im Kampf: Icon-Klick reinigt, kein Lua-Fehler, kein `ADDON_ACTION_BLOCKED`; nach Tank-oben-Umsortierung
  trifft der Klick den Spieler, auf dessen Rahmen das Icon ist; ohne Debuff bleibt der bekannte Zauber gedimmt
  - MANUAL RETEST REQUIRED
- [ ] PT-HEAL-164 Ohne bekannten Reinigungszauber, mit „Bannbare Debuffs anzeigen“ aus oder im Testmodus: Icon-Bereich nicht
  klickbar (Klick heilt wie sonst auf dem Rahmen bzw. zeigt den Icon-Tooltip)
  - MANUAL RETEST REQUIRED
  - Owner 2026-11-21: auf der Testseite „Kann ich nicht testen“ (ohne Grund).

- [ ] PT-HEAL-199 Schamane: Gift und Krankheit haben feste getrennte Positionen; gleichzeitig aktive Debuffs zeigen beide
  Icons; nur erlernte Reinigungszauber werden angeboten; jeweils Linksklick auf das richtige Symbol.
- [ ] PT-HEAL-200 Im Kampf: Blizzard zeichnet beide Debuff-Typen live, nach Reinigen verschwinden die aktiven Icons
  sofort; `/ph debug` zeigt verwaltete Zeilen; keine Lua-Fehler, kein ADDON_ACTION_BLOCKED.
- [ ] PT-HEAL-201 Priester: Magie- und Krankheits-Slot; Testmodus ohne Cast; HoTs rechts/unten überlappen nicht;
  nach Tank-Umsortierung und Zielwechsel folgt die Aura-Anzeige der Unit. Schalter im Kampf erst danach wirksam.
- [ ] PT-HEAL-202 Offline/tot außerhalb des Kampfes: keine Dispel-Klicks; nach Wiederverbindung funktionieren sie wieder.
- [ ] PT-HEAL-206 Im Kampf Linksklick genau auf ein **aktives** (von Blizzard gezeichnetes) Debuff-Symbol: der Zauber wird
  gewirkt, kein Aura-Tooltip statt Klick. Schlägt das fehl: das Symbol fängt den Klick ab (Review M1, Ebenen tauschen).
- [ ] PT-HEAL-207 Schamane, der nur Gift heilen (526) kennt: Gift- **und** Krankheits-Symbol werden angeboten; mit Krankheit
  heilen (2870) wirkt das Krankheits-Symbol 2870.

## Heal-Ziel (Target-Balken)

Neu 2026-10-02: ein fester Secure-Balken für dein aktuelles Ziel direkt über deinem eigenen Balken. Sichtbarkeit im Kampf
über WoWs Secure State Driver (noch nicht im Forever-Client bestätigt, `/ph debug` zeigt „driver yes/no“).

- [x] PT-HEAL-130 `/ph debug`: Zeile „heal target: RegisterStateDriver … driver …“ (Ausgabe melden)
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-131 Freundlicher NPC als Ziel: Ziel-Balken erscheint über deinem Balken mit „Ziel“, Name, St. (Level),
  Leben in %; Fenster genau eine Zeile höher, nichts abgeschnitten
  - ❌ FAIL 2026-10-03
  - Owner: Lua-Fehler „RestrictedFrames.lua:478: Invalid relative frame handle“ beim Registrieren des Treibers und
    beim Anvisieren eines freundlichen Ziels (state-healtarget = show).
  - 🔧 FIX IMPLEMENTED 2026-10-03
  - Der Secure-Snippet verankert die Spielerzeile jetzt am Ziel-Balken statt am (ungeschützten) Fenster und ändert
    die Fensterhöhe nicht mehr; die Höhe folgt außerhalb des Kampfes.
  - MANUAL RETEST REQUIRED
  - ✅ VERIFIED 2026-10-03
  - Owner: freundliches Ziel → der Ziel-Balken erscheint mit eigener Fläche über dem eigenen Balken.
- [x] PT-HEAL-132 Fremder freundlicher Spieler als Ziel: Balken erscheint, Name in Klassenfarbe, Mana falls vorhanden
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-133 Gruppenmitglied (oder du selbst) als Ziel: Balken erscheint zusätzlich, beide Balken zeigen dasselbe
- [x] PT-HEAL-134 Gegner als Ziel: kein Ziel-Balken; kein Ziel: kein Ziel-Balken, Fenster so kompakt wie vorher
  - ✅ VERIFIED 2026-10-04
  - Owner: bei einem Gegner als Ziel erscheint kein Ziel-Balken.
- [x] PT-HEAL-135 Totes freundliches Ziel: kein Ziel-Balken
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-136 Ziel wechseln (freundlich → Gegner → freundlich) außerhalb des Kampfes: Balken und Höhe folgen sofort
  - ✅ VERIFIED 2026-10-04
  - Owner: das Wechseln (freundlich / Gegner / kein Ziel) außerhalb des Kampfes funktioniert.
- [ ] PT-HEAL-137 Ziel wechseln im Kampf: Balken erscheint/verschwindet, dein Balken und die Gruppe rücken mit (die
  Fensterhöhe folgt erst nach dem Kampf — bis dahin darf die unterste Zeile überstehen bzw. Leerraum bleiben); kein
  Lua-Fehler, kein `ADDON_ACTION_BLOCKED`
  - Owner 2026-10-03: Zielwechsel im Kampf ohne Fehler (Teilbeobachtung; Mitrücken und Höhe nach dem Kampf noch offen).
- [x] PT-HEAL-138 Linksklick auf den Ziel-Balken wirkt genau den Zauber der Linksklick-Belegung auf das Ziel
  - ✅ VERIFIED 2026-10-04
  - Owner: Linksklick auf den Ziel-Balken wirkt den Zauber der Linksklick-Belegung auf das freundliche Ziel.
- [ ] PT-HEAL-139 Ein freundliches Ziel anklicken (z. B. einen anderen Spieler), damit oben der Ziel-Balken erscheint. Dann mit gedrückter Shift-, Strg- und Alt-Taste auf diesen Ziel-Balken klicken: jedes Mal kommt genau der Zauber, den du in Einstellungen → Klick-Heilung für diese Taste eingestellt hast
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
- [ ] PT-HEAL-140 Eigener HoT/Schild auf dem Ziel (z. B. Springflut / Erneuerung) erscheint mit Restzeit
- [ ] PT-HEAL-141 Bannbarer Debuff auf dem Ziel erscheint als Icon (falls testbar)
  - Owner 2026-11-21: auf der Testseite „Kann ich nicht testen“ (ohne Grund).
- [ ] PT-HEAL-142 Ziel-Balken, Stufe hinter dem Namen: bei einem normalen Spieler oder NPC steht seine Stufe (z. B. „· St. 12“); bei einem Boss oder einem viel höheren Ziel steht „??“
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
- [x] PT-HEAL-143 `/reload` mit freundlichem Ziel: Balken sofort richtig; Test Mode zeigt „Verwundeter Soldat · St. 42“
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-144 Fensterhöhe: allein, in einer 3er- und in einer 5er-Gruppe das PaTiHeal-Fenster je einmal ohne Ziel und einmal mit freundlichem Ziel anschauen – unten ist nichts abgeschnitten und kein großer leerer Platz
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
- [x] PT-HEAL-145 Einklappen: nur Header, auch mit Ziel; Ausklappen: alles wieder da
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-146 `taint.log` ohne PaTiHeal-Eintrag nach Zielwechseln im Kampf
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-147 Ziel-Balken erzeugt keine PaTiAlerts-Meldung (bannbarer Debuff am NPC-Ziel)
- [x] PT-HEAL-148 Ziel-Balken wirkt als eigener Bereich: eigene Fläche mit Rahmen rundum, OHNE farbigen Streifen, „ZIEL“
  in weißer Schrift, sichtbar größerer Abstand (12 px) zu deinem Balken; Name, Stufe, Leben, Mana, HoTs, Debuffs unverändert;
  der farbige Streifen links (etwas breiter) gibt es nur noch beim Tank – Ziel und Tank sind klar zu unterscheiden
  - Owner 2026-10-18: Ziel und Tank sehen sich zu ähnlich → Akzentstreifen nur noch beim Tank
  - 🔧 FIX IMPLEMENTED 2026-10-18
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-149 Kein freundliches Ziel: keine Fläche, kein „ZIEL“, kein Leerraum über deinem Balken (solo und in der
  Gruppe, auch nach `/reload`)
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-150 Test Mode: „Verwundeter Soldat · St. 42“ steht im abgesetzten Ziel-Bereich; Fenster nicht abgeschnitten
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-151 Ziel wechseln (freundliches Ziel anklicken, dann ins Leere klicken), einmal außerhalb und einmal im Kampf: der Ziel-Bereich oben erscheint und verschwindet mit; keine rote Fehlermeldung; Klicks auf den Ziel-Balken heilen wie vorher
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
- [x] PT-HEAL-152 Ziel-Bereich in allen drei Themes: Default subtil, WoForever warm mit Bronze-/Goldrahmen, Dracula dunkel
  mit Lila-Akzent; Abstand und Größe in allen Themes gleich
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-174 Außerhalb des Kampfes: dich selbst anvisieren → keine Ziel-Zeile, keine Lücke über deiner Zeile,
  Fenster nicht höher; ein Mitglied oder freundlicher NPC als Ziel → Ziel-Zeile wie bisher
  - Owner 2026-11-07: sich selbst als Ziel anzuzeigen ergibt keinen Sinn
  - 🔧 FIX IMPLEMENTED 2026-11-07
  - ✅ VERIFIED 2026-11-07
  - Owner: „passt alles“ — sich selbst anvisiert, keine Ziel-Zeile.
- [ ] PT-HEAL-175 Dich selbst anvisiert in den Kampf gehen (Ziel-Zeile erscheint bei Kampfbeginn), im Kampf auf ein
  Gruppenmitglied wechseln → seine Ziel-Zeile ist da und heilt per Klick; kein Lua-Fehler, kein ADDON_ACTION_BLOCKED;
  nach dem Kampf mit dir als Ziel verschwindet die Zeile wieder
  - 🔧 FIX IMPLEMENTED 2026-11-07
  - MANUAL RETEST REQUIRED
- [ ] PT-HEAL-178 Außerhalb des Kampfes: ein Gruppenmitglied anvisieren → keine Ziel-Zeile, keine Lücke, Fenster nicht
  höher; einen Spieler außerhalb der Gruppe oder einen freundlichen NPC anvisieren → Ziel-Zeile erscheint
  - Owner 2026-11-17: nur Ziele anzeigen, die nicht in der Gruppe sind
  - 🔧 FIX IMPLEMENTED 2026-11-17
  - MANUAL RETEST REQUIRED
- [ ] PT-HEAL-179 Ziel-Zeile ist klar vom Team getrennt: größerer Abstand und Trennlinie über die ganze Breite zwischen
  Ziel und deiner Zeile; Linie verschwindet mit der Ziel-Zeile; in allen Themes gut sichtbar, nichts überlappt
  - Owner 2026-11-17: Ziel sollte deutlicher getrennt sein, damit man sieht, dass es die Ziel-Zeile ist, nicht das Team
  - 🔧 FIX IMPLEMENTED 2026-11-17
  - MANUAL RETEST REQUIRED

## Mana-Knopf

- [x] PT-HEAL-156 Knopf „Mana“ im Fensterkopf links neben •••; Tooltip zeigt Erklärung, dein Mana in % und das Makro;
  bei einer Klasse ohne Mana (Krieger, Schurke) kein Knopf; Einstellungen → Mana-Meldung → aus: Knopf weg
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-157 In der Gruppe: ein Klick = genau eine Zeile im Gruppenchat („Mana 23 % – muss gleich trinken“);
  zweiter Klick innerhalb von 5 Sekunden sendet nichts; allein: Hinweis „keine Gruppe“, nichts gesendet
  - Owner 2026-10-17: Mana-Knopf funktioniert, Zeile kommt im Gruppenchat an; der Text soll internationaler werden
    (PT-HEAL-169). 5-Sekunden-Sperre und „allein“ noch nicht getestet → offen
  - ✅ VERIFIED 2026-10-18
  - Owner: in der Abhak-Liste als „Geht“ markiert
- [ ] PT-HEAL-158 Im Kampf auf den Knopf „Mana“ oben im PaTiHeal-Fenster klicken: im Chat erscheint „Wenig Mana (xx %)“ mit deiner Zahl; keine rote Fehlermeldung. Fehlt die Zahl, bitte melden
  - Owner 2026-11-21: auf der Testseite „Verstehe ich nicht“ → neu formuliert.
- [x] PT-HEAL-159 Unter der eingestellten Schwelle (Standard 30 %) leuchtet der Knopf orange, darüber nicht; „Nie“:
  leuchtet nie; er sendet nie von selbst
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-160 Makro `/click PaTiHealManaButton` auf einer Taste: sendet wie der Klick; `/ph test`: Knopf leuchtet,
  Klick schreibt nur in deinen Chat („Testmodus, nichts gesendet“)
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-169 Mana-Meldung auf Englisch („Mana 23% – I need to drink soon“), auch mit deutscher Oberfläche;
  Einstellungen → Mana-Meldung → Sprache der Meldung → „Wie die Oberfläche“: wieder deutsch; bleibt nach `/reload`
  - Owner 2026-10-17: Mana-Meldung „internationaler machen“
  - ✅ VERIFIED 2026-10-18
  - Owner: in der Abhak-Liste als „Geht“ markiert
- [x] PT-HEAL-170 Klick auf „Mana“ in der Gruppe: Chatzeile UND Emote „… ist das Mana ausgegangen“ (mit Sprachausgabe);
  zweiter Klick innerhalb von 5 Sekunden: weder Zeile noch Emote; Testmodus: nur „… + /oom“ im eigenen Chat
  - Owner 2026-10-17: /oom zusätzlich zur Chatzeile
  - Owner 2026-10-17: „das mit oom funktioniert“ (5-Sekunden-Sperre und Testmodus noch unbestätigt)
  - ✅ VERIFIED 2026-10-18
  - Owner: in der Abhak-Liste als „Geht“ markiert
- [ ] PT-HEAL-171 Klick auf „Mana“ in der Gruppe: die Chatzeile lautet „Low on mana (23%)“ (deine echte Prozentzahl);
  mit „Wie die Oberfläche“ auf Deutsch „Wenig Mana (23 %)“; das Emote /oom kommt weiter dazu
  - Owner 2026-10-18: lieber „low on mana“ und Prozent statt „need to drink“

## Manatränke (2026-11-23) und Heiltränke (2026-11-29)

- [ ] PT-HEAL-181 Mit zwei Sorten Manatrank und ohne Heiltrank in den Taschen (z. B. Schwacher und Geringer Manatrank): oben im Fenster (unter der Kopfzeile, nicht darin) steht eine Leiste: links der Mana-Knopf (Sprechblase + „Mana“), rechts daneben genau zwei gleich große Trank-Symbole, der bessere zuerst; die Zahl unten rechts ist deine Anzahl. Die Zeilen (Ziel, du, Gruppe) beginnen darunter, nichts überlappt
- [ ] PT-HEAL-182 Nur eine Sorte → nur ein Trank-Symbol neben der Sprechblase; gar kein Mana- und kein Heiltrank → nur die Sprechblase; Mana-Knopf und Tränke in den Einstellungen beide aus → die Leiste ist weg und die Zeilen rücken nach oben; Fenster eingeklappt → keine Leiste
- ~~PT-HEAL-183 Mehr als drei Sorten: nur die drei besten erscheinen~~
  - RETIRED 2026-11-29 – Owner: nur noch die zwei besten Sorten; ersetzt durch PT-HEAL-190
- [x] PT-HEAL-184 Klick auf ein Trank-Symbol: genau dieser Trank wird getrunken (einmal pro Klick), die Zahl sinkt, die Abklingzeit-Uhr läuft über allen Trank-Symbolen
  - ✅ VERIFIED 2026-11-24
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-185 Im Kampf den letzten Trank einer Sorte trinken: das Symbol bleibt grau stehen und verschwindet nach dem Kampf; einen neuen Trank im Kampf aufheben: er erscheint erst nach dem Kampf; kein Lua-Fehler, kein `ADDON_ACTION_BLOCKED`
- [ ] PT-HEAL-186 Einstellungen → „Manatränke neben dem Mana-Knopf zeigen“ aus: keine Trank-Symbole; wieder an: da; bleibt nach `/reload`
- ~~PT-HEAL-187 `/ph test`: drei Beispiel-Tränke mit 3, 5 und 1; ein Klick trinkt nichts~~
  - RETIRED 2026-11-29 – jetzt zwei Mana- und zwei Heiltränke; ersetzt durch PT-HEAL-194
- [x] PT-HEAL-189 Mana-Knopf zeigt links eine Sprechblase und daneben das Wort „Mana“, so hoch wie die Trank-Symbole, nichts abgeschnitten; Maus drauf: Tooltip mit Erklärung; Klick schickt wie bisher „Low on mana (xx%)“ + /oom; unter der Warnschwelle leuchtet er gelb
  - ✅ VERIFIED 2026-11-24
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [ ] PT-HEAL-188 Maus über ein Trank-Symbol: Name des Tranks, „In den Taschen: n“ und „Klick: diesen Trank trinken …“
- [ ] PT-HEAL-190 Drei oder mehr Sorten Manatrank in den Taschen: nur die zwei besten erscheinen, der bessere zuerst
- [ ] PT-HEAL-191 Mit Heiltränken in den Taschen (z. B. Schwacher und Geringer Heiltrank): rechts neben den Manatränken, mit etwas mehr Abstand, die zwei besten Heiltrank-Sorten, der bessere zuerst; bei drei oder mehr Sorten nur die zwei besten; die Zahl unten rechts ist deine Anzahl; nichts ragt aus dem Fenster
- [ ] PT-HEAL-192 Klick auf ein Heiltrank-Symbol: genau dieser Heiltrank wird getrunken (einmal pro Klick), die Zahl sinkt, die Abklingzeit-Uhr läuft über allen Trank-Symbolen (Mana- und Heiltränke teilen sich die Abklingzeit)
- [ ] PT-HEAL-193 Einstellungen → „Heiltränke neben dem Mana-Knopf zeigen“ aus: keine Heiltrank-Symbole, die Manatränke bleiben; wieder an: da; bleibt nach `/reload`. Nur Heiltränke an (Manatränke aus): die Heiltränke stehen direkt neben dem Mana-Knopf
- [ ] PT-HEAL-194 `/ph test`: zwei Beispiel-Manatränke (3 und 5) und daneben zwei Beispiel-Heiltränke (4 und 1); ein Klick trinkt nichts
- [ ] PT-HEAL-195 Maus über ein Heiltrank-Symbol, dessen Name WoW noch nicht kennt (gleich nach dem Einloggen): Tooltip zeigt „Heiltrank“ statt „Manatrank“
- [ ] PT-HEAL-196 Mit einem Verjüngungstrank in den Taschen (z. B. Schwacher Verjüngungstrank): ganz rechts, mit etwas Abstand nach den Heiltränken, ein Verjüngungstrank-Symbol mit deiner Anzahl; mit Schwachem und Großem nur der Große; Klick trinkt genau diesen Trank
- [ ] PT-HEAL-197 Leiste voll (2 Mana-, 2 Heil-, 1 Verjüngungstrank): alle Knöpfe gleich hoch (etwas kleiner als vorher), Mana-Knopf mit Sprechblase und „Mana“ nicht abgeschnitten, nichts ragt rechts aus dem Fenster; auch auf Englisch
- [ ] PT-HEAL-198 Einstellungen → „Verjüngungstränke neben dem Mana-Knopf zeigen“ aus: kein Verjüngungstrank-Symbol, die anderen bleiben; wieder an: da; bleibt nach `/reload`

## Unabhängigkeit

- [x] PT-HEAL-100 Ohne PaTiAlerts und ohne PaTiAuras: unverändert, kein Lua-Fehler
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.

## Combat / Sicherheit

- [x] PT-HEAL-110 Kein Lua-Fehler im Kampf
  - ✅ VERIFIED 2026-10-14 (Owner: Instanz mit Klick-Heilung)
- [x] PT-HEAL-111 Keine `ADDON_ACTION_BLOCKED` / `ADDON_ACTION_FORBIDDEN`
  - ✅ VERIFIED 2026-10-14 (Owner: Instanz mit Klick-Heilung)
- [x] PT-HEAL-112 `taint.log` (`/console taintLog 1`) ohne PaTiHeal-Eintrag
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-113 Im Kampf gesperrt mit Hinweis: Ausblenden, Collapse, Test Mode, Position zurücksetzen
  (Menüeinträge ausgegraut)
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.

## Combined

- [x] PT-HEAL-120 Zusammen mit allen PaTi-Addons geladen: kein Lua-Fehler
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
- [x] PT-HEAL-121 Keine Slash-Command-Kollision: `/ph` und `/patiheal` antworten nur PaTiHeal
  - ✅ VERIFIED 2026-11-08
  - Owner: /patitest 2× grün in-game (vor und nach /reload, 42 ok, 0 Fehler; 7 PaTi-Addons installiert)
- [x] PT-HEAL-122 Eigene Einstellungen speichern nur PaTiHeal-Werte; Fenster erscheint in PaTiSuite
  - ✅ VERIFIED 2026-11-21
  - Owner: auf der Testseite mit „Geht“ bestätigt.
