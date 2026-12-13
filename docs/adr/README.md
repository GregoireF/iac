# Architecture decision records

Short records of the decisions that shape the platform, in the format popularised by
[Michael Nygard](https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions): context, decision, consequences.

| ADR | Title |
|---|---|
| [0001](0001-repository-layout.md) | Repository layout: split only when a rule says so |
| [0002](0002-solo-flow.md) | Solo flow: local first, one signed author, ship-it conventions |
| [0003](0003-state-encrypted-in-git.md) | OpenTofu state and plans encrypted, stored in this repository |
| [0004](0004-secrets-sops-age.md) | SOPS + age is the only source of secrets |
| [0005](0005-identity.md) | Identity: trusted publishing and short-lived tokens, everywhere they exist |
| [0006](0006-fleet-conventions.md) | Fleet conventions: each tool owns one concern |
| [0007](0007-policy-as-code.md) | Policy as code on the real plan |
| [0008](0008-supply-chain.md) | Supply chain: pinned, verified, signed, attested |
| [0009](0009-golden-path.md) | Golden path: Copier templates, utils norms, one automated path |
| [0010](0010-agent-operable.md) | An agent-operable platform, with guardrails that are tested |
| [0011](0011-evidence.md) | Every claim is proven: the evidence page |
| [0012](0012-kubernetes.md) | Kubernetes: k3d and Flux now, Talos and Cilium next |
| [0013](0013-self-service.md) | Every operation is code, a self-service request or a scheduled workflow |
| [0014](0014-dev-environment.md) | One development environment: a dev container built from `mise.toml` |
| [0015](0015-fleet-topology.md) | Fleet topology: one repository per release identity |
| [0016](0016-fleet-baseline.md) | Fleet baseline: what every repository has, and who writes it |
| [0017](0017-documentation.md) | Documentation: Markdown in the repository, Pages for products, no wikis |

New record: copy the closest one, number it, link it here.
