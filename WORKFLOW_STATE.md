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
- **Vergangene Tage** automatisch ausgeblendet (Button), „heute“-Rand per JS
- **Publishable-Key** statt Legacy-JWT (GET/POST getestet); Hermes liest Key aus `index.html`
- API-Konferenz für Hermes: `docs/hermes-api.md`

## In Arbeit / als Nächstes

1. **Nutzertest der Branche** `feature/dyn-packliste` (lokal: `http://localhost:8017` oder index.html per Doppelklick) — danach Entscheidung Merge auf `main` (erst dann live).
2. **Drag & Drop**: Sortierung in Listen + Tasks zwischen Tageskarten (Persistenz `ord`/`day_key`); Buttons bleiben Fallback.
3. RLS + Policies: bewusst erst **nach der Reise** (Daten bleiben bis dahin offen für den Publishable-Key).

## Geplanter Ablauf

- Inhalte laufen über Hermes-Chat (`data/todo.md` als Notizquelle, Listen/Tasks aber jetzt direkt per API — `docs/hermes-api.md`); App-Ausbau über OpenCode auf Branchen; Rückmerge erst nach Nutzertest.
- Achtung: Während die Feature-Branche lebt, HTML-Änderungen (Hermes) nur auf `main` — beim Merge zusammenführen.

## Offene Punkte

- Kindergeburtstag Fr: Ort/Zeit der Abholung noch offen.
- Testdatenreste in der DB (alles `hidden`, unsichtbar): items `i999000001..999000004`, ein `tk...`-Task — bei Bedarf per API/`hidden=false` sicht- und löschbar machen oder liegen lassen.
- `todos`-Tabelle ist nur noch Reserve (Seit-CRUD läuft über `tasks`/`items`).
