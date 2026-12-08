#!/bin/bash

# Очистка папки media

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MEDIA_DIR="$PROJECT_DIR/media"

echo "🔧 Очистка каталога медиа: $MEDIA_DIR"
echo "📁 Корень проекта: $PROJECT_DIR"
echo "👤 Текущий пользователь: $(whoami):$(id -gn)"

# Проверка существования папки media
if [[ ! -d "$MEDIA_DIR" ]]; then
    echo "❌ Каталог $MEDIA_DIR не существует."
    exit 1
fi

# Вывод содержимого для подтверждения
echo
echo "📦 Содержимое $MEDIA_DIR:"
find "$MEDIA_DIR" -mindepth 1 -exec basename {} \; | sed 's/^/   📄 /'
echo

# Подтверждение удаления
read -p "⚠️  Продолжить? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "👋 Отменено пользователем."
    exit 0
fi

# Смена владельца на текущего пользователя
echo "🔄 Меняем владельца $MEDIA_DIR на $(whoami):$(id -gn)..."
sudo chown -R "$(whoami):$(id -gn)" "$MEDIA_DIR" || { echo "❌ Не удалось изменить владельца."; exit 1; }

# Удаление всего, кроме .gitkeep
echo "🗑️ Удаляем все файлы и каталоги, кроме .gitkeep..."
find "$MEDIA_DIR" -mindepth 1 ! -name '.gitkeep' -exec rm -rf {} + && echo "✅ Очищено!" || { echo "❌ Не удалось удалить файлы."; exit 1; }

echo "✨ Каталог медиа успешно очищен."
