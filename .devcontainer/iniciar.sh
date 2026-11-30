#!/usr/bin/env bash
# Roda sempre que o Codespace liga: API (3001), painel (5173) e app mobile web (8550).
cd "$(dirname "$0")/../SupriMax-Unificado"
until pg_isready -q -h localhost 2>/dev/null; do sleep 1; done
pkill -f "src/server.js" 2>/dev/null; pkill -f vite 2>/dev/null; pkill -f mobile_web.py 2>/dev/null

(cd backend && setsid nohup npm start > /tmp/backend.log 2>&1 &)
sleep 3
(cd frontend && setsid nohup npm run dev -- --host 0.0.0.0 > /tmp/painel.log 2>&1 &)
(FLET_FORCE_WEB_SERVER=true setsid nohup "$HOME/.venv-suprimax/bin/python" ../.devcontainer/mobile_web.py > /tmp/mobile.log 2>&1 &)
echo "Logs: /tmp/backend.log /tmp/painel.log /tmp/mobile.log"
