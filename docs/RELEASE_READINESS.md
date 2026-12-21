# Stockroom M4.1 · release readiness

**19 December 2026 · proposed v0.1.0 · feature freeze**

Local QA passed. The private deployment and public release gates remain
open. This is an engineering review of a fictional retail portfolio demo,
not a formal security audit. No release, publication or deployment occurred.

[Fresh installation](SETUP.md) · [Self-hosting](SELF_HOSTING.md) ·
[Developer study guide](STUDY.md) · [Browser contact sheet](screenshots/m4.1/contact-sheet.jpg)

## Scope and evidence

The clean main baseline was c105a57, one commit ahead of the local
origin/main reference. No remote fetch was performed. Reviewed the M0–M3
notes, contracts, test plan, feature guides, Git history and workspace.
M3 dashboard, inventory, sales and reporting code was preserved. The
existing roadmap is a planning checklist, not a record of executed checks.

The workspace has one lockfile, a generated client, Serverpod and Flutter.
No dependencies, migrations or supplemental scripts changed. Direct
Serverpod packages and CLI are 4.2.0. Flutter 3.50.3 stable includes Dart
3.14.3. The manifest minimums are lower and unverified. Pub reported 26
newer incompatible package versions online. No upgrade was attempted.
The flutter_secure_storage override resolved to 10.3.4. Revisit the override
and unused google_fonts and cupertino_icons declarations after freeze.
No new state management, hosting or browser automation packages were added.

Removed the unauthenticated greeting RPC, model, unused Flutter greeting
screen, example client instructions and greeting test. Generated bindings
were regenerated with the CLI. Retained the runner's development-only
driver entry point. Release builds use lib/main.dart. Removed the redundant
CI jobs, cloud deployment workflow and unused credential-bearing Compose
scaffold. The existing Dockerfile is unverified and outside the proposed
deployment path. Added a root .dockerignore to exclude sensitive build inputs.

## Executed verification

| Check | Observed result |
|---|---|
| Clean local clones, dependency resolution | Offline cached install and online flutter pub get --enforce-lockfile passed |
| Serverpod generation | Baseline clean, final pre/post diff hashes identical, no unexpected generated paths |
| dart format --output=none --set-exit-if-changed . | 159 Dart files, zero changed |
| dart analyze --fatal-infos and flutter analyze --no-pub | No issues |
| Baseline dart test -r expanded | 60 passed, including one greeting example |
| Final STOCKROOM_FRESH_TEST=1 dart test -r expanded | 59 passed, zero failures. Separate test-only secret rehearsal also passed 59 |
| flutter test --no-pub -r expanded | 77 passed, zero failures |
| Final combined tests | **136 passed**, no skips observed. Repeated runs excluded |
| Flutter release Web build | Passed with local CanvasKit and Wasm dry run. No separate Wasm application tested |
| dart build cli --target bin/main.dart --output build/qa | Passed. Complete bundle ran on x86-64 Linux |
| Development startup | Embedded PostgreSQL 16.13, Serverpod, JIT and AOT, browser sign-in and reload verified sequentially |
| External database rehearsal | Independent PostgreSQL 16.13 cluster, Unix socket and stockroom non-superuser database owner. Staging copy of production template with isolated socket. Migration, scripts, schema and readiness passed |
| Browser | Chrome 159 headless, release Web, two synthetic roles, post-restart check passed |
| Backup and restore | Matching 16.13 utilities restored a custom archive into a new database. Schema output and combined ordered business-row SHA-256 matched |
| CI | YAML parsed, shell snippets syntax-checked, constituent local checks passed. No remote execution |
| Repository | git diff --check passed. M4.1 changes awaiting review and commit |

Server coverage includes credential rejection, role and tenant checks,
revocation, invalid prices and quantities, oversell, lock ordering,
concurrency, duplicate IDs, changed retry intent, forced rollback, immutable
history, deferred sale checks, persistence and report boundaries. Flutter
coverage includes repositories, ViewModels, stale results, disposal,
forms, navigation, role differences, keyboard interaction, text scaling,
pagination and export handling. See [test plan](TEST_PLAN.md).

## Fresh database and verifier warnings

A local clone started without development data or private credentials.
The [setup helper](../scripts/local_setup.py) generated new independent local
inputs. The SDK, pub and embedded PostgreSQL binary caches were available.
This was a clean project installation, not a blank operating system.
The native sqlite3 3.9.3 download initially failed with networking disabled.
The cached Linux binary matched the package's expected SHA-256. Build native
hooks before moving into an offline namespace.

Reviewed the five migration directories through 20261218144556982-sales,
including catalog, category, ledger and in-place sale extension. Fresh
installation selected the latest definition.sql. An upgrade from each old
version was not replayed. Applied 001_catalog_constraints.sql,
002_stock_constraints.sql and 003_sale_constraints.sql in order. The
[read-only verifier](../scripts/check_schema.sql) and catalog inspection
confirmed the 14 named supplemental checks and FKs, 16 named indexes
including the partial unique index, and five enabled triggers. The five
business tables inspected for relationships showed 19 foreign keys and
21 indexes including primary keys. Two provisioning and seed passes kept
one workspace, two memberships, 20 products, zero movements and zero sales.

Serverpod prints “Database does not match target state” and labels the
following supplemental objects missing. They were present in PostgreSQL.

- membership_one_active
- movement_product_scope, movement_actor_scope, movement_sale_scope
- sale_actor_scope, line_sale_scope, line_product_scope, movement_sale_line

Do not apply a repair that removes these objects. Investigate any additional
differences. Older test runs also reported an Insights service-secret warning.
The new test-only helper supplies a random serviceSecret.

## End-to-end evidence

The [Node harness](../scripts/release_smoke.mjs) uses Chrome's debugging
pipe and a private profile. It checks a /tmp fixture, connects to the local
PostgreSQL socket and serves release files on loopback. The complete final
run started with the 20-product seed. No existing user database was used.

| Step | Evidence |
|---|---|
| Manager and staff | Flutter sign-in for both roles, manager reload with token refresh, account switching, sign-out and signed-out reload passed |
| Catalog | Browser RPC created, edited and archived one zero-stock product and created the sale product. The catalog screen was captured |
| Inventory | Flutter received six units. Suppressing the successful response and retrying produced one receipt movement. A manager adjustment of −1 brought the balance to five |
| Staff role | No manager finances on dashboard or unit cost in the product projection. Restricted navigation and direct role rejection covered by tests |
| Sale | Staff sold one unit in Flutter. A lost success response and retry yielded one sale. A five-unit request with four remaining returned insufficientStock |
| History | Exactly three movements with balances 0 → 6 → 5 → 4. SQL append-only and rollback assertions passed in the integration suite |
| Historic pricing | Product price changed from ₹59.90 to ₹99.90. Reopened sale and line retained ₹59.90 |
| Dashboard | One completed sale, ₹59.90 revenue and ₹100.00 inventory valuation matched the fixture |
| Reports | Today selected in Flutter. Downloaded stockroom-sales-2026-12-19_2026-12-19.csv contained one sale. ID, both timestamp instants, IST date, line count, amount and currency matched SQL. Prior M3.3 multi-page check documented in [Reports](REPORTS.md) |
| Restart | After restarting the server, a new browser login recovered the receipt, dashboard and balance. A separate restart comparison matched six business tables |
| Layout | 24 actual captures reviewed at 360×850, 768×1024, 1280×800 and 1440×900. Rows of the contact sheet show manager, staff, products, inventory, sales and reports |

The harness uses direct authenticated browser RPC probes for catalog edits,
adjustment, insufficient stock, financial projections and receipt checks.
It drives the Flutter UI for login, stock receipt, sale, both lost-response
retries, filters and file download. Physical devices were not tested.
The harness uses short waits and English semantics. Browser timing or label
changes may require updates. Keep all temporary profiles and logs private.

## Security findings

Severity reflects this private portfolio demo. No confirmed production
credential exposure or cross-workspace business access was identified in
the reviewed scope. This does not establish absence of vulnerabilities.

| Severity | Location and finding | Disposition and evidence |
|---|---|---|
| High if reused or exposed | .vscode/tasks.json, old .github/workflows/tests.yml and stockroom_server/docker-compose.yaml contained values matching local development or test database passwords in a22ba2b | Removed from current files. CI now generates independent random values. History still contains them. Treat as compromised, rotate any reused credentials and decide history handling before publication. No credentials or history changed |
| High before hosting | stockroom_server/config/production.yaml had cookie configuration commented out, placeholder public hosts and a postgres superuser | Replaced with dedicated owner, external socket, Secure host-only cookie, exact HTTPS origin and disabled session logging. Staging rehearsal returned 401 for allowed unauthenticated origin and 403 for untrusted origin. Real TLS cookie delivery remains untested |
| High before hosting | Serverpod binds wildcard sockets. Stock Docker build context could include ignored secrets and local database files | Added .dockerignore. QA used a private network namespace. Require verified network isolation, private proxy and closed API/Insights/DB ports. Docker image not built |
| Medium | lib/src/auth/email_idp_endpoint.dart exposes optional OTP, registration, reset and account discovery methods. Server configuration can send email in staging/production | No membership is created by registration. Proxy template permits only login, refresh, status and business calls. Keep all other auth paths closed and verify filtering and rate limits before hosting |
| Medium | Development logs can show identity IDs, verification codes and exceptions. The QA harness handles an ephemeral access header in memory and creates browser profiles | Keep local inputs, profile, dumps and logs private. No request headers or passwords needed in reports. Production session logging disabled. Verify proxy and journal redaction |
| Medium | .github/workflows/deploy.yml offered cloud deployment. Separate CI jobs used older SDK pins | Removed deployment trigger and consolidated checks into a read-only workflow. Validate remotely only with approval. Review action version tags for immutable pinning before enabling untrusted contributions |
| Low | Greeting scaffold exposed an unused anonymous endpoint | Removed through source changes and regeneration. Only the greeting example test was retired |
| Low | Debug Web hot restart and offline fonts | Details below. No release workflow failure observed |

Reviewed all 12 reachable commits using path checks, common secret patterns
and comparison with known local and disposable values, plus current sources,
the release web tree and compiled server bundle. A native library contained a
PEM marker without a complete matching key block. Other reviewed pattern hits
were code identifiers. No matching demo passwords, production values or
complete private key blocks were identified. The scan was heuristic. It did
not inspect remote caches, deleted remote branches or every possible encoding.
Do not publish private logs, local database directories or generated credentials.

Reviewed the following boundaries against source and tests.

- All business endpoint classes require login. Authorization.resolve checks
  exactly one active membership. Workspace, actor and role come from the
  server. Business reads and writes scope IDs to the workspace. Manager
  checks cover costs, stock operations and reports. Staff can inspect
  permitted individual receipts.
- Prices are authoritative on the server. Quantities, cart products,
  request size, amount, offset and page limits are validated. The report
  date interval is 1–90 days. Queries returning rows use bounded pages,
  export limits or bounded receipt line sets. Wide aggregates use strings.
- Dashboard and report raw SQL bind user values. Interpolated predicates
  and projections are server-owned. CSV quoting, doubled quotes, leading
  formula protection, exact paise formatting and overflow behavior have tests.
- The web client enables cookie auth. Serverpod 4.2 sanitizes persisted JWT
  metadata, keeps access tokens in memory and places the refresh token in an
  HttpOnly cookie. Chrome confirmed HttpOnly and session restoration. Local
  HTTP relaxes Secure. Local origins are exactly http://localhost:8181 and
  http://localhost:8082. No wildcard is required. Pending intent storage
  contains business information, never credentials.
- Dev provisioning and seed require development mode, explicit marker files,
  expected database name and matching embedded data directory. They do not
  supply a production bootstrap. Typed application failures avoid sending
  raw SQL or internal identities. Framework exception logs require protection.

## Failures, limitations and remaining gates

- A concurrent Dart test/build and JIT run left temporary native assets
  unavailable. Login failed with an Argon2 loading exception and Relic
  reported adapter fallback. Sequential JIT authentication and the complete
  AOT server bundle passed. Use separate checkouts or serialize these tasks.
- An offline default debug launch could not fetch CanvasKit. The local
  resource flag fixed renderer startup. Headless Chrome used CPU fallback
  and logged failed external font requests. Confirm typography on target
  browsers. A debug hot restart reproduced “Trying to render a disposed
  EngineFlutterView.” Restart completed and hot reload passed. No impact
  observed on release startup, reload, login, recovery, navigation or CSV.
- pg_restore 18.7 against PostgreSQL 16.13 rejected transaction_timeout.
  A fresh custom dump and restore with 16.13 tools succeeded in a new
  database. Matching schema and ordered row digests covered all six business
  tables. A full host recovery including secrets and login against the
  restored database remains a manual exercise.
- Recovery is same-tab sessionStorage on web and process memory on native.
  Closing a tab or clearing storage may lose intent. Check history before
  starting over. No background resubmission or live cross-tab sync. Refresh
  manually. Role changes and new data can make previously displayed state stale.
- Modern Asia/Kolkata only, INR paise and whole units. Web-only CSV, 5,000
  sales maximum, no partial export. A single day above the cap cannot be
  exported. Offset pages can shift between requests. Dashboard stock valuation
  is computed on demand. Tiny trend bars can be subpixel. No production load
  benchmark, device testing, independent penetration test or uptime guarantee.
- No feature expansion. Payments, tax, refunds, profit and PDF remain out
  of scope. The Settings placeholder is not a release claim. The M4.2
  follow-up below records the package version alignment.
- **Local QA** has no remaining confirmed business regression. Review and
  commit the diff. Remote CI, public history disposition, licensing, release
  version and publication approval remain outstanding.
- **Private hosting** requires an approved production identity bootstrap,
  host isolation, exact DNS/TLS, secret provisioning, proxy restrictions,
  rate limits, restore and restart rehearsal and operator approval.
  The [runbook](SELF_HOSTING.md) covers these. The actual systemd unit could not
  resolve the uninstalled PostgreSQL service and target path. Syntax passed
  with a temporary dependency stub and the compiled bundle. Caddy was not
  installed or validated. No system service, firewall or public port changed.

## M4.2 follow-up · 21 December 2026

The owner reports M4.1 is complete and committed. Its final local verification
results above remain the evidence baseline; the M4.1 section's repository
status line records the state at the time of that review.

For v0.1.0 preparation, the Flutter package version was aligned to `0.1.0+1`.
A release Web build was rerun after that metadata change with Flutter 3.50.3,
Dart 3.14.3, `--no-pub`, and local Web resources; it completed successfully.
The browser captures indexed in [SCREENSHOTS.md](SCREENSHOTS.md) include the
M4.1 isolated release-mode run and earlier walkthrough captures explicitly
marked in the index. No new database or application verification was claimed
for M4.2.

M4.2 added portfolio/release documentation and sanitized screenshot copies.
The owner subsequently pushed M4.2 to GitHub. The following section
supersedes the historical publication and verification status above.

## M4.2.1 publication update

[GitHub Actions run 4](https://github.com/harshbsv/stockroom/actions/runs/50842672805/job/156918673550) passed for public source commit `04681db`. It checked locked dependencies, generation and tree consistency, formatting, Dart analysis and fresh server tests. The successful Flutter shell step included analysis, tests and a release Web build. Test counts here are local only. The preceding sections record earlier snapshots. Release and deployment remain pending.

The owner confirmed the historical values were disposable development and
test credentials and approved the [MIT License](../LICENSE). See the
[final local verification and checklist](PUBLICATION.md).
