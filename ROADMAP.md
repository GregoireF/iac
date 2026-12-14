# Roadmap

> A one-person platform, fully as code, run by the maintainer's own open-source tools and proven by CI.
> Zero budget. Decisions: [ADRs](docs/adr/README.md).

This file is the plan of record: `ship roadmap sync` keeps GitHub's milestones, issues and project in line
with it ([ADR 0006](docs/adr/0006-fleet-conventions.md)).

Each milestone is a release. iac stays in `0.x` while its main subjects are being brought to the level it
aims for; `1.0.0` is cut when every milestone up to it has met its exit criterion.

## v0.1.0: Foundations and switch-over

**Done:** 2026-12-13

- [x] refactor: `justfile` → `mise.toml`: every tool pinned and verified, every task (utils ADR 0004)
- [x] feat: dev container built from `mise.toml`, scanned, pushed signed to GHCR (ADR 0014)
- [x] ci: one `ci.yml` runs the same `mise run` tasks with the same tool versions; `ci passed` aggregates them
- [x] refactor: `.czrc.cjs` replaced by ship-it's `.github/ship.json` (ADR 0006)
- [x] feat: encrypted state and plans on the `tfstate` branch; plans checked by OPA, the checked plan applied (ADR 0003, 0007)
- [x] feat: SOPS and age are the only source of secrets; `secrets/inventory.yaml` lists every credential (ADR 0004)
- [x] feat: OpenTofu authenticates as the `gregoiref-iac` GitHub App, one-hour tokens (ADR 0005)
- [x] chore: switch-over: new repository with a fresh signed history, the account adopted with `import`
  blocks (0 to destroy), HCP Terraform and Doppler left, old repository deleted
- [x] security: signed commits, linear history, protected tags, no bypass, web sign-off on every managed
  repository (ADR 0016)
- [x] security: private vulnerability reporting on every repository, set by the apply
- [x] fix: the Python tool locks resolve only the pinned Python

**Exit:** the first CI apply shows no destroy, and the next plan shows no change.

## v0.2.0: Security posture

- [ ] security: the dev container's Security tab lists only what can be acted on; tools with findings
  are upgraded, replaced or removed
- [ ] security: the dev container image carries a SLSA provenance attestation; builds reuse it as cache
- [ ] security: immutable releases on every repository, set by the apply
- [ ] security: OpenSSF Best Practices badge; every Scorecard finding fixed or explained
- [x] feat: scheduled job opens an issue 30 days before a credential of `secrets/inventory.yaml` expires
- [x] feat: addlicense-action pulls each addlicense release; `DISPATCH_TOKEN` is gone
- [ ] chore: the remaining tokens are new and written to `secrets/github.sops.yaml`; the old ones are revoked
- [ ] chore: telly's channels workflow reads `CHANNELS_SIGNING_KEY` (telly#13)

**Exit:** the Security tab of iac has no open alert that is not an accepted, documented risk.

## v0.3.0: Releases and delivery

- [x] feat: iac releases through ship-it, on a `run:release` label or a manual run: the plan proposes the
  version and the notes, the `release` environment waits for the owner, the tag and the release follow
- [x] feat: each release attaches a CycloneDX SBOM of the tools, providers and charts, attested with the
  source archive's build provenance
- [ ] feat: deployments pruned by a shared actionshelf workflow on iac, ship-it, kiwa, homebrew-tap and
  telly: the last deployments of each environment are kept
- [ ] feat: new repositories start protected, with GitHub's signed initial commit
- [ ] feat: Renovate with one shared preset from utils on every repository; Dependabot keeps only security alerts

**Exit:** a release of iac is one label and one approval away, and no repository keeps a stale deployment.

## v0.4.0: Fleet baseline

- [ ] chore: utils, actionshelf and actionshelf-catalog published: iac pins their releases, and
  `lychee.toml` stops excluding the utils link
- [ ] ship-it: labels declared per repository in `.github/ship.json` (iac's `request:*` and `run:*`)
- [ ] refactor: every managed repository at the baseline (ADR 0016): wiki, projects and discussions off,
  `ci passed` required, no bypass
- [ ] refactor: shared workflows of ship-it, kiwa, addlicense, homebrew-tap and GregoireF replaced by
  actionshelf-catalog callers
- [ ] chore: licences to Apache-2.0 (addlicense, addlicense-action, telly, bioforge, GregoireF); Rust crates keep MIT OR Apache-2.0
- [ ] refactor: addlicense-action releases through a release pull request, then gets the pull request rule
  and tag protection; its floating major tag moves as an exception
- [ ] refactor: addlicense generates its npm wrapper and WinGet manifests at release
- [ ] chore: bioforge brought to the fleet norms, its dependency alerts fixed (ADR 0015)
- [ ] docs: Pages sites for ship-it, kiwa and addlicense, built from their `docs/` (ADR 0017)
- [ ] ci: `reuse lint` in every repository (REUSE.toml, as utils ADR 0017)
- [ ] feat: profile README generated from the inventory between markers, the hand-written part kept
- [ ] feat: `iac` uses ship-it, actionshelf, addlicense and kiwa itself

**Exit:** every managed repository passes `ship sync --dry-run` and `actionshelf check`.

## v0.5.0: Policy and drift

- [ ] feat: every repository declares its `reason` (ADR 0015), refused by policy when missing
- [ ] feat: `request:decommission` form: backup release, removal pull request, policy-gated destroy (ADR 0013)
- [ ] feat: nightly drift and conformance, weekly health issue
- [ ] refactor: ship-it subcommands (request validation, commit check, health) replace `scripts/`

**Exit:** a forbidden change is refused by policy in CI, and drift opens an issue.

## v0.6.0: Golden path

- [ ] refactor: one YAML file per repository in `repositories/`, validated by utils' schema (ADR 0009)
- [ ] feat: `templates` repository with Copier: CLI (Go, Rust), library, app and web (TypeScript), desktop
  (.NET), mobile, GitHub Action, workflows
- [ ] feat: request form → App-opened pull request → repository, `copier copy`, actionshelf sync, ship
  sync, first pull request
- [ ] feat: template CI renders every stack × kind; fleet `copier update` job
- [ ] feat: README badges generated from the declared channels, only those backed by a live check

**Exit:** a new project is created from a form, fully automatically, and its first pull request is green.

## v0.7.0: Trusted publishing

- [ ] feat: npm, crates.io, PyPI trusted publishing; NPM and dispatch tokens deleted (ADR 0005)
- [ ] feat: every repository releases with `ship release` (release PR, changelog, tag)
- [ ] feat: the GitHub repository module moves to its own `terraform-github-repository` repository,
  published on the OpenTofu and Terraform registries; iac consumes it by version

**Exit:** no long-lived token remains outside `secrets/inventory.yaml`.

## v1.0.0: Agents and evidence

- [ ] feat: `AGENTS.md`, ship MCP and kiwa contract, guardrail test (ADR 0010)
- [ ] feat: evidence page with drift, policies, conformance, supply chain and DORA (ADR 0011)
- [ ] feat: cosign-signed Flux artifact, refused when unsigned (ADR 0008)

**Exit:** every README claim links to the check that proves it.

## After 1.0: Kubernetes next

- [ ] feat: Talos in Docker with Cilium and default deny in CI (ADR 0012)
- [ ] feat: LGTM and OpenTelemetry, light profile
