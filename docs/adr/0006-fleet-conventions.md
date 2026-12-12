# ADR 0006 — Fleet conventions: each tool owns one concern

- Status: accepted (2026-12-10)

## Context

The same concern was handled in several places: labels by OpenTofu (≈250 resources) and by `ship sync`;
workflows copied by hand from repository to repository; two commit conventions. The maintainer builds tools
that already solve these problems: they should run the platform, and the platform should prove them.

## Decision

| Concern | Owner | Mechanism |
|---|---|---|
| **Norms as data**: commit types, gitmoji, header pattern, branch rules, label taxonomy, Dependabot policy, lint configs, tool pins | **utils** | CUE norms → `packages/json/norms.json` and generated configs (utils ADRs 0001–0010) |
| Repositories, settings, rulesets, environments, secrets, variables | **iac** (OpenTofu) | `terraform/github`; values that encode a norm (the commit header pattern) are read from utils' `norms.json`, never copied |
| Files of every repository: workflows, configs, `mise.toml`, Dependabot | **actionshelf** | utils base + the repository's `.github/utils.cue` overlay; callers pinned to `actionshelf-catalog` by SHA |
| Community files (CONTRIBUTING, SECURITY, SUPPORT, templates) | **utils** → `GregoireF/.github` | GitHub's default files (utils ADR 0002) |
| Repository security baseline | **actionshelf-action** | OpenSSF OSPS Baseline check in CI |
| Labels | **ship-it** | `ship sync`, with the taxonomy read from utils |
| Roadmap → milestones, issues, GitHub Project | **ship-it** | `ROADMAP.md`, `ship roadmap sync` |
| Commit format, signing, sign-off, scopes | **ship-it** | `.github/ship.json` per repository, lengths and types from utils; no commitizen or commitlint config |
| Pull request flow, titles, PR labels, gates | **ship-it** | `ship`, `check-title`, `ship label`, `ship check gates` |
| Versions, changelogs, release PRs, tags | **ship-it** | `ship release`; the tag starts the release workflow from actionshelf |
| License headers | **addlicense** | check in CI |
| Tasks and tool versions | **mise**, listed by **kiwa** | `mise.toml` per repository (utils ADR 0004); `kw list --json` for people and agents |
| Distribution of CLIs | **homebrew-tap** | Homebrew, Scoop, WinGet, with provenance |
| New projects: day-0 code and docs | **templates** (Copier), orchestrated by **iac** | [ADR 0009](0009-golden-path.md) |
| Dependency updates | **Dependabot**, policy from utils (7-day cooldown) | |

OpenTofu stops managing labels: they leave the state with `removed { lifecycle { destroy = false } }`, so no
label is deleted; `ship sync` then renames them to utils' taxonomy (`replaces`).

## Conformance

A nightly job in `iac` checks every managed repository: OpenTofu drift (plan must be empty),
`ship sync --dry-run`, `actionshelf check`, OSPS Baseline, template version. Results feed the weekly health
issue and the evidence page ([ADR 0011](0011-evidence.md)).

## Consequences

- The state shrinks by about 250 resources and each tool is exercised daily on real repositories.
- A tool regression shows up in `iac`'s conformance report before a user reports it.
