# Stockroom v0.1.0 · draft GitHub release notes

**Status: draft only. Do not publish without owner approval.**

Stockroom is an independent retail inventory portfolio project using a fictional workspace and synthetic business data. It demonstrates a small shop's product, stock, checkout, dashboard, and reporting workflows.

## Highlights

- Manager and staff sessions with workspace-scoped, server-side authorization.
- Product catalog management, stock receipt/adjustment, and movement history.
- Server-priced checkout with atomic sale, stock balance, and movement writes.
- Request-ID-based recovery for unchanged retries after an ambiguous response.
- Dashboard analytics, low-stock alerts, sales history, filtered reporting, and CSV export.
- Responsive Flutter Web views with generated Serverpod client bindings.
- Reproducible local setup and PostgreSQL supplemental SQL instructions.

## Verification

The local M4.1 final run recorded 59 server tests and 77 Flutter tests passing, plus clean analysis and format checks, release Web build, AOT server run, isolated Chrome workflows, and a PostgreSQL 16.13 backup/restore rehearsal. Remote CI was not run. Public deployment, Docker, physical devices, screen readers, and real HTTPS cookie delivery remain unverified. See [release readiness](RELEASE_READINESS.md) and [known limitations](LIMITATIONS.md).

## Setup

See [README](../README.md) and the [complete local setup](SETUP.md). Fresh databases require the generated Serverpod migrations followed by all three scripts in `stockroom_server/sql/`, in order. Provision random local credentials and the fictional development seed with the documented helper. No demo passwords are included.

## License status

No license has been selected. The owner must choose before public source publication. Common options include MIT (permissive reuse with copyright/license notice conditions), Apache-2.0 (permissive terms with an express contributor patent grant), and GPL-3.0 (copyleft terms for conveying covered works). See [Choose a License: MIT](https://choosealicense.com/licenses/mit/), the [Apache Software Foundation license text](https://www.apache.org/licenses/LICENSE-2.0.html), and the [OSI GPL-3.0 text](https://opensource.org/license/GPL-3.0). This list is informational; no license file has been added. The owner should decide based on intended reuse and contribution terms.

## Publication checklist

- Confirm whether earlier Git history needs credential remediation; M4.1 found old development/test values in an earlier commit and did not rewrite history.
- Select and add a license, or keep the repository private.
- Review GitHub visibility and the final release diff.
- Run GitHub CI after the owner enables or triggers it; do not treat local checks as remote CI.
- Only then decide whether to tag or publish these notes.
