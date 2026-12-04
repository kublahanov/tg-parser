#!/usr/bin/env bash

set -euo pipefail

usage() {
    echo "Использование: bash .local/git/update_from_upstream.sh [--push]"
    echo "По умолчанию обновляет только локальные ветки. --push также отправляет master в origin."
}

push_master=false

case ${1:-} in
    '') ;;
    --push) push_master=true ;;
    --help|-h)
        usage
        exit 0
        ;;
    *)
        usage >&2
        exit 2
        ;;
esac

if [[ $# -gt 1 ]]; then
    usage >&2
    exit 2
fi

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

if [[ $(git branch --show-current) != 'tg-parser' ]]; then
    echo 'Запускайте скрипт из ветки tg-parser.' >&2
    exit 1
fi

if [[ -n $(git status --porcelain --untracked-files=normal) ]]; then
    echo 'Рабочая копия содержит изменения. Сохраните или уберите их перед обновлением.' >&2
    exit 1
fi

if ! git show-ref --verify --quiet refs/heads/master; then
    echo 'Локальная ветка master не найдена.' >&2
    exit 1
fi

git remote get-url upstream >/dev/null

if [[ $push_master == true ]]; then
    git remote get-url origin >/dev/null
fi

git fetch --prune upstream

if ! git show-ref --verify --quiet refs/remotes/upstream/master; then
    echo 'В upstream нет ветки master.' >&2
    exit 1
fi

if ! git merge-base --is-ancestor master upstream/master; then
    echo 'Локальную master нельзя обновить до upstream/master простым продвижением.' >&2
    exit 1
fi

git switch master
git merge --ff-only upstream/master
git switch tg-parser

if ! git merge --no-edit master; then
    echo 'Слияние остановилось на конфликте в tg-parser. Разрешите его или выполните git merge --abort.' >&2
    exit 1
fi

if [[ $push_master == true ]]; then
    git push origin master
fi

echo 'Локальная tg-parser обновлена. Проверьте код и тесты перед запуском контейнеров.'
