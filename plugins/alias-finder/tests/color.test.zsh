#!/usr/bin/env zsh

emulate -L zsh
setopt extended_glob
zmodload zsh/zpty || exit 1

export TERM=xterm-256color
unset NO_COLOR RIPGREP_CONFIG_PATH GREP_COLOR GREP_COLORS GREP_OPTIONS

# Oh My Zsh sets this alias when the installed grep supports color.
alias grep='grep --color=auto'
source "${1:-${0:A:h:h}/alias-finder.plugin.zsh}" || exit 1
add-zsh-hook -d preexec preexec_alias-finder
zstyle ':omz:plugins:alias-finder' autoload yes
alias g='git' gst='git status'

run_hook() {
  preexec_alias-finder 'g status' '' 'git status'
}

# An aliased command should only suggest the longer expansion, even when
# the output goes to a pipe rather than a terminal.
expected="gst='git status'"
plain=$(run_hook)
if [[ $plain != "$expected" ]]; then
  print -u2 -r -- "Unexpected captured suggestion: ${(qqq)plain}"
  exit 1
fi

zpty alias-finder-color run_hook || exit 1
{
  zpty -r alias-finder-color colored || exit 1
  # Check that color was emitted and that the visible text is unchanged.
  escape=$'\e[''[0-9;]#[mK]'
  visible=${colored//${~escape}/}
  if [[ $colored == "$visible" || ${visible%$'\r\n'} != "$expected" ]]; then
    print -u2 -r -- "Unexpected terminal suggestion: ${(qqq)colored}"
    exit 1
  fi
} always {
  zpty -d alias-finder-color
}

print 'Alias-finder color regression test passed.'
