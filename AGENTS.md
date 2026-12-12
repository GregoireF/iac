# AGENTS.md

Instructions for coding agents working in this repository. People should start with
[README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md); the same rules apply to them.

## What this is

A one-maintainer platform as code: OpenTofu governs the GitHub account, Flux reconciles a Kubernetes cluster,
OPA and Kyverno gate changes. Decisions are in [docs/adr/](docs/adr/README.md); the plan is [ROADMAP.md](ROADMAP.md).

## Environment and commands

- Work inside the dev container. Every tool and version comes from `mise.toml`.
- `mise tasks` lists every command. Before proposing a change, run `mise run check`; for docs, `mise run docs:lint`.
- Never run `tofu apply`. Applies happen in CI from the reviewed plan. `mise run plan <stack>` is read-only.
- Do not add scripts for operations. An operation is code, a self-service issue form, a `run:*` label or a
  scheduled workflow ([ADR 0013](docs/adr/0013-self-service.md)).

## Layout

```text
terraform/<stack>/          one OpenTofu root module per provider
modules/<provider>/<name>/  reusable modules, with tests/ and a generated README
kubernetes/                 Flux layout: clusters/, infrastructure/, apps/
policies/                   OPA (plans) and Kyverno (manifests)
ansible/                    cluster bootstrap only
.devcontainer/              the development environment
```

## OpenTofu

- `tofu`, never `terraform`. `required_version = ">= 1.13"`; providers with `~>`.
- Lock files for `linux_amd64`, `linux_arm64`, `darwin_arm64`, `windows_amd64`; none in `modules/`.
- `for_each` over `count` for named resources; `prevent_destroy` on what is catastrophic to lose.
- Values that encode a norm (commit pattern, labels) are read from `norms.json`, never copied.
- Every module change comes with a `tofu test` case using `mock_provider`. Run `mise run docs` after
  changing variables or outputs.

## GitHub Actions

- Actions pinned by full commit SHA with a version comment; `persist-credentials: false`.
- Expressions reach shells through `env:`; least-privilege `permissions`; explicit secrets, never `inherit`.
- Tools through `jdx/mise-action` and `mise run <task>`, so CI matches the dev container.

## Security

- Never commit secrets, keys or `.tfvars`. Secrets are SOPS files encrypted with age; never print a value.
- Public repositories are public: check `visibility` in every plan you propose.
- Destroying a repository is only possible through the decommission flow ([ADR 0007](docs/adr/0007-policy-as-code.md)).

## Commits

- Use `ship` ([`.github/ship.json`](.github/ship.json)): Conventional Commits, subject 50 characters at most.
- Short, readable messages: a subject, and a body only for the reason.
- SSH-signed and signed off by the maintainer. No `Co-authored-by`, `Generated-by` or `Assisted-by`
  trailer, and no "generated with" footer: the hooks and `commit-policy.yml` reject them.
