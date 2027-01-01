& {
    $ErrorActionPreference = 'Stop'
    $stage = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
    New-Item -ItemType Directory -Path $stage | Out-Null
    try {
        $archive = Join-Path $stage 'dotfiles.zip'
        Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/razeevascx/dotfiles/archive/refs/heads/main.zip' -OutFile $archive
        Expand-Archive -LiteralPath $archive -DestinationPath $stage
        $setup = Join-Path $stage 'dotfiles-main\win\setup.ps1'
        if (!(Test-Path -LiteralPath $setup -PathType Leaf)) { throw 'Missing setup script' }
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $setup
        if ($LASTEXITCODE -ne 0) { throw "Setup failed ($LASTEXITCODE)" }
    }
    finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}
