-- RS Creative Labs | Client Work Tracker
-- Run this entire script in Supabase Dashboard > SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  client_name text,
  start_date date,
  due_date date,
  is_published boolean not null default true,
  share_slug text not null unique,
  created_at timestamptz not null default now()
);
create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'not_started' check (status in ('not_started','in_progress','review','completed')),
  due_date date,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);
create table if not exists public.updates (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  message text not null,
  created_at timestamptz not null default now()
);

alter table public.projects enable row level security;
alter table public.tasks enable row level security;
alter table public.updates enable row level security;

-- Owners can manage only their own projects.
drop policy if exists "Owners manage own projects" on public.projects;
create policy "Owners manage own projects" on public.projects for all to authenticated
using (owner_id = auth.uid()) with check (owner_id = auth.uid());
-- Anonymous clients can only read published projects. The share_slug is the unguessable URL token.
drop policy if exists "Public can view published projects" on public.projects;
create policy "Public can view published projects" on public.projects for select to anon, authenticated
using (is_published = true);

-- Owners manage child records through ownership of the parent project.
drop policy if exists "Owners manage own tasks" on public.tasks;
create policy "Owners manage own tasks" on public.tasks for all to authenticated
using (exists(select 1 from public.projects p where p.id=project_id and p.owner_id=auth.uid()))
with check (exists(select 1 from public.projects p where p.id=project_id and p.owner_id=auth.uid()));
drop policy if exists "Public can view tasks for published projects" on public.tasks;
create policy "Public can view tasks for published projects" on public.tasks for select to anon, authenticated
using (exists(select 1 from public.projects p where p.id=project_id and p.is_published=true));

-- Owners manage updates; clients can read updates for published projects.
drop policy if exists "Owners manage own updates" on public.updates;
create policy "Owners manage own updates" on public.updates for all to authenticated
using (exists(select 1 from public.projects p where p.id=project_id and p.owner_id=auth.uid()))
with check (exists(select 1 from public.projects p where p.id=project_id and p.owner_id=auth.uid()));
drop policy if exists "Public can view updates for published projects" on public.updates;
create policy "Public can view updates for published projects" on public.updates for select to anon, authenticated
using (exists(select 1 from public.projects p where p.id=project_id and p.is_published=true));

grant usage on schema public to anon, authenticated;
grant select on public.projects, public.tasks, public.updates to anon, authenticated;
grant insert, update, delete on public.projects, public.tasks, public.updates to authenticated;
