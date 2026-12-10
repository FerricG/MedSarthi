<#
.SYNOPSIS
Builds (if needed) and starts MedSarthi in production mode (Uvicorn + Next.js production server).
#>
param(
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$BackendDir = Join-Path $RootDir "backend"
$FrontendDir = Join-Path $RootDir "frontend"
$VenvPython = Join-Path $BackendDir ".venv\Scripts\python.exe"

if (-not (Test-Path $VenvPython)) {
    Write-Error "Backend virtual environment not found at $VenvPython. Run '.\scripts\setup.ps1' first."
    exit 1
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " MedSarthi Production Runner" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

# Ensure database is initialized & seeded (idempotent)
Push-Location $BackendDir
try {
    & $VenvPython -m app.seeds.seed_data
} finally {
    Pop-Location
}

# Ensure Next.js production build is up to date
$BuildIdPath = Join-Path $FrontendDir ".next\BUILD_ID"
if (-not $SkipBuild -or -not (Test-Path $BuildIdPath)) {
    Write-Host "[1/3] Building Next.js frontend for production ..." -ForegroundColor Green
    Push-Location $FrontendDir
    try {
        npm.cmd run build
    } finally {
        Pop-Location
    }
}

$backendProc = $null
$frontendProc = $null

try {
    Write-Host "[2/3] Starting FastAPI backend on http://127.0.0.1:8000 ..." -ForegroundColor Green
    $backendProc = Start-Process -FilePath $VenvPython `
        -ArgumentList "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1", "--port", "8000" `
        -WorkingDirectory $BackendDir `
        -NoNewWindow -PassThru

    Write-Host "[3/3] Starting Next.js production server on http://localhost:3000 ..." -ForegroundColor Green
    $frontendProc = Start-Process -FilePath "npm.cmd" `
        -ArgumentList "run", "start" `
        -WorkingDirectory $FrontendDir `
        -NoNewWindow -PassThru

    Write-Host ""
    Write-Host "Production servers are running. Press Ctrl+C to stop." -ForegroundColor Yellow
    while (-not $backendProc.HasExited -and -not $frontendProc.HasExited) {
        Start-Sleep -Seconds 1
    }
} finally {
    Write-Host "Stopping MedSarthi production services..." -ForegroundColor Yellow
    if ($backendProc -and -not $backendProc.HasExited) {
        Stop-Process -Id $backendProc.Id -Force -ErrorAction SilentlyContinue
    }
    if ($frontendProc -and -not $frontendProc.HasExited) {
        Stop-Process -Id $frontendProc.Id -Force -ErrorAction SilentlyContinue
    }
}
