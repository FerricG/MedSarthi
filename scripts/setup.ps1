<#
.SYNOPSIS
First-time setup script for MedSarthi (Backend venv, Python deps, Frontend npm deps, .env templates, and DB seed).
#>
$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
$BackendDir = Join-Path $RootDir "backend"
$FrontendDir = Join-Path $RootDir "frontend"
$VenvDir = Join-Path $BackendDir ".venv"
$VenvPython = Join-Path $VenvDir "Scripts\python.exe"

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " MedSarthi First-Time Setup" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

# 1. Environment templates
$RootEnv = Join-Path $RootDir ".env"
$EnvExample = Join-Path $RootDir ".env.example"
if (-not (Test-Path $RootEnv) -and (Test-Path $EnvExample)) {
    Copy-Item $EnvExample $RootEnv
    Write-Host "[1/4] Created .env from .env.example" -ForegroundColor Green
} else {
    Write-Host "[1/4] Root .env already present (keeping existing configuration)" -ForegroundColor Yellow
}

$FrontendEnvLocal = Join-Path $FrontendDir ".env.local"
$FrontendEnvExample = Join-Path $FrontendDir ".env.example"
if (-not (Test-Path $FrontendEnvLocal) -and (Test-Path $FrontendEnvExample)) {
    Copy-Item $FrontendEnvExample $FrontendEnvLocal
    Write-Host "      Created frontend/.env.local from frontend/.env.example" -ForegroundColor Green
}

# 2. Backend virtual environment & dependencies
if (-not (Test-Path $VenvPython)) {
    Write-Host "[2/4] Creating Python virtual environment at backend/.venv ..." -ForegroundColor Green
    py -3.13 -m venv $VenvDir
} else {
    Write-Host "[2/4] Using existing backend/.venv" -ForegroundColor Yellow
}
& $VenvPython -m pip install --upgrade pip
& $VenvPython -m pip install -r (Join-Path $BackendDir "requirements.txt")

# 3. Database initialization & seed
Write-Host "[3/4] Initializing SQLite WAL database & synthetic Knowledge Base ..." -ForegroundColor Green
Push-Location $BackendDir
try {
    & $VenvPython -m app.seeds.seed_data
} finally {
    Pop-Location
}

# 4. Frontend dependencies
Write-Host "[4/4] Installing frontend Node.js dependencies ..." -ForegroundColor Green
Push-Location $FrontendDir
try {
    npm.cmd install
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "Setup complete! Run 'npm run dev' (development) or 'npm run start' (production)." -ForegroundColor Cyan
