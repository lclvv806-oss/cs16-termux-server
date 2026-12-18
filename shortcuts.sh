#!/data/data/com.termux/files/usr/bin/bash
# Делает ярлыки в домашней папке: bash ~/menu.sh работает из любого места
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="${HOME:-/data/data/com.termux/files/home}"

for s in menu start start-bg stop install tunnel; do
  printf '#!/data/data/com.termux/files/usr/bin/bash\nexec bash "%s/%s.sh" "$@"\n' "$ROOT" "$s" > "$HOME_DIR/$s.sh"
  chmod +x "$HOME_DIR/$s.sh"
done

echo "Готово. Теперь из любой папки: bash ~/menu.sh"
