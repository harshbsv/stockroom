# Known limitations and release gates

Stockroom v0.1.0 is a feature-frozen independent portfolio project using fictional business data. M4.1 recorded local release readiness, not a security audit, production certification, or public deployment.

## Application limits

- Business dates and report conversion are fixed to `Asia/Kolkata` for the demo workspace.
- Web pending intent is in same-tab `sessionStorage`; clearing it, closing the tab, changing devices, or switching tabs can lose a pending operation. Native pending intent is in process memory.
- There is no read-only request-status endpoint. Sales history uses offset pages, so concurrent writes can shift rows between pages.
- Inventory valuation has no production-scale benchmark.
- UI verification used headless Chrome; physical devices and screen readers were not tested.
- External font requests failed in headless QA. Confirm typography on target browsers.

## Hosting and operations limits

- No public deployment or real TLS cookie delivery was performed.
- Remote GitHub CI did not run; only workflow parsing/syntax and constituent local checks were recorded.
- Docker image build and deployment are unverified.
- Full-host recovery including secrets and authentication against a restored database remains a manual rehearsal.
- Production auth route filtering/rate limits, proxy isolation, log redaction, secret management, and first-operator bootstrap remain hosting gates.
- Serverpod 4.2 schema comparison reports the partial active-membership index and seven composite foreign keys as differences. The M4.1 rehearsal confirmed the supplemental objects were present. Do not repair them away.
- A prior concurrent Dart build and JIT run caused a temporary native Argon2 asset failure; serialize those tasks or use separate checkouts.

## Evidence limits

The reported 136 passing tests are local M4.1 results (59 server, 77 Flutter), not a remote CI result. The secret scan was heuristic and cannot prove the entire Git history or every encoding contains no sensitive material. The M4.1 report identified an earlier commit containing development/test values and did not rewrite history. Rotate any reused credentials before public exposure and decide whether history remediation is needed. Do not publish old logs, profiles, or database directories.

See [RELEASE_READINESS.md](RELEASE_READINESS.md) and [SELF_HOSTING.md](SELF_HOSTING.md) for evidence and operator steps.
