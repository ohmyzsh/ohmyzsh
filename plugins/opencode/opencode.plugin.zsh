if (( ! $+commands[opencode] )); then
  return
fi

alias opc='opencode'
alias opcc='opencode --continue'
alias opcr='opencode run'

# If the completion file doesn't exist yet, we need to autoload it and
# bind it to `opencode`. Otherwise, compinit will have already done that.
if [[ ! -f "$ZSH_CACHE_DIR/completions/_opencode" ]]; then
  typeset -g -A _comps
  autoload -Uz _opencode
  _comps[opencode]=_opencode
fi

zmodload -F zsh/files b:zf_mv
() {
  local TMPPREFIX="$ZSH_CACHE_DIR/completions/._opencode"
  () {
    opencode --completions zsh >| "$1" && [[ -s "$1" ]] \
      && zf_mv -f -- "$1" "$ZSH_CACHE_DIR/completions/_opencode"
  } =(:) || return
} &|
