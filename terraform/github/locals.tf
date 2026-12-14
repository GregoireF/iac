locals {
  # ---------------------------------------------------------------------------
  # Repositories of the account, one entry each (ADR 0015 gives the reason of each).
  # Baseline (ADR 0016): squash merges only, PR title as subject, signed and linear default branch,
  # tags that cannot move, no wiki, projects or discussions. Files under .github/ come from
  # actionshelf and the .github repository, never from OpenTofu (inject_standard_files = false).
  # Required checks are the job names each repository runs today; they move to actionshelf's single
  # `gate` job when its workflows do.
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
      inject_standard_files  = false

      # No workflow yet: a required check nothing reports would block every change.
      branch_protection = {
        enabled                = true
        required_status_checks = []
        require_pr_reviews     = false
      }
    }

    iac = {
      description            = "One-maintainer platform as code: OpenTofu governs every GitHub repository, Flux reconciles Kubernetes, OPA and Kyverno gate each change. Encrypted state in Git, zero cost, every claim proven in CI."
      topics                 = ["opentofu", "infrastructure-as-code", "iac", "platform-engineering", "gitops", "flux", "kubernetes", "k3d", "policy-as-code", "opa", "kyverno", "sops", "age", "github-actions", "github-app", "devcontainer", "mise", "supply-chain-security", "openssf-scorecard", "self-service"]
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
        enabled = true
        # `ci passed` aggregates every job of ci.yml; `commit policy` runs on every pull request.
        required_status_checks = ["ci passed", "commit policy"]
        strict_status_checks   = false
        require_pr_reviews     = true
        dismiss_stale_reviews  = true
      }

      environments = {
        # Every apply runs in it (_tofu-apply.yml), from main only.
        github = { deployment_branch_policy = "protected" }
        # Tags and publishes a merged release pull request (release.yml), once the owner approves.
        release = { deployment_branch_policy = "protected", reviewers = ["GregoireF"] }
      }
    }

    homebrew-tap = {
      description  = "Homebrew formulae, Scoop manifests and a catalog for the GregoireF command-line tools; each version is verified and install-tested before it is published."
      homepage_url = "https://gregoiref.github.io/homebrew-tap/"
      topics       = ["homebrew", "homebrew-tap", "scoop", "scoop-bucket", "winget", "nix", "package-manager", "cli", "developer-tools", "supply-chain-security"]
      visibility   = "public"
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
      inject_standard_files  = false

      # sync.yml commits to main as the owner, signed with the CI key of the `publish` environment
      # (GregoireF/homebrew-tap ADR 0003): signed commits, no pull request, no bypass.
      branch_protection = {
        enabled                = true
        required_status_checks = []
        require_pr_reviews     = false
      }

      environments = {
        # Holds TAP_SIGNING_KEY (secrets.tf): protected branches only, so a run from another branch cannot sign.
        publish = { deployment_branch_policy = "protected" }
        # Holds WINGET_TOKEN for the WinGet submissions.
        winget = { deployment_branch_policy = "all" }
      }
    }

    addlicense = {
      description = "Command-line tool that adds, checks and removes SPDX license headers in source files, for monorepos and CI."
      topics      = ["go", "cli", "license", "license-headers", "spdx", "reuse", "compliance", "developer-tools", "ci"]
      visibility  = "public"
      has_issues  = true
      # Its former wiki pages live in docs/ (ADR 0017).
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = true
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = true
        strict_status_checks   = false
      }
    }

    addlicense-action = {
      description            = "GitHub Action that adds, checks and removes SPDX license headers with addlicense."
      topics                 = ["github-action", "github-actions", "license", "license-headers", "spdx", "reuse", "compliance", "developer-tools", "ci"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = false
      allow_squash_merge     = true
      allow_rebase_merge     = false
      allow_auto_merge       = true
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      # tag-release.yml pushes its version bump to main and moves the floating major tag (v1) that
      # Marketplace users pin: no pull request rule and no tag protection until the action releases
      # through actionshelf's release pull request (roadmap, phase 3).
      protect_tags = false

      branch_protection = {
        enabled                = true
        required_status_checks = ["Commitlint"]
        require_pr_reviews     = false
        strict_status_checks   = false
      }
    }

    ship-it = {
      description            = "Command-line tool that turns work in progress into a branch, a conventional commit and a GitHub pull request, with checks, a secret scan and undo."
      topics                 = ["go", "cli", "git", "github", "pull-requests", "conventional-commits", "stacked-prs", "developer-tools", "mcp", "ai-agents"]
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
      # The maintainer's own pull requests merge once their checks are green
      # (gh pr merge --auto); contributors' wait for the maintainer.
      allow_auto_merge = true

      branch_protection = {
        enabled = true
        # Job names of ship-it's own workflows. Code scanning jobs are skipped until CODE_SCANNING
        # is set, and a skipped job counts as passed. ci.yml skips the jobs a change does not need
        # (ship-it#146), so `changes`, which decides, is required. `authorship` checks the template's
        # Authorship box (ship-it#147), `changelog` a fragment for user-visible changes (ship-it#164).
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
        # One maintainer with auto-merge: a green pull request merges without catching up first;
        # the CI of each push to main catches what two pull requests break together.
        strict_status_checks  = false
        require_pr_reviews    = true
        dismiss_stale_reviews = true
      }

      # Patch releases are cut from release/<minor> branches (release/0.1), with the checks those
      # branches still run.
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
        }
      }

      environments = {
        # GoReleaser runs from v* tags only.
        release = { deployment_branch_policy = "custom", tag_patterns = ["v*"] }
        # Live tests against the sandbox repository, from main only.
        sandbox = { deployment_branch_policy = "custom", branch_patterns = ["main"] }
      }
    }

    # The only disposable target for every tool's live tests (ADR 0015): pull requests, stacks,
    # merges of every kind, tags. No protection, so tests can do what they need.
    sandbox = {
      description            = "Disposable target of the live tests of the GregoireF tools; its branches, pull requests and tags may be deleted at any time."
      topics                 = ["sandbox", "testing", "integration-testing"]
      visibility             = "public"
      has_issues             = true
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = true
      allow_squash_merge     = true
      allow_rebase_merge     = true
      delete_branch_on_merge = true
      archived               = false
      inject_standard_files  = false
      protect_tags           = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }
    }

    kiwa = {
      description            = "Command-line tool and terminal UI that lists every task of every project on a machine, from their manifests, and runs it; also an MCP server."
      topics                 = ["rust", "cli", "tui", "developer-tools", "task-runner", "monorepo", "workspace", "docker", "devcontainer", "mcp", "ai-agents"]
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
        enabled = true
        # `ci passed` aggregates every CI job, so the matrix changes without touching this list.
        required_status_checks = [
          "ci passed",
          "title",
          "signoff",
          "zizmor",
          "actionlint",
          "dependency review",
        ]
        strict_status_checks  = false
        require_pr_reviews    = true
        dismiss_stale_reviews = true
      }

      # dist's release jobs run from v* tags; CARGO_REGISTRY_TOKEN is an environment secret until
      # crates.io trusted publishing replaces it (ADR 0005).
      environments = {
        release = { deployment_branch_policy = "all" }
      }
    }

    # Profile repository: its workflows draw the cards and merge their own pull requests. The README
    # keeps its hand-written part; iac only adds a generated block between markers (roadmap).
    GregoireF = {
      description            = "Source of the GregoireF GitHub profile: a TypeScript generator draws its README cards, refreshed by GitHub Actions."
      topics                 = ["profile-readme", "github-profile", "typescript", "bun", "svg", "github-actions", "automation"]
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
        required_status_checks = ["Generator", "Workflows"]
        strict_status_checks   = false
        # The profile's workflows push their refreshed cards to main: no pull request rule, and the
        # owner keeps the bypass the profile was set up with.
        require_pr_reviews = false
        admin_bypass       = true
      }
    }

    telly = {
      description            = "Windows app for live French TV and radio, made for elderly users: big tiles, a remote-like keyboard and silent updates."
      topics                 = ["windows", "desktop-app", "wpf", "dotnet", "csharp", "tv", "radio", "iptv", "libvlc", "velopack", "accessibility"]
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
        enabled = true
        # `ci passed` aggregates format, build, tests with the coverage gate and the real install test.
        required_status_checks = [
          "ci passed",
          "title",
          "zizmor",
          "actionlint",
          "dependency review",
        ]
        strict_status_checks  = false
        require_pr_reviews    = true
        dismiss_stale_reviews = true
      }

      environments = {
        # release.yml runs from v* tags.
        release = { deployment_branch_policy = "all" }
        # The nightly channels.yml signs the channel list with CHANNELS_SIGNING_KEY (secrets.tf), on main only.
        channels = { deployment_branch_policy = "protected" }
      }
    }

    # Link-in-bio site for streamers and creators, deployed by Vercel (its Preview and Production
    # environments are Vercel's, left out on purpose).
    bioforge = {
      description            = "Link-in-bio platform for streamers and content creators, built with Astro."
      homepage_url           = "https://bioforge-three.vercel.app"
      topics                 = ["astro", "typescript", "link-in-bio", "creators", "web-app"]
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
        strict_status_checks   = false
        require_pr_reviews     = true
      }
    }

    # A fork of stevemao/github-issue-templates the maintainer once contributed to. The fleet's issue
    # and pull request templates live in .github, so it is archived (ADR 0015): read-only, still visible.
    github-issue-templates = {
      description            = "Archived fork of stevemao/github-issue-templates; the issue and pull request templates of GregoireF live in GregoireF/.github."
      topics                 = []
      visibility             = "public"
      has_issues             = false
      has_wiki               = false
      has_projects           = false
      allow_merge_commit     = true
      allow_squash_merge     = true
      allow_rebase_merge     = true
      delete_branch_on_merge = false
      archived               = true
      inject_standard_files  = false
      protect_tags           = false

      branch_protection = {
        enabled                = false
        required_status_checks = []
      }
    }
    # Fleet norms, shared configurations and libraries, generated from CUE. Its signed root commit
    # went to an unprotected main; its content arrives by pull request, under the ruleset. The
    # required checks come with the workflows actionshelf writes.
    utils = {
      description            = "Shared norms, configurations and libraries of the GregoireF repositories, generated from CUE."
      topics                 = ["cue", "norms", "configuration", "conventions", "platform-engineering"]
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
        strict_status_checks   = false
        require_pr_reviews     = true
      }
    }

    actionshelf = {
      description            = "Keep the GitHub Actions workflows of many repositories in line with one catalog: detect, adopt, sync, and check 13 rules, each with its source."
      homepage_url           = "https://gregoiref.github.io/actionshelf/"
      topics                 = ["github-actions", "ci-cd", "workflows", "supply-chain-security", "devsecops", "cli", "python"]
      visibility             = "public"
      pages                  = true # the documentation, deployed by pages.yml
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

      # release.yml publishes to PyPI from v* tags only, by trusted publishing: the PyPI project
      # trusts this repository, release.yml and this environment, and no token is stored.
      environments = {
        pypi = { deployment_branch_policy = "custom", tag_patterns = ["v*"] }
      }
    }

    actionshelf-catalog = {
      description            = "Reusable GitHub Actions workflows, hardened and least-privilege, pinned by commit SHA, with the index that actionshelf reads."
      topics                 = ["github-actions", "reusable-workflows", "ci-cd", "supply-chain-security", "devsecops", "actionshelf"]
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

    actionshelf-action = {
      description            = "GitHub Action that runs actionshelf in CI: rule checks annotated on the pull request, sync drift, OSPS Baseline and event policy."
      topics                 = ["github-actions", "github-action", "ci-cd", "supply-chain-security", "openssf", "actionshelf"]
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
  }

  # Repository variables that switch jobs on in the repositories' own workflows: code scanning
  # (CodeQL, zizmor's SARIF upload, dependency review) and publishing Scorecard results.
  actions_variables = {
    "ship-it" = { CODE_SCANNING = "true", SCORECARD_PUBLISH = "true" }
    kiwa      = { CODE_SCANNING = "true", SCORECARD_PUBLISH = "true" }
    telly     = { CODE_SCANNING = "true" }
    utils     = { CODE_SCANNING = "true", SCORECARD_PUBLISH = "true" }
    iac       = { IAC_APP_CLIENT_ID = "Iv23li2pQaRPktL7sP4O" } # the App's client ID, not a secret
  }
}
