# Adoption of the account by the new state (ADR 0003, ADR 0015): the first plan imports what exists
# instead of creating it again. Each ID was read from the GitHub API on 2026-12-12. Remove this file
# once the first apply has run: an import block that is already applied does nothing, but it is noise.

locals {
  imported_repositories = {
    ".github"         = ".github"
    iac               = "iac"
    homebrew-tap      = "homebrew-tap"
    addlicense        = "addlicense"
    addlicense-action = "addlicense-action"
    ship-it           = "ship-it"
    sandbox           = "ship-it-sandbox" # renamed by the first apply
    kiwa              = "kiwa"
    GregoireF         = "GregoireF"
    telly             = "telly"
    bioforge          = "bioforge"
  }

  # Rulesets of the default branch, by repository (homebrew-tap's was "main-integrity", the profile's
  # "main": the first apply renames them). iac is recreated before the first plan
  # (docs/how-to/switch-over.md): its repository is imported, its rulesets are created.
  imported_default_rulesets = {
    ".github"         = 16847056
    homebrew-tap      = 27767331
    addlicense        = 16509598
    addlicense-action = 16765500
    ship-it           = 26658534
    kiwa              = 27266248
    GregoireF         = 27744515
    telly             = 28192675
  }

  imported_environments = {
    "homebrew-tap:publish" = { repository = "homebrew-tap", environment = "publish" }
    "homebrew-tap:winget"  = { repository = "homebrew-tap", environment = "winget" }
    "ship-it:release"      = { repository = "ship-it", environment = "release" }
    "ship-it:sandbox"      = { repository = "ship-it", environment = "sandbox" }
    "kiwa:release"         = { repository = "kiwa", environment = "release" }
    "telly:release"        = { repository = "telly", environment = "release" }
    "telly:channels"       = { repository = "telly", environment = "channels" }
  }
}

import {
  for_each = local.imported_repositories
  to       = module.repository[each.key].github_repository.this
  id       = each.value
}

import {
  for_each = local.imported_default_rulesets
  to       = module.repository[each.key].github_repository_ruleset.default_branch[0]
  id       = "${local.imported_repositories[each.key]}:${each.value}"
}

import {
  to = module.repository["ship-it"].github_repository_ruleset.additional["protect-release-branches"]
  id = "ship-it:27168091"
}

import {
  for_each = local.imported_environments
  to       = module.repository[each.value.repository].github_repository_environment.this[each.value.environment]
  id       = "${each.value.repository}:${each.value.environment}"
}

import {
  to = module.repository["ship-it"].github_repository_environment_deployment_policy.this["release:tag:v*"]
  id = "ship-it:release:65769308"
}

import {
  to = module.repository["ship-it"].github_repository_environment_deployment_policy.this["sandbox:branch:main"]
  id = "ship-it:sandbox:65878630"
}

import {
  for_each = local.repository_variables
  to       = github_actions_variable.this[each.key]
  id       = "${each.value.repository}:${each.value.name}"
}
