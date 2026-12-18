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
