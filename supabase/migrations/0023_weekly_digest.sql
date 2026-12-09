-- squawk-ignore-file prefer-robust-stmts, ban-drop-constraint
-- Justification: the Supabase CLI applies each migration file once, in a transaction; the column and
-- the function are added here and nothing else defines them. notification_prefs and
-- notification_outbox only hold opt-in rows and not yet sent pushes, so the ALTERs block nothing. The
-- dropped event check is re-added in the same transaction with one more allowed value.
-- 0023_weekly_digest: opt-in weekly group digest push (P9-T05, plan §7 P9, builds on P6b and 0022).
--
--   * notification_prefs.weekly_digest: boolean, default false (opt-in), per account and group.
--   * notification_outbox.event gets 'weekly_digest'; the row is addressed like a payment reminder
--     (payload.target_user_id), see 0022 and the `notify` function.
--   * enqueue_weekly_digests(now): the rules of docs/domain-rules.md "Weekly digest", in SQL: live
--     expenses (not settlement-type) with now - 7 days < created_at <= now, count and sum of
--     group_amount_cents. Only groups with at least one expense (no empty digests), only opted-in
--     people linked to a person of a live group with a device token. One row per account, group and
--     day (dedupe_key), so a second run on the same day does nothing.
--   * pg_cron job `weekly-digest`: Sundays 17:00 UTC (evening in Germany). Quiet hours of the
--     recipient apply in `notify`.

set lock_timeout = '1s';
set statement_timeout = '5s';

alter table public.notification_prefs
  add column weekly_digest boolean not null default false;

alter table public.notification_outbox drop constraint notification_outbox_event_check;
alter table public.notification_outbox add constraint notification_outbox_event_check check (
  event in ('expense_added', 'expense_changed', 'expense_deleted', 'settlement_added',
            'member_joined', 'payment_reminder', 'weekly_digest')) not valid;
alter table public.notification_outbox validate constraint notification_outbox_event_check;

create function public.enqueue_weekly_digests(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  c record;
  v_count integer := 0;
begin
  for c in
    select p.user_id, p.group_id, g.currency, s.n, s.total
    from public.notification_prefs p
    join public.groups g on g.id = p.group_id and g.deleted_at is null
    join public.group_memberships gm on gm.user_id = p.user_id and gm.group_id = p.group_id
      and gm.member_id is not null
    cross join lateral (
      select count(*) as n, coalesce(sum(e.group_amount_cents), 0) as total
      from public.expenses e
      where e.group_id = p.group_id and e.deleted_at is null and e.type <> 'settlement'
        and e.created_at > p_now - interval '7 days' and e.created_at <= p_now
    ) s
    where p.weekly_digest
      and s.n > 0
      and exists (select 1 from public.device_tokens t where t.user_id = p.user_id)
  loop
    perform public.enqueue_notification(
      c.group_id, null, 'weekly_digest', c.group_id,
      'weekly_digest:' || c.user_id::text || ':' || c.group_id::text || ':' || (p_now::date)::text,
      jsonb_build_object(
        'target_user_id', c.user_id::text,
        'count', c.n,
        'amount_cents', c.total,
        'currency', c.currency));
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

revoke all on function public.enqueue_weekly_digests(timestamptz) from public, anon, authenticated;
grant execute on function public.enqueue_weekly_digests(timestamptz) to service_role;

select cron.schedule('weekly-digest', '0 17 * * 0', 'select public.enqueue_weekly_digests()');
