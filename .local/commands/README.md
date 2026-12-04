# Команды парсера

Запускаются из корня проекта через `bash .local/commands/<имя>.sh`. Скрипты сами переходят в корень проекта и обращаются к контейнеру `parser` из `docker-compose-web.yml`.

- [sync.sh](sync.sh) — сообщения, отправители и темы форумов. По умолчанию скачивает медиа; `--no-media` сохраняет только сообщения и сведения о файлах.
- [add-chat.sh](add-chat.sh) — добавление чата по имени, ссылке или ID.
- [sync-topics.sh](sync-topics.sh) — отдельное обновление тем форумов.
- [sync-senders.sh](sync-senders.sh) — ручное заполнение отправителей в старой истории.
- [audit-history.sh](audit-history.sh) — сверка Telegram с базой без скачивания медиа; [audit-history-status.sh](audit-history-status.sh) показывает её результат.
- [retry-media.sh](retry-media.sh) — отдельная докачка файлов с `downloaded = 0`. Параметр `--limit` ограничивает число записей, а не объём данных.

Разовые исправления находятся в [разделе обслуживания](../maintenance/README.md). Соответствующие PHP-скрипты описаны в [parser/scripts](../../parser/scripts/README.md).
