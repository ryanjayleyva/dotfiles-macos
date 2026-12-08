#!/usr/bin/env bash
# Install a coding agent from agents.conf with the installer for this OS.
#
# Usage: install.sh <binary> --options        list "method|command" lines
#        install.sh <binary> --method <name>  install with brew or curl
#
# Exit statuses:
#   1  unknown agent (from the installer)
#   2  the agent has no automated install (from the installer)
#   3  no installer for this OS

set -euo pipefail

# Print the installer name for this OS, or fail when unsupported.
detect_os() {
  case "$(uname -s)" in
  Darwin) echo mac ;;
  *) return 1 ;;
  esac
}

# Print a path with symlinks resolved. Avoid readlink -f, which old macOS lacks.
real_path_of() {
  local path=$1
  local target

  while [[ -L $path ]]; do
    target=$(readlink "$path")
    # Resolve relative targets against the link's folder.
    if [[ $target == /* ]]; then
      path=$target
    else
      path=$(dirname "$path")/$target
    fi
  done
  echo "$path"
}

if ! operating_system=$(detect_os); then
  echo "install.sh: unsupported OS: $(uname -s)" >&2
  exit 3
fi

script_directory=$(cd "$(dirname "$(real_path_of "${BASH_SOURCE[0]}")")" && pwd)
installer=$script_directory/../lib/install/$operating_system.sh

if [[ ! -x $installer ]]; then
  echo "install.sh: no installer for $operating_system yet" >&2
  exit 3
fi

exec "$installer" "$@"
