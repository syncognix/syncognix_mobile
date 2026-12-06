-- ============================================================================
-- SYNCOGNIX — STANDALONE SAFE MIGRATION: SELF-SERVICE ACCOUNT DELETION RPC
-- Target Supabase Project: https://gedmamhxqbwiauisqtjk.supabase.co
--
-- SAFETY SUMMARY:
--   • Creates ONLY the function `public.delete_own_account()`.
--   • Does NOT alter, drop, or touch any existing tables, RLS policies,
--     triggers, or customer rows during deployment.
--   • Takes NO parameters and always scopes deletion strictly to `auth.uid()`.
--   • Revokes execute from `public` and `anon`; grants execute ONLY to
--     `authenticated` users.
--   • Guards `storage.objects` cleanup against hosted Supabase's
--     `storage.protect_delete` trigger so deletion never rolls back if the
--     user previously uploaded files.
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

  -- Attempt to remove user-owned storage metadata in `client-documents`.
  -- Hosted Supabase may enforce `storage.protect_delete()` against direct SQL
  -- deletes on `storage.objects`; catching that ensures `auth.users` deletion
  -- always completes cleanly rather than rolling back.
  begin
    delete from storage.objects
    where bucket_id = 'client-documents'
      and (storage.foldername(name))[1] = v_uid::text;
  exception when others then
    null;
  end;

  -- Permanently delete the caller's auth record.
  -- Foreign-key cascades remove only rows owned by `v_uid`:
  --   ON DELETE CASCADE : profiles, projects, project_milestones,
  --                       project_tasks, weekly_briefings, documents,
  --                       invoices, subscriptions, notifications,
  --                       support_tickets
  --   ON DELETE SET NULL: project_briefs.user_id
  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.delete_own_account() from public;
revoke all on function public.delete_own_account() from anon;
grant execute on function public.delete_own_account() to authenticated;

-- ============================================================================
-- OPTIONAL READ-ONLY VERIFICATION (safe to run; does not modify any data)
-- ============================================================================
-- select
--   n.nspname as schema_name,
--   p.proname as function_name,
--   p.prosecdef as is_security_definer,
--   has_function_privilege('anon', p.oid, 'EXECUTE') as anon_can_execute,
--   has_function_privilege('authenticated', p.oid, 'EXECUTE') as authenticated_can_execute
-- from pg_proc p
-- join pg_namespace n on n.oid = p.pronamespace
-- where n.nspname = 'public' and p.proname = 'delete_own_account';
