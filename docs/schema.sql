-- Juego "12 razones para estudiar en el ITM" (versión celulares)
-- Esquema de datos en Supabase / PostgreSQL.
-- El juego solo puede INSERTAR. Leer y borrar queda reservado a los correos de la tabla admins.

create table if not exists public.inscripciones (
  id       bigint generated always as identity primary key,
  creado   timestamptz not null default now(),
  fecha    text check (char_length(fecha) <= 20),
  hora     text check (char_length(hora) <= 20),
  correo   text not null check (char_length(correo) between 5 and 120),
  nombre   text not null check (char_length(nombre) between 1 and 80),
  autoriza text not null check (autoriza = 'Sí'),
  origen   text check (char_length(origen) <= 20)
);

create table if not exists public.partidas (
  id       bigint generated always as identity primary key,
  creado   timestamptz not null default now(),
  fecha    text check (char_length(fecha) <= 20),
  hora     text check (char_length(hora) <= 20),
  sala     text check (char_length(sala) <= 8),
  jugador1 text check (char_length(jugador1) <= 40),
  parejas1 int  check (parejas1 between 0 and 12),
  jugador2 text check (char_length(jugador2) <= 40),
  parejas2 int  check (parejas2 between 0 and 12),
  ganador  text check (char_length(ganador) <= 40),
  origen   text check (char_length(origen) <= 20)
);

-- Correos con acceso al panel de datos
create table if not exists public.admins (
  email text primary key
);

alter table public.inscripciones enable row level security;
alter table public.partidas      enable row level security;
alter table public.admins        enable row level security;  -- sin políticas: nadie la lee desde la API

create or replace function public.es_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (select 1 from public.admins where lower(email) = lower(auth.jwt() ->> 'email'));
$$;
revoke execute on function public.es_admin() from public, anon;
grant execute on function public.es_admin() to authenticated;

-- Permisos de tabla
revoke all on public.inscripciones, public.partidas, public.admins from anon, authenticated;
grant insert on public.inscripciones, public.partidas to anon, authenticated;
grant select, delete on public.inscripciones, public.partidas to authenticated;

-- Políticas
create policy "juego inserta inscripciones" on public.inscripciones for insert to anon, authenticated with check (true);
create policy "admins leen inscripciones"   on public.inscripciones for select to authenticated using (public.es_admin());
create policy "admins borran inscripciones" on public.inscripciones for delete to authenticated using (public.es_admin());

create policy "juego inserta partidas" on public.partidas for insert to anon, authenticated with check (true);
create policy "admins leen partidas"   on public.partidas for select to authenticated using (public.es_admin());
create policy "admins borran partidas" on public.partidas for delete to authenticated using (public.es_admin());

-- Administradores iniciales
insert into public.admins (email) values ('latelevisora@gmail.com'), ('henrybarrera@itm.edu.co')
on conflict do nothing;
