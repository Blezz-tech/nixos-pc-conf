_gpg_backup_completions() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD-1]}"

  if [[ ${COMP_CWORD} -eq 1 ]]; then
    COMPREPLY=( $(compgen -W "create check restore clean-master" -- "${cur}") )
    return 0
  fi

  case "${prev}" in
    create)
      COMPREPLY=( $(compgen -d -- "${cur}") )
      ;;
    check|restore)
      COMPREPLY=( $(compgen -f -X '!*.@(tar.zst.age|age)' -- "${cur}") )
      ;;
  esac
}

complete -F _gpg_backup_completions gpg-backup
