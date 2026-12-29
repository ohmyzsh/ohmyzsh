#!/usr/bin/env zsh

# Run with: zsh -df plugins/poetry/tests/psh.test.zsh
emulate -LR zsh

# Skip completion generation even if Poetry is installed.
path=()
source "${0:A:h:h}/poetry.plugin.zsh"

poetry() {
  case "$*" in
    'shell --help') return 1 ;;
    'env activate')
      print -r -- 'activated="project with spaces"'
      return $activate_status
      ;;
    *) return 99 ;;
  esac
}

activated=''
activate_status=7
psh
[[ $? == 7 && -z $activated ]] || {
  print -u2 'FAIL: psh must return the failure status without evaluating output'
  exit 1
}

activate_status=0
psh
[[ $? == 0 && $activated == 'project with spaces' ]] || {
  print -u2 'FAIL: psh must activate in the current shell'
  exit 1
}
