# Stockroom · isolated installation and QA

Use this section for M4.1. Older sections below record milestone history.
For private hosting see [Self-hosting](SELF_HOSTING.md). Do not run these fixture steps
on an existing database.

## Clean checkout

Tested on x86-64 Linux with Flutter 3.50.3 stable (493b58a7f9), Dart
3.14.3, Serverpod CLI and packages 4.2.0, embedded PostgreSQL 16.13,
psql 18.7, Node 26.15.0, Chrome stable 159, Python 3, Bash and util-linux.
The manifests allow Dart ^3.12.2 and Flutter ^3.44.4. Older versions were
not tested. Use the tested toolchain with Git, native build tools and the
PostgreSQL client utilities. Run as an ordinary user. Use an executable
local filesystem with a short path for PostgreSQL sockets.

Start in the repository after M4.1 is committed. A clone includes committed
files only. The pre-commit rehearsal used c105a57 plus the reviewed working
diff and new scripts copied into a separate clone.

```bash
set -e
scratch=$(mktemp -d /tmp/stockroom.XXXXXX)
git clone --no-local . "$scratch/app"
cd "$scratch/app"
flutter --version
dart --version
# If missing, dart install serverpod_cli@4.2.0
serverpod version
flutter pub get --enforce-lockfile
python3 scripts/local_setup.py
(cd stockroom_server && serverpod generate)
git status --short
dart analyze --fatal-infos
dart format --output=none --set-exit-if-changed .
(cd stockroom_server && dart build cli --target bin/main.dart --output build/qa)
(cd stockroom_flutter && flutter analyze --no-pub && flutter test --no-pub -r expanded)
(cd stockroom_flutter && flutter build web --release --no-pub --no-web-resources-cdn --dart-define=SERVER_URL=http://localhost:8080/)
```

Expect no tracked or untracked changes after generation. The helper exclusively
creates ignored config/passwords.yaml and .dart_tool/demo.json under the
server package with private permissions. It deliberately fails on existing
files. It creates development and test credentials only. Use --test-only
instead for CI. Never copy these inputs into a release or share their contents.

Network access is needed for cold SDK, pub, embedded PostgreSQL and native
hook caches. The rehearsal used installed SDKs and cached PostgreSQL binaries.
The SQLite native hook also required its pinned binary, whose SHA-256 was
checked against sqlite3 3.9.3. Build while online before isolating. Do not run
Dart tests or builds concurrently with a JIT server in the same checkout.
A concurrent run lost the temporary native Argon2 library. Sequential startup
and the complete AOT bundle both authenticated successfully.

## Start privately and verify the schema

Run inside a disposable VM with external networking disconnected or use the
following Linux namespace. Serverpod can listen on wildcard interfaces even
when publicHost is localhost. This shell has only loopback. No host firewall
change is needed. Exit if namespace setup is unavailable. For cold test
caches, prewarm in a private build environment with outbound access first.

```bash
unshare --user --map-current-user --net --keep-caps bash -c 'ip link set lo up && ip -br link && exec bash --norc'
# Inside the namespace, still at the checkout root
(cd stockroom_server && STOCKROOM_FRESH_TEST=1 dart test -r expanded)
cd stockroom_server
export PGHOST="$PWD/.serverpod/development/run" PGPORT=5432 PGUSER=postgres PGDATABASE=stockroom
umask 077
start_qa() {
  build/qa/bundle/bin/main --mode=development --apply-migrations >.dart_tool/qa.log 2>&1 &
  qa_pid=$!
  for attempt in {1..60}; do
    kill -0 "$qa_pid" || return 1
    if curl -fsS http://localhost:8080/readyz >/dev/null 2>&1; then return 0; fi
    sleep 1
  done
  return 1
}
stop_qa() {
  kill -INT "$qa_pid"
  wait "$qa_pid" || test "$?" = 130
}
start_qa
psql -Xw -v ON_ERROR_STOP=1 -c "select current_database(),current_setting('data_directory'),version from serverpod_migrations where module='stockroom'"
```

Confirm the isolated directory resolves to this checkout's
.serverpod/development/pgdata and version 20261218144556982-sales before
continuing. Stop on any command failure. In a new database Serverpod uses
the latest definition.sql. An upgrade uses the intervening migration.sql
files. The sales migration extends the original sale table in place.
Do not create a new migration for this milestone.

```bash
psql -Xw -v ON_ERROR_STOP=1 -f sql/001_catalog_constraints.sql \
  -f sql/002_stock_constraints.sql -f sql/003_sale_constraints.sql \
  -f ../scripts/check_schema.sql
stop_qa
seed_qa() {
  cp -n .dart_tool/demo.json .dart_tool/provision.json &&
    touch .dart_tool/seed-products
}
seed_qa && start_qa
# Wait for both one-shot files to disappear before counting or stopping.
check_seed() {
  for attempt in {1..60}; do
    if test ! -e .dart_tool/provision.json && test ! -e .dart_tool/seed-products; then
      psql -XAtw -c 'select (select count(*) from workspace),(select count(*) from membership),(select count(*) from product),(select count(*) from sale),(select count(*) from stock_movement)'
      return
    fi
    sleep 1
  done
  return 1
}
check_seed
stop_qa
seed_qa && start_qa && check_seed
```

Both counts should be 1|2|20|0|0. Expect the partial membership index and
seven composite FK verifier differences described below. The read-only
schema script checks the supplemental names and prints the business FKs
and indexes for review. Never repair these objects away. See
[readiness](RELEASE_READINESS.md) for the exact expected differences.

## Optional portfolio week

Use a separate fresh scratch clone following the steps above through check_seed.
Keep the server isolated, with no other clients. From stockroom_server run twice.

```bash
psql -Xw -v expected="$PWD/.serverpod/development/pgdata" -f ../scripts/demo.sql
```

This historical test fixture requires the exact fresh 20-product seed with IDs
1–20. It dates transactions relative to Kolkata today independently of catalog
creation metadata. Repetition checks the same week without rolling dates forward.
Use another fresh clone for a different week or for the empty-ledger smoke below.
Serve the release build inside the same isolated environment with
`python3 -m http.server 8181 --bind 127.0.0.1 --directory ../stockroom_flutter/build/web`
and open http://localhost:8181 in an isolated browser. Use the private credentials
described under Private demo accounts.

## Release browser verification

Use only the fresh checkout above. Chrome and the Node server must run in
the same namespace. Close other test clients. Start and finish on the same
Kolkata date. Use CHROME_EXECUTABLE if Chrome has a different binary name.
The harness refuses a cluster outside /tmp and checks the socket, data
directory and fixture counts. It writes real synthetic transactions.

```bash
(cd .. && node scripts/release_smoke.mjs --isolated)
stop_qa
start_qa
(cd .. && node scripts/release_smoke.mjs --isolated --check-restart)
stop_qa
exit
```

Expect PASS on both runs. Chrome uses the local build on localhost:8181
and the API on localhost:8080. It signs in through Flutter, suppresses the
first successful stock and sale responses, retries through the UI, checks
role-specific projections, reconciles the CSV against SQL and checks logout.
Product writes, adjustment, oversell and selected read assertions use browser
RPC probes with the signed-in test session. The temporary profile and
captures are private. Never upload profiles, dumps, logs or account files.
An interrupted write run needs a new isolated checkout. No automatic
database cleanup occurs. For an interactive development run on an isolated
host use dart run bin/main.dart from stockroom_server and flutter run
-d chrome --web-port=8181 from stockroom_flutter after completing setup.
Do not run the companion and harness on the same port.

## Historical notes · M0 local baseline · 18 December 2026

The root pub workspace and pubspec.lock cover stockroom_server (API, config,
migrations and integration tests), stockroom_client (generated RPC bindings)
and stockroom_flutter (demo). Keep this scaffold. Do not run create over it.

Verified on Linux with Flutter 3.50.3 stable, Dart 3.14.3, Git 2.56.1,
Serverpod CLI 4.2.0 (dart install), Serverpod and direct Serverpod auth,
client, Flutter, storage and test packages 4.2.0. Both doctors passed.
The original workflow pinned CLI 4.2.0 and Flutter 3.44.4.
That older Flutter combination and remote CI remain unverified.

### Run locally

From the root, restore dependencies on a fresh checkout with
`flutter pub get --enforce-lockfile`. The verified workspace already had
dependencies and a local stockroom_server/config/passwords.yaml. Keep that
file private. A fresh checkout needs separately provisioned local secrets.
M4.1 supersedes this historical procedure.

    cd stockroom_server
    serverpod runner start
    serverpod runner status
    serverpod start

The runner was already active during verification. The last command attaches
the interactive UI. pubspec.yaml declares an auto-launch Flutter companion.
Use the addresses printed by status. Observed API http://localhost:8080/,
Insights http://localhost:8081/ and server web http://localhost:8082/.
The companion can have its own URL. Flutter lib/client.dart uses getServerUrl()
and supports SERVER_URL. The greeting demo was removed in M4.1.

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

The source is public under the [MIT License](../LICENSE). Keep local secrets,
profiles, database directories and build outputs outside Git.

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
development uses insecure HTTP. At M1.2 staging and production were unconfigured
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
