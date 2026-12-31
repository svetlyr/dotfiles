source /opt/homebrew/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# The leading underscore stops zsh-autosuggestions from wrapping this widget and clearing the suggestion before it runs.
_tab-accept-or-complete() {
  if [[ -n $POSTDISPLAY && $CURSOR -eq $#BUFFER ]]; then
    zle autosuggest-accept -w
  else
    zle complete-word -w
  fi
}
zle -N _tab-accept-or-complete
bindkey '^I' _tab-accept-or-complete

# bun completions
# bun runs its own compinit unless compinit is already defined; zsh-autocomplete has to be the one that runs it.
autoload -Uz compinit
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

setopt autocd

HISTSIZE=50000
SAVEHIST=50000
HISTORY_IGNORE='(exit|clear|pwd)'
setopt hist_ignore_all_dups share_history hist_ignore_space

PS1='svetly@%m %1~ %# '

alias chrome='open -a Chromium --args --ignore-certificate-errors'
# Claude Code copies these aliases into its own shell, where eza rejects ls flags such as -t.
[[ -n $CLAUDECODE ]] || alias ls='eza '
alias sudo='sudo '
alias v='nvim'

ccp() { CLAUDE_CODE_OAUTH_TOKEN=$(security find-generic-password -s cc-personal -w) claude "$@"; }
ccw() { CLAUDE_CODE_OAUTH_TOKEN=$(security find-generic-password -s cc-work -w) claude "$@"; }

eval "$(fnm env --use-on-cd --shell zsh)"
eval "$(zoxide init zsh --cmd z)"

fastfetch

# Herdr has no cursor style setting, so ask for a steady underline cursor at each prompt.
if [[ -n $HC_TERMINAL_ID ]]; then
  autoload -Uz add-zsh-hook
  _herdr_underline_cursor() { print -n '\e[4 q' }
  add-zsh-hook precmd _herdr_underline_cursor
fi
