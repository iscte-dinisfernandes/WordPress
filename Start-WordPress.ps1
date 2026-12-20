# Inicia a stack WordPress/MySQL/phpMyAdmin.
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "Foi criado .env a partir de .env.example. Confirma as passwords antes de continuar." -ForegroundColor Yellow
    notepad .env
    Read-Host "Guarda o .env e prime ENTER para continuar"
}

try {
    docker version --format '{{.Server.Version}}' | Out-Null
} catch {
    Write-Error "Docker Engine não está disponível. Abre o Docker Desktop e espera até indicar que está a correr."
    exit 1
}
if ($LASTEXITCODE -ne 0) {
    Write-Error "Docker Engine não está disponível. Abre o Docker Desktop e espera até indicar que está a correr."
    exit 1
}

New-Item -ItemType Directory -Force -Path "db", "wp-content" | Out-Null
docker compose config --quiet
if ($LASTEXITCODE -ne 0) { throw "Configuração Docker Compose inválida." }

docker compose up -d
if ($LASTEXITCODE -ne 0) { throw "Não foi possível iniciar os contentores." }

docker compose ps
Write-Host ""
Write-Host "WordPress:  http://localhost" -ForegroundColor Green
Write-Host "phpMyAdmin: http://localhost:8081" -ForegroundColor Green
Write-Host "Instala o WordPress em português e cria o site/CV."
