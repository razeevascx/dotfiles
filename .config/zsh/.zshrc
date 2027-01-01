if [[ $OSTYPE == linux* ]]; then
  typeset -U path
  path=("$HOME/.local/bin" "${BUN_INSTALL:-$HOME/.bun}/bin" $path)
fi

for brew_path in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x $brew_path ]]; then
    eval "$("$brew_path" shellenv)"
    break
  fi
done
unset brew_path

alias g=git
alias ll='ls -lah'
alias gs='git status --short'
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
if [[ -r ~/.zshrc.local ]]; then
  source ~/.zshrc.local
fi
