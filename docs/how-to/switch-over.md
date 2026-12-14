# Switch over to the new iac

This runs once. The old `iac` repository held its state in HCP Terraform and its secrets in Doppler. The new
one keeps an encrypted state on its `tfstate` branch ([ADR 0003](../adr/0003-state-encrypted-in-git.md)) and
its secrets in SOPS files ([ADR 0004](../adr/0004-secrets-sops-age.md)). It adopts the existing
repositories with `import` blocks: nothing is created again and nothing is destroyed.

Every value below is created by the owner. None goes through a chat, an issue or a log.

```mermaid
flowchart LR
  keys["1 · age keys"] --> sops["2 · SOPS files"]
  app["3 · GitHub App"] --> repo
  sops --> repo["4 · new repository"]
  repo --> plan["5 · first plan"]
  plan -->|"0 to destroy"| apply["6 · first apply"]
  apply --> clean["7 · clean up"]
```

## 1. Create the age keys

```sh
umask 077 && mkdir -p ~/.config/sops/age
rage-keygen --pq=false -o ~/.config/sops/age/keys.txt    # the owner key, where sops looks by default: back it up offline
rage-keygen --pq=false -o ~/.config/sops/age/ci.agekey   # the CI key: it becomes the SOPS_AGE_KEY secret in step 4
```

The two public keys (`age1…`, printed by `rage-keygen -y`) go in `.sops.yaml`. A public key is not a
secret.

## 2. Write the SOPS files

The passphrase is generated inside the pipe, so it is never shown:

```sh
printf 'TF_VAR_state_passphrase: %s\n' "$(openssl rand -hex 32)" |
  sops encrypt --filename-override secrets/state.sops.yaml --input-type yaml --output-type yaml /dev/stdin \
  > secrets/state.sops.yaml
sops edit secrets/github.sops.yaml   # the keys of secrets/inventory.yaml, with new tokens
```

The tokens are new: revoke the old ones (Doppler service tokens, the HCP team token, the npm and WinGet
tokens) once the first apply has written the new values. A key left out of `secrets/github.sops.yaml`
leaves its secret as it is on GitHub, so the file can start with the values that are ready.

## 3. Create the GitHub App

Create the App `gregoiref-iac` in the account settings, without a webhook, with these repository
permissions: Administration, Contents, Environments, Pages, Secrets, Variables (read and write),
Metadata (read). Install it on every repository of the account. Keep its client ID and generate a private key (Credentials, Key pairs).

## 4. Create the new repository

1. Delete the old `iac` repository. Its HCP workspaces and Doppler projects can go afterwards.
2. Create an empty public repository `iac`, with no README, licence or `.gitignore`.
3. Push the new history to `main`, and an empty orphan branch `tfstate`:

   ```sh
   git push origin main
   git switch --orphan tfstate && git commit --allow-empty -S -s -m "chore(state): start the state" && git push origin tfstate
   ```

4. Set its two secrets and its variable:

   ```sh
   gh secret set SOPS_AGE_KEY -R GregoireF/iac < ci.agekey
   gh secret set IAC_APP_PRIVATE_KEY -R GregoireF/iac < gregoiref-iac.private-key.pem
   gh variable set IAC_APP_CLIENT_ID -R GregoireF/iac --body "<client ID>"
   ```

   Then delete `ci.agekey` and the `.pem` file.

The workflows that ran on the push failed for want of these secrets: that is expected.

## 5. Run the first plan

```sh
gh workflow run tofu-github-plan.yml -R GregoireF/iac
```

Read the plan in the run's log. It must say `0 to destroy`, import every repository of
`terraform/github/imports.tf`, and change only what [ADR 0016](../adr/0016-fleet-baseline.md) asks
(signed and linear default branches, protected tags, squash titles, web sign-off, no discussions). The
policy check under it must pass.

## 6. Apply it

```sh
gh workflow run tofu-github-apply.yml -R GregoireF/iac
```

The job applies the plan it checked and commits the encrypted state to `tfstate`. From now on the
default branch of `iac` is protected, and every change goes through a pull request.

## 7. Clean up

- Remove `terraform/github/imports.tf` in a pull request: its plan must show no change.
- Add `IAC_APP_CLIENT_ID` to `actions_variables` for `iac`: the variables' `import` block adopts it.
- Revoke the old tokens, then delete the HCP organisation and the Doppler projects.
- Run `ship sync` on `iac` for its labels.
