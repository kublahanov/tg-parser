# Скрипты парсера

Эти PHP-скрипты выполняются внутри контейнера `parser`. Для обычного ручного запуска используйте оболочки из [.local/commands](../../.local/commands/README.md).

- [sync.php](sync.php) — синхронизация сообщений, отправителей и тем; поддерживает `--chat` и `--no-media`.
- [add-chat.php](add-chat.php) — добавление чата для синхронизации.
- [sync-topics.php](sync-topics.php) — отдельное обновление тем форумов.
- [sync-senders.php](sync-senders.php) — заполнение отправителей в ранее сохранённой истории.
- [audit-history.php](audit-history.php) — поиск пропущенных сообщений без скачивания медиа; [audit-history-status.php](audit-history-status.php) — просмотр результата сверки.
- [retry-media.php](retry-media.php) — отдельная загрузка файлов, которые ещё не скачаны.

Разовые исправления данных вынесены в [maintenance](maintenance/README.md).
