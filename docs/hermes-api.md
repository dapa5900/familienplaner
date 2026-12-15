# Familienplaner — Supabase-API-Konferenz für Hermes

Projekt: `S:\OneDrive - ProSiebenSat.1 Media SE\FileExchange\VibeCoding\familienplaner`
Gemeinsame Referenz: `AGENTS.md`. Diese Datei ergänzt: wie Hermes Inhalte direkt in Supabase schreibt (statt nur `data/todo.md` zu pflegen und die Seite neu generieren zu lassen).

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
- Löschen ist hart: `DELETE /rest/v1/{items|tasks|lists}?id=eq.X` ist erlaubt (anon hat DELETE auf `items`, `tasks` und seit 15.12. auch `lists`). Eine Liste loeschen nimmt in der UI alle ihre Punkte mit (`DELETE items?list_id=eq.X` zuerst); beim Anlegen neuer Listen per API `ord` mitgeben (Sortierung = `ord` aufsteigend). `hidden` bleibt als Reservefeld bestehen, wird von der Seite aber nicht mehr gesetzt oder ausgewertet.

## Tabellen (Stand 15.12.2026)

| Tabelle | Spalten | Zweck |
|---|---|---|
| `todos` | `id text pk, done bool, who text` | Legacy-Reserve (statische tN-Status), nicht mehr seitengeführt |
| `items` | `id text pk, list_id text, qty int, label text, done bool, ord int, hidden bool` | Punkte in (Pack-)Listen; `qty` ungenutzt — Mengen stehen im Text |
| `lists` | `id text pk, title text, kind text, ord int, hidden bool` | Listen selbst: Titel, Reihenfolge, sichtbar/versteckt |
| `tasks` | `id text pk, day_key text, label text, who text, done bool, ord int, hidden bool` | Tages-Tasks (LIVE seit 14.12., migriert von den tN) |
| `daynotes` | `day_key text pk, info text, color text, hidden bool` | Info-/Timing-Zeile pro Tageskarte (seit 15.12. auch auf der Seite editierbar); `day_key` = `data-date` der Karte (bei Mehrtageskarten der erste Tag). `hidden=true` blendet die Tageskarte aus (weicher Schnitt — die Tasks des Tages bleiben unverändert); die Seite bietet das ueber das `✕` im Kartenkopf an, Zurueckholen laeuft dort nur ueber `↶`/`↷` (der Stapel ist clientseitig) — dauerhaft also per Upsert `hidden=false` |
| `accom` | `id text pk, label text, ord int, hidden bool` | Unterkunfts-Karten (seit 15.12. Runde 17; auf der Seite editierbar, ID-Präfix `ac`) |
| `infonotes` | `id text pk, label text, ord int, hidden bool` | Info-Abschnitte im Block „Informationen" (seit 15.12. Runde 17; auf der Seite editierbar, ID-Präfix `inf`) |
| `people` | `id text pk, name text, initial text, color text, ord int, hidden bool` | Personen hinter der Task-Zuweisung (seit Runde 24). `tasks.who` = `people.id`; Seed `D` (Daniel), `T` (Tina); neue Personen `p` + Zeitstempel. `initial` leer = Seite nimmt den ersten Buchstaben des Namens. `color` = `rose/amber/lime/mint/sky/violet` oder `NULL` |

## Label-Konventionen

- Mengen im Text, nicht in `qty`: `8x T-Shirts`, `3-4x Hose`.
- Maps-Links im Task-Label als Markup: `[[Kino Toni|https://www.google.com/maps/...]]` — die Seite rendert daraus den Inline-Link; Hermes schreibt genauso.
- Fettdruck im Label als `**Text**` (seit Runde 17; wird in Tasks, Infozeilen, `accom` und `infonotes` gerendert).
- **Keine Emoji in Inhalten** (seit Runde 37): keine bildhaften Emoji in `tasks`, `items`, `lists`, `daynotes`, `accom`, `infonotes` — der Bestandsbestand wurde am 15.12. bereinigt, neue Einträge schreibt Hermes ohne Emoji. Als Textzeichen ok: `✓` am Satzende, `→`, `·`.
- Farbton pro Kachel: Spalte `color` auf `lists`, `accom`, `infonotes`, `daynotes` — erlaubt sind `rose`, `amber`, `lime`, `mint`, `sky`, `violet`; `NULL` = Standard (weiße Kachel). Auf der Seite waehlbar (Farb-Kreis rechts oben, Popup mit Weiss + 6 Toenen). Achtung beim Schreiben per REST: `daynotes` hat PK `day_key` — Upsert mit `on_conflict=day_key`, bei `accom`/`infonotes` muss `label` im Upsert-Body mitgegeben werden (NOT NULL).
- Person zuweisen: `tasks.who` = `people.id` (nur Werte, die in `people` existieren — sonst zeigt die Seite „?"). Personen anlegen/umbenennen/loeschen per REST auf `people`; loeschen nur, wenn kein Task die Person nutzt (die Seite blockiert das ebenfalls).

## ID-Konventionen (neue IDs erzeugt Hermes so)

- `todos`: `t1..tNN` Bestandsreserven — **nie umnummerieren, nie wiederverwenden**.
- Tages-Tasks: migrierte behalten ihre `tN`-IDs; neue Tasks `'tk' + Date.now()` (Millisekunden), z. B. `tk1765700100123`.
- `items`: Seed-Bestand `iNN`; neue Items `'i' + Date.now()`.
- `lists`: Präfix = Kontext, frei wählbar aber stabil: `pk_*` (Packliste Reise: `pk_alfie`, `pk_freddie`, `pk_daniel`, `pk_tina`, `pk_common` = „Rest"; `pk_doc`/`pk_car`/`pk_health` wurden 15.12. endgültig gelöscht), `w2026-51_*` (Kalenderwoche), `geb261218_*` (Event).
- `tasks.day_key`: ISO-Datum, z. B. `2026-12-18`. Tagesblöcke (24.–26.12.) nutzen das Startdatum.
- `people`: Bestand `D`, `T`; neue Personen `'p' + Date.now()` (Millisekunden), z. B. `p1765700100123`. `initial` maximal zwei Buchstaben (Großbuchstaben), Spaltenbreiten auf der Seite gehen bis zwei Zeichen.
- `lists.hidden=true` blendet eine ganze Liste aus; die Items bleiben unverändert erhalten.

## Regeln für Hermes

1. Erst GET (no-store), dann schreiben — bestehende `ord`/`hidden`-Werte respektieren.
2. Neues Item ans Listenende: `ord` = (max `ord` der Liste) + 1.
3. Wer-Zuweisung (`todos.who`, `tasks.who`): genau ein Wert, nur `D` oder `T`.
4. Abhaken = `done=true` (die Seite räumt erledigte Punkte/Tasks ans Ende und zeigt sie nur auf das ✓ am Kartenkopf; dort holt das ✓ pro Zeile sie mit `done=false` zurück). Löschen = `DELETE` (endgültig, die Seite fragt nicht nach). `lists.hidden=true` setzt die UI nicht mehr — nur per API, und unaufgeräumte leere Listen besser vermeiden.
5. Umsortieren: `ord`-Werte per Upsert neu setzen. Die Seite sortiert per Drag & Drop (Griff ✥) und nummeriert `ord` dann fortlaufend ab 1 neu; beim Task-Drag ändert sich `day_key`, beim Punkt-Drag zwischen Listen `list_id`. Hermes hält sich an dieselbe Fortlaufend-Nummerierung.
6. Texte: Deutsch; Maps-Links nur in Task-Labels, Linktext = Familien-Ortsname (AGENTS.md-Konvention).
7. Neue Listen (z. B. Wochenliste, neue Reise): einfach `lists`-Zeile + `items`-Zeilen mit passendem `list_id` anlegen — kein SQL, kein Code nötig.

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

#Info-/Timing-Zeile einer Tageskarte setzen (erscheint unter dem Datum, auf der Seite editierbar)
curl -X POST "https://myecfezqculekkiovsyb.supabase.co/rest/v1/daynotes?on_conflict=day_key" \
  -H "apikey: $SB_KEY" -H "Authorization: Bearer $SB_KEY" \
  -H "Content-Type: application/json" \
  -H "Prefer: resolution=merge-duplicates,return=minimal" \
  -d '{"day_key":"2026-12-18","info":"Kita-Weihnachtsfeier · Alfie 14:15 zum Kindergeburtstag"}'

#Unterkunft anlegen/aendern (Block "Unterkunfte"; Label mit [[..|..]] und **fett**)
curl -X POST ".../rest/v1/accom?on_conflict=id" -H ... \
  -d '{"id":"ac1765700200","label":"[[Pension Eisenach|https://www.google.com/maps/...]] · 29.–30.12. · **reserviert**","ord":3,"hidden":false}'

#Info-Abschnitt im Block "Informationen" anlegen/aendern
curl -X POST ".../rest/v1/infonotes?on_conflict=id" -H ... \
  -d '{"id":"inf1765700210","label":"🎄 **Silvester:** bei Freunden, Mitbringen abgesprochen","ord":5,"hidden":false}'

#Person anlegen und Tasks zuweisen (people.id = tasks.who)
curl -X POST ".../rest/v1/people?on_conflict=id" -H ... \
  -d '{"id":"p1765700220","name":"Alfie","initial":"A","color":"mint","ord":3,"hidden":false}'
curl -X POST ".../rest/v1/tasks?on_conflict=id" -H ... \
  -d '{"id":"tk1765700100123","who":"p1765700220"}'
```
