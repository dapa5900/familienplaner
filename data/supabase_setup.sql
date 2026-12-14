-- Familienplaner: Todos-Tabelle in Supabase anlegen (einmal im SQL Editor ausfuehren)
create table if not exists public.todos (
  id text primary key,
  done boolean default false
);

insert into public.todos (id)
select 't' || g from generate_series(1, 40) g
on conflict (id) do nothing;

-- Dynamische Listen (Packlisten) und Tasks — 2. SQL-Lauf am 13.12.
create table if not exists public.items (
  id text primary key,
  list_id text,
  qty int default 1,
  label text,
  done boolean default false,
  ord int default 0,
  hidden boolean default false
);
create table if not exists public.tasks (
  id text primary key,
  day_key text,
  label text,
  who text,
  done boolean default false,
  hidden boolean default false
);
grant select, insert, update on public.items to anon;
grant select, insert, update on public.tasks to anon;

-- Listen als Daten: ganze Listen aus-/einblendbar, beliebig viele pro Zeitraum — 3. SQL-Lauf am 14.12.
create table if not exists public.lists (
  id text primary key,
  title text,
  kind text default 'pack',
  ord int default 0,
  hidden boolean default false
);
grant select, insert, update on public.lists to anon;

insert into public.lists (id, title, ord) values
 ('pk_doc','Dokumente & Geld',1),
 ('pk_alfie','Alfie (9)',2),
 ('pk_freddie','Freddie (4)',3),
 ('pk_adult','Daniel & Tina',4),
 ('pk_car','Gemeinsam / Auto',5),
 ('pk_health','Gesundheit & Kinder-Kram',6)
on conflict (id) do nothing;

-- Seed: statische Packliste -> items (einmalig, idempotent)
insert into public.items (id, list_id, label, qty, ord) values
 ('i1','pk_doc','Ausweise für alle 4',1,1),
 ('i2','pk_doc','Krankenkarten',1,2),
 ('i3','pk_doc','Impfausweise',1,3),
 ('i4','pk_doc','Führerschein + Fahrzeugschein',1,4),
 ('i5','pk_doc','Kreditkarte ****0933 (Zahlung Eisenach)',1,5),
 ('i6','pk_doc','Hotelbestätigungen offline aufs Handy',1,6),
 ('i7','pk_doc','Ladekabel alle Geräte + Powerbank',1,7),
 ('i10','pk_alfie','T-Shirts',8,1),
 ('i11','pk_alfie','Unterhosen',8,2),
 ('i12','pk_alfie','Socken (Paar)',8,3),
 ('i13','pk_alfie','lange Hosen',3,4),
 ('i14','pk_alfie','Jogginghosen',2,5),
 ('i15','pk_alfie','Pullover',2,6),
 ('i16','pk_alfie','Hoodie',1,7),
 ('i17','pk_alfie','Winterjacke',1,8),
 ('i18','pk_alfie','Mütze + Handschuhe',1,9),
 ('i19','pk_alfie','Pyjama',2,10),
 ('i20','pk_alfie','Badesachen (Jülich)',1,11),
 ('i21','pk_alfie','schick für Weihnachten',1,12),
 ('i22','pk_alfie','Buch/Hörspiele + Malzeug für die Autofahrt',1,13),
 ('i30','pk_freddie','T-Shirts',8,1),
 ('i31','pk_freddie','Unterhosen',8,2),
 ('i32','pk_freddie','Socken (Paar, inkl. Reserve)',9,3),
 ('i33','pk_freddie','lange Hosen',3,4),
 ('i34','pk_freddie','Jogginghosen',2,5),
 ('i35','pk_freddie','Pullover',2,6),
 ('i36','pk_freddie','Winterjacke',1,7),
 ('i37','pk_freddie','Mütze + Handschuhe',1,8),
 ('i38','pk_freddie','Pyjama',2,9),
 ('i39','pk_freddie','Kuscheltier + kleine Autos',1,10),
 ('i40','pk_freddie','Nachtlicht',1,11),
 ('i41','pk_freddie','Badesachen',1,12),
 ('i42','pk_freddie','Malstifte + Beschäftigung für 3 lange Fahrten',1,13),
 ('i50','pk_adult','T-Shirts (je 8)',8,1),
 ('i51','pk_adult','Unterhosen (je 8)',8,2),
 ('i52','pk_adult','Socken (je 8 Paar)',8,3),
 ('i53','pk_adult','Hosen (je 3–4)',4,4),
 ('i54','pk_adult','Pullover (je 2)',2,5),
 ('i55','pk_adult','schick für Silvester in Dresden',1,6),
 ('i56','pk_adult','Winterjacken + Mützen',1,7),
 ('i57','pk_adult','Waschzeug + Medikamente',1,8),
 ('i58','pk_adult','Ladekabel + Kopfhörer',1,9),
 ('i60','pk_car','Schlafsack',1,1),
 ('i61','pk_car','Luftbett (aus dem Garten)',1,2),
 ('i62','pk_car','Geschenke-Kistchen',1,3),
 ('i63','pk_car','Präsente Bruder-Familie',1,4),
 ('i64','pk_car','Präsente Freunde Dresden',1,5),
 ('i65','pk_car','Eiskratzer + Warnwesten ×4',1,6),
 ('i66','pk_car','Snacks/Getränke für 3 Fahrten',1,7),
 ('i70','pk_health','Reiseapotheke komplett',1,1),
 ('i71','pk_health','Mittel gegen Reisekrankheit',1,2),
 ('i72','pk_health','Taschentücher + Feuchttücher',1,3),
 ('i73','pk_health','Mitgebsel/Torte Kindergeburtstag',1,4)
on conflict (id) do nothing;
