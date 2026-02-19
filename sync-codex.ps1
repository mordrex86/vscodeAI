param(
  [string]$UserProfile = $env:USERPROFILE,
  [string]$RepoPath = "$env:USERPROFILE\vscodeAI"
)

$ErrorActionPreference = "Stop"

Write-Host "Updating repo at $RepoPath" -ForegroundColor Cyan
if (-not (Test-Path $RepoPath)) {
  Write-Host "Repo not found. Clone it first:" -ForegroundColor Yellow
  Write-Host "  git clone https://github.com/mordrex86/vscodeAI.git $RepoPath"
  exit 1
}

& git -C $RepoPath pull | Out-Host

$codex = Join-Path $UserProfile ".codex"
if (-not (Test-Path $codex)) {
  New-Item -ItemType Directory -Path $codex | Out-Null
}

$agents = Join-Path $codex "AGENTS.md"
$config = Join-Path $codex "config.toml"

if (Test-Path $agents) { Remove-Item $agents -Force }
if (Test-Path $config) { Remove-Item $config -Force }

try {
  New-Item -ItemType SymbolicLink -Path $agents -Target (Join-Path $RepoPath "AGENTS.md") | Out-Null
  New-Item -ItemType SymbolicLink -Path $config -Target (Join-Path $RepoPath "config.toml") | Out-Null
  Write-Host "Symlinks created." -ForegroundColor Green
} catch {
  Write-Host "No admin/dev mode. Falling back to copy." -ForegroundColor Yellow
  Copy-Item -Force (Join-Path $RepoPath "AGENTS.md") $agents
  Copy-Item -Force (Join-Path $RepoPath "config.toml") $config
}

Write-Host "Done." -ForegroundColor Green
