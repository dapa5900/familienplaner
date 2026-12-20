# Familienplaner — Supabase-API-Konferenz für Hermes

Projekt: `S:\OneDrive - ProSiebenSat.1 Media SE\FileExchange\VibeCoding\familienplaner`
Gemeinsame Referenz: `AGENTS.md`. Diese Datei ergänzt: wie Hermes Inhalte direkt in Supabase schreibt (statt nur `data/todo.md` zu pflegen und die Seite neu generieren zu lassen).
**Inhaltliche Spielregeln** (was sinnvoll geplant/verteilt wird, mitlernende Korrekturen): `docs/hermes-content.md` — vor jeder Planungs-Arbeit lesen und pflegen.

## Zugang

- `SB_URL`: `https://myecfezqculekkiovsyb.supabase.co` (steht in `index.html`)
- `SB_KEY`: Publishable-Key (`sb_publishable_...`), steht in `index.html` (Zeile `const SB_KEY=`). Ersetzt am 14.12.2026 den Legacy-anon-JWT.
- `service_role`-Key und DB-Passwort: NIEMALS verwenden, ablegen oder ins Repo schreiben.
- Tabellen/Spalten (DDL) ändern: nur der Nutzer per SQL-Editor (`data/supabase_setup.sql` ist die Single Source of Truth).

## REST-Grundregeln

- GET immer mit Header `cache-control: no-store` und `select=...`.
- Schreiben: `POST /rest/v1/<tabelle>?on_conflict=<pk>` mit Header
  `Prefer: resolution=merge-duplicates,return=minimal`
  → Upsert; es genügen Primärschlüssel + die geänderten Felder.
- Alternativ: `PATCH /rest/v1/<tabelle>?id=eq.<id>` für ein Einzelupdate.
- Löschen ist hart: `DELETE /rest/v1/{items|tasks|lists|cards}?id=eq.X` ist erlaubt (anon hat DELETE auf all diesen Tabellen). Eine Liste loeschen nimmt in der UI alle ihre Punkte mit (`DELETE items?list_id=eq.X` zuerst); eine Infos-Kachel ist seit Runde 41 ein Einzeldatensatz und wird direkt geloescht (`DELETE cards?id=eq.X`). Beim Anlegen neuer Listen/Kacheln per API `ord` mitgeben (Sortierung = `ord` aufsteigend). `hidden` bleibt als Reservefeld bestehen, wird von der Seite aber nicht mehr gesetzt oder ausgewertet.

## Tabellen (Stand 19.12.2026)

| Tabelle | Spalten | Zweck |
|---|---|---|
| `todos` | `id text pk, done bool, who text` | Legacy-Reserve (statische tN-Status), nicht mehr seitengeführt |
| `items` | `id text pk, list_id text, qty int, label text, done bool, ord int, hidden bool` | Punkte in (Pack-)Listen; `qty` ungenutzt — Mengen stehen im Text |
| `lists` | `id text pk, title text, kind text, ord int, hidden bool` | Listen selbst: Titel, Reihenfolge, sichtbar/versteckt |
| `tasks` | `id text pk, day_key text, label text, who text, done bool, ord int, hidden bool, created_at timestamptz default now(), prio boolean default false` | Tages-Tasks (LIVE seit 14.12., migriert von den tN). **Seit RUNDE 132 kann `day_key` auch `b<Board-id>` sein** — dann haengt der Task im TASKS-Tab an einer Themen-Kachel (`boards.id`); ISO-Datum = Tageskarte, `b…` = Themen-Kachel. Die 60-Tage-Abraumregel im Keepalive-Workflow trifft `b…` per Stringvergleich nie. `created_at` (seit RUNDE 118) setzt die DB selbst per Default — **nicht mitsenden**; die Seite markiert damit offene Tasks mit einem **dicken farbigen Ring an der Wer-Blase** (RUNDE 122, statt des alten Tupfers), die seit dem letzten Besuch des Geräts entstanden sind. `prio` (Spalte seit RUNDE 119) wird **von der Seite nicht mehr ausgewertet** — RUNDE 122 hat die Prio-Anzeige nach Nutzertest entfernt; Hermes setzt `prio` **nicht** mehr |
| `daynotes` | `day_key text pk, info text, color text, hidden bool, title text, ord int, end_key text` | **seit Runde 71 traegt die Tabelle den ganzen Tag, seit Runde 72 ist jede Karte genau EIN Tag:** `title` = Kopf der Tageskarte (nur Wochentag + Datum, z. B. „Di, 22.12." — keine Zusatz-Striche wie „— ABREISE"), `ord` = Reihenfolge (fortlaufend nach Datum), `end_key` ist entfallen (nur Altbestand, immer NULL — Mehrtagskarten wurden aufgespalten, taglose Tage geloescht; der Tagebestand aendert sich laufend per Datums-Picker auf der Seite — deshalb immer erst per GET den aktuellen Bestand + `ord` lesen). Die Seite rendert alle Tageskarten daraus; die Entwurfskarte „＋ Neuer Tag" legt Tage per **Datumswaehler** an (`day_key` = ISO-Datum, Titel automatisch, alle `ord` werden nach Datum neu durchnummeriert). Hermes haelt dieselbe Konvention: neue Tage mit `day_key` = ISO-Datum anlegen und `ord` passend einordnen (nicht oben anhaengen). `info` = **Tages-Agenda** (RUNDE 125: die Seite zeigt den Block wieder — editierbar zwischen Tageskopf und Tasks, Zeilenumbruch `\n` = Stichpunkt, Markup `[[Text|URL]]` und Datums-Links wirken wie überall; Schreiben per Teil-Upsert `{day_key,info}`). Die Agenda erklaert in Prosazeilen, WAS an dem Tag ansteht (Anreise, wer abwesend ist, Besonderheiten); abhakbare Aufgaben bleiben wie bisher `tasks`. `hidden=true` blendet die Tageskarte aus (weicher Schnitt — die Tasks des Tages bleiben unverändert); die Seite blendet einen Tag automatisch aus, wenn ALLE seine Tasks erledigt sind (Runde 82f + RUNDE 125: diese Regel gilt jetzt auch beim Laden/Realtime-Nachzug — wer einen Tag per Picker oder `↶` zurueckholt, bleibt 14 Geratetage lang vor dem Automatik-Ausblenden geschuetzt). Zurueckholen: Datums-Picker auf der Seite oder `↶`/`↷` (Stapel clientseitig) — dauerhaft also per Upsert `hidden=false` |
| `accom` | `id text pk, label text, ord int, hidden bool` | **Legacy-Backup seit Runde 40** — die Seite liest nicht mehr; Inhalte stecken in `cards` |
| `infonotes` | `id text pk, label text, ord int, hidden bool` | **Legacy-Backup seit Runde 40** — die Seite liest nicht mehr; Inhalte stecken in `cards` |
| `cards` | `id text pk, title text, info text, color text, ord int, hidden bool` | Infos-Kacheln im Infos-Tab (seit Runde 41: Titel + EIN Textblock `info`, Zeilenumbruch `\n` = Stichpunkt; eine ebene Liste, keine Zwischenüberschriften; auf der Seite editierbar + ziehbar). Umzugsbestand `ac1/ac2/inf1..inf4`, neue Kacheln `'c' + Date.now()` |
| `boards` | `id text pk, title text, info text, color text, ord int, hidden bool` | **Themen-Kacheln des TASKS-Tabs (RUNDE 132, fünfter Tab ganz rechts):** Aufgaben **ohne Wochentag**. Kacheln aussehen/bedienbar wie LISTEN (Titel, Farbton, Klappen, Langdruck-Ziehen über `ord`, `✕` löscht die Kachel **inkl. ihrer Tasks**). Die Tasks hängen an `tasks.day_key = boards.id` (ID-Regel `b<Zeitstempel>_<zähler>` — bleibt deutlich von ISO-Tag-Keys entfernt); `info` = editierbarer Notizblock („Infos", `\n` = neue Zeile, Markup wie überall, Auto-Bullets nur Anzeige — Hermes schreibt roh); `color` = dieselben sechs Töne oder NULL; Grant + Realtime vollständig. Leere Themen sind normal (Entwurfskarte „＋ Neues Thema" am Rasterende) |
| `carditems` | `id text pk, card_id text, label text, ord int, hidden bool` | **Legacy-Backup seit Runde 41** — die Punkte sind in `cards.info` zusammengezogen; die Seite liest die Tabelle nicht mehr |
| `people` | `id text pk, name text, initial text, color text, ord int, hidden bool` | Personen hinter der Task-Zuweisung (seit Runde 24). `tasks.who` = `people.id`; Seed `D` (Daniel), `T` (Tina); neue Personen `p` + Zeitstempel. `initial` leer = Seite nimmt den ersten Buchstaben des Namens. `color` = `rose/amber/lime/mint/sky/violet` oder `NULL` |
| `meals` | `id text pk, day_key text, title text, color text, ord int, hidden bool, src_id text` | **ESSEN-Tab (seit Runde 94):** ein Gericht pro Zeile. `day_key` ist HIER KEIN ISO-Datum, sondern die feste Wochenposition `'1'..'7'` (Mo..So) — die sieben Tageskoepfe baut die Seite selbst, sie sind nicht pflegbar und haben keine Tabelle. `ord` = Position unterhalb des Tageskopfs (fortlaufend ab 1 pro Tag). `color` = dieselben sechs Toene oder NULL. Gericht ziehen auf der Seite = Tag-Wechsel (`day_key`) + `ord` neu. `src_id` (seit Runde 107) = `dishes.id` des Bibliothekseintrags, aus dem das Gericht stammt — beim Umbenennen fuehrt die Seite genau DENSEN Eintrag um; Hermes sollte `src_id` setzen, wenn ein Gericht aus der Bibliothek geplant wird (sonst NULL, dann gilt der alte Titel als Anker). **Keine NOT NULL-Falle:** alle Spalten ausser `id` sind nullbar — partielle Upserts (`{id, color}`) sind erlaubt |
| `mealitems` | `id text pk, meal_id text, label text, done bool, ord int, hidden bool, src_ing text` | Zutaten-Zeilen eines Gerichts (ESSEN-Tab, seit Runde 94) — Verhalten wie Punkte in den Packlisten (Abhaken, ✕, Ziehen; Ziehen in ein anderes Gericht = `meal_id` wechselt). `ord` = Position innerhalb des Gerichts (ab 1). Keine NOT NULL ausser `id`. `src_ing` (seit Runde 124) = `ingredients.id` des Vorratseintrags, aus dem die Zutat stammt — Hermes sollte es setzen, wenn eine bekannte Vorratszutat geplant wird (sonst NULL; dann gilt der alte Label als Anker und die Seite bindet beim Umbenennen nach). **Pro Gericht keine Duplikate** (Nutzerentscheid Runde 124): pro Gericht jeder Label nur einmal |
| `ingredients` | `id text pk, label text, at timestamptz` | **Zutaten-Vorrat (seit Runde 124):** Label-Vorrat fuer den ESSEN-Tab (Muster `dishes`). Label eindeutig (Unique-Index ueber `lower(label)` — vor Neu-Anlage per `label=ilike.<label>` pruefen!). `at` = Zeitstempel der letzten Aenderung/Benutzung. Die Seite waehlt Zutaten daraus ueber den Popper an der Entwurfszeile und pflegt die Tabelle automatisch (Neueingabe/Umbenennen); Umbenennen eines Eintrags fuehrt alle Wochen-Zutaten darauf um. Seed `z_seed_<md5(lower(label))>` aus allen je benutzten Labels. Hermes schreibt Zutatennamen idealerweise gegen diesen Vorrat (gleiche id in `mealitems.src_ing`) |
| `dishes` | `id text pk, title text, items jsonb, at timestamptz` | **Gerichtsbibliothek (seit Runde 106):** Titel-Vorrat fuer den ESSEN-Tab. Titel eindeutig (Unique-Index ueber `lower(title)` — Duplikate verschmelzen nicht automatisch, vor dem Einlegen erst pruefen!). `items` = JSONB-Array der Zutaten-Labels (Snapshot zum Mitkopieren), `at` = Zeitstempel der letzten Aenderung. Am leeren Tag offeriert die Seite die Bibliothek alphabetisch; `✕` im Popper loescht den Eintrag hart. Die Seite pflegt die Tabelle automatisch (Anlegen/Umbenennen/Zutat-Aenderung) — Hermes zusaetzlich: siehe hermes-content.md Essensregel 6 |
| `events` | `id text pk, date_key text, end_key text, title text, time text, dur text, place text, url text, map text, text text, age text, price text, cat text, ord int, hidden bool, at timestamptz default now()` | **Termine des Familien-Newsletters (Tabelle seit RUNDE 189, Tab EVENTS kommt in Runde 190).** Befuellung NUR Hermes per REST nach jedem Newsletter-Lauf (donnerstags 19 Uhr) — die Seite liest nur. `date_key` = ISO-Datum des Termins (der EVENTS-Tab gruppiert nach Wochentag, Vergangenheit blendet automatisch aus), `end_key` = ISO-Datum bei Mehrtagesterminen (sonst NULL). `time` = Start `HH:MM` (leer = ganztägig), `dur` = Laenge als Freitext („90 Min" oder „10–18 Uhr"). `place` = Ortsname, `map` = Maps-Link, `url` = Detail-/Projektseite (der „Details →"-Link des Newsletters), `text` = 1–2 Saetze, `age` („ab 4 J.") / `price` („Eintritt 3,50–8 € · Aktion 1 €") als Meta-Chips, `cat` = `free_indoor` \| `free_outdoor` \| `paid_indoor` \| `paid_outdoor` (die Seite leitet den Kartenfarbton daraus ab: mint / himmel / violett / amber). `ord` = Reihenfolge innerhalb des Wochentags (ab 1), `hidden=true` = Termin weich ausblenden (Loeschen auf der Seite ist hartes DELETE). Alle Spalten ausser `id` nullbar (Teil-Upserts erlaubt). **Kein Emoji in den Textfeldern** (Seitenregel); Vorzeichen 📅/📍 erzeugt nur die Anzeige |

## Label-Konventionen

- Mengen im Text, nicht in `qty`: `8x T-Shirts`, `3-4x Hose`.
- Maps-Links im Task-Label als Markup: `[[Kino Toni|https://www.google.com/maps/...]]` — die Seite rendert daraus den Inline-Link; Hermes schreibt genauso.
- Fettdruck im Label als `**Text**` (seit Runde 17; wird in Tasks, Infozeilen, `cards`-Titel und `cards.info` gerendert).
- **Keine Emoji in Inhalten** (seit Runde 37): keine bildhaften Emoji in `tasks`, `items`, `lists`, `daynotes`, `cards` — der Bestandsbestand wurde am 15.12. bereinigt, neue Einträge schreibt Hermes ohne Emoji. **Seit Runde 54 ist auch `✓` in Inhalten verboten** (Bestand entfernt: `t18`, `t28`, `cards.inf4`) — der Haken ist nur ein UI-Symbol. Als Textzeichen ok: `→`, `·`.
- Farbton pro Kachel: Spalte `color` auf `lists`, `cards`, `daynotes` — erlaubt sind `rose`, `amber`, `lime`, `mint`, `sky`, `violet`; `NULL` = Standard (weiße Kachel). Auf der Seite waehlbar (Farb-Kreis rechts oben, Popup mit Weiss + 6 Toenen). Auch `people.color` nutzt dieselben Toene — die Wer-Bubble zeigt den Ton in voller Staerke (seit Runde 40). Achtung beim Schreiben per REST: `daynotes` hat PK `day_key` — Upsert mit `on_conflict=day_key`, bei `cards` muss `title` im Upsert-Body mitgegeben werden (NOT NULL — auch bei reinem `ord`-/`info`-Update).
- Infos-Kacheln (Runde 41): Titel = Kurzname/Stadt (Maps-Links als `[[Text|URL]]` auch im Titel erlaubt), alle Details stehen in EINEM Textblock `cards.info` — Zeilenumbruch `\n` = Stichpunkt, ` · ` entfällt. Eine Kachel loeschen = direkt `DELETE cards?id=eq.X` (Punkt-Tabelle `carditems` ist seit Runde 41 Legacy-Backup).
- Person zuweisen: `tasks.who` = `people.id` (nur Werte, die in `people` existieren — sonst zeigt die Seite „?"). Personen anlegen/umbenennen/loeschen per REST auf `people`; loeschen nur, wenn kein Task die Person nutzt (die Seite blockiert das ebenfalls).

## ID-Konventionen (neue IDs erzeugt Hermes so)

- `todos`: `t1..tNN` Bestandsreserven — **nie umnummerieren, nie wiederverwenden**.
- Tages-Tasks: migrierte behalten ihre `tN`-IDs; neue Tasks `'tk' + Date.now()` (Millisekunden), z. B. `tk1765700100123`.
- `items`: Seed-Bestand `iNN`; neue Items `'i' + Date.now()`.
- `lists`: Präfix = Kontext, frei wählbar aber stabil: `pk_*` (Packliste Reise: `pk_alfie`, `pk_freddie`, `pk_daniel`, `pk_tina`, `pk_common` = „Rest"; `pk_doc`/`pk_car`/`pk_health` wurden 15.12. endgültig gelöscht), `w2026-51_*` (Kalenderwoche), `geb261218_*` (Event).
- `tasks.day_key`: ISO-Datum, z. B. `2026-12-18`. Tagesblöcke (24.–26.12.) nutzen das Startdatum.
- `people`: Bestand `D`, `T`; neue Personen `'p' + Date.now()` (Millisekunden), z. B. `p1765700100123`. `initial` maximal zwei Buchstaben (Großbuchstaben), Spaltenbreiten auf der Seite gehen bis zwei Zeichen.
- `cards`: Umzugsbestand `ac1/ac2/inf1..inf4` (IDs behalten); neue Kacheln `'c' + Date.now()`, z. B. `c1765700300123`.
- `carditems`: **Legacy seit Runde 41** — Umzugsbestand `ci_ac1_1` … `ci_inf4_2` bleibt als Backup stehen, wird von der Seite nicht mehr gelesen; Details gehören in `cards.info`.
- `meals`: Seed-Dummys `m1..m8` (Runde 94); neue Gerichte `'m' + Date.now()` (Millisekunden). `day_key` = `'1'..'7'` (Mo..So), **kein ISO-Datum**.
- `mealitems`: Seed-Dummys `mi1..mi33`; neue Zutaten `'mi' + Date.now() + '_' + Index` (Runde 107 — ohne Index-Suffix kollidieren Zeilen derselben Millisekunde und verschmelzen per merge-duplicates).
- `dishes`: Seed `'g_seed_<meals.id>'`; neue Bibliothekseintraege `'g' + Date.now()` (Runde 106). Titel vor dem Einlegen auf vorhandenen Eintrag pruefen (`title=ilike.<titel>`), sonst entsteht ein Duplikat-Titel, den nur die Seite beim naechsten Autofill zusammenfuehrt.
- `ingredients`: Seed `'z_seed_<md5(lower(label))>'` (Runde 124); neue Vorratseintraege `'z' + Date.now() + '_' + Zaehler`. Label vor Neu-Anlage pruefen (`label=ilike.<label>`); beim Planen einer bekannten Zutat deren id als `mealitems.src_ing` mitschreiben.
- `events` (RUNDE 189): id stabil und selbst gewaehlt, Prafix `e`, z. B. `'e' + Date.now()`; **derselbe Termin bei Wiedervorlage dieselbe id** (Teil-Upsert fuehrt ihn um). Nach dem Newsletter-Lauf: alte Termine des Vorlaufs, die nicht mehr gelten, per `DELETE` entfernen oder `hidden=true` setzen; neue anlegen. Vorher GET (no-store) gegen `date_key=gte.<Montag>`, Duplikate am Ort+Titel pruefen. curl-Beispiel im Abschnitt Beispiel-Aufrufe.
- `lists.hidden=true` blendet eine ganze Liste aus; die Items bleiben unverändert erhalten.

## Regeln für Hermes

1. Erst GET (no-store), dann schreiben — bestehende `ord`/`hidden`-Werte respektieren.
2. Neues Item ans Listenende: `ord` = (max `ord` der Liste) + 1.
3. Wer-Zuweisung (`tasks.who`): genau ein Wert, und nur ein `id`, der aktuell in `people` (nicht hidden) existiert — sonst zeigt die Seite „?". Personen nie erfinden, erst `people` lesen.
4. Abhaken = `done=true` (die Seite räumt erledigte Punkte/Tasks ans Ende und zeigt sie nur auf das ✓ am Kartenkopf; dort holt das ✓ pro Zeile sie mit `done=false` zurück). Löschen = `DELETE` (endgültig, die Seite fragt nicht nach). `lists.hidden=true` setzt die UI nicht mehr — nur per API, und unaufgeräumte leere Listen besser vermeiden.
5. Umsortieren: `ord`-Werte per Upsert neu setzen. Die Seite sortiert per Drag & Drop (Griff ✥) und nummeriert `ord` dann fortlaufend ab 1 neu; beim Task-Drag ändert sich `day_key`, beim Punkt-Drag zwischen Listen `list_id`. Hermes hält sich an dieselbe Fortlaufend-Nummerierung.
6. Texte: Deutsch; Maps-Links nur in Task-Labels, Linktext = Familien-Ortsname (AGENTS.md-Konvention).
7. Neue Listen (z. B. Wochenliste, neue Reise): einfach `lists`-Zeile + `items`-Zeilen mit passendem `list_id` anlegen — kein SQL, kein Code nötig.

## Sichere Arbeit (Guardrails, seit Runde 81)

1. **Hartes `DELETE` nur auf ausdrücklichen, einzeln genannten Auftrag** („lösch Punkt X"). Bei
   mehrdeutigen Chat-Aufträgen („räum mal auf") erst nachfragen. Tage weich ausblenden geht immer:
   `daynotes.hidden=true`.
2. **Massenaktionen (> ~5 Zeilen schreiben/löschen):** vorher den letzten Schnappschuss prüfen
   (`GET backups?order=at.desc&limit=1`) und ggf. selbst einen manuellen Snapshot anlegen
   (gleiche Schritte wie unten im Restore-Kapitel: GET jede Tabelle → POST nach `backups`).
3. **Tabellen `backups`, `keepalive` und `backup_*` sind tabu** (nie schreiben, nie löschen).
4. Nur die Inhaltstabellen aus der Tabelle oben beschreiben; **DDL ist tabu** (Tabellen/Spalten
   ändert nur der Nutzer bzw. OpenCode per SQL).
5. Bestandsänderungen erst GET, dann Upsert mit `on_conflict` (partial Upserts sind sicher —
   nicht genannte Spalten bleiben unverändert); `ord` nie raten, sondern aus `max(ord)+1` bzw.
   aktueller Tagesliste ableiten.
6. Nach Bulk-Aktionen zur Kontrolle erneut GETen und die betroffenen IDs im Chat nennen.

## Wiederherstellung (Restore-Rezept, seit Runde 81)

Der Workflow **keepalive** (GitHub Actions, täglich 06:23 UTC + manuell auslösbar) schreibt pro Lauf
einen Schnappschuss der 6 Inhaltstabellen in `backups` (`id` = `JJJJ-MM-TT_HHMM_<tabelle>`,
`rows` = JSON-Array aller Zeilen). Aufbewahrung 14 Tage.

- **Letzten Stand einer Tabelle finden:**
  `GET /rest/v1/backups?tbl=eq.tasks&order=at.desc&limit=1&select=id,at,rows`
- **Zurückschreiben** (Upsert aller Zeilen des Backups — überschreibt den Current, NICHT gelöschte
  Zeilen kommen zurück):
  ```bash
  curl -s "https://myecfezqculekkiovsyb.supabase.co/rest/v1/backups?tbl=eq.tasks&order=at.desc&limit=1&select=rows" \
    -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" -H "cache-control: no-store" \
  | jq -r '.[0].rows' \
  | curl -X POST "https://myecfezqculekkiovsyb.supabase.co/rest/v1/tasks?on_conflict=id" \
      -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" -H "Content-Type: application/json" \
      -H "Prefer: resolution=merge-duplicates,return=minimal" -d @-
  ```
- Der Restore ist **additiv**: In der Tabelle vorhandene, aber im Backup nicht enthaltene Zeilen
  (nach dem Backup neu angelegt) bleiben erhalten — zum harten Zurücksetzen müsste man sie
  einzeln löschen (nur nach ausdrücklicher Nutzer-Anweisung).
- Ganzer Tag wiederherstellen = Restore von `daynotes` **und** `tasks` (und ggf. `items`,
  `lists`, `cards`, `people` analog).

## Beispiel-Aufrufe (curl)

```bash
#alle sichtbaren Items einer Liste
curl "https://myecfezqculekkiovsyb.supabase.co/rest/v1/items?list_id=eq.pk_alfie&hidden=eq.false&order=ord&select=*" -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" -H "cache-control: no-store"

#neues Item anlegen
curl -X POST "https://myecfezqculekkiovsyb.supabase.co/rest/v1/items?on_conflict=id" \
  -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates,return=minimal" \
  -d '{"id":"i1765700000","list_id":"pk_alfie","label":"Regenhose","qty":1,"ord":14}'

#Item umbenennen (qty ungenutzt — Mengen im Label-Text)
-d '{"id":"i1765700000","label":"Regenhose + Regenjacke"}'

#Punkt/Task/Liste endgültig löschen (DELETE ist auf items + tasks + lists erlaubt; Liste erst ohne Punkte loeschen: DELETE items?list_id=eq.X, dann DELETE lists?id=eq.X)
curl -X DELETE "https://myecfezqculekkiovsyb.supabase.co/rest/v1/items?id=eq.i1765700000" \
  -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY"

#Liste nur per API ausblenden (UI bietet das nicht mehr an)
curl -X POST ".../rest/v1/lists?on_conflict=id" -H ... \
  -d '{"id":"w2026-51_woche","hidden":true}'

#neue Wochenliste samt Punkt anlegen
curl -X POST ".../rest/v1/lists?on_conflict=id" -H ... \
  -d '{"id":"w2026-51_woche","title":"Woche 51 zu Hause","kind":"week","ord":7}'
curl -X POST ".../rest/v1/items?on_conflict=id" -H ... \
  -d '{"id":"i1765700001","list_id":"w2026-51_woche","label":"Adventskranz nachkaufen","qty":1,"ord":1}'

#Task für einen Tag anlegen (dynamische Tages-Tasks)
curl -X POST ".../rest/v1/tasks?on_conflict=id" -H ... \
  -d '{"id":"tk1765700100","day_key":"2026-12-18","label":"Torte für den Kindergeburtstag backen","who":"T"}'

#Thema (TASKS-Tab, RUNDE 132) anlegen und Task daran haengen — day_key = boards.id, KEIN ISO-Datum
curl -X POST ".../rest/v1/boards?on_conflict=id" -H ... \
  -d '{"id":"b1765700200","title":"Umbau & Behoerden","info":"Was ist noch offen?\nFahrzeugumeldung","color":null,"ord":9}'
curl -X POST ".../rest/v1/tasks?on_conflict=id" -H ... \
  -d '{"id":"tk1765700210","day_key":"b1765700200","label":"Zulassungsstelle anrufen","who":"D","ord":1}'

#Tages-Infos setzen (RUNDE 125; RUNDE 160 umbenannt, vorher "Tages-Agenda" - Feld daynotes.info unveraendert; \n = neue Zeile, [[Text|URL]]-Markup erlaubt)
curl -X POST ".../rest/v1/daynotes?on_conflict=day_key" -H ... \
  -d '{"day_key":"2026-12-19","info":"Großeltern-Tag\nNachmittag: [[Kino Toni|https://maps.google.com/?q=Kino+Toni]]"}'

#Termin im Tab EVENTS anlegen (RUNDE 189; Felder siehe Tabellen-Tabelle; cat steuert den Kartenfarbton)
curl -X POST ".../rest/v1/events?on_conflict=id" -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" \
  -H "Content-Type: application/json" -H "Prefer: resolution=merge-duplicates,return=minimal" \
  -d '{"id":"e1766200000001","date_key":"2026-12-19","end_key":null,"title":"Ladislaus & Annabella (Eberswalde)","time":"10:30","dur":"45 Min","place":"Paul-Wunderlich-Haus, Am Markt 1","map":"https://maps.google.com/?q=Paul-Wunderlich-Haus","url":"https://example.org/ladislaus","text":"Leise Weihnachtsgeschichte vom Baeren und einer Puppe, Puppentheater bei der 1015.","age":"ab 4 J.","price":null,"cat":"free_indoor","ord":1}'

#Mehrtagestermin (end_key = zweiter Tag; Kalender-Vorlage der Seite macht daraus EINEN Termin)
  -d '{"id":"e1766200000002","date_key":"2026-12-19","end_key":"2026-12-20","title":"Wichtelzauber im Barnim Panorama (Wandlitz)","time":"10:00","dur":"10-18 Uhr","place":"BARNIM PANORAMA","map":"https://maps.google.com/?q=Barnim+Panorama","url":null,"text":"Exit-Game-Rallye durchs Agrarmuseum.","age":null,"price":"Eintritt 3,50-8 EUR · Aktion 1 EUR","cat":"paid_indoor","ord":2}'

#Newsletter-Lauf: Bestand des laufenden Monats lesen, Vorlauf-Termine die nicht mehr gelten loeschen
curl ".../rest/v1/events?date_key=gte.2026-12-14&select=id,date_key,title&order=date_key" -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" -H "cache-control: no-store"
curl -X DELETE ".../rest/v1/events?id=eq.e1766200000001" -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY"

#Tageskarte ausblenden / wieder zeigen (Runde 51: daynotes nur noch color/hidden — Inhalte als Tasks pflegen!)
curl -X POST "https://myecfezqculekkiovsyb.supabase.co/rest/v1/daynotes?on_conflict=day_key" \
  -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates,return=minimal" \
  -d '{"day_key":"2026-12-20","hidden":true}'

#Neuen Tag anlegen (RUNDE 72: day_key = ISO-Datum, Titel im Seitenformat, ord nach Datum einordnen und hoehere ord nachziehen)
curl -X POST "https://myecfezqculekkiovsyb.supabase.co/rest/v1/daynotes?on_conflict=day_key" \
  -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates,return=minimal" \
  -d '[{"day_key":"2026-12-24","title":"Do, 24.12.","ord":12,"hidden":false},{"day_key":"2026-12-27","title":"So, 27.12.","ord":13,"hidden":false}]'

#Unterkunfts-/Info-Kachel anlegen/aendern (Infos-Tab, Runde 41; Titel = Stadt/Kurzname, Details in info, \n = neue Zeile)
curl -X POST ".../rest/v1/cards?on_conflict=id" -H ... \
  -d '{"id":"c1765700300123","title":"Eisenach","info":"[[B&B Eisenach|https://www.google.com/maps/...]]\n29.–30.12.\nFamilienzimmer","ord":7,"hidden":false}'

#Kachel endgültig loeschen
curl -X DELETE ".../rest/v1/cards?id=eq.c1765700300123" -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY"

#Person anlegen und Tasks zuweisen (people.id = tasks.who)
curl -X POST ".../rest/v1/people?on_conflict=id" -H ... \
  -d '{"id":"p1765700220","name":"Alfie","initial":"A","color":"mint","ord":3,"hidden":false}'
curl -X POST ".../rest/v1/tasks?on_conflict=id" -H ... \
  -d '{"id":"tk1765700100123","who":"p1765700220"}'

#ESSEN-Tab (Runde 94): Gericht anlegen (day_key '1'..'7' = Mo..So, KEIN ISO-Datum; ord = Position unter dem Tageskopf)
curl -X POST ".../rest/v1/meals?on_conflict=id" -H ... \
  -d '{"id":"m1765700400123","day_key":"3","title":"Kartoffelsuppe","ord":3,"hidden":false}'
#Zutat zu einem Gericht anlegen (meal_id = meals.id; ord = Position in der Zutat(enliste) des Gerichts)
curl -X POST ".../rest/v1/mealitems?on_conflict=id" -H ... \
  -d '{"id":"mi1765700400456","meal_id":"m1765700400123","label":"Kartoffeln","ord":1,"hidden":false}'
#Gericht auf anderen Tag schieben (Partien-Upsert ok — Spalten bis auf id nullbar)
curl -X POST ".../rest/v1/meals?on_conflict=id" -H ... -d '{"id":"m4","day_key":"5"}'
```
