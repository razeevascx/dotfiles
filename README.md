# Dotfiles for macOS, Linux and Windows

All three setups use Bun, Starship and the same VS Code settings, extensions and tasks.
The Dev and Build tasks run the corresponding package scripts with `bun run --bun`.

![Starship prompt](assets/starship.png)

The [Ghostty palette](.config/ghostty/config.ghostty) is shared across platforms.

## macOS

Install Homebrew and make sure `brew` and `git` are on your PATH.
Keep the checkout in a permanent location because setup links files into it.

```sh
git clone https://github.com/razeevascx/dotfiles.git
cd dotfiles
./macos/setup.sh
```

Setup installs the packages in [Brewfile](macos/Brewfile) and the shared VS Code
extensions. It installs Ghostty if needed and links your Zsh, Starship, Ghostty, tmux and VS Code
configuration to this checkout. The Ghostty config is linked at `~/.config/ghostty/config.ghostty`.
Open a new terminal and select Hack Nerd Font Mono for prompt icons.
Put personal shell settings in `~/.zshrc.local`. If you already had a
`.zshrc`, review the backup for settings you want to keep.

Start a session with `tmux`. Setup links [tmux.conf](.config/tmux/tmux.conf)
to `~/.config/tmux/tmux.conf`. The config enables mouse support and keeps
50,000 lines of scrollback. Press `Ctrl-b` followed by `%` to split side by side,
`"` to split top and bottom, or `c` to create a window in the current directory.

## Linux

Run setup as your usual user from a permanent checkout. It uses sudo for
system packages on Debian and Ubuntu (APT), Fedora (DNF), or Arch (pacman).

```sh
git clone https://github.com/razeevascx/dotfiles.git
cd dotfiles
./linux/setup.sh
exec zsh
```

Setup installs Git, GitHub CLI, Zsh, tmux, Python and supporting utilities.
If Starship or Bun is missing, it downloads and runs the corresponding
installer from `starship.rs` or `bun.sh` under your account. The default
login shell stays unchanged.

Linux shares the macOS Zsh, Starship, Ghostty and tmux configs. Ghostty
and VS Code are optional. Setup links their configs under `~/.config` and
installs extensions only when the `code` command is available. For prompt
icons, select a Nerd Font in your terminal.

## Windows

Review [the app list](win/application/packages.json) before installing. Full setup
imports the entire list through WinGet, accepts package and source agreements,
installs VS Code extensions and PowerShell modules, and sets PowerShell 7 as
the Windows Terminal default.

From a checkout, run this in an administrator PowerShell window.

```powershell
.\win\setup.ps1
```

To install the published main branch without a checkout, run the following
in administrator PowerShell. This downloads and executes the installer from GitHub.

```powershell
irm "https://raw.githubusercontent.com/razeevascx/dotfiles/main/win/install.ps1" | iex
```

The installer uses a temporary directory. Windows copies the configuration
files, so rerun setup after pulling changes. Restart Windows Terminal after setup.

## Git identity

Setup adds an include to your global Git config and leaves your existing
credentials and identity in place. To set machine-specific values, run these
commands with your own details in Zsh or PowerShell.

```sh
git config --file "$HOME/.gitconfig.local" user.name "Your Name"
git config --file "$HOME/.gitconfig.local" user.email "you@example.com"
```

## Maintenance

Run these commands from the checkout. Configuration-only mode requires Git,
skips package and extension installation, and still replaces managed files.
Doctor checks commands, configuration files and Git identity without installing anything.

| Task | macOS | Linux | Windows |
| --- | --- | --- | --- |
| Apply configuration only | `./macos/setup.sh --config-only` | `./linux/setup.sh --config-only` | `.\win\setup.ps1 -ConfigOnly` |
| Check setup | `./macos/setup.sh doctor` | `./linux/setup.sh doctor` | `.\win\setup.ps1 -Doctor` |

Setup moves replaced files to timestamped directories under
`~/.dotfiles-backups/`. To restore a file, move the managed copy or symlink
aside and move the saved file back to its original location. Windows backups
use the source paths from the repository to distinguish the two settings files.
