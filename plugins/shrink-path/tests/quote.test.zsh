#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/shrink-path.plugin.zsh}" || exit 1

test_dir=$(mktemp -d) || exit 1
trap 'cd /; command rm -rf -- "$test_dir"' EXIT

typeset -i failures=0 tests=0

check() {
  local description="$1" actual="$2" expected="$3"
  (( tests++ ))

  if [[ $actual == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  got: $actual (expected $expected)"
    (( failures++ ))
  fi
}

HOME="$test_dir"
spaces="$HOME/Documents/two words"
special="$HOME/my docs/"'~a  $HOME (*)'
command mkdir -p "$spaces" "$special"

check 'fish style' "$(shrink_path -f -q "$spaces")" '~/D/two\ words'
check 'fish style without quoting' "$(shrink_path -f "$spaces")" '~/D/two words'
check 'plain name' "$(shrink_path -f -q "$HOME/Documents")" '~/Documents'
check 'several directories' "$(shrink_path -t -l 2 -q "$special")" '~/my\ docs/\~a\ \ \$HOME\ \(\*\)'
check 'no last directory' "$(shrink_path -t -9 -q "$spaces")" '~/Documents/two\ words'

# The point of quoting: the result can be used as a command argument.
eval "cd $(shrink_path -t -l 2 -q "$special")"
check 'evaluates to the same directory' "$PWD" "$special"
eval "cd $(shrink_path -f -g -q "$spaces")"
check 'evaluates to the same directory with --glob' "$PWD" "$spaces"

zstyle ':prompt:shrink_path' quote yes
check 'quote zstyle' "$(shrink_path -f "$spaces")" '~/D/two\ words'

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
