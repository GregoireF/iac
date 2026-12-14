# Toolchain and pins

Each version is pinned in exactly one place and moved by Renovate or Dependabot after a 7-day cooldown
([update dependencies](../how-to/update-dependencies.md)). This page says where to look; the files hold the values.

```mermaid
flowchart LR
  subgraph sources["Where versions live"]
    mt["mise.toml + mise.lock"]
    df[".devcontainer/Dockerfile<br/>base image, mise"]
    dj[".devcontainer/devcontainer.json<br/>features"]
    wf[".github/workflows/*.yml<br/>actions, mise"]
    k3d["ansible/roles/k3d_cluster/defaults"]
    tf["terraform/*/terraform.tf<br/>+ .terraform.lock.hcl"]
  end
  renovate(["Renovate"]) --> mt & df & dj & k3d
  dependabot(["Dependabot"]) --> wf & tf
  mt --> dc["Dev container"] & ci["CI (mise-action)"]
  k3d --> cluster["k3s node image"]
```

## Tools: `mise.toml`

Every CLI is declared once, in [`mise.toml`](../../mise.toml), and used by the dev container, CI and
pre-commit alike.

| Backend | Tools | Verification |
|---|---|---|
| `aqua` | OpenTofu, rage, OPA, Kyverno, kubectl, Flux, hadolint, typos, lychee, uv | checksums (and signatures where the vendor publishes them) from the aqua registry, recorded in `mise.lock` |
| `go` (built from source) | tflint, terraform-docs, sops, kubeconform, CUE, k3d, Helm, Trivy, actionlint, gh, addlicense | `go install` of the pinned module version with the pinned Go; every module is checked against the Go checksum database |
| `pipx` (through uv) | zizmor, Checkov, ansible-core, ansible-lint, Copier, pre-commit | exact version; the full dependency graph is locked in `.mise/locks/`, resolved for the pinned Python only (`python` option) |
| `github` | ship-it, kiwa | release asset checksum, recorded in `mise.lock` |
| `core` | Python, Go | Python 3.13 like utils, at its latest patch; every `pipx` tool is locked for it. Go at its latest patch, for the `go` tools |

Two tools were replaced to shrink what Trivy finds in the dev container. `rage`, the Rust implementation
of age, makes the keys (`rage-keygen --pq=false`, the classic X25519 keys the SOPS files use): the age
binary carried 168 fixable findings from its Go build. `opa eval` checks the plans: Conftest only wrapped
OPA, and added its own Go dependencies.

Most Go tools are built from source (`go` backend) with the pinned Go, at its latest patch. A release binary
keeps the Go it was built with: the standard library flaws fixed since then stayed in it, and Trivy reported
each of them for each binary (actionlint 49, k3d 64, sops 51, addlicense 65). Built with the current Go, the
same versions carry none of those. OpenTofu, Kyverno, Flux and kubectl stay on `aqua`: their modules use
`replace` directives, which `go install` refuses. Built from source, Trivy and addlicense report `dev` as
their version; the version that matters is the one pinned here.

The dev container's Go binaries are judged by govulncheck (`mise run audit:go`), not by Trivy. Trivy matches
versions: a module that has a flaw is reported, whether or not the binary calls the flawed code. govulncheck
reads the symbols linked into each binary and reports only a flaw whose code is there to be called: 90 for
the 28 Go binaries, where Trivy counted 135. Its SARIF goes to the Security tab as `govulncheck-devcontainer`;
Trivy skips the binaries it lists, and keeps the Debian and Python packages and the binaries that are not Go.`mise.lock` covers `linux-x64`, `linux-arm64` and `macos-arm64`. A version change without a lock change
fails `mise install --locked`; Renovate runs `mise lock` after each bump.

## Images and features

| Item | Where | Pin |
|---|---|---|
| `debian:trixie-slim` | `.devcontainer/Dockerfile` | tag + digest |
| mise | `.devcontainer/Dockerfile`, `ci.yml` | exact version |
| `docker-in-docker` feature | `.devcontainer/devcontainer.json` | digest |
| `rancher/k3s` | k3d node image | tag + digest |
| `davidanson/markdownlint-cli2`, `minlag/mermaid-cli` | `scripts/check-docs.sh` | tag + digest |

## OpenTofu

| Item | Where |
|---|---|
| OpenTofu | `mise.toml`; stacks and modules require `>=` the same minor |
| Providers | `terraform/*/terraform.tf` (`~>`) and the lock files, hashed for `linux_amd64`, `linux_arm64`, `darwin_arm64`, `windows_amd64` |
| tflint ruleset | `.tflint.hcl` |
| Norms | `modules/github/repository/norms.json`, vendored from utils until utils is released |

## Actions

Every action is pinned by commit SHA with its version as a comment, and moved by Dependabot.
