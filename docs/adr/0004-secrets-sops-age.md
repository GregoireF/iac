# ADR 0004 — SOPS + age is the only source of secrets

- Status: accepted (2026-12-10)
- Replaces: Doppler (projects `iac`, `utils`, `telly`) and HCP Terraform sensitive variables

## Context

Secrets were spread over Doppler, HCP workspace variables and GitHub, glued together by
`tfe_outputs` and a `curl` that re-enabled remote state sharing before every apply. Tokens were exported
`nonsensitive()`. Three places to leak, three to rotate, two paid-tier features out of reach.

## Decision

- Every secret is a value in a SOPS file under `secrets/`, encrypted to two age recipients: the **owner key**
  (maintainer, backed up offline) and the **CI key** (one GitHub Actions secret, `SOPS_AGE_KEY`).
  `.sops.yaml` holds the creation rules.
- OpenTofu reads them with the `carlpett/sops` provider and **distributes** them: GitHub Actions secrets and
  environment secrets of every repository are written by `terraform/github`, nowhere else. Where the provider
  offers write-only arguments, they are used so values stay out of state; the state is encrypted anyway
  ([ADR 0003](0003-state-encrypted-in-git.md)).
- Flux decrypts SOPS files in the cluster with its own age key.
- `secrets/inventory.yaml` (not secret) lists every credential: owner, scope, consumer, expiry, rotation
  command. A scheduled job opens an issue 30 days before an expiry ([ADR 0005](0005-identity.md)).
- Doppler is retired: telly's channel-list signing key becomes a secret of telly's `channels` environment,
  written from `secrets/telly.sops.yaml`.

## Consequences

- One place to read, rotate and audit secrets; secret changes go through a reviewed pull request
  (the diff shows which key changed, never its value).
- Re-encrypting to a new recipient is `sops updatekeys`, run in a pull request like any other change.
