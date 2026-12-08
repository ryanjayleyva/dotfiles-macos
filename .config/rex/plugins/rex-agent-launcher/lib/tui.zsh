# Key input and footer hints shared by agent-picker and session-browser.
# key_hint needs $accent, $dim and $reset from the caller.

# Read one key press into $key.
# Name up, down and escape. Leave $key empty for other escape sequences.
read_key() {
  local sequence="" next
  read -rsk1 key || return 1
  [[ $key == $'\e' ]] || return 0

  # Treat a timeout after escape as the escape key.
  if ! read -rsk1 -t 0.05 next; then
    key=escape
    return 0
  fi

  # Read the rest: "[" ends at a letter or "~", "O" takes one more character.
  sequence=$next
  if [[ $next == '[' ]]; then
    while read -rsk1 -t 0.05 next; do
      sequence+=$next
      [[ $next == [A-Za-z~] ]] && break
    done
  elif [[ $next == 'O' ]]; then
    read -rsk1 -t 0.05 next && sequence+=$next
  fi

  case $sequence in
    '[A'|'OA') key=up ;;
    '[B'|'OB') key=down ;;
    *) key="" ;;
  esac
}

# Print a key and its action.
key_hint() {
  print -rn -- "${accent}$1${reset}${dim} $2${reset}"
}
