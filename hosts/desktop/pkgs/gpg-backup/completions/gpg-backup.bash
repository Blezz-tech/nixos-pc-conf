_gpg_backup_key_ids() {
  gpg --with-colons --list-secret-keys 2>/dev/null | awk -F: '$1 == "sec" { print $5 }'
}

_gpg_backup_completions() {
  local cur cmd
  cur="${COMP_WORDS[COMP_CWORD]}"
  cmd="${COMP_WORDS[1]:-}"

  if [[ ${COMP_CWORD} -eq 1 ]]; then
    COMPREPLY=( $(compgen -W "create check restore clean-master" -- "${cur}") )
    return 0
  fi

  case "${cmd}" in
    create)
      if [[ ${COMP_CWORD} -eq 2 ]]; then
        COMPREPLY=( $(compgen -d -- "${cur}") )
      elif [[ ${COMP_CWORD} -eq 3 ]]; then
        COMPREPLY=( $(compgen -W "$(_gpg_backup_key_ids)" -- "${cur}") )
      fi
      ;;
    check|restore)
      if [[ ${COMP_CWORD} -eq 2 ]]; then
        COMPREPLY=( $(compgen -f -X '!*.@(tar.zst.age|age)' -- "${cur}") )
      fi
      ;;
    clean-master)
      if [[ ${COMP_CWORD} -eq 2 ]]; then
        COMPREPLY=( $(compgen -W "$(_gpg_backup_key_ids)" -- "${cur}") )
      fi
      ;;
  esac
}

complete -F _gpg_backup_completions gpg-backup
