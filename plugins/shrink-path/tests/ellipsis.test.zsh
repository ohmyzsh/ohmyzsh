#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/shrink-path.plugin.zsh}" || exit 1

HOME=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$HOME"' EXIT

# The directory tree of the README, and a name made of two one-letter words.
command mkdir -p "$HOME/home/me/f o o/bar/quux" "$HOME/home/me/f o o/biz" \
  "$HOME/home/me/f i g/baz" "$HOME/a b"

typeset -i failures=0 tests=0
check() {
  local expected=$1 dir=$2 output
  shift 2
  # -t hides the temporary directory from the result.
  output=$(shrink_path -t "$@" "$HOME/$dir" 2>&1)
  (( tests++ ))
  if [[ $output == "$expected" ]]; then
    print -r -- "PASS: $* -> $output"
  else
    print -u2 -r -- "FAIL: $* -> $output (expected $expected)"
    (( failures++ ))
  fi
}

dir='home/me/f o o/bar/quux'
check '~/h/m/f o/ba/q' $dir
check '~/hom/me/f o/bar/quu' $dir -3
# The ellipsis counts towards the length, and is only used if it saves space.
check '~/ho$/me/f o$/bar/qu$' $dir -e '$' -3
check '~/h*/me/f o*/bar/q*' $dir -g
check '~/h*/me/f\ o*/bar/q*' $dir -g -q
check '~/home/me/f.../bar/quux' $dir -s -e '...'
# An ellipsis as long as the length still keeps the first character.
check '~/a*' 'a b' -g

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
