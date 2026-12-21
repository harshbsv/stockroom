# Stockroom · portfolio case study

**Independent portfolio project · fictional retail workspace · proposed v0.1.0**

## Business problem

A small retailer needs a reliable way to answer practical daily questions: what is in the catalog, what stock arrived or changed, what was sold, and how much revenue and inventory value were recorded. Separate spreadsheets and a basic checkout can drift when a request is repeated or two sales compete for the last unit.

## Objectives

Build a compact, responsive retail workflow that connects product management, inventory movements, checkout, receipts, and reporting. Keep business rules on the server, make stock changes auditable, and use a reproducible local setup with only fictional data.

## Architecture and technology

Stockroom uses Flutter Web for the interface, Serverpod 4.2.0 for authenticated typed endpoints and generated Dart client bindings, and PostgreSQL for persisted state. Feature-first Flutter MVVM uses `ChangeNotifier` view models, `ListenableBuilder` views, repositories, and constructor injection. Read the [architecture guide](ARCHITECTURE.md) for implementation diagrams.

The client owns presentation state and form interaction. Repositories call generated endpoints. Each business endpoint resolves the authenticated user's active membership and role. Services validate commands and perform scoped database operations. PostgreSQL constraints and supplemental SQL provide additional protection around balances, workspace scope, and sale completeness.

## Implemented features

- Workspace sign-in and role-aware manager/staff projections.
- Product create, edit, archive, search, category filtering, low-stock filtering, and pagination.
- Stock receipt, adjustment, and movement history.
- Server-priced checkout, sale history, and receipt details.
- Manager dashboard with current-day KPIs, revenue history, low-stock alerts, recent sales, and inventory valuation.
- Date-filtered sales reporting and CSV export.
- Responsive layouts checked at 360, 768, 1280, and 1440 CSS pixels in headless Chrome.

## Authentication and authorization

Business calls require an authenticated session. The server resolves exactly one active workspace membership and obtains the workspace ID and role from that record. Manager-only operations are checked server-side. Product and sale lookups are workspace-scoped, and DTO projections omit costs and aggregate finances from staff responses. Hiding a control in Flutter is not treated as authorization.

## Transactional inventory consistency

Sale creation runs as one PostgreSQL transaction. The service normalizes duplicate product lines, locks products in stable ID order, validates authoritative price and available stock, inserts the sale and historical line snapshots, decrements balances, and inserts matching stock movements. Any failed check rolls back the whole operation. The supplemental sale SQL checks sale/line/movement relationships at commit; ledger SQL protects movement consistency and append-only history.

## Concurrency and idempotency

Each operation has a workspace-scoped request UUID and canonical intent fingerprint. An exact retry returns the committed result; changed intent with the same ID conflicts. Row locks serialize overlapping stock changes and stable ordering reduces deadlocks. A unique constraint arbitrates duplicate IDs even when requests lock disjoint products; after a unique violation, the losing transaction rolls back and reads the winner in a new transaction. The browser harness deliberately drops successful receipt and sale responses, then verifies one committed operation after an unchanged retry.

Web keeps a pending request in same-tab `sessionStorage`; native recovery is process-local. Clearing storage, closing the tab, using another tab/device, or terminating a native process can lose pending intent.

## Responsive design

The app adapts its navigation and content from a 360-pixel mobile viewport through desktop widths. QA screenshots cover manager and staff dashboards, catalog, inventory, checkout, and reports. The current evidence is browser-based; physical-device and screen-reader verification was not performed.

## Verification

The M4.1 local report records 59 Serverpod tests and 77 Flutter tests passing, plus clean Dart/Flutter analysis and format checks, a release Flutter Web build, a compiled AOT server run, Chrome role and lost-response recovery flows, and a PostgreSQL 16.13 backup/restore rehearsal. The run used an isolated disposable fixture and synthetic data. The evidence is not a security audit or production certification. See [release readiness](RELEASE_READINESS.md) and [test plan](TEST_PLAN.md).

## Deployment readiness

The local release artifact and a staging-shaped external database rehearsal were verified. Public deployment did not occur. Before hosting, an operator must complete private network/proxy isolation, exact HTTPS origin and cookie delivery checks, auth route filtering and rate limits, secrets/bootstrap handling, log redaction, and a full-host backup/restore rehearsal. The Docker image is unverified. The [self-hosting runbook](SELF_HOSTING.md) tracks these gates.

## Known limitations

The demo assumes the `Asia/Kolkata` business time zone. Same-tab web recovery is not cross-tab or cross-device. Sales history uses offset pagination. There is no read-only operation-status endpoint. Physical devices, screen readers, production-scale inventory valuation, real TLS cookie delivery, and the Docker image were not verified. Font requests failed in headless QA. Serverpod's schema comparison reports the known supplemental SQL objects as differences even though the rehearsal confirmed them in PostgreSQL. Full details are in [LIMITATIONS.md](LIMITATIONS.md).

## Reusable portfolio summary

> Built a responsive retail inventory and checkout application with Flutter, Serverpod, and PostgreSQL. The project combines role-scoped APIs, an append-only stock ledger, atomic server-priced sales, retry-safe request IDs, dashboard analytics, and CSV reporting. I verified the release Web app against an isolated PostgreSQL fixture with automated endpoint/UI tests and browser-driven lost-response recovery. It is an independent portfolio project using fictional data; public hosting was not part of the verified release.

[Candidate verification and owner checklist](PUBLICATION.md)
