# Stockroom — instructions for coding agents

## Project goal and source of truth

Stockroom is a small, original retail-inventory portfolio demonstrator, not a production ERP. See docs/PRD.md, docs/ARCHITECTURE.md, docs/DATA_MODEL.md, docs/API_SPEC.md and docs/ROADMAP.md. Read the applicable portions before coding. The user is an experienced Flutter developer actively reviewing work in Zed/Delta. Work incrementally; explain tradeoffs and leave the project understandable.

## Non-negotiable engineering decisions

- Flutter-native feature-first MVVM. Use ChangeNotifier + ListenableBuilder for feature view models, ValueNotifier for small UI state, setState for ephemeral widget-only state, and constructor injection at composition roots. Do not add GetX, Riverpod, Bloc, Provider or a service locator without explicit owner approval.
- Flutter widgets present state and trigger commands. No database queries or Serverpod calls from widget build methods. Repositories wrap the generated client; no hand-written REST wrapper for generated endpoints.
- Serverpod protocol YAML and endpoint source are the contract. Generate client, model and test code using the matching CLI; never hand-edit generated files. Inspect scaffold and version-specific official documentation before choosing APIs.
- PostgreSQL is the source of truth. Mutations that change stock and sale totals must execute inside a transaction with row locks, server-side validation and audit movements. Never allow negative stock or partial sales.
- Authenticate each business endpoint and enforce workspace membership and role on the server. A client-supplied ID or disabled UI control is not authorization. Never trust frontend price, totals, actor identity or role.
- Store money in integer minor units and quantities as whole integers. No double for money. Validate safe ranges and overflow before writing; keep web integer values within exact range.
- No real client assets, personal data or credentials. Do not commit passwords.yaml, secrets, production env, DB volumes, demo passwords or private logs. Store only sanitized examples.
- Prioritize web and responsive mobile layouts. Native platform builds are optional and must be described accurately.
- Use only original UI design and seeded fictional data. No fake screenshots or claims of production readiness.

## Implementation conventions

- Use precise names and small classes. Prefer typed immutable view-state snapshots and explicit loading/error/success states; avoid general-purpose base classes unless a real need emerges.
- View models own only presentation state; dispose listeners and controllers, suppress stale async results and guard notifications after disposal. Avoid side effects in build.
- Dependencies enter via constructors; root owns long-lived dependencies, routes own per-screen view models.
- Use explicit DTOs for commands, summaries and errors; do not expose internal auth fields. Keep server-generated types at the repository boundary unless a shared DTO is already appropriate.
- Follow standard Dart and Flutter formatting, package lints and accessibility guidance.
- Keep generated source, migrations and lockfiles reproducible; inspect generator output for undesired changes.
- Avoid adding dependencies without identifying the problem, alternative and maintenance cost. Safe narrowly scoped additions (for example CSV and UUID utilities) require documented rationale.
- Keep the v0.1 scope. Defer extras to backlog rather than adding partially complete features.

## Workflow for each task

1. Read current repository state and applicable documents; do not overwrite user edits.
2. State a short implementation plan, identify version-sensitive APIs and note any ambiguity.
3. Implement only the current milestone or the user-requested issue; keep diffs small and reviewable.
4. Run formatting, analyzer, relevant unit/widget/server integration tests and generation/migration checks as applicable. If a required tool is unavailable, report exactly what was not run.
5. Provide a summary, affected files, verification commands/results, known limitations, and the next recommended task. Explain significant Dart/Serverpod concepts to the owner.
6. Never publish, deploy publicly, push to a remote, create a release, modify credentials or run destructive database operations without the owner's explicit direction.
7. Do not claim a passing build, test or feature without observed evidence. Update milestone status only when acceptance criteria are met.

## Suggested checks

After scaffold, determine exact package paths and available scripts. For Flutter: dart format, flutter analyze, flutter test, flutter build web. For server: dart format, dart analyze, dart test, generated test tools, migration review and regeneration. Run package-appropriate commands, excluding generated files from manual format changes if the tool's conventions prescribe that. Check CI against the actual pinned SDK and CLI.
