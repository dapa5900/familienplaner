-- Familienplaner: Todos-Tabelle in Supabase anlegen (einmal im SQL Editor ausfuehren)
create table if not exists public.todos (
  id text primary key,
  done boolean not null default false,
  updated_at timestamptz not null default now()
);

insert into public.todos (id) values
  ('t1'),('t2'),('t3'),('t4'),('t5'),('t6'),('t7'),('t8'),('t9'),('t10'),
  ('t11'),('t12'),('t13'),('t14'),('t15'),('t16'),('t17'),('t18'),('t19'),('t20'),
  ('t21'),('t22'),('t23'),('t24'),('t25'),('t26'),('t27'),('t28'),('t29'),('t30'),
  ('t31'),('t32'),('t33'),('t34'),('t35'),('t36'),('t37')
on conflict (id) do nothing;
