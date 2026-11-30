-- Keep-alive for the Supabase free tier, which pauses a project after about a
-- week without activity. A read-only REST ping (the first version of
-- .github/workflows/supabase-keepalive.yml) did not stop a pause, so the ping
-- now calls keepalive_ping(), which writes one timestamp.
--
-- The table holds a single row and no family or user data. RLS is enabled
-- with no policies, so clients cannot read or write it directly; the only way
-- in is the SECURITY DEFINER function below.

create table public.keepalive (
  id integer primary key default 1 check (id = 1),
  pinged_at timestamptz not null default now()
);

insert into public.keepalive (id) values (1) on conflict (id) do nothing;

alter table public.keepalive enable row level security;

create or replace function public.keepalive_ping()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  update public.keepalive set pinged_at = now() where id = 1 returning pinged_at;
$$;

revoke all on function public.keepalive_ping() from public;
grant execute on function public.keepalive_ping() to anon, authenticated;
