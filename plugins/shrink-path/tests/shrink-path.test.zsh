#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/shrink-path.plugin.zsh}" || exit 1

HOME=${0:A:h:h:h:h}
cd "$HOME/plugins/shrink-path" || exit 1
typeset -i failures=0

check_path() {
  local output=$(shrink_path)
  if [[ $output == "$2" ]]; then
    print -r -- "PASS: $1"
  else
    print -u2 -r -- "FAIL: $1 -> $output (expected $2)"
    (( failures++ ))
  fi
}

zstyle ':prompt:shrink_path' fish yes
check_path 'fish keeps the last directory' '~/p/shrink-path'
zstyle ':prompt:shrink_path' last no
check_path 'last can disable the fish default' '~/p/s'
zstyle ':prompt:shrink_path' last 2
check_path 'last can keep more directories' '~/plugins/shrink-path'

(( failures == 0 ))
