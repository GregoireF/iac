# ADR 0010 — An agent-operable platform, with guardrails that are tested

- Status: accepted (2026-12-10), amended (2026-12-13: one shared sandbox repository)

## Context

AI coding agents now change this repository and its projects. They must follow the same rules as the
maintainer, and be unable to do what only the maintainer may do.

## Decision

- **`AGENTS.md`** at the root of `iac` and of every templated project: what the project is, how to check a
  change (`kw list --json`, `mise run check`), what is forbidden.
- **Discovery**: kiwa's versioned JSON contract lists every task an agent may run.
- **Delivery**: agents publish through ship's MCP server: drafts only, no merge, no settings change, no undo
  of a publication.
- **Authority stays with GitHub**: rulesets, required checks and the single-human-author rule bind agents
  even when they have a shell.
- **Tested**: a CI job plays an agent session against `GregoireF/sandbox`, the single disposable target
  of every tool's live tests ([ADR 0015](0015-fleet-topology.md)), and asserts that a forbidden action is
  refused.

## Consequences

- An agent session leaves the same trail as a human one: a draft pull request with checks and a signed commit
  made by the maintainer.
