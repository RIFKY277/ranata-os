# ~/.bashrc — Ranata OS default shell config
# Sourced by bash for interactive non-login shells

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Ranata branding
PS1='\[\033[1;35m\]\u\[\033[0m\]@\[\033[1;36m\]\h\[\033[0m\] \[\033[1;33m\]\w\[\033[0m\] \$ '

# Aliases
alias ls='exa --icons --group-directories-first'
alias ll='exa -la --icons --group-directories-first'
alias la='exa -a --icons --group-directories-first'
alias lt='exa --tree --icons'
alias cat='bat --paging=never'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias pacman='echo "Use rana instead!" && return 1'

# History
export HISTSIZE=10000
export HISTFILESIZE=20000
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend

# Tools
eval "$(starship init bash)" 2>/dev/null || true
eval "$(direnv hook bash)" 2>/dev/null || true
eval "$(zoxide init bash)" 2>/dev/null || true