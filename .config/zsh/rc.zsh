# The real shell config. ~/.zshrc holds a single line that sources this file
# ([dotfiles] in ~/.config/mise/config.toml), so installers that append to
# ~/.zshrc leave the repo alone.

export EDITOR=nvim
export LC_ALL='en_US.UTF-8'
export TERM=xterm-256color

# oh-my-zsh
ZSH=$HOME/.oh-my-zsh
ZSH_THEME="typewritten"
# The clone and its plugins are [bootstrap.repos]: `mise bootstrap repos update`
zstyle ':omz:update' mode disabled

export TYPEWRITTEN_LEFT_PROMPT_PREFIX_FUNCTION=(date +%H:%M:%S)
export TYPEWRITTEN_DISABLE_RETURN_CODE=true

# zsh-syntax-highlighting has to stay last
plugins=(
  bundler
  docker
  docker-compose
  fzf
  git
  rails
  you-should-use
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# History. After oh-my-zsh: its lib/history.zsh turns share_history on
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt INC_APPEND_HISTORY
unsetopt SHARE_HISTORY

export PATH="$HOME/.local/bin:$PATH"
export PATH="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/postgresql@17/bin:$PATH"
export PATH="$PATH:/Applications/RubyMine.app/Contents/MacOS"

eval "$(zoxide init zsh)"
# After oh-my-zsh, so Ctrl-R goes to atuin rather than the fzf plugin.
# Up arrow keeps the plain zsh history of this shell.
eval "$(atuin init zsh --disable-up-arrow)"
# `wt switch` can cd the shell only through this wrapper
eval "$(wt config shell init zsh)"

# Ghostty uses Nord too; delta reads the same theme from .gitconfig
export BAT_THEME=Nord

alias bua='brew update && brew upgrade && brew cleanup'
alias buc='brew upgrade --cask --greedy'

alias top='htop'
alias t='tmux'
alias j='cd ~/Documents/Projects'
alias c='clear'
alias lg='lazygit'
alias ld='lazydocker'
alias ls='eza'

ai() {
  case "$1" in
    sonnet|opus|fable|haiku) claude --model "$1" "${@:2}" ;;
    *) claude "$@" ;;
  esac
}

# Machine-local exports and tokens, not tracked
[[ -f ~/.config/zsh/local.zsh ]] && source ~/.config/zsh/local.zsh

# Last, so mise's tools win over everything above on PATH.
# Claude Code runs commands from a snapshot of this shell where mise's
# precmd/chpwd hooks never fire, so PATH would keep the global tool versions;
# shims pick the version per directory at exec time instead.
if [[ -n $CLAUDECODE ]]; then
  eval "$(mise activate zsh --shims)"
else
  eval "$(mise activate zsh)"
fi
