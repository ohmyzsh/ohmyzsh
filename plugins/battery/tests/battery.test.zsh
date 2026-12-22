#!/usr/bin/env zsh

# Run with: zsh -df plugins/battery/tests/battery.test.zsh
emulate -L zsh

source "${0:A:h:h}/battery.plugin.zsh"

# Stub the platform readings; exercise the real gauge with recognizable colors.
function battery_pct() { print -r -- "$fixture_pct" }
function battery_is_charging() { [[ $fixture_charging == yes ]] }

BATTERY_GAUGE_SLOTS=4
BATTERY_GAUGE_PREFIX='['
BATTERY_GAUGE_SUFFIX=']'
BATTERY_GAUGE_FILLED_SYMBOL='+'
BATTERY_GAUGE_EMPTY_SYMBOL='-'
BATTERY_COLOR_GREEN=G
BATTERY_COLOR_YELLOW=Y
BATTERY_COLOR_RED=R
BATTERY_COLOR_RESET=Z
BATTERY_CHARGING_COLOR=C
BATTERY_CHARGING_SYMBOL='!'
unset BATTERY_GREEN_THRESHOLD BATTERY_YELLOW_THRESHOLD BATTERY_UNKNOWN_SYMBOL

typeset -i tests=0 failures=0

check_gauge() {
  local description=$1 fixture_pct=$2 fixture_charging=$3 expected=$4
  local output=$(battery_level_gauge)
  (( tests++ ))

  if [[ $output == "$expected" ]]; then
    print -r -- "PASS: $description -> $output"
  else
    print -u2 -r -- "FAIL: $description -> $output (expected $expected)"
    (( failures++ ))
  fi
}

check_gauge 'unavailable reading' '' no 'C Z[....Z]Z'
check_gauge 'zero percent' 0 no 'C Z[R----Z]Z'
check_gauge 'half full' 50 no 'C Z[Y++--Z]Z'
check_gauge 'full and charging' 100 yes 'C!Z[G++++Z]Z'

BATTERY_UNKNOWN_SYMBOL='?'
check_gauge 'unavailable reading with customized symbol' '' no 'C Z[????Z]Z'

print -r -- "$tests tests, $failures failures"
(( failures == 0 ))
