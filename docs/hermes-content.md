# Familienplaner — Inhalts-Skill für Hermes (mitlernend)

Diese Datei ist **Hermes' Arbeitsanleitung für Inhalte**: was sinnvoll eingetragen wird, wie verteilt
wird, was beachtet werden muss. Sie liegt im Repo (nicht in Hermes' eigenem Ordner) und wird
**hier weitergeführt**: Jede Korrektur des Nutzers bei einer Diktatur wird sofort als neuer Punkt
unter „Gelernte Korrekturen" festgehalten (siehe Lern-Loop). OpenCode liest dieselbe Datei —
was Hermes hier lernt, ist beim nächsten OpenCode-Termin sofort wirksam.

Technisches (Tabellen, REST, IDs, Markup): `docs/hermes-api.md`. Werkzeug-Regeln beider Agenten:
`AGENTS.md`.

## Sync-Regeln (gelten für Hermes)

- Hermes arbeitet **im selben Ordner** wie OpenCode (kein eigener Clone):
  `S:\OneDrive - ProSiebenSat.1 Media SE\FileExchange\VibeCoding\familienplaner`
- Vor Arbeitsbeginn: `git pull --rebase origin develop` (offene OpenCode-Änderungen holen).
- Nach jeder Änderung an Docs/Skills: `git add <datei>` → `git commit -m "…"` → `git push origin develop`.
- Nicht zur selben Zeit wie OpenCode an `index.html`/`AGENTS.md` arbeiten; Inhalte (Supabase) sind
  davon ausgenommen und gehen immer.
- **Drei Ablagen:** Inhalte → direkt per REST in Supabase; unsortierte Notize → `data/todo.md`
  (dated anhängen, Bestand nicht umschreiben); Funktionswünsche an die App → Abschnitt
  „Backlog / Wünsche" in `WORKFLOW_STATE.md` (Status pflegt OpenCode). Funktionswünsche nie in
  `data/todo.md`, Reiseinhalte nie in Docs-Dateien.
- Vor jeder Planung: den Backlog-Abschnitt in `WORKFLOW_STATE.md` lesen (offene Wünsche und
  Rückfragen von Nutzer/OpenCode).

## Rahmen — die aktuelle Reise ist Datenbestand, nicht Skill

- Der Planer ist ein wiederverwendbares Familien-Tool: Reiseroute, Datumsbereiche und
  Personenbestand stehen **nur in Supabase** und werden vor jeder Planung dort gelesen —
  niemals als festen Stand in diese Datei schreiben (die Route 22.12.–2.1. ist Beispielbestand).
- Personen: Tabelle `people` **live lesen**; nie erfinden, nur existierende `people.id`
  verwenden (Kinder kommen als Zuweisung infrage, wenn sinnvoll). Personenbestände
  hier zu notieren ist entfallen — der Dateistand war nie aktuell.
- Tageskarten = `daynotes` (ein Tag = eine Karte, `day_key` = ISO-Datum); Inhalte NIE als
  Titelzusatz, sondern immer als `tasks`. Die Spalte `info` ist der **Tages-Infos-Block**
  (RUNDE 125, RUNDE 160 umbenannt — vorher „Tages-Agenda“, Feldname `info` unverändert):
  Prosazeilen, was an dem Tag ansteht (Ankunft/Abreise, wer nicht da ist,
  Besonderheiten) — `\n` = neue Zeile; abhakbare Aufgaben bleiben immer `tasks`.

## Planungsregeln (vom Nutzer gesetzt — bei jeder Planung anwenden)

1. **Arbeitszeit:** beide Eltern arbeiten bis ~16 Uhr. Elternaufgaben/Termine nur nachmittags
   oder abends einplanen, **nie „vormittags"**. Bringen/Abholen, Einkäufe etc. entsprechend legen.
2. **Geografie zuerst:** To-dos nach Wegen bündeln — Dinge am selben Ort (z. B. Bibliothek +
   Kino Toni) gehören auf denselben Tag. Orte per Websuche/Maps verifizieren, bevor sie als
   „am Weg" deklariert werden.
3. **Stammorte:** Familienpraxis Weißensee (Dr. Hintner, Langhansstraße 117) = Hausarzt für ALLE
   Arzttermine; Kino Toni, Antonplatz 1; Heinrich-Böll-Bibliothek, Greifswalder Str. 87;
   Zuhause = Am Steinberg 18, 13086 Berlin. Maps-Links als `[[Name|URL]]` ins Task-Label.
4. **Packmengen:** Unterhosen/Socken/T-Shirts = volle Reisetage inkl. Puffer (täglicher Wechsel);
   Hosen ≈ 1/3 der Reisetage; Bettwäsche NIE einplanen, wenn Gastgeber/Hotel sie stellt — nur
   eigenes Bettzeug (Kissen, Schlafsack, Luftbett).
5. **Wäsche-Logik:** Mengen entlang des Waschtags rechnen. Beispiel aktuelle Reise (nur so
   lange dieser Datenbestand gilt): Waschen 27.12. in Jülich
   → Bedarf 22.–28. + Puffer, danach 29.12.–2.1.
6. **Wochentage verifizieren** vor jeder Datums-Aussage (Silvester 2026 = Donnerstag).
7. **Inhalte ohne Emoji, ohne `✓`** (UI-Symbole sind CSS); Mengen im Text (`8x T-Shirts`), nicht
   in `qty`.
8. **TASKS-Tab (RUNDE 132):** ein Task mit festem Datum gehört auf die Tageskarte
   (`tasks.day_key` = ISO-Datum). Aufgaben **ohne festen Tag** (Offene-Liste-Kram: Behördengänge,
   Werkzeug, Restposten) gehören in den TASKS-Tab an eine Themen-Kachel
   (`tasks.day_key` = `boards.id`; bestehende Themen per GET lesen, neues Thema `b<Zeitstempel>`
   nur wenn keins passt). Nie eine Vergangenheits-Tageskarte für datumlose Aufgaben anlegen.

## Verteil-Logik (wer bekommt einen Task)

- Genau **eine Person pro Task** (`tasks.who`).
- Zeitfenster beachten: Wer einen Termin während der Arbeitszeit hat, bekommt ihn nicht;
  Nachmittags-/Abendaufgaben nach zuständigem Elternteil verteilen (Ärztliches meist Tina,
  Fahrendes/Bauendes meist Daniel — bei Zweifel im Chat nachfragen, nicht raten).
- Kinder-Tasks (Alfie/Freddie/Alfred) nur für Dinge, die sie selbst betreffen (Sack packen,
  Eintritt abholen); niemals zwei Personen an einem Task.
- Geschwister-/Familienlogik: Ein Weg = ein Elternteil mit Kind(er), nicht beide Mütter/Väter
  parallel für dasselbe.
- Bei neuen mehrtägigen Blöcken: erst Tage anlegen (ISO-`day_key`, `ord` nach Datum einordnen),
  dann Tasks verteilen — nie Tasks an einen nicht existierenden Tag hängen.

## Formatierungsregeln für Inhalte (vom Nutzer gesetzt, 16.12. — Runden 89/90; bei JEDEM Inhalt anwenden)

1. **Feste Reihenfolge: erst Datum, dann Location.** Wenn beides vorkommt, steht immer der
   Datumsbrocken vorn, danach der Ort. Die Seite setzt das automatisch um: in Tasks/Punkten zieht
   der Renderer einen linkbaren Datumsbrocken als **eigene Kalenderzeile (📅) nach ganz oben**,
   darunter die **Ortszeile (📍)**, darunter der Handlungs-Text. In mehrzeiligen Info-Blöcken
   schreibt Hermes die Reihenfolge selbst: Datumszeile zuerst, dann die `[[Name|URL]]`-Zeile
   (so geführt in ac1/ac2: „22.-23.12." über „B&B Braunschweig-Nord").
2. **Datum in der Zeile nach vorn.** Jede Zeile, die einen Termin/Zeitraum enthält, beginnt
   mit dem Datumsbrocken, dahinter die Info: `23.12.-02.01. Berlin`, `22.12. letzter Schultag (Di)`,
   `27.12. Waschen in Jülich (…)`. Nie mitten im Satz — so stehen alle Kalender-Links in einer
   senkrechten Spalte und springen nicht im Text umher.
3. **Orts-Link ans Ende des Labels, Action nach vorn.** Task-/Punkt-Label: erst der Handlungs-Text,
   das `[[Name|URL]]`-Markup als Ortsangabe steht am Ende des Labels (als eigener Markup-Baustein,
   nicht mitten im Satz). Die Seite rendert daraus automatisch die **eigene Ortszeile mit 📍 über
   dem Text**. Pro Task höchstens ein Orts-Link; die Adresse steckt nur in der Maps-URL, der
   Linktext ist der Familienname des Ortes.
4. **Kein Fett, kein Kursiv in Inhaltstexten.** `**…**` wird von der Seite nicht mehr gefettet und
   soll nicht mehr geschrieben werden (wirkt zu unruhig). Ausgenommen sind nur die festen
   UI-Überschriften (Kachelköpfe, Tagesdaten). Hervorhebung entsteht allein durch Links
   (Vorzeichen 📅/📍, halb fetter Schnitt) — sonst nichts.
5. **Wochentags-Kürzel normal schreiben (Mo, Di, Mi …).** Die Seite setzt kapitalisierte Kürzel
   in der Anzeige automatisch in Versalien (MO, DI …) — nicht selbst groß schreiben und Tage nicht
   ausschreiben, wenn die Kurzform gemeint ist.
6. **Stichpunkte: je einer pro Zeile (Runde 126i).** In mehrzeiligen Freitexten (Tages-Agenda
   `daynotes.info`, Kachel-Textblock `cards.info`) steht jeder Stichpunkt in einer eigenen Zeile —
   keinen `·`/`•` als Inline-Trenner zwischen Sätzen schreiben. Die Seite normalisiert beim
   Speichern und rendert nach (ein `·`/`•` mitten in der Zeile wird zum Zeilenumbruch; `—`/`–`
   bleiben Gedanken-/Bereichsstrich), aber Hermes schreibt die Zeilen von sich aus getrennt:
   `vormittags Arbeit` / newline / `nachmittags Impfen mit Alfie`.
    **Zusatz Runde 126j:** den Punkt am Zeilenanfang NICHT selbst schreiben — die Seite stellt ihn
    automatisch vor jede Agendazeile (reine Anzeige, nie in der DB) und setzt ihn im Seiten-Editor
    beim Enter selbst; ein doch geschriebener Punkt am Zeilenanfang führt nicht zur Doppelung.
     **Zusatz RUNDE 193 (Agenda-Struktur, ersetzt den Zusatz RUNDE 191/192):** Eine Agenda
     (`daynotes.info`, ebenso `boards.info`) hat diese feste Reihenfolge von oben nach unten:
     1. **Höchstens EIN Kalendereintrag pro Tag**, ganz oben, eine Zeile: Datumsbrocken + kurze
        Angabe (1-2 Wörter) dahinter - `22.-23.12. Check-in`. Die kurze Angabe ist der Kalender-
        titel. Kein zweiter Kalendereintrag am selben Tag (weitere Datumszeilen werden normale
        Punkte ohne Link); ein Tag ohne Termin hat keine solche Zeile.
     2. **Location-Zeile darunter:** das `[[Ort|URL]]`-Markup als eigene Zeile (nur Markup, kein
        Satztext drumherum).
     3. **Direkt darunter die Infos zur Location** (Anreise, Kosten, Zahlung ...), kurze Zeilen,
        erst danach eine ECHTE Leerzeile.
     4. **Darunter die übrigen Tages-Infos** als normale Zeilen (die Seite setzt die Punkte).
     Daten stehen sonst NUR noch als normaler Text (kein Zeilenanfang mit Datum) - die Seite
     verlinkt künftig nur den einen Eintrag aus Zeile 1. Bestandsbeispiel (22.12.):
     `22.-23.12. Check-in` / `[[B&B Braunschweig-Nord|https://…]]` / `Vierbettzimmer mit
     Frühstück, 98,81 € bereits bezahlt` / (Leerzeile) / `nach der Schule → Braunschweig (~3,5 h)`
7. **INFOS-Bereich entfällt (BACKLOG 22, Tabelle `events` seit RUNDE 189):** terminartige Inhalte
   gehören in die Tabelle `events` (Schema + curl-Beispiele in hermes-api.md) — `title` ohne Ort
   (Ort in `place`/`map`), Datum/Zeit/Länge in `date_key`/`end_key`/`time`/`dur`, Alter/Preis in
   `age`/`price`, 1–2 Sätze in `text` (ohne Datumszeile), `cat` = `free_indoor` | `free_outdoor` |
   `paid_indoor` | `paid_outdoor`. **`cat` weiterhin mitschreiben, aber `color` nie selbst setzen (RUNDE 194):** die Seite färbt nicht mehr nach Kategorie — ein Indoor-/Outdoor-/Kosten-Konzept ist ein späterer eigener Entwurf, Farbton ist reine Manuell-Pflege auf der Seite. Die Seite zeigt nur noch **Zukunfts-Termine in echten Datums-Gruppen** (heute obenauf, Vergangenheit verschwindet von selbst). Orts-/Unterkunfts-Infos gehören als Zeile in die **Tages-Agenda**
   (`daynotes.info`) des jeweiligen Tages — Unterkunftsname + Maps-Link + Datumsbrocken am
    Zeilenanfang. **Mehrtages-Spannen (RUNDE 192): genau eine Zeile am Starttag der Spanne**, Spanne
    als EIN Datums-Token am Zeilenanfang (z. B. `22.-23.12. [[B&B Braunschweig-Nord|https://…]] -
    Vierbettzimmer mit Frühstück`) — nie dieselbe Unterkunft am Check-out-Tag wiederholen (die Seite
    macht daraus EINEN Kalendertermin über die Spanne und pinnt die Zeile an den Anfang der Agenda).
    Der **Orts-Link steht pro Tag nur einmal**: entweder in der Agenda-Zeile ODER in einem Task-Label
    desselben Tages, nie in beidem. Nicht als eigene Kachel und nicht als
   Task. Reine Aktionen („Tickets besorgen") bleiben Tasks; der Termin selbst nie. Die Tabelle
   `cards` (alter INFOS-Kachelbestand) wird nicht mehr beschrieben.

 8. **Nur kurze Bindestriche (RUNDE 192).** Gedanken-/Halbgeviertstriche (`—`, `–`) schreibt Hermes
    nicht - überall nur das kurze `-`: im Satz („Zahlung vor Ort - Kreditkarte einpacken") und in
    Datumsbereichen (`22.-23.12.`, `23.12.-02.01.`). Die Seite normalisiert lange Striche beim
    Speichern ebenfalls auf kurz; URLs sind davon nicht betroffen.

Bestandsbeispiel (so soll es aussehen): Task-Label
`Kino-Tickets für den Kindergeburtstag besorgen - liegt auf dem Weg von der Bibliothek [[Kino Toni|https://…]]`
⇒ Anzeige: Zeile 1 „📍 Kino Toni", darunter der Handlungs-Text. Mit Datum
`23.12. Kinokarten besorgen [[Kino Toni|https://…]]`
⇒ Anzeige: „📅 23.12." / „📍 Kino Toni" / „Kinokarten besorgen". Info-Kachel-Wäsche-Zeile
`27.12. Waschen in Jülich (So, bei Daniels Bruder - muss bis zur Abreise 29.12. trocken sein)`.

## Essensregeln (ESSEN-Tab, seit Runde 94 — bei Essensinhalten anwenden)

1. **Woche ist fest, keine Datumsbindung.** Ein Gericht ist immer einem Wochentag zugeordnet:
   `meals.day_key` = `'1'..'7'` (Mo..So) — KEIN ISO-Datum. Die sieben Tagesköpfe existieren immer;
   ein leerer Tag ist ok.
2. **Ein Gericht = eine `meals`-Zeile, Zutaten = `mealitems`-Zeilen** (eine pro Zeile, kurze
   Einkaufswörter wie „Mehl", „Dosentomaten" — Mengen nur wenn nötig im Text, z. B. „1kg Kartoffeln").
   Zutaten nicht in einen Textblock zusammenfassen.
3. **Realistisch und vorkochbar:** Reste-/Einfach-Küche bevorzugen (die Familie kocht abends nach
   der Arbeit); pro Tag genau **ein** Gericht (seit Runde 101, keine Alternativen); ein besetzter Tag wird per `title`-Upsert oder Tausch der `day_key`-Werte ersetzt — nie eine zweite Zeile am selben Tag anlegen (die Seite tauscht beim Drag ebenfalls).
4. **Kein `**`, keine Emoji, keine `[[…]]`-Links in Gericht-/Zutatentexten** — der ESSEN-Tab ist
   reine Struktur (Orts-/Datums-Links gehören in die Tabs TAGE und INFOS).
5. Reihenfolge: `ord` pro Zutatenliste fortlaufend ab 1 (Muster wie Listen/Punkte); das eine Gericht
   pro Tag trägt `ord`=1 (Runde 101); Umbenennen = `title`/`label` per Upsert.
6. **Gerichtsbibliothek `dishes` (seit Runde 106):** bevor Hermes ein neues Gericht anlegt, zuerst
   `dishes` per `title=ilike.<titel>` prüfen — existiert der Titel, das bestehende Wochen-Gericht
   umbenennen/umhängen statt eine Parallelwelt aus leicht abgewandelten Namen zu bauen. Neues
   Gericht: `meals`-Zeile + Zutaten wie immer, und dabei einen `dishes`-Eintrag mit schreiben
   (`id='g'+Zeitstempel`, `title`, `items` = Zutaten-Labels als JSONB-Array, `at` = ISO-Jetzt).
   Die Seite führt `dishes` bei eigenen Bedienungen automatisch nach — Hermes-Neuanlagen sieht sie
   erst beim nächsten Laden, Duplikate dasselbe Titel-Feld verschmelzen beim nächsten Seiten-Autofill.
   Seit Runde 107 zusätzlich: beim Planen eines Bibliotheksgerichts `meals.src_id` auf `dishes.id`
   setzen; ein Gericht umbenennen = `meals.title` UND den `dishes`-Eintrag mit derselben id
   (bzw. dem alten Titel) umschreiben — nie einen zweiten Bibliothekstitel anlegen.
7. **Zutaten-Vorrat `ingredients` (seit Runde 124):** bevor Hermes eine neue Zutat schreibt, zuerst
   `ingredients` per `label=ilike.<label>` prüfen — existiert der Label, dessen id als
   `mealitems.src_ing` verwenden statt einen Paralleleintrag zu bauen. Neue Zutat: `mealitems`-Zeile
   + Vorratseintrag mitschreiben (`id='z'+Zeitstempel`, `label`, `at` = ISO-Jetzt). Umbenennen =
   `ingredients`-Eintrag (gleiche id) UND alle `mealitems`-Zeilen darauf umschreiben — nie einen
   zweiten Label mit Minimalvariante anlegen. **Pro Gericht keine Duplikats-Zutaten**
   (Nutzerentscheid): jeder Label genau einmal pro Gericht; Mengen wie immer nur wenn nötig im
   Labeltext — eine echte Mengensteuerung ist ein späterer, eigener Ausbau.

## Lern-Loop (verbindlich)

Wenn der Nutzer bei einer Diktatur etwas korrigiert oder eine Präferenz äußert (Mengen, Verteilung,
Tagesrhythmus, Formulierungen, Lieblingsorte …):

1. Regel sofort hier als Datumspunkt unter **„Gelernte Korrekturen"** ergänzen (ein Satz,
   anwendbar formuliert — keine Einzelkorrektur, sondern die dahinterliegende Regel).
2. `git add docs/hermes-content.md; git commit -m "Skill-Lern: <Kurzthema>"; git push origin develop`
3. Kurz im Chat bestätigen: „Regel übernommen: …"

Offene/sich widersprechende Regeln nicht still überschreiben — nachfragen.

## Gelernte Korrekturen

_(bisher keine — erster Eintrag hier, sobald der Nutzer eine Präferenz korrigiert)_
