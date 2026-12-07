-- ============================================================================
-- SYNCOGNIX — COMPLETE PRODUCTION DATABASE SCHEMA & ROW LEVEL SECURITY (RLS)
-- Project: https://gedmamhxqbwiauisqtjk.supabase.co
-- Safe to re-run (idempotent: uses IF NOT EXISTS & DROP POLICY IF EXISTS)
-- ============================================================================

create extension if not exists pgcrypto;

-- ----------------------------------------------------------------------------
-- 1. USER PROFILES (synced automatically with auth.users)
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  first_name text,
  last_name text,
  company_name text,
  phone text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, first_name, last_name, company_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data ->> 'first_name', ''),
    coalesce(new.raw_user_meta_data ->> 'last_name', ''),
    coalesce(new.raw_user_meta_data ->> 'company_name', '')
  )
  on conflict (id) do update set
    email = excluded.email,
    first_name = coalesce(nullif(excluded.first_name, ''), public.profiles.first_name),
    last_name = coalesce(nullif(excluded.last_name, ''), public.profiles.last_name),
    company_name = coalesce(nullif(excluded.company_name, ''), public.profiles.company_name),
    updated_at = now();
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ----------------------------------------------------------------------------
-- 2. PROJECTS
-- ----------------------------------------------------------------------------
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  description text,
  status text not null default 'active',
  phase text not null default 'Discovery',
  progress int not null default 0 check (progress >= 0 and progress <= 100),
  lead_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists idx_projects_user_id on public.projects(user_id);

-- ----------------------------------------------------------------------------
-- 3. PROJECT MILESTONES
-- ----------------------------------------------------------------------------
create table if not exists public.project_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  status text not null default 'pending',
  due_date timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists idx_milestones_project_id on public.project_milestones(project_id);
create index if not exists idx_milestones_user_id on public.project_milestones(user_id);

-- ----------------------------------------------------------------------------
-- 4. PROJECT TASKS
-- ----------------------------------------------------------------------------
create table if not exists public.project_tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  status text not null default 'todo',
  assignee text,
  due_date timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists idx_tasks_project_id on public.project_tasks(project_id);
create index if not exists idx_tasks_user_id on public.project_tasks(user_id);

-- ----------------------------------------------------------------------------
-- 5. WEEKLY BRIEFINGS
-- ----------------------------------------------------------------------------
create table if not exists public.weekly_briefings (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  summary text not null,
  published_at timestamptz not null default now()
);
create index if not exists idx_briefings_project_id on public.weekly_briefings(project_id);
create index if not exists idx_briefings_user_id on public.weekly_briefings(user_id);

-- ----------------------------------------------------------------------------
-- 6. DOCUMENTS (metadata for private Supabase Storage bucket `client-documents`)
-- ----------------------------------------------------------------------------
create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  name text not null,
  storage_path text not null,
  category text default 'Client Upload',
  mime_type text,
  size_bytes bigint,
  created_at timestamptz not null default now()
);
create index if not exists idx_documents_user_id on public.documents(user_id);

-- ----------------------------------------------------------------------------
-- 7. INVOICES
-- ----------------------------------------------------------------------------
create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  invoice_number text not null,
  amount_usd numeric(12,2) not null,
  status text not null default 'open',
  payment_url text,
  due_date timestamptz,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists idx_invoices_user_id on public.invoices(user_id);

-- ----------------------------------------------------------------------------
-- 8. SUBSCRIPTIONS / ENGAGEMENT PLANS
-- ----------------------------------------------------------------------------
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_name text not null,
  amount_usd numeric(12,2) not null,
  billing_interval text not null default 'month',
  status text not null default 'active',
  manage_url text,
  renews_at timestamptz,
  created_at timestamptz not null default now()
);
create index if not exists idx_subscriptions_user_id on public.subscriptions(user_id);

-- ----------------------------------------------------------------------------
-- 9. NOTIFICATIONS
-- ----------------------------------------------------------------------------
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  category text not null default 'update',
  read boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists idx_notifications_user_id on public.notifications(user_id);

-- ----------------------------------------------------------------------------
-- 10. SUPPORT TICKETS
-- ----------------------------------------------------------------------------
create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  subject text not null,
  message text not null,
  priority text not null default 'normal',
  status text not null default 'open',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists idx_tickets_user_id on public.support_tickets(user_id);

-- ----------------------------------------------------------------------------
-- 11. PUBLIC CONTACT MESSAGES (/contact)
-- ----------------------------------------------------------------------------
create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text,
  message text not null,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 12. PUBLIC PROJECT BRIEFS (/start 5-step guided intake)
-- ----------------------------------------------------------------------------
create table if not exists public.project_briefs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  name text not null,
  email text not null,
  phone text,
  company text,
  company_website text,
  direction text,
  stage text,
  outcome text,
  project_detail text,
  timeline text,
  budget text,
  created_at timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- 13. NEWSLETTER SUBSCRIBERS (Homepage Footer)
-- ----------------------------------------------------------------------------
create table if not exists public.newsletter_subscribers (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- ENABLE ROW LEVEL SECURITY (RLS) ON EVERY TABLE
-- ============================================================================
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.project_milestones enable row level security;
alter table public.project_tasks enable row level security;
alter table public.weekly_briefings enable row level security;
alter table public.documents enable row level security;
alter table public.invoices enable row level security;
alter table public.subscriptions enable row level security;
alter table public.notifications enable row level security;
alter table public.support_tickets enable row level security;
alter table public.contact_messages enable row level security;
alter table public.project_briefs enable row level security;
alter table public.newsletter_subscribers enable row level security;

-- ============================================================================
-- RLS POLICIES — CUSTOMER-SCOPED ACCESS ONLY
-- ============================================================================
drop policy if exists "Users view own profile" on public.profiles;
create policy "Users view own profile" on public.profiles
  for select using (auth.uid() = id);

drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile" on public.profiles
  for insert with check (auth.uid() = id);

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles
  for update using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Users view own projects" on public.projects;
create policy "Users view own projects" on public.projects
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own milestones" on public.project_milestones;
create policy "Users view own milestones" on public.project_milestones
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own tasks" on public.project_tasks;
create policy "Users view own tasks" on public.project_tasks
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own briefings" on public.weekly_briefings;
create policy "Users view own briefings" on public.weekly_briefings
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own documents" on public.documents;
create policy "Users view own documents" on public.documents
  for select using (auth.uid() = user_id);

drop policy if exists "Users upload own documents" on public.documents;
create policy "Users upload own documents" on public.documents
  for insert with check (auth.uid() = user_id);

drop policy if exists "Users view own invoices" on public.invoices;
create policy "Users view own invoices" on public.invoices
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own subscriptions" on public.subscriptions;
create policy "Users view own subscriptions" on public.subscriptions
  for select using (auth.uid() = user_id);

drop policy if exists "Users view own notifications" on public.notifications;
create policy "Users view own notifications" on public.notifications
  for select using (auth.uid() = user_id);

drop policy if exists "Users update own notifications" on public.notifications;
create policy "Users update own notifications" on public.notifications
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users view own tickets" on public.support_tickets;
create policy "Users view own tickets" on public.support_tickets
  for select using (auth.uid() = user_id);

drop policy if exists "Users create own tickets" on public.support_tickets;
create policy "Users create own tickets" on public.support_tickets
  for insert with check (auth.uid() = user_id);

-- Public intake insert policies (no public read access!)
drop policy if exists "Public can submit contact messages" on public.contact_messages;
create policy "Public can submit contact messages" on public.contact_messages
  for insert with check (true);

drop policy if exists "Public can submit project briefs" on public.project_briefs;
create policy "Public can submit project briefs" on public.project_briefs
  for insert with check (true);

drop policy if exists "Public can subscribe to newsletter" on public.newsletter_subscribers;
create policy "Public can subscribe to newsletter" on public.newsletter_subscribers
  for insert with check (true);

-- ============================================================================
-- STORAGE BUCKET: `client-documents` (PRIVATE + PER-USER FOLDER RLS)
-- ============================================================================
insert into storage.buckets (id, name, public)
values ('client-documents', 'client-documents', false)
on conflict (id) do nothing;

drop policy if exists "Users upload to own folder" on storage.objects;
create policy "Users upload to own folder" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'client-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users read own folder" on storage.objects;
create policy "Users read own folder" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'client-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "Users delete own folder" on storage.objects;
create policy "Users delete own folder" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'client-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- ============================================================================
-- GOOGLE PLAY ACCOUNT DELETION RPC (SELF-SERVICE, AUTHENTICATED USER ONLY)
-- ============================================================================
create or replace function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = public, auth, storage
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Not authenticated';
  end if;

  -- Attempt to remove user-owned storage files in client-documents bucket.
  -- Guarded against hosted Supabase's `storage.protect_delete()` trigger so
  -- account deletion never rolls back if the user previously uploaded files.
  begin
    delete from storage.objects
    where bucket_id = 'client-documents'
      and (storage.foldername(name))[1] = v_uid::text;
  exception when others then
    null;
  end;

  -- Delete auth user (cascades to profiles, projects, milestones, tasks,
  -- briefings, documents, invoices, subscriptions, notifications, tickets)
  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_own_account() from public;
revoke all on function public.delete_own_account() from anon;
grant execute on function public.delete_own_account() to authenticated;
