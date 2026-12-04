#!/usr/bin/env zsh

emulate -LR zsh
source "${1:-${0:A:h:h}/copypath.plugin.zsh}"

test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT
builtin cd -q -- "$test_dir" || exit 1

clipcopy() {
  command cat >| "$test_dir/clipboard"
}

filename='one\ntwo %n.txt'
touch -- "$filename" || exit 1
copypath "./$filename" >| "$test_dir/message" || exit 1

command cmp "$test_dir/clipboard" <(printf '%s' "$PWD/$filename") || exit 1
command cmp "$test_dir/message" <(
  printf '%s copied to clipboard.\n' "${(%):-%B}$PWD/$filename${(%):-%b}"
)
