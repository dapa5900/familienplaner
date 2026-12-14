# Workflow-Status — Familienplaner

Stand: Mo, 14.12.2026 · geführt von Hermes (Chat) und OpenCode (Code) — beide Werkzeuge hier aktualisieren diese Datei.

## Erledigt ✓

- Seite live auf GitHub Pages (`dapa5900.github.io/familienplaner/`), Tageskarten 13.12.–2.1.
- Gemeinsames Abhaken über Supabase (Tabelle `todos`, alle Geräte synchron)
- Zuweisung pro Task: ein Icon, Klick wechselt D<->T, gespeichert in `todos.who`
- Layout nach Wunsch: keine Zeit-Chips, Icons rechtsbündig, Maps-Links inline mit Familien-Ortsnamen, keine Banner/Orte-Boxen oben
- Inhalte: Kino-Tickets + Bibliothek am Mi, Waschtag So 27.12., Alfie 14:15 Fr, Großeltern im Hotel, Tasks am 24.12. gelöscht
- Supabase-Tabellen `items`, `lists`, `tasks` inkl. Grants angelegt; Packliste dorthin geseedet (53 Items, 6 Listen)
- **Umbau dynamische Packliste** (Branche `feature/dyn-packliste`): Punkte anlegen (＋), umbenennen (Klick), Menge −/+, abhaken, ausblenden (🗑 = `hidden`); ganze Listen aus-/einblenden (👁 / „Versteckte Listen anzeigen“); API-Konferenz in `docs/hermes-api.md`
- **Vergangene Tage** automatisch ausgeblendet (Button „Vergangene Tage anzeigen“); „heute“-Rand wandert per JS mit (kein hartkodiertes Datum mehr)
- **Publishable-Key übernommen** (auf der Feature-Branche): GET 200 / POST 201 getestet — das 401-Problem vom 13.12. mit den neuen Keys existiert nicht mehr; Hermes liest den Key künftig aus `index.html`
- **Supabase-MCP für OpenCode eingerichtet**: DDL/Seeds/Reparaturen laufen ohne SQL-Editor; Regeln in AGENTS.md

## In Arbeit / als Nächstes

1. **Test der Branche** `feature/dyn-packliste` (lokal, gleiche Supabase-DB): Rendern, Anlegen/Umbenennen/Menge/Abhaken, Listen aus-/einblenden. Danach Entscheidung über Merge auf `main` (erst dann live).
2. **Dynamische Tasks**: Text bearbeiten, Task löschen/anlegen pro Tag in `tasks`; statische tN-Tasks bleiben bis zur Migration in `index.html` + `todos`.
3. **„Nach oben verschieben“** für ungehackte Tasks in vergangenen Tagen (Änderung von `tasks.day_key`) — kommt mit der Task-Dynamik.
4. **Drag & Drop**: Sortierung innerhalb von Listen + Verschieben von Tasks zwischen Tageskarten (Persistenz über `ord` / `day_key`); Buttons bleiben Fallback fürs Handy.

## Geplanter Ablauf

- Inhalte finalisieren (läuft über Hermes-Chat), App-Ausbau über OpenCode auf Branchen; Rückmerge erst nach Test (aktuell: `feature/dyn-packliste`).
- Achtung: Während die Feature-Branche lebt, inhaltliche HTML-Änderungen (Hermes) nur auf `main` — beim Merge zusammenführen.

## Offene Punkte

- Merge `feature/dyn-packliste` -> `main`: wartet auf Nutzertest + Anmerkungen (Key-Tausch ist bereits auf der Branche).
- RLS + Policies: bewusst **nach der Reise** (Daten bleiben bis dahin offen für den Publishable-Key).
- Kindergeburtstag Fr: Ort/Zeit der Abholung noch offen.
- Ausgeblendete Items haben (bewusst) kein UI zur Rückholung — nur Listen über „Versteckte Listen anzeigen“; Items ggf. per API (`hidden=false`) durch Hermes.
