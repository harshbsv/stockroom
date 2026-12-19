# Stockroom

Inventory and sales management for small businesses.

Stockroom is an independent portfolio project under development. It is not client work. The intended first release demonstrates a complete operational workflow: manage products, receive stock, record sales, and understand inventory and sales performance.

## Status

Feature-frozen v0.1.0 candidate. The app implements role-scoped sign-in,
catalog management, inventory movements, atomic sales, receipts, dashboard
metrics and manager CSV reports. See [release readiness](docs/RELEASE_READINESS.md)
for local evidence, limitations and remaining private hosting gates.
No public release or production deployment has been verified.

## Stack

- Flutter and Dart, Material 3, responsive web-first UI
- Flutter-native MVVM with ChangeNotifier, ListenableBuilder and ValueNotifier
- Serverpod (4.2.0)
- PostgreSQL (embedded development database initially; private external PostgreSQL 16+ for deployment if needed)
- Git, CI, Linux, Docker Compose when useful for deployment

No GetX, Riverpod, BLoC, or Provider unless a later explicit architecture decision justifies it.

## Documentation

- [Product requirements](docs/PRD.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Data model and invariants](docs/DATA_MODEL.md)
- [Endpoint contract](docs/API_SPEC.md)
- [Design system](docs/DESIGN.md)
- [Roadmap](docs/ROADMAP.md)
- [Verification plan](docs/TEST_PLAN.md)
- [Setup and deployment](docs/SETUP.md)
- [Agent instructions](AGENTS.md)
- [self-hosting runbook](docs/SELF_HOSTING.md)
- [Engineering study guide](docs/STUDY.md)

## Local setup

Use the existing workspace and follow [local setup](docs/SETUP.md).

## Repository hygiene

Use synthetic sample inventory and fictional businesses. Never commit real account credentials, personal data, production database dumps or confidential work. Review the license and all files before a public release.

[Local browser captures](docs/screenshots/) use synthetic fixtures.
