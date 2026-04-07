# Run from project folder:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
#   .\push-to-github.ps1
#
# Required once on this PC (use your real name and email):
#   git config --global user.name "Your Name"
#   git config --global user.email "your.email@example.com"

$ErrorActionPreference = "Stop"

$ProjectRoot = $PSScriptRoot
$RemoteUrl   = "https://github.com/sssiqwel/EchoMvcApp.git"

Set-Location $ProjectRoot

$gitDirs = @(
    (Join-Path $env:ProgramFiles "Git\cmd"),
    (Join-Path $env:ProgramFiles "Git\bin"),
    (Join-Path ${env:ProgramFiles(x86)} "Git\cmd"),
    (Join-Path $env:LocalAppData "Programs\Git\cmd")
) | Where-Object { Test-Path (Join-Path $_ "git.exe") }

foreach ($d in $gitDirs) {
    if ($env:Path -notlike "*$d*") {
        $env:Path = "$d;$env:Path"
    }
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "Git not found." -ForegroundColor Red
    Write-Host "Install: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

$gitName  = (git config user.name 2>$null)
$gitEmail = (git config user.email 2>$null)
if ([string]::IsNullOrWhiteSpace($gitName) -or [string]::IsNullOrWhiteSpace($gitEmail)) {
    Write-Host "Git needs your name and email for commits." -ForegroundColor Red
    Write-Host "Run (replace with your data), then run this script again:" -ForegroundColor Yellow
    Write-Host '  git config --global user.name "Your Name"' -ForegroundColor Cyan
    Write-Host '  git config --global user.email "your.email@example.com"' -ForegroundColor Cyan
    exit 1
}

if (-not (Test-Path (Join-Path $ProjectRoot ".git"))) {
    git init
}

git add -A
$status = git status --porcelain
if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Working tree clean (nothing new to commit)." -ForegroundColor Yellow
} else {
    git commit -m "Initial commit: ASP.NET Core MVC EchoMvcApp"
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Commit failed. Fix errors above, then run this script again." -ForegroundColor Red
        exit 1
    }
}

git branch -M main 2>$null

git rev-parse --verify HEAD 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "No commits in repo yet. Nothing to push." -ForegroundColor Red
    exit 1
}

$remotes = git remote
if ($remotes -contains "origin") {
    git remote set-url origin $RemoteUrl
} else {
    git remote add origin $RemoteUrl
}

Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
git push -u origin main
if ($LASTEXITCODE -ne 0) {
    Write-Host "Push failed (auth, network, or branch name)." -ForegroundColor Red
    exit 1
}

Write-Host "Done." -ForegroundColor Green
