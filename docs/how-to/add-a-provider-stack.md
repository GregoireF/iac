# Add a provider stack

A stack is one OpenTofu root module under `terraform/<name>/`, with its own state and its own plan and apply
workflows. Add one only when the split rule of [ADR 0001](../adr/0001-repository-layout.md) asks for it.

```mermaid
flowchart TB
  tf["terraform/&lt;name&gt;/<br/>terraform.tf · providers.tf · variables.tf · main.tf · outputs.tf"]
  plan[".github/workflows/tofu-&lt;name&gt;-plan.yml<br/>pull request → _tofu-plan.yml"]
  apply[".github/workflows/tofu-&lt;name&gt;-apply.yml<br/>push to main → _tofu-apply.yml, one at a time"]
  tf --> plan --> apply
```

## Steps

1. Copy `terraform/github/` as a starting point and keep only `terraform.tf`, `providers.tf` and `variables.tf`.
2. `terraform.tf`: `required_version = ">= 1.13"`, the provider with a `~>` constraint, the `local` backend
   at `../../.state/<name>.tfstate` and the same `encryption` block, `enforced` for state and plans
   ([ADR 0003](../adr/0003-state-encrypted-in-git.md)). Keep `variable "state_passphrase"` from `variables.tf`.
3. `providers.tf`: configure the provider. Credentials come from SOPS-encrypted files or short-lived tokens,
   never from plain files ([ADR 0004](../adr/0004-secrets-sops-age.md), [ADR 0005](../adr/0005-identity.md)).
4. Copy `tofu-github-plan.yml` and `tofu-github-apply.yml`, replace the stack name and the path filters. The
   apply keeps the `tofu-state` concurrency group: one writer of the state branch at a time.
5. Lock the providers for every supported platform:

   ```bash
   tofu -chdir=terraform/<name> init -backend=false
   tofu -chdir=terraform/<name> providers lock \
     -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64 -platform=windows_amd64
   ```

6. `mise run check` and `mise run plan <name>`, then a pull request: the plan and its policy check are
   posted as a comment.
