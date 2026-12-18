#!/data/data/com.termux/files/usr/bin/bash
# Установка сервера CS 1.6 в Termux. Запуск: bash install.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
DD_URL="https://github.com/SteamRE/DepotDownloader/releases/download/DepotDownloader_3.4.0/DepotDownloader-linux-arm64.zip"

echo "== 1/5. Проверяю Termux =="
for p in proot-distro curl python3 tar; do
  command -v "$p" >/dev/null 2>&1 || pkg install -y "$p"
done

echo "== 2/5. Debian внутри Termux =="
if ! proot-distro login debian -- true >/dev/null 2>&1; then
  proot-distro install debian
fi
proot-distro login debian -- bash -c 'apt-get update -qq && apt-get install -y -qq ca-certificates'

echo "== 3/5. Скачиваю загрузчик Steam =="
mkdir -p "$ROOT/tools"
if [ ! -x "$ROOT/tools/DepotDownloader" ]; then
  curl -L --retry 3 -o "$ROOT/tools/dd.zip" "$DD_URL"
  python3 -c "import zipfile; zipfile.ZipFile('$ROOT/tools/dd.zip').extractall('$ROOT/tools')"
  chmod +x "$ROOT/tools/DepotDownloader"
  rm -f "$ROOT/tools/dd.zip"
fi

echo "== 4/5. Скачиваю файлы игры из Steam (анонимно, ~250 МБ) =="
export SSL_CERT_FILE="$PREFIX/etc/ssl/certs/cacert.pem"
proot-distro login debian -- bash -c "cd '$ROOT' && ./tools/DepotDownloader -app 90 -depot 1 -os linux -osarch 32 -dir base -validate >/dev/null && ./tools/DepotDownloader -app 90 -depot 11 -os linux -osarch 32 -dir base -validate >/dev/null"

echo "== 5/5. Собираю игровую папку =="
mkdir -p "$ROOT/server/valve" "$ROOT/server/cstrike"
# Копируем данные Valve, но не их 32-битные библиотеки — вместо них свои arm64
(cd "$ROOT/base/valve" && tar cf - --exclude='*.so' --exclude='*.dll' --exclude='*.dylib' --exclude='*.exe' .) | (cd "$ROOT/server/valve" && tar xf -)
(cd "$ROOT/base/cstrike" && tar cf - --exclude='*.so' --exclude='*.dll' --exclude='*.dylib' --exclude='*.exe' .) | (cd "$ROOT/server/cstrike" && tar xf -)
# Свои открытые arm64-библиотеки поверх
cp -a "$ROOT/bin/." "$ROOT/server/"
cp -f "$ROOT/server.cfg" "$ROOT/server/cstrike/server.cfg"
chmod +x "$ROOT/server/xash" "$ROOT/start.sh" "$ROOT/stop.sh" 2>/dev/null || true

echo "ГОТОВО. Запуск: bash start.sh"
echo "В домашнем Wi-Fi: connect <IP телефона>:27015. Для интернета нужен проброс UDP-порта или ZeroTier."
