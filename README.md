# btservice-local-ops

A Claude Code agent that **bootstraps and operates a containerized [backtrader](https://github.com/easyfan/backtrader) backtest service (`btservice`)** on your local Docker — from an empty machine all the way through day-2 operations.

One agent, two modes:

- **§0 Bootstrap** (fresh machine, no code yet): checks the container runtime → `git clone` the backtrader repo → seed sample data → build image → bring the stack up → smoke test.
- **Ops** (already deployed): 5-dimension health check, lifecycle (start/stop/restart/rebuild/scale), job-level debugging, and a common-problem playbook.

The service itself is a single image running four roles via docker-compose: **gateway** (FastAPI REST), **redis** (RQ queue), **worker×N** (runs backtrader backtests in spawned subprocesses), and **cleanup** (TTL sweep of results).

---

## Why an agent instead of a runbook

Local container ops is repetitive but full of sharp edges (colima quirks, virtiofs mount rules, silent-empty backtests, RQ worker liveness). This agent encodes the whole runbook — verified commands, a diagnostic report table, gotchas, and destructive-operation confirmation gates — so you drive it in natural language ("搭建 btservice", "检查 btservice", "worker 挂了") instead of remembering flags.

All lifecycle actions route through a single `run.sh` script that ships in the backtrader repo; the agent never hand-assembles raw `docker` commands.

---

## Install

```bash
git clone https://github.com/easyfan/btservice-local-ops.git
cd btservice-local-ops
./install.sh          # installs agents/btservice-local-ops.md to ~/.claude/
```

Or via the Claude Code plugin marketplace (if you have the marketplace added).

Uninstall: `./install.sh --uninstall`. Dry run: `./install.sh --dry-run`.

---

## Quick start

Once installed, just talk to Claude Code:

| You say | Agent does |
|---------|-----------|
| "搭建 btservice" / "bootstrap btservice" | §0: runtime check → clone → build → up → smoke |
| "检查 btservice" / "btservice 状态" | 5-dimension health check + diagnostic table |
| "启动 / 停 / 重启 / 扩容 worker" | Lifecycle via `run.sh` (destructive ops confirm first) |
| "job 卡住 / failed / 没成交" | Job-level debugging (status, log.txt, queue) |
| "worker 挂了 / 队列积压 / OOM" | Problem playbook |

---

## Requirements

- **Docker** — on macOS, [colima](https://github.com/abiosoft/colima) is strongly recommended (not Docker Desktop; its `credsStore` can hang builds under colima). The agent will guide you to install/start it if missing.
- Network access to `github.com/easyfan/backtrader` (public repo — no auth needed).
- The bootstrap clones the backtrader repo (default `~/backtrader`); everything else (`run.sh`, Dockerfile, compose, sample data) comes with that clone.

---

## ⚠️ Local use only

`btservice` strategy mode accepts user-submitted Python and executes it (`exec_module`) inside the worker **without a sandbox** — submitting a strategy is remote code execution. This agent is scoped to **local, trusted** use and its rules forbid public exposure. Do not put btservice on a public endpoint.

---

## Files installed

| File | Destination | Purpose |
|------|-------------|---------|
| `agents/btservice-local-ops.md` | `~/.claude/agents/` | The dual-mode bootstrap + ops agent |

The agent is self-contained; the actual service code (`run.sh`, Dockerfile, docker-compose.yml, sample data) lives in the backtrader repo and is fetched by §0 Bootstrap.

---

## Changelog

### v1.0.0 (2026-07-15)

Initial release.

| Item | Detail |
|------|--------|
| Dual-mode agent | §0 Bootstrap (clone → build → up → smoke) + day-2 ops |
| Health check | 5 dimensions: runtime, 4 containers (+ RestartCount loop detection), redis queue + worker heartbeat + FailedJobRegistry, data mount, recent job scan |
| Lifecycle | All via `run.sh`; destructive ops (`down`/`restart`/`rebuild`/volume delete) gated behind confirmation |
| Job debugging | Container-healthy ≠ job-correct: status / log.txt / queue inspection |
| Safety | Local-only rule (strategy mode = unsandboxed RCE); machine-readable `[BTSVC_OPS]` status line with mandatory termination guarantee |
| Reviewed | Passed two rounds of the skill-review committee (opus Challenger); findings verified against source before applying |
