# Workflow-Status — Familienplaner

Stand: So, 13.12.2026 abends · geführt von Hermes (Chat) und OpenCode (Code) — beide Werkzeuge hier aktualisieren diese Datei.

## Erledigt ✓

- Seite live auf GitHub Pages (`dapa5900.github.io/familienplaner/`), Tageskarten 13.12.–2.1.
- Gemeinsames Abhaken über Supabase (Tabelle `todos`, alle Geräte synchron)
- Zuweisung pro Task: ein Icon, Klick wechselt D<->T, gespeichert in `todos.who`
- Layout nach Wunsch: keine Zeit-Chips, Icons rechtsbündig, Maps-Links inline mit Familien-Ortsnamen, keine Banner/Orte-Boxen oben
- Inhalte: Kino-Tickets + Bibliothek am Mi, Waschtag So 27.12., Alfie 14:15 Fr, Großeltern im Hotel (Bettwäsche/Handtuch-To-do entfernt), Tasks am 24.12. gelöscht
- Packliste als statischer Abschnitt vorhanden (Entwurf)

## In Arbeit / als Nächstes

1. **SQL-Block ausführen** (Nutzer): Tabellen `items` + `tasks` inkl. Grants — siehe `data/supabase_setup.sql` (wird noch ergänzt).
2. **Dynamische Packlisten**: echte Einzel-Items mit Menge, ＋/🗑-Icons, Umbenennen per Klick, Abhaken — gespeichert in `items`.
3. **Dynamische Tasks**: Text bearbeiten, Task löschen/anlegen pro Tag — gespeichert in `tasks`; statische tN-Tasks bleiben bis zur Migration in `index.html`.
4. **Drag & Drop**: Sortierung innerhalb von Listen + Verschieben von Tasks zwischen Tageskarten (Persistenz über `ord` / `day_key`); Buttons bleiben als Fallback fürs Handy.
5. **Packmengen inhaltlich nachziehen** (Wäsche-Logik 27.12., Metriken aus AGENTS.md): Mengen in den Packlisten-Karten konkretisieren, bevor die Seite dynamisch wird.

## Geplanter Ablauf

- Erst Inhalt finalisieren (statische Variante, Tina kann schon damit arbeiten), dann Umbau auf dynamische Listen/Tasks — vermutlich über einen Fork/Feature-Branch, damit inhaltliche Änderungen nicht überschrieben werden. Rückmerge erst nach Test.

## Offene Punkte

- Ob die 401-Problematik der neuen Supabase-Publishable-Keys behoben wird (aktuell Legacy-anon-JWT; Retirement Anfang 2027 — vor Reiseende unkritisch).
- Kindergeburtstag Fr: Ort/Zeit der Abholung noch offen.
