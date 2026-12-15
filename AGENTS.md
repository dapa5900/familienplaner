# Familienplaner

Familien-Reise-/Urlaubsplaner (Berlin -> Braunschweig -> Jülich -> Eisenach -> Dresden, 22.12.2026–02.01.2027). Ziel: daraus ein wiederverwendbares Familien-Planungs-Tool entwickeln.

## Live

- Seite: https://dapa5900.github.io/familienplaner/
- Repo: https://github.com/dapa5900/familienplaner (public, GitHub Pages von Hauptzweig-Wurzel)

## Kommandos

```bash
git push origin main        # veröffentlicht Änderungen (~1 Min. bis live)
```

Verifizieren nach Push: `curl -s -o /dev/null -w "%{http_code}" https://dapa5900.github.io/familienplaner/` -> 200, und geänderter Inhalt per grep im curl-Ausgabe-HTML prüfen.

## Struktur

- `index.html` — die komplette Seite (HTML + CSS in einer Datei, kein Build-Schritt)
- `data/todo.md` — Sammel-Notizen aus dem Hermes-Chat (Inhaltsquelle; treibt den Seiteninhalt)
- `data/supabase_setup.sql` — DDL/Seed für die Supabase-Tabellen (idempotent)
- `docs/hermes-api.md` — API-Konferenz für Hermes: Tabellen, ID-Regeln, curl-Beispiele (Inhalte direkt in Supabase schreiben)
- `WORKFLOW_STATE.md` — gemeinsamer Arbeitsstand: was erledigt ist, was als Nächstes kommt

## Datenhaltung (Supabase, Projekt myecfezqculekkiovsyb)

- Tabelle `todos(id text pk, done bool, who text)` — gemeinsamer Abhak- + Zuweisungsstatus pro Task (`data-id` t1..tNN im HTML).
- LIVE: `items(id text pk, list_id text, qty int, label text, done bool, ord int, hidden bool)` und `lists(id text pk, title text, kind text, ord int, hidden bool)` — die Packlisten auf der Seite sind dynamisch (Punkte anlegen/umbenennen/abhaken/löschen direkt auf der Seite; Standard-Schnitt: Alfie/Freddie/Daniel/Tina/Rest; ganze Listen ausblenden gibt es nicht mehr in der UI — nur per API). **Listen selbst sind seit Runde 9 in der UI pflegbar:** `⠿` im Kartenkopf zieht die Kartenreihenfolge (Persistenz `lists.ord`), Klick auf den Titel benennt um (Enter speichert, Esc bricht ab), `＋`-Entwurfskarte am Rasterende legt neue Liste an, `✕` am Kopf löscht die Liste **inkl. aller Punkte** hart per `DELETE` (↶ stellt beides wieder her).
- LIVE: `tasks(id text pk, day_key text, label text, who text, done bool, ord int, hidden bool)` — Tagesplan ist dynamisch (Tasks anlegen/umbenennen/abhaken/löschen direkt auf der Seite; ↦ verschiebt offene Tasks aus vergangenen Tagen). Migrierte Tasks behalten ihre tN-IDs.
- **Löschen ist hart:** ✕ führt `DELETE` aus (anonym DELETE-Grant auf `items`/`tasks`/`lists`); erledigte Einträge (`done=true`) verschwinden aus der Ansicht und erscheinen erst wieder über das ✓ am Kartenkopf. `hidden` ist nur noch API-Reserve, kein UI-Weg. Rückgängig/Wiederholen (seit Runde 26): **ein Knopf, der die Richtung springen lässt** — solange der Undo-Stapel gefüllt ist `↶`, danach `↷`; je bis zu 10 Schritte in zwei Stapeln, eine neue Aktion verwirft den Wiederhol-Stapel, ein Seiten-Reload leert beide. Sicherung: `backup_*_20261215`-Tabellen in der DB.
- LIVE: `daynotes(day_key text pk, info text)` — Info-/Timing-Zeile pro Tageskarte; seit 15.12. auch direkt auf der Seite editierbar (Klick auf die Zeile). Hermes pflegt sie per REST, nicht mehr im HTML.
- LIVE: `accom(id text pk, label text, ord int, hidden bool)` und `infonotes(id text pk, label text, ord int, hidden bool)` — Blöcke „Unterkünfte" und „Informationen" sind seit Runde 17 dynamisch und auf der Seite editierbar (eine Karte pro Eintrag; Klick auf Text = Editor, Enter/Blur speichert, Esc bricht ab; ✕ löscht hart mit ↶; Dauer-Entwurfskarte „＋ Neue Unterkunft"/„＋ Neue Info" am Ende). Seed: `ac1/ac2`, `inf1..inf4`; ID-Präfixe `ac`/`inf` + Zeitstempel für Neue.
- LIVE: `people(id text pk, name text, initial text, color text, ord int, hidden bool)` — seit Runde 24 die Personen hinter der Task-Zuweisung (`tasks.who` = `people.id`). Seed `D`/`T` (Bestandswerte, keine Migration), neue Personen `p<Zeitstempel>` auf der Seite anlegbar. Auf der Seite pflegbar: zuweisen, umbenennen, Farbton, löschen (nur wenn ungenutzt). Hermes kann Personen direkt per REST pflegen.
- Label-Konventionen: Mengen im Text (`8x T-Shirts`, `qty` ungenutzt); Maps-Links im Task-Label als `[[Text|URL]]`-Markup; Fettdruck als `**Text**` (gilt in Tasks, daynotes, accom, infonotes).
- Hermes fuellt Listen/Items direkt per REST (kein SQL noetig) — Konventionen und Beispiele in `docs/hermes-api.md`.
- Seiten-JS nutzt den Publishable-Key (`sb_publishable_...`) aus `index.html` (REST-Upserts via `on_conflict=id`, `Prefer: resolution=merge-duplicates,return=minimal`). GET immer mit `cache:'no-store'`.
- DDL ist per REST nicht moeglich — fuer Hermes/Chat gilt: Tabellen/Spalten aendert der Nutzer per SQL-Editor. OpenCode kann DDL/Seeds/Reparaturen selbst ausfuehren ueber das Supabase-MCP (OAuth, project_ref fest auf myecfezqculekkiovsyb, Features database+debugging; konfiguriert in `~/.config/opencode/opencode.json`, in Plan-Modus per `supabase_*` deny gesperrt).
- MCP-Disziplin (OpenCode): Jede DDL-/Seed-Aenderung wird 1:1 in `data/supabase_setup.sql` nachgezogen (Single Source of Truth). `DROP`/`DELETE`/`TRUNCATE` nur nach expliziter Einzel-Anweisung. MCP ausschliesslich fuer das Familienplaner-Projekt verwenden. Loeschen aus Side chains bleibt soft-delete ueber `hidden`.
- Nach dem Anlegen neuer Tabellen/Spalten IMMER Grant ausfuehren, z. B. `grant select, insert, update on public.items to anon;` — ohne Grant liefert die Seite 401 bzw. leere Listen.
- service_role-Key und DB-Passwort: NIEMALS in den Code oder ins Repo.

## Konventionen (wichtig)

- Sprache: Deutsch. Einzelne statische HTML-Datei, System-Fonts, Tageskarten (ein Tag = eine Karte).
- **Wer-Chips: genau eine Person pro Task.** Die Personen kommen aus der Tabelle `people` (Seed `D`=Daniel, `T`=Tina; neue Personen `p<Zeitstempel>`), `tasks.who` = `people.id`. Klick auf die Bubble öffnet das Personen-Menü (zuweisen, `✎` umbenennen, Farbton Weiß/6 Töne, `✕` löschen — Löschen blockiert, solange die Person in Tasks steckt, mit Tooltip „in N Task(s) verwendet"); **Umschalt+Klick** schaltet schnell weiter. Initial = `people.initial` oder automatisch der erste Buchstabe des Namens (bei Kollision zwei Buchstaben, Klasse `.two`). Eigenfarbe einer Person = heller Kachelton (`--c…`). Kein fest verdrahtetes D/T mehr.
- **Wer-Bubble-Outline (seit Runde 24):** weißer Ring + feine dunkle Außenlinie wie die Farb-Kreise, per `box-shadow` (keine Layoutänderung: Bubble bleibt 22×20 px).
- **Leiste (seit Runde 25, Icons seit Runde 27):** eine sticky Zeile unter dem Kopf — Tabs links, Aktionen rechtsbündig: `↶/↷` Rückgängig/Wiederholen (reservierter Slot, damit nichts wandert; nach dem Rückgängig springt der Knopf auf `↷`), `▾/▸` alle ein-/ausklappen, Kalender (vergangene Tage), Personen-Pflege (Icon = **eine** Person: Kopf-Kreis + Schulter-Bogen). **Alle Aktionen sind Inline-SVGs mit identischen 1,5 px Linienstärke** (`currentColor`, einfarbig grau) — auch die Kreisbogen-Pfeile für Rückgängig/Wiederholen; nur der Klapp-Pfeil `▾/▸` bleibt eine größere, mittige Textglyphe. 32×32 px, Radius 9 px; Kalender und Personen-Icon nur im Tage-Tab aktiv. Die früheren schwebenden `.fab`-Buttons unten rechts gibt es nicht mehr; Karten laufen beim Scrollen durch den weichen Verlauf unter der Leiste.
- **Keine Zeit-Chips im Task** — Timing steht in der `.sub`-Zeile der Tageskarte (seit 15.12. in der Tabelle `daynotes`, nicht mehr im HTML).
- **Karten einklappbar (Tage + Packlisten):** Klick auf den Kartenkopf klappt die Karte, der schwebende Button klappt alle Karten gemeinsam ein/aus — **sein Pfeil zeigt den aktuellen Zustand** (alles offen → ▾, mindestens eine zu → ▸, wie die Karten-Carets), der Tooltip nennt die Aktion („alle ein-/ausklappen"); Zustand liegt im localStorage des Geräts (Tage unter `data-date`, Packkarten unter ihrer `list_id`). Der Button sitzt seit Runde 25 in der Leiste (kein schwebender Kreis mehr).
- **Kopf-Ausrichtung (seit Runde 10):** Kartentitel (Listen) und Datum (Tage) fluchten exakt mit den Labels der Zeilen darunter (Caret in 23px-Spalte, Tageskopf mit Spacer in der Griff-Spalte, gemessener Diff 0px); Caret größer (.95rem, 600). Freie Fläche rechts neben dem Titel ist Einklapp-Klickfläche; Umbenennen nur per Klick direkt auf den Titel. **Seit Runde 11:** Caret-Spalte 16px + 7px Abstand — Caret-Mittellinie = Mittellinie von `⠿`/`☐` (Diff 0px), Titel-Flucht bleibt 0px; die Tages-Infozeile (`.sub`) ist auf dieselbe Label-Spalte eingerückt (Diff 0px). **Seit Runde 13:** `.sub` hat zusätzlichen rechten Abstand (Breite von Wer-Chip + ✕) — Umbrüche der Infozeile enden in derselben Spalte wie die Task-Texte (Box-Diff 0px, Fr 18.12./22.12. gemessen); **seit Runde 22 sind das 69px** (57px + 12px Chip-Abstand). **Seit Runde 16:** Bei Packkarten sitzt `✕` (Liste löschen) **im Kopf oben rechts in derselben Akzentfarbe wie der Titel** (seit Runde 20 dunkelgrau; `.packhead button.del{margin-left:auto;color:var(--accent)}` — daran erkennbar, dass es zur Liste gehört); `✓` (Erledigt-Block) sitzt in einer **Fußzeile unten rechts**, bündig zur `✕`-Spalte der Punkte. Kopf nur `⠿ ▾ Name ✕`. Tageskarten: `✓` ebenfalls in der Fußzeile unten rechts (bündig zur Task-`✕`-Spalte), Kopf nur Caret + Datum. Fußzeilen (`.cardfoot`) werden bei eingeklappten Karten ausgeblendet — eingeklappte Packkarte wieder ~50 px. **Seit Runde 17:** Klick auf `✓` lässt die Fußzeile an Ort und Stelle stehen (Abstand zur Entwurfszeile gemessen 2px vor/nach Klick) — der Erledigt-Block (`ul.donelist` mit „Erledigt:"-Label) klappt **unterhalb** der Fußzeile auf und zu; `✕`-Mittellinie = Titel-Mittellinie (Diff 0 px).
- **Packkarten-Layout (seit Runde 12, Spalten seit Runde 21):** Kein Grid mehr, sondern **CSS-Mehrfachspalten nach Keep-Prinzip** mit **festen 3 Spalten** (`column-count:3`, `column-gap:10px`; <640px = 2, <430px = 1 — wegen stabiler Breite über alle Tabs), Karten `break-inside:avoid` — Karten stapeln höhenbalanciert ohne Zeilenlücken; Anzeigereihenfolge liest sich spaltenweise von oben nach unten, Ziehen/`ord` bleiben die maßgebliche Reihenfolge.
- **Abstand Text → Controls (seit Runde 22):** `.ctrls` hat 12px Innenabstand links — zwischen Task-/Punkt-Text und Wer-Chip liegen damit 18px (vorher 6px); `✕`-Spalte und Kartenrand bleiben unverändert (✕-Kante 17px vom Kartenrand).
- **Neue Einträge über Dauer-Entwurfszeile (Keep-Stil, kein Plus/Popup):** Jede offene Liste (Tages- und Packkarten) endet mit einer leeren Zeile: nacktes graues `＋` in der Kästchen-Spalte (kein Griff, kein Kasten, kein ✕; `margin-top:3px` = auf Zeilenhöhe), Platzhalter „Neuer Task" bzw. „Neuer Punkt"; der Placeholder-Text startet in derselben Spalte wie die Labels (`padding-left:8.5px`, Diff ≤1px); Tippen + Enter **oder Rausklicken** legt an (optimistisch, DB im Hintergrund), darunter entsteht sofort die nächste leere Zeile; eine leere Zeile schreibt nie in die DB; `↶` macht die letzte Anlage rückgängig.
- **Löschen-Icon ist ✕** (nicht 🗑) — in offenen wie erledigten Zeilen, weiterhin endgültig per `DELETE`; gezeichnet als zwei CSS-Balken (2px/10px, ±45°), gleiche Linienstärke wie das `＋` der Entwurfszeile.
- **Erledigte Zeilen = normale Zeilen:** Griff, Kästchen (Haken dezent grau), Label, Chip, ✕; nur das Label ist durchgestrichen.
- **Maps-Links inline im Tasktext**, Linktext = der Familienname des Ortes (z. B. "Kino Toni", "Familienpraxis Weißensee"), Strasse nur in der Maps-URL. Kein Maps-Link fuer Zuhause/Garten.
- Keine Status-/Meta-Boxen oben (kein Sammelphasen-Banner, keine Orte-Uebersicht).
- **Tabs statt Endlos-Scroll (seit Runde 20, Tab-Name seit Runde 21):** Leiste `TAGE | LISTEN | INFOS` direkt unter dem Kopf; **Infos** (Panel `#tab-extras`, ID bleibt) ist der Sammelort für alle zusätzlichen Info-Bereiche — heute Unterkünfte + Informationen, künftige Info-Sektionen kommen dort dazu. Aktiver Tab = voller dunkler Pill, Zustand pro Gerät im localStorage (`familienplaner-tab`), nach Wechsel Scroll nach oben. Der 📅-Button ist nur im Tage-Tab sichtbar, „alle ein-/ausklappen" wirkt nur auf die sichtbaren Karten des aktiven Tabs (Zustände anderer Tabs bleiben erhalten).
- **Kein springendes Layout (seit Runde 21):** `html{scrollbar-gutter:stable}` (Scrollbahn immer reserviert) und Packraster mit **festen 3 Spalten** (`column-count:3`, `column-gap:10px`; <640 px = 2, <430 px = 1). Gemessen: identische Breite/Kante in allen Tabs (body 2280 px, Kartenraster 726→1554 px, Spalte 269 px).
- **Kachelfarben (seit Runde 19, Icon seit Runde 21):** `color`-Spalte auf `lists`/`accom`/`infonotes`/`daynotes` — Töne `rose/amber/lime/mint/sky/violet` oder NULL (= Weiß). **Das Farb-Icon ist selbst der Farbton:** 15 px Kreis rechts oben in jeder Kachel, gefüllt in der kräftigeren Stufe (`--s…`), ungefärbt = weißer Kreis mit grauem Rand (kein `◐`-Halbmond mehr); **mit Ton = weißer Ring um die Farbfläche + 1px feine dunkle Außenlinie** (`.lbtn.cbtn[data-tone]`, die Ton-Regeln setzen nur noch `background`). Die Popup-Kreise haben denselben Look (weißer Rand + Außenlinie). Popup mit **Weiß + 6 Farbkreisen** (Weiß = Standard, links); die Kachel selbst zeigt die helle, entsättigte Stufe (`--c…`). Auswahl sofort sichtbar, DB im Hintergrund, `↶` macht sie rückgängig. Hermes kann Töne direkt per REST setzen (daynotes: `on_conflict=day_key`; accom/infonotes: `label` mitschicken, NOT NULL).
- **Papeterie-Design (seit Runde 19, seit Runde 20 graustufig):** heller Papier-Hintergrund, Kopf = hell Band **in gleicher Breite wie die Karten** (innerhalb `.wrap`), Titel moderne Systemsans (kein Georgia), GROSSBUCHSTABEN mit Letter-Spacing, Subline = **Stand der Seite** (`<p id="stand">Stand: TT.MM.JJJJ</p>`, bei Inhaltsänderungen nachziehen; seit Runde 23), **kein Footer** und keine Route-Pills (die Reise steht in den Tageskarten). Abschnitts-Überschriften als Outline-Pills; Karten flach (1px Rand `--line`, Radius 14px, kein Schatten); „Erledigt:"-Label als Outline-Pill. **`--accent` ist seit Runde 20 ein warmes Dunkelgrau** (Links, Editier-Rahmen, Drop-Lines, `✕`/`✓` der Listen, Undo-Button) — Rot gibt es nicht mehr, Farbe kommt nur aus den Farbton-Panels. Keine „HEUTE"-Pill, keine Sonder-Randfarbe: heutige Karte nur mit etwas dunklerem Rand.
- **Abhaken ist Supabase-gesteuert** (alle Geräte sehen dasselbe). Task-Inhalte/IDs pflegt weiterhin der Assistent per Chat; IDs sind der Schluessel zur Datenbank, nie umnummerieren.
- **Kein Cron/Auto-Deploy**: pushen nur, wenn Inhalte bewusst geändert wurden.
- Wochentage vor jeder Datums-Aussage verifizieren (Silvester 2026 = Donnerstag).
- Repo ist öffentlich — keine Geheimnisse (API-Keys, Passwörter) in den Code. Ein Supabase-`anon`/publishable-Key ist dafür erlaubt; ein `service_role`-Key darf NIEMALS hierhin.

## Planungsregeln (vom Nutzer gesetzt — bei jeder Planung anwenden)

- **Arbeitszeit:** beide Eltern arbeiten bis ~16 Uhr — Aufgaben/Termine nachmittags oder abends einplanen, nie "vormittags" für Elternaufgaben.
- **Geografie zuerst:** To-dos nach Wegen bündeln (z. B. Bibliothek + Kino Toni am selben Tag). Orte per Websuche/Maps verifizieren.
- **Stammorte:** Familienpraxis Weißensee (Dr. Hintner, Langhansstraße 117) = Hausarzt für alle Arzttermine; Kino Toni, Antonplatz 1; Heinrich-Böll-Bibliothek, Greifswalder Str. 87; Zuhause/Garten = Am Steinberg 18, 13086 Berlin.
- **Packmengen:** Unterhosen/Socken/T-Shirts = volle Reisetage inkl. Puffer (täglicher Wechsel). Hosen = ca. 1/3 der Reisetage (Kurzform nur Sommer). Bettwäsche NIE einplanen, wenn Hotels/Gastgeber sie stellen — nur eigenes Bettzeug (Kissen, Schlafsack, Luftbett) wird mitgenommen.
- **Wäsche-Logik:** Mengen entlang des Waschtags rechnen (diese Reise: Waschen am 27.12. in Jülich -> Bedarf 22.–28. + Puffer, danach 29.12.–2.1.).

## Arbeitsteilung

- Inhalt (To-dos, Termine, Status): läuft über Hermes-Chat; dort wird `data/todo.md` gepflegt und die Seite neu generiert.
- App-Funktionalität / Ausbau zum Familien-Tool: über OpenCode in diesem Ordner.
- Diese Datei ist die gemeinsame Referenz für beide Werkzeuge — bei Regelaenderungen hier nachziehen.
