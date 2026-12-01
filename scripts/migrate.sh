#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

DIRS=(struct grant rls trigger index)

action="${1:-}"

case "$action" in
deploy)
  for dir in "${DIRS[@]}"; do
    echo "=== DEPLOY: $dir ==="
    sqitch --chdir "$dir" deploy --verify
  done
  echo "Накат всех слоёв завершён"
  ;;

revert)
  for ((i = ${#DIRS[@]} - 1; i >= 0; i--)); do
    dir="${DIRS[$i]}"
    echo "=== REVERT: $dir ==="
    sqitch --chdir "$dir" revert -y
  done
  echo "Откат всех слоёв завершён"
  ;;

verify)
  for dir in "${DIRS[@]}"; do
    echo "=== VERIFY: $dir ==="
    sqitch --chdir "$dir" verify
  done
  echo "Проверка завершена"
  ;;

*)
  echo "Использование: $0 {deploy|revert|verify|status}" >&2
  exit 1
  ;;
esac
