#!/data/data/com.termux/files/usr/bin/bash
# Менеджер сервера CS 1.6 с меню. Запуск: bash menu.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
CONF="$ROOT/menu.conf"
LOG="$ROOT/server.log"

[ -f "$CONF" ] || printf 'MAP=de_dust2\nPORT=27015\n' > "$CONF"
# shellcheck disable=SC1090
. "$CONF"

running() { pgrep -f '^\./xash' >/dev/null 2>&1; }
ip_addr() { ip -4 addr show wlan0 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -1; }

save_conf() { printf 'MAP=%s\nPORT=%s\n' "$MAP" "$PORT" > "$CONF"; }

status() {
  echo "---------- Статус ----------"
  if running; then
    echo "Сервер: ЗАПУЩЕН"
    echo "IP: $(ip_addr)  UDP: $PORT  Карта: $MAP"
    echo "Подключение в игре: connect $(ip_addr):$PORT"
  else
    echo "Сервер: ОСТАНОВЛЕН"
    echo "Запусти пунктом 2. Карта: $MAP, порт: $PORT"
  fi
  echo "----------------------------"
}

do_start() {
  if running; then echo "Уже запущен."; return; fi
  bash "$ROOT/start-bg.sh" "$MAP" "$PORT" || { echo "Не удалось запустить — смотри лог: $LOG"; return; }
  sleep 4
  if running; then echo "Сервер запущен."; else echo "Не запустился — смотри лог: $LOG"; fi
}

do_stop() {
  if ! running; then echo "Сервер и так остановлен."; return; fi
  bash "$ROOT/stop.sh"
  sleep 2
}

do_restart() {
  bash "$ROOT/stop.sh"
  sleep 2
  do_start
}

do_log() {
  if [ -f "$LOG" ]; then tail -n 25 "$LOG"; else echo "Лога пока нет — запусти сервер."; fi
}

do_map() {
  if [ ! -d "$ROOT/server/cstrike/maps" ]; then echo "Сначала выполни install.sh"; return; fi
  echo "Доступные карты (первые 40):"
  local i=0 list=()
  for f in "$ROOT"/server/cstrike/maps/*.bsp; do
    [ -e "$f" ] || continue
    list+=("$(basename "$f" .bsp)")
    printf '  %s\n' "$(basename "$f" .bsp)"
    i=$((i+1)); [ "$i" -ge 40 ] && break
  done
  echo "Введи название карты (например de_dust2) или пусто — отмена:"
  read -r m || true
  [ -n "$m" ] || return
  MAP="$m"; save_conf
  echo "Карта: $MAP. Если сервер запущен — перезапусти пунктом 4."
}

do_cfg() {
  local cfg="$ROOT/server.cfg"
  [ -f "$cfg" ] || { echo "Нет server.cfg"; return; }
  if ! command -v nano >/dev/null 2>&1; then
    echo "Ставлю nano для редактирования..."
    pkg install -y nano >/dev/null 2>&1 || { echo "Не получилось. Открой вручную: $cfg"; return; }
  fi
  nano "$cfg"
  cp -f "$cfg" "$ROOT/server/cstrike/server.cfg" 2>/dev/null || true
  echo "Если сервер запущен — перезапусти пунктом 4."
}

while true; do
  clear 2>/dev/null || true
  echo "===== KAS CS 1.6 — менеджер сервера ====="
  status
  echo "1) Запустить в фоне"
  echo "2) Остановить"
  echo "3) Перезапустить"
  echo "4) Лог (последние строки)"
  echo "5) Сменить карту"
  echo "6) Настроить server.cfg"
  echo "7) Консоль сервера (в этом окне)"
  echo "0) Выход"
  printf 'Выбор: '
  read -r c || break
  case "$c" in
    1) do_start; ;;
    2) do_stop; ;;
    3) do_restart; ;;
    4) do_log; ;;
    5) do_map; ;;
    6) do_cfg; ;;
    7) echo "Выход в консоль сервера (Ctrl+C вернёт в Termux)."; exec bash "$ROOT/start.sh" "$MAP" "$PORT"; ;;
    0) echo "Пока."; break; ;;
    *) echo "Не понял. Нажми 1-7 или 0."; ;;
  esac
  echo
  echo "Нажми Enter чтобы продолжить..."
  read -r _ || break
done
