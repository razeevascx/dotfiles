#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd -P)
source "$root/shared/setup.sh"

if [[ "$mode" == install ]]; then
  command -v brew >/dev/null || { echo "Install Homebrew and add it to PATH first." >&2; exit 1; }
  brew bundle --file="$root/macos/Brewfile" --no-upgrade
  install_extensions
elif [[ "$mode" == doctor ]]; then
  if [[ ! -x /Applications/Ghostty.app/Contents/MacOS/ghostty ]] && ! command -v ghostty >/dev/null; then
    report "Missing application: Ghostty"
  fi
  check_commands brew git gh starship tmux bun python3 code
fi
apply_config "Library/Application Support/Code/User"
