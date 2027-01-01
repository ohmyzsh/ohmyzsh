#!/usr/bin/env zsh

emulate -LR zsh

plugin=${1:-${0:A:h:h}/git-prompt.plugin.zsh}
plugin=${plugin:A}
(( $+commands[git] && $+commands[python3] )) || { print -u2 'Git and Python 3 are required for this test'; exit 1; }
test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT

# Ignore the configuration and repository of the caller.
unset -m 'GIT_*' XDG_CONFIG_HOME
export HOME="$test_dir" GIT_CONFIG_NOSYSTEM=1
source "$plugin"

typeset -i failures=0 tests=0

# Expected values: staged, conflicts, changed, deleted, untracked, clean
check() {
  local description=$1 expected=$2
  update_current_git_vars
  local actual="$GIT_STAGED $GIT_CONFLICTS $GIT_CHANGED $GIT_DELETED $GIT_UNTRACKED $GIT_CLEAN"
  (( tests++ ))

  if [[ "$actual" == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  counts: $actual (expected $expected)"
    (( failures++ ))
  fi
}

to_symlink() { command rm -f "$1" && command ln -s target "$1"; }
to_file() { command rm -f "$1" && print -r -- "$1" > "$1"; }
restore() { git reset -q --hard && git clean -qfd; }

git init -q "$test_dir/repo" && cd "$test_dir/repo" || exit 1
git config user.name test
git config user.email test@example.com
for name in a b c; do to_file $name; done
git add . && git commit -qm initial || exit 1

check 'clean repository' '0 0 0 0 0 1'

print changed > a
check 'modified file' '0 0 1 0 0 0'
restore

to_symlink a
check 'file replaced by a symlink' '0 0 1 0 0 0'
git add a
check 'staged type change' '1 0 0 0 0 0'
to_file a
check 'staged type change, changed back in the working tree' '1 0 1 0 0 0'
restore

to_symlink a; print changed > b; command rm c; print new > d
check 'type change next to modified, deleted and untracked files' '0 0 2 1 1 0'
restore

git checkout -q -b side && print side > a && git commit -qam side
git checkout -q - && print main > a && git commit -qam main
git merge -q side >/dev/null 2>&1
check 'merge conflict' '0 1 0 0 0 0'
to_symlink b
check 'type change during a merge conflict' '0 1 1 0 0 0'

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
