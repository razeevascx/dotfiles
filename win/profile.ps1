# Initialize Starship prompt
Invoke-Expression (&starship init powershell)

# Set useful aliases
Set-Alias -Name g -Value git
Set-Alias -Name ll -Value ls

# Import Terminal-Icons for better directory listing
Import-Module -Name Terminal-Icons

# Better history
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -EditMode Windows

# Better tab completion
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete

# Better command history
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
