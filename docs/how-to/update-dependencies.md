# Handle dependency updates

Two bots share the work, each where it is strongest, both after a **7-day cooldown** (a release must be a week
old before it is proposed):

- **Renovate**: tools in `mise.toml`, the dev container base image and features, image digests in Ansible and
  `kubernetes/`, Flux charts.
- **Dependabot**: GitHub Actions and OpenTofu providers, configured by actionshelf from utils' policy.

```mermaid
flowchart LR
  r["Renovate · weekly"] -->|"minor · patch · digest"| g["One grouped PR<br/>mise lock run after the bump"]
  r -->|"major"| m["One PR each<br/>label: kind/breaking"]
  d["Dependabot"] -->|"actions · providers"| dp["PRs"]
  g & dp --> ci{"ci passed?"}
  ci -- yes --> auto["Auto-merged<br/>(patch, minor)"]
  ci -- no --> fix["You fix or close it"]
  m --> you["You review"]
```

## What you do

| PR | Action |
|---|---|
| Grouped non-major update | Nothing when green. When red, open the failing job: the task name says which tool broke. |
| Major update | Read the release notes linked in the PR, run `mise run check` on the branch, merge. |
| Dependabot (actions, providers) | Patch and minor merge themselves when green; majors wait for you. |

## How versions are found

- `mise.toml` is read by Renovate's mise manager; a post-upgrade task runs
  `mise lock --platform linux-x64,linux-arm64,macos-arm64` so the lock file moves with the pin.
- Other pins carry a `# renovate: datasource=… depName=…` comment or an `image:tag@sha256:…` reference;
  the patterns live in `renovate.json` (`customManagers`).

To see what Renovate extracts after changing a pattern:

```bash
LOG_LEVEL=warn npx -y -p node@24 -p renovate -- \
  renovate --platform=local --dry-run=extract --report-type=file --report-path=/tmp/renovate.json
```

## The Dependency Dashboard

Renovate keeps one issue, *Dependency Dashboard*, listing pending and ignored updates. Tick a box to force a PR.
