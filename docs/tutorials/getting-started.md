# Getting started

From a fresh clone to a green `mise run check` and a Kubernetes cluster reconciled by Flux.
Count about 15 minutes the first time, most of it downloads.

## What you need

One of these:

- **VS Code** with the [Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers) extension,
  and Docker (Docker Desktop, or Docker Engine in WSL 2 or on Linux);
- **GitHub Codespaces**, from the repository page: nothing to install.

Nothing else is installed on your machine: every tool lives in the container.

## What happens

```mermaid
sequenceDiagram
  autonumber
  actor You
  participant VS as VS Code / Codespaces
  participant B as Docker build
  participant C as Dev container
  participant K as k3d cluster
  participant F as Flux
  You->>VS: Reopen in Container
  VS->>B: .devcontainer/Dockerfile (Debian, pinned digest)
  B->>B: mise install --locked: every tool, checksum-verified
  VS->>C: start, docker-in-docker feature
  C->>C: mise run setup (git hooks)
  You->>C: mise run check
  You->>C: mise run up
  C->>K: k3d registry + cluster
  C->>F: flux install, push kubernetes/ as an OCI artifact
  F->>K: reconcile infrastructure, then apps
```

## 1. Open the container

In VS Code, open the repository folder, then run **Dev Containers: Reopen in Container** from the command
palette. The first build installs every tool listed in [`mise.toml`](../../mise.toml), at the versions and
checksums recorded in `mise.lock`. Later starts reuse the image.

> Set `GITHUB_TOKEN` in your environment before the first build (`gh auth token` prints one): mise downloads
> from GitHub releases, and a token lifts the anonymous rate limit. It is passed as a build secret, never
> stored in the image.

## 2. Look at what you can run

```bash
mise tasks
```

Every task has a description. [Commands](../reference/commands.md) lists them with their CI equivalent.

## 3. Run every gate

```bash
mise run check
```

It runs, in parallel where it can: formatting, `tofu validate`, tflint, `tofu test`, the norms schema check,
OPA tests, kubeconform and Kyverno, ansible-lint, actionlint and zizmor, Trivy and Checkov. CI runs the same
tasks with the same versions, so a green run here means a green pull request
([ADR 0002](../adr/0002-solo-flow.md)).

## 4. Start the cluster

```bash
mise run up
kubectl get nodes
flux get kustomizations      # infrastructure and apps: Ready
kubectl -n apps get pods     # podinfo, under the "restricted" Pod Security Standard
```

Change a manifest under `kubernetes/`, then `mise run up` again: Flux reconciles your uncommitted change
([how it works](../explanation/gitops.md)). `mise run down` deletes the cluster.

## Next

- [Add a repository](../how-to/add-a-repository.md) to follow the OpenTofu flow.
- [Delivery pipeline](../explanation/pipeline.md) to see what happens after a push.
