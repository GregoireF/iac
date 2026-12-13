# Release iac

A release of iac is one label and one approval: ship-it proposes the version and the notes, a pull request
writes them into `CHANGELOG.md` (created by the first release), and the `release` environment waits for you before
the tag and the GitHub release are created ([`release.yml`](../../.github/workflows/release.yml)).

```mermaid
flowchart LR
  ask["run:release label<br/>or manual run"] --> plan["ship release plan<br/>on main"]
  plan --> pr["PR chore(release): vX.Y.Z<br/>CHANGELOG.md, signed by the App"]
  pr -->|"checks green, you merge"| env{"release environment<br/>you approve"}
  env --> rel["tag vX.Y.Z and GitHub release (immutable)<br/>source, SBOM, attestations"]
```

## What you do

1. Ask for a release, in either way:
   - add the `run:release` label to any open pull request: the plan runs on `main`, whatever the branch;
   - or run the workflow: `gh workflow run release.yml --ref main`.
2. Read the release pull request `chore(release): vX.Y.Z`. Its description holds the notes; the version
   follows the commits since the last tag (`ship release plan` prints the same thing locally).
3. Approve and merge it once `ci passed` and `commit policy` are green.
4. Approve the `publish` job of the `release` run (**Actions → release → Review deployments**). The tag
   and the release follow, with the notes of the version's section of `CHANGELOG.md`.

When no commit since the last tag calls for a release (only `docs`, `chore`, `ci`…), the run says so and
opens nothing.

## What a release holds

| File | What it is |
|---|---|
| `iac-vX.Y.Z.tar.gz` | The source at the tag (`git archive`) |
| `iac-vX.Y.Z.cdx.json` | [CycloneDX](https://cyclonedx.org) SBOM from `mise run sbom`: the Python tool locks (Trivy), every tool of `mise.lock` with its checksum, the OpenTofu providers, the Helm charts Flux pulls |

Both files carry a build provenance attestation, and the SBOM is attested as the archive's bill of
materials. Check them with `gh`:

```bash
gh release download v0.1.0 -R GregoireF/iac
gh attestation verify iac-v0.1.0.tar.gz -R GregoireF/iac
gh attestation verify iac-v0.1.0.tar.gz -R GregoireF/iac --predicate-type https://cyclonedx.org/bom
```

## How the version and the notes are chosen

- [`ship release plan`](https://github.com/GregoireF/ship-it/blob/main/docs/reference/cli.md#ship-release-plan)
  reads the commits since the highest `vX.Y.Z` tag: a `feat` is a minor version, a `fix` a patch; before
  1.0.0 a breaking change is a minor version. The first release is `0.1.0`.
- The notes are the fragments of `changelog.d/` when there are some, otherwise one line per commit that
  calls for a release, in its [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) section.
- `CHANGELOG.md` is written by the release pull request only. `[Unreleased]` stays empty: anything written
  under it is replaced by the next release's notes. To change the notes, edit the release pull request
  before merging it, or add a fragment to `changelog.d/` and ask again.

## Why it is built this way

- The pull request is opened by the `gregoiref-iac` App: its commit is made through the API, so GitHub
  signs it, and the pull request runs the required checks (a pull request opened with the workflow's own
  token would not).
- Asking again replaces the release branch with a fresh one from `main`, so the changelog is never
  written twice.
- Releases are immutable on every repository ([ADR 0016](../adr/0016-fleet-baseline.md)): the release is
  created as a draft, its files are attached, then it is published, which creates the tag.
- The `release` environment is declared in `terraform/github` (protected branches, the owner as required
  reviewer), like every other setting of the account.
