#!/data/data/com.termux/files/usr/bin/bash
# Менеджер сервера CS 1.6. Запуск: bash menu.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CONF="$ROOT/menu.conf"
LOG="$ROOT/server.log"

[ -f "$CONF" ] || printf 'MAP=de_dust2\nPORT=27015\n' > "$CONF"
# shellcheck disable=SC1090
. "$CONF"

C='\033[1;36m'; G='\033[1;32m'; R='\033[1;31m'; Y='\033[1;33m'; Z='\033[0m'

running() { pgrep -f '^\./xash' >/dev/null 2>&1; }
ip_addr() { ip -4 addr show wlan0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -1; }
save_conf() { printf 'MAP=%s\nPORT=%s\n' "$MAP" "$PORT" > "$CONF"; }

draw() {
  clear 2>/dev/null || true
  echo -e "${C}===== OC CS 1.6 — СЕРВЕР =====${Z}"
  if running; then
    echo -e "Статус:   ${G}РАБОТАЕТ${Z}"
    echo -e "IP:       ${Y}$(ip_addr)${Z}    UDP: ${Y}$PORT${Z}"
    echo -e "Карта:    $MAP"
    echo -e "В игре:   ${G}connect $(ip_addr):$PORT${Z}"
  else
    echo -e "Статус:   ${R}ОСТАНОВЛЕН${Z}"
    echo -e "Запусти пунктом 1 — это нормально."
  fi
  echo
  echo "  1) Запустить"
  echo "  2) Остановить"
  echo "  3) Перезапустить"
  echo "  4) Лог"
  echo "  5) Сменить карту"
  echo "  6) Настроить server.cfg"
  echo "  7) Консоль сервера"
  echo "  8) Интернет-туннель (играют все)"
  echo "  9) Админка (кик, бан, мут)"
  echo "  0) Выход"
  echo
  printf "Выбор: "
}

do_start() {
  if running; then echo "Уже запущен."; return; fi
  bash "$ROOT/start-bg.sh" "$MAP" "$PORT" >/dev/null 2>&1
  sleep 3
  if running; then echo "Запущено."; else echo -e "${R}Не запустилось. Смотри пункт 4 (лог).${Z}"; fi
}

do_stop() {
  if ! running; then echo "Уже остановлен."; return; fi
  bash "$ROOT/stop.sh" >/dev/null 2>&1
  sleep 2
  echo "Остановлено."
}

do_restart() {
  bash "$ROOT/stop.sh" >/dev/null 2>&1
  sleep 2
  do_start
}

do_log() {
  if [ -f "$LOG" ]; then tail -n 20 "$LOG"; else echo "Лога пока нет."; fi
}

do_map() {
  if [ ! -d "$ROOT/server/cstrike/maps" ]; then echo "Сначала выполни install.sh"; return; fi
  echo "Карты (первые 40):"
  local i=0
  for f in "$ROOT"/server/cstrike/maps/*.bsp; do
    [ -e "$f" ] || continue
    printf '  %s\n' "$(basename "$f" .bsp)"
    i=$((i+1)); [ "$i" -ge 40 ] && break
  done
  printf 'Название карты (пусто = отмена): '
  read -r m || true
  [ -n "$m" ] || return
  MAP="$m"; save_conf
  echo "Карта: $MAP. Перезапусти сервер пунктом 3."
}

do_cfg() {
  local cfg="$ROOT/server.cfg"
  [ -f "$cfg" ] || { echo "Нет server.cfg"; return; }
  if ! command -v nano >/dev/null 2>&1; then
    pkg install -y nano >/dev/null 2>&1 || { echo "Не получилось. Открой вручную: $cfg"; return; }
  fi
  nano "$cfg"
  cp -f "$cfg" "$ROOT/server/cstrike/server.cfg" 2>/dev/null || true
  echo "Если сервер запущен — перезапусти пунктом 3."
}

while true; do
  draw
  read -r c || break
  wait_after=0
  case "$c" in
    1) do_start; ;;
    2) do_stop; ;;
    3) do_restart; ;;
    4) do_log; wait_after=1; ;;
    5) do_map; wait_after=1; ;;
    6) do_cfg; ;;
    7) echo "Выход в консоль. Ctrl+C вернёт в Termux."; exec bash "$ROOT/start.sh" "$MAP" "$PORT"; ;;
    8) bash "$ROOT/tunnel.sh"; ;;
    9) bash "$ROOT/admin.sh"; ;;
    0) echo "Пока. Сервер продолжает работать, если был запущен."; break; ;;
    *) echo "Нажми 1-7 или 0."; wait_after=1; ;;
  esac
  if [ "$wait_after" = 1 ]; then
    echo
    printf 'Enter — продолжить...'
    read -r _ || true
  fi
done
