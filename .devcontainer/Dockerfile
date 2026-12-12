# syntax=docker/dockerfile:1.19
# check=error=true
#
# The development environment of iac (docs/adr/0014-dev-environment.md): every tool of mise.toml,
# at the versions of mise.lock, for a non-root user. The same image runs in VS Code, Codespaces,
# agents and the `devcontainer` CI job, so "works on my machine" means "works in CI".

# renovate: datasource=docker depName=debian
ARG DEBIAN_IMAGE=debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0

FROM ${DEBIAN_IMAGE}

# renovate: datasource=github-releases depName=jdx/mise
ARG MISE_VERSION=2026.12.6
# A user name, not a secret (DL3064 matches the word "user")
# hadolint ignore=DL3064
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# System packages, then mise from its signed apt repository (https://mise.jdx.dev/installing-mise.html#apt).
# hadolint ignore=DL3008
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      bash-completion ca-certificates curl git gnupg jq less openssh-client python3 sudo unzip xz-utils \
 && install -d -m 0755 /etc/apt/keyrings \
 && curl -fsSL https://mise.jdx.dev/gpg-key.pub | gpg --dearmor -o /etc/apt/keyrings/mise-archive-keyring.gpg \
 && echo "deb [signed-by=/etc/apt/keyrings/mise-archive-keyring.gpg arch=$(dpkg --print-architecture)] https://mise.jdx.dev/deb stable main" \
      > /etc/apt/sources.list.d/mise.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends "mise=${MISE_VERSION}"

# A non-root user with sudo (the docker-in-docker feature and apt need it), as the devcontainer spec expects.
RUN groupadd --gid "${USER_GID}" "${USERNAME}" \
 && useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --shell /bin/bash "${USERNAME}" \
 && echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}" \
 && chmod 0440 "/etc/sudoers.d/${USERNAME}"

USER ${USERNAME}
ENV MISE_DATA_DIR=/home/${USERNAME}/.local/share/mise \
    MISE_YES=1 \
    PATH=/home/${USERNAME}/.local/share/mise/shims:/home/${USERNAME}/.local/bin:${PATH}
WORKDIR /home/${USERNAME}/toolchain

# Tools only: the repository itself is mounted at run time. A GitHub token, passed as a BuildKit
# secret, lifts the API rate limit of mise's aqua and github backends; it never lands in a layer.
COPY --chown=${USERNAME}:${USERNAME} mise.toml mise.lock ./
COPY --chown=${USERNAME}:${USERNAME} .mise/locks/ .mise/locks/
# Downloads stay in a BuildKit cache: faster rebuilds, and no archive left in the image.
# The activation line must stay literal in .bashrc: it is evaluated by each shell (SC2016 is intended).
# hadolint ignore=SC2016
RUN --mount=type=secret,id=github_token,env=GITHUB_TOKEN,uid=${USER_UID} \
    --mount=type=cache,target=/home/${USERNAME}/.cache,uid=${USER_UID},gid=${USER_GID},sharing=locked \
    export UV_LINK_MODE=copy \
 && mise trust --yes mise.toml \
 && mise install --locked aqua:astral-sh/uv core:python \
 && mise install --locked \
 && mise reshim \
 && echo 'eval "$(mise activate bash)"' >> "/home/${USERNAME}/.bashrc"

WORKDIR /workspaces/iac
