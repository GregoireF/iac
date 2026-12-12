# Architecture

> One maintainer, zero budget, everything reproducible from this repository.
> Decisions: [ADRs](../adr/README.md) · Plan: [roadmap](../../ROADMAP.md)

## The big picture

Solid lines exist today; dashed boxes are planned.

```mermaid
flowchart LR
  subgraph dc["Dev container: tools from mise.toml"]
    tools["tofu · tflint · opa · kyverno · kubeconform · cue<br/>trivy · checkov · zizmor · ship · kiwa"]
    subgraph k3d["k3d cluster 'iac': k3s + Traefik"]
      flux["Flux controllers"]
      apps["infrastructure → apps<br/>(podinfo)"]
      obs["LGTM + OpenTelemetry"]:::planned
    end
    registry[("k3d registry<br/>localhost:5001")]
  end
  subgraph gh["GitHub: free for public repositories"]
    ci["Actions<br/>ci · plan · k8s-e2e · zizmor"]
    repos["Every repository<br/>of the account"]
    shelf["actionshelf-catalog<br/>shared workflows"]:::planned
    tpl["templates<br/>Copier, day 0"]:::planned
  end
  utils["utils<br/>norms as data"]
  talos["Talos + Cilium<br/>in Docker, in CI"]:::planned
  tools -- "flux push artifact" --> registry --> flux --> apps
  ci -- "same playbook" --> k3d
  ci -- "reviewed plan → apply" --> repos
  utils -- "norms.json" --> ci
  shelf -.-> repos
  tpl -.-> repos
  ci -.-> talos
  classDef planned stroke-dasharray: 5 5,opacity:0.7
```

## Layers

| Layer | Path | Tooling | Tested by |
|---|---|---|---|
| Environment | `.devcontainer/`, `mise.toml` | Dev Containers, mise (aqua, checksum-verified) | image built in CI, `mise run check` inside it |
| GitHub as code | `terraform/github`, `modules/github/repository` | OpenTofu 1.13, `integrations/github` 6.13 | `tofu test` (mocked provider), tflint, OPA rules |
| Norms | `modules/github/repository/norms.json` | CUE schema from utils | `mise run norms` |
| State and secrets | `.state/` (`tfstate` branch), `secrets/` | OpenTofu state encryption, SOPS + age ([ADR 0003](../adr/0003-state-encrypted-in-git.md), [ADR 0004](../adr/0004-secrets-sops-age.md)) | `enforced` encryption, OPA rules on every plan |
| Kubernetes | `kubernetes/` (Flux layout) | k3d/k3s, Flux 2.10 (OCI artifacts) | `k8s-e2e`: cluster and Flux Ready in CI |
| Policies | `policies/opentofu`, `policies/kubernetes` | OPA (Rego v1), Kyverno 1.20 CEL, kubeconform | `opa test`, rendered overlays |
| CI hygiene | `.github/workflows` | zizmor, actionlint, dependency review, commit policy | themselves |
| Docs | `docs/`, every `README.md` | Mermaid, markdownlint, typos, lychee | `mise run docs:lint` |

## How the account is split

`iac` holds the administration credentials and nothing else ships from it. Norms live in utils, shared
workflows in actionshelf-catalog, day-0 project files in templates, and each product in its own repository.
The rule behind each split is in [ADR 0015](../adr/0015-fleet-topology.md); which tool owns which concern is
in [ADR 0006](../adr/0006-fleet-conventions.md).

## Principles

1. **Same steps everywhere.** CI runs the tasks you run in the dev container. A check that exists only in CI is a bug.
2. **Pinned and verified.** Every tool is checked against its vendor checksum; images and actions are pinned by digest.
3. **Uncommitted changes are testable.** Flux reconciles `kubernetes/` from an OCI artifact pushed to the local
   registry, so a manifest change is proven on the cluster before any commit ([GitOps loop](gitops.md)).
4. **Protections are layered.** Modules protect themselves; policies re-check plans and manifests independently
   ([Policies](../reference/policies.md)).
5. **Local first, pay never.** Nothing runs on paid infrastructure; the target cluster (Talos) is rehearsed in CI.
