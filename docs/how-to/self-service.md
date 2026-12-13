# Use the self-service forms and commands

Two entry points drive the platform without remembering any command: **request forms** (issues) for
changes, and **command labels** on pull requests for runs. Only the owner's issues and labels are acted upon;
visitors can read everything ([ADR 0013](../adr/0013-self-service.md)).

## Requests: from a form to a signed pull request

```mermaid
sequenceDiagram
  autonumber
  actor You
  participant I as Issue (request form)
  participant W as requests.yml
  participant L as mise run request
  participant P as Pull request
  You->>I: New issue → "Request: …" form
  I->>W: opened / edited
  W->>W: scripts/request.py validates, computes the change
  W-->>I: comment with the exact diff + label request:ready (or request:invalid)
  You->>L: mise run request N (dev container)
  L->>L: same script on a branch from origin/main
  L->>P: signed commit, push, pull request that closes the issue
  P-->>You: plan posted, merge when it is as expected
```

| Form | Changes | Result |
|---|---|---|
| **New repository** | `terraform/github/locals.tf`: a new entry with the standard settings | the repository is created on apply |
| **New app on the cluster** | `kubernetes/apps/base/<name>/` (OCIRepository + HelmRelease) and the local overlay | Flux deploys it; set the chart values for the restricted Pod Security Standard first |
| **Archive a repository** | `archived = true` on its entry | archived on apply, never deleted (OPA policy) |

Today the last step runs in the dev container, so the commit carries your signature. Once the platform's
GitHub App exists ([roadmap](../../ROADMAP.md), phases 2 and 6), a workflow opens the pull request itself with a
signed App commit, and this step disappears.

### Validation rules

The form is checked twice, by the workflow and again by `mise run request`, with the same `scripts/request.py`:
repository names and topics follow GitHub's rules, an app name is a DNS label, the chart is an `oci://` URL
with a semantic version, a repository must exist to be archived and must not exist to be created. Values
are escaped before they reach HCL.

### One-time setup

1. An SSH signing key: `git config --global gpg.format ssh`, `user.signingkey`, `commit.gpgsign true`. Add the
   public key on GitHub under **Settings → SSH and GPG keys**, type **Signing key**, and turn on vigilant mode.
2. In the dev container: `gh auth login` (HTTPS, browser).

## Command labels on pull requests

Add a label to a pull request; the label removes itself once the runs are dispatched on the PR branch.

| Label | Runs |
|---|---|
| `run:plan` | OpenTofu plans of every stack, posted on the pull request |
| `run:e2e` | `k8s-e2e.yml`: k3d and Flux end to end |
| `run:check` | `ci.yml` and `zizmor.yml` |
| `run:release` | `release.yml` on `main`: opens or refreshes the release pull request ([Release iac](release.md)) |

Labels rather than `/commands` in comments: only a privileged user can add a label, and `pull_request`
is a safe trigger, whereas zizmor flags `issue_comment` as a dangerous one
([zizmor: dangerous-triggers](https://docs.zizmor.sh/audits/#dangerous-triggers)).
