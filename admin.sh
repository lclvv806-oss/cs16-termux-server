#!/data/data/com.termux/files/usr/bin/bash
# Админка сервера CS 1.6 через RCON. Запуск: bash admin.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CONF="$ROOT/menu.conf"
[ -f "$CONF" ] || printf 'MAP=de_dust2\nPORT=27015\n' > "$CONF"
# shellcheck disable=SC1090
. "$CONF"
PORT="${PORT:-27015}"
RPASS="kasadmin"   # поменяй в server.cfg и здесь, если нужно

C='\033[1;36m'; G='\033[1;32m'; R='\033[1;31m'; Y='\033[1;33m'; Z='\033[0m'

rcon() {
  local cmd="$1"
  python3 - "$cmd" "$PORT" "$RPASS" <<'PY'
import socket, sys, re
cmd, port, pw = sys.argv[1], int(sys.argv[2]), sys.argv[3]
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
s.settimeout(3)
s.sendto(b'\xff\xff\xff\xffrcon ' + pw.encode() + b' ' + cmd.encode(), ('127.0.0.1', port))
try:
    data, _ = s.recvfrom(8192)
    text = data.decode('utf-8', 'replace')
    if text.startswith('\xff\xff\xff\xff'):
        text = text[4:]
    text = re.sub(r'\^[0-9]', '', text)
    print(text.strip())
except Exception:
    print('Нет ответа. Сервер запущен? Правильный rcon_password?')
s.close()
PY
}

running() { pgrep -f '^\./xash' >/dev/null 2>&1; }

ask() { local p="$1"; printf '%s: ' "$p"; read -r v || true; printf '%s' "$v"; }

while true; do
  clear 2>/dev/null || true
  echo -e "${C}===== OC CS 1.6 — АДМИНКА =====${Z}"
  if running; then echo -e "Сервер: ${G}РАБОТАЕТ${Z}  Порт: $PORT"; else echo -e "Сервер: ${R}ОСТАНОВЛЕН${Z}  Сначала запусти (пункт 1 в cs16)"; fi
  echo
  echo "  1) Список игроков"
  echo "  2) Кикнуть игрока"
  echo "  3) Забанить по ID"
  echo "  4) Забанить по IP"
  echo "  5) Список банов"
  echo "  6) Разбанить IP / ID"
  echo "  7) Выключить/включить голос и чат"
  echo "  8) Написать всем игрокам"
  echo "  9) Сменить карту"
  echo " 10) Пароль сервера"
  echo " 11) Перезапустить раунд"
  echo " 12) Произвольная команда"
  echo "  0) Выход"
  echo
  printf "Выбор: "
  read -r c || break
  case "$c" in
    1) rcon "status"; wait_after=1; ;;
    2) v=$(ask "Имя или #ID игрока"); [ -n "$v" ] && rcon "kick $v"; wait_after=1; ;;
    3) v=$(ask "#ID игрока (из status)"); [ -n "$v" ] && rcon "banid 0 $v"; wait_after=1; ;;
    4) v=$(ask "IP адрес"); [ -n "$v" ] && rcon "addip 0 $v"; wait_after=1; ;;
    5) echo "-- IP баны --"; rcon "listip"; echo "-- ID баны --"; rcon "listid"; wait_after=1; ;;
    6) printf "Что снять (ip/id)? "; read -r t || true; v=$(ask "IP или ID"); if [ "$t" = "id" ]; then rcon "removeid $v"; else rcon "removeip $v"; fi; wait_after=1; ;;
    7) printf "0=выключить, 1=включить: "; read -r m || true; rcon "sv_voiceenable ${m:-0}"; rcon "sv_alltalk ${m:-0}"; wait_after=1; ;;
    8) v=$(ask "Сообщение"); [ -n "$v" ] && rcon "say $v"; wait_after=1; ;;
    9) v=$(ask "Название карты (например de_inferno)"); [ -n "$v" ] && rcon "changelevel $v"; wait_after=1; ;;
    10) v=$(ask "Новый пароль"); [ -n "$v" ] && rcon "sv_password \"$v\""; wait_after=1; ;;
    11) rcon "mp_restartgame 1"; wait_after=1; ;;
    12) v=$(ask "Команда"); [ -n "$v" ] && rcon "$v"; wait_after=1; ;;
    0) echo "Пока."; break; ;;
    *) echo "Нажми 1-12 или 0."; wait_after=1; ;;
  esac
  if [ "${wait_after:-0}" = 1 ]; then
    echo
    printf 'Enter — продолжить...'
    read -r _ || true
  fi
done
