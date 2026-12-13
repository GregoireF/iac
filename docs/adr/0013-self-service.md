# ADR 0013 — Every operation is code, a self-service request or a scheduled workflow

- Status: accepted (2026-12-10)

## Context

Operations that need a person (deleting a repository, adding a secret, creating a project) tended to become
lists of commands or home-made operator scripts. Those scripts are a second, untested interface to the
platform; they run with personal credentials and leave no review trail.

## Decision

There is no operator script. Every operation is one of four things:

| Kind | How | Example |
|---|---|---|
| **A change to the code** | a pull request on `iac`; the plan is posted, policies run, the merge applies | add `repositories/<name>.yaml`; `sops edit secrets/github.sops.yaml` |
| **A self-service request** | an issue form; a workflow validates it, then the platform's GitHub App opens the pull request with the plan; the owner merges | new project, archive, decommission, release the module |
| **An owner command** | a `run:*` label on a pull request (only users with triage rights can add one) | `run:plan`, `run:e2e`, `run:check`, `run:release` |
| **A scheduled workflow** | Actions on a cron | drift, conformance, updates, credential expiry, weekly health issue |

Locally, `mise run <task>` runs checks only; the few acts that only a person can do use the standard tool
directly, and are listed in the how-to with the exact command:

- create the owner age key (`rage-keygen --pq=false`) and store it offline;
- upload the CI age key once (`gh secret set SOPS_AGE_KEY`);
- create the platform's GitHub App from its manifest (one click on a prefilled form);
- declare trusted publishers on registries that have no API for it.

### Decommissioning a repository

The `request:decommission` form starts `decommission.yml`, which:

1. backs the repository up (git bundle of every ref, wiki, issues, pull requests and releases as JSON) as
   assets of a release `archive/<name>` on `iac`;
2. opens a pull request that removes `repositories/<name>.yaml` and records the backup in
   `decommissioned.yaml`;
3. on merge, the apply deletes the repository: the policy allows a repository destroy only when it is recorded
   there with an existing backup release ([ADR 0007](0007-policy-as-code.md)).

## Consequences

- Every operation leaves a reviewed pull request, a plan and a workflow run.
- Helper scripts survive only as bodies of checks run by `mise` and CI, and shrink as tools take over.
