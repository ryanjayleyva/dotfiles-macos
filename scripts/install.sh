#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles-macos}"
DOTFILES_REPO="https://github.com/ryanjayleyva/dotfiles-macos.git"

CURRENT_STEP="startup"

warn() {
  printf 'Warning: %s\n' "$*" >&2
}

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

report_failure() {
  local status=$?

  if ((status != 0)); then
    printf '\nInstall failed in %s with exit code %d.\n' "$CURRENT_STEP" "$status" >&2
    printf '%s\n' 'Fix the error above and run the script again.' >&2
  fi
}

run_step() {
  CURRENT_STEP="$1"
  printf '\n==> %s\n' "$1"
  "$1"
}

check_platform() {
  if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
    die 'Unsupported platform. Apple Silicon only.'
  fi
}

is_installed() {
  command -v "$1" &>/dev/null
}

load_homebrew() {
  eval "$(/opt/homebrew/bin/brew shellenv)"
}

install_homebrew() {
  if ! is_installed brew; then
    # Read sudo input from the terminal when piped into bash
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
  fi

  load_homebrew
}

clone_dotfiles() {
  if [[ ! -d "$DOTFILES_DIR" ]]; then
    git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
  fi
}

trust_qmk() {
  local tap

  for tap in qmk/qmk osx-cross/arm osx-cross/avr; do
    brew tap "$tap"
    brew trust --tap "$tap"
  done

  brew trust --formula qmk/qmk/qmk
}

install_brewfile() {
  brew bundle --file="$DOTFILES_DIR/Brewfile"
}

install_uv() {
  if is_installed uv; then
    return
  fi

  curl -LsSf https://astral.sh/uv/install.sh | sh
}

install_mise() {
  # mise.run build is faster and smaller than the Homebrew formula
  if [[ -x "$HOME/.local/bin/mise" ]]; then
    return
  fi

  curl -fsSL https://mise.run | sh
}

install_rust() {
  if ! is_installed rustup; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    # shellcheck disable=SC1091
    source "$HOME/.cargo/env"
  fi

  rustup component add rustfmt
}

link_dotfiles() {
  (cd "$DOTFILES_DIR" && stow .)
}

install_mise_tools() {
  # Fail on lockfile drift instead of resolving latest
  "$HOME/.local/bin/mise" install --locked --yes
}

main() {
  local step

  trap report_failure EXIT

  for step in \
    check_platform \
    install_homebrew \
    clone_dotfiles \
    trust_qmk \
    install_brewfile \
    install_uv \
    install_mise \
    install_rust \
    link_dotfiles \
    install_mise_tools; do
    run_step "$step"
  done
}

main "$@"
