<div align="center">

# ARTEX ACP Edition

**An autonomous penetration-testing console driven by LLM multi-agents.**
Go backend + Next.js frontend, built from source as a single container image.

[![license: AGPL-3.0](https://img.shields.io/badge/license-AGPL--3.0-blue.svg)](LICENSE)

</div>

---

> ## Security & misuse warning — read this first
>
> **ARTEX autonomously plans and executes real attack chains. Run it only against
> infrastructure you own or are explicitly authorized to test, and only to build
> defensive and detection capabilities.**

![ARTEX ACP Edition — architecture](docs/scheme.jpg)

![ARTEX ACP Edition — the tasks console](docs/screenshots/console.png)

## What ARTEX ACP Edition is

An operator-facing platform for authorized penetration testing. You describe the
goal; a planner decomposes it, worker agents execute testing intents across the
engagement surface, findings flow through verification and independent
re-check, and every claim lands in an evidence-backed report. The UI, agent
output and reports are in **English and Russian** (switchable in Settings);
English is the built-in literal, Russian ships as a catalog.

Key capabilities:

- **Autonomous multi-agent engine** — planner/worker orchestration over a live
  exploration graph (facts, intents, findings, assets), with goals proved
  explicitly before a task can close.
- **Finding quality pipeline** — filing a finding requires a verification
  (exact source reference or clean-session reproduction); an independent
  read-only verifier agent then re-checks recorded findings by severity policy
  and drives a `verified/refuted` state.
- **LLM reliability layer** — one failure classification (retry / switch /
  fail / quality) shared by the provider pool, quota detection and retries;
  text semantics beat status codes.
- **Evidence-grade traffic capture** — an MITM recording proxy captures worker
  HTTP/S traffic; findings bind to the exact request/response pairs that prove
  them.
- **MCP ingress** — ARTEX itself serves MCP (`POST /mcp`, Bearer token), so
  external harnesses can hand in tasks and poll status.
- **Demo mode** — one click masks sensitive fields for video recording and
  presales screen shares.
- **Credential hygiene** — optional AES-256-GCM encryption of stored keys at
  rest; scoped, single-use task credentials are revoked by procedure after
  each run.
- **Provenance & reporting** — per-task artifact inventory with audited
  cleanup, report versions with chat-driven revisions, retests, CVSS-calibrated
  severity.
- **Operator ergonomics** — drag-resizable sidebar and task-table columns
  (both persisted), a Reading Size preference for dense text surfaces, and a
  header toggle for demo mode. Authenticated UI screenshots for docs and
  reviews: `./scripts/ui-shot.sh /dashboard/ out.png [--demo]`.

## Fork harvest — our standing process

This distribution's edge: we continuously collect the best improvements from
the ARTEX fork ecosystem. The original Autumn-27/ARTEX was taken down in
October 2026; the framework lives on through community forks ranked at
**https://www.artex.sh/forks/best** — that leaderboard is our watchlist
source, and each tracked fork is a git remote in this repo.

Tracked forks (git remotes, reviews in `docs/forks/`):

- failsafe-security/artex — self-update compiled out, pinned browser MCP
- BaaRai/ARTEX — task run budgets, prompt-injection framing
- RuoJi6/ARTEX — MCP ingress source allowlist
- wpsec/ARTEX-Pro — security hardening (CSRF, os.Root workspace, skill
  visibility, dependency bumps)
- AntiFox-AI/antifox — kill-chain finding steps
- cskwork/scopeweaver, Ernket/CodeScan-Artex, Hinln/ARTEX, jaykwok/ARTEX,
  j5tv9nfzhn-hue/ARTEX-HYDRA — reviewed, nothing ported so far
- google-research/harness2 — harness lessons (ADR-0002)

- What we took from whom, commit by commit: `CHANGELOG.md`.
- The recurring process (cadence, triage classes, port discipline): `docs/adr/0003-fork-harvest-process.md`.
- Per-fork review notes: `docs/forks/`.
- Live triage state between cycles: `docs/backlog.md`.

Threat-intel context we track: Google Threat Intelligence Group,
[ARTEX and Friends: Enter Agentic Offensive Frameworks](https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks)
(2026-10-31) — wild abuse of ARTEX and sibling frameworks (PentAGI, CAIRN,
Hexstrike), the fork proliferation, and the defensive layers this platform is
built to exercise. Read; no new ports came from it — it is detection-and-
defense guidance, not code.

## Quick start

Prerequisites: Docker with buildx. Build takes a few minutes (frontend + Go
binary + toolset, all from source):

```sh
git clone https://github.com/gh-agent3/artex-global.git artex
cd artex
./build-image.sh .
```

Run the minimal stack (PostgreSQL pinned by digest, ARTEX pinned by its
binary-hash tag):

```sh
ARTEX_IMAGE=artex-local:<short-sha>-<hash> docker compose up -d
```

Open `http://127.0.0.1:8787` — first start prints a one-time setup token in
the logs (`docker logs artex-artex-1`); use it to set the admin password.

![First run — password setup](docs/screenshots/first-run.png)

### Single-user / local mode (experimental)

Skip PostgreSQL and run on SQLite (pure Go, no CGO):

```sh
ARTEX_PG_DSN="file:/path/to/artex.db?_pragma=journal_mode(WAL)&_pragma=busy_timeout(5000)" ./artex
```

Core flows are validated on SQLite (`db/sqlite_core_test.go`); the default and
fully supported backend remains PostgreSQL.

## Operating modes

- **Server deployment** (default) — the container behind your reverse proxy or
  VPN; the operator console for a team or a single operator.
- **Local / desktop-friendly** — the same single binary with the UI embedded,
  on SQLite, on a laptop. No separate installer is required.

## Integrations

- **MCP (Model Context Protocol)** — set `ARTEX_MCP_TOKEN` to expose
  `task_create` / `task_status` / `task_list` to external harnesses
  (e.g. paperclip). Without the token the endpoint is not mounted at all.
- **LLM providers** — any Anthropic-compatible, OpenAI-compatible or Gemini
  endpoint; per-profile chains with circuit-breaker failover, per-endpoint
  retry ladders and provider quota detection.
- **MCP tool servers** — attach external tool servers (browser, GitHub and
  friends) to agents through the built-in registry.

## Security posture

- Fail-closed by default: no setup token → no admin account; no MCP token → no
  MCP surface; encryption off unless explicitly enabled.
- Version string in the UI header links to the exact commit; hover shows the
  commit subject and date.
- Dependency and secret scanning run in CI (govulncheck, npm audit, trivy,
  gitleaks, trufflehog) across the full history.

## Documentation

- `CHANGELOG.md` — release notes with per-fork attribution (repo + commit)
- `docs/adr/` — architecture decision records (0003 is the fork-harvest process)
- `docs/deploy.md` — droplet deploy runbook (build, ship, verify, rollback)
- `docs/test-baseline.md` — known pre-existing test failures and how to compare
- `docs/demo-mode.md` — demo mode design and decisions
- `docs/fork-review.md` — the standing process for reviewing third-party forks
- `docs/forks/` — per-fork reviews (ARTEX-HYDRA and successors)
- `docs/backlog.md` — known gaps, SQLite coverage notes, pending improvements

## Development

```sh
# start a throwaway PostgreSQL for the db/server test suites
scripts/test-db.sh up
export ARTEX_PG_DSN=$(scripts/test-db.sh dsn)

# run the suites
go test ./db/ ./server/ -count=1

# stop the database
scripts/test-db.sh down
```

A pre-commit hook (`go build` + logT catalog + i18n keys) is installed at
`.git/hooks/pre-commit`; it runs automatically on every commit.

## Branches and releases

- `main` — release branch; releases are tagged `v<version>`
  (current: `v0.3.16-acp.1`)
- `dev` — active development

## License

AGPL-3.0. Derived from the ARTEX project (upstream: Autumn-27/ARTEX and the
global edition lineage); see `LICENSE` and `skills/NOTICE.md` for third-party
attribution.
