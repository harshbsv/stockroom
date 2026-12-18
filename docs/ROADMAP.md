# Roadmap — target v0.1.0 by January 7, 2027

Planning date: December 18, 2026. Budget: 25–35 focused hours for implementation plus any extra debugging or deployment review. The user's 20–25 hours/week also cover client acquisition; keep scope flexible through the holiday season. Dates are targets, not commitments. Do not add features at the expense of integrity/tests.

| Milestone | Target | Effort | Acceptance |
| --- | --- | --- | --- |
| M0 Foundation | Dec 18–24 | 2–3 h | official scaffold works, versions recorded, repo layout reviewed |
| M1 Auth + catalog | Dec 25–28 | 6–8 h | sign in/out, role/membership checks, product list/create/edit/archive, synthetic seed |
| M2 Stock + sales | Dec 29–Jan 2 | 8–11 h | receive/adjust movements, atomic sale, idempotency/concurrency tests |
| M3 Dashboard + reports + adaptive UI | Jan 3–5 | 5–7 h | actual KPIs, filtered sales/CSV, tested responsive manager/staff views |
| M4 Verification + portfolio release | Jan 6–7 | 4–6 h | checks, fresh setup, screenshots/video, documented known limitations |

## Work items

### M0 — scaffold
- [ ] Verify local SDK/CLI versions and official project generation.
- [ ] Run generated example end-to-end.
- [ ] Overlay docs; inspect generated project and AGENTS instructions.
- [ ] Commit verified starting state; no credentials in history.
- [ ] Set up CI baseline after confirming commands.

### M1 — identity + catalog
- [ ] Define workspace/membership and product models + generated migration.
- [ ] Configure official auth; implement session context and role-scoped endpoints.
- [ ] Build minimal app shell and sign-in guard.
- [ ] Implement product service, DTO, repository, ViewModel and views.
- [ ] Test auth and product validation/role/workspace isolation.
- [ ] Add repeat-safe dev seed/provisioning procedure.

### M2 — transactional operations
- [ ] Define Sale, SaleLine, StockMovement and indexes.
- [ ] Build receive / adjustment with request IDs, audit and lock.
- [ ] Build sale transaction with authoritative price, stable lock order and all-or-nothing writes.
- [ ] Implement stock and sale UI; reconcile ambiguous errors.
- [ ] Test oversell, duplicate requests, concurrency, stale prices, role/tenant scope.
- [ ] Verify persistence after restart.

### M3 — dashboard/report and responsive
- [ ] Query accurate KPIs and recent data scoped by roles.
- [ ] Sales history, receipt details, report filter and CSV export.
- [ ] Accessibility and responsive checks at 360/768/1280/1440.
- [ ] Polish errors, loading/empty states and responsive navigation.

### M4 — deliver
- [ ] Fresh clone quickstart, migration/seed, generated files, analyzer/unit/widget/integration tests.
- [ ] Actual Flutter web build and deployment instructions; private demo optional.
- [ ] Update README with truthful implemented features, architecture, current versions and known limitations.
- [ ] Capture real screenshots and 45–90s demo using synthetic data. No client information.
- [ ] Prepare GitHub release v0.1.0, LinkedIn post/Featured and Upwork case study only after verification and owner's publication approval.

## Scope fallback

If behind, defer chart, animations, dark theme, category management and private deployment. Keep core product→receive→sale→stock invariant and server-side authorization. Reports can use simple CSV and table, without chart. If a security/integrity gate fails, delay release instead of claiming feature complete.
