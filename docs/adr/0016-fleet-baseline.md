# ADR 0016 — Fleet baseline: what every repository has, and who writes it

- Status: accepted (2026-12-11)

## Context

An audit of the account on 2026-12-11 found ten repositories, each set up by hand:

- **Workflows**: `ci.yml` exists in 10 repositories, in 10 different versions; `scorecard.yml` in 8 versions.
  The same action is pinned at up to four versions (`actions/checkout` v6, v6.1.0, v7.0.1 and unpinned tags).
- **Settings**: 3 repositories of 18 have private vulnerability reporting. Two rulesets let admins bypass, one
  has no pull request rule, and four repositories have no ruleset at all.
- **Conventions**: MIT, Apache-2.0 and dual licences mixed; commitlint in two repositories, ship-it in three,
  mise in one; AI attribution trailers in the history of seven repositories; unsigned commits in most.

One person cannot keep eighteen hand-made setups aligned. The baseline below is generated, applied and
checked by the tools of [ADR 0006](0006-fleet-conventions.md); nothing in it is copied by hand.

## Decision

### Settings: iac (OpenTofu, `modules/github/repository`)

| Setting | Value |
|---|---|
| Merge | squash only; title = pull request title (written by ship-it), body = commit messages; auto-merge on; branch deleted after merge |
| Default branch ruleset | pull request required (0 approvals), required check `gate`, signed commits, linear history, no deletion, no force push, **no bypass** |
| Tag ruleset | tags can be created, never updated or deleted |
| Releases | immutable releases, set by the same apply step; a release is published with all its files, or completed as a draft first |
| Security | vulnerability alerts, Dependabot security updates, secret scanning with push protection, private vulnerability reporting (a step of the apply workflow: the provider has no attribute for it), web commit sign-off |
| Features | issues on; wiki, projects and discussions off: one maintainer answers in one place |
| Metadata | description, homepage when there is a site, at least three topics, licence detected by GitHub |

### Files: actionshelf (from utils' norms and the repository's `.github/utils.cue`)

| File | Content |
|---|---|
| `LICENSE` | Apache-2.0; Rust crates: `LICENSE-APACHE` and `LICENSE-MIT` (the ecosystem's convention) |
| `mise.toml` | every tool and task of the repository; `kw list` finds them |
| `.github/ship.json` | commit, pull request and label conventions read by ship-it |
| `.github/actionshelf.yml`, `.github/utils.cue` | which shared workflows run, and the repository's profile |
| `.github/dependabot.yml` | from utils' policy: 7-day cooldown, grouped, patch and minor auto-merged |
| `.editorconfig`, `.gitattributes`, `CODEOWNERS` | from utils |
| `AGENTS.md` | the repository's commands and rules for coding agents, generated from `mise.toml` and the norms |
| `README.md` badge block | generated between markers from the declared channels; only badges backed by a live check |
| `CHANGELOG.md` | written by `ship release` |

Community files (SECURITY, CONTRIBUTING, SUPPORT, CODE_OF_CONDUCT, issue forms) come from
`GregoireF/.github` and are not copied into repositories.

### Workflows: actionshelf-catalog

A repository holds thin callers of the catalog's reusable workflows, pinned by SHA, and one aggregate job,
`gate`, which is the only required check. The catalog holds the logic and is the only place where actions
are pinned and updated. A repository adds its own build and test jobs; everything shared (zizmor, secrets,
dependency review, pull request title, DCO, licence headers, links, labels, Scorecard, stale, release
provenance) comes from the catalog.

### Releases: ship-it and the catalog

`ship release` opens the release pull request (version from the commits, changelog). Its merge tags; the tag
runs the catalog's release workflow for the stack (goreleaser, cargo-dist, npm, .NET), with trusted
publishing, SBOM, cosign signature and attestations. The release is immutable once published.

### History

Every new commit is signed, signed off, readable (subject of 50 characters at most, a body only for the
reason) and free of attribution trailers. Repositories recreated from scratch (`iac`, `utils`) start with a
clean history, one commit per decision. Repositories with published versions keep their history: their tags
are recorded by the Go checksum database, crates.io and signed releases, and rewriting them would invalidate
what users installed.

### Not allowed

commitlint, commitizen (`.czrc*`), husky, lefthook, justfile or Makefile task runners, Copilot or
agent-specific instruction files besides `AGENTS.md`, hand-written badges, workflows that duplicate a
catalog entry, actions pinned by tag.

## Conformance

The nightly conformance job of `iac` ([ADR 0006](0006-fleet-conventions.md)) checks every managed repository
against this baseline: empty OpenTofu plan, `actionshelf check`, `ship sync --dry-run`, OSPS Baseline. A
difference opens a pull request when a tool can fix it, an issue otherwise.

## Consequences

- A repository is brought to the baseline by declaring it in `iac` and running `actionshelf adopt`; nothing
  else is done by hand.
- Ten copies of each shared workflow become one; an action update is one Dependabot pull request in the
  catalog instead of ten.
- Licences change from MIT to Apache-2.0 for addlicense, addlicense-action, telly and GregoireF. As the sole
  author, the maintainer can relicense; earlier releases stay under MIT.
