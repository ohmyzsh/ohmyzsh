#!/usr/bin/env zsh

# Run with: zsh -df plugins/datadog/tests/datadog.test.zsh
emulate -L zsh

local plugin="${0:A:h:h}/datadog.plugin.zsh"
local test_dir=$(mktemp -d)
typeset -i failures=0 tests=0

# Keep the background completion job away from the user's cache
export ZSH_CACHE_DIR="$test_dir/cache"
mkdir -p "$ZSH_CACHE_DIR/completions"

# Make sure that an override on this machine does not change the results
unset ZSH_DATADOG_AGENT_BINARY
mkdir -p "$test_dir/empty-path"

# check_alias <description> <alias> <expected value, or empty if the alias must not exist>
# Reads the aliases that the plugin defined, from the alias list in $defined.
check_alias() {
  local description=$1 name=$2 expected=$3 actual=${defined[$2]}
  (( tests++ ))
  if [[ "$actual" == "$expected" ]]; then
    print -r -- "PASS: $description: $name"
  else
    print -u2 -r -- "FAIL: $description: $name -> '$actual' (expected '$expected')"
    (( failures++ ))
  fi
}

# load_plugin <ostype> <commands to add, as name=path...>
# Loads the plugin in a subshell and prints the aliases that it defines.
# Only the given commands exist, so that a real sudo or Agent on this machine does not change the results.
load_plugin() {
  local ostype=$1 entry
  shift
  (
    unalias -a
    PATH="$test_dir/empty-path"
    hash -r
    for entry; do commands[${entry%%=*}]=${entry#*=}; done
    OSTYPE=$ostype
    source "$plugin"
    alias -L
  )
}

# parse_aliases: reads `alias -L` lines into the associative array $defined
typeset -A defined
parse_aliases() {
  defined=()
  local line name value
  for line in "${(@f)1}"; do
    line=${line#alias }
    [[ $line == '-- '* ]] && line=${line#-- }
    name=${line%%=*}
    value=${(Q)${line#*=}}
    defined[$name]=$value
  done
}

# check_no_sudo <description>
# Fails if an alias in $defined uses sudo. The user adds sudo with the Oh My Zsh `_` alias.
check_no_sudo() {
  local name
  local -a bad=()
  for name in ${(k)defined}; do
    [[ "${defined[$name]}" == *sudo* ]] && bad+=("$name")
  done
  (( tests++ ))
  if (( ${#bad} == 0 )); then
    print -r -- "PASS: $1: no alias uses sudo"
  else
    print -u2 -r -- "FAIL: $1: these aliases use sudo: ${bad[*]}"
    (( failures++ ))
  fi
}

# Linux: sudo is installed, but the aliases do not use it
parse_aliases "$(load_plugin linux-gnu datadog-agent=/bin/echo sudo=/bin/echo)"
check_alias "linux" ddog "datadog-agent"
check_alias "the dd command is not hidden" dd ""
check_alias "linux" dds "datadog-agent status"
check_alias "no flare alias" ddf ""
check_alias "linux" ddcfg "datadog-agent config"
check_alias "linux" ddc "datadog-agent check"
check_alias "linux has no GUI alias" ddgui ""
check_alias "no restart-service alias" ddrs ""
check_alias "no start-service alias" ddst ""
check_alias "no stop-service alias" ddsp ""
check_no_sudo "linux"

# Linux, with a binary that is not in $PATH
parse_aliases "$(ZSH_DATADOG_AGENT_BINARY=/opt/datadog-agent/bin/agent/agent load_plugin linux-gnu)"
check_alias "linux with override" ddv "/opt/datadog-agent/bin/agent/agent version"

# macOS: sudo is installed, but the aliases do not use it
parse_aliases "$(load_plugin darwin25.0 datadog-agent=/bin/echo sudo=/bin/echo)"
check_alias "macos" dds "datadog-agent status"
check_alias "macos has no flare alias" ddf ""
check_alias "macos" ddc "datadog-agent check"
check_alias "macos" ddgui "datadog-agent launch-gui"
check_no_sudo "macos"

# macOS, with the Agent not in $PATH: the plugin uses the default install location
if [[ -x /opt/datadog-agent/bin/agent/agent ]]; then
  parse_aliases "$(load_plugin darwin25.0 sudo=/bin/echo)"
  check_alias "macos default location" ddv "/opt/datadog-agent/bin/agent/agent version"
else
  print -r -- "SKIP: macos default location (no Agent in /opt/datadog-agent)"
fi

# Linux, without the Agent: the plugin defines no aliases
parse_aliases "$(load_plugin linux-gnu sudo=/bin/echo)"
check_alias "linux without the Agent" ddog ""

rm -rf "$test_dir"

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
