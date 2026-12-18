#!/data/data/com.termux/files/usr/bin/bash
# Делает ярлыки в домашней папке: bash ~/menu.sh работает из любого места
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="${HOME:-/data/data/com.termux/files/home}"

for s in menu start start-bg stop install tunnel; do
  printf '#!/data/data/com.termux/files/usr/bin/bash\nexec bash "%s/%s.sh" "$@"\n' "$ROOT" "$s" > "$HOME_DIR/$s.sh"
  chmod +x "$HOME_DIR/$s.sh"
done

# Одна команда: menu (и tunnel для туннеля)
printf '#!/data/data/com.termux/files/usr/bin/bash\nexec bash "%s/menu.sh" "$@"\n' "$ROOT" > "$PREFIX/bin/menu"
printf '#!/data/data/com.termux/files/usr/bin/bash\nexec bash "%s/tunnel.sh" "$@"\n' "$ROOT" > "$PREFIX/bin/tunnel"
chmod +x "$PREFIX/bin/menu" "$PREFIX/bin/tunnel"

echo "Готово. Теперь просто: menu   (и tunnel для интернета)"
