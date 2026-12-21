# Stockroom engineering guide · v0.1

## Follow one sale through the system

The root pub workspace resolves one lockfile for three packages. The server
owns the protocol YAML, business endpoints and persistence. Serverpod generates
the serialization layer, client and integration test dispatch. Flutter depends
on the generated client. It does not issue SQL or construct REST requests.

The composition root creates the authenticated client and injects repositories.
An auth ViewModel restores a session, fetches the current membership and
controls access to a role-specific shell. Changing identity replaces the
Navigator and disposes route state. ViewModels use ChangeNotifier and widgets
subscribe with ListenableBuilder. Short-lived state belongs to the widget.
A revision counter or disposed guard prevents old responses from overwriting
the active view. See the report feature for a small example.

A staff member picks a product in Sales. The cart retains integer quantities
and quoted prices. Confirmation freezes the intent and persists a request
UUID before submission. SalesRepository delegates to the generated client.
The sale endpoint requires authentication. The service resolves active
membership and uses that workspace and actor for the entire transaction.
It validates and merges duplicate products, rejects contradictory quotes,
sorts product IDs, locks rows, rechecks prices and availability and computes
totals in paise. Stock updates, immutable receipt, lines and movements commit
together. Receipt IDs cause dependent views to refresh. A later catalog edit
does not change the receipt.

## Ten source files in reading order

| Order | File | Question to answer |
|---|---|---|
| 1 | [main.dart](../stockroom_flutter/lib/main.dart) | Who creates dependencies and destroys session state? |
| 2 | [auth_repository.dart](../stockroom_flutter/lib/features/session/auth_repository.dart) | How are restore, sign-in and sign-out delegated? |
| 3 | [cart_view_model.dart](../stockroom_flutter/lib/features/sales/cart_view_model.dart) | When does an editable draft become a pending request? |
| 4 | [sales_repository.dart](../stockroom_flutter/lib/features/sales/sales_repository.dart) | Which errors leave the outcome unknown? |
| 5 | [server.dart](../stockroom_server/lib/server.dart) | Where are token management and dev hooks initialized? |
| 6 | [authorization.dart](../stockroom_server/lib/src/session/authorization.dart) | Which membership supplies workspace and role? |
| 7 | [product_service.dart](../stockroom_server/lib/src/catalog/product_service.dart) | Where are cost fields filtered and price edits validated? |
| 8 | [stock_service.dart](../stockroom_server/lib/src/stock/stock_service.dart) | How do a balance and an audit row stay together? |
| 9 | [sale_service.dart](../stockroom_server/lib/src/sales/sale_service.dart) | What happens on duplicate UUIDs and disjoint lock sets? |
| 10 | [report_service.dart](../stockroom_server/lib/src/reports/report_service.dart) | Why use one snapshot for totals and the page? |

Then compare [dashboard](DASHBOARD.md), [inventory](INVENTORY.md),
[sales](SALES.md) and [report export](REPORTS.md) with the generated API.

## Trust boundaries

A browser can change requests and replay identifiers. Hidden controls are
only presentation. The authoritative identity comes from the authenticated
session, then the server requires exactly one active membership. Manager-only
services reject staff. Lookups include workspace even for primary keys.
Role-specific DTO projections keep costs, valuation and aggregate revenue
out of staff responses. Staff may read permitted individual receipts.

The web client holds short-lived JWT access in memory. The refresh cookie
is HttpOnly. The client persists sanitized session metadata. XSS can still
perform actions as the signed-in user. Use strict origin checks, HTTPS,
private serving and no untrusted scripts. Browser sessionStorage contains
pending business payloads, including reasons. Never put secrets there.
The proxy, database role, deployment credentials and backups form distinct
operator boundaries. A backup can disclose users and auth data even when
the app itself filters every read correctly.

## Transactions, retries and database protections

A timeout can mean the server committed and the response was lost. A fresh
UUID on retry would permit a duplicate. The server compares a canonical
fingerprint of actor and intent under a workspace-scoped unique key.
An exact retry returns the original result. A changed request conflicts.
A second lookup after waiting for a row lock catches a concurrent commit.
A unique violation on disjoint rows requires a new transaction before the
winning record can be read. Stable lock ordering reduces deadlock risk.

Read the [race helper](../stockroom_server/test/integration/transaction_race.dart),
[stock tests](../stockroom_server/test/integration/stock_endpoint_test.dart),
[sale tests](../stockroom_server/test/integration/sale_endpoint_test.dart) and
[restart test](../stockroom_server/test/integration/stock_restart_test.dart).
Independent transactions overlap on purpose. Tests challenge last-unit
sales, duplicate keys and rollback after injected write failures. The
browser harness additionally loses two successful HTTP responses and checks
that retries leave only one sale and one receipt movement.

Generated migrations provide the tables, ordinary relations and indexes.
[Catalog SQL](../stockroom_server/sql/001_catalog_constraints.sql) adds the
partial unique active membership rule and domain checks.
[Ledger SQL](../stockroom_server/sql/002_stock_constraints.sql) protects
balance arithmetic, sources, workspace ownership and append-only movements.
[Sales SQL](../stockroom_server/sql/003_sale_constraints.sql) links receipts,
lines and movements, enforces amounts and checks completeness at commit.
Deferring the check lets the service insert a header before its lines.
Schema repair that removes these objects weakens the application.

## Operations and a Rust port

Development runs an embedded database and one-shot synthetic provisioning.
Private hosting requires a supervised compiled server, independent PostgreSQL
storage, HTTPS, a single exact origin, independent keys, a separate identity
bootstrap and tested recovery. Build immutable releases, block traffic, dump
the database, apply generated migrations and all three SQL files, verify the
schema and run acceptance checks. A restore drill targets a new database and
compares schema, ledger and receipt data before switching traffic. See the
[self-hosting runbook](SELF_HOSTING.md) for commands and outstanding gates.

For a Rust backend, move the session boundary into an authenticated Axum
extractor and resolve membership with SQLx inside each mutation transaction.
Use explicit serde request/response types, a Money(i64) newtype and checked
multiplication and addition. Preserve web-safe IDs and exact decimal strings
for wide PostgreSQL aggregates. Use bind parameters, ordered FOR UPDATE,
SQLSTATE 23505 handling for named constraints and the same repeatable-read
report boundaries. chrono-tz and a CSV writer can replace the corresponding
Dart utilities. Keep the fingerprint format and UUID semantics compatible
during a migration. Run the same PostgreSQL race and failure fixtures.
A replacement HTTP transport needs a new Flutter repository adapter or
a compatible RPC implementation. The generated Serverpod client requires
its protocol, and the existing ViewModels can stay behind the repository
boundary.

## Presenting the release

Show a client how one receipt explains a stock change and contributes to the
weekly report. The [fixture and review](PUBLICATION.md) explain how the
ledger reconciles and why deleted secrets persist in earlier commits.
Distinguish repeatable CI checks from local browser and database rehearsals.
Disclose fictional data, INR and IST, same-tab recovery, limited export size,
and the absence of deployment, physical-device and load validation.
