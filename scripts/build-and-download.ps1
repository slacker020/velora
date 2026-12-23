#Requires -Version 5.1
# VELORA: запуск облачной сборки через GitHub Actions и скачивание IPA
# Требуется: gh CLI (https://cli.github.com) и авторизация в GitHub (gh auth login)

param(
    [string]$Repo = "",
    [string]$Workflow = "build-ios.yml",
    [string]$Branch = "main",
    [int]$TimeoutMinutes = 30,
    [switch]$Watch
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "gh не найден. Установите GitHub CLI: https://cli.github.com" -ForegroundColor Red
    exit 1
}

$ghCheck = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Вы не авторизованы в GitHub. Запустите: gh auth login" -ForegroundColor Red
    exit 1
}

if (-not $Repo) {
    try {
        $remote = (git remote get-url origin 2>$null) -replace "https://github.com/", "" -replace "git@github.com:", "" -replace ".git$", ""
        $Repo = $remote
    } catch {
        Write-Host "Не удалось определить репозиторий из git remote. Укажите -Repo owner/repo" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host "Запуск сборки $Workflow в $Repo@$Branch ..." -ForegroundColor Cyan
gh workflow run $Workflow --repo $Repo --branch $Branch

# Ждём завершения
$runId = gh run list --repo $Repo --branch $Branch --limit 1 --json databaseId --jq ".[0].databaseId"
if (-not $runId) {
    Write-Host "Не удалось получить ID сборки." -ForegroundColor Red
    exit 1
}

Write-Host "Run ID: $runId" -ForegroundColor Cyan
gh run watch $runId --repo $Repo --poll 5s | Out-Null

$status = gh run view $runId --repo $Repo --json conclusion --jq ".conclusion"
if ($status -ne "success") {
    Write-Host "Сборка завершена со статусом: $status" -ForegroundColor Yellow
    exit 1
}

Write-Host "Сборка успешна. Скачиваю артефакт VELORA-ipa..." -ForegroundColor Green
$outDir = Join-Path (Get-Location) "VELORA-ipa"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
gh run download $runId --repo $Repo --name VELORA-ipa --dir $outDir

Write-Host "Готово: $outDir" -ForegroundColor Green
Write-Host "Следующий шаг: подпишите IPA через Sideloadly и установите на iPhone." -ForegroundColor Cyan
