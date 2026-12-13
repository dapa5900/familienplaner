-- Familienplaner: Todos-Tabelle in Supabase anlegen (einmal im SQL Editor ausfuehren)
create table if not exists public.todos (
  id text primary key,
  done boolean default false
);

insert into public.todos (id)
select 't' || g from generate_series(1, 37) g
on conflict (id) do nothing;
