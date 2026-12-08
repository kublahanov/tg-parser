#!/bin/bash

# Скрипт для остановки стека

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit
echo "🚀  Запуск из каталога: $(pwd)"
docker compose -f ../docker-compose-web.yml down && echo "✅ Успешно!" || echo "❌ Не удалось остановить!"
