#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/shrink-path.plugin.zsh}" || exit 1

test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT

typeset -i failures=0 tests=0

# -l 99 keeps every directory name in full, so that only the tilde can differ.
check_path() {
  local description="$1" expected="$2" output
  output=$(shrink_path -t -l 99 "${@:3}" 2>&1)
  (( tests++ ))

  if [[ $output == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  got: $output (expected $expected)"
    (( failures++ ))
  fi
}

HOME="$test_dir/me"
command mkdir -p "$HOME/my docs" "$HOME-backup/work" "$HOME copy" "${HOME}root" "$test_dir/[me] 2/work"

check_path 'home directory' '~' "$HOME"
check_path 'directory inside home' '~/my docs' "$HOME/my docs"
check_path 'sibling sharing the name of home' "$HOME-backup/work" "$HOME-backup/work"
check_path 'sibling with a space' "$HOME copy" "$HOME copy"
check_path 'sibling ending in a user name' "${HOME}root" "${HOME}root"

hash -d backup="$HOME-backup"
check_path 'named directory next to home' '~backup/work' -T "$HOME-backup/work"

HOME="$test_dir/[me]"
check_path 'sibling of a home with special characters' "$HOME 2/work" "$HOME 2/work"
HOME+=' 2'
check_path 'home with special characters' '~/work' "$HOME/work"

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
