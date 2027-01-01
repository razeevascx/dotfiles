[CmdletBinding()]
param([switch]$Doctor, [switch]$ConfigOnly)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$backup = Join-Path $env:USERPROFILE ('.dotfiles-backups\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fffffff'))
$codeDir = "$env:APPDATA\Code\User"
$gitInclude = "$env:USERPROFILE\.config\dotfiles\gitconfig"
$files = [ordered]@{
    'win\terminal\settings.json' = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
    'shared\vscode\settings.json' = "$codeDir\settings.json"
    'shared\vscode\tasks.json' = "$codeDir\tasks.json"
    'shared\.gitconfig' = $gitInclude
    'win\starship.toml' = "$env:USERPROFILE\.config\starship.toml"
    'win\profile.ps1' = "$env:USERPROFILE\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
}

function Test-ConfigFile($Source, $Target) {
    if (!(Test-Path -LiteralPath $Target -PathType Leaf)) { return $false }
    return (Get-FileHash -LiteralPath $Source).Hash -eq (Get-FileHash -LiteralPath $Target).Hash
}

function Test-GitInclude {
    $paths = @(git config --global --get-all include.path)
    if ($LASTEXITCODE -gt 1) { throw 'Cannot read global Git settings' }
    return $paths -contains $gitInclude
}

if ($Doctor) {
    $issues = @()
    foreach ($tool in 'winget','git','starship','bun','code','pwsh') {
        if (!(Get-Command $tool -ErrorAction SilentlyContinue)) { $issues += "Missing command: $tool" }
    }
    foreach ($file in $files.Keys) {
        if (!(Test-ConfigFile (Join-Path $root $file) $files[$file])) { $issues += "Missing or changed: $($files[$file])" }
    }
    if (Get-Command git -ErrorAction SilentlyContinue) {
        if (!(Test-GitInclude)) { $issues += 'Missing Git include' }
        foreach ($key in 'user.name','user.email') {
            git config --global --includes --get $key | Out-Null
            if ($LASTEXITCODE) { $issues += "Missing Git $key" }
        }
    }
    if ($issues.Count) { throw ($issues -join [Environment]::NewLine) }
    Write-Host 'Configuration OK'
    return
}

if (!$ConfigOnly) {
    $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw 'Run setup as Administrator'
    }
    # Install winget if needed
    $hasWinget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $hasWinget) {
        Write-Host "Installing winget..."
        $progressPreference = 'silentlyContinue'

        try {
            # Create a temporary directory
            $tempDirectory = Join-Path $env:TEMP ([System.Guid]::NewGuid().ToString())
            New-Item -ItemType Directory -Path $tempDirectory | Out-Null

            # Download Microsoft.VCLibs
            Write-Host "Downloading and installing Microsoft.VCLibs..."
            $vclibsUrl = "https://aka.ms/Microsoft.VCLibs.x64.14.00.Desktop.appx"
            $vclibsPath = Join-Path $tempDirectory "Microsoft.VCLibs.x64.14.00.Desktop.appx"
            Invoke-WebRequest -Uri $vclibsUrl -OutFile $vclibsPath -UseBasicParsing
            Add-AppxPackage -Path $vclibsPath -ErrorAction SilentlyContinue

            # Download App Installer (winget)
            Write-Host "Downloading and installing App Installer (winget)..."
            $wingetPath = Join-Path $tempDirectory "Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle"
            Invoke-WebRequest -Uri "https://github.com/microsoft/winget-cli/releases/latest/download/Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle" -OutFile $wingetPath -UseBasicParsing

            # Install winget
            Add-AppxPackage -Path $wingetPath -ErrorAction Stop
        }
        catch {
            Write-Warning "Failed to install winget: $_"
            Write-Host "Please install winget manually from the Microsoft Store."
            throw
        }
        finally {
            # Cleanup
            if (Test-Path $tempDirectory) {
                Remove-Item -Path $tempDirectory -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    winget import -i "$PSScriptRoot\application\packages.json" --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE) { throw "winget import failed ($LASTEXITCODE)" }

    $env:Path += ";$env:ProgramFiles\Git\cmd;$env:LOCALAPPDATA\Programs\Microsoft VS Code\bin;$env:ProgramFiles\Microsoft VS Code\bin"
    foreach ($extension in (Get-Content "$root\shared\vscode\extensions.txt")) {
        if ($extension.Trim()) {
            code --install-extension $extension
            if ($LASTEXITCODE) { throw "Failed to install $extension ($LASTEXITCODE)" }
        }
    }
    Install-Module -Name Terminal-Icons -Scope CurrentUser -Force
    Install-Module -Name PSReadLine -Scope CurrentUser -Force
}

if (!(Get-Command git -ErrorAction SilentlyContinue)) { throw 'Git is required' }
foreach ($file in $files.Keys) {
    $source = Join-Path $root $file
    $target = $files[$file]
    if (!(Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing $source" }
    if (Test-ConfigFile $source $target) { continue }
    New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
    $saved = Join-Path $backup $file
    if (Test-Path -LiteralPath $target) {
        if (Test-Path -LiteralPath $target -PathType Container) { throw "Unexpected directory: $target" }
        New-Item -ItemType Directory -Force -Path (Split-Path $saved) | Out-Null
        Write-Host "Backing up $target to $saved"
        Move-Item -LiteralPath $target -Destination $saved
    }
    Copy-Item -LiteralPath $source -Destination $target
}
if (!(Test-GitInclude)) {
    git config --global --add include.path $gitInclude
    if ($LASTEXITCODE) { throw 'Failed to configure Git' }
}
Write-Host 'Setup complete. Restart the terminal.'
