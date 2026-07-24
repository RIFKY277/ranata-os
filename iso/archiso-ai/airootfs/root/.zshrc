# Ranata AI — root shell (agent operator)
export EDITOR=nvim
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
alias ls='exa --icons'
alias ll='exa -la --icons'
alias update='rana update'
alias install='rana install'
alias agent='ranata-agent'
alias agents='ranata-agent list'
alias astatus='ranata-agent status'
alias llm='ollama run llama3.2'
eval "$(starship init zsh)" 2>/dev/null || true