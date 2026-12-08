#!/usr/bin/env bash
# Install a coding agent from agents.conf on macOS with brew or curl.
#
# Usage: mac.sh <binary> --options        list "method|command" lines
#        mac.sh <binary> --method <name>  install with brew or curl
#
# <binary> is the first binary in agents.conf, such as claude.
# Exit statuses:
#   1  unknown agent, or a method this agent does not offer
#   2  the agent has no automated install

set -euo pipefail

# Prefix messages with this name.
installer_name=mac.sh

# Print "brew package|curl url" for an agent, or fail when unknown.
# Write casks as "cask:name". An empty part means not offered.
install_sources_for() {
  local binary=$1

  case $binary in
  claude) echo "cask:claude-code|https://claude.ai/install.sh" ;;
  opencode) echo "opencode|https://opencode.ai/install" ;;
  pi) echo "pi-coding-agent|https://pi.dev/install.sh" ;;
  *) return 1 ;;
  esac
}

# Print a new temporary file path.
make_temporary_file() {
  mktemp -t install-agent
}

# Load the shared installer logic.
script_directory=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source-path=SCRIPTDIR source=core.sh
source "$script_directory/core.sh"

run_installer "$@"
