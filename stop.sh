#!/data/data/com.termux/files/usr/bin/bash
# Остановка сервера
ROOT="$(cd "$(dirname "$0")" && pwd)"

if [ -f "$ROOT/server.pid" ]; then
  kill "$(cat "$ROOT/server.pid")" 2>/dev/null || true
  rm -f "$ROOT/server.pid"
fi
for p in $(pgrep -f '^\./xash' 2>/dev/null || true); do
  kill "$p" 2>/dev/null || true
done
# proot --kill-on-exit забьёт дочерний процесс сервера
for p in $(pgrep -f 'proot-distro login debian' 2>/dev/null || true); do
  case "$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null)" in
    *xash*) kill "$p" 2>/dev/null || true ;;
  esac
done
command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true
echo "Сервер остановлен."
