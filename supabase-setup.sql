-- Snuggles book: run this once in Supabase → SQL Editor → New query → Run.
-- Change the two emails at the bottom first.

create table if not exists public.docs (
  col text not null,
  id text not null,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (col, id)
);

create table if not exists public.members (
  email text primary key
);

alter table public.docs enable row level security;
alter table public.members enable row level security;

-- signed-in people may use the docs table (the rules below still apply);
-- nobody gets the members list through the app
grant select, insert, update, delete on public.docs to authenticated;
revoke all on public.docs from anon;
revoke all on public.members from anon, authenticated;

-- true when the signed-in person's email is on the household list
create or replace function public.is_member()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.members
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on function public.is_member() from public, anon;
grant execute on function public.is_member() to authenticated;

drop policy if exists "household reads" on public.docs;
drop policy if exists "household adds" on public.docs;
drop policy if exists "household changes" on public.docs;
drop policy if exists "household deletes" on public.docs;
create policy "household reads"   on public.docs for select to authenticated using (public.is_member());
create policy "household adds"    on public.docs for insert to authenticated with check (public.is_member());
create policy "household changes" on public.docs for update to authenticated using (public.is_member()) with check (public.is_member());
create policy "household deletes" on public.docs for delete to authenticated using (public.is_member());

-- live updates between phones
do $$ begin
  alter publication supabase_realtime add table public.docs;
exception when duplicate_object then null; end $$;

-- the household: put your two real emails here
insert into public.members (email) values
  ('CATH-EMAIL-HERE'),
  ('CONNER-EMAIL-HERE')
on conflict do nothing;
