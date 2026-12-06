-- ============================================================================
-- SYNCOGNIX — SYNTHETIC DEMO DATA FOR GOOGLE PLAY REVIEWER ACCOUNT
-- Target Supabase Project: https://gedmamhxqbwiauisqtjk.supabase.co
--
-- PREREQUISITE:
--   1. In Supabase Dashboard → Authentication → Users → Add user, create:
--        Email   : play-reviewer@syncognix.com
--        Password: <choose a strong unique password & save in password manager>
--        Auto Confirm User: ON
--   2. Then run this script in Supabase SQL Editor.
--
-- SAFETY GUARANTEES:
--   • Scoped strictly to the single synthetic user `play-reviewer@syncognix.com`.
--   • Uses 100% fictional company/project/invoice data (zero real client PII).
--   • Idempotent: skips seeding if demo projects already exist for this user.
--   • Never modifies or deletes any other customer's account or records.
-- ============================================================================

do $$
declare
  v_demo_email constant text := 'play-reviewer@syncognix.com';
  v_uid uuid;
  v_proj_1 uuid;
  v_proj_2 uuid;
begin
  select id into v_uid
  from auth.users
  where lower(email) = lower(v_demo_email)
  limit 1;

  if v_uid is null then
    raise exception 'Demo user "%" not found in auth.users. Create it in Authentication → Users (Auto Confirm ON) first.', v_demo_email;
  end if;

  -- Update synthetic profile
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

  -- Skip if already seeded for this demo account
  if exists (select 1 from public.projects where user_id = v_uid) then
    raise notice 'Synthetic portal data already exists for % (%). Skipping duplicate insert.', v_demo_email, v_uid;
    return;
  end if;

  -- 1. Projects (2 synthetic active projects)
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

  -- 2. Milestones
  insert into public.project_milestones (project_id, user_id, title, status, due_date)
  values
    (v_proj_1, v_uid, 'Discovery & Information Architecture', 'completed', now() - interval '21 days'),
    (v_proj_1, v_uid, 'Interactive Design System & Prototype', 'completed', now() - interval '7 days'),
    (v_proj_1, v_uid, 'Responsive Frontend & CMS Integration', 'in_progress', now() + interval '10 days'),
    (v_proj_1, v_uid, 'QA Launch Readiness & Handover', 'pending', now() + interval '24 days'),
    (v_proj_2, v_uid, 'Technical SEO Crawl & Baseline Report', 'completed', now() - interval '10 days'),
    (v_proj_2, v_uid, 'Core Web Vitals & Landing Page Rollout', 'in_progress', now() + interval '14 days');

  -- 3. Tasks
  insert into public.project_tasks (project_id, user_id, title, status, assignee, due_date)
  values
    (v_proj_1, v_uid, 'Finalize typography and color tokens', 'done', 'Design Team', now() - interval '9 days'),
    (v_proj_1, v_uid, 'Build responsive product listing grid', 'in_progress', 'Frontend Team', now() + interval '4 days'),
    (v_proj_1, v_uid, 'Configure staging domain & SSL', 'todo', 'Cloud Team', now() + interval '9 days'),
    (v_proj_2, v_uid, 'Publish 4 pillar landing pages', 'in_progress', 'SEO Team', now() + interval '6 days');

  -- 4. Weekly Briefings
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

  -- 5. Invoices (synthetic B2B service records)
  insert into public.invoices (user_id, project_id, invoice_number, amount_usd, status, payment_url, due_date, paid_at)
  values
    (
      v_uid,
      v_proj_1,
      'SYN-DEMO-1001',
      2400.00,
      'paid',
      null,
      now() - interval '20 days',
      now() - interval '22 days'
    ),
    (
      v_uid,
      v_proj_1,
      'SYN-DEMO-1002',
      1800.00,
      'open',
      'https://syncognix.com/plans',
      now() + interval '14 days',
      null
    );

  -- 6. Subscription / Engagement Plan
  insert into public.subscriptions (user_id, plan_name, amount_usd, billing_interval, status, manage_url, renews_at)
  values (
    v_uid,
    'Growth Partner Retainer (Demo)',
    1500.00,
    'month',
    'active',
    'https://syncognix.com/plans',
    now() + interval '18 days'
  );

  -- 7. Notifications
  insert into public.notifications (user_id, title, body, category, read)
  values
    (
      v_uid,
      'Week 6 Briefing Published',
      'Your latest weekly update for E-Commerce Storefront Redesign (Demo) is ready to review.',
      'briefing',
      false
    ),
    (
      v_uid,
      'Milestone Approved',
      'Interactive Design System & Prototype has been marked completed.',
      'milestone',
      true
    );

  -- 8. Support Ticket
  insert into public.support_tickets (user_id, project_id, subject, message, priority, status)
  values (
    v_uid,
    v_proj_1,
    'Staging Preview Feedback (Demo)',
    'Header contrast looks great on mobile. Please share the updated timeline for checkout QA.',
    'normal',
    'open'
  );

  raise notice 'Successfully seeded synthetic Play reviewer portal data for % (%).', v_demo_email, v_uid;
end;
$$;
