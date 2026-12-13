# iac

> A one-person platform, fully as code. OpenTofu governs every GitHub repository of the account,
> Flux reconciles a Kubernetes cluster, and policy gates every change. It runs on the maintainer's own
> open-source tools, costs nothing, and proves each claim in CI.

[![ci](https://github.com/GregoireF/iac/actions/workflows/ci.yml/badge.svg)](https://github.com/GregoireF/iac/actions/workflows/ci.yml)
[![k8s-e2e](https://github.com/GregoireF/iac/actions/workflows/k8s-e2e.yml/badge.svg)](https://github.com/GregoireF/iac/actions/workflows/k8s-e2e.yml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/GregoireF/iac/badge)](https://securityscorecards.dev/viewer/?uri=github.com/GregoireF/iac)
[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/GregoireF/iac)

## Why

I clicked through the same settings in every repository and found them slightly different each time.
Now they are declared once, tested, reviewed as a plan, and applied by CI. The repository is also how I
learn platform engineering on something real, and how I show the way I work: decisions written down, tests
before claims, security by default.

## What it does

- **GitHub as code.** One tested OpenTofu module defines every repository: settings, rulesets, environments
  and secrets. New repositories are safe by default: pull requests only, no admin bypass, secret push
  protection, Dependabot security updates.
- **Norms as data.** The commit pattern, labels and Dependabot policy are read from
  [utils](https://github.com/GregoireF/utils), never copied by hand.
- **Policy on the real plan.** OPA refuses destructive plans; Kyverno and kubeconform check every manifest.
- **GitOps cluster.** k3d with Flux reconciles `kubernetes/` pushed as an OCI artifact, locally and in CI.
- **One environment.** A dev container built from `mise.toml` gives the same tools, same versions, as CI.
- **Self-service.** Issue forms and `run:*` labels drive the platform; there is no operator script.

```mermaid
flowchart LR
  dev(["Maintainer"]) -->|"mise run check"| dc["Dev container<br/>tools from mise.toml"]
  dev -->|"signed commit · pull request"| gh["GitHub"]
  forms(["Issue forms · run:* labels"]) --> gh
  gh --> ci{"ci passed<br/>tests · policy · security · docs"}
  ci -->|"reviewed plan → apply"| repos[("Every repository<br/>of the account")]
  ci -->|"k3d + Flux"| cluster["Kubernetes"]
  bots(["Renovate · Dependabot"]) -->|"weekly, 7-day cooldown"| gh
```

## Quick start

Open the repository in its dev container (VS Code: **Reopen in Container**, or GitHub Codespaces), then:

```bash
mise tasks        # every command, with its description
mise run check    # every gate CI runs on a pull request
mise run up       # k3d cluster + Flux, reconciles kubernetes/
```

Full walkthrough: [Getting started](docs/tutorials/getting-started.md).

## Built with

| Concern | Tools |
|---|---|
| Infrastructure as code | [OpenTofu](https://opentofu.org) 1.13, `integrations/github` 6.13, `tofu test` |
| Environment | [mise](https://mise.jdx.dev) (pinned, checksum-verified tools), [Dev Containers](https://containers.dev) |
| Kubernetes and GitOps | [k3d](https://k3d.io), [Flux](https://fluxcd.io) 2.10 (OCI artifacts), Helm 4, Ansible for the bootstrap |
| Policy as code | [OPA](https://www.openpolicyagent.org) (Rego v1), [Kyverno](https://kyverno.io) 1.20 (CEL), [kubeconform](https://github.com/yannh/kubeconform), [CUE](https://cuelang.org) |
| Supply chain | [zizmor](https://docs.zizmor.sh), actionlint, Trivy, Checkov, hadolint, OpenSSF Scorecard, SSH-signed commits |
| Own tools | [ship-it](https://github.com/GregoireF/ship-it) (commits, labels, roadmap, releases), [kiwa](https://github.com/GregoireF/kiwa) (tasks), [addlicense](https://github.com/GregoireF/addlicense) (headers), actionshelf (shared workflows) |

## Documentation

Organised with [Diátaxis](https://diataxis.fr): [docs/README.md](docs/README.md).

| | |
|---|---|
| **Learn** | [Getting started](docs/tutorials/getting-started.md) |
| **Do** | [Self-service](docs/how-to/self-service.md) · [Add a repository](docs/how-to/add-a-repository.md) · [Change Kubernetes manifests](docs/how-to/change-kubernetes-manifests.md) · [Update dependencies](docs/how-to/update-dependencies.md) · [Troubleshooting](docs/how-to/troubleshooting.md) |
| **Look up** | [Commands](docs/reference/commands.md) · [Workflows](docs/reference/workflows.md) · [Toolchain](docs/reference/toolchain.md) · [Policies](docs/reference/policies.md) · [Layout](docs/reference/layout.md) · [Module](modules/github/repository/README.md) |
| **Understand** | [Architecture](docs/explanation/architecture.md) · [Security model](docs/explanation/security-model.md) · [Decisions](docs/adr/README.md) · [Roadmap](ROADMAP.md) |

## Principles

1. **Same steps everywhere.** A check that only exists in CI is a bug.
2. **Pinned and verified.** Tools checked against vendor checksums, images and actions pinned by digest.
3. **Every commit is accountable.** SSH-signed, by one human author or the platform's GitHub App.
4. **Nothing by hand.** Every change is code, a self-service request or a scheduled workflow
   ([ADR 0013](docs/adr/0013-self-service.md)).
5. **Zero budget.** Free services only; the state and the secrets live in this repository, encrypted
   ([ADR 0003](docs/adr/0003-state-encrypted-in-git.md), [ADR 0004](docs/adr/0004-secrets-sops-age.md)).

## Contributing and security

[CONTRIBUTING.md](CONTRIBUTING.md) · [Security policy](.github/SECURITY.md)

## License

[Apache-2.0](LICENSE)
