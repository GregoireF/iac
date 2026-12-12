# terraform

OpenTofu root modules ("stacks"). Each stack has its own encrypted state on the `tfstate` branch
([ADR 0003](../docs/adr/0003-state-encrypted-in-git.md)) and its own plan and apply workflows.

```mermaid
flowchart LR
  sops[("secrets/github.sops.yaml")] --> github
  github["github stack<br/>repos.tf → modules/github/repository<br/>secrets · Actions variables"] --> gh[("the account's repositories")]
  github <--> state[("tfstate branch<br/>encrypted state")]
```

| Stack | Manages | Workflows |
|---|---|---|
| `github/` | every repository of the account through [`modules/github/repository`](../modules/github/repository/README.md): settings, rulesets, environments, Actions secrets and variables | `tofu-github-plan.yml`, `tofu-github-apply.yml` |

`mise run plan` plans a stack and checks the plan with the OPA rules; applies run in CI only, from `main`.

Guides: [add a repository](../docs/how-to/add-a-repository.md) · [add a stack](../docs/how-to/add-a-provider-stack.md) · [switch over](../docs/how-to/switch-over.md).
