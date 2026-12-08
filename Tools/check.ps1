# Format check, lint and type check for Scripts/src.
# Usage (from anywhere): .\Tools\check.ps1   Needs the rokit tools and the luau-lsp Roblox definitions file.
param(
    [string]$Definitions = "$env:USERPROFILE\Tools\luau-lsp\globalTypes.None.d.luau"
)
$ErrorActionPreference = 'Stop'
$env:PATH = "$env:USERPROFILE\.rokit\bin;$env:PATH"
$scripts = Join-Path $PSScriptRoot '..\Scripts' | Resolve-Path
Push-Location $scripts
try {
    $failed = @()

    stylua --check src
    if ($LASTEXITCODE -ne 0) { $failed += 'stylua' }

    selene src
    if ($LASTEXITCODE -ne 0) { $failed += 'selene' }

    if (-not (Test-Path $Definitions)) {
        Write-Warning "luau-lsp definitions not found at $Definitions (see Tools/README.md); skipping type check"
    } else {
        rojo sourcemap default.project.json --output sourcemap.json | Out-Null
        luau-lsp analyze "--definitions=@roblox=$Definitions" --sourcemap=sourcemap.json `
            --ignore "Packages/**" --ignore "ServerPackages/**" --ignore "vendor/**" src
        if ($LASTEXITCODE -ne 0) { $failed += 'luau-lsp' }
    }

    if ($failed.Count -gt 0) {
        Write-Host "FAILED: $($failed -join ', ')" -ForegroundColor Red
        exit 1
    }
    Write-Host 'All checks passed' -ForegroundColor Green
} finally {
    Pop-Location
}
