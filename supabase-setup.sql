-- Run this once in Supabase: SQL Editor -> New query.
-- This app intentionally has no online sign-in. It stores one shared checklist record.
-- Anyone who can load the deployed app can read and update this record.

create table if not exists public.jeevan_app_state (
  profile text primary key check (profile = 'jeevan'),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.jeevan_app_state enable row level security;
grant select, insert, update on public.jeevan_app_state to anon;

drop policy if exists "Public shared checklist can be read" on public.jeevan_app_state;
drop policy if exists "Public shared checklist can be created" on public.jeevan_app_state;
drop policy if exists "Public shared checklist can be updated" on public.jeevan_app_state;

create policy "Public shared checklist can be read" on public.jeevan_app_state
for select to anon using (profile = 'jeevan');
create policy "Public shared checklist can be created" on public.jeevan_app_state
for insert to anon with check (profile = 'jeevan');
create policy "Public shared checklist can be updated" on public.jeevan_app_state
for update to anon using (profile = 'jeevan') with check (profile = 'jeevan');

-- Persistent PDF shelf (private bucket; the app creates time-limited viewing links).
insert into storage.buckets (id, name, public)
values ('jeevan-pdfs', 'jeevan-pdfs', false)
on conflict (id) do update set public = false;

drop policy if exists "Jeevan PDFs can be listed" on storage.objects;
drop policy if exists "Jeevan PDFs can be uploaded" on storage.objects;
create policy "Jeevan PDFs can be listed" on storage.objects
for select to anon using (bucket_id = 'jeevan-pdfs');
create policy "Jeevan PDFs can be uploaded" on storage.objects
for insert to anon with check (bucket_id = 'jeevan-pdfs');
