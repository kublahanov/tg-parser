# Локальный Docker

- [start_local_web.sh](start_local_web.sh) — запускает стек `docker-compose-web.yml`, подбирая свободный порт для nginx и веб API.
- [stop_local_web.sh](stop_local_web.sh) — останавливает тот же стек.
- [remove_images.sh](remove_images.sh), [remove_volumes.sh](remove_volumes.sh), [stop_local_minus_v.sh](stop_local_minus_v.sh) — сохранённые для истории заготовки. Сейчас в них нет исполняемых команд.

Название `web` у команд историческое: отдельного контейнера веб-страницы в текущем Compose нет.
