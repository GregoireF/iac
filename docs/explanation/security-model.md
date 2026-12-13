# Security model

Who can change what, with which credentials, and what stops a bad change.

```mermaid
flowchart LR
  you(["Maintainer<br/>SSH-signed commits"]) --> gh["GitHub<br/>ruleset on main: PR only, no bypass"]
  bots(["Renovate · Dependabot<br/>7-day cooldown"]) --> gh
  gh --> ci["Actions<br/>least-privilege jobs"]
  ci -- "reviewed plan" --> tofu["OpenTofu"]
  tofu -- "GitHub App<br/>short-lived token" --> repos[("Managed repositories")]
  sec["zizmor · Scorecard · Trivy · Checkov<br/>dependency review · OPA"] -.-> ci
```

## Controls

| Area | Control | Where |
|---|---|---|
| Identity | Commits SSH-signed and signed off by one accountable author; co-author and generated-by trailers rejected | commit-msg hook, `commit-policy.yml`, [ADR 0002](../adr/0002-solo-flow.md) |
| Branch | `main`: pull requests only, required checks, no deletion, no force push, no admin bypass by default | `modules/github/repository` |
| Repositories | Secret scanning with push protection on public repositories, vulnerability alerts, Dependabot security updates | `modules/github/repository` (tested) |
| GitHub API | GitHub App with scoped permissions and short-lived tokens | `terraform/github/providers.tf`, [ADR 0005](../adr/0005-identity.md) |
| State and secrets | State and plans encrypted by OpenTofu (`enforced`) on the `tfstate` branch; secrets in SOPS files, encrypted to the owner and CI age keys, written to repositories by OpenTofu only | [ADR 0003](../adr/0003-state-encrypted-in-git.md), [ADR 0004](../adr/0004-secrets-sops-age.md) |
| Workflows | Actions pinned by SHA, read-only permissions by default, no persisted checkout credentials, no template injection, explicit secrets | zizmor, actionlint |
| Dependencies | Vulnerable additions blocked at moderate severity; updates after a 7-day cooldown | `dependency-review.yml`, Renovate, Dependabot |
| Downloads | Every tool verified against its vendor checksum (aqua registry), recorded in `mise.lock`; images pinned by digest | `mise.toml`, `mise.lock` |
| Infrastructure code | Trivy and Checkov on every pull request; OPA rules against destructive plans | `ci.yml`, [Policies](../reference/policies.md) |
| Cluster | Pod Security labels on every namespace (`restricted` for apps); pinned chart sources | Kyverno |
| Posture | OpenSSF Scorecard on every push and weekly | `scorecard.yml` |

## What Scorecard keeps flagging

Five Scorecard checks stay below 10, and the repository cannot raise them by itself. Their alerts stay open
on purpose: each one is a fact about the project, not a defect to fix.

| Check | Why it stays | What would change it |
|---|---|---|
| Code-Review | One maintainer: no change has a second approver | A second maintainer |
| Branch-Protection | Required approvals, code owner review and last-push approval need a second person; with admin bypass off they would block every merge | A second maintainer. Requiring up-to-date branches is possible, at the cost of a rebase of every open Renovate pull request after each merge: the owner's call |
| Maintained | The repository is younger than 90 days | Time: it clears itself on 12 March 2027 |
| Fuzzing | No code of the kinds Scorecard fuzzes (Go, Python, C, Rust libraries): HCL, Rego and YAML are checked by `tofu test`, `opa test` and the policies instead | Nothing to fuzz |
| CII-Best-Practices | The OpenSSF Best Practices badge is a self-assessment that only the owner can file | The owner registers the project at bestpractices.dev |

## Planned

| Phase | Control |
|---|---|
| 3 | Private vulnerability reporting on every public repository |
| 4 | Policy on the saved plan; only that plan is applied |
| 5 | Signed commits required by the ruleset |
| 7 | Trusted publishing everywhere; no long-lived token outside the credential inventory |
| 8 | Signed and attested dev container image and Flux artifact, refused when unsigned ([ADR 0008](../adr/0008-supply-chain.md)) |

Report a vulnerability through the [security policy](../../.github/SECURITY.md).
