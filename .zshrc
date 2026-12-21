# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set Homebrew environment statically because shellenv forks a subprocess
export HOMEBREW_PREFIX="/opt/homebrew"

# Set environment defaults
export EDITOR="nvim"
export VISUAL="nvim"
export SUDO_EDITOR="nvim"
export BAT_THEME="ansi"

# Persist shell history
HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000
SAVEHIST=1000

# History behavior
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS

# Keep each PATH entry unique
typeset -U path PATH

# Extend PATH
export PNPM_HOME="$HOME/Library/pnpm"
path=(
  "$PNPM_HOME/bin"
  "$HOMEBREW_PREFIX/bin"
  "$HOMEBREW_PREFIX/sbin"
  $path
  "$HOME/.local/bin"
  "$HOME/.local/share/nvim/mason/bin"
)

# Activate mise after PATH is set because it lives in ~/.local/bin
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# Initialize completion system with the cached dump because -C skips the scan
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d "$ZSH_CACHE_DIR" ]] || mkdir -p "$ZSH_CACHE_DIR"

fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

autoload -Uz compinit
compinit -C -d "$ZSH_CACHE_DIR/zcompdump"

# Load plugins if installed
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"

[[ -f "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme" ]] &&
  source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"

[[ -f "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

[[ -f ~/.p10k.zsh ]] &&
  source ~/.p10k.zsh

[[ -f "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Register aliases
alias vim="nvim"

# Neovim in a container (image built from ~/dotfiles-macos/docker/nvim).
# Requires: colima start && docker buildx build --load -t nvim-dev ~/dotfiles-macos/docker/nvim
vvim() {
  docker run --rm -it \
    -v "$PWD":/workspace \
    -v "$HOME/.config/nvim":/home/nvim/.config/nvim \
    -v nvim-data:/home/nvim/.local/share/nvim \
    -v nvim-state:/home/nvim/.local/state/nvim \
    nvim-dev "$@"
}

# Yazi
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

if (( $+commands[eza] )); then
  alias ll='eza --long --all --git --icons --time-style=iso --group --classify=auto'
  alias tree='eza --all --tree --icons --ignore-glob="node_modules|.git|.jj|target"'
fi
