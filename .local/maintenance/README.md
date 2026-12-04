# Разовые операции обслуживания

Здесь лежат команды для уже выполненных исправлений данных. Они не входят в обычную синхронизацию.

- [fix-message-timestamps.sh](fix-message-timestamps.sh) — проверка и исправление дат сообщений.
- [restore-history.sh](restore-history.sh) — восстановление сообщений по результатам сверки истории.
- [restore-history-status.sh](restore-history-status.sh) — просмотр прогресса восстановления.

Соответствующие PHP-скрипты описаны в [parser/scripts/maintenance](../../parser/scripts/maintenance/README.md). Результаты сверки и состояние восстановления сохраняются в `parser/var/history-audit/`.
