# ADR 0002 — Solo flow: local first, one signed author, ship-it conventions

- Status: accepted (2026-12-10)
- Supersedes: the 2026-11-20 version (plain Conventional Commits, commitlint-style hook)
- References: *The DevOps Handbook* (flow, feedback, learning); *Accelerate* / DORA metrics

## Context

One maintainer, several AI agents, a dozen repositories. Every repository must read the same way, and
every change must be traceable to one accountable human.

## Decision

| Practice | How |
|---|---|
| **Local first** | `mise run check` runs exactly what CI runs, in the WSL distribution `iac`. A check that exists only in CI is a bug. Tasks and tool pins live in `mise.toml` (utils ADR 0004); kiwa lists them. |
| **Every commit is accountable** | A commit on `main` is either the owner's (SSH-signed, signed off) or the platform's GitHub App's on a self-service pull request the owner merged (signed by GitHub, [ADR 0013](0013-self-service.md)). Co-author and generated-by trailers are rejected, for agents too. |
| **One commit convention everywhere** | Titles and commits use gitmoji + Conventional Commits as defined by utils' norms (`commits` in `norms.json`), checked by ship-it (`check-title`, `ship check gates`) and by the rulesets OpenTofu writes from the same norms. |
| **Delivered by ship** | `ship` creates the branch, the commit and the pull request; `ship stack` splits large work. Agents go through ship's MCP server, which only opens drafts ([ADR 0010](0010-agent-operable.md)). |
| **Pull requests on `main`** | No direct push, the owner included; squash merge; auto-merge once green. |
| **Robots for the rest** | Updates, drift, conformance and the weekly health report run without a human ([ADR 0006](0006-fleet-conventions.md)). |

## Consequences

- The commit-msg hook and CI check one rule set; `scripts/check-commit-msg.sh` delegates titles to ship.
- DORA metrics are computed from merged pull requests and published with the evidence ([ADR 0011](0011-evidence.md)).
