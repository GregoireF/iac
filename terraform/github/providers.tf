# The token is GITHUB_TOKEN: in CI, an installation token of the gregoiref-iac GitHub App minted
# per job (one hour, ADR 0005); locally, `gh auth token` for read-only plans.
provider "github" {
  owner = var.github_owner
}

# Reads secrets/*.sops.yaml with the age key of SOPS_AGE_KEY (CI) or SOPS_AGE_KEY_FILE (owner).
provider "sops" {}
