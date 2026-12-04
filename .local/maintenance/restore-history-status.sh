#!/bin/bash

# Прогресс восстановления сообщений по результатам сверки.

set -e
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

docker compose -f docker-compose-web.yml exec -T parser php scripts/maintenance/restore-history-status.php
