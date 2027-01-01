#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd -P)
source "$root/shared/setup.sh"
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export PATH="$HOME/.local/bin:$BUN_INSTALL/bin:$PATH"

install_packages() {
  local elevate=()
  if (( EUID != 0 )); then
    command -v sudo >/dev/null || { echo "Package installation requires sudo." >&2; return 1; }
    elevate=(sudo)
  fi
  local packages=(git zsh tmux unzip ca-certificates)
  if command -v apt-get >/dev/null; then
    "${elevate[@]}" apt-get update
    "${elevate[@]}" apt-get install -y "${packages[@]}" curl gh python3
  elif command -v dnf >/dev/null; then
    if ! command -v curl >/dev/null; then packages+=(curl); fi
    "${elevate[@]}" dnf install -y "${packages[@]}" gh python3
  elif command -v pacman >/dev/null; then
    "${elevate[@]}" pacman -S --needed "${packages[@]}" curl github-cli python
  else
    echo "Install dependencies manually and run $0 --config-only." >&2
    return 1
  fi
}

install_tools() (
  local stage
  stage=$(mktemp -d)
  trap 'rm -rf "$stage"' EXIT
  if ! command -v starship >/dev/null; then
    mkdir -p "$HOME/.local/bin"
    curl -fsSL https://starship.rs/install.sh -o "$stage/starship.sh"
    sh "$stage/starship.sh" --yes --bin-dir "$HOME/.local/bin"
  fi
  if ! command -v bun >/dev/null; then
    curl -fsSL https://bun.sh/install -o "$stage/bun.sh"
    # Keep the installer from editing existing shell profiles.
    HOME="$stage" bash "$stage/bun.sh"
  fi
  check_commands starship bun
  [[ "$issues" == 0 ]]
)

if [[ "$mode" == install ]]; then
  [[ $(uname -s) == Linux ]] || { echo "Full installation requires Linux." >&2; exit 1; }
  install_packages
  install_tools
  if command -v code >/dev/null; then install_extensions; fi
elif [[ "$mode" == doctor ]]; then
  check_commands git gh zsh tmux python3 starship bun
fi
apply_config ".config/Code/User"
