#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ ! -f "$ROOT/.env" ]; then
  echo "Не найден файл $ROOT/.env (скопируй .env.example)" >&2
  exit 2
fi

set -a
source "$ROOT/.env.perf"
set +a

: "${F_DB:?задай LIB_DB в .env}"
: "${SUPERUSER:?задай PGSUPERUSER в .env}"
: "${PGHOST=localhost}"
: "${PGPORT=5432}"

LEVEL="hard"
ASSUME_YES="no"

while [ $# -gt 0 ]; do
  case "$1" in
  --level)
    if [ $# -lt 2 ]; then
      echo "У --level нужно значение: hard или full" >&2
      exit 2
    fi
    LEVEL="$2"
    shift 2
    ;;
  --yes)
    ASSUME_YES="yes"
    shift
    ;;
  *)
    echo "Неизвестный аргумент: $1" >&2
    exit 2
    ;;
  esac
done

case "$LEVEL" in
hard | full) ;;
*)
  echo "Уровень должен быть hard или full, получено: $LEVEL" >&2
  exit 2
  ;;
esac

case "$PGHOST" in
localhost | 127.0.0.1) ;;
*)
  echo "Сброс разрешён только на локальной машине, получено: $PGHOST" >&2
  exit 3
  ;;
esac

if [[ ! "$F_DB" =~ ^flower_[a-z0-9_]+$ ]]; then
  echo "Имя базы '$F_DB' не соответствует шаблону проекта" >&2
  exit 3
fi

echo "Будет удалена база '$F_DB' на $PGHOST:$PGPORT (уровень: $LEVEL)"

if [ "$ASSUME_YES" != "yes" ]; then
  read -r -p "Продолжить? [y/N] " ANSWER
  if [ "$ANSWER" != "y" ]; then
    echo "Отменено"
    exit 1
  fi
fi

if [ "$LEVEL" = "full" ]; then
  DROP_ROLES="true"
else
  DROP_ROLES="false"
fi

psql -X -w -h "$PGHOST" -p "$PGPORT" -U "$SUPERUSER" -d postgres \
  -v ON_ERROR_STOP=1 \
  -v dbname="$F_DB" \
  -v owner_role="$F_DBOWNER" \
  -v drop_roles="$DROP_ROLES" \
  -f "$ROOT/start/10_reset.sql"
