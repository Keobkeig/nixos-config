# Enable Powerlevel10k instant prompt
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# No duplicate PATH entries when shells nest.
typeset -U path

# opam init (if exists)
[[ ! -r ~/.opam/opam-init/init.zsh ]] || source ~/.opam/opam-init/init.zsh > /dev/null 2> /dev/null

# Conda init (if exists on macOS)
if [ -f "/opt/miniconda3/etc/profile.d/conda.sh" ]; then
  . "/opt/miniconda3/etc/profile.d/conda.sh"
fi

# Bun
if [ -d "$HOME/.bun" ]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
  [ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
fi

# pnpm
if [ -d "$HOME/Library/pnpm" ]; then
  export PNPM_HOME="$HOME/Library/pnpm"
  export PATH="$PNPM_HOME:$PATH"
fi

# Homebrew paths (macOS, version-independent via /opt/homebrew/opt/)
if [ -d "/opt/homebrew" ]; then
  [ -d /opt/homebrew/opt/postgresql@17/bin ] && export PATH="/opt/homebrew/opt/postgresql@17/bin:$PATH"
  [ -d /opt/homebrew/opt/openvpn/sbin ] && export PATH="/opt/homebrew/opt/openvpn/sbin:$PATH"
  [ -d /opt/homebrew/opt/openssl@3 ] && export OPENSSL_ROOT_DIR="/opt/homebrew/opt/openssl@3"

  # Terraform completion
  if command -v terraform &> /dev/null; then
    autoload -U +X bashcompinit && bashcompinit
    complete -o nospace -C "$(command -v terraform)" terraform
  fi
fi

# Spicetify
[ -d "$HOME/.spicetify" ] && export PATH="$HOME/.spicetify:$PATH"

# Secret env vars (not tracked in git)
[[ -f "$HOME/.secrets" ]] && source "$HOME/.secrets"

# Additional PATH entries
export PATH="$HOME/.local/scripts:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# Terminal
export TERM=xterm-256color

# Load Powerlevel10k config
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# zsh-autocomplete (Homebrew - matches old working config)
if [ -f "/opt/homebrew/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh" ]; then
  source /opt/homebrew/share/zsh-autocomplete/zsh-autocomplete.plugin.zsh
fi

# Sessionizer keybind (Ctrl+F) - after p10k loads
bindkey -s '^f' 'tmux-sessionizer\n'

