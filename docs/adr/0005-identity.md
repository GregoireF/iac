# ADR 0005 — Identity: trusted publishing and short-lived tokens, everywhere they exist

- Status: accepted (2026-12-10), amended (2026-12-13: the App's user access token creates repositories;
  releases are pulled downstream instead of dispatched)

## Context

The platform held long-lived tokens: an HCP team token, Doppler service tokens, an npm token (npm revoked
classic tokens on 2025-12-09 and caps write tokens at 90 days), personal access tokens for dispatch and
WinGet, a signing key for the tap.

## Decision

| Need | Credential | Lifetime |
|---|---|---|
| OpenTofu → GitHub API | GitHub App `gregoiref-iac`, token minted per job by `actions/create-github-app-token` | 1 hour |
| Repository creation in the personal account (an installation token cannot) | same App, user access token from a refresh token the apply rotates; kept alive monthly | 8 hours (refresh: 6 months after last use) |
| addlicense → addlicense-action and the tap | none: each pulls new releases on a schedule, so no token crosses repositories | — |
| npm (`addlicense-npm`) | npm trusted publishing (OIDC) | per run |
| crates.io (`kiwa`) | crates.io trusted publishing (OIDC) | per run |
| PyPI (`actionshelf`) | PyPI trusted publishing (OIDC) | per run |
| NuGet, when a package is published | nuget.org trusted publishing (OIDC) | per run |
| Signing releases and OCI artifacts | cosign keyless + GitHub artifact attestations | per run |
| WinGet submissions | fine-grained PAT, `public_repo` on the fork only — no OIDC exists | 1 year, inventoried |
| Tap commit signing | SSH signing key of the tap's `publish` environment | 1 year, inventoried |
| App private key, CI age key | GitHub Actions secrets | 1 year, inventoried |

Every remaining long-lived credential is in `secrets/inventory.yaml` with its rotation command.

## Consequences

- The apply acts as the owner through the App: no permission beyond the App's, and no long-lived
  personal token. The refresh token rotates on every use; if it is ever refused, the apply stops and the
  owner authorizes the App again ([Authorize the App](../how-to/authorize-the-app.md)).

- No personal access token reaches OpenTofu; the App's permissions are the written contract of what
  automation may do. `administration: write`, needed for settings and rulesets, also allows deleting a
  repository: that power is bounded by `prevent_destroy` and by the policy, which allows a destroy only for a
  repository decommissioned with a verified backup ([ADR 0013](0013-self-service.md)).
- Each trusted-publishing switch is one change in the consuming repository's workflow, listed in the roadmap.
