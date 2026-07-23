# ~/.zshrc — Ranata OS root shell config
# Optimized for system administration

# Ranata branding
PROMPT='%F{magenta}%n%f@%F{cyan}%m%f %F{yellow}%~%f %# '

# Aliases
alias ls='exa --icons --group-directories-first'
alias ll='exa -la --icons --group-directories-first'
alias la='exa -a --icons --group-directories-first'
alias cat='bat --paging=never'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias rana-update='rana update'

# History
export HISTSIZE=10000
export SAVEHIST=10000
export HISTFILE=~/.zsh_history

# Tools
eval "$(starship init zsh)" 2>/dev/null || true