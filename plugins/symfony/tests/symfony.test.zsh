#!/usr/bin/env zsh

# Run with: zsh -df plugins/symfony/tests/symfony.test.zsh
emulate -LR zsh

plugin_dir=${0:A:h:h}
test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT
typeset -i tests=0 failures=0 fixture_status=0
typeset completion_state=cmds fixture_output output

autoload -Uz compinit
compinit -D -u

# Record the interpreter's arguments even when invoked in a subshell.
php() {
  print -rl -- "$@" >| "$test_dir/call"
  print -r -- "$SHELL_VERBOSITY" >| "$test_dir/verbosity"
  print -r -- "$fixture_output"
  return $fixture_status
}

check() {
  local description=$1
  shift
  (( tests++ ))
  if "$@"; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    (( failures++ ))
  fi
}

alias_names=(sf sfcl sfsr sfcw sfroute sfcontainer sfgb sfgc sfgcom sfge sfsu sfdc sfdev sfprod)

source "$plugin_dir/symfony.plugin.zsh"
check 'plugin loading does not execute PHP' test ! -e "$test_dir/call"
check 'completion is registered for console' test "${_comps[console]}" = _symfony
check 'completion is registered for app/console' test "${_comps[app/console]}" = _symfony
check 'completion is registered for bin/console' test "${_comps[bin/console]}" = _symfony
for name in $alias_names; do
  check "completion is registered for $name" test "${_comps[$name]}" = _symfony
done

# Aliases keep their original commands and pass arguments through.
mkdir -p "$test_dir/project with spaces/bin"
builtin cd "$test_dir/project with spaces"
touch bin/console
for entry in \
  'sf:' \
  'sfcl:cache:clear' \
  'sfsr:server:run -vvv' \
  'sfcw:cache:warmup' \
  'sfroute:debug:router' \
  'sfcontainer:debug:container' \
  'sfgb:generate:bundle' \
  'sfgc:generate:controller' \
  'sfgcom:generate:command' \
  'sfge:doctrine:generate:entity' \
  'sfsu:doctrine:schema:update' \
  'sfdc:doctrine:database:create' \
  'sfdev:--env=dev' \
  'sfprod:--env=prod'; do
  name=${entry%%:*}
  expected_command=${entry#*:}
  command rm -f -- "$test_dir/call"
  eval "$name 'argument with spaces'" > /dev/null
  expected_call=bin/console
  for arg in ${=expected_command}; do
    expected_call+=$'\n'"$arg"
  done
  expected_call+=$'\nargument with spaces'
  check "$name preserves its command and arguments" \
    test "$(command cat -- "$test_dir/call")" = "$expected_call"
done

# Exercise completion dispatch without requiring an interactive ZLE session.
_arguments() { state=$completion_state; return 1; }
compadd() { [[ $1 == -- ]] && shift; print -rl -- "$@"; }
_files() { print -r -- file-completion; }

fixture_output='cache:clear    Clear the application cache
migrate        Run migrations
project:custom Run a custom command'
output=$(_symfony)
check 'command names come from the console' \
  test "$output" = $'cache:clear\nmigrate\nproject:custom'
check 'completion uses list --raw --no-ansi' \
  test "$(command cat -- "$test_dir/call")" = $'bin/console\nlist\n--raw\n--no-ansi'
check 'list runs with SHELL_VERBOSITY=0' \
  test "$(command cat -- "$test_dir/verbosity")" = 0

completion_state=args
for fixture_status in 0 1; do
  command rm -f -- "$test_dir/call"
  output=$(_symfony)
  check "command arguments use file completion (PHP status $fixture_status)" \
    test "$output" = file-completion
  check "argument completion never boots the console (PHP status $fixture_status)" \
    test ! -e "$test_dir/call"
done
completion_state=cmds

fixture_status=1
fixture_output='Unsupported option: --raw'
output=$(_symfony)
check 'a failing console falls back to the static command list' \
  test "$output" = $'cache:clear\ncache:warmup\nserver:run\ndebug:router\ndebug:container\ngenerate:bundle\ngenerate:controller\ngenerate:command\ndoctrine:generate:entity\ndoctrine:schema:update\ndoctrine:database:create'

fixture_status=0
fixture_output=''
output=$(_symfony)
check 'an empty command list falls back to the static command list' \
  test "$output" = $'cache:clear\ncache:warmup\nserver:run\ndebug:router\ndebug:container\ngenerate:bundle\ngenerate:controller\ngenerate:command\ndoctrine:generate:entity\ndoctrine:schema:update\ndoctrine:database:create'

mkdir app
touch app/console
fixture_output='cache:clear Clear the cache'
output=$(_symfony)
check 'bin/console is preferred over app/console' \
  test "$(command sed -n '1p' -- "$test_dir/call")" = bin/console

command rm -f -- "$test_dir/call"
builtin cd "$test_dir"
output=$(_symfony)
check 'completion outside a project does not execute PHP' \
  test ! -e "$test_dir/call"
check 'completion outside a project falls back to the static command list' \
  test "$output" = $'cache:clear\ncache:warmup\nserver:run\ndebug:router\ndebug:container\ngenerate:bundle\ngenerate:controller\ngenerate:command\ndoctrine:generate:entity\ndoctrine:schema:update\ndoctrine:database:create'

# The compatibility loaders print a notice and provide the same plugin.
for legacy in symfony2 symfony6; do
  output=$(zsh -df -c '
    autoload -Uz compinit
    compinit -D -u
    source "$1" 2> "$2"
    for name in sf sfcl sfsr sfcw sfroute sfcontainer sfgb sfgc sfgcom sfge sfsu sfdc sfdev sfprod; do
      [[ -n ${aliases[$name]} ]] || exit 1
    done
    [[ ${_comps[console]} == _symfony ]] || exit 1
    [[ ${_comps[sf]} == _symfony ]] || exit 1
    autoload +X _symfony || exit 1
    [[ ${functions_source[_symfony]} == */symfony/_symfony ]] || exit 1
    print -r -- loaded
  ' zsh "$plugin_dir/../$legacy/$legacy.plugin.zsh" "$test_dir/warning-$legacy")
  result=$?
  check "$legacy loads the unified plugin" test "$result:$output" = '0:loaded'
  check "$legacy prints a deprecation notice" test -s "$test_dir/warning-$legacy"
done

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))