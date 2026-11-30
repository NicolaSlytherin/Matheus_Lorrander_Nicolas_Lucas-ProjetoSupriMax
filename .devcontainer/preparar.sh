#!/usr/bin/env bash
# Roda uma vez, quando o Codespace e criado: instala dependencias e popula o banco.
set -e
cd "$(dirname "$0")/../SupriMax-Unificado"

sudo apt-get update -qq
sudo apt-get install -y -qq postgresql-client python3-venv python3-pip > /dev/null

export PGHOST=localhost PGUSER=postgres PGPASSWORD=postgres PGCLIENTENCODING=UTF8
echo "Aguardando o PostgreSQL..."
until pg_isready -q; do sleep 1; done

if ! psql -d painel -tAc "SELECT 1 FROM information_schema.tables WHERE table_name='solicitacoes'" | grep -q 1; then
  echo "Criando tabelas e dados de demonstracao..."
  psql -q -v ON_ERROR_STOP=1 -d painel -f backend/db/schema.sql
  psql -q -v ON_ERROR_STOP=1 -d painel -f backend/db/seed.sql
fi

[ -f backend/.env ] || cp backend/.env.example backend/.env
sed -i 's#^DATABASE_URL=.*#DATABASE_URL=postgres://postgres:postgres@localhost:5432/painel#' backend/.env

(cd backend && npm install --no-audit --no-fund)
(cd frontend && npm install --no-audit --no-fund)

# App mobile (Flet) em modo web
python3 -m venv "$HOME/.venv-suprimax"
"$HOME/.venv-suprimax/bin/pip" install -q -r requirements.txt
"$HOME/.venv-suprimax/bin/pip" install -q "flet-web==1.0.5" || "$HOME/.venv-suprimax/bin/pip" install -q flet-web
echo "Pronto."
