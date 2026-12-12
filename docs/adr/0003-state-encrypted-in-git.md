# ADR 0003 — OpenTofu state and plans encrypted, stored in this repository

- Status: accepted (2026-12-10)
- Replaces: HCP Terraform workspaces `github` and `doppler`

## Context

- HCP Terraform's legacy free plan ended on 2026-03-31; the free tier left is capped at 500 managed resources
  and one concurrent run, and it is an external account holding our credentials.
- Budget is zero. A cloud bucket needs a payment method; forks of OpenTofu with an OCI state backend are
  community projects without an audit.
- OpenTofu encrypts state and plans natively ([state encryption](https://opentofu.org/docs/language/state/encryption)).

## Decision

1. Every stack uses the `local` backend; its state file is encrypted by OpenTofu with `pbkdf2` + `aes_gcm`,
   **plans included**, with `enforced = true` so an unencrypted write fails.
2. The passphrase is a SOPS secret (`secrets/state.sops.yaml`, [ADR 0004](0004-secrets-sops-age.md)); the
   wrapper passes it as `TF_VAR_state_passphrase` through `sops exec-env`, so it never touches disk in clear.
3. State files live on an orphan branch **`tfstate`**, checked out as a git worktree in `.state/`. CI commits
   them back through the GitHub API, which signs the commit (`tfstate` only).
4. **Locking**: one Actions `concurrency` group, `tofu-state`, shared by every job that writes state. After
   publication, applies run in CI only; locally, plans only.
5. **Apply what was reviewed**: CI saves the encrypted plan, checks it with Conftest ([ADR 0007](0007-policy-as-code.md)),
   and applies that exact plan file.
6. **Rotation**: a new passphrase is added as the primary key with the old one as `fallback`; one apply
   re-encrypts, then the fallback is removed.
7. **Adoption** (2026-12-12): the HCP states are not exported. The new state starts empty and adopts the
   account with `import` blocks, read from the GitHub API; the first plan must show nothing to destroy
   ([switch-over](../how-to/switch-over.md)). Nothing of the old state is worth carrying: it held labels,
   which leave OpenTofu ([ADR 0006](0006-fleet-conventions.md)), and resources of deleted repositories.

## Consequences

- No external account, no resource cap, full history of the state in git.
- Losing both age private keys loses the state: the owner key is backed up offline ([ADR 0013](0013-self-service.md)).
- A state file is readable only with the passphrase; a leak of the `tfstate` branch alone reveals nothing.
