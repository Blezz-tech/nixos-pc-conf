#!/usr/bin/env bash
set -euo pipefail

die() {
  echo "Ошибка: $*" >&2
  exit 1
}

require_tools() {
  local missing=()
  for tool in "$@"; do
    command -v "$tool" >/dev/null 2>&1 || missing+=("$tool")
  done
  (( ${#missing[@]} == 0 )) || die "в системе не найдены необходимые утилиты: ${missing[*]}."
}

has_gui() {
  [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] && command -v kdialog >/dev/null 2>&1
}

get_start_dir() {
  local dir="/run/media/${USER}"
  [[ -d "$dir" ]] || dir="$HOME"
  echo "$dir"
}

make_ram_tmpdir() {
  local prefix="${1:-gnupg}"
  local runtime_dir="/run/user/$(id -u)"
  [[ -d "$runtime_dir" && -w "$runtime_dir" ]] || die "каталог RAM '$runtime_dir' недоступен."
  mktemp -d "${runtime_dir}/${prefix}.XXXXXX"
}

select_dest_dir() {
  local start_dir
  start_dir=$(get_start_dir)

  if has_gui; then
    kdialog --getexistingdirectory "$start_dir" --title "Выберите папку для сохранения бэкапа GnuPG" 2>/dev/null || true
    return
  fi

  local input_dir=""
  read -r -e -p "Укажите папку для сохранения бэкапа (по умолчанию $start_dir): " input_dir
  echo "${input_dir:-$start_dir}"
}

select_archive_file() {
  local start_dir
  start_dir=$(get_start_dir)

  if has_gui; then
    kdialog --getopenfilename "$start_dir" "Архивы бэкапа (*.tar.zst.age *.age);;Все файлы (*)" --title "Выберите файл бэкапа GnuPG" 2>/dev/null || true
    return
  fi

  local input_file=""
  read -r -e -p "Укажите путь к файлу бэкапа (*.tar.zst.age): " input_file
  echo "$input_file"
}

select_secret_key() {
  local -a menu_items=()
  local -a key_ids=()
  local current_id=""
  local current_uid=""

  add_key_item() {
    if [[ -n "$current_id" ]]; then
      menu_items+=("$current_id" "${current_id} — ${current_uid:-без имени}")
      key_ids+=("$current_id")
    fi
  }

  while IFS=: read -r rec _ _ _ keyid _ _ _ _ uid _; do
    if [[ "$rec" == "sec" ]]; then
      add_key_item
      current_id="$keyid"
      current_uid=""
    elif [[ "$rec" == "uid" && -n "$current_id" && -z "$current_uid" ]]; then
      current_uid="$uid"
    fi
  done < <(gpg --with-colons --list-secret-keys 2>/dev/null)
  add_key_item

  (( ${#key_ids[@]} > 0 )) || die "в связке GnuPG не найдено ни одного закрытого ключа."

  if has_gui; then
    kdialog --menu "Выберите закрытый ключ GnuPG:" "${menu_items[@]}" --title "Выбор ключа GnuPG" 2>/dev/null || true
    return
  fi

  echo "Доступные закрытые ключи GnuPG:" >&2
  local i
  for i in "${!key_ids[@]}"; do
    echo "  $((i + 1))) ${menu_items[$((i * 2 + 1))]}" >&2
  done

  local choice=""
  read -r -p "Введите номер ключа (1-${#key_ids[@]}): " choice
  if [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#key_ids[@]} )); then
    echo "${key_ids[$((choice - 1))]}"
  fi
}

resolve_dest_dir() {
  local dest_dir="${1:-}"
  if [[ -z "$dest_dir" ]]; then
    dest_dir=$(select_dest_dir)
    [[ -n "$dest_dir" ]] || die "отменено — папка назначения не выбрана."
  fi
  [[ -d "$dest_dir" ]] || die "директория назначения '$dest_dir' не найдена."
  [[ -w "$dest_dir" ]] || die "нет прав на запись в директорию '$dest_dir'."
  echo "$dest_dir"
}

resolve_secret_key() {
  local key_id="${1:-}"
  if [[ -z "$key_id" ]]; then
    key_id=$(select_secret_key)
    [[ -n "$key_id" ]] || die "отменено — ключ GnuPG не выбран."
  fi
  echo "$key_id"
}

resolve_archive_file() {
  local archive="${1:-}"
  if [[ -z "$archive" ]]; then
    archive=$(select_archive_file)
    [[ -n "$archive" ]] || die "отменено — файл бэкапа не выбран."
  fi
  [[ -f "$archive" ]] || die "файл бэкапа '$archive' не найден."
  echo "$archive"
}

get_primary_fpr() {
  local key_id="$1"
  gpg --with-colons --list-secret-keys "$key_id" 2>/dev/null | awk -F: '
    $1 == "sec" { in_sec = 1; next }
    in_sec && $1 == "fpr" { print $10; exit }
  '
}

usage() {
  cat <<EOF
Использование: gpg-backup <команда> [аргументы]

Команды:
  create [папка_назначения] [ID_ключа]   Создать зашифрованный бэкап (папка и ключ выбираются в окне, если не указаны)
  check  [файл_бэкапа.tar.zst.age]       Проверить архив без распаковки
  restore [файл_бэкапа.tar.zst.age]      Восстановить ключи и уровни доверия
  clean-master [ID_ключа]                Удалить закрытый мастер-ключ с ПК, оставив ссылки на YubiKey
EOF
}

cmd_create() {
  require_tools age zstd gpg tar
  local dest_dir key_id fpr
  dest_dir=$(resolve_dest_dir "${1:-}")
  key_id=$(resolve_secret_key "${2:-}")

  fpr=$(get_primary_fpr "$key_id")
  [[ -n "$fpr" ]] || die "закрытый ключ '$key_id' не найден в локальной связке."

  local base_name="gnupg-backup-$(date +%F)"
  local out_file="${dest_dir%/}/${base_name}.tar.zst.age"
  if [[ -e "$out_file" ]]; then
    out_file="${dest_dir%/}/${base_name}-$(date +%H%M%S).tar.zst.age"
  fi

  local tmp_dir
  tmp_dir=$(make_ram_tmpdir "gnupg-backup")
  local success=0
  trap 'rm -rf "$tmp_dir"; [[ "$success" -eq 0 ]] && rm -f "$out_file"' EXIT

  echo "1/3 Экспорт секретных, открытых ключей и уровней доверия..."
  gpg --armor --export-secret-keys > "$tmp_dir/all-secret-keys.asc"
  gpg --armor --export > "$tmp_dir/all-public-keys.asc"
  gpg --export-ownertrust > "$tmp_dir/ownertrust.txt"

  echo "2/3 Генерация сертификата отзыва для ключа $key_id..."
  printf 'y\n0\n\ny\n' | gpg --command-fd 0 --status-fd 1 --armor --gen-revoke "$fpr" > "$tmp_dir/revocation-cert.asc"

  echo "3/3 Упаковка (zstd) и шифрование архива в $out_file (введите пароль для age)..."
  tar --zstd -cf - -C "$tmp_dir" . | age -p -o "$out_file"
  sync
  success=1

  echo "Готово! Бэкап успешно сохранён: $out_file"
}

cmd_check() {
  require_tools age zstd tar
  local archive
  archive=$(resolve_archive_file "${1:-}")

  age -d "$archive" | tar --zstd -tvf -
}

cmd_restore() {
  require_tools age zstd gpg tar
  local archive
  archive=$(resolve_archive_file "${1:-}")

  local tmp_dir
  tmp_dir=$(make_ram_tmpdir "gnupg-restore")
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
  local key_id fpr
  key_id=$(resolve_secret_key "${1:-}")

  fpr=$(get_primary_fpr "$key_id")
  [[ -n "$fpr" ]] || die "закрытый ключ '$key_id' не найден в локальной связке."

  echo "ВНИМАНИЕ! Будут удалены локальные закрытые ключи (мастер-ключ и локальные подключи) для:"
  echo "  ID: $key_id (Отпечаток: $fpr)"
  echo "Убедитесь, что вы уже сделали и проверили бэкап, а YubiKey подключён к ПК."
  read -r -p "Введите 'yes' для подтверждения: " confirm

  if [[ "$confirm" != "yes" ]]; then
    echo "Отменено."
    exit 0
  fi

  local tmp_dir
  tmp_dir=$(make_ram_tmpdir "gnupg-clean")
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
  create|check|restore)
    cmd="$1"
    shift
    "cmd_${cmd}" "$@"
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
