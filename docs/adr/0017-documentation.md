# ADR 0017 — Documentation: Markdown in the repository, Pages for products, no wikis

- Status: accepted (2026-12-13)

## Context

Documentation lived in three places. `docs/` in each repository, in Markdown; GitHub wikis, which
addlicense filled by syncing its `wiki/` folder with a workflow; and a GitHub Pages site for the tap's
catalog. A wiki is a separate git repository: it is not reviewed in pull requests, not versioned with the
code, and not checked by the documentation linters. Syncing a folder into it gave two copies of every page.

## Decision

| Where | What |
|---|---|
| `docs/` and `README.md` of the repository | The only source. Markdown, organised by [Diátaxis](https://diataxis.fr) (tutorials, how-to, reference, explanation), in English, reviewed in pull requests like the code |
| GitHub Pages | Only for user-facing products: `ship-it`, `kiwa`, `addlicense`, `actionshelf`, and the `homebrew-tap` catalog. The site is built in CI from the repository's Markdown (and the tap's data files); nothing is written on the site by hand |
| GitHub wiki | Off in every repository (`has_wiki = false`, set by `iac`) |
| `iac` and the other repositories | Markdown only, read on GitHub; no site |

A repository with a site sets its `homepage_url` in `iac` to the site. Others leave it empty.

## Consequences

- One copy of each page, reviewed with the change it documents, and checked by the same linters.
- addlicense moves its `wiki/` pages into `docs/` and retires its wiki-sync workflow; its README links to
  `docs/` instead of the wiki, and `iac` turns its wiki off. Every wiki page was a copy of a file in the
  repository, so nothing is lost.
- Each product's Pages workflow is one change in that repository, listed in the roadmap; until it ships, the
  product's `homepage_url` stays empty rather than pointing to a missing site.
