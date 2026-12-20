# Exporta backup.sql e confirma os ficheiros wp-content.
param([switch]$CommitAndPush)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Test-Path ".env")) { throw "Não existe .env. Executa primeiro .\Start-WordPress.ps1." }
if (-not (Test-Path "db")) { New-Item -ItemType Directory -Force -Path "db" | Out-Null }
if (-not (Test-Path "wp-content")) { New-Item -ItemType Directory -Force -Path "wp-content" | Out-Null }

$services = docker compose ps --status running --services
if ($LASTEXITCODE -ne 0 -or $services -notcontains "db" -or $services -notcontains "wordpress") {
    throw "Os serviços db e wordpress têm de estar em execução. Executa docker compose up -d."
}

Write-Host "A exportar a base de dados..."
$dumpLines = @(docker compose exec -T db sh -c 'exec mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --single-transaction --set-gtid-purged=OFF wordpress')
$dumpExitCode = $LASTEXITCODE
if ($dumpExitCode -ne 0) { throw "Falha ao criar db/backup.sql." }

# Grava UTF-8 sem BOM para evitar problemas ao importar o dump MySQL.
$dumpText = [string]::Join("`n", $dumpLines) + "`n"
[System.IO.File]::WriteAllText(
    (Join-Path $PSScriptRoot "db/backup.sql"),
    $dumpText,
    [System.Text.UTF8Encoding]::new($false)
)

$backup = Get-Item "db/backup.sql"
if ($backup.Length -lt 100) { throw "O backup parece vazio ou incompleto." }
Write-Host ("Backup criado: db/backup.sql ({0:N0} bytes)" -f $backup.Length) -ForegroundColor Green

$contentFiles = @(Get-ChildItem "wp-content" -Recurse -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne ".gitkeep" })
Write-Host ("Ficheiros wp-content encontrados: {0}" -f $contentFiles.Count)
if ($contentFiles.Count -eq 0) {
    Write-Warning "wp-content ainda não contém ficheiros. Confirma que o WordPress já terminou a instalação."
}

if ($CommitAndPush) {
    git add README.md db/backup.sql wp-content
    if ($LASTEXITCODE -ne 0) { throw "git add falhou." }
    git status --short
    git commit -m "chore: add WordPress database backup and content"
    if ($LASTEXITCODE -ne 0) { throw "git commit falhou; confirma se existem alterações staged." }
    git push origin main
    if ($LASTEXITCODE -ne 0) { throw "git push falhou." }
    Write-Host "Backup e wp-content enviados para GitHub." -ForegroundColor Green
} else {
    Write-Host "Para enviar os ficheiros após atualizar README.md com as credenciais de entrega, executa: .\Export-WordPress.ps1 -CommitAndPush" -ForegroundColor Yellow
}
