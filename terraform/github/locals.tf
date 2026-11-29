locals {
  # ---------------------------------------------------------------------------
  # Repositories
  # Add an entry here to create or manage a GitHub repo.
  # Set inject_standard_files = false for repos that manage their own .github/.
  # ---------------------------------------------------------------------------
  repositories = {
    ".github" = {
      description            = "Default community health files and reusable GitHub templates for all repositories."
      topics                 = ["github-templates", "issue-templates", "pull-request-templates", "community-health", "github-actions"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
      }

      # Source of templates for all repos — manages its own .github/ files.
      inject_standard_files = false
    }

    iac = {
      description            = "Infrastructure as Code — experiments, modules and production-ready patterns."
      topics                 = ["opentofu", "iac", "devops", "platform-engineering", "github-actions", "ai"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled = true
        # "commit policy" (commit-policy.yml) runs on every PR regardless of changed paths — safe
        # to require. Path-conditional checks (plan, trivy…) are not listed to avoid blocking PRs
        # where those workflows are not triggered.
        # commit_message_pattern ruleset rule is unsupported on personal repos; Conventional
        # Commits, sign-off and the single-author rule are enforced by scripts/check-commit-msg.sh.
        required_status_checks       = ["commit policy"]
        enforce_conventional_commits = false
        require_pr_reviews           = true
        dismiss_stale_reviews        = true
      }

      # This repo manages its own .github/ files directly — skip Terraform injection.
      inject_standard_files = false
    }

    # Archived: a new utils is being designed from the current tools. The repository
    # is deleted once it replaces this one; until then its npm packages stay readable.
    utils = {
      description            = "Shared utilities and tooling."
      topics                 = ["typescript", "javascript", "python", "utils", "library"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = true

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
      }

      allow_auto_merge      = true
      inject_standard_files = true
    }

    homebrew-tap = {
      description = "Homebrew formulae and Scoop manifests for GregoireF tools, verified and install-tested before they are published."
      topics      = ["homebrew", "homebrew-tap", "scoop", "scoop-bucket", "cli", "devtools", "supply-chain"]
      visibility  = "public"
      # Nightly install tests open an issue when an install breaks; the issue
      # template sends tool bugs to the tool's repository.
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false

      # The ruleset of main (signed commits, no force push, no deletion, no
      # bypass) is in tap.tf: the module has no required_signatures rule yet.
      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      # sync.yml's publish job: holds TAP_SIGNING_KEY (tap.tf); protected
      # branches only, so a workflow run from another branch cannot sign.
      environments = {
        publish = {
          deployment_branch_policy = "protected"
        }
      }

      inject_standard_files = false
    }

    addlicense = {
      description            = "Fast, minimal license header manager for monorepos and CI pipelines."
      topics                 = ["go", "cli", "license", "spdx", "reuse", "compliance", "oss-tooling", "devtools", "ci"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = true
      has_discussions        = true
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = true
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
      }

      inject_standard_files = false
    }

    addlicense-action = {
      description            = "GitHub Action — add, check and remove license headers using addlicense."
      topics                 = ["github-action", "license", "spdx", "reuse", "compliance", "ci", "devtools"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_discussions        = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = true
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
        # Allow github-actions[bot] to push version-bump commits after tag-release.yml.
        bypass_actors = [
          { actor_id = 15368, actor_type = "Integration", bypass_mode = "always" }
        ]
      }

      inject_standard_files = false
    }

    addlicense-npm = {
      description            = "npm package — @gregoiref/addlicense CLI for Node.js projects and CI."
      topics                 = ["npm", "nodejs", "cli", "license", "spdx", "reuse", "compliance", "devtools", "typescript"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_discussions        = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = true
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
        # Allow github-actions[bot] to push version-bump commits after publish.yml.
        bypass_actors = [
          { actor_id = 15368, actor_type = "Integration", bypass_mode = "always" }
        ]
      }

      inject_standard_files = false
    }

    addlicense-winget = {
      description            = "WinGet manifests for addlicense — Windows Package Manager."
      topics                 = ["winget", "windows", "package-manager", "license", "spdx", "cli", "devtools"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_discussions        = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = false
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      inject_standard_files = false
    }

    # Archived: no longer maintained, to be deleted.
    notiftk = {
      description            = "TikTok live status API — REST, SSE et webhooks."
      topics                 = ["python", "fastapi", "tiktok", "api", "sse", "webhooks", "self-hosted"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = true

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
        dismiss_stale_reviews  = false
      }

      # Manages its own .github/ workflows — skip Terraform injection.
      inject_standard_files = false
    }

    forge-ui = {
      description            = "Headless UI primitives for React, Vue and Nuxt. Zero styling."
      topics                 = ["react", "vue", "nuxt", "typescript", "headless-ui", "ui-components", "accessibility", "aria", "web-components", "monorepo"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled = true
        # Real check names from ci.yml ("Typecheck · Lint · Test · Build"),
        # e2e.yml ("E2E (chromium/firefox/webkit)"), and GitHub's built-in
        # dependency-review action ("Dependency review").
        # Previous value "CI" was a placeholder that never matched any check.
        required_status_checks = [
          "Typecheck · Lint · Test · Build",
          "Commitlint",
          "E2E (chromium)",
          "E2E (firefox)",
          "E2E (webkit)",
          "Dependency review",
        ]
        require_pr_reviews = false
        # bypass_actors: Admin role (actor_id=5) is already added by the module.
        # Integration bypass (15368 = GitHub Actions) is only valid for org repos,
        # not personal repos — removed to avoid 422 Validation Failed.
        bypass_actors = []
      }

      additional_rulesets = {
        protect-develop = {
          branch_pattern = "refs/heads/develop"
          # CI only — no E2E or Dependency Review (too slow for integration branch).
          required_status_checks = [
            "Typecheck · Lint · Test · Build",
            "Commitlint",
          ]
          require_pr_reviews = false
          # Renovate uses automergeType:pr — no direct push bypass needed.
          bypass_actors = []
        }
      }

      allow_auto_merge = true
      # forge-ui manages its own .github/ files (CODEOWNERS, PR template, issue
      # templates, workflows). Standard file injection would overwrite them.
      inject_standard_files = false
    }

    # Archived: no longer maintained, to be deleted.
    dd-toolkit = {
      description            = "AutoHotkey v2 toolkit for Dungeon Defenders Redux: gameplay macros (tower stacking, ability loops, Jester wheel, charge shot) and known game config fixes."
      topics                 = ["autohotkey", "autohotkey-v2", "dungeon-defenders", "dungeon-defenders-redux", "game-macro", "automation", "windows", "gaming"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = true

      branch_protection = {
        enabled = true
        # "Commitlint" matches the check name used successfully across every
        # other repo in this file. "test-and-build" confirmed from a real
        # run of dd-toolkit's own ci.yml (job id, not the workflow's display
        # name "CI" -- see forge-ui above for why a guessed display name
        # doesn't match).
        required_status_checks = ["Commitlint", "test-and-build"]
        require_pr_reviews     = false
      }

      # dd-toolkit manages its own .github/ (workflows, issue/PR templates,
      # dependabot.yml) directly — Terraform injection would overwrite them.
      inject_standard_files = false
    }

    ship-it = {
      description            = "You write code, ship-it handles git and GitHub: branches, conventional commits, pull requests, stacks and undo."
      topics                 = ["go", "cli", "git", "github", "pull-requests", "conventional-commits", "stacked-prs", "mcp", "developer-tools", "devtools"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_discussions        = true
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      # The maintainer's own pull requests merge once their checks are green
      # (gh pr merge --auto); contributors' wait for the maintainer.
      allow_auto_merge = true

      branch_protection = {
        enabled = true
        # Job names of ship-it's own workflows (ci.yml, pr-title.yml, dco.yml,
        # zizmor.yml, dependency-review.yml). They run on every pull request;
        # the code scanning ones are skipped until CODE_SCANNING is set, and a
        # skipped job counts as passed. ci.yml skips the jobs a change does not
        # need with `if:` (ship-it#146), so `changes`, which decides, is
        # required: if it failed, the skipped jobs would read as passed.
        # `authorship` checks the Authorship box of the template (ship-it#147),
        # `changelog` a changelog fragment for user-visible changes (ship-it#164).
        required_status_checks = [
          "changes",
          "authorship",
          "changelog",
          "check (ubuntu-latest)",
          "check (windows-latest)",
          "check (macos-latest)",
          "extension (ubuntu-latest)",
          "extension (windows-latest)",
          "title",
          "signoff",
          "zizmor",
          "actionlint",
          "dependency review",
        ]
        # A green pull request merges without being brought up to date first:
        # with one maintainer and auto-merge, "up to date" made every merge
        # restart the CI of every other pull request. The CI of each push to
        # main runs every job on every system and catches what two pull
        # requests break together.
        strict_status_checks = false
        # Every change goes through a pull request, the owner's included, and no
        # role bypasses the rules (OpenSSF Scorecard, Branch-Protection). No
        # approval is required: ship-it has one maintainer.
        require_pr_reviews    = true
        admin_bypass          = false
        dismiss_stale_reviews = true
      }

      # Patch releases are cut from release/<minor> branches (release/0.1):
      # the same pull request and checks as main, no bypass, so that a fix
      # release never goes out untested. Only the checks those branches run:
      # they keep the workflows of their minor version, before `changes` and
      # `authorship` existed.
      additional_rulesets = {
        protect-release-branches = {
          branch_pattern = "refs/heads/release/*"
          required_status_checks = [
            "check (ubuntu-latest)",
            "check (windows-latest)",
            "check (macos-latest)",
            "extension (ubuntu-latest)",
            "extension (windows-latest)",
            "title",
            "signoff",
            "zizmor",
            "actionlint",
            "dependency review",
          ]
          require_pr_reviews = true
          admin_bypass       = false
        }
      }

      # ship-it manages its own .github/ files (workflows, templates, CODEOWNERS).
      inject_standard_files = false
    }

    # Public test repository for ship-it: real pull requests, stacks, rulesets
    # and forks, and the output shown in its tutorial.
    ship-it-sandbox = {
      description            = "Test repository for ship-it: real pull requests, stacks and rulesets."
      topics                 = ["ship-it", "sandbox"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = true
      allow_squash_merge     = true
      allow_rebase_merge     = true
      delete_branch_on_merge = true
      archived               = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      inject_standard_files = false
    }

    # kiwa: find any project, run any task (CLI). Public from the start, like ship-it.
    # Labels come from ship-it's taxonomy through `ship sync` (.github/ship.json).
    kiwa = {
      description            = "Find any project, run any task: one fuzzy search over every task of every project, for you and your AI agents."
      topics                 = ["rust", "cli", "tui", "developer-tools", "devtools", "task-runner", "monorepo", "workspace", "docker", "devcontainer", "mcp", "ai-agents"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_discussions        = true
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      # The maintainer's own pull requests merge once their checks are green
      # (gh pr merge --auto); contributors' wait for the maintainer.
      allow_auto_merge = true

      branch_protection = {
        enabled = true
        # Job names of kiwa's own workflows. `ci passed` aggregates every CI job
        # (tests on 3 OSes, real package managers, coverage, budgets, MSRV), so the
        # CI matrix can change without touching this list. The code scanning jobs
        # are skipped until CODE_SCANNING is set, and a skipped job counts as passed.
        required_status_checks = [
          "ci passed",
          "title",
          "signoff",
          "zizmor",
          "actionlint",
          "dependency review",
        ]
        # A green pull request merges without being brought up to date first, as
        # for ship-it: with one maintainer and auto-merge, "up to date" would restart
        # the CI of every open pull request; the CI of each push to main catches
        # what two pull requests break together.
        strict_status_checks = false
        # Same rules as ship-it: every change through a pull request, no bypass,
        # stale approvals dismissed; one maintainer, so no approval required.
        require_pr_reviews    = true
        admin_bypass          = false
        dismiss_stale_reviews = true
      }

      # dist's release job (release.yml, publish-tap.yml) runs from v* tags, so the
      # environment accepts any ref; HOMEBREW_TAP_SSH_KEY is an environment secret.
      environments = {
        release = {
          deployment_branch_policy = "all"
        }
      }

      # kiwa manages its own .github/ files (workflows, templates, CODEOWNERS).
      inject_standard_files = false
    }
    # GitHub profile repository — README.md is injected via terraform/github/files.tf
    GregoireF = {
      description            = "My GitHub profile. Every card is drawn by a small TypeScript generator and refreshed by GitHub Actions."
      topics                 = ["automation", "bun", "github-actions", "profile-readme", "svg", "typescript"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      delete_branch_on_merge = true
      archived               = false
      # The profile's workflows merge their own pull requests.
      allow_auto_merge = true

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }

      inject_standard_files = false
    }

    telly = {
      description            = "Live French TV and radio for Windows, simple enough for an elderly relative: big tiles, a remote-like keyboard, silent updates."
      topics                 = ["windows", "wpf", "dotnet", "tv", "radio", "iptv", "velopack", "accessibility", "libvlc"]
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
      # Telly manages its own README, LICENSE and .github/ files (workflows, Dependabot).
      inject_standard_files = false

      branch_protection = {
        enabled = true
        # Job names of Telly's own workflows. `ci passed` aggregates format, build, tests with
        # the 80 % coverage gate and the real install/uninstall test. Code scanning jobs are
        # skipped until CODE_SCANNING is set, and a skipped job counts as passed. Titles are
        # checked by ship-it (gitmoji + Conventional Commits), as for kiwa: no commit regex.
        required_status_checks = [
          "ci passed",
          "title",
          "zizmor",
          "actionlint",
          "dependency review",
        ]
        strict_status_checks  = false
        require_pr_reviews    = true
        admin_bypass          = false
        dismiss_stale_reviews = true
      }

      # release.yml runs from v* tags (any ref); the nightly channels.yml runs on main and
      # reads the signing key of the channel list from Doppler (DOPPLER_TOKEN, telly.tf).
      environments = {
        release = {
          deployment_branch_policy = "all"
        }
        channels = {
          deployment_branch_policy = "protected"
        }
      }
    }
  }

  # ---------------------------------------------------------------------------
  # Standard labels applied to every managed repository.
  # Composite key format: "<repo>:<label>" for unique for_each addressing.
  # ---------------------------------------------------------------------------
  standard_labels = {
    # Type
    "bug" = {
      color       = "d73a4a"
      description = "Something isn't working"
    }
    "enhancement" = {
      color       = "a2eeef"
      description = "New feature or request"
    }
    "documentation" = {
      color       = "0075ca"
      description = "Improvements or additions to documentation"
    }
    "security" = {
      color       = "e11d48"
      description = "Security vulnerability or hardening"
    }
    "question" = {
      color       = "d876e3"
      description = "Further information is requested"
    }
    # Domain
    "terraform" = {
      color       = "7c3aed"
      description = "Related to OpenTofu / Terraform"
    }
    "github-actions" = {
      color       = "1d4ed8"
      description = "Related to GitHub Actions workflows"
    }
    "ai" = {
      color       = "059669"
      description = "Related to AI / LLM tooling"
    }
    # Status
    "needs-triage" = {
      color       = "fbbf24"
      description = "Awaiting triage"
    }
    "needs-info" = {
      color       = "fb923c"
      description = "More information needed from the author"
    }
    "in-progress" = {
      color       = "f97316"
      description = "Work in progress"
    }
    "blocked" = {
      color       = "dc2626"
      description = "Blocked by an external dependency"
    }
    # Priority
    "priority:high" = {
      color       = "991b1b"
      description = "High priority — address immediately"
    }
    "priority:medium" = {
      color       = "b45309"
      description = "Medium priority"
    }
    "priority:low" = {
      color       = "1e40af"
      description = "Low priority — nice to have"
    }
    # Domain — secrets management
    "secrets-management" = {
      color       = "7f1d1d"
      description = "Related to secrets management (Doppler, Vault)"
    }
    # Domain — dependencies
    "dependencies" = {
      color       = "0366d6"
      description = "Dependency updates (Dependabot)"
    }
  }

  # ---------------------------------------------------------------------------
  # Repos with a Doppler project + ci config — get a DOPPLER_TOKEN Actions secret.
  # Must be a subset of local.repositories keys.
  # ---------------------------------------------------------------------------
  doppler_repos = toset(["iac", "utils"])

  # Repositories that keep their own labels instead of the standard ones.
  # ship-it brings its own taxonomy (kind/*, size/*, triage/*), applied by
  # `ship sync`, and its issue forms use it (GregoireF/ship-it#7).
  self_managed_labels = toset(["ship-it", "kiwa"])

  # Labels that exist in one repository only: iac's self-service requests (issue forms,
  # .github/ISSUE_TEMPLATE/request-*.yml, and .github/workflows/requests.yml).
  extra_labels = {
    iac = {
      "request:repository" = { color = "5319e7", description = "Self-service: new repository" }
      "request:app"        = { color = "5319e7", description = "Self-service: new app on the cluster" }
      "request:archive"    = { color = "5319e7", description = "Self-service: archive a repository" }
      "request:release"    = { color = "5319e7", description = "Self-service: release the repository module" }
      "request:ready"      = { color = "0e8a16", description = "Validated: the owner runs `just request <n>`" }
      "request:invalid"    = { color = "b60205", description = "The form has errors: see the bot comment" }
      # Owner commands on pull requests (.github/workflows/commands.yml)
      "run:plan"  = { color = "1d76db", description = "Command: OpenTofu plans of this branch, posted here" }
      "run:e2e"   = { color = "1d76db", description = "Command: k3d + Flux end-to-end test of this branch" }
      "run:check" = { color = "1d76db", description = "Command: every gate on this branch" }
    }
  }

  # Flatten repos × labels into a single map for for_each.
  repo_labels = merge(
    merge([
      for repo_name, _ in local.repositories : {
        for label_name, label_cfg in local.standard_labels :
        "${repo_name}:${label_name}" => merge(label_cfg, {
          repository = repo_name
          name       = label_name
        })
      } if !contains(local.self_managed_labels, repo_name)
    ]...),
    merge([
      for repo_name, labels in local.extra_labels : {
        for label_name, label_cfg in labels :
        "${repo_name}:${label_name}" => merge(label_cfg, {
          repository = repo_name
          name       = label_name
        })
      }
    ]...),
  )
}
