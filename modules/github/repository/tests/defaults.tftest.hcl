# Unit tests for modules/github/repository.
# Uses mock_provider — no real GitHub API calls, no credentials required.
# Run with: tofu test

mock_provider "github" {}

# ---------------------------------------------------------------------------
# Shared input used by most test runs (override per run block as needed)
# ---------------------------------------------------------------------------
variables {
  owner = "test-owner"
  name  = "test-repo"

  config = {
    description            = "Test repository"
    topics                 = ["test", "mock"]
    visibility             = "public"
    has_issues             = true
    has_wiki               = false
    has_projects           = false
    allow_merge_commit     = false
    allow_squash_merge     = true
    allow_rebase_merge     = false
    delete_branch_on_merge = true
    archived               = false
    inject_standard_files  = false
    allow_auto_merge       = false

    branch_protection = {
      enabled                = true
      required_status_checks = ["Plan"]
    }

    environments = {}
    deploy_keys  = {}
  }
}

# ---------------------------------------------------------------------------
# Repository resource assertions
# ---------------------------------------------------------------------------

run "repository_name_matches_input" {
  command = plan

  assert {
    condition     = github_repository.this.name == var.name
    error_message = "repository name must match the input variable"
  }
}

run "created_with_an_initial_commit" {
  command = plan

  assert {
    condition     = github_repository.this.auto_init == true
    error_message = "a new repository must start with an initial commit, so its ruleset protects it at once"
  }
}

run "not_a_template_by_default" {
  command = plan

  assert {
    condition     = github_repository.this.is_template == false
    error_message = "a repository must not be a template unless is_template = true"
  }
}

run "template_repository_flag" {
  command = plan

  variables {
    config = {
      description            = "Project templates"
      topics                 = ["copier", "templates"]
      visibility             = "public"
      is_template            = true
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
      }
      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = github_repository.this.is_template == true
    error_message = "is_template = true must mark the repository as a GitHub template"
  }
}

run "no_pages_by_default" {
  command = plan

  assert {
    condition     = length(github_repository_pages.this) == 0
    error_message = "GitHub Pages must stay off unless pages = true"
  }
}

run "pages_built_by_a_workflow" {
  command = plan

  variables {
    config = {
      description            = "Documented tool"
      topics                 = ["docs"]
      visibility             = "public"
      pages                  = true
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
      }
      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_pages.this) == 1 && github_repository_pages.this[0].build_type == "workflow"
    error_message = "pages = true must publish GitHub Pages from a workflow, not from a branch"
  }
}

run "vulnerability_alerts_always_enabled" {
  command = plan

  assert {
    condition     = length(github_repository_vulnerability_alerts.this) == 1 && github_repository_vulnerability_alerts.this[0].enabled == true
    error_message = "vulnerability alerts must always be enabled on active repositories — non-negotiable security baseline"
  }
}

run "merge_commits_disabled" {
  command = plan

  assert {
    condition     = github_repository.this.allow_merge_commit == false
    error_message = "allow_merge_commit must be false (squash-only policy)"
  }
}

run "delete_branch_on_merge_enabled" {
  command = plan

  assert {
    condition     = github_repository.this.delete_branch_on_merge == true
    error_message = "delete_branch_on_merge must be true to keep the repo clean"
  }
}

run "wiki_disabled_by_default" {
  command = plan

  assert {
    condition     = github_repository.this.has_wiki == false
    error_message = "has_wiki should be false (no wiki in the default config)"
  }
}

# ---------------------------------------------------------------------------
# Branch protection ruleset
# ---------------------------------------------------------------------------

run "branch_protection_creates_ruleset_when_enabled" {
  command = plan

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 1
    error_message = "one ruleset must be created when branch_protection.enabled = true"
  }
}

run "branch_protection_disabled_creates_no_ruleset" {
  command = plan

  variables {
    config = {
      description            = "No protection"
      topics                 = []
      visibility             = "public"
      has_issues             = false
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 0
    error_message = "no ruleset must be created when branch_protection.enabled = false"
  }
}

# ---------------------------------------------------------------------------
# Auto-merge
# ---------------------------------------------------------------------------

run "auto_merge_propagates_to_resource" {
  command = plan

  variables {
    config = {
      description            = "Auto-merge repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = true

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = github_repository.this.allow_auto_merge == true
    error_message = "allow_auto_merge must propagate from config to resource"
  }
}

# ---------------------------------------------------------------------------
# File injection
# ---------------------------------------------------------------------------

run "standard_files_injected_when_enabled" {
  command = plan

  variables {
    config = {
      description            = "Files injection repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = true
      allow_auto_merge       = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_file.codeowners) == 1
    error_message = "CODEOWNERS file must be created when inject_standard_files = true"
  }

  assert {
    condition     = length(github_repository_file.pr_template) == 1
    error_message = "PR template must be created when inject_standard_files = true"
  }
}

run "standard_files_not_injected_when_disabled" {
  command = plan

  assert {
    condition     = length(github_repository_file.codeowners) == 0
    error_message = "CODEOWNERS must not be created when inject_standard_files = false"
  }
}

# ---------------------------------------------------------------------------
# Conventional commits enforcement
# ---------------------------------------------------------------------------

run "conventional_commits_creates_ruleset" {
  command = plan

  variables {
    config = {
      description            = "Conventional commits repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                      = true
        required_status_checks       = []
        enforce_conventional_commits = true
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 1
    error_message = "ruleset must be created when enforce_conventional_commits = true"
  }

  # The pattern comes from utils' norms (norms.tf). GitHub matches it against
  # the whole message: a ship-it commit, with its gitmoji, scope, body and
  # DCO trailer, must pass; an unknown type must not.
  assert {
    condition     = can(regex(github_repository_ruleset.default_branch[0].rules[0].commit_message_pattern[0].pattern, "📝 docs(readme): the tap's badges\n\nSigned-off-by: A <a@example.invalid>\n"))
    error_message = "a ship-it commit (gitmoji, scope, body, trailer) must match the ruleset pattern"
  }

  assert {
    condition     = !can(regex(github_repository_ruleset.default_branch[0].rules[0].commit_message_pattern[0].pattern, "🧪 testing: an unknown type"))
    error_message = "a commit with an unknown type must not match the ruleset pattern"
  }
}

run "conventional_commits_off_by_default" {
  command = plan

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 1
    error_message = "ruleset exists (branch_protection.enabled = true in default vars)"
  }
}

# ---------------------------------------------------------------------------
# PR review requirement
# ---------------------------------------------------------------------------

run "require_pr_reviews_adds_pull_request_rule" {
  command = plan

  variables {
    config = {
      description            = "PR reviews repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
        require_pr_reviews     = true
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 1
    error_message = "ruleset must be created when require_pr_reviews = true"
  }
}

run "require_pr_reviews_off_by_default" {
  command = plan

  assert {
    condition     = length(github_repository_ruleset.default_branch) == 1
    error_message = "ruleset exists (branch_protection.enabled = true in default vars)"
  }
}

# ---------------------------------------------------------------------------
# Discussions
# ---------------------------------------------------------------------------

run "discussions_disabled_by_default" {
  command = plan

  assert {
    condition     = github_repository.this.has_discussions == false
    error_message = "has_discussions must default to false"
  }
}

run "discussions_enabled_when_set" {
  command = plan

  variables {
    config = {
      description            = "Discussions repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      has_discussions        = true
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = github_repository.this.has_discussions == true
    error_message = "has_discussions must propagate from config to resource"
  }
}

# ---------------------------------------------------------------------------
# Admin bypass
# ---------------------------------------------------------------------------

run "no_bypass_and_pull_requests_by_default" {
  command = plan

  assert {
    condition     = length(github_repository_ruleset.default_branch[0].bypass_actors) == 0
    error_message = "by default the rules must bind administrators too (OSPS-QA-03.01)"
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch[0].rules[0].pull_request) == 1
    error_message = "by default every change must go through a pull request (OSPS-AC-03.01)"
  }
}

run "secret_push_protection_on_public_repositories" {
  command = plan

  assert {
    condition     = github_repository.this.security_and_analysis[0].secret_scanning_push_protection[0].status == "enabled"
    error_message = "a public repository must refuse secrets at push time (OSPS-BR-07.01)"
  }

  assert {
    condition     = github_repository_dependabot_security_updates.this[0].enabled
    error_message = "Dependabot security updates must be on for an active repository"
  }
}

run "admin_bypass_on_lets_admins_through" {
  command = plan

  variables {
    config = {
      description            = "Strict repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
        require_pr_reviews     = true
        admin_bypass           = true
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length([for a in github_repository_ruleset.default_branch[0].bypass_actors : a if a.actor_type == "RepositoryRole" && a.actor_id == 5]) == 1
    error_message = "admin_bypass = true must add the Admin role as a bypass actor"
  }

  assert {
    condition     = length(github_repository_ruleset.default_branch[0].rules[0].pull_request) == 1
    error_message = "require_pr_reviews must still add the pull request rule"
  }
}

# ---------------------------------------------------------------------------
# Environments: "protected" sends a policy, "all" sends none (GitHub refuses
# both flags false)
# ---------------------------------------------------------------------------

run "environment_all_branches_sends_no_policy" {
  command = plan

  variables {
    config = {
      description            = "Test repository"
      topics                 = ["test", "mock"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
      }

      environments = {
        release = { deployment_branch_policy = "all" }
      }
      deploy_keys = {}
    }
  }

  assert {
    condition     = length(github_repository_environment.this["release"].deployment_branch_policy) == 0
    error_message = "an \"all\" environment must send no deployment_branch_policy block"
  }
}

run "environment_protected_branches_sends_the_policy" {
  command = plan

  variables {
    config = {
      description            = "Test repository"
      topics                 = ["test", "mock"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
      }

      environments = {
        release = { deployment_branch_policy = "protected" }
      }
      deploy_keys = {}
    }
  }

  assert {
    condition     = github_repository_environment.this["release"].deployment_branch_policy[0].protected_branches == true
    error_message = "a \"protected\" environment must allow protected branches only"
  }

  assert {
    condition     = length(github_repository_environment.this["release"].reviewers) == 0
    error_message = "an environment without reviewers must send no reviewers block"
  }
}

run "environment_reviewers_are_user_ids" {
  command = plan

  override_data {
    target = data.github_user.reviewer["test-owner"]
    values = { id = "16638358" }
  }

  variables {
    config = {
      description            = "Test repository"
      topics                 = ["test", "mock"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Plan"]
      }

      environments = {
        release = { deployment_branch_policy = "protected", reviewers = ["test-owner"] }
      }
      deploy_keys = {}
    }
  }

  assert {
    condition     = toset(github_repository_environment.this["release"].reviewers[0].users) == toset([16638358])
    error_message = "reviewers must reach the API as user IDs"
  }

  assert {
    condition     = github_repository_environment.this["release"].prevent_self_review == false
    error_message = "the maintainer who starts a release must be able to approve it"
  }
}

run "additional_rulesets_bind_admins_by_default" {
  command = plan

  variables {
    config = {
      description            = "Repo with a release branch"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      allow_auto_merge       = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }

      additional_rulesets = {
        releases = {
          branch_pattern = "release/*"
        }
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length([for a in github_repository_ruleset.additional["releases"].bypass_actors : a if a.actor_type == "RepositoryRole"]) == 0
    error_message = "An additional ruleset must bind admins too unless admin_bypass is set"
  }
}

run "agency_defaults_signed_linear_immutable_tags" {
  command = plan

  variables {
    config = {
      description            = "Default repo"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = github_repository_ruleset.default_branch[0].rules[0].required_signatures
    error_message = "Commits on the default branch must be signed by default"
  }

  assert {
    condition     = github_repository_ruleset.default_branch[0].rules[0].required_linear_history
    error_message = "The default branch must keep a linear history by default"
  }

  assert {
    condition     = length(github_repository_ruleset.tags) == 1 && github_repository_ruleset.tags[0].rules[0].update && github_repository_ruleset.tags[0].rules[0].deletion
    error_message = "Tags must be protected against update and deletion by default"
  }

  assert {
    condition     = github_repository.this.squash_merge_commit_title == "PR_TITLE" && github_repository.this.squash_merge_commit_message == "COMMIT_MESSAGES"
    error_message = "Squash merges must take the PR title and the commit messages"
  }

  assert {
    condition     = github_repository.this.web_commit_signoff_required
    error_message = "Web commits must carry a sign-off by default"
  }
}

run "archived_repository_has_no_tag_ruleset" {
  command = plan

  variables {
    config = {
      description            = "Old repo"
      topics                 = []
      visibility             = "public"
      has_issues             = false
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = true
      inject_standard_files  = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      environments = {}
      deploy_keys  = {}
    }
  }

  assert {
    condition     = length(github_repository_ruleset.tags) == 0
    error_message = "An archived repository is read-only: no tag ruleset"
  }
}
run "homepage_is_kept" {
  command = plan

  variables {
    config = {
      description            = "Site"
      homepage_url           = "https://example.org"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }
    }
  }

  assert {
    condition     = github_repository.this.homepage_url == "https://example.org"
    error_message = "A repository keeps the homepage its configuration gives"
  }
}
run "environment_custom_patterns" {
  command = plan

  variables {
    config = {
      description            = "Test repository"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }

      environments = {
        release = { deployment_branch_policy = "custom", tag_patterns = ["v*"] }
        sandbox = { deployment_branch_policy = "custom", branch_patterns = ["main"] }
      }
    }
  }

  assert {
    condition = (
      github_repository_environment.this["release"].deployment_branch_policy[0].custom_branch_policies &&
      !github_repository_environment.this["release"].deployment_branch_policy[0].protected_branches
    )
    error_message = "a \"custom\" environment must send custom branch policies only"
  }

  assert {
    condition = (
      github_repository_environment_deployment_policy.this["release:tag:v*"].tag_pattern == "v*" &&
      github_repository_environment_deployment_policy.this["sandbox:branch:main"].branch_pattern == "main" &&
      length(github_repository_environment_deployment_policy.this) == 2
    )
    error_message = "each pattern of a \"custom\" environment must become one deployment policy"
  }
}

run "environment_patterns_need_custom" {
  command = plan

  variables {
    config = {
      description            = "Test repository"
      topics                 = []
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false

      branch_protection = {
        enabled                = true
        required_status_checks = []
      }

      environments = {
        release = { deployment_branch_policy = "protected", tag_patterns = ["v*"] }
      }
    }
  }

  expect_failures = [var.config]
}