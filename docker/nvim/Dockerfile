FROM ubuntu:24.04

ARG TARGETARCH
ARG NVIM_VERSION=nightly

ENV DEBIAN_FRONTEND=noninteractive \
  LANG=C.UTF-8 \
  TERM=xterm-256color \
  XDG_CONFIG_HOME=/root/.config \
  XDG_DATA_HOME=/root/.local/share \
  XDG_STATE_HOME=/root/.local/state \
  XDG_CACHE_HOME=/root/.cache

RUN apt-get update && apt-get install -y --no-install-recommends \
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

RUN case "${TARGETARCH}" in \
  amd64) NVIM_ARCH=x86_64 ;; \
  arm64) NVIM_ARCH=arm64 ;; \
  *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac \
  && curl -fsSL "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-${NVIM_ARCH}.tar.gz" \
  | tar -xz -C /opt \
  && ln -s /opt/nvim-linux-${NVIM_ARCH}/bin/nvim /usr/local/bin/nvim

# Go toolchain
ARG GO_VERSION=1.24.5
RUN curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${TARGETARCH}.tar.gz" | tar -xz -C /usr/local
ENV PATH="/usr/local/go/bin:/root/go/bin:${PATH}"

# tree-sitter CLI
RUN npm install -g tree-sitter-cli

WORKDIR /workspace

CMD ["nvim"]
