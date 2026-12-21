# Stockroom

**A full-stack retail inventory and sales portfolio project.** Stockroom gives a small shop a shared view of its product catalog, stock movements, checkout activity, and sales reports. It is an independent portfolio project built with fictional business data; it is not a commercial client deployment.

![Stockroom manager dashboard at 1440 × 900](docs/screenshots/release-v0.1.0/manager-dashboard-desktop.png)

## What it does

- Sign in as a workspace manager or staff member, with server-enforced workspace and role checks.
- Create, edit, archive, search, filter, and paginate products.
- Receive and adjust stock with a reason and an immutable movement history.
- Build a sale, review the server-priced cart, commit it, and open its receipt.
- Review dashboard KPIs, revenue history, low-stock alerts, recent sales, and manager-only inventory valuation.
- Filter sales reports by the workspace business date and export bounded CSV files.
- Adapt navigation and screens for narrow and wide browser viewports.

The included Cedar & Finch Supply workspace and its products and transactions are synthetic.

## Screenshots

The dashboard below is the primary view. The release screenshot set includes browser captures from the verified release-mode QA run. The stock forms and completed receipt are from earlier verified browser walkthroughs and are marked accordingly in the [screenshot index](docs/SCREENSHOTS.md).

| Product catalog | Inventory history |
| --- | --- |
| ![Product catalog](docs/screenshots/release-v0.1.0/product-catalog-desktop.png) | ![Inventory movement history](docs/screenshots/release-v0.1.0/inventory-history-desktop.png) |

| Sales report | Staff dashboard |
| --- | --- |
| ![Sales report](docs/screenshots/release-v0.1.0/sales-report-desktop.png) | ![Staff dashboard](docs/screenshots/release-v0.1.0/staff-dashboard-desktop.png) |

| Mobile manager dashboard | Mobile checkout · earlier verified walkthrough |
| --- | --- |
| ![Mobile manager dashboard](docs/screenshots/release-v0.1.0/manager-dashboard-mobile.png) | ![Mobile checkout walkthrough](docs/screenshots/release-v0.1.0/mobile-checkout-walkthrough.png) |

More views, including the stock receipt form, adjustment form, and completed sale receipt, are listed in the [screenshot index](docs/SCREENSHOTS.md).

## Technology

Verified release-readiness environment:

- Flutter 3.50.3 stable, Dart 3.14.3
- Serverpod CLI and direct Serverpod packages 4.2.0
- PostgreSQL 16.13 for the local and external-database rehearsals
- Chrome stable 159 and Node.js 26.15.0 for browser verification
- Python 3, Bash and standard PostgreSQL client tools for setup and checks

The manifests declare lower SDK minimums (Dart `^3.12.2`, Flutter `^3.44.4`); those older versions were not verified. See [release readiness](docs/RELEASE_READINESS.md) for the full evidence and limits.

## Engineering notes

- Feature-first Flutter MVVM uses `ChangeNotifier` and `ListenableBuilder`; repositories wrap the generated Serverpod client, and constructor injection wires app dependencies.
- Business endpoints authenticate the session and resolve active workspace membership and role on the server. Staff DTOs omit manager-only costs, valuation, and aggregate revenue.
- Money is stored as integer minor units and quantities as integers. Server-side range and business validation is authoritative.
- Stock and sale writes use PostgreSQL transactions and product-row locks. A sale writes its header, line snapshots, balance changes, and ledger movements atomically.
- Workspace-scoped request IDs and canonical intent fingerprints support safe retries after a lost response. Stable lock ordering limits deadlocks; unique constraints handle races that do not share product locks.
- Supplemental SQL supplies checks, composite scope constraints, indexes, append-only ledger protection, and deferred sale completeness checks.

## Architecture

```mermaid
flowchart LR
  Browser[Flutter Web UI]
  VM[Feature ViewModels]
  Repo[Repositories]
  Client[Generated Serverpod client]
  Endpoint[Authenticated endpoints]
  Service[Domain services]
  DB[(PostgreSQL)]
  Browser --> VM --> Repo --> Client --> Endpoint --> Service --> DB
  DB --> Service --> Endpoint --> Client --> Repo --> VM --> Browser
```

The [architecture guide](docs/ARCHITECTURE.md) contains diagrams for entity relationships, Flutter MVVM, atomic sale writes, and idempotent recovery. Read the [data model](docs/DATA_MODEL.md) and [API specification](docs/API_SPEC.md) for contracts.

## Local setup

Use a disposable checkout or VM. Follow [docs/SETUP.md](docs/SETUP.md) for the complete verified procedure, including local-only network isolation, disposable PostgreSQL setup, and browser smoke test. The short version is:

```bash
flutter --version
dart --version
serverpod version
flutter pub get --enforce-lockfile
python3 scripts/local_setup.py
(cd stockroom_server && serverpod generate)
dart analyze --fatal-infos
dart format --output=none --set-exit-if-changed .
```

`local_setup.py` creates fresh ignored development/test secrets and random development account passwords. It refuses to overwrite existing inputs. Do not commit or share `stockroom_server/config/passwords.yaml`, `.dart_tool/demo.json`, the private PostgreSQL directory, browser profiles, or smoke-test logs.

### Migrations and supplemental SQL

Start Serverpod in development mode to apply generated migrations. Every fresh or upgraded database also requires these scripts, in order, from `stockroom_server`:

```bash
psql -X -w -h "$PWD/.serverpod/development/run" -p 5432 \
  -U postgres -d stockroom -v ON_ERROR_STOP=1 \
  -f sql/001_catalog_constraints.sql \
  -f sql/002_stock_constraints.sql \
  -f sql/003_sale_constraints.sql
```

Use the actual connection settings for an external database. Do not let a schema repair remove these supplemental objects: Serverpod 4.2's schema comparison reports the partial membership index and seven composite foreign keys as differences even when they are present. The scripts are safe to repeat. See [fresh setup and schema verification](docs/SETUP.md) and the [SQL directory](stockroom_server/sql/).

### Synthetic accounts and data

Provisioning requires private random credentials generated by the setup helper and explicit one-shot development files as described in [SETUP.md](docs/SETUP.md). The repeat-safe seed creates one fictional workspace, two role memberships, and 20 fictional products; stock and sales start empty. Development provisioning and seeding are guarded by mode, database name, and local data-directory checks. They do not create a production bootstrap or public demo login.

## Tests and verification

From the repository root:

```bash
dart analyze --fatal-infos
dart format --output=none --set-exit-if-changed .
(cd stockroom_server && STOCKROOM_FRESH_TEST=1 dart test -r expanded)
(cd stockroom_flutter && flutter analyze --no-pub)
(cd stockroom_flutter && flutter test --no-pub -r expanded)
(cd stockroom_flutter && flutter build web --release --no-pub \
  --no-web-resources-cdn \
  --dart-define=SERVER_URL=http://localhost:8080/)
```

The M4.1 recorded final combined run passed 59 server tests and 77 Flutter tests (136 total), along with analysis, formatting, release Web build, AOT server build, isolated browser checks, and a PostgreSQL backup/restore rehearsal. This is local evidence; **remote CI has not been run**. Consult [the full release-readiness report](docs/RELEASE_READINESS.md) before repeating integration checks; they use a disposable database and some runs write synthetic records.

## Self-hosting references

- [Fresh local install and QA](docs/SETUP.md)
- [Self-hosting runbook and open gates](docs/SELF_HOSTING.md)
- [Release evidence and security review](docs/RELEASE_READINESS.md)

No public deployment was performed or verified. The Dockerfile is unverified, and private hosting still requires operator configuration and security gates described in the runbook.

## Known limitations

- The demo workspace assumes Asia/Kolkata for its business date and reporting.
- Same-tab web recovery uses session storage; cleared storage, another tab/device, or a closed tab can lose a pending request. Native recovery is in memory, and tabs do not coordinate.
- Sales history uses offset pagination, so concurrent writes may shift records between pages. There is no read-only request-status endpoint.
- Physical devices, screen readers, production-scale valuation performance, real TLS cookie delivery, and remote CI were not verified.
- External font requests failed in headless QA; verify typography in the intended deployment environment.
- Serverpod's schema comparison has the documented supplemental-SQL differences. The Docker image and full-host backup recovery remain unverified.

See [known limitations and release gates](docs/LIMITATIONS.md) for full context.

## Project status

**M4.2 release preparation · proposed v0.1.0 · feature-frozen.** This is an independent portfolio demonstration using fictional data. Release files are being prepared for owner review; nothing has been tagged, pushed, deployed publicly, or published as a GitHub release.

No software license has been selected. Public visibility should wait until the owner chooses a license; see [license options](docs/RELEASE_NOTES_v0.1.0.md#license-status).

For a short technical narrative and demo walkthrough, see the [portfolio case study](docs/PORTFOLIO_CASE_STUDY.md) and [demo script](docs/DEMO_SCRIPT.md).
