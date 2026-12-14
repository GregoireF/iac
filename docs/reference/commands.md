# Commands

Every command is a [mise task](https://mise.jdx.dev/tasks/), declared in [`mise.toml`](../../mise.toml)
with the tools it needs. Run them in the dev container, at the repository root.
`mise tasks` lists them; [kiwa](https://github.com/GregoireF/kiwa) finds them across every repository.

```mermaid
flowchart LR
  check["mise run check"] --> a["fmt:check · validate · lint · test · norms"]
  check --> b["policy · k8s"]
  check --> c["ansible:lint · gha · security"]
  all["mise run check:all"] --> check
  all --> up["up (k3d + Flux)"]
```

## Quality gates

| Task | What it runs | CI job |
|---|---|---|
| `check` | Every gate below except the docs and the cluster run | all of `ci.yml`, `zizmor.yml` |
| `check:all` | `check`, then `up` | + `k8s-e2e.yml` |
| `fmt:check` | `tofu fmt -check` on `terraform/` and `modules/` | `opentofu` |
| `validate` | `tofu init -backend=false` and `tofu validate` in every stack | `opentofu` |
| `lint` | tflint in every stack | `opentofu` |
| `test` | `tofu test` for every module with tests (mocked provider, no API call) | `opentofu` |
| `norms` | `cue vet` of the vendored `norms.json` against utils' schema | `opentofu` |
| `policy` | `opa test policies/opentofu` | `policy` |
| `k8s` | `scripts/check-manifests.sh`: render overlays, kubeconform, Kyverno | `policy` |
| `ansible:lint` | ansible-lint, production profile | `ansible` |
| `gha` | actionlint and zizmor on `.github/workflows` | `zizmor.yml` |
| `security` | Trivy (HIGH, CRITICAL) and Checkov | `security` |
| `docs:lint` | `scripts/check-docs.sh`: markdownlint, typos, lychee, Mermaid rendering | `docs` |
| `docs:check` | Fails when a module README differs from terraform-docs output | `opentofu` |
| `docker:lint` | hadolint and BuildKit checks on the dev container Dockerfile | — |
| `commits [base]` | Commit policy on every commit since `base` (default `origin/main`) | `commit-policy.yml` |

## Changes

| Task | Effect |
|---|---|
| `fmt` | Formats every HCL file in place |
| `docs` | Writes the module READMEs with terraform-docs |
| `sbom [output] [version]` | Writes a CycloneDX SBOM (default `sbom.cdx.json`): Python tool locks, `mise.lock` tools, OpenTofu providers, Flux charts; each release attaches one |
| `plan [stack]` | Plans `terraform/<stack>` (default `github`) against its encrypted state, then checks the saved plan with the OPA rules; reads the account with your `gh` login, changes nothing |
| `request <issue>` | Turns a `request:ready` issue into a signed commit and a pull request ([self-service](../how-to/self-service.md)); ship-it takes this over in phase 3 |

`apply [stack]` exists for CI only and refuses to run elsewhere: applies run from `main`, on the plan file
the policies checked ([ADR 0003](../adr/0003-state-encrypted-in-git.md), [ADR 0007](../adr/0007-policy-as-code.md)).

## Environment

| Task | Effect |
|---|---|
| `setup` | Installs the tools and the git hooks (pre-commit, commit-msg); the dev container runs it on creation |
| `up` | Creates the k3d cluster and registry if missing, installs Flux, pushes `kubernetes/`, waits for Ready |
| `down` | Deletes the cluster and the registry |
| `devcontainer:build` | Builds the dev container image locally |

## Commits

Commits are written with [ship-it](https://github.com/GregoireF/ship-it) (`ship`), which reads
[`.github/ship.json`](../../.github/ship.json): types and lengths from utils' norms, signed, signed off.
