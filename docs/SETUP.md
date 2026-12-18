# Setup and deployment

## M0 local baseline · 18 December 2026

The root pub workspace and pubspec.lock cover stockroom_server (API, config,
migrations and integration tests), stockroom_client (generated RPC bindings)
and stockroom_flutter (demo). Keep this scaffold. Do not run create over it.

Verified on Linux with Flutter 3.50.3 stable, Dart 3.14.3, Git 2.56.1,
Serverpod CLI 4.2.0 (dart install), Serverpod and direct Serverpod auth,
client, Flutter, storage and test packages 4.2.0. Both doctors passed.
The existing workflow tests.yml pins CLI 4.2.0 and Flutter 3.44.4.
That older Flutter combination and remote CI remain unverified.

### Run locally

From the root, restore dependencies on a fresh checkout with
`flutter pub get --enforce-lockfile`. The verified workspace already had
dependencies and a local stockroom_server/config/passwords.yaml. Keep that
file private. A fresh checkout needs separately provisioned local secrets.
No fresh clone or credential generation was tested.

    cd stockroom_server
    serverpod runner start
    serverpod runner status
    serverpod start

The runner was already active during verification. The last command attaches
the interactive UI. pubspec.yaml declares an auto-launch Flutter companion.
Use the addresses printed by status. Observed API http://localhost:8080/,
Insights http://localhost:8081/ and server web http://localhost:8082/.
The companion can have its own URL. Flutter lib/client.dart uses getServerUrl()
and supports SERVER_URL. Enter StockroomM0 and press Send in the demo.
Expect Hello StockroomM0.

Server paths below are relative to stockroom_server. config/development.yaml
and config/test.yaml use separate embedded PostgreSQL directories under
.serverpod/development/pgdata and .serverpod/test/pgdata respectively.
Development uses PostgreSQL 16. No Docker startup required.

The 4.2 runner watches endpoint and .spy.yaml changes and regenerates
bindings and test helpers using config/generator.yaml. Offline from the runner,
use `serverpod generate` for explicit generation. For future table changes,
create and review a migration (runner tools create_migration and
apply_migrations, standalone CLI creation via `serverpod create-migration`).
The registry contains 20261218062556660. No schema change or manual
regeneration was needed. lib/src/greetings/greeting.spy.yaml defines a
transport object without a table. The sample RPC does not exercise DB writes.

lib/server.dart already initializes JwtConfigFromPasswords and
ServerpodCloudEmailIdpConfig. Flutter initializes FlutterAuthSessionManager
and starts auth initialization asynchronously. The sign-in wrapper in
lib/main.dart is commented out. M1 needs a private local provisioning path,
session readiness, membership and role enforcement, and catalog work.

### Observed verification

| Command or check | Result |
| --- | --- |
| Root `dart analyze --fatal-infos` | All three packages clean |
| Flutter package `flutter analyze --no-pub` | Clean |
| Root `dart format --output=none --set-exit-if-changed .` | 25 files, 0 changes |
| Server package `dart test -r expanded` | 1 passed using generated withServerpod helpers, Hello Bob |
| Flutter package `flutter test --no-pub` | No tests found, empty widget_test.dart |
| Flutter package `flutter build web --no-pub` | Passed including Wasm dry run |
| Live generated Dart client | client.greeting.hello('StockroomM0') returned Hello StockroomM0 with author Serverpod |
| Flutter Driver | Send produced a successful server operation. Reading the rendered result timed out |

The client has no separate test suite. The live check used a temporary Dart
script with the workspace package configuration. No native builds were run.

## Git

Use fresh original repo, initially private while in progress unless owner explicitly chooses public. Confirm generated project has a Git repository (some templates initialize one). Do not nest repositories. Review git status and .gitignore; ensure config/passwords.yaml, local data, build outputs, test artifacts and all real credentials are ignored. Do not remove generated ignores. Stage only reviewed files. Commit milestone by milestone; push only with owner approval, and choose license before public release.

No repository was created by this planning kit; the owner creates stockroom in GitHub and connects the fresh generated project when ready.

## Local configuration and seed

Keep secret values outside Git. Document local setup and example environment/config without real values. Local auth must use the official module; review which provider provides a working development sign-in path. Use test/debug-only local verification/provisioning. Never expose a hard-coded sign-in bypass publicly. If SMTP is needed, use local development mail testing or a documented manually provisioned flow; do not purchase a service.

## Deployment to a Linux host (later milestone)

Before deployment, confirm host networking, available RAM/disk, Docker/Compose availability, and whether PostgreSQL 16+ is already running. Use private network or SSH tunnel to access the dev service. Do not mix production/test and development databases. Use dedicated DB user, database and persistent volume. Match installed Serverpod configuration format for external PostgreSQL; disable embedded dataPath when connecting to a managed instance if the current configuration docs call for it. Bind database privately, no direct internet port exposure. Back up and test restore before relying on persistent storage.

Initial demo: private LAN or VPN, authenticated, TLS when appropriate. Public-facing demo requires user approval, production configuration, secret storage, verified auth (cookie and CORS on web), rate limits, resource limits, correctly routed HTTPS, backup and safe demo data. Keep DB and management endpoints private. Ensure test keys, verification logs, origin mistakes or default credentials cannot leak. Electricity/domain/hosting costs are outside project scope; local dev has no paid services dependency.

## Primary references (check current version)

- Serverpod installation: https://docs.serverpod.dev/installation
- Official first endpoint guide: https://docs.serverpod.dev/get-started/creating-endpoints
- CLI stable versions: https://pub.dev/packages/serverpod_cli/versions
- Endpoint contracts: https://docs.serverpod.dev/concepts/working-with-endpoints/
- Authentication: https://docs.serverpod.dev/concepts/authentication/setup
- Row locking: https://docs.serverpod.dev/concepts/data-and-the-database/database/row-locking
- Integration testing: https://docs.serverpod.dev/concepts/testing/get-started
- Flutter architecture: https://docs.flutter.dev/app-architecture/recommendations
- Flutter UI layer case study: https://docs.flutter.dev/app-architecture/case-study/ui-layer

## M1.1 catalog schema

The server-only models in `stockroom_server/lib/src/models` generate migration
`20261218065148061-catalog_foundation`. Membership references the existing
Serverpod AuthUser UUID. Keep the catalog tables internal and introduce
role-specific DTOs when endpoints are added.

**Fresh databases and upgrades both require one additional step.** After
the runner applies the generated migrations, apply the checks and partial
unique index in `sql/001_catalog_constraints.sql`. Serverpod 4.2 does not
generate these from the model definitions. The extension is atomic and
repeatable. A normal runner start alone does not install it on a new database.

For this checkout's embedded development configuration, with the runner
active, run from the project root using psql. The socket is local to the
development cluster. Do not substitute an external database URL.

    cd stockroom_server
    psql -X -w -h "$PWD/.serverpod/development/run" -p 5432 -U postgres -d stockroom -v ON_ERROR_STOP=1 -f sql/001_catalog_constraints.sql
    dart test -r expanded

The catalog integration tests install the same extension in an ephemeral
test database and commit synthetic fixtures there. Review any future repair
migration for removal of the custom index or checks. Future product writes
must uppercase SKUs before saving, set updatedAt on changes and keep stock
changes within the audited service. The database rejects noncanonical SKUs.

## M1.2 local sign-in

Run from the server package after the M1.1 database steps. Use the existing
runner with `serverpod start`. The Flutter web companion uses
http://localhost:8181 and the API uses http://localhost:8080. If running
Flutter separately, use `flutter run -d chrome --web-port=8181` from
stockroom_flutter with the companion closed. Use localhost consistently.
The second allowed origin is the Serverpod web server on port 8082.

### Private demo accounts

The current checkout was provisioned with random credentials in
`stockroom_server/.dart_tool/demo.json` (owner read/write only). Open it
privately and keep a copy in a password manager before cleaning build caches.
The manager and staff keys correspond to manager@stockroom.example and
staff@stockroom.example in Cedar & Finch Supply. Never commit or share this
file. The server reads only the explicit one-shot request described below.

For a fresh local database, run this once from stockroom_server. The example
generates distinct random passwords locally. To use your own, prepare the
same private JSON with manager and staff keys and distinct passwords of
at least 16 characters, then copy it as shown below.

    mkdir -p .dart_tool
    python3 - <<'PY'
    import json, os, secrets
    os.umask(0o077)
    with open('.dart_tool/demo.json', 'x') as f:
        json.dump({role: secrets.token_urlsafe(24) for role in ('manager', 'staff')}, f)
    PY
    cp -n .dart_tool/demo.json .dart_tool/provision.json

Start the server or perform a server hot restart. The server consumes
provision.json after a successful transaction. It checks development mode,
the database name and the embedded cluster's data directory. Repeating the
copy and restart preserves matching accounts and passwords. An existing
registration without the expected active membership, a role mismatch or
ambiguous workspace fails provisioning. Resolve conflicts privately.
A failed request remains on disk for correction. Do not leave a pending
request in place. No registration flow assigns membership.

### Session and authorization checks

Run `dart test` in stockroom_server and `flutter test` in stockroom_flutter.
In a clean browser profile, try an incorrect password, then sign in with
each account. Check the workspace and role, reload the tab, restart the
server and reload again. Sign out and reload to verify sign-in is required.
Do not copy cookies, login responses or verification codes into logs.

The Flutter app enables Serverpod cookie auth on web. Only localhost
development uses insecure HTTP. Staging and production are unconfigured
templates. Before any hosted use configure authCookie with secure true,
exact owned HTTPS allowedOrigins, and a compatible same-site API, preferably
same-origin. See https://docs.serverpod.dev/concepts/authentication/web-authentication.
The direct serverpod_auth_idp_client dependency uses the existing 4.2.0
package to distinguish credential and throttling exceptions by type.

The role enum is shared with the generated client. Membership and workspace
rows remain server-only. session.me returns the membership ID as the caller's
workspace identity, workspace name, currency, time zone and verified role.
For each future protected operation require login, resolve Authorization
again, require managerOnly where appropriate and include the resolved
workspaceId in database predicates. Use the operation's transaction for
authorization when performing transactional writes.

## M1.4 product catalog

The generated migration `20261218105246619-product_category` adds a nullable
category to the existing product table. On fresh databases, also run the
M1.1 SQL extension as documented above. No new SQL extension is needed.

After provisioning the development workspace, from stockroom_server run
`touch .dart_tool/seed-products` and hot-restart the server (or start the
runner if stopped). The request is consumed after a successful transaction.
The seed requires development mode and the local embedded PostgreSQL data
directory, and targets Cedar & Finch Supply. It inserts missing demo SKUs
across four categories, leaving existing rows and archived SKUs alone.
The SKU is the seed key. Renaming a seeded SKU makes the original eligible
for insertion on a subsequent explicit seed. No stock movements are created.

The Products screen uses ten rows per page. Low stock includes active
products with zero on hand. All seeded products start out of stock.
Managers can add products and use the row menu to edit or archive.
Archived SKUs remain reserved. Staff receive selling prices only.

## M2.1 stock ledger

The runner applies the generated stock_ledger migration. After the M1.1
SQL extension, run this additional step in stockroom_server for both new
and upgraded local databases. It is safe to repeat.

    psql -X -w -h "$PWD/.serverpod/development/run" -p 5432 -U postgres -d stockroom -v ON_ERROR_STOP=1 -f sql/002_stock_constraints.sql

The extension enforces the balance equation, movement sources, same-workspace
foreign keys and the append-only trigger. Serverpod 4.2 can report schema
differences for objects absent from the generated definitions, including
membership_one_active and movement_product_scope, movement_actor_scope and
movement_sale_scope. Verify these in PostgreSQL before considering repairs.
Do not apply a repair that removes the supplemental protections.

    dart test test/integration/stock_endpoint_test.dart test/integration/stock_restart_test.dart -r expanded

The endpoint tests force independent sessions to overlap using PostgreSQL
locks and check committed rows. The restart test starts and shuts down three
test-mode servers against a dedicated embedded cluster under
.serverpod/restart/pgdata. It retains synthetic fixtures between runs, each
in its own workspace. Neither test writes to the development catalog.

### M2.1 limitations carried into M2.2

Keep both supplemental SQL scripts in the setup sequence, including after a
fresh migration. The generated schema alone cannot recreate all protections.
Do not auto-repair the intentional differences listed above. In local restart
tests an invalid test serviceSecret disables Insights. These tests exercise
transactions and persistence without Insights. M2.1 introduced Sale as a
foreign key target. M2.3 expands it in place.

History supports product and date filters, with a maximum paired date range
of 90 days. There is no movement-type parameter, historical product label
snapshot or separate request-status lookup. Use an identical replay to
reconcile an uncertain result. See the [inventory study guide](INVENTORY.md)
for recovery limits and local verification.

## M2.3 transactional sales

From stockroom_server, use the normal migration process above. Migration
`20261218144556982-sales` expands the empty M2.1 sale table with required
columns. An unexpected placeholder row will stop the upgrade. Investigate
its origin before proceeding. Never invent historical values or drop the
table to work around this guard.

Before serving writes, install all three supplemental scripts in order on
both fresh and upgraded installations. The following command targets only
the isolated development socket while the runner is active.

    psql -X -w -h "$PWD/.serverpod/development/run" -p 5432 -U postgres -d stockroom -v ON_ERROR_STOP=1 -f sql/001_catalog_constraints.sql -f sql/002_stock_constraints.sql -f sql/003_sale_constraints.sql

These scripts are repeatable. A fresh Serverpod database loads definition.sql
directly. The upgrade uses migration.sql, whose in-place ALTER preserves
movement_sale_scope. Both paths require the supplemental scripts. Serverpod
can additionally flag sale_actor_scope, line_product_scope, line_sale_scope
and movement_sale_line as schema differences. Inspect pg_constraint, pg_indexes
and pg_trigger before considering any repair. Keep the supplemental objects.

    dart test test/integration/sale_endpoint_test.dart -r expanded
    dart test test/integration/stock_restart_test.dart -r expanded
    STOCKROOM_FRESH_TEST=1 dart test test/integration/stock_restart_test.dart -r expanded

The optional last command creates a separate timestamped embedded cluster
under .serverpod/fresh-*/pgdata and retains it. The normal restart test
reuses .serverpod/restart/pgdata. Both exercise three server lifetimes,
check SQL protections and replay a sale without a second deduction.
See the [sales study guide](SALES.md).

## M2.4 Flutter sales verification

The M2.3 backend and migration remain unchanged. All three supplemental SQL
scripts remain necessary after installation. Serverpod's schema comparison
still flags the partial index and composite foreign keys. Do not automatically
repair them. Local restart tests can warn that Insights is disabled because
of the test service secret. Fresh-install test clusters are retained. Sales
history uses offset pages, so concurrent writes can shift rows between pages.
There is no read-only request-status endpoint. See [Sales](SALES.md) for
safe retry behavior.

Use the existing fictional manager and staff accounts on the isolated
development server. From the workspace root, run the sales tests with
`cd stockroom_flutter && flutter test --no-pub test/sales_test.dart`.
The browser walkthrough below creates persistent transactions. Use a new
fictional SKU if repeating it.

1. As manager create a product, set its selling price to ₹29.95 and receive
   five units in Inventory. Sign out.
2. As staff add the product twice in Sales. Review the two-unit estimate
   and confirm once. For a recovery check, simulate loss of the successful
   response only in the local browser. Reload the same tab, review the
   pending sale and retry unchanged.
3. Check the receipt for two units and ₹59.90. Check Products for three
   remaining units. Try a quantity above three and confirm review is blocked.
4. After a server restart reopen the receipt. As manager check Inventory for
   exactly one sale movement from five to three.

The [Chrome captures](screenshots/m2.4/) use the retained fictional
M24-ALDER product. No development records need to be reset for the automated
tests.

## M3.1 dashboard backend

The dashboard adds only an endpoint and transport models. Run
`dart test test/integration/dashboard_endpoint_test.dart -r expanded` from
stockroom_server. The fixtures use isolated PostgreSQL and all three SQL
extensions. The existing schema verifier differences and test Insights
warning described above remain expected. Do not repair away the supplemental
protections or delete retained test clusters. No dashboard migration or
development seed is required. See the [dashboard guide](DASHBOARD.md).

### M2.4 recovery and verification limits

Submitted sales use a membership-scoped same-tab journal. Reloading the
same tab can restore a pending sale. Drafts and native recovery are in
memory. Clearing storage, closing the tab or moving devices can lose the
request. Tabs do not coordinate. Check history before re-entering a lost
request. M2.4 verification used automated headless Chrome and local tests.
Physical-device interaction and remote CI were not verified. The oversized
browser cart was blocked locally. Server rejection was verified separately
by integration tests.
