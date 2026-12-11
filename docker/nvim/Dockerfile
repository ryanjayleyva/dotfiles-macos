# syntax=docker/dockerfile:1

# Pinned by digest (multi-arch index). Refresh deliberately:
#   docker buildx imagetools inspect ubuntu:24.04
FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

# Set automatically by BuildKit (amd64 | arm64).
ARG TARGETARCH

# Neovim release tag. Default is a pinned release with checksums below.
# For nightly: --build-arg NVIM_VERSION=nightly (checksums are then skipped,
# because nightly changes daily and upstream publishes none; build prints a warning).
# For another tag, override NVIM_VERSION and both checksums
# (GitHub release page shows each asset's sha256).
ARG NVIM_VERSION=v0.13.0
ARG NVIM_SHA256_X86_64=c5729f72f4e1928b5a986237f6b9e0751471724734389c3d6110dab857a805a0
ARG NVIM_SHA256_ARM64=2b7008f7f7dbf794b5d9e9a21422d629b4e46df98954b67eca1e0700c21f98b8
ARG GO_VERSION=1.24.5
# sha256 of go${GO_VERSION}.linux-<arch>.tar.gz (from https://go.dev/dl/).
# Override both when changing GO_VERSION.
ARG GO_SHA256_AMD64=10ad9e86233e74c0f6590fe5426895de6bf388964210eac34a6d83f38918ecdc
ARG GO_SHA256_ARM64=0df02e6aeb3d3c06c95ff201d575907c736d6c62cfa4b6934c11203f1d600ffa
ARG TREE_SITTER_CLI_VERSION=0.27.2
# Non-root user
ARG USERNAME=nvim
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
  LANG=C.UTF-8 \
  TERM=xterm-256color

SHELL ["/bin/bash", "-euo", "pipefail", "-c"]

# System packages (apt cache removed in the same layer).
RUN apt-get update \
  && apt-get install -y --no-install-recommends \
  ca-certificates \
  git \
  curl \
  wget \
  unzip \
  tar \
  gzip \
  xz-utils \
  ripgrep \
  fd-find \
  build-essential \
  nodejs \
  npm \
  python3 \
  python3-pip \
  python3-venv \
  tmux \
  clangd \
  clang-format \
  locales \
  && ln -s "$(command -v fdfind)" /usr/local/bin/fd \
  && rm -rf /var/lib/apt/lists/*

# Neovim (HTTPS, fails on download/extract errors, checksum-verified unless nightly).
RUN case "${TARGETARCH}" in \
  amd64) NVIM_ARCH=x86_64; NVIM_SHA256="${NVIM_SHA256_X86_64}" ;; \
  arm64) NVIM_ARCH=arm64; NVIM_SHA256="${NVIM_SHA256_ARM64}" ;; \
  *) echo "unsupported arch: '${TARGETARCH}' (use amd64 or arm64)" >&2; exit 1 ;; \
  esac \
  && curl --proto '=https' --tlsv1.2 -fsSL --retry 3 \
  -o /tmp/nvim.tar.gz \
  "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-${NVIM_ARCH}.tar.gz" \
  && if [ "${NVIM_VERSION}" = "nightly" ]; then \
      echo "WARNING: nightly Neovim is not checksum-verified or reproducible" >&2; \
    else \
      [ -n "${NVIM_SHA256}" ] || { echo "NVIM_SHA256_* required for ${NVIM_VERSION}" >&2; exit 1; }; \
      echo "${NVIM_SHA256}  /tmp/nvim.tar.gz" | sha256sum -c -; \
    fi \
 && tar -xzf /tmp/nvim.tar.gz -C /opt \
  && ln -s "/opt/nvim-linux-${NVIM_ARCH}/bin/nvim" /usr/local/bin/nvim \
  && rm -f /tmp/nvim.tar.gz \
  && nvim --version | head -n1

# Go toolchain (checksum-verified, Go uses the same arch names as Docker).
RUN case "${TARGETARCH}" in \
  amd64) GO_SHA256="${GO_SHA256_AMD64}" ;; \
  arm64) GO_SHA256="${GO_SHA256_ARM64}" ;; \
  *) echo "unsupported arch: '${TARGETARCH}' (use amd64 or arm64)" >&2; exit 1 ;; \
  esac \
  && curl --proto '=https' --tlsv1.2 -fsSL --retry 3 \
  -o /tmp/go.tar.gz \
  "https://go.dev/dl/go${GO_VERSION}.linux-${TARGETARCH}.tar.gz" \
  && echo "${GO_SHA256}  /tmp/go.tar.gz" | sha256sum -c - \
  && tar -xzf /tmp/go.tar.gz -C /usr/local \
  && rm -f /tmp/go.tar.gz \
  && /usr/local/go/bin/go version

# tree-sitter CLI (pinned).
RUN npm install -g --no-audit --no-fund "tree-sitter-cli@${TREE_SITTER_CLI_VERSION}" \
  && npm cache clean --force \
  && rm -rf /root/.npm /tmp/* \
  && tree-sitter --version

# Unprivileged user.
RUN if id ubuntu >/dev/null 2>&1; then userdel -r ubuntu; fi \
  && groupadd --gid "${USER_GID}" "${USERNAME}" \
  && useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --shell /bin/bash "${USERNAME}" \
  && mkdir -p "/workspace" \
  "/home/${USERNAME}/.config/nvim" "/home/${USERNAME}/.local/share/nvim" \
  "/home/${USERNAME}/.local/state/nvim" "/home/${USERNAME}/.cache/nvim" \
  && chown -R "${USER_UID}:${USER_GID}" /workspace "/home/${USERNAME}"

ENV HOME=/home/${USERNAME} \
  XDG_CONFIG_HOME=/home/${USERNAME}/.config \
  XDG_DATA_HOME=/home/${USERNAME}/.local/share \
  XDG_STATE_HOME=/home/${USERNAME}/.local/state \
  XDG_CACHE_HOME=/home/${USERNAME}/.cache \
  PATH="/usr/local/go/bin:/home/${USERNAME}/go/bin:${PATH}"

USER ${USERNAME}
WORKDIR /workspace

CMD ["nvim"]
