# ADR 0014 — One development environment: a dev container built from `mise.toml`

- Status: accepted (2026-12-11)
- Replaces: the WSL distribution built by `scripts/wsl/new-distro.ps1` and the Ansible `workstation` role

## Context

The workstation was a WSL distribution made by a home-made PowerShell script, then provisioned by an Ansible
role that downloaded twenty tools by hand. It worked on one Windows PC only, could not serve Codespaces or
cloud agents, and kept a second list of tool versions next to CI's.

## Decision

- **`.devcontainer/`** is the environment, in the open [Dev Container](https://containers.dev) format that VS
  Code, Codespaces, the `devcontainer` CLI and coding agents all read.
- **The image is built from our own Dockerfile**, held to the same standard as any image we ship:
  - base `debian:trixie-slim` pinned by digest; BuildKit `check=error=true`; hadolint clean;
  - mise from its signed apt repository, at a pinned version;
  - every tool of `mise.toml` installed with `mise install --locked`, so the versions and checksums are those
    of `mise.lock`, for `linux-x64` and `linux-arm64`;
  - a non-root user; the GitHub token used to avoid API rate limits is a BuildKit secret, never in a layer;
  - `.dockerignore` sends only the tool pins to the build: the repository is mounted at run time.
- **Docker inside** comes from the official `docker-in-docker` feature, pinned by digest: k3d (`mise run up`)
  and the docs checks run containers.
- **Proven in CI**: the `devcontainer` job builds the image and runs `mise run check` inside it, so the
  environment cannot drift from CI. Images pushed from `main` go to GHCR, signed with cosign (keyless) and
  attested (SBOM and build provenance), and are scanned with Trivy.
- Ansible stays for what it is good at here: bootstrapping the cluster (`k3d_cluster`, `flux_bootstrap`),
  proven by `k8s-e2e`.

## Consequences

- One command on any machine with Docker: open the folder in VS Code, "Reopen in Container".
- Commit signing uses the SSH agent VS Code forwards into the container; no key is copied into the image.
- `scripts/wsl/`, `ansible/roles/workstation` and Molecule are removed.
