#!/usr/bin/env zsh

emulate -LR zsh

plugin="${1:-${0:A:h:h}/perms.plugin.zsh}"

test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT

typeset -i failures=0

# Runs a plugin function and checks its exit status and stderr.
# resetperms asks for confirmation and refuses to run in a noninteractive shell.
check_result() {
  local description="$1" expected_status="$2" expected_stderr="$3"
  shift 3

  print y | zsh -fic 'source "$1"; shift; "$@"' zsh "$plugin" "$@" >/dev/null 2>"$test_dir/stderr"
  local actual_status=$pipestatus[2] actual_stderr="$(<"$test_dir/stderr")"

  if [[ $actual_status == $expected_status && "$actual_stderr" == ${~expected_stderr} ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  status: $actual_status (expected $expected_status)"
    print -u2 -r -- "  stderr: $actual_stderr"
    (( failures++ ))
  fi
}

check_modes() {
  local -a wrong
  wrong=("$tree"/**/*(N/^f755) "$tree"/**/*(N.^f644))
  if (( $#wrong == 0 )); then
    print -r -- "PASS: $1"
  else
    print -u2 -rl -- "FAIL: $1" "  $^wrong"
    (( failures++ ))
  fi
}

tree="$test_dir/some tree"
reset_tree() {
  command mkdir -p "$tree/sub dir"
  print > "$tree/sub dir/a file"
  command chmod 700 "$tree" "$tree/sub dir"
  command chmod 600 "$tree/sub dir/a file"
}

reset_tree
check_result 'set755 fixes directories' 0 '' set755 "$tree"
check_result 'set644 fixes files' 0 '' set644 "$tree"
check_modes 'set755 and set644 leave the expected modes'
check_result 'set755 with nothing to change' 0 '' set755 "$tree"
check_result 'set644 with nothing to change' 0 '' set644 "$tree"

reset_tree
check_result 'resetperms fixes the tree' 0 '' resetperms "$tree"
check_modes 'resetperms leaves the expected modes'
reset_tree
check_result 'resetperms --slow fixes the tree' 0 '' resetperms --slow "$tree"
check_modes 'resetperms --slow leaves the expected modes'
check_result 'resetperms with nothing to change' 0 '' resetperms "$tree"
check_result 'resetperms reports a missing target' 1 '*No such file*' resetperms "$test_dir/missing"
check_result 'resetperms --slow reports a missing target' 1 '*No such file*' resetperms --slow "$test_dir/missing"

reset_tree
command mkdir "$test_dir/bin"
print -l '#!/bin/sh' 'echo "chmod failed" >&2' 'exit 1' > "$test_dir/bin/chmod"
command chmod +x "$test_dir/bin/chmod"
path=("$test_dir/bin" $path)
check_result 'resetperms reports a chmod failure' 1 '*chmod failed*' resetperms "$tree"
check_result 'resetperms --slow reports a chmod failure' 1 '*chmod failed*' resetperms --slow "$tree"

exit $(( failures > 0 ))
