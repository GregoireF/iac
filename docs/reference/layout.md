# Repository layout

Why the repository is split this way: [ADR 0001](../adr/0001-repository-layout.md); why the account is
split this way: [ADR 0015](../adr/0015-fleet-topology.md).

```mermaid
mindmap
  root((iac))
    terraform
      github stack
    modules
      github/repository
    kubernetes
      clusters/local
      infrastructure
      apps
    policies
      opentofu
      kubernetes
    ansible
      cluster bootstrap
    .devcontainer
    docs
      adr
```

```text
.
├── .devcontainer/             the development environment (ADR 0014)
│   ├── Dockerfile             Debian + mise, every tool from mise.toml
│   └── devcontainer.json      VS Code and Codespaces settings
├── .github/
│   ├── workflows/             CI/CD (docs/reference/workflows.md)
│   ├── ISSUE_TEMPLATE/        self-service request forms
│   ├── actionshelf.yml        shared checks taken from actionshelf-catalog
│   ├── ship.json              commit and label conventions read by ship-it
│   └── SECURITY.md            security policy
├── ansible/                   cluster bootstrap only: k3d, Flux (ansible/README.md)
├── docs/                      tutorials, how-to, reference, explanation, ADRs
├── kubernetes/                Flux layout (kubernetes/README.md)
│   ├── clusters/local/        entry point: OCI source and Kustomizations
│   ├── infrastructure/        namespaces, controllers, policies
│   └── apps/                  workloads (podinfo demo)
├── modules/github/repository/ the module behind every repository: tests, norms, generated README
├── policies/                  OPA (plans) and Kyverno (manifests) (policies/README.md)
├── scripts/                   checks shared by mise tasks and CI (scripts/README.md)
├── secrets/                   SOPS files and the credential inventory (ADR 0004)
├── terraform/github/          the GitHub stack: repositories, rulesets, environments, secrets
├── mise.toml, mise.lock       every tool and task (docs/reference/commands.md)
├── renovate.json              updates of tools, images and digests
└── ROADMAP.md                 the plan, synced to milestones by ship-it
```

The encrypted state is not on `main`: it lives on the orphan `tfstate` branch, checked out in `.state/` by
`mise run plan` ([ADR 0003](../adr/0003-state-encrypted-in-git.md)).
