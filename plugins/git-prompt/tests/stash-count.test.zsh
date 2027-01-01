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

check() {
  local description="$backend: $1" expected=$2
  update_current_git_vars
  (( tests++ ))

  if [[ "$GIT_STASHED" == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  stashes: ${(qqq)GIT_STASHED} (expected $expected)"
    (( failures++ ))
  fi
}

for backend in files reftable; do
  repo="$test_dir/$backend"
  if ! git init -q --ref-format=$backend "$repo" 2>/dev/null; then
    if [[ $backend == reftable ]]; then
      print -r -- 'SKIP: reftable needs Git 2.45 or newer'
      continue
    fi
    git init -q "$repo" || exit 1
  fi
  cd "$repo"
  git config user.name test
  git config user.email test@example.com
  mkdir dir && print initial > dir/file
  git add . && git commit -qm initial || exit 1

  check 'no stashes' 0
  for change in one two three; do
    print $change > dir/file && git stash -q
  done
  check 'three stashes' 3
  cd dir
  check 'sub-directory' 3
  git worktree add "$repo-linked" >/dev/null 2>&1 && cd "$repo-linked" || exit 1
  check 'linked worktree' 3

  cd "$repo"
  git stash drop -q 'stash@{1}'
  check 'stash dropped from the middle' 2
  git reflog expire --expire=all refs/stash
  check 'stash ref with an empty reflog' 0
done

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
