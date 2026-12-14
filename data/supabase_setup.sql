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
