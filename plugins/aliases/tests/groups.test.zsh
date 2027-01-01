#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/aliases.plugin.zsh}"
(( $+commands[python3] )) || { print -u2 'Python 3 is required for this test'; exit 1; }

export ANSI_COLORS_DISABLED=1 PYTHONDONTWRITEBYTECODE=1
typeset -i failures=0 tests=0

unalias -a
# `builtin` keeps these out of the alias collision check in CI.
builtin alias ga='git add' gc='git commit' dim='docker images' dps='docker ps' ll='ls -l'

check() {
  local expected="$1"
  shift
  local output="$(als "$@")"
  (( tests++ ))

  if [[ "$output" == "$expected" ]]; then
    print -r -- "PASS: als $*"
  else
    print -u2 -r -- "FAIL: als $*"
    print -u2 -r -- "  output: ${(qqq)output} (expected ${(qqq)expected})"
    (( failures++ ))
  fi
}

check $'[_default]\n\n[docker]\n\n[git]' --groups
check '[git]' --groups -g git

# A keyword selects the groups, but their aliases stay hidden.
check '[git]' --groups git
check '[git]' --groups commit
check $'[docker]\n\n[git]' --groups i
check '[git]' --groups -g git i
check '' --groups nomatch

# Without --groups, the matching aliases are still listed.
check $'[git]\n\tga = git add\n\tgc = git commit' git
check $'[git]\n\tgc = git commit' -g git commit

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
