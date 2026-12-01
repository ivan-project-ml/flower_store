#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

set -a
source .env.perf
set +a

: "${F_DB:?Не задан F_DB в .env}"
: "${F_DBOWNER:?Не задан F_DBOWNER в .env}"
: "${F_DBOWNER_PASS:?Не задан F_DBOWNER_PASS в .env}"
: "${SEED_PASSWORD:?Не задан SEED_PASSWORD в .env (пароль тестовых аккаунтов, не равный паролю владельца)}"

if [[ "$SEED_PASSWORD" == "$F_DBOWNER_PASS" ]]; then
  echo "SEED_PASSWORD не должен совпадать с паролем владельца БД" >&2
  exit 1
fi

bulk=0
check=0
clean=0

for arg in "$@"; do
  case "$arg" in
  --bulk) bulk=1 ;;
  --check) check=1 ;;
  --clean) clean=1 ;;
  *)
    echo "Неизвестный аргумент: $arg" >&2
    echo "Использование: $0 [--check] [--clean] [--bulk]" >&2
    exit 1
    ;;
  esac
done

PSQL=(psql -X -q
  -v ON_ERROR_STOP=1
  -v seed_password="$SEED_PASSWORD"
  -h "${PGHOST:-localhost}" -p "${PGPORT:-5432}"
  -U "$F_DBOWNER" -d "$F_DB")

# Режим только проверки
if ((check)); then
  echo ">> seed/000_preflight.sql"
  "${PSQL[@]}" -f seed/000_preflight.sql
  echo "Проверка завершена"
  exit 0
fi

# Очистка данных перед сидированием (или отдельно, если нужно)
if ((clean)); then
  echo ">> seed/00_clean.sql"
  "${PSQL[@]}" -f seed/00_clean.sql
  exit 0
fi

while IFS= read -r f; do
  echo ">> $f"
  "${PSQL[@]}" -f "$f"
done < <(find seed -maxdepth 1 -name '[0-8]*.sql' | LC_ALL=C sort)

if ((bulk)); then
  echo ">> seed/90_bulk.sql"
  "${PSQL[@]}" -f seed/90_bulk.sql
fi

echo "Seed завершён"
