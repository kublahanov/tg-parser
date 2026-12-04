# Разовые исправления данных

Скрипты запускаются через команды из [.local/maintenance](../../../.local/maintenance/README.md).

- [fix-message-timestamps.php](fix-message-timestamps.php) — проверка дат сообщений и исправление с `--apply`.
- [restore-history.php](restore-history.php) — восстановление сообщений по результатам сверки без скачивания файлов.
- [restore-history-status.php](restore-history-status.php) — просмотр состояния восстановления.

Состояние сверки и восстановления хранится в `parser/var/history-audit/`.
