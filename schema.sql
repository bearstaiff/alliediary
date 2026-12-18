-- AllieDiary: archivio condiviso di una sola bambina/famiglia.
-- Eseguire una sola volta nel SQL Editor del progetto Supabase dedicato.

create table if not exists public.alliediary_members (
  user_id uuid primary key references auth.users(id) on delete cascade,
  added_at timestamptz not null default now()
);

create table if not exists public.daily_logs (
  id uuid primary key default gen_random_uuid(),
  diary_date date not null unique,

  -- Aggiornamento mattutino: notte appena trascorsa e cena della sera precedente.
  sleep_start_at timestamptz,
  sleep_end_at timestamptz,
  sleep_quality text check (sleep_quality is null or sleep_quality in ('Bene','Abbastanza bene','Agitata / con risvegli','Male')),
  sleep_reason text,
  morning_poop boolean,
  morning_poop_at timestamptz,
  dinner_text text,
  morning_notes text,

  -- Aggiornamento pomeridiano: giornata al nido.
  daycare_poop boolean,
  daycare_poop_at timestamptz,
  lunch_text text,
  snack_text text,
  nap_recorded boolean,
  nap_start_at timestamptz,
  nap_end_at timestamptz,
  daycare_notes text,

  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  constraint sleep_range_valid check (sleep_start_at is null or sleep_end_at is null or sleep_end_at >= sleep_start_at),
  constraint nap_range_valid check (nap_start_at is null or nap_end_at is null or nap_end_at >= nap_start_at),
  constraint morning_poop_consistent check ((morning_poop is distinct from false and morning_poop is distinct from true) or (morning_poop = true and morning_poop_at is not null) or (morning_poop = false and morning_poop_at is null)),
  constraint daycare_poop_consistent check ((daycare_poop is distinct from false and daycare_poop is distinct from true) or (daycare_poop = true and daycare_poop_at is not null) or (daycare_poop = false and daycare_poop_at is null))
);

create index if not exists daily_logs_diary_date_idx on public.daily_logs(diary_date desc);

create or replace function public.alliediary_set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists alliediary_daily_logs_updated_at on public.daily_logs;
create trigger alliediary_daily_logs_updated_at
before update on public.daily_logs
for each row execute function public.alliediary_set_updated_at();

create or replace function public.alliediary_is_member()
returns boolean
language sql
security definer
set search_path = ''
stable
as $$
  select exists (
    select 1 from public.alliediary_members m
    where m.user_id = (select auth.uid())
  );
$$;

revoke all on function public.alliediary_is_member() from public;
grant execute on function public.alliediary_is_member() to authenticated;

alter table public.alliediary_members enable row level security;
alter table public.daily_logs enable row level security;

-- I membri possono leggere l'elenco dei membri; non possono autorizzare altri utenti dall'app.
drop policy if exists "Members can view members" on public.alliediary_members;
create policy "Members can view members" on public.alliediary_members
for select to authenticated using (public.alliediary_is_member());

-- Solo gli account inseriti manualmente in alliediary_members possono leggere e modificare il diario.
drop policy if exists "Members can read daily logs" on public.daily_logs;
create policy "Members can read daily logs" on public.daily_logs
for select to authenticated using (public.alliediary_is_member());

drop policy if exists "Members can insert daily logs" on public.daily_logs;
create policy "Members can insert daily logs" on public.daily_logs
for insert to authenticated with check (public.alliediary_is_member() and (created_by is null or created_by = (select auth.uid())) and (updated_by is null or updated_by = (select auth.uid())));

drop policy if exists "Members can update daily logs" on public.daily_logs;
create policy "Members can update daily logs" on public.daily_logs
for update to authenticated using (public.alliediary_is_member())
with check (public.alliediary_is_member() and (updated_by is null or updated_by = (select auth.uid())));

drop policy if exists "Members can delete daily logs" on public.daily_logs;
create policy "Members can delete daily logs" on public.daily_logs
for delete to authenticated using (public.alliediary_is_member());

grant select on public.alliediary_members to authenticated;
grant select, insert, update, delete on public.daily_logs to authenticated;

-- DOPO aver creato il primo account da AllieDiary:
-- 1) Supabase > Authentication > Users: copia il suo User UID.
-- 2) Esegui questa query sostituendo l'UUID:
-- insert into public.alliediary_members (user_id) values ('INCOLLA-QUI-USER-UID');
-- 3) Ripeti per ogni altro account autorizzato.
-- Non attivare policy anon/public: il diario è riservato agli utenti autenticati e autorizzati.
