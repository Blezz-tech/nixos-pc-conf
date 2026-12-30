#!/usr/bin/env bash
set -euo pipefail

DEFAULT_DEST="${GPG_BACKUP_DEST:-/run/media/${USER}/EF31-F133}"
DEFAULT_KEY="${GPG_BACKUP_KEY:-78E9CCD7CF92CD8F}"

require_age() {
  if ! command -v age >/dev/null 2>&1; then
    echo "Ошибка: утилита 'age' не найдена в системе." >&2
    exit 1
  fi
}

usage() {
  cat <<EOF
Использование: gpg-backup <команда> [аргументы]

Команды:
  create [папка_назначения] [ID_ключа]   Создать зашифрованный бэкап GnuPG через age (по умолчанию: $DEFAULT_DEST)
  check  <файл_бэкапа.tar.gz.age>        Проверить архив и вывести список файлов без распаковки
  restore <файл_бэкапа.tar.gz.age>       Восстановить ключи и уровни доверия из бэкапа
  clean-master [ID_ключа]                Удалить закрытый мастер-ключ с ПК, оставив ссылки на YubiKey
EOF
}

cmd_create() {
  require_age
  local dest_dir="${1:-$DEFAULT_DEST}"
  local key_id="${2:-$DEFAULT_KEY}"

  if [[ ! -d "$dest_dir" ]]; then
    echo "Ошибка: директория назначения '$dest_dir' не найдена. Проверьте, примонтирована ли флешка." >&2
    exit 1
  fi

  local out_file="${dest_dir%/}/gnupg-backup-$(date +%F).tar.gz.age"
  local tmp_dir
  tmp_dir=$(mktemp -d "/run/user/$(id -u)/gnupg-backup.XXXXXX")
  local success=0
  trap 'rm -rf "$tmp_dir"; [[ "$success" -eq 0 ]] && rm -f "$out_file"' EXIT

  echo "1/3 Экспорт секретных, открытых ключей и уровней доверия..."
  gpg --armor --export-secret-keys > "$tmp_dir/all-secret-keys.asc"
  gpg --armor --export > "$ /all-public-keys.asc"
  gpg --export-ownertrust > "$tmp_dir/ownertrust.txt"

  echo "2/3 Генерация сертификата отзыва для ключа $key_id..."
  gpg --armor --gen-revoke "$key_id" > "$tmp_dir/revocation-cert.asc"

  echo "3/3 Упаковка и шифрование архива в $out_file (введите пароль для age)..."
  tar -czf - -C "$tmp_dir" . | age -p -o "$out_file"
  sync
  success=1

  echo "Готово! Бэкап успешно сохранён: $out_file"
}

cmd_check() {
  require_age
  local archive="${1:-}"
  if [[ -z "$archive" || ! -f "$archive" ]]; then
    echo "Ошибка: укажите существующий файл бэкапа (*.tar.gz.age)." >&2
    exit 1
  fi

  age -d "$archive" | tar -tzvf -
}

cmd_restore() {
  require_age
  local archive="${1:-}"
  if [[ -z "$archive" || ! -f "$archive" ]]; then
    echo "Ошибка: укажите существующий файл бэкапа (*.tar.gz.age)." >&2
    exit 1
  fi

  local tmp_dir
  tmp_dir=$(mktemp -d "/run/user/$(id -u)/gnupg-restore.XXXXXX")
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "1/2 Расшифровка и распаковка в оперативную память..."
  age -d "$archive" | tar -xzf - -C "$tmp_dir"

  echo "2/2 Импорт закрытых ключей и уровней доверия..."
  gpg --import "$tmp_dir/all-secret-keys.asc"
  [[ -f "$tmp_dir/all-public-keys.asc" ]] && gpg --import "$tmp_dir/all-public-keys.asc"
  [[ -f "$tmp_dir/ownertrust.txt" ]] && gpg --import-ownertrust "$tmp_dir/ownertrust.txt"

  echo "Готово! Ключи успешно импортированы, временные файлы очищены."
}

cmd_clean_master() {
  local key_id="${1:-$DEFAULT_KEY}"

  local fpr
  fpr=$(gpg --with-colons --list-secret-keys "$key_id" 2>/dev/null | awk -F: '$1 == "fpr" { print $10; exit }')

  if [[ -z "$fpr" ]]; then
    echo "Ошибка: закрытый ключ '$key_id' не найден в локальной связке." >&2
    exit 1
  fi

  echo "ВНИМАНИЕ! Будут удалены локальные закрытые ключи (мастер-ключ и локальные подключи) для:"
  echo "  ID: $key_id (Отпечаток: $fpr)"
  echo "Убедитесь, что вы уже сделали и проверили бэкап, а YubiKey подключён к ПК."
  read -r -p "Введите 'yes' для подтверждения: " confirm

  if [[ "$confirm" != "yes" ]]; then
    echo "Отменено."
    exit 0
  fi

  local tmp_dir
  tmp_dir=$(mktemp -d "/run/user/$(id -u)/gnupg-clean.XXXXXX")
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "1/3 Сохранение публичного ключа во временную папку в RAM..."
  gpg --armor --export "$fpr" > "$tmp_dir/pub.asc"

  echo "2/3 Удаление локальных закрытых ключей..."
  gpg --batch --yes --delete-secret-keys "$fpr"

  echo "3/3 Восстановление публичного ключа и привязка YubiKey..."
  gpg --import "$tmp_dir/pub.asc"
  gpg --card-status >/dev/null

  echo "Готово! Текущий статус секретных ключей:"
  gpg -K "$key_id"
}

case "${1:-}" in
  create)
    shift
    cmd_create "$@"
    ;;
  check)
    shift
    cmd_check "$@"
    ;;
  restore)
    shift
    cmd_restore "$@"
    ;;
  clean-master)
    shift
    cmd_clean_master "$@"
    ;;
  -h|--help|help|"")
    usage
    ;;
  *)
    echo "Неизвестная команда: $1" >&2
    usage >&2
    exit 1
    ;;
esac
