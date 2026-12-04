#!/bin/bash

# Восстановление сообщений и метаданных медиа по результатам сверки без скачивания файлов.
# Все чаты: bash .local/maintenance/restore-history.sh
# Пробный запуск: bash .local/maintenance/restore-history.sh --chat=-1001432413295 --max-pages=1

set -e
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

exec 9>/tmp/tg-parser-sync.lock

if ! flock -n 9; then
    echo "Синхронизация или восстановление уже выполняется."
    exit 1
fi

docker compose -f docker-compose-web.yml exec -T parser php scripts/maintenance/restore-history.php "$@"
