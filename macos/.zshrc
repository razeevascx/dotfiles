# Homebrew
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=1
export HOMEBREW_AUTO_UPDATE_SECS=86400
export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications"

eval "$(/opt/homebrew/bin/brew shellenv zsh)"

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Starship prompt
eval "$(starship init zsh)"

# Zsh completions
if type brew &>/dev/null; then
  FPATH="$(brew --prefix)/share/zsh-completions:$FPATH"
  autoload -Uz compinit
  compinit -i
fi

# Fuzzy finder
source <(fzf --zsh)

# Zoxide
eval "$(zoxide init zsh)"

# Zsh plugins
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Catppuccin Mocha
source "${${(%):-%x}:A:h}/.zshstyle"

# Pico — cut from cursor, mouse support and Ghostty palette colors
alias pico='/usr/bin/pico -k -m -ncolors 16 -ntfc 7 -ntbc 0 -klfc 7 -klbc 0 -tbfc 0 -tbbc 4 -knfc 0 -knbc 5 -stfc 0 -stbc 6 -prfc 0 -prbc 4'
if [[ ${commands[nano]:-} -ef /usr/bin/pico ]]; then
  alias nano=pico
fi
