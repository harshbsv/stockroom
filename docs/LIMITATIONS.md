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
- [GitHub Actions run 4](https://github.com/harshbsv/stockroom/actions/runs/50842672805/job/156918673550) passed for public source commit `04681db`. It checked locked dependencies, generation and tree consistency, formatting, Dart analysis and fresh server tests. The successful Flutter shell step included analysis, tests and a release Web build. Test counts here are local only.
- Docker image build and deployment are unverified.
- Full-host recovery including secrets and authentication against a restored database remains a manual rehearsal.
- Production auth route filtering/rate limits, proxy isolation, log redaction, secret management, and first-operator bootstrap remain hosting gates.
- Serverpod 4.2 schema comparison reports the partial active-membership index and seven composite foreign keys as differences. The M4.1 rehearsal confirmed the supplemental objects were present. Do not repair them away.
- A prior concurrent Dart build and JIT run caused a temporary native Argon2 asset failure; serialize those tasks or use separate checkouts.

## Evidence limits

M4.1 and M4.2.1 each recorded 59 server and 77 Flutter passes locally.
Remote test counts were not verified. Historical credentials were confirmed
disposable by the owner. See the [candidate review](PUBLICATION.md) for
scan scope, shutdown diagnostics and remaining release checks.
