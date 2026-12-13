# ADR 0007 — Policy as code on the real plan

- Status: accepted (2026-12-10)

## Context

The OPA rules were unit-tested but never evaluated against an actual plan, and the apply re-planned
instead of applying what was reviewed.

## Decision

- CI runs `tofu plan -out`, converts it with `tofu show -json`, and evaluates the policies on it with **OPA** (`opa eval`; Conftest until 2026-12, a wrapper
  that only added Go dependencies). A `deny` blocks
  the apply; a `warn` is posted in the pull request.
- Rules (`policies/opentofu`, Rego v1, each with tests):
  - a `github_repository` is destroyed only when `decommissioned.yaml` records it with its backup release
    ([ADR 0013](0013-self-service.md)); otherwise archive it;
  - every public, active repository keeps vulnerability alerts, a default-branch ruleset and no admin bypass;
  - no secret resource is destroyed without a matching entry removed from `secrets/inventory.yaml`;
  - every environment holding a secret restricts its deployment branches.
- Kubernetes manifests: kubeconform + Kyverno CEL policies on rendered overlays (unchanged).
- The apply job applies the saved plan file, never a new plan ([ADR 0003](0003-state-encrypted-in-git.md)).

## Consequences

- What was reviewed is what runs; policies are proven on every plan, not only in unit tests.
