#!/data/data/com.termux/files/usr/bin/bash
# Интернет-туннель для сервера CS 1.6 через playit.gg (поддерживает UDP).
# Запуск: bash tunnel.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
SOCK="$PREFIX/tmp/playitd.sock"
SECRET_DIR="$HOME/.config/playit_gg"
SECRET="$SECRET_DIR/playit.toml"
LOG="$ROOT/playitd.log"
PIDF="$ROOT/playit.pid"

ensure_deps() {
  if ! command -v playitd >/dev/null 2>&1 || ! command -v playit-cli >/dev/null 2>&1; then
    echo "Ставлю playit из Termux User Repository..."
    pkg install -y tur-repo >/dev/null 2>&1 || { echo "Не удалось поставить tur-repo"; return 1; }
    pkg update -y >/dev/null 2>&1
    pkg install -y playit tmux >/dev/null 2>&1 || { echo "Не удалось поставить playit"; return 1; }
  fi
  return 0
}

daemon_running() { pgrep -f 'playitd --socket-path' >/dev/null 2>&1; }

start_daemon() {
  ensure_deps || return 1
  if daemon_running; then echo "Демон уже работает."; return 0; fi
  mkdir -p "$SECRET_DIR" "$PREFIX/tmp"
  chmod 700 "$SECRET_DIR"
  setsid nohup playitd --socket-path "$SOCK" --secret-path "$SECRET" --log-path "$LOG" >/dev/null 2>&1 &
  echo $! > "$PIDF"
  command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
  sleep 3
  if daemon_running; then echo "Демон запущен."; else echo "Демон не запустился — смотри лог (пункт 4)."; fi
}

do_setup() {
  start_daemon || return 1
  echo
  echo "Открой эту ссылку в браузере, войди в playit.gg и подтверди агента:"
  echo
  playit-cli --socket-path "$SOCK" setup 2>&1
  echo
  echo "После подтверждения проверь статус пунктом 3."
  echo "Ссылка одноразовая: повторно её открывать не надо."
}

do_status() {
  if ! daemon_running; then echo "Демон не запущен. Включи пунктом 1."; return; fi
  playit-cli --socket-path "$SOCK" status 2>&1 | sed -n '1,14p'
  echo
  echo "Дальше в панели https://playit.gg/account/tunnels создай туннель:"
  echo "  Local IP: 127.0.0.1"
  echo "  Local Port: 27015 (или твой порт сервера)"
  echo "  Protocol: UDP"
}

do_log() {
  if [ -f "$LOG" ]; then tail -n 20 "$LOG"; else echo "Лога пока нет."; fi
}

do_stop() {
  if daemon_running; then
    if [ -f "$PIDF" ]; then kill "$(cat "$PIDF")" 2>/dev/null || true; fi
    pkill -f 'playitd --socket-path' 2>/dev/null || true
    sleep 2
    echo "Туннель выключен."
  else
    echo "Туннель и так выключен."
  fi
  rm -f "$PIDF" "$SOCK"
  command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true
}

while true; do
  clear 2>/dev/null || true
  echo "===== OC CS 1.6 — ИНТЕРНЕТ-ТУННЕЛЬ ====="
  if daemon_running; then echo "Туннель: ВКЛЮЧЕН"; else echo "Туннель: ВЫКЛЮЧЕН"; fi
  echo
  echo "  1) Включить туннель"
  echo "  2) Привязать аккаунт playit.gg (один раз)"
  echo "  3) Статус и настройка туннеля"
  echo "  4) Лог"
  echo "  5) Выключить"
  echo "  0) Выход"
  echo
  printf "Выбор: "
  read -r c || break
  wait_after=0
  case "$c" in
    1) start_daemon; ;;
    2) do_setup; wait_after=1; ;;
    3) do_status; wait_after=1; ;;
    4) do_log; wait_after=1; ;;
    5) do_stop; ;;
    0) echo "Пока. Сервер и туннель остаются в том состоянии, в котором были."; break; ;;
    *) echo "Нажми 1-5 или 0."; wait_after=1; ;;
  esac
  if [ "$wait_after" = 1 ]; then
    echo
    printf 'Enter — продолжить...'
    read -r _ || true
  fi
done
