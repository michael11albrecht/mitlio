-- Payment reminders (P9-T04): enqueue_payment_reminders follows the rules table of
-- docs/domain-rules.md "Payment reminders" (the Dart decidePaymentReminder is the twin).
-- Group A "Italy trip" (EUR): Anna (alice) paid 30,00, Anna, Ben (bob) and Cara share 10,00 each, so
-- Ben owes 10,00 and Anna is owed 20,00. The expense was created 2026-01-01. Everything runs as the
-- postgres role with a fixed "now", so the dates are exact.
begin;
create extension if not exists pgtap with schema extensions;
select plan(30);

create schema tests;

-- Back to the starting state: Ben opted in for 14 days, nothing queued, nothing sent yet.
create function tests.reset() returns void
language plpgsql as $$
begin
  delete from public.notification_outbox;
  update public.notification_prefs
    set payment_reminder_days = null, reminder_last_sent_at = null, reminders_sent = 0;
  update public.notification_prefs set payment_reminder_days = 14
    where user_id = '00000000-0000-0000-0000-000000000002';
end;
$$;

reset role;
insert into auth.users (id, aud, role, email) values
  ('00000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated', 'alice@example.test'),
  ('00000000-0000-0000-0000-000000000002', 'authenticated', 'authenticated', 'bob@example.test');
insert into public.groups (id, name, currency, created_by, updated_at) values
  ('00000000-0000-0000-0001-000000000001', 'Italy trip', 'EUR', '00000000-0000-0000-0000-000000000001', 'h1');
insert into public.members (id, group_id, updated_at, name, position) values
  ('00000000-0000-0000-0002-000000000001', '00000000-0000-0000-0001-000000000001', 'h1', 'Anna', 0),
  ('00000000-0000-0000-0002-000000000002', '00000000-0000-0000-0001-000000000001', 'h1', 'Ben', 1),
  ('00000000-0000-0000-0002-000000000003', '00000000-0000-0000-0001-000000000001', 'h1', 'Cara', 2);
insert into public.group_memberships (group_id, user_id, member_id) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0002-000000000001'),
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0002-000000000002');
insert into public.device_tokens (user_id, token, platform) values
  ('00000000-0000-0000-0000-000000000001', 'tok-alice', 'android'),
  ('00000000-0000-0000-0000-000000000002', 'tok-bob', 'ios');
insert into public.expenses (id, group_id, updated_at, title, amount_cents, currency, fx_rate_ppm,
                             group_amount_cents, date, type, split_mode, created_at) values
  ('00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0001-000000000001', 'h1', 'Villa',
   3000, 'EUR', 1000000, 3000, '2026-01-01', 'regular', 'equal', '2026-01-01T00:00:00Z');
insert into public.expense_payers (group_id, expense_id, member_id, paid_cents) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000001',
   '00000000-0000-0000-0002-000000000001', 3000);
insert into public.expense_shares (group_id, expense_id, member_id, share_cents, weight) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0002-000000000001', 1000, 1),
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0002-000000000002', 1000, 1),
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0002-000000000003', 1000, 1);
insert into public.notification_prefs (user_id, group_id) values
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0001-000000000001'),
  ('00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0001-000000000001');
select tests.reset();

-- send --------------------------------------------------------------------------------------------
select is(public.enqueue_payment_reminders('2026-01-15T10:00:00Z'), 1,
  'owes 10,00 for exactly 14 days: one reminder');
select is((select count(*) from public.notification_outbox), 1::bigint, 'one outbox row');
select is((select event from public.notification_outbox), 'payment_reminder', 'event is payment_reminder');
select is((select actor_user_id from public.notification_outbox), null, 'no actor');
select is((select group_id from public.notification_outbox), '00000000-0000-0000-0001-000000000001'::uuid,
  'group is set');
select is((select payload from public.notification_outbox),
  '{"target_user_id":"00000000-0000-0000-0000-000000000002","amount_cents":1000,"currency":"EUR",
    "group_name":"Italy trip"}'::jsonb,
  'payload: recipient, amount owed, currency and the group name only');
select is(
  (select reminders_sent = 1 and reminder_last_sent_at = '2026-01-15T10:00:00Z'
   from public.notification_prefs where user_id = '00000000-0000-0000-0000-000000000002'),
  true, 'the job remembers the reminder');
select is((select reminders_sent from public.notification_prefs
           where user_id = '00000000-0000-0000-0000-000000000001'), 0::bigint,
  'Anna (owed money, not opted in) is untouched');

-- cooldown and the cap ------------------------------------------------------------------------------
select is(public.enqueue_payment_reminders('2026-01-15T10:30:00Z'), 0, 'the same day again: cooldown');
select is(public.enqueue_payment_reminders('2026-01-28T10:00:00Z'), 0, 'after 13 days: still cooldown');
select is(public.enqueue_payment_reminders('2026-01-29T10:00:00Z'), 1, 'after 14 days: the second reminder');
select is(public.enqueue_payment_reminders('2026-02-12T10:00:00Z'), 1, 'the third reminder');
select is(public.enqueue_payment_reminders('2026-03-12T10:00:00Z'), 0,
  'no fourth reminder in a row (limitReached)');
select is((select reminders_sent from public.notification_prefs
           where user_id = '00000000-0000-0000-0000-000000000002'), 3::bigint, 'three in a row');

-- new activity involving Ben resets the count, and the clock -----------------------------------------
insert into public.expenses (id, group_id, updated_at, title, amount_cents, currency, fx_rate_ppm,
                             group_amount_cents, date, type, split_mode, created_at) values
  ('00000000-0000-0000-0003-000000000002', '00000000-0000-0000-0001-000000000001', 'h2', 'Fuel',
   2000, 'EUR', 1000000, 2000, '2026-03-01', 'regular', 'equal', '2026-03-10T00:00:00Z');
insert into public.expense_payers (group_id, expense_id, member_id, paid_cents) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000002',
   '00000000-0000-0000-0002-000000000001', 2000);
insert into public.expense_shares (group_id, expense_id, member_id, share_cents, weight) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000002', '00000000-0000-0000-0002-000000000001', 1000, 1),
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0003-000000000002', '00000000-0000-0000-0002-000000000002', 1000, 1);
select is(public.enqueue_payment_reminders('2026-03-20T10:00:00Z'), 0,
  'new expense 10 days ago: too recent');
select is(public.enqueue_payment_reminders('2026-03-24T10:00:00Z'), 1,
  '14 days after the new expense: reminded again, the count started over');
select is(
  (select reminders_sent from public.notification_prefs where user_id = '00000000-0000-0000-0000-000000000002'),
  1::bigint, 'the count restarted at 1');
select is(
  (select max((payload ->> 'amount_cents')::int) from public.notification_outbox),
  2000, 'the amount is the current balance (20,00)');

-- edits count as activity -----------------------------------------------------------------------------
select tests.reset();
insert into public.expense_revisions (expense_id, group_id, revision, changed_at, snapshot) values
  ('00000000-0000-0000-0003-000000000001', '00000000-0000-0000-0001-000000000001', 1,
   '2026-03-20T00:00:00Z', '{}');
select is(public.enqueue_payment_reminders('2026-03-24T10:00:00Z'), 0, 'an edit 4 days ago: too recent');
select is(public.enqueue_payment_reminders('2026-04-03T10:00:00Z'), 1, 'an edit 14 days ago: due');

-- Ben now owes 20,00 (two expenses); balance, minimum, opt-in, token, deletes ------------------------------------------------------------
select tests.reset();
insert into public.settlements (id, group_id, updated_at, from_member, to_member, amount_cents, currency,
                                date, method, created_at) values
  ('00000000-0000-0000-0005-000000000001', '00000000-0000-0000-0001-000000000001', 'h3',
   '00000000-0000-0000-0002-000000000002', '00000000-0000-0000-0002-000000000001', 2000, 'EUR',
   '2026-03-01', 'cash', '2026-03-01T00:00:00Z');
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 0,
  'Ben paid back everything: nothing is owed');
update public.settlements set amount_cents = 1901 where id = '00000000-0000-0000-0005-000000000001';
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 0,
  'owes 0,99: below the minimum');
update public.settlements set amount_cents = 1900 where id = '00000000-0000-0000-0005-000000000001';
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 1, 'owes exactly 1,00: reminded');
update public.settlements set deleted_at = now() where id = '00000000-0000-0000-0005-000000000001';

select tests.reset();
update public.notification_prefs set payment_reminder_days = null;
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 0, 'not opted in: no reminder');

select tests.reset();
delete from public.device_tokens where user_id = '00000000-0000-0000-0000-000000000002';
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 0,
  'no device token: not sent and not counted');
select is((select reminders_sent from public.notification_prefs
           where user_id = '00000000-0000-0000-0000-000000000002'), 0::bigint, 'nothing counted');
insert into public.device_tokens (user_id, token, platform) values
  ('00000000-0000-0000-0000-000000000002', 'tok-bob', 'ios');

select tests.reset();
update public.expenses set deleted_at = now();
select is(public.enqueue_payment_reminders('2026-06-01T10:00:00Z'), 0, 'deleted expenses owe nothing');
update public.expenses set deleted_at = null;

-- constraints, access, cron -------------------------------------------------------------------------------
select throws_ok(
  $q$update public.notification_prefs set payment_reminder_days = 10$q$, '23514', null,
  'only 7, 14 or 30 days are allowed');
set local role authenticated;
select throws_ok($q$select public.enqueue_payment_reminders()$q$, '42501', null,
  'clients cannot run the job');
reset role;
select is((select count(*) from cron.job where jobname = 'payment-reminders'), 1::bigint,
  'the daily cron job exists');

select * from finish();
rollback;
