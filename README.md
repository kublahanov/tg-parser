# Tg-Parser

Сервис для парсинга каналов Telegram.

Сохраняет сообщения, сведения об отправителях, темы форумов и медиа из Telegram. Для запросов к Telegram используется TelegramApiServer. Данные хранятся в MariaDB, файлы — в локальной папке (media).

Основной состав [docker-compose-web.yml](docker-compose-web.yml): `api` (TelegramApiServer), `mysql`, `parser`, `web-api` и `nginx`. Nginx отдаёт запросы к веб API. Фронтенд разрабатывается в отдельном проекте (самостоятельно).

## Работа с данными

Для ручной синхронизации всех активных чатов:

```bash
bash .local/commands/sync.sh
```

Скрипт загружает новые сообщения, а при первой загрузке или её продолжении — старую историю. Для форумных супергрупп он обновляет темы. Флаг `--no-media` сохраняет сообщения и сведения о файлах без их скачивания. Заполнение отправителей в уже сохранённой истории, сверка пропусков и докачка файлов доступны отдельными командами.

## Документация

- [Текущий алгоритм работы парсера](README.Parser.md).
- [Команды синхронизации и загрузки](.local/commands/README.md).
- [Разовые операции для обслуживания](.local/maintenance/README.md).
- [Локальный команды Docker](.local/docker/README.md).
- [Операции с файлами](.local/filesystem/README.md).
- [Обновление исходного TelegramApiServer](.local/git/README.md).
- [PHP-скрипты парсера](parser/scripts/README.md), [проверки](parser/tests/README.md) и [вспомогательные скрипты](parser/misc/README.md).

## Внешние ссылки

- [Документация TelegramApiServer](README.TelegramApiServer.md).
- [Документация MadelineProto](https://docs.madelineproto.xyz/API_docs/methods/) ↗.
- [Методы Telegram API](https://core.telegram.org/methods) ↗.
