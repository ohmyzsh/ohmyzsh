# COMPLETION FUNCTION
if (( ! $+commands[atomcode] )); then
  return
fi

# If the completion file doesn't exist yet, we need to autoload it and
# bind it to `atomcode`. Otherwise, compinit will have already done that.
if [[ ! -f "$ZSH_CACHE_DIR/completions/_atomcode" ]]; then
  typeset -g -A _comps
  autoload -Uz _atomcode
  _comps[atomcode]=_atomcode
fi

zmodload -F zsh/files b:zf_mv
() {
  local TMPPREFIX="$ZSH_CACHE_DIR/completions/._atomcode"
  zf_mv -f -- =( atomcode completion zsh < /dev/null 2> /dev/null ) "$ZSH_CACHE_DIR/completions/_atomcode"
} &|
