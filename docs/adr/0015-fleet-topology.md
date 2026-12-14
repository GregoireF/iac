# ADR 0015 — Fleet topology: one repository per release identity

- Status: accepted (2026-12-11)

## Context

The account grew one repository at a time. Some splits follow no rule: addlicense ships one version
through four repositories (CLI, action, npm wrapper, WinGet manifests). Some repositories are dead
experiments, and others are sandboxes that each tool recreates. The account is also the maintainer's showcase.
Every repository should earn its place, look like the others and be created, changed and removed by `iac`.

A single monorepo was considered and rejected. It would mix release cadences, registries and permission
scopes, and it would hide each product behind one page, one star count and one issue tracker.

## Decision

A repository exists for exactly one of these reasons. The first that applies wins.

1. **A platform constraint requires it.** One action per repository with `action.yml` at the root
   (Marketplace). A `homebrew-` prefix (Homebrew taps). `<user>/<user>` (profile README).
   `<user>/.github` (default community files). `<user>.github.io` (user site).
2. **It holds a different blast radius.** `iac` holds the administration credentials. It stays alone so that
   no product workflow can reach them.
3. **It is a release identity.** One version, one changelog, one audience. Everything that ships under that
   version lives in the same repository: the CLI, its npm wrapper and its package manifests. A product becomes
   a monorepo (workspaces) only when its packages are released together.

Everything else merges into the repository it serves, or is deleted.

## Inventory

| Repository | Reason | Fate |
|---|---|---|
| `iac` | 2 | Recreated under the same name with a clean history, public. It adopts the existing repositories with `import` blocks into a new encrypted state; the maintainer deletes the old repository once the new one passes its first plan |
| `utils` | 3 (norms) | Recreated (CUE norms); the old TypeScript repository was deleted by the maintainer |
| `templates` | 3 (Copier templates) | New, flagged as a GitHub template repository ([ADR 0009](0009-golden-path.md)) |
| `.github` | 1 | Kept, files generated from utils |
| `GregoireF` | 1 | Kept (profile) |
| `ship-it`, `kiwa`, `telly`, `bioforge` | 3 | Kept, brought to the fleet norms |
| `addlicense` | 3 | Publishes every channel from one tag: the npm wrapper (`npm/`) and the WinGet manifests (an automated pull request to `microsoft/winget-pkgs`) are generated at each release. The former `addlicense-npm` and `addlicense-winget` repositories were deleted; their content is rebuilt, not migrated |
| `addlicense-action` | 1 | Kept separate for its Marketplace listing; it pins the addlicense release it runs |
| `homebrew-tap` | 1 | Kept: Homebrew formulae and the Scoop bucket |
| `sandbox` | 3 (test target) | `ship-it-sandbox` renamed; the only disposable target for every tool's live tests |
| `github-issue-templates` | — | A fork the maintainer contributed to. Archived by `iac` on 2026-12-14: the fleet's templates live in `.github` |
| `notiftk`, `dd-toolkit`, `forge-ui` | — | Deleted by the maintainer during the 2026-12 cleanup |
| `actionshelf`, `actionshelf-catalog`, `actionshelf-action`, `portfolio`, `wrapped-github` | — | Local only; each is decided by this rule at its publication |

## Consequences

- The account goes from 18 public repositories to about 12, and each has a stated reason.
- Creating a repository needs a reason from the list above. The request form asks for it, and the policy
  refuses a repository whose `reason` is missing ([ADR 0007](0007-policy-as-code.md)).
- Merging addlicense removes two release pipelines and lets one tag publish every channel.
- Deletions are irreversible. The 2026-12 cleanup ran by hand, before this repository existed to run it; from
  now on deletions only run through the decommission flow, after the backup release is verified.
