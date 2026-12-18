# Stockroom

Inventory and sales management for small businesses.

Stockroom is an independent portfolio project under development. It is not client work. The intended first release demonstrates a complete operational workflow: manage products, receive stock, record sales, and understand inventory and sales performance.

## Status

M0 scaffold under review. The generated greeting RPC, server integration test and Flutter web build passed. Inventory features are still planned. Do not interpret planned features as implemented functionality. The target for v0.1.0 is January 7, 2027, subject to testing and actual availability.

## Planned stack

- Flutter and Dart, Material 3, responsive web-first UI
- Flutter-native MVVM with ChangeNotifier, ListenableBuilder and ValueNotifier
- Serverpod (4.2.0 scaffold)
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
- [First Codex task](prompts/01-bootstrap.md)

## Local setup

Use the existing workspace and follow [local setup](docs/SETUP.md).

## Repository hygiene

Use synthetic sample inventory and fictional businesses. Never commit real account credentials, personal data, production database dumps or confidential work. Review the license and all files before a public release.

Screenshots and runnable examples will be added after verified implementation.
