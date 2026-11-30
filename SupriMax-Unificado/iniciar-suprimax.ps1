# iniciar-suprimax.ps1
# Coloque este arquivo na pasta raiz SupriMax-Unificado (onde ficam backend\, frontend\ e mobile\)
# Execute:  powershell -ExecutionPolicy Bypass -File .\iniciar-suprimax.ps1

$ErrorActionPreference = "Stop"
$raiz = $PSScriptRoot
Set-Location $raiz

function Falha($msg) { Write-Host "`n[ERRO] $msg" -ForegroundColor Red; Read-Host "Enter para sair"; exit 1 }
function Ok($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }

if (-not (Test-Path "$raiz\backend\db\schema.sql")) { Falha "Rode este script dentro da pasta SupriMax-Unificado." }

# 1. Node.js 20+
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Falha "Node.js nao encontrado. Instale a versao LTS em https://nodejs.org e abra um novo PowerShell." }
$nodeMajor = [int]((node -v).TrimStart('v').Split('.')[0])
if ($nodeMajor -lt 20) { Falha "Node $(node -v) e antigo. Instale o Node 20 ou mais novo." }
Ok "Node $(node -v)"

# 2. PostgreSQL (procura no PATH e na pasta padrao do instalador)
if (-not (Get-Command psql -ErrorAction SilentlyContinue)) {
    $pgBin = Get-ChildItem "C:\Program Files\PostgreSQL\*\bin\psql.exe" -ErrorAction SilentlyContinue |
             Sort-Object FullName -Descending | Select-Object -First 1
    if (-not $pgBin) { Falha "PostgreSQL nao encontrado. Instale em https://www.postgresql.org/download/windows/ (versao 14+)." }
    $env:Path = "$($pgBin.DirectoryName);$env:Path"
}
Ok "PostgreSQL: $(psql --version)"

$pgUser = Read-Host "Usuario do PostgreSQL (Enter = postgres)"
if (-not $pgUser) { $pgUser = "postgres" }
$senha = Read-Host "Senha do usuario $pgUser" -AsSecureString
$env:PGPASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($senha))
$env:PGUSER = $pgUser
$env:PGHOST = "localhost"

# 3. Banco "painel" (so cria e popula se ainda nao existir)
$existe = psql -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='painel'"
if ($LASTEXITCODE -ne 0) { Falha "Nao consegui conectar no PostgreSQL. Confira usuario/senha e se o servico esta rodando." }
if ($existe -eq "1") {
    Ok "Banco 'painel' ja existe (schema e seed nao foram reaplicados)"
} else {
    createdb painel; if ($LASTEXITCODE -ne 0) { Falha "Falha ao criar o banco." }
    psql -v ON_ERROR_STOP=1 -d painel -f backend\db\schema.sql; if ($LASTEXITCODE -ne 0) { Falha "Erro no schema.sql" }
    psql -v ON_ERROR_STOP=1 -d painel -f backend\db\seed.sql;   if ($LASTEXITCODE -ne 0) { Falha "Erro no seed.sql" }
    Ok "Banco 'painel' criado e populado"
}

# 4. .env do backend
if (-not (Test-Path backend\.env)) {
    Copy-Item backend\.env.example backend\.env
    Ok "backend\.env criado a partir do .env.example"
}
Write-Host "`nConfira em backend\.env se DATABASE_URL usa o usuario/senha certos, ex.:" -ForegroundColor Yellow
Write-Host "  DATABASE_URL=postgres://${pgUser}:SUA_SENHA@localhost:5432/painel" -ForegroundColor Yellow
notepad backend\.env
Read-Host "Depois de salvar o .env, pressione Enter para continuar"

# 5. Dependencias
Push-Location backend;  npm install; if ($LASTEXITCODE -ne 0) { Pop-Location; Falha "npm install do backend falhou" };  Pop-Location
Push-Location frontend; npm install; if ($LASTEXITCODE -ne 0) { Pop-Location; Falha "npm install do frontend falhou" }; Pop-Location
Ok "Dependencias instaladas"

# 6. Sobe backend e painel em janelas separadas
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$raiz\backend'; npm start"
Start-Sleep -Seconds 4
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$raiz\frontend'; npm run dev"
Start-Sleep -Seconds 6
Start-Process "http://localhost:5173"

Ok "Backend (porta 3001) e painel (porta 5173) iniciados. Nao feche as duas janelas novas."
Write-Host "No painel: login em modo dev como Diretor, Gerente de vendas ou Analista -> menu Solicitacoes."
Read-Host "`nEnter para fechar esta janela"
