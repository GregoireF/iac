# Workflows

All workflows live in `.github/workflows/`. Every action is pinned by commit SHA, permissions are read-only
unless a job writes, and the directory is audited by zizmor and actionlint. Shared checks will come from
actionshelf-catalog after publication ([`.github/actionshelf.yml`](../../.github/actionshelf.yml)).

```mermaid
flowchart TB
  subgraph pr["Pull request"]
    direction LR
    p1["ci: opentofu · policy · ansible · security · docs"]
    p2["zizmor · commit-policy · dependency-review"]
    p3["tofu-*-plan · k8s-e2e"]
  end
  subgraph main["Push to main"]
    direction LR
    m1["tofu-*-apply · release"]
    m2["ci · k8s-e2e · scorecard"]
  end
  subgraph sched["Schedule"]
    s1["scorecard · stale"]
  end
  subgraph self["Self-service"]
    direction LR
    i1["requests (issue forms)"]
    i2["commands (run:* labels)"]
  end
  pr --> main
```

| Workflow | Triggers | What it does |
|---|---|---|
| `ci.yml` | pull request, push, manual | The `mise run` tasks of `mise run check`, in five jobs; `ci passed` fails unless every job succeeded, and is the required check |
| `zizmor.yml` | pull request, push, manual | zizmor (online audits) and actionlint |
| `commit-policy.yml` | pull request | `scripts/check-commit-msg.sh` on every commit of the pull request |
| `dependency-review.yml` | pull request | Fails on new dependencies with known vulnerabilities (moderate and above) |
| `tofu-github-plan.yml` | pull request (stack, policies, secrets), manual | Calls `_tofu-plan.yml`: `mise run plan github` (encrypted state, OPA rules on the saved plan), posted as a comment |
| `tofu-github-apply.yml` | push to `main` (same paths), manual | Calls `_tofu-apply.yml` in the `tofu-state` concurrency group: one writer of the state, never cancelled |
| `_tofu-plan.yml`, `_tofu-apply.yml` | `workflow_call` | Reusable plan and apply: App token per job, `SOPS_AGE_KEY`; the apply also takes the App's user access token, which creating a repository needs; the apply commits the encrypted state to `tfstate` through the API (signed), then turns on private vulnerability reporting and immutable releases on every repository that is not an archive or a fork |
| `k8s-e2e.yml` | pull request, push (kubernetes, ansible), manual | k3d cluster and Flux through `ansible/playbooks/cluster.yml`, waits for every Kustomization |
| `scorecard.yml` | push, weekly, manual | OpenSSF Scorecard, results in the Security tab |
| `requests.yml` | issue opened, edited, labelled (owner only) | Validates a request form with `scripts/request.py`, comments the exact change, labels `request:ready` or `request:invalid` |
| `commands.yml` | pull request labelled `run:*` (owner only) | Dispatches plans, the end-to-end run or every gate on the PR branch, or the release on `main`, then removes the label |
| `release.yml` | manual on `main` (`run:release`), push of `CHANGELOG.md` to `main` | `ship release plan`, then the App opens the release pull request with the notes in `CHANGELOG.md`; once merged, the `release` environment waits for the owner, then the tag and the GitHub release with the source archive and its CycloneDX SBOM, both attested ([Release iac](../how-to/release.md)) |
| `stale.yml` | weekly, manual | Marks and closes inactive issues and pull requests |
| `app-token-keepalive.yml` | monthly, manual | Exchanges the App's refresh token so it never lapses; fails when the owner must authorize the App again ([Authorize the App](../how-to/authorize-the-app.md)) |
| `credential-expiry.yml` | weekly, manual, inventory pull requests | Opens an issue 30 days before a credential of `secrets/inventory.yaml` expires; warns on an expiry that is not a date |

## Conventions

- Top-level permissions `{}` or `contents: read`; each job asks for what it writes.
- `actions/checkout` with `persist-credentials: false`, unless a job pushes.
- Tools come from `mise.toml` through `jdx/mise-action`, so CI and the dev container run the same versions.
- Secrets passed explicitly to reusable workflows, never `secrets: inherit`.
- Inputs and expressions reach shells through `env:`, never `${{ }}` inside `run:`.

## Planned changes

| Phase | Change |
|---|---|
| 4 | Nightly drift and conformance |
| 5 | `actionshelf sync` writes the shared workflows (zizmor, commit policy, dependency review, stale, scorecard); the ruleset requires `ci passed` and `gate` |
