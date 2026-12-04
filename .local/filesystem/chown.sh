#!/bin/bash

# Восстанавливает владельца исходных файлов, не затрагивая данные контейнеров.

set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo 'Запускайте скрипт от обычного пользователя: он сам вызовет sudo для chown.'
    exit 1
fi

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
CURRENT_USER=$(id -un)
CURRENT_GROUP=$(id -gn)

if [[ ${1:-} != '' && ${1:-} != '--dry-run' ]]; then
    echo "Использование: bash .local/filesystem/chown.sh [--dry-run]"
    exit 2
fi

mapfile -d '' -t target_paths < <(
    find "$PROJECT_DIR" \
        \( -path "$PROJECT_DIR/.git" \
            -o -path "$PROJECT_DIR/.mysql" \
            -o -path "$PROJECT_DIR/media" \
            -o -path "$PROJECT_DIR/sessions" \
            -o -path "$PROJECT_DIR/parser/var" \
            -o -path "$PROJECT_DIR/web-api/media" \
            -o -path "$PROJECT_DIR/vendor" \
            -o -path "$PROJECT_DIR/web-api/vendor" \
            -o -path "$PROJECT_DIR/.runtime" \
            -o -path "$PROJECT_DIR/.idea" \
            -o -path "$PROJECT_DIR/.agents" \
            -o -path "$PROJECT_DIR/.aws" \
            -o -path "$PROJECT_DIR/.codex" \) -prune \
        -o \( ! -user "$CURRENT_USER" -o ! -group "$CURRENT_GROUP" \) -print0
)

echo "Каталог проекта: $PROJECT_DIR"
echo "Владелец: $CURRENT_USER:$CURRENT_GROUP"
echo "Путей для исправления: ${#target_paths[@]}"

if [[ ${1:-} == '--dry-run' ]]; then
    if [[ ${#target_paths[@]} -gt 0 ]]; then
        printf '%s\n' "${target_paths[@]}"
    fi

    exit 0
fi

if [[ ${#target_paths[@]} -eq 0 ]]; then
    exit 0
fi

read -r -p 'Изменить владельца найденных исходных файлов? (y/n): ' answer

if [[ $answer != 'y' && $answer != 'Y' ]]; then
    echo 'Отменено.'
    exit 0
fi

printf '%s\0' "${target_paths[@]}" | sudo xargs -0 -r chown -h -- "$CURRENT_USER:$CURRENT_GROUP"
echo 'Готово.'
