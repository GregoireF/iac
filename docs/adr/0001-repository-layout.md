# ADR 0001 — Repository layout: split only when a rule says so

- Status: accepted (2026-12-10)
- Supersedes: the 2026-11-20 version (the `workflows` repository it planned is now actionshelf, [ADR 0006](0006-fleet-conventions.md))

## Context

One maintainer, zero budget. Every extra repository costs its own CI, updates, releases, labels and
rulesets. The platform must still be split where a boundary really exists.

## Decision

A concern gets its own repository only if at least one of these holds:

1. **Independent consumers** pin it to a version that must not move with everything else.
2. **A different security boundary**: it needs credentials the rest must not have.
3. **A different release cadence** that would spam the other repository's tags.

Otherwise it stays in `iac`.

| Concern | Where | Rule |
|---|---|---|
| OpenTofu stacks and modules, encrypted secrets and state, policies, Ansible, Kubernetes, docs | `iac` | none: one platform, changed and tested together |
| Reusable workflows and their catalog | `actionshelf-catalog` (driven by `actionshelf`) | 1, 3 |
| Norms and shared configs | `utils` | 1, 3: every repository pins a norms version |
| Project templates (Copier) | `templates` ([ADR 0009](0009-golden-path.md)) | 1, 3: every project pins a template version |
| Published OpenTofu modules | one `terraform-<provider>-<name>` repository each, only once published | 1: registries require that name |
| Default community files | `.github` | GitHub reads them from there |

## Layout of `iac`

| Path | Content |
|---|---|
| `terraform/<stack>/` | one OpenTofu root module per provider (`github` today) |
| `repositories/` | one YAML file per managed repository, read by `terraform/github` ([ADR 0009](0009-golden-path.md)) |
| `modules/<provider>/<name>/` | modules, consumed by relative path |
| `secrets/` | SOPS files, encrypted to age recipients ([ADR 0004](0004-secrets-sops-age.md)) |
| `policies/` | OPA (plans) and Kyverno (manifests) |
| `ansible/`, `kubernetes/` | cluster bootstrap, Flux tree |
| `mise.toml` | every tool pin and task, for the dev container and CI |
| `docs/` | Diátaxis docs and these records |

The encrypted state does not live on `main`: it lives on the `tfstate` branch ([ADR 0003](0003-state-encrypted-in-git.md)).

## Consequences

- `iac` remains the single place to change the platform, and `mise run check` proves a change before it is pushed.
- `iac` creates and governs every other repository, its own tooling included.
