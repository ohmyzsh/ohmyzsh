#!/usr/bin/env zsh

emulate -LR zsh

root="${0:A:h:h:h}"
source "$root/lib/functions.zsh"

typeset -i failures=0 tests=0

check() {
  local description="$1" expected="$2" actual
  shift 2
  actual="$("$@")"
  (( tests++ ))
  if [[ "$actual" == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  got: ${(qqq)actual} (expected ${(qqq)expected})"
    (( failures++ ))
  fi
}

check 'no options' 'a+b_c/d' omz_urlencode 'a b_c/d'
check 'separate options' 'a%20b%5Fc%2Fd' omz_urlencode -r -m -P 'a b_c/d'
check 'stacked options' 'a%20b%5Fc%2Fd' omz_urlencode -rmP 'a b_c/d'
check 'option letters after the first string' 'grep+-r+-m+-P+x' \
  omz_urlencode -r grep -r -m -P x
check 'option letter after --' '-r+x' omz_urlencode -- -r x
check 'string that is an echo option' '-n' omz_urlencode -- -n
check '-- after the first string' 'a+--+b' omz_urlencode a -- b

# Print the URL instead of opening it
open_command() { print -r -- "$1" }
open() { print -r -- "$3" }
compdef() { : }

source "$root/plugins/web-search/web-search.plugin.zsh"
source "$root/plugins/frontend-search/frontend-search.plugin.zsh"
source "$root/plugins/dash/dash.plugin.zsh"

google='https://www.google.com/search?q='
npm='https://www.npmjs.com/search?q=npm%20-P'
check 'web_search: plain query' "${google}a+b" web_search google a b
check 'web_search: flag in the query' "${google}ssh+-P+port" \
  web_search google ssh -P port
check 'web_search: flag in a quoted query' "${google}grep+-r+x" \
  web_search google 'grep -r x'
check 'web_search: query starting with a flag' "${google}-r+x" \
  web_search google -r x
check 'web_search: query that is only a flag' "${google}-n" web_search google -n
check 'web_search: query with --' "${google}--+x" web_search google -- x
check 'frontend: flag in the query' \
  "Opening $npm ..."$'\n'"$npm" frontend npmjs npm -P
check 'dash: flag in the query' 'dash://grep+-r+x' dash grep -r x

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
