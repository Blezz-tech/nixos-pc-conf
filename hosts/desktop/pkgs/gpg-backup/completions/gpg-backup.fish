complete -c gpg-backup -f
complete -c gpg-backup -n "__fish_use_subcommand" -a "create" -d "Создать зашифрованный бэкап GnuPG"
complete -c gpg-backup -n "__fish_use_subcommand" -a "check" -d "Проверить архив бэкапа"
complete -c gpg-backup -n "__fish_use_subcommand" -a "restore" -d "Восстановить ключи из бэкапа"
complete -c gpg-backup -n "__fish_use_subcommand" -a "clean-master" -d "Удалить закрытый мастер-ключ с ПК"

complete -c gpg-backup -n "__fish_seen_subcommand_from create" -a "(__fish_complete_directories)"
complete -c gpg-backup -n "__fish_seen_subcommand_from check restore" -F -a "*.tar.zst.age *.age"
