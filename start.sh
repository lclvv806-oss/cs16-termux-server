#!/data/data/com.termux/files/usr/bin/bash
# Запуск: bash start.sh [карта] [порт]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
MAP="${1:-de_dust2}"
PORT="${2:-27015}"
command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
echo "Сервер: $MAP, UDP $PORT. Остановка: bash stop.sh"
proot-distro login debian -- env ROOT="$ROOT" MAP="$MAP" PORT="$PORT" XASH_GAMEDIR=cstrike bash -c '
  cd "$ROOT/server" || exit 1
  exec ./xash -ip 0.0.0.0 -port "$PORT" -game cstrike +map "$MAP" +maxplayers 10
'
