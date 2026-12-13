# Add a GitHub repository

Every repository of the account is declared in `terraform/github/locals.tf` and built by the
[`github/repository` module](../../modules/github/repository/README.md): settings, default-branch and tag
rulesets, environments, deploy keys, vulnerability alerts. Repository variables (`actions-config.tf`) and
secrets (`secrets.tf`, from `secrets/github.sops.yaml`) are added by the stack itself. Labels come from
the repository's `.github/ship.json` through `ship sync`, and its files from actionshelf and the
`.github` repository.

The usual way is the self-service form ([Self-service](self-service.md)): it writes this entry for you.

```mermaid
flowchart LR
  edit["Edit locals.tf"] --> check["mise run check"]
  check --> pr["Pull request"]
  pr --> plan["tofu-github-plan<br/>plan and policy check posted"]
  plan --> review{"Plan as expected?"}
  review -- yes --> merge["Merge to main"]
  review -- no --> edit
  merge --> apply["tofu-github-apply<br/>repository created"]
```

## Steps

1. Add an entry to `local.repositories` in `terraform/github/locals.tf`. It needs a reason from
   [ADR 0015](../adr/0015-fleet-topology.md):

   ```hcl
   my-new-repo = {
     description            = "What it does, in one sentence."
     topics                 = ["example"]
     visibility             = "public"
     has_issues             = true
     has_wiki               = false
     has_projects           = false
     allow_merge_commit     = false
     allow_squash_merge     = true
     allow_rebase_merge     = false
     delete_branch_on_merge = true
     archived               = false
     allow_auto_merge       = true
     inject_standard_files  = false

     branch_protection = {
       enabled                = true
       required_status_checks = []
       strict_status_checks   = false
     }
   }
   ```

   Every attribute is described in the [module reference](../../modules/github/repository/README.md).
   The baseline of [ADR 0016](../adr/0016-fleet-baseline.md) comes from the module's defaults: signed,
   linear default branch, protected tags, pull requests only, no bypass.

2. Check locally: `mise run check`, then `mise run plan` to see the plan and its policy check.
3. Open a pull request. The `tofu-github-plan` workflow posts the plan and the result of the OPA rules,
   which refuse a repository deletion or a public repository without vulnerability alerts
   ([Policies](../reference/policies.md)).
4. Merge when the plan shows only the expected creations. `tofu-github-apply` applies that checked plan.
   The repository starts with GitHub's signed initial commit, so its ruleset protects `main` at once.
5. Bring its content through a pull request: the Copier template, then `actionshelf sync` for the
   workflows, then `ship sync` for the labels.

## Import an existing repository

Add the same entry, plus an `import` block in `terraform/github/imports.tf`, so the plan adopts the
repository instead of creating it. Remove the block after the first apply.
