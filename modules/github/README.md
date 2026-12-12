# modules/github

OpenTofu modules for GitHub.

| Module | Purpose |
|---|---|
| [`repository`](repository/README.md) | One repository with its settings, default-branch and tag rulesets, environments, deploy keys and vulnerability alerts |

Consumed by `terraform/github/repos.tf` by relative path: a module change and its effect on the account
are reviewed in the same pull request, with the same plan.
