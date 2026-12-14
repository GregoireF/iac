# ADR 0008 — Supply chain: pinned, verified, signed, attested

- Status: accepted (2026-12-10)

## Decision

- **Pinned**: actions by commit SHA, images by digest, tools by version + vendor checksum, providers by lock
  file hashes for every platform.
- **Delayed**: a new upstream release waits 7 days before it is proposed (Dependabot `cooldown`, Renovate
  `minimumReleaseAge`), except security fixes.
- **Verified**: zizmor and actionlint on every workflow; OSPS Baseline via actionshelf; Trivy and Checkov on
  infrastructure code; dependency review on pull requests. In the dev container, Go binaries are judged by
  govulncheck on the code they call, the rest by Trivy; Go tools are built from source with the current Go.
- **Signed and attested**: the Kubernetes OCI artifact is signed with cosign (keyless) and Flux refuses an
  unsigned one; releases carry GitHub artifact attestations and an SBOM.
- **Measured**: OpenSSF Scorecard published for every public repository; target ≥ 9 for `iac`.

## Consequences

- `k8s-e2e` proves that Flux rejects an unsigned artifact.
- A flaw in a module that a Go tool links but never calls is not reported. A full Trivy scan (`trivy image`
  without `--skip-files`) still lists them on demand.
