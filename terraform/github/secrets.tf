# Secrets of the repositories, written from secrets/github.sops.yaml (ADR 0004): this is the only
# place a repository secret comes from. Each entry names the key of the SOPS file that holds the
# value. A key missing from the file leaves that secret unmanaged: an existing secret stays as it is,
# so a value moves here only when the owner adds it to the file. The provider has no write-only
# argument for secrets yet: values reach the state, which is encrypted (ADR 0003).

data "sops_file" "github" {
  source_file = "${path.module}/../../secrets/github.sops.yaml"
}

locals {
  repository_secrets = {
    # addlicense's release dispatches to addlicense-action (ADR 0005 replaces it with the App).
    "addlicense:DISPATCH_TOKEN" = { repository = "addlicense", name = "DISPATCH_TOKEN", key = "addlicense_dispatch_token" }
    # The profile's card generators.
    "GregoireF:METRICS_TOKEN"  = { repository = "GregoireF", name = "METRICS_TOKEN", key = "profile_metrics_token" }
    "GregoireF:WAKATIME_TOKEN" = { repository = "GregoireF", name = "WAKATIME_TOKEN", key = "profile_wakatime_token" }
  }

  environment_secrets = {
    # Private half of the tap's CI signing key; its public half is a signing key of the account,
    # added with `gh ssh-key add --type signing` (the provider has no resource for signing keys).
    "homebrew-tap:publish:TAP_SIGNING_KEY" = { repository = "homebrew-tap", environment = "publish", name = "TAP_SIGNING_KEY", key = "tap_signing_key" }
    # Fine-grained token, public_repo on the winget-pkgs fork only (no OIDC exists, ADR 0005).
    "homebrew-tap:winget:WINGET_TOKEN" = { repository = "homebrew-tap", environment = "winget", name = "WINGET_TOKEN", key = "winget_token" }
    # crates.io token until trusted publishing replaces it (ADR 0005).
    "kiwa:release:CARGO_REGISTRY_TOKEN" = { repository = "kiwa", environment = "release", name = "CARGO_REGISTRY_TOKEN", key = "kiwa_cargo_registry_token" }
    # The GitHub App ship-it's live tests use on the sandbox repository.
    "ship-it:sandbox:SANDBOX_APP_CLIENT_ID"   = { repository = "ship-it", environment = "sandbox", name = "SANDBOX_APP_CLIENT_ID", key = "ship_it_sandbox_app_client_id" }
    "ship-it:sandbox:SANDBOX_APP_PRIVATE_KEY" = { repository = "ship-it", environment = "sandbox", name = "SANDBOX_APP_PRIVATE_KEY", key = "ship_it_sandbox_app_private_key" }
    # Ed25519 key that signs telly's channel list; installed copies only accept a list whose
    # signature matches the public key built into the app. Rotating it needs a telly release.
    "telly:channels:CHANNELS_SIGNING_KEY" = { repository = "telly", environment = "channels", name = "CHANNELS_SIGNING_KEY", key = "telly_channels_signing_key" }
  }

  # The key names are not secret: only the values are.
  sops_keys = nonsensitive(keys(data.sops_file.github.data))
}

resource "github_actions_secret" "this" {
  for_each = { for k, v in local.repository_secrets : k => v if contains(local.sops_keys, v.key) }

  repository  = module.repository[each.value.repository].name
  secret_name = each.value.name
  value       = data.sops_file.github.data[each.value.key]
}

resource "github_actions_environment_secret" "this" {
  for_each = { for k, v in local.environment_secrets : k => v if contains(local.sops_keys, v.key) }

  repository  = module.repository[each.value.repository].name
  environment = each.value.environment
  secret_name = each.value.name
  value       = data.sops_file.github.data[each.value.key]

  depends_on = [module.repository]
}
