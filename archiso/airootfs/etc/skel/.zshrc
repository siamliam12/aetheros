# AetherOS zsh configuration — fast, clean, research & CLI oriented

# History
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY APPEND_HISTORY AUTO_CD CORRECT

# Completion
autoload -Uz compinit
compinit -C
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Keybinds (emacs-style + history search)
bindkey -e
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
bindkey '^[[3~' delete-char

# Environment
export EDITOR=nvim
export VISUAL=nvim
export PAGER=less
export PATH="${HOME}/.local/bin:${PATH}"

# Modern CLI aliases
command -v eza >/dev/null 2>&1 && {
    alias ls='eza --icons --group-directories-first'
    alias ll='eza -la --icons --group-directories-first --git'
    alias lt='eza --tree --level=2 --icons'
}
command -v bat >/dev/null 2>&1 && alias cat='bat --paging=never --style=plain'
alias g='git'
alias lg='lazygit'
alias v='nvim'
alias py='python3'
alias icat='kitty +kitten icat'
alias sysinfo='fastfetch'

# Quick research helpers
alias sci='aether-sci'
alias sbx='aether-sandbox'
alias snaps='sudo snapper list'

# Plugins from Arch official extra repo
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# fzf integration
command -v fzf >/dev/null 2>&1 && eval "$(fzf --zsh 2>/dev/null || true)"

# zoxide smart cd
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Starship prompt
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
