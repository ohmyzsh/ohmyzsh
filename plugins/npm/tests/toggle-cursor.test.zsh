#!/usr/bin/env zsh

# Press the real key binding in an isolated interactive shell. ZLE moves CURSOR
# when BUFFER gets shorter, so calling the function with plain variables is not enough.
emulate -LR zsh
zmodload zsh/zpty
zmodload zsh/zselect

plugin_file="${1:-${0:A:h:h}/npm.plugin.zsh}"
test_dir=$(mktemp -d) || exit 1
trap 'zpty -d npm-test 2>/dev/null; command rm -rf -- "$test_dir"' EXIT

typeset -i failures=0 tests=0

wait_for() {
  local output received
  local -i deadline=$(( SECONDS + 5 ))
  while (( SECONDS < deadline )); do
    if zpty -r npm-test output; then
      received+=$output
      [[ $received == *$1* ]] && return 0
    else
      zselect -t 1
    fi
  done
  print -u2 -r -- "Timed out waiting for $1: $received"
  exit 1
}

# In the command lines, | marks the cursor.
check_toggle() {
  local description="$1" before="$2" expected="$3" times="${4:-1}" keys actual
  keys="${before/\|}"
  repeat ${#before#*\|} keys+=$'\C-b'
  repeat $times keys+=$'\eOQ\eOQ'
  zpty -w -n npm-test "$keys"$'\C-x'
  wait_for CAPTURED
  actual=$(<"$test_dir/result")
  (( tests++ ))

  if [[ $actual == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  got: $actual (expected $expected)"
    (( failures++ ))
  fi
}

cat > "$test_dir/setup.zsh" <<SETUP
bindkey -e
compdef() { : }
ZSH_CACHE_DIR=${(q)test_dir}
source ${(q)plugin_file:A}
capture() {
  print -r -- "\$LBUFFER|\$RBUFFER" >| ${(q)test_dir}/result
  print -r -- \$'\nCAPTURED'
  BUFFER=
  zle .accept-line
}
zle -N capture
bindkey '^X' capture
PS1='READY> '
SETUP
zpty -b npm-test zsh -dfi
zpty -w npm-test "source ${(q)test_dir}/setup.zsh"
wait_for 'READY> '

check_toggle 'uninstall, cursor at the end' 'npm uninstall lodash|' 'npm install lodash|'
check_toggle 'uninstall, cursor in the package name' 'npm uninstall lo|dash' 'npm install lo|dash'
check_toggle 'uninstall, cursor after the command' 'npm uninstall| lodash' 'npm install| lodash'
check_toggle 'uninstall, cursor at the start' '|npm uninstall lodash' '|npm install lodash'
check_toggle 'uninstall, toggled twice' 'npm uninstall lo|dash' 'npm uninstall lo|dash' 2
check_toggle 'install, toggled twice' 'npm install lodash|' 'npm install lodash|' 2
check_toggle 'install' 'npm install lo|dash' 'npm uninstall lo|dash'
check_toggle 'un' 'npm un lo|dash' 'npm install lo|dash'
check_toggle 'i' 'npm i lo|dash' 'npm uninstall lo|dash'

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
