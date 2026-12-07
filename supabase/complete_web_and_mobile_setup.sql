-- ============================================================================
-- SYNCOGNIX — ALL-IN-ONE PRODUCTION SETUP SQL (WEB + ANDROID + iOS)
-- Target Supabase Project: https://gedmamhxqbwiauisqtjk.supabase.co
--
-- SAFE TO RE-RUN (100% IDEMPOTENT):
--   • Never drops existing tables or modifies real customer data.
--   • Creates all 13 tables, indexes, triggers, private storage bucket,
--     hardened Row-Level Security (RLS) policies, and self-service
--     `public.delete_own_account()` RPC (required by Google Play & Apple).
--   • Automatically seeds synthetic demo data if `demo@syncognix.com` or
--     `play-reviewer@syncognix.com` exists in `auth.users` (skips cleanly
--     without rolling back if not yet created).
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

-- Backfill profile rows for any pre-existing auth.users
insert into public.profiles (id, email, first_name, last_name, company_name)
select
  u.id,
  u.email,
  coalesce(u.raw_user_meta_data ->> 'first_name', ''),
  coalesce(u.raw_user_meta_data ->> 'last_name', ''),
  coalesce(u.raw_user_meta_data ->> 'company_name', '')
from auth.users u
on conflict (id) do nothing;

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
-- 10. SUPPORT TICKETS (also logs confirmed Google Play orders)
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
-- 13. NEWSLETTER SUBSCRIBERS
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
-- RLS POLICIES — STRICT PER-USER ISOLATION + SAFE PUBLIC INTAKE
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

-- Public intake forms (insert-only; zero public read access)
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
-- PRIVATE STORAGE BUCKET: `client-documents` (PER-USER FOLDER RLS)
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
-- SELF-SERVICE ACCOUNT DELETION RPC (GOOGLE PLAY & APPLE APP STORE COMPLIANT)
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

  begin
    delete from storage.objects
    where bucket_id = 'client-documents'
      and (storage.foldername(name))[1] = v_uid::text;
  exception when others then
    null;
  end;

  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_own_account() from public;
revoke all on function public.delete_own_account() from anon;
grant execute on function public.delete_own_account() to authenticated;

-- ============================================================================
-- SYNTHETIC DEMO REVIEWER SEED (SUPPORTS demo@ OR play-reviewer@syncognix.com)
-- ============================================================================
do $$
declare
  v_demo_email text;
  v_uid uuid;
  v_proj_1 uuid;
  v_proj_2 uuid;
begin
  select id, email into v_uid, v_demo_email
  from auth.users
  where lower(email) in ('demo@syncognix.com', 'play-reviewer@syncognix.com')
  order by case when lower(email) = 'demo@syncognix.com' then 0 else 1 end
  limit 1;

  if v_uid is null then
    raise notice 'Schema & RLS ready! No demo user found yet — create demo@syncognix.com in Authentication → Users (Auto Confirm ON) and re-run to seed demo portal data.';
    return;
  end if;

  insert into public.profiles (id, email, first_name, last_name, company_name, phone)
  values (
    v_uid,
    v_demo_email,
    'Alex',
    'Rivera',
    'Northstar Retail Group (Demo)',
    '+1 (555) 010-2040'
  )
  on conflict (id) do update set
    first_name = excluded.first_name,
    last_name = excluded.last_name,
    company_name = excluded.company_name,
    phone = excluded.phone,
    updated_at = now();

  if exists (select 1 from public.projects where user_id = v_uid) then
    raise notice 'Schema & RLS updated! Demo portal data already exists for % (%).', v_demo_email, v_uid;
    return;
  end if;

  insert into public.projects (user_id, name, description, status, phase, progress, lead_name)
  values (
    v_uid,
    'E-Commerce Storefront Redesign (Demo)',
    'Full brand refresh, mobile-first storefront build, and checkout conversion optimization.',
    'active',
    'Design & Engineering',
    68,
    'Jordan Ellis'
  )
  returning id into v_proj_1;

  insert into public.projects (user_id, name, description, status, phase, progress, lead_name)
  values (
    v_uid,
    'Organic Search & Content Growth (Demo)',
    'Technical SEO audit, structured schema rollout, and monthly editorial calendar.',
    'active',
    'Execution',
    45,
    'Morgan Patel'
  )
  returning id into v_proj_2;

  insert into public.project_milestones (project_id, user_id, title, status, due_date)
  values
    (v_proj_1, v_uid, 'Discovery & Information Architecture', 'completed', now() - interval '21 days'),
    (v_proj_1, v_uid, 'Interactive Design System & Prototype', 'completed', now() - interval '7 days'),
    (v_proj_1, v_uid, 'Responsive Frontend & CMS Integration', 'in_progress', now() + interval '10 days'),
    (v_proj_1, v_uid, 'QA Launch Readiness & Handover', 'pending', now() + interval '24 days'),
    (v_proj_2, v_uid, 'Technical SEO Crawl & Baseline Report', 'completed', now() - interval '10 days'),
    (v_proj_2, v_uid, 'Core Web Vitals & Landing Page Rollout', 'in_progress', now() + interval '14 days');

  insert into public.project_tasks (project_id, user_id, title, status, assignee, due_date)
  values
    (v_proj_1, v_uid, 'Finalize typography and color tokens', 'done', 'Design Team', now() - interval '9 days'),
    (v_proj_1, v_uid, 'Build responsive product listing grid', 'in_progress', 'Frontend Team', now() + interval '4 days'),
    (v_proj_1, v_uid, 'Configure staging domain & SSL', 'todo', 'Cloud Team', now() + interval '9 days'),
    (v_proj_2, v_uid, 'Publish 4 pillar landing pages', 'in_progress', 'SEO Team', now() + interval '6 days');

  insert into public.weekly_briefings (project_id, user_id, title, summary, published_at)
  values
    (
      v_proj_1,
      v_uid,
      'Week 6 Progress Briefing',
      'Completed design system sign-off and implemented core navigation and catalog templates on staging. Next week focuses on checkout QA and mobile responsiveness.',
      now() - interval '2 days'
    ),
    (
      v_proj_2,
      v_uid,
      'Week 3 SEO Briefing',
      'Resolved 18 crawl warnings, submitted updated XML sitemaps, and finalized keyword briefs for Q1 landing pages.',
      now() - interval '4 days'
    );

  insert into public.invoices (user_id, project_id, invoice_number, amount_usd, status, payment_url, due_date, paid_at)
  values
    (v_uid, v_proj_1, 'SYN-DEMO-1001', 2400.00, 'paid', null, now() - interval '20 days', now() - interval '22 days'),
    (v_uid, v_proj_1, 'SYN-DEMO-1002', 1800.00, 'open', 'https://syncognix.com/plans', now() + interval '14 days', null);

  insert into public.subscriptions (user_id, plan_name, amount_usd, billing_interval, status, manage_url, renews_at)
  values (
    v_uid,
    'Growth Partner Retainer (Demo)',
    1950.00,
    'month',
    'active',
    'https://syncognix.com/plans',
    now() + interval '18 days'
  );

  insert into public.notifications (user_id, title, body, category, read)
  values
    (v_uid, 'Week 6 Briefing Published', 'Your latest weekly update for E-Commerce Storefront Redesign (Demo) is ready to review.', 'briefing', false),
    (v_uid, 'Milestone Approved', 'Interactive Design System & Prototype has been marked completed.', 'milestone', true);

  insert into public.support_tickets (user_id, project_id, subject, message, priority, status)
  values (
    v_uid,
    v_proj_1,
    'Staging Preview Feedback (Demo)',
    'Header contrast looks great on mobile. Please share the updated timeline for checkout QA.',
    'normal',
    'open'
  );

  raise notice 'Successfully seeded synthetic reviewer portal data for % (%).', v_demo_email, v_uid;
end;
$$;

-- ============================================================================
-- FINAL VERIFICATION SUMMARY (READ-ONLY OUTPUT)
-- ============================================================================
select
  (select count(*) from information_schema.tables where table_schema = 'public' and table_type = 'BASE TABLE') as public_tables,
  (select count(*) from pg_policies where schemaname = 'public') as public_rls_policies,
  (select count(*) from storage.buckets where id = 'client-documents') as storage_bucket_ready,
  (select has_function_privilege('authenticated', 'public.delete_own_account()', 'EXECUTE')) as delete_account_rpc_ready;
