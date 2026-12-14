variable "owner" {
  type        = string
  description = "GitHub username or organization name."
}

variable "name" {
  type        = string
  description = "Repository name (must be unique within the owner's account)."

  validation {
    condition     = length(var.name) > 0 && can(regex("^[a-zA-Z0-9._-]+$", var.name))
    error_message = "Repository name must be non-empty and contain only letters, digits, dots, underscores, or hyphens."
  }
}

variable "config" {
  description = "Repository configuration."

  type = object({
    description     = string
    homepage_url    = optional(string)
    topics          = list(string)
    visibility      = string
    has_issues      = bool
    has_wiki        = bool
    has_projects    = bool
    has_discussions = optional(bool, false)
    # GitHub template repository: offered in "Use this template" (the `templates` repository, ADR 0009).
    is_template            = optional(bool, false)
    allow_merge_commit     = bool
    allow_squash_merge     = bool
    allow_rebase_merge     = bool
    delete_branch_on_merge = bool
    archived               = bool
    inject_standard_files  = bool

    # Squash merges take the pull request title (written by ship-it, checked by the ruleset) as subject
    # and the branch's commit messages as body, so main reads as one readable commit per change.
    squash_merge_commit_message = optional(string, "COMMIT_MESSAGES") # PR_BODY | COMMIT_MESSAGES | BLANK

    # Commits made in the web interface carry a DCO sign-off, like local ones.
    web_commit_signoff_required = optional(bool, true)

    # Tags can be created, never moved or deleted: a published version stays what it was.
    protect_tags = optional(bool, true)

    # Enable auto-merge on this repository.
    # Individual PRs still need to opt-in via `gh pr merge --auto`.
    allow_auto_merge = optional(bool, false)

    # GitHub Pages, published by a workflow of the repository (build type "workflow").
    pages = optional(bool, false)

    branch_protection = object({
      enabled                = bool
      required_status_checks = list(string)
      # Require a pull request's branch to be up to date with the default
      # branch before it merges. false lets a green pull request merge at once
      # (auto-merge), the CI on the default branch catching what two pull
      # requests break together.
      strict_status_checks         = optional(bool, true)
      enforce_conventional_commits = optional(bool, false)
      # Every change goes through a pull request (0 approvals required: one maintainer).
      # OpenSSF OSPS-AC-03.01; utils' CONTRIBUTING.md promises it.
      require_pr_reviews = optional(bool, true)
      # Let the Admin role bypass the default branch's ruleset. Off by default: the rules bind the
      # owner too (OSPS-QA-03.01, Scorecard Branch-Protection). true only to recover from a lock-out.
      admin_bypass = optional(bool, false)
      # Every commit on the default branch is signed (squash merges are signed by GitHub).
      require_signed_commits = optional(bool, true)
      # Squash only, no merge commits: a straight history.
      require_linear_history = optional(bool, true)
      # Dismiss existing approvals when new commits are pushed to the PR branch.
      # Improves OSSF BranchProtectionID score. No-op when require_pr_reviews = false.
      dismiss_stale_reviews = optional(bool, false)
      # Additional bypass actors beyond the default Admin role bypass.
      # Each entry maps to a github_repository_ruleset bypass_actors block.
      # Common: { actor_id = 15368, actor_type = "Integration", bypass_mode = "always" }
      # for github-actions[bot] (needed when the bot must push version-bump commits to main).
      bypass_actors = optional(list(object({
        actor_id    = number
        actor_type  = string
        bypass_mode = string
      })), [])
    })

    # Additional named rulesets targeting specific branches (e.g., develop).
    # Key = ruleset name, value = ruleset config.
    additional_rulesets = optional(map(object({
      branch_pattern         = string
      required_status_checks = optional(list(string), [])
      require_pr_reviews     = optional(bool, false)
      # Let the Admin role bypass this ruleset. Off by default, like the default branch's
      # (admin_bypass above): the rules bind the owner too.
      admin_bypass = optional(bool, false)
      bypass_actors = optional(list(object({
        actor_id    = number
        actor_type  = string
        bypass_mode = string
      })), [])
    })), {})

    # GitHub Environments for deployment gates.
    # Useful for staging/production promotion with wait timers.
    environments = optional(map(object({
      wait_timer_minutes       = optional(number, 0)
      deployment_branch_policy = optional(string, "protected") # protected | custom | all
      # With "custom": the branch and tag name patterns allowed to deploy (fnmatch, as GitHub reads them).
      branch_patterns = optional(list(string), [])
      tag_patterns    = optional(list(string), [])
      # GitHub logins whose approval a job waits for. The one who started the run may approve: a
      # single maintainer reviews their own releases.
      reviewers = optional(list(string), [])
      variables = optional(map(string), {})
    })), {})

    # Repository-level deploy keys (SSH public keys for CI read access).
    deploy_keys = optional(map(object({
      public_key = string
      read_only  = optional(bool, true)
    })), {})
  })

  validation {
    condition     = contains(["public", "private", "internal"], var.config.visibility)
    error_message = "visibility must be one of: public, private, internal."
  }

  validation {
    condition = alltrue([
      for env in values(var.config.environments) :
      contains(["protected", "custom", "all"], env.deployment_branch_policy)
    ])
    error_message = "deployment_branch_policy must be 'protected', 'custom' or 'all'."
  }

  validation {
    condition = alltrue([
      for env in values(var.config.environments) :
      env.deployment_branch_policy == "custom" ? length(env.branch_patterns) + length(env.tag_patterns) > 0 : length(env.branch_patterns) + length(env.tag_patterns) == 0
    ])
    error_message = "branch_patterns and tag_patterns go with deployment_branch_policy = 'custom', which needs at least one."
  }
}
