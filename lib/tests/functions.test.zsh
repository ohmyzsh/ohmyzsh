#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/functions.zsh}"

typeset -i failures=0 tests=0

# Report which helper `take` calls instead of downloading or creating anything
for helper in takeurl takezip takegit takedir; do
  functions[$helper]="print -r -- $helper \"\$@\""
done

check_take() {
  local expected="$1 $2" output
  output="$(take "$2")"
  (( tests++ ))

  if [[ "$output" == "$expected" ]]; then
    print -r -- "PASS: $expected"
  else
    print -u2 -r -- "FAIL: $expected (got: $output)"
    (( failures++ ))
  fi
}

check_take takegit 'git@github.com:ohmyzsh/ohmyzsh.git'
check_take takegit 'git@github.com:ohmyzsh/ohmyzsh.git/'
check_take takegit 'user1@example.com:repo.git'
check_take takegit 'org-123@github.com:org/repo.git'
check_take takegit 'first.last@example.com:repo.git'
check_take takegit 'my_user@example.com:~/repo.git'
check_take takegit 'https://github.com/ohmyzsh/ohmyzsh.git'
check_take takegit 'ssh://first.last@example.com:29418/repo.git'
check_take takeurl 'https://example.com/archive.tar.gz'
check_take takezip 'https://example.com/archive.zip'
check_take takedir 'new-dir'
check_take takedir 'parent/new.dir'
check_take takedir 'user-1@example.com'

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
