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

The local M4.1 final run recorded 59 server tests and 77 Flutter tests passing, plus clean analysis and format checks, release Web build, AOT server run, isolated Chrome workflows, and a PostgreSQL 16.13 backup/restore rehearsal. [GitHub Actions run 4](https://github.com/harshbsv/stockroom/actions/runs/50842672805/job/156918673550) passed for public source commit `04681db`. It checked locked dependencies, generation and tree consistency, formatting, Dart analysis and fresh server tests. The successful Flutter shell step included analysis, tests and a release Web build. Test counts here are local only. Public deployment, Docker, physical devices, screen readers, and real HTTPS cookie delivery remain unverified. See [release readiness](RELEASE_READINESS.md) and [known limitations](LIMITATIONS.md).

## Setup

See [README](../README.md) and the [complete local setup](SETUP.md). Fresh databases require the generated Serverpod migrations followed by all three scripts in `stockroom_server/sql/`, in order. Provision random local credentials and the fictional development seed with the documented helper. No demo passwords are included.

## Portfolio walkthrough

Explore [eleven desktop and mobile screenshots](SCREENSHOTS.md) from a fictional week with 32 sales across seven business days. The [demo script](DEMO_SCRIPT.md) follows one product through receipt, checkout and reporting.

## License

[MIT License](../LICENSE)
