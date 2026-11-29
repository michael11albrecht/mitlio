-- Weekly digest (P9-T05): enqueue_weekly_digests follows the table of docs/domain-rules.md
-- "Weekly digest" (the Dart summarizeWeek is the twin). Group A "Italy trip" (EUR): Ben (bob) opted in.
-- Fixed "now" = 2026-01-11 17:00 UTC, so the dates are exact.
begin;
create extension if not exists pgtap with schema extensions;
select plan(19);

reset role;
insert into auth.users (id, aud, role, email) values
  ('00000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated', 'alice@example.test'),
  ('00000000-0000-0000-0000-000000000002', 'authenticated', 'authenticated', 'bob@example.test');
insert into public.groups (id, name, currency, created_by, updated_at) values
  ('00000000-0000-0000-0001-000000000001', 'Italy trip', 'EUR', '00000000-0000-0000-0000-000000000001', 'h1');
insert into public.members (id, group_id, updated_at, name, position) values
  ('00000000-0000-0000-0002-000000000001', '00000000-0000-0000-0001-000000000001', 'h1', 'Anna', 0),
  ('00000000-0000-0000-0002-000000000002', '00000000-0000-0000-0001-000000000001', 'h1', 'Ben', 1);
insert into public.group_memberships (group_id, user_id, member_id) values
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0002-000000000001'),
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0002-000000000002');
insert into public.device_tokens (user_id, token, platform) values
  ('00000000-0000-0000-0000-000000000001', 'tok-alice', 'android'),
  ('00000000-0000-0000-0000-000000000002', 'tok-bob', 'ios');
insert into public.notification_prefs (user_id, group_id) values
  ('00000000-0000-0000-0000-000000000001', '00000000-0000-0000-0001-000000000001'),
  ('00000000-0000-0000-0000-000000000002', '00000000-0000-0000-0001-000000000001');

create schema tests;
create function tests.x(n int, at timestamptz, cents bigint, typ text default 'regular',
                        deleted timestamptz default null) returns void
language sql as $$
  insert into public.expenses (id, group_id, updated_at, title, amount_cents, currency, fx_rate_ppm,
                               group_amount_cents, date, type, split_mode, created_at, deleted_at)
  values (('00000000-0000-0000-0003-' || lpad(n::text, 12, '0'))::uuid,
          '00000000-0000-0000-0001-000000000001', 'h' || n, 'E' || n, cents, 'EUR', 1000000, cents,
          '2026-01-01', typ, 'equal', at, deleted);
$$;

-- not opted in -> nothing, even with expenses ------------------------------------------------------------
select tests.x(1, '2026-01-05T10:00:00Z', 4200);
select tests.x(2, '2026-01-10T09:00:00Z', 1234);
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 0, 'off by default: nothing queued');
select is((select weekly_digest from public.notification_prefs
           where user_id = '00000000-0000-0000-0000-000000000002'), false, 'the default is false');

update public.notification_prefs set weekly_digest = true
  where user_id = '00000000-0000-0000-0000-000000000002';
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 1, 'opted in: one digest');
select is((select event from public.notification_outbox), 'weekly_digest', 'event is weekly_digest');
select is((select actor_user_id from public.notification_outbox), null, 'no actor');
select is((select payload from public.notification_outbox),
  '{"target_user_id":"00000000-0000-0000-0000-000000000002","count":2,"amount_cents":5434,
    "currency":"EUR","group_name":"Italy trip"}'::jsonb,
  'payload: recipient, count, total, currency and the group name only');
select is(public.enqueue_weekly_digests('2026-01-11T18:00:00Z'), 1, 'the same day again: counted by the job');
select is((select count(*) from public.notification_outbox), 1::bigint,
  'but the dedupe key keeps one row per account, group and day');

-- window ------------------------------------------------------------------------------------------------
delete from public.notification_outbox;
select tests.x(3, '2026-01-04T16:59:59Z', 999);
select is(public.enqueue_weekly_digests('2026-01-18T17:00:00Z'), 0,
  'a week later with only older expenses: no empty digest');
select is((select count(*) from public.notification_outbox), 0::bigint, 'nothing queued');
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 1, 'an expense before the window is left out');
select is((select (payload ->> 'count')::int from public.notification_outbox), 2, 'still two in the window');

delete from public.notification_outbox;
delete from public.expenses where title in ('E1', 'E2', 'E3');
select tests.x(4, '2026-01-04T17:00:00Z', 500);
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 0, 'window start is exclusive');
select tests.x(5, '2026-01-11T17:00:00Z', 500);
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 1, 'window end is inclusive');
delete from public.notification_outbox;
delete from public.expenses;
select tests.x(6, '2026-01-11T17:00:01Z', 500);
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 0, 'future expenses are left out');

-- settlement-type, deleted, token ----------------------------------------------------------------------------
delete from public.expenses;
select tests.x(7, '2026-01-10T00:00:00Z', 500, 'settlement');
select tests.x(8, '2026-01-10T00:00:00Z', 500, 'regular', '2026-01-10T01:00:00Z');
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 0, 'settlements and deleted expenses do not count');
select tests.x(9, '2026-01-10T00:00:00Z', 700);
delete from public.device_tokens where user_id = '00000000-0000-0000-0000-000000000002';
select is(public.enqueue_weekly_digests('2026-01-11T17:00:00Z'), 0, 'no device token: nothing');

-- access, cron -------------------------------------------------------------------------------------------------
set local role authenticated;
select throws_ok($q$select public.enqueue_weekly_digests()$q$, '42501', null, 'clients cannot run the job');
reset role;
select is((select count(*) from cron.job where jobname = 'weekly-digest' and schedule = '0 17 * * 0'), 1::bigint,
  'the Sunday 17:00 UTC cron job exists');

select * from finish();
rollback;
