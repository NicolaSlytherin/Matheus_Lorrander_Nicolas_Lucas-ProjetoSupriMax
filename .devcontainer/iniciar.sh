#!/usr/bin/env bash
# Uso: iniciar.sh api|painel|mobile  (chamado pelo postAttachCommand)
# Se o servico ja estiver rodando (outra aba do editor), nao reinicia.
cd "$(dirname "$0")/../SupriMax-Unificado"
until pg_isready -q -h localhost 2>/dev/null; do sleep 1; done
rodando() { pgrep -f "$1" > /dev/null && echo "$2 ja esta rodando." && exit 0; }
case "$1" in
  api)    rodando "src/server.js" "API"; cd backend && exec npm start ;;
  painel) sleep 4; rodando "vite" "Painel"; cd frontend && exec npm run dev -- --host 0.0.0.0 ;;
  mobile) sleep 6; rodando "mobile_web.py" "App mobile"
          SUPRIMAX_PAINEL_URL="https://${CODESPACE_NAME}-5173.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}" \
          FLET_FORCE_WEB_SERVER=true exec "$HOME/.venv-suprimax/bin/python" ../.devcontainer/mobile_web.py ;;
esac
