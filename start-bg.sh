#!/data/data/com.termux/files/usr/bin/bash
# Запуск сервера в фоне: bash start-bg.sh [карта] [порт]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
if pgrep -f '^\./xash' >/dev/null 2>&1; then
  echo "Сервер уже запущен. Сначала: bash stop.sh"
  exit 1
fi
setsid nohup bash "$ROOT/start.sh" "$@" > "$ROOT/server.log" 2>&1 < /dev/null &
echo $! > "$ROOT/server.pid"
echo "Сервер запущен в фоне. Лог: server.log. Остановка: bash stop.sh"
