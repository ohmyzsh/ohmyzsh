#!/usr/bin/env zsh

emulate -LR zsh
set -e

test_dir=$(mktemp -d)
trap 'command rm -rf -- "$test_dir"' EXIT
export ZSH_CACHE_DIR="$test_dir"
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
compdef() { :; }
source "${1:-${0:A:h:h}/git.plugin.zsh}"

cd "$test_dir"
git init -q 'src/my project'
git init -q --bare src/remote.git
git init -q src/work
mkdir -p clones/empty
cd clones

check_clone() (
  local expected="$PWD/$1"
  shift
  gccd -q "$@" || return 1
  if [[ "$PWD" != "$expected" ]]; then
    print -u2 -r -- "Expected $expected, got $PWD"
    return 1
  fi
)

check_clone 'my project' '../src/my project'
check_clone remote "$test_dir/src/remote.git/"
check_clone work ../src/work/.git/ -q
check_clone 'my project.git' --bare '../src/my project'
check_clone remote.git --mirror ../src/remote.git
check_clone empty '../src/my project' empty
check_clone 'new copy' ../src/remote.git 'new copy'
