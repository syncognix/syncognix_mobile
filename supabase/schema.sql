-- Syncognix Web & Mobile Client Portal — Supabase Schema & Row Level Security (RLS)
-- Apply in your Supabase SQL Editor only if these tables do not already exist.

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  status text not null default 'active',
  phase text not null default 'Discovery',
  progress int not null default 0 check (progress >= 0 and progress <= 100),
  lead_name text,
  updated_at timestamptz not null default now()
);

create table if not exists public.project_milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  status text not null default 'pending',
  due_date timestamptz
);

create table if not exists public.project_tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  status text not null default 'todo',
  assignee text,
  due_date timestamptz
);

create table if not exists public.weekly_briefings (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  summary text not null,
  published_at timestamptz not null default now()
);

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  name text not null,
  storage_path text not null,
  category text,
  created_at timestamptz not null default now()
);

create table if not exists public.invoices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  invoice_number text not null,
  amount_usd numeric(12,2) not null,
  status text not null default 'open',
  payment_url text,
  due_date timestamptz
);

create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  plan_name text not null,
  amount_usd numeric(12,2) not null,
  billing_interval text not null default 'month',
  status text not null default 'active',
  manage_url text,
  renews_at timestamptz
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  category text not null default 'update',
  read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  subject text not null,
  message text not null,
  priority text not null default 'normal',
  status text not null default 'open',
  created_at timestamptz not null default now()
);

create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  phone text,
  subject text,
  message text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.project_briefs (
  id uuid primary key default gen_random_uuid(),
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

-- Enable Row Level Security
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

-- Customer-only policies
create policy "Users view own projects" on public.projects for select using (auth.uid() = user_id);
create policy "Users view own milestones" on public.project_milestones for select using (auth.uid() = user_id);
create policy "Users view own tasks" on public.project_tasks for select using (auth.uid() = user_id);
create policy "Users view own briefings" on public.weekly_briefings for select using (auth.uid() = user_id);
create policy "Users view own documents" on public.documents for select using (auth.uid() = user_id);
create policy "Users upload own documents" on public.documents for insert with check (auth.uid() = user_id);
create policy "Users view own invoices" on public.invoices for select using (auth.uid() = user_id);
create policy "Users view own subscriptions" on public.subscriptions for select using (auth.uid() = user_id);
create policy "Users view own notifications" on public.notifications for select using (auth.uid() = user_id);
create policy "Users update own notifications" on public.notifications for update using (auth.uid() = user_id);
create policy "Users view own tickets" on public.support_tickets for select using (auth.uid() = user_id);
create policy "Users create own tickets" on public.support_tickets for insert with check (auth.uid() = user_id);

-- Public intake insert policies
create policy "Public can submit contact messages" on public.contact_messages for insert with check (true);
create policy "Public can submit project briefs" on public.project_briefs for insert with check (true);
