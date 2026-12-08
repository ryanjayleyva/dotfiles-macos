#!/bin/sh
# Print the PATH of the user's interactive login shell, or nothing on failure.
# Read PATH between markers to ignore startup-file output.

shell=${SHELL:-}
case $shell in
/*) [ -x "$shell" ] || shell= ;;
*) shell= ;;
esac
if [ -z "$shell" ]; then
  shell=$(command -v zsh) || exit 0
fi

before=
case ${shell##*/} in
bash)
  # Source ~/.bashrc, which a bash login shell may skip.
  # shellcheck disable=SC2016  # expanded by bash, not here
  before='[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"; '
  ;;
esac

# shellcheck disable=SC2016  # $PATH is for the user's shell to expand
"$shell" -lic "${before}"'printf "\n__REX_PATH__%s__REX_END__\n" "$PATH"' </dev/null 2>/dev/null |
  sed -n 's/^__REX_PATH__\(.*\)__REX_END__$/\1/p' | tail -n 1
exit 0
