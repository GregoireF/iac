# ADR 0009 — Golden path: Copier templates, utils norms, one automated path

- Status: accepted (2026-12-10)

## Context

New projects were started by copying files from the last one; each copy drifted, and an improvement made in
one project never reached the others. An agency starts every project from a template with a questionnaire
(the cookiecutter model). The maintainer's tools already own part of a project's files: **utils** holds the
norms and generates configs, **actionshelf** applies them and keeps them current (utils ADR 0003), **ship-it**
owns labels and the roadmap. A template must not become a second source for those files.

## Decision

### Templates: Copier

The templates live in **`GregoireF/templates`**, built with [Copier](https://copier.readthedocs.io/), the
successor of cookiecutter's model: Jinja files and a questionnaire, plus what cookiecutter lacks:

- conditional questions and validators (a CLI asks for distribution channels, a library does not);
- post-generation tasks;
- `copier update`, a three-way merge of a newer template version into an existing project, using the answers
  recorded in `.copier-answers.yml`.

**Questionnaire**: name, description, visibility, stack (Go, Rust, TypeScript/Bun, .NET, Python, docs/infra),
kind (CLI, library, application, MCP server, agent skill, site), distribution (tap, Scoop, WinGet, npm,
crates.io, PyPI, NuGet, container), license, Pages, dev container.

**What a template owns (day 0)**: the code skeleton of the stack and kind, compiling with one test; README
(why, in 30 seconds); `AGENTS.md`; `ROADMAP.md` with a first milestone; Diátaxis docs with ADR 0001;
`.github/utils.cue`, the repository's overlay, written from the answers.

**The overlay** (`.github/utils.cue`, utils ADR 0003):

- the template writes it once, from the answers: the repository's profile (utils' `#Repository`: stack, kind,
  channels…) and nothing else; it never sets a value the utils base locks;
- the post-generation task validates it with `cue vet` against utils' `#Overlay` before `actionshelf sync`;
- after day 0 it belongs to the repository: it is listed in Copier's `_skip_if_exists`, so `copier update`
  never rewrites it, and actionshelf reads it without regenerating it.

**What a template never contains (day N)**: workflows, lint and format configs, `mise.toml`, Dependabot,
community files, labels. utils generates them, actionshelf writes them, ship-it creates the labels.

### One automated path

1. **Request**: the `request:repository` issue form asks Copier's questions; a workflow validates the answers
   against utils' `#Repository` and the platform's App opens the pull request ([ADR 0013](0013-self-service.md)).
2. **Repository**: `repositories/<name>.yaml` is added to `iac`; `terraform/github` reads that folder, so the
   pull request shows the plan (repository, rulesets from utils' norms, environments, trusted-publishing
   environments, secrets).
3. **Generation**: after the apply, `copier copy` renders the project; its tasks run `actionshelf sync`,
   `ship sync` and `ship roadmap sync`.
4. **Delivery**: the first signed commit is pushed and `ship` opens the first pull request; the request issue
   closes when it is green and merged.

### Updates

- Template improvements: a scheduled `iac` job runs `copier update` on every templated project and opens a
  pull request where the template moved.
- Norm and workflow improvements: a utils release, then actionshelf's fleet sync, one pull request per
  repository.

## Proof

The template's CI renders every stack × kind combination, runs `actionshelf sync` on it, then its own gates
(`mise run test`, zizmor, actionlint, `actionshelf check`, `ship check gates`), and runs `copier update` from
the previous template release to prove updates merge cleanly. A red rendering blocks the template release.
The evidence page lists the combinations proven ([ADR 0011](0011-evidence.md)).

## Consequences

- One source per file: templates for day-0 code and docs, utils for norms, actionshelf for applying them.
- Existing projects adopt a template one by one (`copier copy` over the project, then review), telly first.
