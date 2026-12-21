#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles-macos}"
DOTFILES_SLUG="ryanjayleyva/dotfiles-macos"
DOTFILES_REPO="https://github.com/$DOTFILES_SLUG.git"

# Pin the versions
UV_VERSION="0.14.0"
MISE_VERSION="v2026.12.14"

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

warn_on_version_mismatch() {
  local name="$1" expected="$2" installed="$3"

  if [[ "$installed" != "$expected" ]]; then
    warn "Found $name ${installed:-of unknown version}, expected $expected. Left it unchanged."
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

install_homebrew() {
  local installer shellenv

  # Assign before use so a failed download or brew call stops the script
  if [[ ! -x /opt/homebrew/bin/brew ]]; then
    installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Read sudo input from the terminal when piped into bash
    /bin/bash -c "$installer" </dev/tty
  fi

  shellenv="$(/opt/homebrew/bin/brew shellenv)"
  eval "$shellenv"
}

clone_dotfiles() {
  if [[ -e "$DOTFILES_DIR/.git" ]]; then
    return
  fi

  # Refuse to clone over a directory this script did not create
  if [[ -e "$DOTFILES_DIR" ]]; then
    die "$DOTFILES_DIR exists but is not a git checkout. Move it aside."
  fi

  git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
}

verify_checkout() {
  local file commit origin

  # Match the slug so HTTPS and SSH remotes both pass
  origin="$(git -C "$DOTFILES_DIR" remote get-url origin)"
  if [[ "$origin" != *"$DOTFILES_SLUG"* ]]; then
    die "$DOTFILES_DIR tracks $origin, not $DOTFILES_SLUG. Move it aside."
  fi

  for file in Brewfile .stow-local-ignore .config/mise/config.toml .config/mise/mise.lock; do
    if [[ ! -f "$DOTFILES_DIR/$file" ]]; then
      die "$DOTFILES_DIR is missing $file."
    fi
  done

  commit="$(git -C "$DOTFILES_DIR" rev-parse --short HEAD)"
  printf 'Installing from %s at commit %s\n' "$DOTFILES_DIR" "$commit"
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
  local installed

  # Report version drift but leave upgrades to uv self update
  if [[ -x "$HOME/.local/bin/uv" ]]; then
    installed="$("$HOME/.local/bin/uv" --version 2>/dev/null | awk 'NR == 1 { print $2 }' || true)"
    warn_on_version_mismatch uv "$UV_VERSION" "$installed"
    return
  fi

  # Keep the installer out of ~/.zshrc so stow can link it
  curl -LsSf "https://astral.sh/uv/$UV_VERSION/install.sh" | env UV_NO_MODIFY_PATH=1 sh
}

install_mise() {
  local installed

  # Report version drift but leave upgrades to mise self-update
  if [[ -x "$HOME/.local/bin/mise" ]]; then
    installed="$("$HOME/.local/bin/mise" version 2>/dev/null | awk 'NR == 1 { print $1 }' || true)"
    warn_on_version_mismatch mise "${MISE_VERSION#v}" "$installed"
    return
  fi

  # mise.run build is faster and smaller than the Homebrew formula
  curl -fsSL https://mise.run | env MISE_VERSION="$MISE_VERSION" sh
}

install_rust() {
  if [[ ! -x "$HOME/.cargo/bin/rustup" ]]; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  fi

  "$HOME/.cargo/bin/rustup" component add rust-analyzer rust-src
}

link_dotfiles() {
  # Create ~/.config so stow links its contents and not the directory
  mkdir -p "$HOME/.config"

  # Stow links nothing when any target conflicts
  (cd "$DOTFILES_DIR" && stow --restow --target="$HOME" .) ||
    die "Stow failed with exit code $?. Resolve the errors listed above."
}

install_mise_tools() {
  # Fail on lockfile drift instead of resolving latest
  "$HOME/.local/bin/mise" install --locked --yes
}

configure_docker_plugins() {
  local config="$HOME/.docker/config.json"

  # Write the file here because docker stores credentials in it
  mkdir -p "$HOME/.docker"
  if [[ ! -f "$config" ]]; then
    printf '{\n  "cliPluginsExtraDirs": ["/opt/homebrew/lib/docker/cli-plugins"]\n}\n' >"$config"
  elif ! grep -q cliPluginsExtraDirs "$config"; then
    warn "Left $config unchanged. Add cliPluginsExtraDirs to enable buildx and compose."
  fi
}

start_services() {
  yabai --start-service || warn 'Could not start yabai. Start it after granting Accessibility access.'
  skhd --start-service || warn 'Could not start skhd. Start it after granting Accessibility access.'
}

install_git_hooks() {
  (cd "$DOTFILES_DIR" && pre-commit install)
}

print_next_steps() {
  printf '%s\n' \
    'Installation complete. Finish these steps manually.' \
    '  1. Open a new terminal.' \
    '  2. Run gh auth login.' \
    '  3. Grant Accessibility access to yabai and skhd in System Settings.' \
    '  4. Run yabai --restart-service and skhd --restart-service.' \
    '  5. Run colima start.' \
    '  6. Build the nvim image to use vvim.'
}

main() {
  local step

  trap report_failure EXIT

  for step in \
    check_platform \
    install_homebrew \
    clone_dotfiles \
    verify_checkout \
    trust_qmk \
    install_brewfile \
    install_uv \
    install_mise \
    install_rust \
    link_dotfiles \
    install_mise_tools \
    configure_docker_plugins \
    start_services \
    install_git_hooks \
    print_next_steps; do
    run_step "$step"
  done
}

main "$@"
