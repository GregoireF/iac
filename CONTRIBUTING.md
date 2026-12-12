# Contributing

This is a one-maintainer repository. The rules below keep its history clean and its checks honest;
the reasons are in [ADR 0002: solo flow](docs/adr/0002-solo-flow.md).

## Set up

Open the repository in its dev container ([Getting started](docs/tutorials/getting-started.md)).
It installs every tool from `mise.toml` and the git hooks.

## Make a change

```mermaid
flowchart LR
  branch["branch"] --> work["change"] --> check["mise run check<br/>(+ docs:lint for docs)"]
  check --> commit["ship: signed,<br/>signed-off commit"] --> pr["pull request<br/>plan posted"]
  pr --> gate{"ci passed?"}
  gate -- yes --> merge["merge to main<br/>CI applies the reviewed plan"]
```

1. One topic per pull request, small enough to read in one sitting.
2. `mise run check` is green before you push: it runs the same tasks as CI.
3. Every change to `main` goes through a pull request. Infrastructure changes are applied by CI, from the
   plan you read in the pull request.

## Commits

Write commits with [ship-it](https://github.com/GregoireF/ship-it): `ship` follows
[`.github/ship.json`](.github/ship.json), whose types and lengths come from utils' norms.

- [Conventional Commits](https://www.conventionalcommits.org/): `feat(policy): refuse repository deletion`.
  Subject in lower case, 50 characters at most, imperative. A body only when the reason is not obvious.
- **SSH-signed** (`commit.gpgsign=true`, `gpg.format=ssh`) and **signed off** (`git commit -s`,
  [DCO](https://developercertificate.org/)). GitHub's vigilant mode flags anything unsigned.
- **One accountable author**: the maintainer, or the platform's GitHub App on a self-service pull request.
  The commit-msg hook and `commit-policy.yml` reject co-author and generated-by trailers.

`mise run commits` checks every commit of a branch against `origin/main`.

## Docs

Pages follow [Diátaxis](https://diataxis.fr) under `docs/`, in English; diagrams are Mermaid.
`mise run docs:lint` must pass: markdownlint, typos, links and every diagram renders.
A decision that changes the platform gets an ADR in `docs/adr/`.

## Skipping hooks

`SKIP=<hook-id> git commit …` skips one hook. CI runs the same checks, so a skipped hook only moves the
failure later.
