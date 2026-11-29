# Next steps: task list (status 2026-11-29)

Source of truth for scope stays `docs/IMPLEMENTATION_PLAN.md`. This file is the working queue: what is done, what is next, what waits on a human. Update it in every PR that finishes an item. Human-only items: `docs/BLOCKERS.md`.

## Status snapshot

| Phase | State |
|---|---|
| P0-P4, P3r | done |
| PW, P6c | done; route field (PW-T12, #207) enabled via `ROUTE_WEB` (#301), fuel price scope clarified (#302); prod needs `ORS_API_KEY` (BLOCKERS 16) |
| P6 sync | done (T01-T16); prod backend bootstrapped, app prod config set (#271) |
| P7 | T01-T09 done (tip jar behind remote flag, off by default, #282); T10 feedback form code merged (#281, #283), live use needs credential/bucket/privacy text (BLOCKERS 20-22); store listing draft (#260) |
| P8 | T01-T04, T06-T08 done (#233, #242, #243); T03 store halves wait on secrets |
| PU | T02-T13, T15, T16 done (T13 photo picker #292); T14, T17 later; decisions in BLOCKERS 12 |
| P6b | T02-T10 done (T05 #253, T10 #268 merged); T01 needs Firebase keys; live test needs secrets (BLOCKERS 6) |
| P9 | T03 done (domain #266, app #295); T04/T05 reminders + digest unblocked; T06 skipped (ADR first) |
| P9r | T03 parser done (#291); T04-T06 next; T01/T02 need owner |

## Open PRs
None. (#300 release 0.6.0 merged; release-please opens the next one.)

## Remaining agent-doable
| Item | Note |
|---|---|
| P9r-T04, T05, T06 | synthetic fixtures only; T01/T02 need owner |
| P9-T04, T05 | reminders + digest, unblocked by P6b |
| P9-T06 read-only web share link | ADR first; skipped |
| PU-T14, T17 | later |
| #303, #277 | mutation survivors (parse_receipt, split_error) |
| #286-#290 | feedback/settings/support polish |
| #293 | wire camera/gallery picker follow-up |
| #297 | more avatar emojis; owner picks the set |
| #299 | build with Xcode 27 / iOS 27 SDK before April 2027 |

Everything else waits on a human: `docs/BLOCKERS.md`.

## Verification rule
Every UI-visible item is also checked on the iOS simulator through DebugDrive (`flutter run -d <sim> --flavor dev --vmservice-out-file=.drive/uri`, `tool/drive.sh`), respecting the tap budgets in `docs/ux-budgets.md`. Findings that are not fixed in the same PR become issues.
