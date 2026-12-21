# Stockroom v0.1.0 candidate review

Public source at 04681db. Release approval remains pending. See the
[workflow and M4.1 baseline](RELEASE_READINESS.md) and [draft](RELEASE_NOTES_v0.1.0.md).

## Credential review

The initial commit a22ba2b shared the development database password between
VS Code tasks and Compose, and the test database password between Compose
and Actions. The old workflow also assigned a Redis password. e7ba192
removed the literals and Compose. **Both database values still match ignored
local development and test configuration.** No Redis match there. Treat
all three as exposed. The owner confirmed that the historical values were
disposable development and test credentials. No production use was identified.
The review found no reason to rewrite history. No credentials were rotated.
Use fresh inputs for every new checkout and never reuse the historical values.

Across 14 locally reachable commits (923 Git objects), exact comparison
and pattern checks for keys, tokens, password assignments and connection
strings flagged the three historical paths plus Dart identifier matches.
No additional confirmed secret. No exact matches in current tracked files,
candidate additions, the checked Web build or AOT bundle. Local inputs,
build output and embedded data are ignored. This heuristic excludes remote
copies, unreachable objects and secrets hidden by encoding. Deletion and
visibility changes cannot recall forks, cached commits or prior clones.

## Owner checklist

- [x] Owner confirmed disposable development and test credentials.
- [x] Owner approved the [MIT License](../LICENSE), included in this candidate.
- [x] Reconciled the isolated fixture and reviewed eleven [screenshots](SCREENSHOTS.md).
- [ ] Review candidate diff and screenshots, confirm CI on the actual final
  revision and approve tagging and release separately. Hosting has separate
  [operational gates](SELF_HOSTING.md).

## Local M4.2.1 evidence

Fresh isolated checkouts with locked dependencies. Generator diff stable,
159 Dart files formatted with zero changes, both analyzers clean, 59 server
and 77 Flutter tests passed. SQLite hooks needed online prebuilding before
network isolation. Release Web and AOT builds succeeded. All three SQL
supplements and schema check ran. Chrome verified roles, response loss and
retry, receipts, stock, dashboard, CSV, logout and persistence after restart.
Both browser assertions passed. The wrapper exited 1 during final shutdown
with a SocketException in the log and an empty database socket directory.
The trace points to PostgreSQL pool closure during Serverpod shutdown.
A separate restart check against the same isolated database restored the
receipt, balance and dashboard and exited 0 without a logged SocketException.
The original intermittent shutdown error remains unexplained. CI excludes browser, AOT, demo and
restore exercises. Named Flutter steps await a future remote run.

The [demo](SETUP.md) uses the historical sale test pattern. A single
transaction inserts opening receipts, sale snapshots, balance changes and
an adjustment with constraints enabled. Repeat execution skips writes and
rechecks ledger continuity, balances and sale totals. Four passes retained
20 products, 19 receipts, 32 sales, 64 lines and 84 movements. The dashboard
matched SQL on seven IST days, today's count and revenue, stock alerts and
₹62,495 valuation. Weekly revenue was ₹27,187. The test fingerprints are
fixture markers. Use the separate smoke fixture to demonstrate RPC retries.

SDK Roboto Regular lacks U+2192. An older capture renders the arrow,
consistent with environment-dependent fallback. The exact failed font
request was not isolated. Plain “to” renders in both viewport sizes with
external access disabled. No new fonts were needed.

## Privacy checks before each release

- Review the candidate file list, staged diff and commit identity. Check names,
  paths, hostnames, network addresses and links in source and documentation.
- Use reserved examples for deployment settings. Keep runtime overrides,
  credentials, database files, backups and browser profiles outside Git.
- Inspect screenshot pixels and metadata for account details, desktop UI and
  private data. Use fictional records and preserve required license notices.
- Check relative links, ignored files and build context exclusions. Review
  public history separately because editing the current tree leaves old
  revisions and commit metadata accessible.
