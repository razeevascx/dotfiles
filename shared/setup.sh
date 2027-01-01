mode=${1:-install}
backup=
issues=0
case "$mode" in
  install|doctor|--config-only) ;;
  *) echo "Usage: $0 [doctor|--config-only]" >&2; exit 2 ;;
esac

report() {
  echo "$1" >&2
  issues=1
}

link_config() {
  local source="$root/$1" target="$HOME/$2"
  [[ -f "$source" ]] || { echo "Missing $source" >&2; exit 1; }
  if [[ -L "$target" && $(readlink "$target") == "$source" ]]; then return; fi
  if [[ "$mode" == doctor ]]; then
    report "Missing or incorrect link: $target"
    return
  fi
  mkdir -p "$(dirname "$target")"
  if [[ -e "$target" || -L "$target" ]]; then
    if [[ -d "$target" && ! -L "$target" ]]; then
      echo "Refusing to replace directory $target" >&2
      exit 1
    fi
    if [[ -z "$backup" ]]; then
      mkdir -p "$HOME/.dotfiles-backups"
      backup=$(mktemp -d "$HOME/.dotfiles-backups/$(date +%Y%m%d-%H%M%S).XXXXXX")
      echo "Backup: $backup"
    fi
    mkdir -p "$(dirname "$backup/$2")"
    mv "$target" "$backup/$2"
  fi
  ln -s "$source" "$target"
}

install_extensions() {
  while IFS= read -r extension || [[ -n "$extension" ]]; do
    if [[ -n "$extension" ]]; then code --install-extension "$extension"; fi
  done < "$root/shared/vscode/extensions.txt"
}

check_commands() {
  local tool
  for tool in "$@"; do
    command -v "$tool" >/dev/null || report "Missing command: $tool"
  done
}

apply_config() {
  local code_dir="$1" file config key
  if ! command -v git >/dev/null; then
    report "Git is required to configure dotfiles"
    return 1
  fi
  link_config .config/ghostty/config.ghostty ".config/ghostty/config.ghostty"
  link_config .config/tmux/tmux.conf .config/tmux/tmux.conf
  link_config .config/zsh/.zshrc .zshrc
  link_config .config/starship.toml .config/starship.toml
  for file in settings.json tasks.json; do
    link_config "shared/vscode/$file" "$code_dir/$file"
  done

  config="$root/shared/.gitconfig"
  if ! git config --global --get-all include.path | grep -Fx "$config" >/dev/null; then
    if [[ "$mode" == doctor ]]; then report "Missing Git include: $config"
    else git config --global --add include.path "$config"; fi
  fi
  if [[ "$mode" == doctor ]]; then
    for key in user.name user.email; do
      git config --global --includes --get "$key" >/dev/null || report "Missing Git $key"
    done
  fi
  if [[ "$issues" == 0 ]]; then echo "Configuration OK"; fi
  exit "$issues"
}
