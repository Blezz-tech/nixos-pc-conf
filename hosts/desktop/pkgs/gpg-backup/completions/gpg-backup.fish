function __gpg_backup_secret_keys
  gpg --with-colons --list-secret-keys 2>/dev/null | awk -F: '
    $1 == "sec" {
      if (id != "") printf "%s\t%s\n", id, (uid != "" ? uid : "без имени")
      id = $5; uid = ""
    }
    $1 == "uid" && id != "" && uid == "" { uid = $10 }
    END {
      if (id != "") printf "%s\t%s\n", id, (uid != "" ? uid : "без имени")
    }
  '
end

complete -c gpg-backup -f
complete -c gpg-backup -n "__fish_use_subcommand" -a "create" -d "Создать зашифрованный бэкап GnuPG"
complete -c gpg-backup -n "__fish_use_subcommand" -a "check" -d "Проверить архив бэкапа"
complete -c gpg-backup -n "__fish_use_subcommand" -a "restore" -d "Восстановить ключи из бэкапа"
complete -c gpg-backup -n "__fish_use_subcommand" -a "clean-master" -d "Удалить закрытый мастер-ключ с ПК"

complete -c gpg-backup -n "__fish_seen_subcommand_from create; and test (count (commandline -opc)) -eq 2" -a "(__fish_complete_directories)"
complete -c gpg-backup -n "__fish_seen_subcommand_from create; and test (count (commandline -opc)) -eq 3" -a "(__gpg_backup_secret_keys)"
complete -c gpg-backup -n "__fish_seen_subcommand_from check restore; and test (count (commandline -opc)) -eq 2" -F -a "*.tar.zst.age *.age"
complete -c gpg-backup -n "__fish_seen_subcommand_from clean-master; and test (count (commandline -opc)) -eq 2" -a "(__gpg_backup_secret_keys)"
