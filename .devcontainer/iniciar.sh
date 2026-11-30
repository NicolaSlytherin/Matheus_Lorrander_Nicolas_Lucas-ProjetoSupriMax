#!/usr/bin/env bash
# Uso: iniciar.sh api|painel|mobile  (roda em primeiro plano; chamado pelo postAttachCommand)
cd "$(dirname "$0")/../SupriMax-Unificado"
until pg_isready -q -h localhost 2>/dev/null; do sleep 1; done
case "$1" in
  api)    pkill -f "src/server.js"; sleep 1; cd backend && exec npm start ;;
  painel) pkill -f vite; sleep 4; cd frontend && exec npm run dev -- --host 0.0.0.0 ;;
  mobile) pkill -f mobile_web.py; sleep 6; SUPRIMAX_PAINEL_URL="https://${CODESPACE_NAME}-5173.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}" FLET_FORCE_WEB_SERVER=true exec "$HOME/.venv-suprimax/bin/python" ../.devcontainer/mobile_web.py ;;
esac
