# Roadmap

> A one-person platform, fully as code, run by the maintainer's own open-source tools and proven by CI.
> Zero budget. Decisions: [ADRs](docs/adr/README.md).

This file is the plan of record: after publication, `ship roadmap sync` keeps GitHub's milestones, issues and
project in line with it ([ADR 0006](docs/adr/0006-fleet-conventions.md)).

## Phase 1: Rebuild foundations, locally

**Due:** 2026-12-20

- [x] refactor: `justfile` → `mise.toml`: every tool pinned and verified, every task (utils ADR 0004)
- [x] fix: the commit ruleset pattern comes from utils' norms (accepts ship-it commits)
- [x] build: OpenTofu 1.13.10
- [x] feat: dev container built from `mise.toml` replaces the WSL script and the workstation role (ADR 0014)
- [x] ci: `devcontainer` job builds the image, runs `mise run check` in it, scans it, pushes it signed and attested to GHCR
- [x] security: new repositories default to pull requests only, no admin bypass, secret push protection, Dependabot security updates
- [x] feat: the module can mark a repository as a GitHub template (`is_template`)
- [x] ci: one `ci.yml` runs the same `mise run` tasks with the same tool versions; `ci passed` aggregates them
- [x] feat: `.github/actionshelf.yml` lists the shared checks taken from the catalog
- [x] refactor: `.czrc.cjs` replaced by ship-it's `.github/ship.json` (ADR 0006)
- [x] docs: fleet topology, one repository per release identity (ADR 0015)
- [x] docs: every page says `mise run`, self-service and the new layout; `AGENTS.md` replaces the Copilot instructions
- [ ] feat: age keys and `.sops.yaml` (the owner's public keys, at the switch-over)

**Exit:** `mise run check` is green in the dev container and in CI, with the same tool versions.

## Phase 2: State and secrets, no external account

**Due:** 2027-01-10

- [x] feat: encrypted state and plans on the `tfstate` branch (ADR 0003)
  - [x] the account adopted with `import` blocks; a read-only plan against GitHub shows 0 to destroy
- [x] feat: SOPS is the only source of secrets (ADR 0004)
  - [x] `secrets/inventory.yaml`; a key missing from the SOPS file leaves its secret untouched
  - [ ] new tokens written to `secrets/*.sops.yaml` by the owner ([switch-over](docs/how-to/switch-over.md))
  - [ ] telly's channels workflow reads `CHANNELS_SIGNING_KEY` instead of Doppler
  - [x] `terraform/doppler`, the `tfe` provider and the remote-state `curl` removed
- [x] refactor: `terraform/github` consumes the module by relative path; the module release step retires
- [x] ci: `_tofu-plan` and `_tofu-apply` run `mise run plan` and `mise run apply` through `mise-action`
- [x] feat: OpenTofu authenticates as the `gregoiref-iac` GitHub App, one-hour tokens (ADR 0005)
  - [ ] the App dispatches for addlicense instead of `DISPATCH_TOKEN`
- [ ] feat: scheduled job opens an issue 30 days before a credential of `secrets/inventory.yaml` expires
- [x] chore: switch-over run: new repository, first plan and apply, `imports.tf` removed

**Exit:** a plan runs from the dev container with no HCP and no Doppler, and shows no change.

## Phase 3: Fleet conventions

**Due:** 2027-01-24

- [x] refactor: labels leave OpenTofu, `ship sync` owns them (ADR 0006)
  - [ ] ship-it: labels declared per repository in `.github/ship.json` (iac's `request:*` and `run:*`)
- [ ] security: private vulnerability reporting and immutable releases on every public repository, declared through the `restapi` provider (no resource in the github provider) (ADR 0016)
- [x] security: the module requires signed commits and a linear history, protects tags, squashes with the PR title, requires web sign-off (ADR 0016)
- [ ] refactor: every managed repository at the baseline (ADR 0016): wiki, projects and discussions off, `gate` required, no bypass
- [ ] refactor: shared workflows of ship-it, kiwa, addlicense, homebrew-tap and GregoireF replaced by actionshelf-catalog callers
- [ ] chore: licences to Apache-2.0 (addlicense, addlicense-action, telly, bioforge, GregoireF); Rust crates keep MIT OR Apache-2.0
- [ ] chore: commitlint config removed from addlicense-action; `.github/ship.json` everywhere
- [ ] refactor: addlicense-action releases through a release pull request (no push to main), then gets the
  pull request rule and tag protection; its floating major tag moves as an exception
- [ ] feat: Renovate with one shared preset from utils on every repository; Dependabot keeps only security alerts
- [ ] fix: the pipx tool locks resolve only the pinned Python; mise writes `requires-python >= 3.10`, so
  Dependabot reports versions that only Python < 3.11.5 would install
- [ ] feat: profile README generated from the inventory between markers, the hand-written part kept
- [ ] ci: `reuse lint` in every repository (REUSE.toml, as utils ADR 0017); vendored files keep their upstream licence
- [ ] feat: `iac` uses ship-it, actionshelf, addlicense and kiwa itself
- [ ] feat: `request:decommission` form: backup release, removal pull request, policy-gated destroy (ADR 0013)
- [x] chore: notiftk, dd-toolkit and forge-ui deleted (by hand, before the decommission form existed; ADR 0015)
- [ ] chore: bioforge brought to the fleet norms (ADR 0015)
- [ ] refactor: `ship-it-sandbox` renamed `sandbox`, the only live test target of every tool
- [ ] refactor: addlicense generates its npm wrapper and WinGet manifests at release (the former repositories are deleted)
- [ ] feat: every repository declares its `reason` (ADR 0015), refused by policy when missing
- [ ] refactor: ship-it subcommands (request validation, commit check, health) replace `scripts/`, so no home-made script remains

**Exit:** every managed repository passes `ship sync --dry-run` and `actionshelf check`.

## Phase 4: Apply what was reviewed

**Due:** 2027-02-07

- [ ] feat: Conftest on the saved plan, apply of that plan only (ADR 0007)
- [ ] feat: nightly drift and conformance, weekly health issue

**Exit:** a forbidden change is refused by policy in CI, and drift opens an issue.

## Phase 5: Publication

**Due:** 2027-02-14

- [ ] chore: utils, actionshelf and actionshelf-catalog published first: iac pins their releases, and
  `lychee.toml` stops excluding the utils link
- [ ] ci: `actionshelf adopt` and `sync` replace the hand-written shared workflows; the ruleset requires `ci passed` and `gate`
- [x] chore: old `utils` repository deleted
- [ ] feat: the new `iac` adopts every repository with `import` blocks; the first plan shows no destroy
- [ ] chore: old `iac` deleted by the maintainer once the new one is validated
- [ ] security: SSH-signed commits with vigilant mode; rulesets require signed commits
- [ ] chore: fresh history, one signed commit per decision, push, CI secrets set

**Exit:** `main` is green on GitHub and the first CI apply shows no change.

## Phase 6: Golden path

**Due:** 2027-03-07

- [ ] refactor: one YAML file per repository in `repositories/`, validated by utils' schema (ADR 0009)
- [ ] feat: `templates` repository with Copier, a broad catalog: CLI (Go, Rust), library, app and web (TypeScript), desktop (.NET), mobile, GitHub Action, workflows, scripts
- [ ] feat: README badges generated from the declared channels, only those backed by a live check
- [ ] feat: optional docs site (Astro Starlight on GitHub Pages), chosen per project
- [ ] feat: `templates` is a GitHub template repository (`is_template`), managed by `terraform/github`
- [ ] feat: request form → App-opened pull request → repository, `copier copy`, actionshelf sync, ship sync, first pull request
- [ ] feat: template CI renders every stack × kind, runs its gates and an update from the previous release
- [ ] feat: fleet `copier update` job

**Exit:** a new project is created from a form, fully automatically, and its first pull request is green.

## Phase 7: Trusted publishing everywhere

**Due:** 2027-03-21

- [ ] feat: npm, crates.io, PyPI trusted publishing; NPM and dispatch tokens deleted (ADR 0005)
- [ ] feat: credential inventory with expiry issues
- [ ] feat: every repository releases with `ship release` (release PR, changelog, tag)

**Exit:** no long-lived token remains outside `secrets/inventory.yaml`.

## Phase 8: Agents and evidence

**Due:** 2027-04-11

- [ ] feat: `AGENTS.md`, ship MCP and kiwa contract, guardrail test (ADR 0010)
- [ ] feat: evidence page with drift, policies, conformance, supply chain and DORA (ADR 0011)
- [ ] feat: cosign-signed Flux artifact, refused when unsigned (ADR 0008)

**Exit:** every README claim links to the check that proves it.

## Phase 9: Kubernetes next

**Due:** 2027-06-30

- [ ] feat: Talos in Docker with Cilium and default deny in CI (ADR 0012)
- [ ] feat: LGTM and OpenTelemetry, light profile

**Exit:** `k8s-e2e` passes on Talos and Cilium with default deny.
