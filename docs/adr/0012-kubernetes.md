# ADR 0012 — Kubernetes: k3d and Flux now, Talos and Cilium next

- Status: accepted (2026-12-10)
- Keeps: roadmap decisions D4, D5, D11, D12, D13, D21, D22 of 2026-11-22

## Decision

- Now: k3d (k3s in Docker) locally and in CI; Flux reconciles `kubernetes/` from an OCI artifact, signed
  ([ADR 0008](0008-supply-chain.md)); SOPS secrets decrypted by Flux ([ADR 0004](0004-secrets-sops-age.md)).
- Next: Talos in Docker in CI with Cilium (CNI, network policies, Gateway API), default deny; then LGTM +
  OpenTelemetry with a light profile for the PC.
- No cloud cluster while the budget is zero; anything that must run 24/7 stays in GitHub Actions.
