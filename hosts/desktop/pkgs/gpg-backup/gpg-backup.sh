#!/usr/bin/env bash
set -euo pipefail

DEFAULT_KEY="${GPG_BACKUP_KEY:-78E9CCD7CF92CD8F}"

require_tools() {
  local missing=()
  for tool in "$@"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      missing+=("$tool")
    fi
  done

  if (( ${#missing[@]} > 0 )); then
    echo "Ошибка: в системе не найдены необходимые утилиты: ${missing[*]}." >&2
    exit 1
  fi
}

select_dest_dir() {
  local start_dir="/run/media/${USER}"
  [[ -d "$start_dir" ]] || start_dir="$HOME"

  if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    if command -v kdialog >/dev/null 2>&1; then
      kdialog --getexistingdirectory "$start_dir" --title "Выберите папку для сохранения бэкапа GnuPG" 2>/dev/null || true
      return
    elif command -v zenity >/dev/null 2>&1; then
      zenity --file-selection --directory --filename="${start_dir}/" --title="Выберите папку для сохранения бэкапа GnuPG" 2>/dev/null || true
      return
    fi
  fi

  local input_dir=""
  read -r -e -p "Укажите папку для сохранения бэкапа (по умолчанию $start_dir): " input_dir
  echo "${input_dir:-$start_dir}"
}

select_archive_file() {
  local start_dir="/run/media/${USER}"
  [[ -d "$start_dir" ]] || start_dir="$HOME"

  if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    if command -v kdialog >/dev/null 2>&1; then
      kdialog --getopenfilename "$start_dir" "Архивы бэкапа (*.tar.zst.age *.age);;Все файлы (*)" --title "Выберите файл бэкапа GnuPG" 2>/dev/null || true
      return
    elif command -v zenity >/dev/null 2>&1; then
      zenity --file-selection --filename="${start_dir}/" --file-filter="Архивы бэкапа | *.tar.zst.age *.age" --file-filter="Все файлы | *" --title="Выберите файл бэкапа GnuPG" 2>/dev/null || true
      return
    fi
  fi

  local input_file=""
  read -r -e -p "Укажите путь к файлу бэкапа (*.tar.zst.age): " input_file
  echo "$input_file"
}

usage() {
  cat <<EOF
Использование: gpg-backup <команда> [аргументы]

Команды:
  create [папка_назначения] [ID_ключа]   Создать зашифрованный бэкап (если папка не указана — откроется окно выбора)
  check  [файл_бэкапа.tar.zst.age]       Проверить архив без распаковки (если файл не указан — откроется окно выбора)
  restore [файл_бэкапа.tar.zst.age]      Восстановить ключи и уровни доверия (если файл не указан — откроется окно выбора)
  clean-master [ID_ключа]                Удалить закрытый мастер-ключ с ПК, оставив ссылки на YubiKey
EOF
}

cmd_create() {
  require_tools age zstd gpg tar
  local dest_dir="${1:-}"
  local key_id="${2:-$DEFAULT_KEY}"

  if [[ -z "$dest_dir" ]]; then
    dest_dir=$(select_dest_dir)
    if [[ -z "$dest_dir" ]]; then
      echo "Отменено: папка назначения не выбрана." >&2
      exit 1
    fi
  fi

  if [[ ! -d "$dest_dir" ]]; then
    echo "Ошибка: директория назначения '$dest_dir' не найдена." >&2
    exit 1
  fi

  local out_file="${dest_dir%/}/gnupg-backup-$(date +%F).tar.zst.age"
  local tmp_dir
  tmp_dir=$(mktemp -d "/run/user/$(id -u)/gnupg-backup.XXXXXX")
  local success=0
  trap 'rm -rf "$tmp_dir"; [[ "$success" -eq 0 ]] && rm -f "$out_file"' EXIT

  echo "1/3 Экспорт секретных, открытых ключей и уровней доверия..."
  gpg --armor --export-secret-keys > "$tmp_dir/all-secret-keys.asc"
  gpg --armor --export > "$tmp_dir/all-public-keys.asc"
  gpg --export-ownertrust > "$tmp_dir/ownertrust.txt"

  echo "2/3 Генерация сертификата отзыва для ключа $key_id..."
  gpg --armor --gen-revoke "$key_id" > "$tmp_dir/revocation-cert.asc"

  echo "3/3 Упаковка (zstd) и шифрование архива в $out_file (введите пароль для age)..."
  tar --zstd -cf - -C "$tmp_dir" . | age -p -o "$out_file"
  sync
  success=1

  echo "Готово! Бэкап успешно сохранён: $out_file"
}

cmd_check() {
  require_tools age zstd tar
  local archive="${1:-}"

  if [[ -z "$archive" ]]; then
    archive=$(select_archive_file)
    if [[ -z "$archive" ]]; then
      echo "Отменено: файл бэкапа не выбран." >&2
      exit 1
    fi
  fi

  if [[ ! -f "$archive" ]]; then
    echo "Ошибка: файл бэкапа '$archive' не найден." >&2
    exit 1
  fi

  age -d "$archive" | tar --zstd -tvf -
}

cmd_restore() {
  require_tools age zstd gpg tar
  local archive="${1:-}"

  if [[ -z "$archive" ]]; then
    archive=$(select_archive_file)
    if [[ -z "$archive" ]]; then
      echo "Отменено: файл бэкапа не выбран." >&2
      exit 1
    fi
  fi

  if [[ ! -f "$archive" ]]; then
    echo "Ошибка: файл бэкапа '$archive' не найден." >&2
    exit 1
  fi

  local tmp_dir
  tmp_dir=$(mktemp -d "/run/user/$(id -u)/gnupg-restore.XXXXXX")
  trap 'rm -rf "$tmp_dir"' EXIT

  echo "1/2 Расшифровка и распаковка в оперативную память..."
  age -d "$archive" | tar --zstd -xf - -C "$tmp_dir"

  echo "2/2 Импорт закрытых ключей и уровней доверия..."
  gpg --import "$tmp_dir/all-secret-keys.asc"
  [[ -f "$tmp_dir/all-public-keys.asc" ]] && gpg --import "$tmp_dir/all-public-keys.asc"
  [[ -f "$tmp_dir/ownertrust.txt" ]] && gpg --import-ownertrust "$tmp_dir/ownertrust.txt"

  echo "Готово! Ключи успешно импортированы, временные файлы очищены."
}

cmd_clean_master() {
  require_tools gpg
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
