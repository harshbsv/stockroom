# Codex Task 01 — Bootstrap Stockroom (M0)

Paste the following prompt into Codex in Zed or Delta, with the generated root open. Do not ask Codex to implement the entire app in one pass.

---

Read AGENTS.md, README.md, docs/PRD.md, docs/ARCHITECTURE.md, docs/SETUP.md and the M0 phase of docs/ROADMAP.md in this repository.

We are building Stockroom, an independent full-stack inventory management portfolio project. The approved stack is Flutter + Serverpod + PostgreSQL, with Flutter-native feature-first MVVM, ChangeNotifier/ListenableBuilder, ValueNotifier when useful and constructor injection. Do not introduce GetX, Riverpod, BLoC, Provider or a service locator.

Your task is ONLY M0 — verify the base scaffold and establish a reproducible baseline.

1. Inspect current repository, file structure, generated Serverpod packages and CLI/SDK versions. Do not overwrite user files or globally install/upgrade software.
2. Compare the generated project to the current official documentation for the installed version. Record actual Flutter, Dart, Serverpod CLI/package versions, relevant dev commands, config paths and any migration/auth tooling differences in docs/SETUP.md.
3. Verify the generated app's existing sample endpoint works end-to-end with an isolated local development database. If the environment lacks required tooling or a service, explain the blocker and give me the exact commands to run; do not fabricate a result.
4. Review .gitignore and ensure secrets, generated local DB volumes, logs and build output are not staged. Preserve scaffold conventions and avoid committing generated secret configs. Do not read or print secret values.
5. Run the baseline formatter/analyzer/tests appropriate to server/client/flutter packages. Record commands and results. Do not edit generated code manually.
6. Identify modifications needed for M1 but do NOT implement authentication, product features, schema, UI redesign or CI beyond a verified, small baseline unless separately authorized.
7. Return a concise report: project tree, tool versions, actual checks passed/failed/not run, files changed, anything I must do manually, and proposed commit message.

Stop after M0. Wait for my review before starting M1. Do not push, deploy or publish anything.

---
