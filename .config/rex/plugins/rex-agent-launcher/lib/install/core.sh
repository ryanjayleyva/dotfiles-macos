# OS-independent installer logic, sourced by the per-OS scripts.
# The caller sets installer_name and defines install_sources_for and
# make_temporary_file.

# Print the running script's header comment as usage text.
print_usage() {
  sed -n '2,/^[^#]/{/^#/s/^# \{0,1\}//p;}' "$0"
}

# Print the install command for a method.
install_command_for() {
  local method=$1

  case $method in
  brew)
    if [[ $brew_package == cask:* ]]; then
      echo "brew install --cask ${brew_package#cask:}"
    else
      echo "brew install $brew_package"
    fi
    ;;
  curl) echo "curl -fsSL $curl_url | bash" ;;
  esac
}

# Run the install for one method.
# Keep $installer_script global: the EXIT trap reads it after return (set -u).
run_install() {
  local method=$1

  case $method in
  brew)
    if [[ $brew_package == cask:* ]]; then
      brew install --cask "${brew_package#cask:}"
    else
      brew install "$brew_package"
    fi
    ;;
  curl)
    # Download first so a dropped connection can't run a partial script.
    installer_script=$(make_temporary_file)
    trap 'rm -f "$installer_script"' EXIT
    curl -fsSL "$curl_url" -o "$installer_script"
    bash "$installer_script"
    ;;
  esac
}

# Handle "<binary> --options" and "<binary> --method <name>".
run_installer() {
  local binary=${1:-}
  local action=${2:-}
  local chosen_method=${3:-}
  local install_sources brew_package curl_url method
  local available_methods=()

  if [[ -z $binary || ($action != --options && $action != --method) ]]; then
    print_usage
    exit 1
  fi

  if ! install_sources=$(install_sources_for "$binary"); then
    echo "$installer_name: unknown agent: $binary" >&2
    exit 1
  fi
  IFS='|' read -r brew_package curl_url <<<"$install_sources"

  # List methods available here. Brew needs its tool installed.
  [[ -n $brew_package ]] && command -v brew >/dev/null && available_methods+=(brew)
  [[ -n $curl_url ]] && available_methods+=(curl)

  if ((${#available_methods[@]} == 0)); then
    echo "$installer_name: no automated install for $binary" >&2
    exit 2
  fi

  if [[ $action == --options ]]; then
    for method in "${available_methods[@]}"; do
      echo "$method|$(install_command_for "$method")"
    done
    exit 0
  fi

  if [[ " ${available_methods[*]} " != *" $chosen_method "* ]]; then
    echo "$installer_name: $binary cannot be installed with '$chosen_method' (try: ${available_methods[*]})" >&2
    exit 1
  fi

  if command -v "$binary" >/dev/null; then
    echo "$binary is already installed: $(command -v "$binary")"
    exit 0
  fi

  echo "==> $(install_command_for "$chosen_method")"
  run_install "$chosen_method"

  # Warn only: some installers update PATH for new shells.
  if command -v "$binary" >/dev/null; then
    echo "==> $binary installed: $(command -v "$binary")"
  else
    echo "==> Finished, but $binary is not on PATH yet. Open a new shell." >&2
  fi
}
