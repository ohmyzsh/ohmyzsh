#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/git.zsh}" || exit 1

test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT
# Ignore the configuration and repository of the caller.
unset -m 'GIT_*' XDG_CONFIG_HOME
export HOME="$test_dir" GIT_CONFIG_NOSYSTEM=1

ZSH_THEME_GIT_PROMPT_REMOTE_EXISTS=exists
ZSH_THEME_GIT_PROMPT_REMOTE_MISSING=missing

typeset -i failures=0 tests=0
check() {
  local description=$1 expected=$2 output
  # Errors from git must not reach the prompt.
  output=$(git_prompt_remote 2>&1)
  (( tests++ ))
  if [[ $output == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description: $output (expected $expected)"
    (( failures++ ))
  fi
}

# Check out a branch in a repository where only one other ref exists.
check_ref() {
  command git symbolic-ref HEAD "refs/heads/$2"
  command git update-ref "$3" $commit
  check "$1" "$4"
  command git update-ref -d "$3"
}

cd "$test_dir"
check 'outside a repository' missing

command git init -q repo && cd repo || exit 1
check 'no commits and no remote' missing

command git -c user.name=test -c user.email=test@example.com commit -q --allow-empty -m test
commit=$(command git rev-parse HEAD) || exit 1

check_ref 'branch on origin' main refs/remotes/origin/main exists
check_ref 'branch with slashes and a dot on origin' feature/a/v1.0 refs/remotes/origin/feature/a/v1.0 exists
check_ref 'branch on another remote only' main refs/remotes/upstream/main missing
check_ref 'local branch named origin/main' main refs/heads/origin/main missing
check_ref 'tag named origin/main' main refs/tags/origin/main missing
check_ref 'branch origin/main on another remote' main refs/remotes/upstream/origin/main missing

command git update-ref refs/remotes/origin/main $commit
command git checkout -q --detach $commit
check 'detached HEAD' missing

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
