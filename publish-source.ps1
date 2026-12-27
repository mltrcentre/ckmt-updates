# Publish this source tree only to the newly created public CKMT repository.
# Git for Windows and official GitHub CLI (gh) must be installed.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$repo = 'mltrcentre/ckmt-updates'
$remote = "https://github.com/$repo.git"
if (-not (Get-Command git -ErrorAction SilentlyContinue) -or -not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw 'Install Git for Windows and GitHub CLI from their official sites, then rerun.'
}
function Check([string]$label) {
    if ($LASTEXITCODE -ne 0) { throw "$label failed; no further action was taken." }
}
$config = Get-Content -Raw -LiteralPath commission.json | ConvertFrom-Json
if ($config.id -ne 'ckmt' -or $config.repository -ne $repo -or $config.cloud.spreadsheetId -or $config.signing.certificateSha256) { throw 'Expected the original unconfigured CKMT source archive.' }
if (Test-Path -LiteralPath .git) { throw 'This folder already has Git history. Use a fresh extraction, or review existing commits manually.' }
$forbidden = Get-ChildItem -Recurse -Force -File | Where-Object { $_.Extension -in '.p12','.pfx','.jks','.key' -or $_.Name -in '.env','.clasprc.json' }
if ($forbidden) { throw 'Private key or credential files were found. Remove them from the upload folder.' }
& gh auth status --hostname github.com
if ($LASTEXITCODE -ne 0) { & gh auth login --hostname github.com --web; Check 'GitHub sign in' }
$account = (& gh api user --jq .login).Trim()
Check 'GitHub account'
if ($account -ne 'mltrcentre') { throw 'Incorrect GitHub account. Sign in as mltrcentre.' }
$existing = & gh repo view $repo --json nameWithOwner,visibility,isEmpty 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Creating public repository $repo (the other committees are unchanged)."
    & gh repo create $repo --public --description 'CKMT independent examination app'
    Check 'Create repository'
} else {
    $info = $existing | ConvertFrom-Json
    if ($info.nameWithOwner -ne $repo -or $info.visibility -ne 'PUBLIC' -or -not $info.isEmpty) { throw 'The target repository is not an empty public CKMT repository. Refusing to overwrite it.' }
}
& gh auth setup-git; Check 'Git auth'
& git init -b main; Check 'Git init'
& git add -- .; Check 'Git add'
& git -c user.name='WindRoy' -c user.email='374027672+mltrcentre@users.noreply.github.com' commit -m 'Initial isolated CKMT 1.0.0'; Check 'Commit'
& git remote add origin $remote; Check 'Set CKMT remote'
& git push -u origin main; Check 'Initial push'
Write-Host "Source published: https://github.com/$repo"
Write-Host 'Next: launch release-tools/setup-automation.ps1 to configure Google and signing.'
