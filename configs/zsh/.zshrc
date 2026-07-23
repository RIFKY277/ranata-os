# Ranata OS — Zsh Configuration
# Starship prompt + modern plugins + developer aliases
# Path: ~/.zshrc

# ── Environment ────────────────────────────────────
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export BROWSER="firefox"
export TERMINAL="kitty"
export LANG="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# XDG
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# Path
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$HOME/go/bin:$HOME/.npm-global/bin:$PATH"

# ── History ────────────────────────────────────────
HISTSIZE=50000
SAVEHIST=50000
HISTFILE="$HOME/.zsh_history"
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks

# ── Completion ─────────────────────────────────────
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ── Starship Prompt ────────────────────────────────
eval "$(starship init zsh)"

# ── Plugins ────────────────────────────────────────
# zsh-autosuggestions
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh 2>/dev/null
# zsh-syntax-highlighting
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh 2>/dev/null
# zsh-completions
fpath=(/usr/share/zsh/plugins/zsh-completions/src $fpath)

# ── Aliases ────────────────────────────────────────
# Core
alias ls='exa --icons --group-directories-first'
alias ll='exa -la --icons --group-directories-first'
alias la='exa -a --icons'
alias lt='exa --tree --icons --level=2'
alias tree='exa --tree --icons'
alias cat='bat --paging=never'
alias grep='rg'
alias find='fd'
alias du='dust'
alias df='duf'
alias ps='procs'
alias top='btm'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'

# Git
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'
alias glog='git log --oneline --graph --all'
alias lg='lazygit'

# Docker
alias d='docker'
alias dc='docker compose'
alias dps='docker ps'
alias di='docker images'
alias dex='docker exec -it'
alias dcu='docker compose up -d'
alias dcd='docker compose down'
alias dcb='docker compose build'

# Kubernetes
alias k='kubectl'
alias kx='kubectx'
alias kn='kubens'
alias kgp='kubectl get pods'
alias kgs='kubectl get services'
alias kga='kubectl get all'

# System
alias update='rana update'
alias install='rana install'
alias remove='rana remove'
alias search='rana search'
alias pacman='echo "Use rana instead!" && return 1'
alias reboot='sudo reboot'
alias shutdown='sudo shutdown now'
alias free='free -h'
alias mem='free -h && echo "" && sudo zramctl'

# Development
alias py='python3'
alias pip='pip3'
alias serve='python3 -m http.server'
alias venv='python3 -m venv .venv && source .venv/bin/activate'
alias json='python3 -m json.tool'
alias prettyjson='python3 -m json.tool'
alias nc='nvim --clean'
alias vim='nvim'

# Rust
alias cr='cargo run'
alias cb='cargo build'
alias ct='cargo test'
alias cc='cargo check'
alias ci='cargo clippy'
alias cf='cargo fmt'

# Go
alias gor='go run'
alias gob='go build'
alias got='go test'
alias gom='go mod tidy'

# ── Functions ──────────────────────────────────────
# Create dir and cd into it
mkcd() { mkdir -p "$1" && cd "$1" }

# Extract any archive
extract() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.bz2) tar xjf "$1" ;;
      *.tar.gz)  tar xzf "$1" ;;
      *.bz2)     bunzip2 "$1" ;;
      *.rar)     unrar x "$1" ;;
      *.gz)      gunzip "$1" ;;
      *.tar)     tar xf "$1" ;;
      *.tbz2)    tar xjf "$1" ;;
      *.tgz)     tar xzf "$1" ;;
      *.zip)     unzip "$1" ;;
      *.Z)       uncompress "$1" ;;
      *.7z)      7z x "$1" ;;
      *)         echo "'$1' cannot be extracted" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

# Git clone + cd
gcl() { git clone "$1" && cd "$(basename "$1" .git)" }

# Quick HTTP server with specified port
serve() { python3 -m http.server "${1:-8000}" }

# ── Direnv ─────────────────────────────────────────
eval "$(direnv hook zsh)" 2>/dev/null

# ── Zoxide ─────────────────────────────────────────
eval "$(zoxide init zsh)" 2>/dev/null

# ── FZF ────────────────────────────────────────────
[ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh
[ -f /usr/share/fzf/completion.zsh ] && source /usr/share/fzf/completion.zsh
export FZF_DEFAULT_OPTS="--height 40% --layout reverse --border rounded"

# ── Welcome ────────────────────────────────────────
if [ -x /usr/local/bin/ranata-welcome ]; then
  # Only show on first login
  if [ ! -f "$HOME/.ranata-welcome-shown" ]; then
    touch "$HOME/.ranata-welcome-shown"
  fi
fi