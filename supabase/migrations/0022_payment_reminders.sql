-- squawk-ignore-file prefer-robust-stmts, ban-drop-constraint
-- Justification: the Supabase CLI applies each migration file once, in a transaction; the columns and
-- the function are added here and nothing else defines them. notification_prefs and
-- notification_outbox only hold opt-in rows and not yet sent pushes, so the ALTERs block nothing. The
-- dropped event check is re-added in the same transaction with one more allowed value.
-- 0022_payment_reminders: opt-in "you still owe X" push (P9-T04, plan §7 P9, builds on P6b).
--
--   * notification_prefs.payment_reminder_days: null = off (default), else 7, 14 or 30. Per account and
--     group, written by the client like the other prefs. reminder_last_sent_at and reminders_sent are
--     the job's own memory (cooldown and the "3 in a row" cap); a client that edits them only changes
--     its own reminders.
--   * notification_outbox.event gets 'payment_reminder'. The row is addressed: payload.target_user_id
--     is the one recipient (the `notify` function, resolveRecipients).
--   * enqueue_payment_reminders(now): the rules of docs/domain-rules.md "Payment reminders", in SQL over
--     the same inputs as the Dart decidePaymentReminder:
--       balance      paid - share + settlements sent - settlements received, live rows, group currency
--                    (the SQL twin of computeBalances)
--       lastActivity newest of created_at of a live expense or settlement that involves the person and
--                    changed_at of an edit of such an expense
--     Only people who opted in, are linked to a person of a live group and have a device token (a
--     reminder nobody can receive is not counted). One row per account, group and day (dedupe_key).
--   * pg_cron job `payment-reminders` once a day at 10:07 UTC. The outbox, `notify` and the existing
--     cron job send it; quiet hours of the recipient apply there.
--
-- The text names the group and the amount, not the creditor: simplified debts are computed on the
-- device (the server has no copy of that logic).

set lock_timeout = '1s';
set statement_timeout = '5s';

alter table public.notification_prefs
  add column payment_reminder_days bigint check (payment_reminder_days in (7, 14, 30)),
  add column reminder_last_sent_at timestamptz,
  add column reminders_sent bigint not null default 0 check (reminders_sent >= 0);

alter table public.notification_outbox drop constraint notification_outbox_event_check;
alter table public.notification_outbox add constraint notification_outbox_event_check check (
  event in ('expense_added', 'expense_changed', 'expense_deleted', 'settlement_added',
            'member_joined', 'payment_reminder')) not valid;
alter table public.notification_outbox validate constraint notification_outbox_event_check;

create function public.enqueue_payment_reminders(p_now timestamptz default now())
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_min_cents constant bigint := 100;   -- minReminderCents
  v_max_in_a_row constant bigint := 3; -- maxRemindersInARow
  c record;
  v_count integer := 0;
begin
  for c in
    with cand as (
      select p.user_id, p.group_id, p.payment_reminder_days as n, p.reminder_last_sent_at as last_sent,
             p.reminders_sent, gm.member_id, g.currency
      from public.notification_prefs p
      join public.groups g on g.id = p.group_id and g.deleted_at is null
      join public.group_memberships gm on gm.user_id = p.user_id and gm.group_id = p.group_id
        and gm.member_id is not null
      where p.payment_reminder_days is not null
        and exists (select 1 from public.device_tokens t where t.user_id = p.user_id)
    ),
    calc as (
      select cand.*,
        (select coalesce(sum(ep.paid_cents), 0)
           from public.expense_payers ep
           join public.expenses e on e.id = ep.expense_id and e.group_id = ep.group_id
          where ep.group_id = cand.group_id and ep.member_id = cand.member_id and e.deleted_at is null)
        - (select coalesce(sum(es.share_cents), 0)
             from public.expense_shares es
             join public.expenses e on e.id = es.expense_id and e.group_id = es.group_id
            where es.group_id = cand.group_id and es.member_id = cand.member_id and e.deleted_at is null)
        + (select coalesce(sum(s.amount_cents), 0) from public.settlements s
            where s.group_id = cand.group_id and s.from_member = cand.member_id and s.deleted_at is null)
        - (select coalesce(sum(s.amount_cents), 0) from public.settlements s
            where s.group_id = cand.group_id and s.to_member = cand.member_id and s.deleted_at is null)
          as balance,
        (select max(t) from (
           select e.created_at as t
             from public.expenses e
            where e.group_id = cand.group_id and e.deleted_at is null
              and (exists (select 1 from public.expense_payers ep
                            where ep.expense_id = e.id and ep.member_id = cand.member_id)
                or exists (select 1 from public.expense_shares es
                            where es.expense_id = e.id and es.member_id = cand.member_id))
           union all
           select r.changed_at
             from public.expense_revisions r
             join public.expenses e on e.id = r.expense_id and e.group_id = r.group_id
            where r.group_id = cand.group_id and e.deleted_at is null
              and (exists (select 1 from public.expense_payers ep
                            where ep.expense_id = e.id and ep.member_id = cand.member_id)
                or exists (select 1 from public.expense_shares es
                            where es.expense_id = e.id and es.member_id = cand.member_id))
           union all
           select s.created_at
             from public.settlements s
            where s.group_id = cand.group_id and s.deleted_at is null
              and cand.member_id in (s.from_member, s.to_member)
         ) a) as last_activity
      from cand
    )
    select * from calc
    where balance <= -v_min_cents                                        -- notOwing, belowMinimum
      and last_activity is not null
      and p_now - last_activity >= make_interval(days => n::integer)              -- tooRecent
      and not (last_sent is not null and last_sent >= last_activity
               and reminders_sent >= v_max_in_a_row)                     -- limitReached
      and (last_sent is null or p_now - last_sent >= make_interval(days => n::integer)) -- cooldown
  loop
    perform public.enqueue_notification(
      c.group_id, null, 'payment_reminder', c.group_id,
      'payment_reminder:' || c.user_id::text || ':' || c.group_id::text || ':' || (p_now::date)::text,
      jsonb_build_object(
        'target_user_id', c.user_id::text,
        'amount_cents', -c.balance,
        'currency', c.currency));
    update public.notification_prefs p
    set reminder_last_sent_at = p_now,
        reminders_sent = case
          when c.last_sent is not null and c.last_sent >= c.last_activity then c.reminders_sent + 1
          else 1 end
    where p.user_id = c.user_id and p.group_id = c.group_id;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

revoke all on function public.enqueue_payment_reminders(timestamptz) from public, anon, authenticated;
grant execute on function public.enqueue_payment_reminders(timestamptz) to service_role;

select cron.schedule('payment-reminders', '7 10 * * *', 'select public.enqueue_payment_reminders()');
