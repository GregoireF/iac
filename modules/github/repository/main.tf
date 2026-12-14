# Public visibility is intentional — all repos are personal open-source projects.
#trivy:ignore:GIT-0001
resource "github_repository" "this" {
  name         = var.name
  description  = var.config.description
  homepage_url = var.config.homepage_url
  visibility   = var.config.visibility

  has_issues      = var.config.has_issues
  has_wiki        = var.config.has_wiki
  has_projects    = var.config.has_projects
  has_discussions = var.config.has_discussions
  is_template     = var.config.is_template

  allow_merge_commit     = var.config.allow_merge_commit
  allow_squash_merge     = var.config.allow_squash_merge
  allow_rebase_merge     = var.config.allow_rebase_merge
  delete_branch_on_merge = var.config.delete_branch_on_merge
  allow_auto_merge       = var.config.allow_auto_merge

  squash_merge_commit_title   = var.config.allow_squash_merge ? "PR_TITLE" : null
  squash_merge_commit_message = var.config.allow_squash_merge ? var.config.squash_merge_commit_message : null
  web_commit_signoff_required = var.config.web_commit_signoff_required

  topics = var.config.topics

  # A new repository starts with GitHub's signed initial commit, so its default branch and its
  # ruleset exist from the first apply: the content then arrives through a pull request, with no
  # unprotected window. Adopted repositories keep their history (ignore_changes below).
  auto_init = true

  archived = var.config.archived

  # Secret scanning and push protection: a secret is refused at push time, not reported afterwards
  # (OpenSSF OSPS-BR-07.01). Free on public repositories only; private ones would need GitHub Advanced Security.
  dynamic "security_and_analysis" {
    for_each = var.config.visibility == "public" && !var.config.archived ? [1] : []
    content {
      secret_scanning {
        status = "enabled"
      }
      secret_scanning_push_protection {
        status = "enabled"
      }
    }
  }

  lifecycle {
    prevent_destroy = true
    # Pages is github_repository_pages's (below); the deprecated pages block would fight it.
    ignore_changes = [auto_init, pages]
  }
}

# GitHub Pages, built and deployed by a workflow (actions/deploy-pages), never from a branch. The
# pages block of github_repository is deprecated in provider 6.13; this resource replaces it.
resource "github_repository_pages" "this" {
  count = var.config.pages && !var.config.archived ? 1 : 0

  repository = github_repository.this.name
  build_type = "workflow"
}

# Dependabot vulnerability alerts. The `vulnerability_alerts` argument of github_repository is
# deprecated in provider 6.13; this dedicated resource replaces it (added in 6.12.0, PR #3166).
# Archived repositories are read-only on GitHub, so the setting only applies to active ones.
resource "github_repository_vulnerability_alerts" "this" {
  count = var.config.archived ? 0 : 1

  repository = github_repository.this.name
  enabled    = true
}

# Dependabot security updates: a pull request for every vulnerable dependency with a fix.
resource "github_repository_dependabot_security_updates" "this" {
  count = var.config.archived ? 0 : 1

  repository = github_repository.this.name
  enabled    = true

  depends_on = [github_repository_vulnerability_alerts.this]
}

# Ruleset-based branch protection.
# Protects the default branch against deletion, force-pushes, and optionally
# enforces required status checks. The rules bind admins too, unless
# branch_protection.admin_bypass is true (recovery from a lock-out only).
resource "github_repository_ruleset" "default_branch" {
  count = var.config.branch_protection.enabled ? 1 : 0

  name        = "protect-default-branch"
  repository  = github_repository.this.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_signatures     = var.config.branch_protection.require_signed_commits
    required_linear_history = var.config.branch_protection.require_linear_history

    dynamic "required_status_checks" {
      for_each = length(var.config.branch_protection.required_status_checks) > 0 ? [1] : []
      content {
        strict_required_status_checks_policy = var.config.branch_protection.strict_status_checks

        dynamic "required_check" {
          for_each = var.config.branch_protection.required_status_checks
          content {
            context        = required_check.value
            integration_id = 0
          }
        }
      }
    }

    dynamic "pull_request" {
      for_each = var.config.branch_protection.require_pr_reviews ? [1] : []
      content {
        required_approving_review_count   = 0
        dismiss_stale_reviews_on_push     = var.config.branch_protection.dismiss_stale_reviews
        require_code_owner_review         = false
        require_last_push_approval        = false
        required_review_thread_resolution = false
      }
    }

    dynamic "commit_message_pattern" {
      for_each = var.config.branch_protection.enforce_conventional_commits ? [1] : []
      content {
        name     = "conventional-commits"
        negate   = false
        operator = "regex"
        # From utils (norms.tf): every commit type, an optional leading
        # gitmoji, and no end anchor, so messages with a body match.
        pattern = local.norms.commits.headerPattern
      }
    }
  }

  # No bypass by default: the rules apply to everyone (OSPS-QA-03.01, Scorecard
  # Branch-Protection). admin_bypass = true lets the Admin role recover from a lock-out.
  dynamic "bypass_actors" {
    for_each = var.config.branch_protection.admin_bypass ? [1] : []
    content {
      actor_id    = 5 # Admin repository role
      actor_type  = "RepositoryRole"
      bypass_mode = "always"
    }
  }

  dynamic "bypass_actors" {
    for_each = var.config.branch_protection.bypass_actors
    content {
      actor_id    = bypass_actors.value.actor_id
      actor_type  = bypass_actors.value.actor_type
      bypass_mode = bypass_actors.value.bypass_mode
    }
  }

}

# Additional named rulesets for non-default branches (e.g., develop).
resource "github_repository_ruleset" "additional" {
  for_each = var.config.additional_rulesets

  name        = each.key
  repository  = github_repository.this.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = [each.value.branch_pattern]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    dynamic "required_status_checks" {
      for_each = length(each.value.required_status_checks) > 0 ? [1] : []
      content {
        strict_required_status_checks_policy = false

        dynamic "required_check" {
          for_each = each.value.required_status_checks
          content {
            context        = required_check.value
            integration_id = 0
          }
        }
      }
    }

    dynamic "pull_request" {
      for_each = each.value.require_pr_reviews ? [1] : []
      content {
        required_approving_review_count   = 0
        dismiss_stale_reviews_on_push     = false
        require_code_owner_review         = false
        require_last_push_approval        = false
        required_review_thread_resolution = false
      }
    }
  }

  dynamic "bypass_actors" {
    for_each = each.value.admin_bypass ? [1] : []
    content {
      actor_id    = 5 # Admin repository role
      actor_type  = "RepositoryRole"
      bypass_mode = "always"
    }
  }

  dynamic "bypass_actors" {
    for_each = each.value.bypass_actors
    content {
      actor_id    = bypass_actors.value.actor_id
      actor_type  = bypass_actors.value.actor_type
      bypass_mode = bypass_actors.value.bypass_mode
    }
  }
}

# Deployment environments with optional wait timers and branch policies.
# Used for staging/production gates and environment-scoped secrets/variables.
resource "github_repository_environment" "this" {
  for_each = var.config.environments

  repository  = github_repository.this.name
  environment = each.key
  wait_timer  = each.value.wait_timer_minutes

  # "protected": only protected branches may deploy. "custom": only the branches and tags
  # matching the patterns below (a release environment taking v* tags). "all": no policy block at
  # all, which is how GitHub means any branch or tag; sending both flags as false is refused
  # (422 "custom_branch_policies and protected_branches cannot have the same value"), which kiwa's
  # release environment hit (GregoireF/iac#46).
  dynamic "deployment_branch_policy" {
    for_each = each.value.deployment_branch_policy == "all" ? [] : [1]
    content {
      protected_branches     = each.value.deployment_branch_policy == "protected"
      custom_branch_policies = each.value.deployment_branch_policy == "custom"
    }
  }

  # Required reviewers: the API takes user IDs, the configuration logins.
  dynamic "reviewers" {
    for_each = length(each.value.reviewers) > 0 ? [1] : []
    content {
      users = [for login in each.value.reviewers : tonumber(data.github_user.reviewer[login].id)]
    }
  }
  prevent_self_review = false

  depends_on = [github_repository.this]
}

data "github_user" "reviewer" {
  for_each = toset(flatten([for env in values(var.config.environments) : env.reviewers]))

  username = each.value
}

# The branches and tags a "custom" environment accepts.
locals {
  env_patterns = merge([
    for env_name, env_cfg in var.config.environments : merge(
      { for p in env_cfg.branch_patterns : "${env_name}:branch:${p}" => { environment = env_name, branch = p, tag = null } },
      { for p in env_cfg.tag_patterns : "${env_name}:tag:${p}" => { environment = env_name, branch = null, tag = p } },
    ) if env_cfg.deployment_branch_policy == "custom"
  ]...)
}

resource "github_repository_environment_deployment_policy" "this" {
  for_each = local.env_patterns

  repository     = github_repository.this.name
  environment    = github_repository_environment.this[each.value.environment].environment
  branch_pattern = each.value.branch
  tag_pattern    = each.value.tag
}

# Environment-scoped variables (non-sensitive).
locals {
  env_variables = merge([
    for env_name, env_cfg in var.config.environments : {
      for var_name, var_value in env_cfg.variables :
      "${env_name}:${var_name}" => {
        environment   = env_name
        variable_name = var_name
        value         = var_value
      }
    }
  ]...)
}

resource "github_actions_environment_variable" "this" {
  for_each = local.env_variables

  repository    = github_repository.this.name
  environment   = each.value.environment
  variable_name = each.value.variable_name
  value         = each.value.value

  depends_on = [github_repository_environment.this]
}

# Repository deploy keys — SSH public keys for read (or write) CI access.
resource "github_repository_deploy_key" "this" {
  for_each = var.config.deploy_keys

  repository = github_repository.this.name
  title      = each.key
  key        = each.value.public_key
  read_only  = each.value.read_only
}

# Standard .github/ files injected into repos that don't manage their own.
resource "github_repository_file" "codeowners" {
  count = var.config.inject_standard_files ? 1 : 0

  repository          = github_repository.this.name
  branch              = "main"
  file                = ".github/CODEOWNERS"
  content             = "* @${var.owner}\n"
  commit_message      = "chore: add CODEOWNERS [skip ci]"
  overwrite_on_create = true
}

resource "github_repository_file" "pr_template" {
  count = var.config.inject_standard_files ? 1 : 0

  repository          = github_repository.this.name
  branch              = "main"
  file                = ".github/pull_request_template.md"
  content             = file("${path.module}/templates/pull_request_template.md")
  commit_message      = "chore: add PR template [skip ci]"
  overwrite_on_create = true
}

# Tags: created freely, never moved or deleted. A version that was published, signed and attested
# keeps pointing at the same commit; releases are also made immutable (phase 3, restapi provider).
resource "github_repository_ruleset" "tags" {
  count = var.config.protect_tags && !var.config.archived ? 1 : 0

  name        = "protect-tags"
  repository  = github_repository.this.name
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~ALL"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    update           = true
    non_fast_forward = true
  }
}
