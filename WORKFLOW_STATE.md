# Workflow-Status — Familienplaner

Stand: Mo, 14.12.2026 abends · geführt von Hermes (Chat) und OpenCode (Code) — beide Werkzeuge hier aktualisieren diese Datei.

## Erledigt ✓

- Seite live auf GitHub Pages (`dapa5900.github.io/familienplaner/`), Tageskarten 13.12.–2.1.
- Gemeinsames Abhaken über Supabase (alle Geräte synchron)
- Zuweisung pro Task: ein Icon, Klick wechselt D<->T
- Layout nach Wunsch: keine Zeit-Chips, Icons rechtsbündig, Maps-Links inline mit Familien-Ortsnamen, keine Banner/Orte-Boxen oben
- Inhalte: Kino-Tickets + Bibliothek am Mi, Waschtag So 27.12., Alfie 14:15 Fr, Großeltern im Hotel, Tasks am 24.12. gelöscht
- Supabase: Tabellen `items`, `lists`, `tasks` inkl. Grants; Supabase-MCP für OpenCode eingerichtet (DDL/Seeds ohne SQL-Editor)
- **Dynamische Packliste** (Branche `feature/dyn-packliste`): ＋ anlegen, Doppelklick/Klick = umbenennen, abhaken, 🗑 ausblenden (pro Liste zurückholbar), 👁 ganze Listen aus-/einblenden
- **Mengen als Text** (`8x T-Shirts`), kein Mengenstepper mehr; Listen **Daniel und Tina getrennt**
- **Dynamischer Tagesplan**: alle tN-Tasks in `tasks` migriert (IDs + Status erhalten), Tasks anlegen/umbenennen/abhaken/ausblenden direkt auf der Seite; offene Tasks in vergangenen Tagen per ↦ nach hinten verschieben; Maps-Links als `[[Text|URL]]`-Markup
- **Neue Klick-Logik**: nur das Kästchen hackt ab; Klick auf den Text öffnet den Editor (Enter = speichern, Esc = abbrechen)
- **Drag & Drop**: Punkte und Tasks am 6-Punkt-Griff ⠿ ziehen — Sortieren, Punkte zwischen Listen, Tasks zwischen Tageskarten (Persistenz `ord`/`day_key`/`list_id`); Buttons bleiben erhalten; Zuweisungs-Chips (D/T) mit fester Breite, damit beim Umschalten nichts springt
- **Testdaten bereinigt**: 4 Test-Items + 1 UI-Testtask hart gelöscht (14.12., Anweisung Nutzer); Rest-Testtask `tk1797256882554` („test", 27.12.) hart gelöscht (15.12., Anweisung Nutzer) — DB jetzt frei von Testobjekten: 36 sichtbare Tasks, 64 Punkte, 5 Listen
- **Vergangene Tage** automatisch ausgeblendet (Button), „heute“-Rand per JS
- **Publishable-Key** statt Legacy-JWT (GET/POST getestet); Hermes liest Key aus `index.html`
- **UI-Runde 15.12. (8)** (Branche `feature/endloeschen-info`): Das ✕ ist kein Fontzeichen mehr, sondern zwei gedrehte CSS-Balken (10×2px, ±45°) — gleiche Linienstärke wie das `＋`, etwas kleiner und fester; Mittelpunkt bleibt auf der Chip-Achse (gemessen identisch)
- **UI-Runde 15.12. (7)** (Branche `feature/endloeschen-info`): Keep-Stil final — Entwurfszeile ohne Griff/Kasten, stattdessen nacktes graues `＋` exakt in der Kästchen-Spalte (Diff 0px), Eingabe bündig mit den Labels; **Löschen-Icon ✕ statt 🗑** (offene + erledigte Zeilen, ~.95rem); Alle-Button-Pfeile: „einklappen" = ▸, „ausklappen" = ▾; die drei schwebenden Buttons (`▸`/`▾`, 📅, `↶`) als gemeinsame `.fab`-Klasse einheitlich **38×38px**, gleicher Stapelabstand
- **UI-Runde 15.12. (6)** (Branche `feature/endloeschen-info`): **Plus-Icon komplett entfernt** — stattdessen **Dauer-Entwurfszeile** am Ende jeder offenen Liste (Keep-Stil): leere Zeile mit ausgegrautem Griff/Kästchen + Platzhalter „Neuer Task"/„Neuer Punkt"; Reinklicken, tippen, Enter **oder Rausklicken** legt optimistisch an (DB-Schreiben im Hintergrund, Fehlerrolle zurück), die nächste leere Zeile erscheint sofort mit Fokus; leere Zeile schreibt nie; Esc leert das Feld; kein „— leer —" mehr in Packlisten; `↶` löscht die letzte Anlage hart
- **UI-Runde 15.12. (5)** (Branche `feature/endloeschen-info`): Das `＋` in der Plus-Box ist kein Fontzeichen mehr, sondern zwei CSS-Balken (2px dick, 10px lang, Akzentfarbe) — dadurch zwangsläufig exakt zentriert und größer/fetter; Box bleibt wertmäßig identisch zur Abhak-Kästchen (16×16, 1,5px-Rahmen, `#d6d3d1`, Radius 4px; computed Styles im Direktvergleich gleich)
- **UI-Runde 15.12. (4)** (Branche `feature/endloeschen-info`): Der `▾`/`▴`-Button zeigt **„alle ausklappen", sobald irgendeine Karte eingeklappt ist** (Mischzustand wirkt als „alles auf"); „alle einklappen" erscheint nur bei vollständig offenen Karten; das `＋` sitzt **bündig in der Kästchen-Spalte** der Zeilen darüber (16-px-Box, linker Rand = Checkbox-Spalte, gemessen Diff 0px)
- **UI-Runde 15.12. (3)** (Branche `feature/endloeschen-info`): Packkarten **einklappbar** wie Tageskarten (Caret im Kopf, Klick auf Titel; localStorage gemeinsam mit den Tagen); der `▾`/`▴`-Button klappt jetzt **alle Karten beider Art** gleichzeitig; Abstand Chip→🗑 vergrößert (Sichtabstand ~6px → 9px); `⠿`-Griff und Abhak-Kästchen **zueinander zentriert** (beide 16px-Boxen, Mittellinien gleich); in Erledigt-Zeilen nur noch das **Label durchgestrichen** (Griff/Kästchen/🗑 clean); Häkchen im Kästchen **dezent grau** statt grün gefüllt; `＋` sitzt in einem **leeren Kästchen** (Position unverändert unten links); neue Tasks/Punkte als **Inline-Zeile** statt `prompt()`-Popup (Enter = speichern, Esc/leer = verwerfen, `↶` löscht die Anlage wieder hart); Footer ohne „gepflegt von Hermes"
- **UI-Runde 15.12. (2)** (Branche `feature/endloeschen-info`): ✓ zum Anzeigen der Erledigten sitzt in einem **Kasten** (wie das Abhak-Kästchen); **erledigte Zeilen aussehen wie offene** — Griff (wieder verschiebbar), Kasten gefüllt grün mit Häkchen (Klick = wieder offen), Label, Wer-Chip, Papierkorb; nur das Label ist durchgestrichen, nicht mehr die Icons; Tages-Infozeile ist **editierbar** (neue Tabelle `daynotes`, Seed aus den bisherigen `.sub`-Texten, `[[Text|URL]]`-Links möglich); Tageskarten **einklappbar** per Klick auf den Kopf, globaler `▾`/`▴`-Button klappt alle ein/aus, Zustand im localStorage
- **UI-Runde 15.12. (Branche `feature/endloeschen-info`)**: 🗑 löscht **endgültig** per `DELETE` (anons DELETE-Grant auf `items`/`tasks`); Abhaken (`done=true`) räumt Punkte/Tasks **ans Ende** ihrer Liste (Packlisten und Tageskarten gleich), sichtbar nur über das **✓ am Kartenkopf**, dort holt das ✓ pro Zeile den Eintrag zurück; globaler Button „Erledigte anzeigen/ausblenden" weg; „Vergangene Tage" jetzt als 📅-Icon; **Rückgängig `↶`** (schwebend) macht genau den letzten Schritt (Löschen oder Abhaken) rückgängig — bis zur nächsten Aktion, page-reload verwirft ihn; DB-Sicherungen `backup_*_20261215`; Statische Blöcke konsolidiert: nur noch „Unterkünfte" (je Unterkunft eine Kachel) + **„Informationen"** am Ende (Termine/Ferien/Mengen+Wäsche/Bettwäsche, Doppelungen entfernt); Liste `pk_common` heißt nur noch **„Rest"**; Tina-Chip pastellig-orange; Chip/Papierkorb gemeinsam zentriert; Kartenziffern aus Inhalt entfernt (Task 29.12., Unterkünfte)
- **UI-Runde 14.12. abends** (Branche `feature/ui-feinschliff`, gemerged 15.12.): Hinweiszeile entfernt; ＋ steht **unterhalb der Liste, linksbündig nur als großes Icon** (Tageskarten und Packlisten gleich); 👁 sitzt **dauerhaft** im Kartenkopf (ausgegraut = nichts gelöscht) und bedeutet „Gelöschtes zeigen" (Zurückholen an der Zeile), kein Listen-Ausblenden mehr in der UI; 🗑 löscht **ohne Rückfrage** (bleibt weiches `hidden`); 🗑 in Task-Zeilen größer als die D/T-Chips; Packlisten neu geschnitten: Alfie/Freddie/Daniel/Tina + „Gemeinsam & Rest" (alt `pk_doc`/`pk_car`/`pk_health` hidden, Punkte in `pk_common`); Titel ohne Alter; Chip/🗑 auf gleicher Höhe

## In Arbeit / als Nächstes

1. **`feature/endloeschen-info` ist gemerged und live** (15.12., Fast-forward auf `main`, Stand `6099c12`; Live-Check HTTP 200 + ausgeliefertes HTML byte-identisch zum Repo-Stand). Nutzertest läuft jetzt auf der Live-Seite; Blur-Commit der Entwurfszeile auf echtem Gerät gegenprüfen.
2. RLS + Policies: bewusst erst **nach der Reise** (Daten bleiben bis dahin offen für den Publishable-Key). Seit 15.12. zusätzlich zu bedenken: anon hat jetzt auch DELETE (und TRUNCATE) — Revoken von TRUNCATE auf `items`/`tasks`/`lists` wäre ein kleiner Härtungsschritt, nur auf Ansage.

## Geplanter Ablauf

- Inhalte laufen über Hermes-Chat (`data/todo.md` als Notizquelle, Listen/Tasks aber jetzt direkt per API — `docs/hermes-api.md`); App-Ausbau über OpenCode auf Branchen; Rückmerge erst nach Nutzertest.
- Achtung: Während die Feature-Branche lebt, HTML-Änderungen (Hermes) nur auf `main` — beim Merge zusammenführen.

## Offene Punkte

- Kindergeburtstag Fr: Ort/Zeit der Abholung noch offen.
- 15 Punkte stehen noch auf `hidden=true` (weiche Lösche **vor** dem Umbau am 15.12.) — in der UI nirgends sichtbar; endgültiges Bereinigen nur auf Einzel-Anweisung.
- `todos`-Tabelle ist nur noch Reserve (Task-CRUD läuft über `tasks`/`items`), die 40 Alt-Zeilen bleiben als Backup liegen.
