# scripts

Checks shared by mise tasks, git hooks and CI, so a check behaves the same in all three places.
They are not operator scripts: operations go through code, issue forms, labels or scheduled workflows
([ADR 0013](../docs/adr/0013-self-service.md)). Each one is due to move into ship-it or actionshelf
([roadmap](../ROADMAP.md), phase 3).

| Script | Used by | Does |
|---|---|---|
| `check-commit-msg.sh` | commit-msg hook, `mise run commits`, `commit-policy.yml` | Conventional Commits header from utils' norms; rejects co-author and generated-by trailers; requires the author's own `Signed-off-by` |
| `check-manifests.sh` | `mise run k8s`, `ci.yml` | renders the deployed overlays, kubeconform (with Flux CRDs), Kyverno |
| `check-docs.sh` | `mise run docs:lint`, `ci.yml` | markdownlint, typos, lychee, renders every Mermaid block |
| `terraform-docs.sh` | pre-commit hook, `mise run docs` | injects terraform-docs into every module README |
| `sbom.sh` | `mise run sbom`, `release.yml` | CycloneDX SBOM: Trivy's view of the tree, plus the tools of `mise.lock`, the OpenTofu providers and the Flux charts, which Trivy does not read |
| `request.py` | `requests.yml`, `request.sh` | parses and validates a request form, applies it to the working tree (standard library only) |
| `request.sh` | `mise run request <n>` | re-validates a `request:ready` issue on a branch from `origin/main`, signed commit, pull request |

Shell scripts are committed with the executable bit (`git update-index --chmod=+x`) and pass shellcheck.
