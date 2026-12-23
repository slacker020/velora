#Requires -Version 5.1
# VELORA: запуск облачной сборки через GitHub Actions и скачивание IPA
# Требуется: gh CLI (https://cli.github.com) и авторизация в GitHub (gh auth login)

param(
    [string]$Repo = "",
    [string]$Workflow = "build-ios.yml",
    [string]$Branch = "master",
    [int]$MaxAttempts = 8,
    [int]$WaitMinutes = 20
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Host "gh не найден. Установите GitHub CLI: https://cli.github.com" -ForegroundColor Red
    exit 1
}

gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Вы не авторизованы в GitHub. Запустите: gh auth login" -ForegroundColor Red
    exit 1
}

if (-not $Repo) {
    $remote = (git remote get-url origin 2>$null) -replace "https://github.com/", "" -replace "git@github.com:", "" -replace ".git$", ""
    if (-not $remote) {
        Write-Host "Не удалось определить репозиторий из git remote. Укажите -Repo owner/repo" -ForegroundColor Yellow
        exit 1
    }
    $Repo = $remote
}

$sha = (git rev-parse HEAD).Trim()
$runId = $null

for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
    Write-Host "Попытка $attempt из $MaxAttempts. Запуск сборки $Workflow в $Repo@$Branch ..." -ForegroundColor Cyan
    gh workflow run $Workflow --repo $Repo --ref $Branch | Out-Null
    Start-Sleep -Seconds 8

    # Ищем запуск для текущего коммита
    $run = $null
    for ($i = 0; $i -lt 10 -and -not $run; $i++) {
        $runs = gh run list --repo $Repo --workflow $Workflow --branch $Branch --limit 10 --json databaseId,headSha,createdAt | ConvertFrom-Json
        $run = $runs | Where-Object { $_.headSha -eq $sha } | Select-Object -First 1
        if (-not $run) { Start-Sleep -Seconds 5 }
    }
    if (-not $run) {
        Write-Host "Не удалось получить ID сборки." -ForegroundColor Red
        exit 1
    }
    $runId = $run.databaseId
    Write-Host "Run ID: $runId" -ForegroundColor Cyan

    $deadline = (Get-Date).AddMinutes($WaitMinutes)
    $status = ""
    while ((Get-Date) -lt $deadline) {
        $view = gh run view $runId --repo $Repo --json status,conclusion | ConvertFrom-Json
        if ($view.status -eq "completed") {
            $status = $view.conclusion
            break
        }
        Start-Sleep -Seconds 15
    }

    if ($status -eq "success") { break }

    $job = (gh api "repos/$Repo/actions/runs/$runId/jobs" | ConvertFrom-Json).jobs[0]
    $stepCount = @($job.steps).Count
    $failed = @($job.steps | Where-Object { $_.conclusion -eq "failure" } | ForEach-Object { $_.name }) -join ", "
    Write-Host "Сборка не удалась. Статус: $status; шагов: $stepCount; упали: $failed" -ForegroundColor Yellow
    if ($stepCount -gt 0 -or $status -eq "success") {
        # Раннер был выделен, значит ошибка в проекте, а не в очереди GitHub
        if ($stepCount -gt 0) { exit 1 }
    }
    Write-Host "Раннер не был выделен (очередь macOS). Пробуем ещё раз..." -ForegroundColor Yellow
}

if ($status -ne "success") {
    Write-Host "Сборка не завершилась успешно после $MaxAttempts попыток." -ForegroundColor Red
    exit 1
}

Write-Host "Сборка успешна. Скачиваю артефакт VELORA-ipa..." -ForegroundColor Green
$outDir = Join-Path (Get-Location) "VELORA-ipa"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
gh run download $runId --repo $Repo --name VELORA-ipa --dir $outDir

Write-Host "Готово: $outDir" -ForegroundColor Green
Write-Host "Следующий шаг: подпишите IPA через Sideloadly и установите на iPhone." -ForegroundColor Cyan
