#!/usr/bin/env zsh
# Smoke tests for Oh My Zsh against the first zsh on PATH.
#
# Usage: zsh .github/workflows/zsh_compat/smoke.zsh [check ...]
# Checks: startup, completion, plugins, themes, editor, bench (default: all).
#
# Every check starts a fresh interactive shell with its own HOME and cache, so
# nothing leaks between them. A shell error shows up as a line like
# "file:12: command not found: x" or "zsh: ..."; that is what fails a check.

ZSH=${0:A:h:h:h:h}
fails=()
summary=()

# run_omz <plugins> <theme> <command>: run <command> in an interactive shell
# that loaded Oh My Zsh from this checkout; output goes to $REPLY, status is returned.
run_omz() {
  local home rc
  home=$(mktemp -d) || return 1
  {
    print -r -- "export ZSH=${(q)ZSH} ZSH_CUSTOM=${(q)ZSH}/custom ZSH_CACHE_DIR=${(q)home}/cache"
    print -r -- "ZSH_THEME=${(q)2}"
    print -r -- "plugins=(${1})"
    print -r -- "DISABLE_AUTO_UPDATE=true"
    print -r -- "ZSH_COMPDUMP=${(q)home}/zcompdump"
    print -r -- 'source $ZSH/oh-my-zsh.sh'
  } >"$home/.zshrc"
  mkdir -p "$home/cache"
  REPLY=$(HOME=$home ZDOTDIR=$home zsh -i -c "$3" 2>&1 </dev/null)
  rc=$?
  rm -rf "$home"
  return $rc
}

# has_shell_error: true when $REPLY holds a zsh error line.
has_shell_error() {
  [[ $REPLY == (#s)(*$'\n')#([^[:space:]]##:[0-9]##: |zsh: )* ]]
}

# record <check> <name> <detail>: remember a failure.
record() {
  fails+=("$1: $2")
  print -r -- "FAIL $1 $2"
  print -r -- "${3}" | sed 's/^/    /' | head -n 12
}

check_startup() {
  run_omz git robbyrussell 'exit'
  local rc=$?
  if (( rc != 0 )) || has_shell_error; then
    record startup "git plugin, robbyrussell theme (status $rc)" "$REPLY"
  else
    print -r -- "ok   startup"
  fi
}

check_completion() {
  run_omz git robbyrussell 'print -r -- "compdef=${+functions[compdef]} git=${_comps[git]}"'
  if [[ $REPLY == *"compdef=1 git=_git" ]]; then
    print -r -- "ok   completion"
  else
    record completion "compinit did not register _git" "$REPLY"
  fi
}

check_plugins() {
  local dir name n=0 bad=0
  for dir in $ZSH/plugins/*(/N); do
    name=${dir:t}
    [[ -f $dir/$name.plugin.zsh ]] || continue
    (( n++ ))
    run_omz $name robbyrussell 'exit'
    if (( $? != 0 )) || has_shell_error; then
      (( bad++ ))
      record plugins "$name" "$REPLY"
    fi
  done
  print -r -- "plugins: $n loaded, $bad failed"
}

check_themes() {
  local file name n=0 bad=0
  for file in $ZSH/themes/*.zsh-theme(N); do
    name=${${file:t}%.zsh-theme}
    (( n++ ))
    run_omz '' $name 'print -P -- "$PROMPT$RPROMPT" >/dev/null'
    if (( $? != 0 )) || has_shell_error; then
      (( bad++ ))
      record themes "$name" "$REPLY"
    fi
  done
  print -r -- "themes: $n loaded, $bad failed"
}

# The line editor: type a command into a pseudo-terminal and read the answer.
check_editor() {
  zmodload zsh/zpty 2>/dev/null || { print -r -- "skip editor (no zsh/zpty)"; return }
  local home buf chunk i
  home=$(mktemp -d)
  mkdir -p "$home/cache"
  {
    print -r -- "export ZSH=${(q)ZSH} ZSH_CUSTOM=${(q)ZSH}/custom ZSH_CACHE_DIR=${(q)home}/cache"
    print -r -- "ZSH_THEME=robbyrussell plugins=(git) DISABLE_AUTO_UPDATE=true"
    print -r -- "ZSH_COMPDUMP=${(q)home}/zcompdump"
    print -r -- 'source $ZSH/oh-my-zsh.sh'
  } >"$home/.zshrc"
  zpty omz "HOME=$home ZDOTDIR=$home zsh -i"
  sleep 1
  zpty -w omz 'print -r -- "calc=$((6*7)) tab=${+widgets[expand-or-complete]}"'
  buf=
  for i in {1..50}; do
    if zpty -r -t omz chunk; then buf+=$chunk; else sleep 0.1; fi
    [[ $buf == *"calc=42 tab=1"* ]] && break
  done
  zpty -d omz
  rm -rf "$home"
  if [[ $buf == *"calc=42 tab=1"* ]]; then
    print -r -- "ok   editor"
  else
    record editor "the line editor did not run a typed command" "$buf"
  fi
}

# Startup time with the common plugins, for the job summary only.
check_bench() {
  zmodload zsh/datetime
  local i t0 t1 times=()
  for i in {1..5}; do
    t0=$EPOCHREALTIME
    run_omz 'git z extract' robbyrussell 'exit'
    t1=$EPOCHREALTIME
    times+=($(( (t1 - t0) * 1000 )))
  done
  times=(${(n)times})
  printf 'bench: median startup %.0f ms (min %.0f, max %.0f)\n' $times[3] $times[1] $times[5]
}

checks=("$@")
(( $#checks )) || checks=(startup completion plugins themes editor bench)

print -r -- "$(zsh --version)"
for c in $checks; do
  (( $+functions[check_$c] )) || { print -r -- "unknown check: $c"; exit 2 }
  check_$c
done

if [[ -n $GITHUB_STEP_SUMMARY ]]; then
  {
    print -r -- "### $(zsh --version)"
    if (( $#fails )); then
      print -r -- "${#fails} failure(s):"
      printf -- '- %s\n' "${fails[@]}"
    else
      print -r -- "All checks passed."
    fi
  } >>"$GITHUB_STEP_SUMMARY"
fi

(( $#fails == 0 ))
