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
# The release key of mise (https://mise.jdx.dev/gpg-key.pub): its checksums must carry this signature
ARG MISE_GPG_FINGERPRINT=24853EC9F655CE80B48E6C3A8B81C9D17413A06D
# A user name, not a secret (DL3064 matches the word "user")
# hadolint ignore=DL3064
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# System packages, with the Debian security fixes the base image does not have yet, then mise from its
# GitHub release. The apt repository of mise keeps only the latest
# version, so a pinned version comes from the release: its checksums are signed with the key of
# https://mise.jdx.dev/gpg-key.pub, and the archive must match them.
# hadolint ignore=DL3008,DL3003
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt/lists,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
 && apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && apt-get install -y --no-install-recommends \
      bash-completion ca-certificates curl git gnupg jq less openssh-client python3 sudo unzip xz-utils \
 && arch="$(dpkg --print-architecture | sed 's/amd64/x64/')" \
 && archive="mise-v${MISE_VERSION}-linux-${arch}.tar.gz" \
 && release="https://github.com/jdx/mise/releases/download/v${MISE_VERSION}" \
 && tmp="$(mktemp -d)" && cd "${tmp}" \
 && export GNUPGHOME="${tmp}/gnupg" && install -d -m 0700 "${GNUPGHOME}" \
 && curl -fsSL https://mise.jdx.dev/gpg-key.pub | gpg --batch --quiet --import \
 && curl -fsSLO "${release}/SHASUMS256.asc" -O "${release}/${archive}" \
 && gpg --batch --quiet --status-fd 1 --output SHASUMS256.txt --decrypt SHASUMS256.asc \
      | grep -q "^\[GNUPG:\] VALIDSIG ${MISE_GPG_FINGERPRINT} " \
 && sha256sum --check --ignore-missing --strict SHASUMS256.txt | grep -qx "\(\./\)\?${archive}: OK" \
 && tar -xzf "${archive}" \
 && install -m 0755 mise/bin/mise /usr/local/bin/mise \
 && cd / && rm -rf "${tmp}" \
 && mise --version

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
# Downloads stay in a BuildKit cache: faster rebuilds, and no archive left in the image. The Go module
# cache of the go: tools goes there too: module sources (test keys included) never reach a layer.
# The activation line must stay literal in .bashrc: it is evaluated by each shell (SC2016 is intended).
# uv installs every Python tool, so the interpreter's own pip goes: it only carried a pkg_resources
# vendored from an old setuptools, which Trivy reports.
# hadolint ignore=SC2016
RUN --mount=type=secret,id=github_token,env=GITHUB_TOKEN,uid=${USER_UID} \
    --mount=type=cache,target=/home/${USERNAME}/.cache,uid=${USER_UID},gid=${USER_GID},sharing=locked \
    export UV_LINK_MODE=copy GOMODCACHE=/home/${USERNAME}/.cache/go-mod \
 && mise trust --yes mise.toml \
 && mise install --locked aqua:astral-sh/uv core:python \
 && "$(mise where core:python)/bin/python3" -m pip uninstall --yes --quiet pip \
 && mise install --locked \
 && mise reshim \
 && echo 'eval "$(mise activate bash)"' >> "/home/${USERNAME}/.bashrc"

WORKDIR /workspaces/iac
