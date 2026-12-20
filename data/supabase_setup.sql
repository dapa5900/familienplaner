-- Familienplaner: Supabase-Setup (Stand 15.12.2026)
-- Idempotent; entspricht dem aktuellen DB-Zustand (via SQL-Editor oder OpenCode-MCP ausfuehrbar).
-- Hinweis: Seeds sind der Stand 14./15.12. — spaeter angelegte oder per Seite geloeschte Punkte/Tasks
-- sind nur in der DB selbst; Sicherung: Tabellen backup_tasks_20261215, backup_items_20261215,
-- backup_lists_20261215, backup_todos_20261215 (kein Grant fuer anon, nur per MCP erreichbar).

-- Todos (Legacy: statische tN-Abhak-Status, bleibt als Reserve erhalten)
create table if not exists public.todos (
  id text primary key,
  done boolean default false
);

insert into public.todos (id)
select 't' || g from generate_series(1, 40) g
on conflict (id) do nothing;

-- Dynamische Listen (Packlisten) und Tasks
create table if not exists public.items (
  id text primary key,
  list_id text,
  qty int default 1,          -- ungenutzt: Mengen stehen im Label-Text (z. B. '8x T-Shirts')
  label text,
  done boolean default false,
  ord int default 0,
  hidden boolean default false
);
create table if not exists public.tasks (
  id text primary key,        -- migrierte tN behalten ihre IDs; neue: 'tk'+Date.now()
  day_key text,               -- ISO-Datum, z. B. 2026-12-18
  label text,                 -- Maps-Links als Markup: [[Text|URL]]
  who text,                   -- genau ein Wert: D oder T
  done boolean default false,
  ord int default 0,
  hidden boolean default false,
  created_at timestamptz default now(),  -- RUNDE 118: 'Neu'-Markierung (Teil-Upserts ueberschreiben sie nie)
  prio boolean default false             -- RUNDE 119: Prioritaet (Anzeige sortiert vorn, ord bleibt)
);
-- RUNDE 118/119: Bestandsdatenbank bekommt die Spalten idempotent nachtraeglich
alter table public.tasks add column if not exists created_at timestamptz default now();
alter table public.tasks add column if not exists prio boolean default false;
create table if not exists public.lists (
  id text primary key,
  title text,
  kind text default 'pack',
  ord int default 0,
  hidden boolean default false
);
grant select, insert, update, delete on public.items to anon;
grant select, insert, update, delete on public.tasks to anon;
grant select, insert, update on public.lists to anon;
grant delete on public.lists to anon; -- 15.12. (Runde 9): Liste loeschen inkl. Punkte direkt auf der Seite

-- Listen (4 Personen + 1 Rest; die drei alten Sachlisten pk_doc/pk_car/pk_health wurden 15.12. endgültig geloescht)
insert into public.lists (id, title, ord, hidden) values
 ('pk_alfie','Alfie',1,false),
 ('pk_freddie','Freddie',2,false),
 ('pk_daniel','Daniel',3,false),
 ('pk_tina','Tina',4,false),
 ('pk_common','Rest',5,false)
on conflict (id) do nothing;

-- Packlisten-Punkte (Mengen im Text, qty bleibt 1; Stand 14.12. inkl. Nutzer-Umbenennungen)
insert into public.items (id, list_id, label, qty, ord) values
 ('i10','pk_alfie','8x T-Shirts',1,1),
 ('i11','pk_alfie','8x Unterhosen',1,2),
 ('i12','pk_alfie','8x Paar Socken',1,3),
 ('i13','pk_alfie','3x lange Hose',1,4),
 ('i14','pk_alfie','2x Jogginghose',1,5),
 ('i15','pk_alfie','2x Pullover',1,6),
 ('i16','pk_alfie','Hoodie',1,7),
 ('i17','pk_alfie','Winterjacke',1,8),
 ('i18','pk_alfie','Mütze + Handschuhe',1,9),
 ('i19','pk_alfie','2x Pyjama',1,10),
 ('i20','pk_alfie','Badesachen (Jülich)',1,11),
 ('i21','pk_alfie','1x schick für Weihnachten',1,12),
 ('i22','pk_alfie','Buch/Hörspiele + Malzeug für die Autofahrt',1,13),
 ('i30','pk_freddie','8x T-Shirts',1,1),
 ('i31','pk_freddie','8x Unterhosen',1,2),
 ('i32','pk_freddie','9x Paar Socken (inkl. Reserve)',1,3),
 ('i33','pk_freddie','3x lange Hose',1,4),
 ('i34','pk_freddie','2x Jogginghose',1,5),
 ('i35','pk_freddie','2x Pullover',1,6),
 ('i36','pk_freddie','Winterjacke',1,7),
 ('i37','pk_freddie','Mütze + Handschuhe',1,8),
 ('i38','pk_freddie','2x Pyjama',1,9),
 ('i39','pk_freddie','Kuscheltier + kleine Autos',1,10),
 ('i40','pk_freddie','Nachtlicht',1,11),
 ('i41','pk_freddie','Badesachen',1,12),
 ('i42','pk_freddie','Malstifte + Beschäftigung für 3 lange Fahrten',1,13),
 ('i50','pk_daniel','8x T-Shirts',1,1),
 ('i51','pk_daniel','8x Unterhosen',1,2),
 ('i52','pk_daniel','8x Paar Socken',1,3),
 ('i53','pk_daniel','3-4x Hose',1,4),
 ('i54','pk_daniel','2x Pullover',1,5),
 ('i55','pk_daniel','1x schick für Silvester',1,6),
 ('i56','pk_daniel','Winterjacke + Mütze',1,7),
 ('i57','pk_daniel','Waschzeug',1,8),
 ('i58','pk_daniel','Ladekabel + Kopfhörer',1,9),
 ('i59','pk_daniel','Persönliche Medikamente',1,10),
 ('i550','pk_tina','8x T-Shirts',1,1),
 ('i551','pk_tina','8x Unterhosen',1,2),
 ('i552','pk_tina','8x Paar Socken',1,3),
 ('i553','pk_tina','3-4x Hose',1,4),
 ('i554','pk_tina','2x Pullover',1,5),
 ('i555','pk_tina','1x schick für Silvester',1,6),
 ('i556','pk_tina','Winterjacke + Mütze',1,7),
 ('i557','pk_tina','Waschzeug',1,8),
 ('i558','pk_tina','Persönliche Medikamente',1,9),
 ('i559','pk_tina','Ladekabel + Kopfhörer',1,10),
 ('i1','pk_common','Ausweise',1,1),
 ('i2','pk_common','Krankenkarten',1,2),
 ('i3','pk_common','Impfausweise',1,3),
 ('i4','pk_common','Führerschein + Fahrzeugschein',1,4),
 ('i5','pk_common','Kreditkarte',1,5),
 ('i6','pk_common','Hotelbestätigungen offline aufs Handy',1,6),
 ('i7','pk_common','Ladekabel alle Geräte + Powerbank',1,7),
 ('i60','pk_common','Schlafsack',1,8),
 ('i61','pk_common','Luftbett (aus dem Garten)',1,9),
 ('i62','pk_common','Geschenke-Kistchen',1,10),
 ('i63','pk_common','Präsente Bruder-Familie',1,11),
 ('i64','pk_common','Präsente Freunde Dresden',1,12),
 ('i65','pk_common','Eiskratzer + Warnwesten ×4',1,13),
 ('i66','pk_common','Snacks/Getränke für 3 Fahrten',1,14),
 ('i71','pk_common','Mittel gegen Reisekrankheit',1,15),
 ('i70','pk_common','Reiseapotheke komplett',1,16),
 ('i72','pk_common','Taschentücher + Feuchttücher',1,17),
 ('i73','pk_common','Mitgebsel/Torte Kindergeburtstag',1,18)
on conflict (id) do nothing;

-- Tages-Infozeilen (Timing-Text pro Tag; von der Seite direkt editierbar)
create table if not exists public.daynotes (
  day_key text primary key,
  info text,
  hidden boolean not null default false
);
grant select, insert, update on public.daynotes to anon;
insert into public.daynotes (day_key, info) values
 ('2026-12-13','Zuhause'),
 ('2026-12-14','nachmittags Tina nicht da → Daniel + Freddie'),
 ('2026-12-15','vormittags Arbeit · nachmittags Impfen mit Alfie'),
 ('2026-12-16','nachmittags frei = größtes Zeitfenster der Woche'),
 ('2026-12-17','nachmittags Kinderschwimmen (Freddie) · abends Rotkraut'),
 ('2026-12-18','Kita-Weihnachtsfeier (wahrscheinlich alle) · Alfie muss um 14:15 zum Kindergeburtstag · Großeltern kommen — Schlafplatz zu Hause nicht nötig, sie sind im Hotel untergebracht'),
 ('2026-12-19','Großeltern-Tag'),
 ('2026-12-20','ausklingen lassen'),
 ('2026-12-21','letzter voller Tag zu Hause'),
 ('2026-12-22','nach der Schule → Braunschweig (~3,5 h)'),
 ('2026-12-23','Check-out bis 12:00 → Jülich (~2 h) → Ankunft beim Bruder'),
 ('2026-12-24','Jülich · Weihnachten beim Bruder'),
 ('2026-12-27','Jülich — Wäsche-Tag beim Bruder'),
 ('2026-12-29','Jülich → Eisenach (~300 km, ~3–3,5 h) — zeitig los!'),
 ('2026-12-30','Check-out bis 12:00 → Dresden (~2,5 h) → bei den Freunden'),
 ('2026-12-31','Silvester + Neujahr in Dresden'),
 ('2027-01-02','Dresden → Berlin (~2 h) · sonntags ist Schule wieder')
on conflict (day_key) do nothing;

-- Tages-Tasks (migrationserhaltend: tN-IDs wie bisher, done/who stehen separat in todos)
insert into public.tasks (id, day_key, label, who, done, ord, hidden) values
 ('t1','2026-12-13','Planung gesammelt: Reise, Hotels, Wochenende, To-dos','D',false,1,false),
 ('t2','2026-12-14','Einkaufsliste fürs Wochenende schreiben (Handbrot-Zutaten, Enten-Beilagen, Snacks)','D',false,1,false),
 ('t3','2026-12-14','Wochenend-Einkauf: Handbrot-Zutaten, Klöße-Teig, Getränke, Kaffee','D',false,2,false),
 ('t5','2026-12-15','Aus dem Garten: Schlafsack + Doppelbett (Luftbett) holen — kommen mit nach Jülich','D',false,1,false),
 ('t37','2026-12-15','Müll-Route (nach der Arbeit, wenn die Tonnen es hergeben): Glas + Papier wegbringen, Pfand zurückbringen','D',false,2,false),
 ('t7','2026-12-15','Impfen: Alfie beim [[Familienpraxis Weißensee|https://www.google.com/maps/search/?api=1&query=Familienpraxis%20Weissensee%20Berlin]]','T',false,3,false),
 ('t8','2026-12-16','Wäscherunde 1 (fürs Packen)','T',false,1,false),
 ('t9','2026-12-16','Drogerie: Bastelsachen für den Bastelnachmittag in Jülich','D',false,2,false),
 ('t10','2026-12-16','Auto-Wintercheck: Reifendruck, Wischer, Frostschutz, Eiskratzer, Warnwesten ×4, Kindersitz-Check','D',false,3,false),
 ('t38','2026-12-16','Kino-Tickets für den Kindergeburtstag am [[Kino Toni|https://www.google.com/maps/search/?api=1&query=Antonplatz+1%2C+13086+Berlin]] besorgen — liegt auf dem Weg von der Bibliothek','D',false,4,false),
 ('t4','2026-12-16','Bücher + Leihgaben in die [[Heinrich-Böll-Bibliothek|https://www.google.com/maps/search/?api=1&query=Heinrich-B%C3%B6ll-Bibliothek%2C+Berlin]] zurückbringen (Rückgabe-Frist prüfen!)','D',false,5,false),
 ('t11','2026-12-17','Rotkraut selber machen (Termin 1 von 2)','D',false,1,false),
 ('t12','2026-12-17','Geschenke komplettieren + Transport-Kistchen fürs Einpacken vorbereiten','T',false,2,false),
 ('t13','2026-12-18','Kita-Weihnachtsfeier','T',false,1,false),
 ('t40','2026-12-18','Alfie gegen 14:15 Uhr von der Schule zum Kindergeburtstag bringen (danach evtl. abholen — Ort/Zeit noch offen)','D',false,2,false),
 ('t14','2026-12-18','Abends: Handbrot backen mit den Großeltern','D',false,3,false),
 ('t15','2026-12-18','Plan B: Rotkraut machen (falls Donnerstag nicht geschafft)','D',false,4,false),
 ('t16','2026-12-19','Vormittags: Kino (Kinderfilm) + kurz Weihnachtsmarkt + Kaffee','T',false,1,false),
 ('t17','2026-12-19','Vorgezogene Bescherung','T',false,2,false),
 ('t18','2026-12-19','Abends: Entenbraten mit Rotkraut, Rosenkohl, Klößen — Ente + Rosenkohl bringen Mama & Papa mit · D: Klöße (Teig besorgt) + Rotkraut (fertig aus Do/Fr)','D',false,3,false),
 ('t19','2026-12-20','Abends: Weihnachtsgeschenke einpacken (wenn die Kinder nicht dabei sind)','D',false,1,false),
 ('t20','2026-12-20','Wäscherunde 2','T',false,2,false),
 ('t39','2026-12-20','Wohnung putzen vor der Abreise — bis zum Wochenende muss es erledigt sein','D',false,3,false),
 ('t21','2026-12-21','Geschenke-Last-Minute: online bestellen geht jetzt nicht mehr Richtung pünktlich → lokal kaufen','D',false,1,false),
 ('t22','2026-12-21','Koffer/Säcke packen (Wäsche-Menge siehe Mengengerüst)','T',false,2,false),
 ('t23','2026-12-21','Kühlschrank leeren/ausmisten (11 Tage weg!)','D',false,3,false),
 ('t24','2026-12-21','Wäscherunde 3 — alles muss vor Abreise fertig sein','T',false,4,false),
 ('t25','2026-12-22','Abfahrt fertig: Alfie aus der Schule, Auto beladen (auch Geschenke-Kistchen, Luftbett, Schlafsack)','D',false,1,false),
 ('t26','2026-12-22','Zuhause vor Abreise: Restmüll raus, Pflanzen versorgen, Heizung runter, Fenster zu, Post/Zeitungen + Pakete bedacht (Glas/Papier/Pfand sind schon vorher erledigt → t37)','T',false,2,false),
 ('t27','2026-12-22','Auto-Snacks/Getränke für die Fahrt einladen','T',false,3,false),
 ('t28','2026-12-22','Check-in [[Unterkunft Braunschweig|https://www.google.com/maps/search/?api=1&query=Hansestra%C3%9Fe+90A%2C+38114+Braunschweig]] ab 15:00 · Frühstück am nächsten Morgen inklusive','D',false,4,false),
 ('t29','2026-12-23','Ankunft Jülich · mit Bruder anschauen: Heiligabend-Plan, Essens-Beiträge, Waschtermin','D',false,1,false),
 ('t32','2026-12-27','Waschgang beim Bruder (einmal) — am 27., damit genug Zeit zum Trocknen bleibt','T',false,1,false),
 ('t33','2026-12-29','Check-in [[Unterkunft Eisenach|https://www.google.com/maps/search/?api=1&query=Georgenstra%C3%9Fe+28%2C+99817+Eisenach]] 15:00–23:00 — Zahlung VOR ORT: 76,50 €, Kreditkarte einpacken!','D',false,1,false),
 ('t34','2026-12-30','Frühstück selbst organisieren (Hotel ohne Verpflegung): B&B-Frühstück dazu buchen ODER Bäcker Eisenach ODER Vorrat aus Jülich','T',false,1,false),
 ('t35','2026-12-30','Mitbringen für Silvester bei den Freunden absprechen','D',false,2,false),
 ('t36','2027-01-02','Rückreise: Verpflegung, letzte Wäsche zusammenrechnen — mit Puffer gut bis Berlin kommen','D',false,1,false)
on conflict (id) do nothing;

-- RUNDE 51: die Info-/Timing-Zeile (daynotes.info) ist auf der Seite entfallen — Inhalte, die noch
-- nicht als Task existierten, wurden zu Tasks; daynotes bleibt nur noch für Farbton + Ausblenden.
insert into public.tasks (id, day_key, label, who, done, ord, hidden) values
 ('t41','2026-12-17','Kinderschwimmen mit Freddie (nachmittags)','T',false,6,false),
 ('t42','2026-12-18','Großeltern kommen — schlafen im Hotel (Schlafplatz bei uns nicht nötig)','T',false,6,false)
on conflict (id) do nothing;
update public.tasks set label='Check-in [[Unterkunft Eisenach|https://www.google.com/maps/search/?api=1&query=Georgenstra%C3%9Fe+28%2C+99817+Eisenach]] 15:00–23:00 — Zahlung VOR ORT: 76,50 €, Kreditkarte einpacken! · zeitig los (Fahrzeit ab Jülich ~3–3,5 h)' where id='t33';

-- Unterkunfte + Informationen (seit Runde 17: auf der Seite editierbar; Label-Markup [[Text|URL]] und **fett**)
-- RUNDE 40: accom/infonotes sind nur noch Backup — die Seite liest seit Runde 40 cards/carditems (unten).
create table if not exists public.accom (
  id text primary key,
  label text not null,
  ord int,
  hidden boolean default false
);
create table if not exists public.infonotes (
  id text primary key,
  label text not null,
  ord int,
  hidden boolean default false
);
grant select, insert, update, delete on public.accom to anon;
grant select, insert, update, delete on public.infonotes to anon;
-- Farbtoene pro Kachel (Runde 19): rose/amber/lime/mint/sky/violet oder NULL
alter table public.lists add column if not exists color text;
alter table public.accom add column if not exists color text;
alter table public.infonotes add column if not exists color text;
alter table public.daynotes add column if not exists color text;
-- Runde 38: Tageskarte ausblenden (✕ im Kopf einer Tageskarte; weicher Schnitt, Tasks bleiben unverändert)
alter table public.daynotes add column if not exists hidden boolean not null default false;
-- Personen der Zuweisung (Runde 24): people.id ist der Schluessel, den tasks.who traegt
create table if not exists public.people (
  id text primary key,
  name text not null,
  initial text,
  color text,
  ord int default 0,
  hidden bool default false
);
grant select, insert, update, delete on public.people to anon;
-- Bestands-Ids D/T = bestehende tasks.who-Werte, damit nichts migriert werden muss
insert into public.people (id, name, initial, color, ord) values
  ('D','Daniel','D',null,1),
  ('T','Tina','T',null,2)
on conflict (id) do nothing;
-- Runde 40: Personen zeigen ihren Ton in voller Staerke auf der Wer-Bubble — D/T bekommen Grundtoene
update public.people set color = case when id='D' then 'sky' when id='T' then 'rose' else color end
  where id in ('D','T');
insert into public.accom (id, label, ord, hidden) values
 ('ac1','[[B&B Braunschweig-Nord|https://www.google.com/maps/search/?api=1&query=Hansestra%C3%9Fe+90A%2C+38114+Braunschweig]] · 22.–23.12. · Vierbettzimmer **mit Frühstück** · 98,81 € bereits bezahlt',1,false),
 ('ac2','[[B&B Eisenach|https://www.google.com/maps/search/?api=1&query=Georgenstra%C3%9Fe+28%2C+99817+Eisenach]] · 29.–30.12. · Familienzimmer · **ohne Verpflegung** · 76,50 € Zahlung vor Ort (Karte mitnehmen)',2,false)
on conflict (id) do nothing;
insert into public.infonotes (id, label, ord, hidden) values
 ('inf1','**Diese Woche:** **Mo** nachm. Tina nicht da · **Di** nachm. Impfen Alfie · **Mi** nachm. frei · **Do** nachm. Kinderschwimmen Freddie · **Fr** Kita-Weihnachtsfeier · **Fr–So** Großeltern (Tinas Eltern) zu Besuch',1,false),
 ('inf2','**Ferien:** Berlin 23.12.–02.01. · letzter Schultag Di 22.12. · Schule wieder Mo 4.1.',2,false),
 ('inf3','**Mengen und Wäsche:** Wir reisen 22.12.–2.1. (12 Tage). Gewaschen wird einmal am **So, 27.12. in Jülich** (bei Daniels Bruder, muss bis zur Abreise 29.12. trocken sein) → frische Wäsche für **22.–28.12. (7 Tage + Puffer = 8)** und für **29.12.–2.1. (5 Tage)**. Unterhosen/Socken/T-Shirts täglich gewechselt, Hosen nur ca. alle 3–4 Tage.',3,false),
 ('inf4','**Bettwäsche:** Hotels und Gastgeber haben welche — nicht einpacken. Eigenes Bettzeug (Schlafsack + Luftbett aus dem Garten) ist verplant.',4,false)
on conflict (id) do nothing;

-- RUNDE 41: Infos-Kacheln = Titel + EIN Textblock (cards.info, Zeilenumbruch = Stichpunkt).
-- carditems wird von der Seite nicht mehr gelesen (Backup der Punkte von Runde 40).
create table if not exists public.cards (
  id text primary key,
  title text not null,
  info text,
  color text,
  ord int,
  hidden boolean not null default false
);
alter table public.cards add column if not exists info text;
create table if not exists public.carditems (
  id text primary key,
  card_id text,
  label text not null,
  ord int,
  hidden boolean not null default false
);
grant select, insert, update, delete on public.cards to anon;
grant select, insert, update, delete on public.carditems to anon;

insert into public.cards (id, title, info, color, ord, hidden) values
  ('ac1','Braunschweig','[[B&B Braunschweig-Nord|https://www.google.com/maps/search/?api=1&query=Hansestra%C3%9Fe+90A%2C+38114+Braunschweig]]
22.–23.12.
Vierbettzimmer **mit Frühstück**
98,81 € bereits bezahlt',null,1,false),
  ('ac2','Eisenach','[[B&B Eisenach|https://www.google.com/maps/search/?api=1&query=Georgenstra%C3%9Fe+28%2C+99817+Eisenach]]
29.–30.12.
Familienzimmer
**ohne Verpflegung**
76,50 € Zahlung vor Ort (Karte mitnehmen)',null,2,false),
  ('inf1','Diese Woche','**Mo** nachm. Tina nicht da
**Di** nachm. Impfen Alfie
**Mi** nachm. frei
**Do** nachm. Kinderschwimmen Freddie
**Fr** Kita-Weihnachtsfeier
**Fr–So** Großeltern (Tinas Eltern) zu Besuch',null,3,false),
  ('inf2','Ferien','Berlin 23.12.–02.01.
letzter Schultag Di 22.12.
Schule wieder Mo 4.1.',null,4,false),
  ('inf3','Mengen und Wäsche','Wir reisen 22.12.–2.1. (12 Tage).
Gewaschen wird einmal am **So, 27.12. in Jülich** (bei Daniels Bruder, muss bis zur Abreise 29.12. trocken sein)
→ frische Wäsche für **22.–28.12. (7 Tage + Puffer = 8)** und für **29.12.–2.1. (5 Tage)**.
Unterhosen/Socken/T-Shirts täglich gewechselt, Hosen nur ca. alle 3–4 Tage.',null,5,false),
  ('inf4','Bettwäsche','Hotels und Gastgeber haben welche — nicht einpacken.
Eigenes Bettzeug (Schlafsack + Luftbett aus dem Garten) ist verplant.',null,6,false)
on conflict (id) do nothing;

insert into public.carditems (id, card_id, label, ord, hidden) values
  ('ci_ac1_1','ac1','22.–23.12.',1,false),
  ('ci_ac1_2','ac1','Vierbettzimmer **mit Frühstück**',2,false),
  ('ci_ac1_3','ac1','98,81 € bereits bezahlt',3,false),
  ('ci_ac2_1','ac2','29.–30.12.',1,false),
  ('ci_ac2_2','ac2','Familienzimmer',2,false),
  ('ci_ac2_3','ac2','**ohne Verpflegung**',3,false),
  ('ci_ac2_4','ac2','76,50 € Zahlung vor Ort (Karte mitnehmen)',4,false),
  ('ci_inf1_1','inf1','**Mo** nachm. Tina nicht da',1,false),
  ('ci_inf1_2','inf1','**Di** nachm. Impfen Alfie',2,false),
  ('ci_inf1_3','inf1','**Mi** nachm. frei',3,false),
  ('ci_inf1_4','inf1','**Do** nachm. Kinderschwimmen Freddie',4,false),
  ('ci_inf1_5','inf1','**Fr** Kita-Weihnachtsfeier',5,false),
  ('ci_inf1_6','inf1','**Fr–So** Großeltern (Tinas Eltern) zu Besuch',6,false),
  ('ci_inf2_1','inf2','Berlin 23.12.–02.01.',1,false),
  ('ci_inf2_2','inf2','letzter Schultag Di 22.12.',2,false),
  ('ci_inf2_3','inf2','Schule wieder Mo 4.1.',3,false),
  ('ci_inf3_1','inf3','Wir reisen 22.12.–2.1. (12 Tage).',1,false),
  ('ci_inf3_2','inf3','Gewaschen wird einmal am **So, 27.12. in Jülich** (bei Daniels Bruder, muss bis zur Abreise 29.12. trocken sein)',2,false),
  ('ci_inf3_3','inf3','→ frische Wäsche für **22.–28.12. (7 Tage + Puffer = 8)** und für **29.12.–2.1. (5 Tage)**.',3,false),
  ('ci_inf3_4','inf3','Unterhosen/Socken/T-Shirts täglich gewechselt, Hosen nur ca. alle 3–4 Tage.',4,false),
  ('ci_inf4_1','inf4','Hotels und Gastgeber haben welche — nicht einpacken.',1,false),
  ('ci_inf4_2','inf4','Eigenes Bettzeug (Schlafsack + Luftbett aus dem Garten) ist verplant.',2,false)
on conflict (id) do nothing;

-- Live-Sync (Runde 64): Aenderungen an tasks/items/lists/cards/people/daynotes erscheinen in offenen
-- Tabs sofort (handgeschriebener WebSocket-Client in index.html, kein CDN). replica identity full =
-- volles "vorher"-Bild in den Events. RLS ist auf allen Tabellen aus — das Abo braucht keine Policies,
-- nur die Grants, die bereits bestehen.
alter table public.tasks    replica identity full;
alter table public.items    replica identity full;
alter table public.lists    replica identity full;
alter table public.cards    replica identity full;
alter table public.people   replica identity full;
alter table public.daynotes replica identity full;
do $$
declare t text;
begin
  foreach t in array array['tasks','items','lists','cards','people','daynotes'] loop
    if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;

-- Anti-Pause (Runde 65): der taegliche GitHub-Actions-Keepalive (.github/workflows/keepalive.yml)
-- liest genau eine Zeile aus dieser leeren Mini-Tabelle. Nur Requests, die wirklich Postgres
-- erreichen, zaehlen als Aktivitaet fuer den Free-Plan (health-Checks ohne Query pausieren das
-- Projekt trotzdem). select-Recht fuer anon wie ueblich.
create table if not exists public.keepalive (id int primary key default 1, note text, ran_at timestamptz);
grant select on public.keepalive to anon;

-- RUNDE 71: die Tageskarten sind dynamisch — daynotes traegt den ganzen Tag:
-- title (Kopf, nur Wochentag + Datum), ord (Reihenfolge). Die Seite rendert alle Tage aus
-- dieser Tabelle; die Entwurfskarte "＋ Neuer Tag" legt Tage per DATUMSWAEHLER an
-- (RUNDE 72: day_key = ISO-Datum, Titel automatisch, ord wird nach Datum neu durchnummeriert).
-- Undo "Tag anlegen" loescht Tag + seine Tasks => anon braucht delete.
alter table public.daynotes
  add column if not exists title text,
  add column if not exists ord int,
  add column if not exists end_key text;  -- RUNDE 72 entfallen (nur noch Altbestand, NULL)
grant select, insert, update, delete on public.daynotes to anon;

-- RUNDE 72: keine Mehrtags-Kacheln mehr — jede Karte ist genau ein Tag. Die bisherigen
-- Sammelkarten 24.–26.12., 27.–28.12. und 31.12./1.1. wurden getrennt; alle Tage OHNE Task
-- wurden geloescht (Nutzerentscheid: leere Tage kommen bei Bedarf per Datums-Picker zurueck,
-- z.B. 24., 25., 26., 28., 31.12. und 1.1.). Bestehende Tasks blieben an ihrem bisherigen Tag.
update public.daynotes set end_key = null where end_key is not null;
insert into public.daynotes (day_key, title, ord) values
  ('2026-12-13','So, 13.12.',1),
  ('2026-12-14','Mo, 14.12.',2),
  ('2026-12-15','Di, 15.12.',3),
  ('2026-12-16','Mi, 16.12.',4),
  ('2026-12-17','Do, 17.12.',5),
  ('2026-12-18','Fr, 18.12.',6),
  ('2026-12-19','Sa, 19.12.',7),
  ('2026-12-20','So, 20.12.',8),
  ('2026-12-21','Mo, 21.12.',9),
  ('2026-12-22','Di, 22.12.',10),
  ('2026-12-23','Mi, 23.12.',11),
  ('2026-12-27','So, 27.12.',12),
  ('2026-12-29','Di, 29.12.',13),
  ('2026-12-30','Mi, 30.12.',14),
  ('2027-01-02','Sa, 2.1.2027',15)
on conflict (day_key) do update
  set title = excluded.title, ord = excluded.ord;
-- RUNDE 82: der per Picker angelegte 31.12. wurde vom Nutzer hart geloescht (neues ✕-Semantik:
-- Tag-✕ = DELETE inkl. Tasks) und ist deshalb aus diesem Seed gefallen. Bestand 15 Tage.

-- RUNDE 81: Fangnetz 'backups' — der Keepalive-Workflow (Actions) schreibt taeglich pro Tabelle
-- einen JSON-Schnappschuss (id = JJJJ-MM-TT_HHMM_tabelle, auf conflict ueberschreibt gleich-minute),
-- Schnappuesse aelter 14 Tage rueumt der Workflow selbst per DELETE auf.
-- Wiederherstellung: Rezept in docs/hermes-api.md. Grants: nur SELECT/INSERT/UPDATE/DELETE fuer anon.
create table if not exists public.backups(
  id text primary key,
  tbl text not null,
  rows jsonb not null,
  at timestamptz not null default now()
);
create index if not exists backups_at_idx on public.backups(at);
grant select, insert, update, delete on public.backups to anon;

-- RUNDE 94: ESSEN-Tab — Essensplanung auf fester Woche Mo–So.
-- meals: ein Gericht pro Zeile; day_key ist KEIN ISO-Datum, sondern die feste Wochenposition
-- '1'..'7' (Mo..So) — die Seite baut die sieben Tageskoepfe selbst, die Tage sind nicht pflegbar.
-- mealitems: Zutaten-Zeilen eines Gerichts (Abhaken/✕/Ziehen wie Punkte in den Packlisten).
-- Spalten bewusst OHNE not null (Muster wie items): PostgREST-Upserts senden Partien (nur ord/
-- done/color ...) — NOT NULL waere dann eine 400-Falle (bei cards.title erst mitgesendet, hier
-- direkt relaxt). Seed = Dummys mit festen IDs (m1..m8, mi1..mi33), idempotent.
create table if not exists public.meals(
  id text primary key,
  day_key text,
  title text,
  color text,
  ord int,
  hidden boolean default false,
  src_id text   -- RUNDE 107: dishes.id, aus dem das Gericht eingesetzt/angelegt wurde;
                -- Umbenennen schreibt genau diesen Eintrag um (kein Duplikat in der Bibliothek)
);
create table if not exists public.mealitems(
  id text primary key,
  meal_id text,
  label text,
  done boolean default false,
  ord int,
  hidden boolean default false,
  src_ing text   -- RUNDE 124: ingredients.id, aus dem die Zutat eingesetzt/angelegt wurde;
                 -- Umbenennen schreibt genau diesen Eintrag um (kein Duplikat im Vorrat)
);
alter table public.mealitems add column if not exists src_ing text; -- RUNDE 124 (Bestandstabellen)
create index if not exists meals_day_idx on public.meals(day_key);
create index if not exists mealitems_meal_idx on public.mealitems(meal_id);
grant select, insert, update, delete on public.meals to anon;
grant select, insert, update, delete on public.mealitems to anon;
-- Live-Sync wie die uebrigen Tabellen (Runde 64-Muster):
alter table public.meals     replica identity full;
alter table public.mealitems replica identity full;
do $$
declare t text;
begin
  foreach t in array array['meals','mealitems'] loop
    if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename=t) then
      execute format('alter publication supabase_realtime add table public.%I', t);
    end if;
  end loop;
end $$;
-- Seed-Dummys (feste IDs; color NULL = Standard-Weiss; RUNDE 101: genau ein Gericht pro Wochentag —
-- das zweite Mi-Gericht m4 samt seiner Zutaten ist entfallen; Ersatz bei Bedarf: bestehendes loeschen oder drag-tauschen):
insert into public.meals(id,day_key,title,ord) values
  ('m1','1','Nudeln mit Tomatensauce',1),
  ('m2','2','Pfannkuchen',1),
  ('m3','3','Erbsensuppe',1),
  ('m5','4','Brathähnchen mit Kartoffeln',1),
  ('m6','5','Pizza aus dem Ofen',1),
  ('m7','6','Chili con Carne',1),
  ('m8','7','Sonntagsbraten mit Klößen',1)
on conflict (id) do nothing;
insert into public.mealitems(id,meal_id,label,ord) values
  ('mi1','m1','Nudeln',1),('mi2','m1','Dosentomaten',2),('mi3','m1','Knoblauch',3),('mi4','m1','Zwiebel',4),('mi5','m1','Parmesan',5),
  ('mi6','m2','Mehl',1),('mi7','m2','Milch',2),('mi8','m2','Eier',3),('mi9','m2','Apfelmus',4),
  ('mi10','m3','Spalterbsen',1),('mi11','m3','Kartoffeln',2),('mi12','m3','Räucherware',3),('mi13','m3','Möhren',4),
  ('mi18','m5','Hähnchen',1),('mi19','m5','Kartoffeln',2),('mi20','m5','Möhren',3),('mi21','m5','Thymian',4),
  ('mi22','m6','Pizzateig',1),('mi23','m6','Passata',2),('mi24','m6','Mozzarella',3),('mi25','m6','Kirschtomaten',4),
  ('mi26','m7','Hackfleisch',1),('mi27','m7','Kidneybohnen',2),('mi28','m7','Mais',3),('mi29','m7','Reis',4),
  ('mi30','m8','Rindfleisch',1),('mi31','m8','Semmelklöße',2),('mi32','m8','Rotkohl',3),('mi33','m8','Kartoffeln',4)
on conflict (id) do nothing;

-- RUNDE 106: dishes = Gerichtsbibliothek (ESSEN). Wächst automatisch: jedes angelegte oder
-- umbenannte Gericht landet hier (Titel eindeutig über lower(title)-Index — Duplikate verschmelzen).
-- items = Zutaten-Snapshot (JSONB-Array von Labeln in ord-Reihenfolge) zum Mitkopieren;
-- at = letzte Änderung. Geplante Wochen-Gerichte (meals) bleiben von Bibliotheks-✕ unberührt.
-- Kein Realtime (das Auswahlpopper lädt beim Öffnen). Neue Zeilen g<Zeitstempel>; Seed g_seed_<mID>.
create table if not exists public.dishes(
  id text primary key,
  title text,
  items jsonb default '[]'::jsonb,
  at timestamptz default now()
);
create unique index if not exists dishes_title_uniq on public.dishes(lower(title));
grant select, insert, update, delete on public.dishes to anon;
-- Seed idempotent: die geplanten Gerichte samt ihrer Zutaten (Duplikate pro Titel)
insert into public.dishes(id,title,items)
select 'g_seed_'||m.id, m.title,
  coalesce((select jsonb_agg(mi.label order by mi.ord) from public.mealitems mi
            where mi.meal_id=m.id and mi.hidden is distinct from true),'[]'::jsonb)
from public.meals m
where m.hidden is distinct from true
on conflict (lower(title)) do nothing;

-- RUNDE 124: ingredients = Zutaten-Vorrat (ESSEN). Wächst automatisch: jede neu angelegte oder
-- umbenannte Zutat landet hier (label eindeutig über lower(label)-Index — Duplikate verschmelzen).
-- Popper an der Zutat-Entwurfszeile: Titel antippen setzt die Zutat ins Gericht (Duplikate pro
-- Gericht verboten — vorhandene Zeilen sind im Popper markiert), Stift benennt den Eintrag und
-- alle Wochen-Zutaten darauf um, nacktes ✕ löscht nur den Vorratseintag (Wochen-Zutaten bleiben).
-- at = letzte Änderung/Benutzung. Kein Realtime (der Popper lädt beim Öffnen, Seite beim Start).
-- Neue Zeilen z<Zeitstempel>; Seed z_seed_<md5(lower(label))> aus allen je benutzten Zutaten.
create table if not exists public.ingredients(
  id text primary key,
  label text,
  at timestamptz default now()
);
create unique index if not exists ingredients_label_uniq on public.ingredients(lower(label));
grant select, insert, update, delete on public.ingredients to anon;
insert into public.ingredients(id,label,at)
select 'z_seed_'||md5(lower(trim(mi.label))), min(mi.label), now()
from public.mealitems mi
where mi.label is not null and btrim(mi.label) <> ''
group by lower(trim(mi.label))
on conflict (id) do nothing;

-- RUNDE 132: boards = Themen-Kacheln des TASKS-Tabs (Aufgaben ohne Wochentag).
-- Tasks haengen an tasks.day_key = boards.id (Spalte ist freier Text, kein DDL an tasks noetig;
-- Muster meals.day_key = Wochenposition). board-ids b<Zeitstempel>. Die 60-Tage-Abraum-Filter im
-- Keepalive-Workflow (day_key >= 1900-01-01 AND < cutoff) treffen 'b…' per Stringvergleich nie.
-- Titel umbenennbar, info = Agenda-artiger Notizblock, color wie ueberall, ord = Kartenreihenfolge.
create table if not exists public.boards(
  id text primary key,
  title text,
  info text,
  color text,
  ord int default 0,
  hidden boolean default false
);
grant select, insert, update, delete on public.boards to anon;
alter table public.boards replica identity full;
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='boards') then
    execute 'alter publication supabase_realtime add table public.boards';
  end if;
end $$;

-- RUNDE 189 (Backlog 22): events = Termine des Familien-Newsletters (Tab EVENTS, UI folgt Runde 190).
-- Befuellung ausschliesslich Hermes per REST nach jedem Newsletter-Lauf (Do 19 Uhr); id stabil und
-- vom Setzer gewaehlt (e<Zeitstempel> o.ae., Wiedervorlagen desselben Termins gleiche id).
-- date_key = ISO-Datum des Termins (Gruppierung nach Wochentag + Auto-Ausblenden der Vergangenheit),
-- end_key = ISO-Datum bei Mehrtagesterminen (sonst NULL). time = Start (HH:MM), dur = Laenge
-- (Freitext "90 Min" / "10-18 Uhr"). place = Ortsname, map = Maps-Link, url = Detail-/Projektseite,
-- text = 1-2 Saetze, age/price = Chips wie im Newsletter ("ab 4 J." / "Eintritt 3,50-8 EUR"),
-- cat = free_indoor | free_outdoor | paid_indoor | paid_outdoor (die Seite leitet den Kartenfarbton
-- daraus ab). Alle Spalten ausser id nullbar (Teil-Upserts wie bei meals).
create table if not exists public.events(
  id text primary key,
  date_key text,
  end_key text,
  title text,
  time text,
  dur text,
  place text,
  url text,
  map text,
  text text,
  age text,
  price text,
  cat text,
  ord int default 0,
  hidden boolean default false,
  at timestamptz default now()
);
create index if not exists events_date_key_idx on public.events(date_key);
grant select, insert, update, delete on public.events to anon;
alter table public.events replica identity full;
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='events') then
    execute 'alter publication supabase_realtime add table public.events';
  end if;
end $$;
