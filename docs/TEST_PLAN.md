# Testing and acceptance

See [M4.1 results](RELEASE_READINESS.md) for executed checks. Tests use isolated synthetic data only. Use generated Serverpod test tools for endpoint integration and Flutter's test framework for view models/widgets.

## Server tests

| ID | Scenario | Expected |
| --- | --- | --- |
| S01 | Unauthenticated business call | denied |
| S02 | Inactive or absent membership | denied |
| S03 | Staff calls product editing, stock or export | denied; no writes |
| S04 | Workspace A reads/mutates workspace B ID | notFound/denied; no data or changes |
| S05 | SKU normalized, duplicate in workspace | conflict; same normalized SKU in another workspace isolated |
| S06 | Invalid money/quantity/name/SKU | validation error |
| S07 | Receive 5 units | onHand=5; movement before=0 after=5 |
| S08 | Negative adjustment exceeding stock | rejected; no movement |
| S09 | Archive nonzero stock; sell archived item | rejected |
| S10 | Multi-item sale | correct totals, snapshots, decrements, movements |
| S11 | One cart item insufficient | whole sale rolls back; no orphan movements |
| S12 | Stale expected price | conflict; no sale/decrement |
| S13 | Concurrent distinct sale IDs for last unit | exactly one commit; remaining zero |
| S14 | Repeated matching request ID | one committed sale, same result |
| S15 | Concurrent matching request IDs | one committed sale, no double decrement |
| S16 | Same request ID, different cart | conflict; no second sale |
| S17 | Receive/adjust matching retry | one movement; quantity adjusted once |
| S18 | Product pricing edit races stock transaction | no quantity overwrite; either stale or consistent snapshot |
| S19 | Report across local midnight | correct UTC boundaries, totals and count |
| S20 | Staff response fields | no hidden cost or inventory value |
| S21 | Pagination invalid/oversized | bounded or rejected consistently |
| S22 | Restart on same data | committed stock/sale persists; seed is repeat-safe |
| S23 | CSV export | correct escaping, date range and no formula injection |

A genuine concurrency test requires independent sessions/transactions and a synchronized start; do not rely on rollback-per-test isolation sharing one transaction. Use a disposable integration DB and appropriate Serverpod test transaction settings after consulting docs. Assert counts plus stock ledger invariants. Do not test against production.

## Flutter tests

- Product view model transitions loading/success/empty/error; repository fake overrides with constructor injection.
- Stale query or disposed view model cannot update state.
- Session startup restores sign-in or navigates safely; sign-out clears identity-scoped state.
- Form validation, search/filter and responsive UI at 360/768/1280px.
- Staff navigation/field rendering differs from manager, without substituting for backend permission tests.
- Cart quantities and totals; reject duplicate clicks, preserve request ID on ambiguous error, re-confirm stale price.
- Report export error/retry; no numeric corruption or file leaks.
- Regression: after sale, products and dashboard refresh from server.
- Accessibility test with text scaling, keyboard traversal and semantics.

## Verification gates

M0: fresh scaffold, versions recorded, example endpoint works end-to-end, baseline analyzer/tests pass (or explicitly report failures).
M1: auth + permissions + product CRUD + one seeded catalog.
M2: stock and sales integrity, concurrency/idempotency tests.
M3: dashboard/report export and adaptive UI.
M4: fresh clone setup, migrations, all required tests, actual web build, clean git status and sanitized screenshots.

CI: pinned compatible Flutter, Dart and Serverpod CLI; format/analyze server and Flutter, generate/check generated diffs, unit + widget tests and server integration with isolated DB. Build web artifact after functional tests. Exact workflow must be implemented after verifying scaffold/tool versions; do not publish a passing badge before a real successful run.
