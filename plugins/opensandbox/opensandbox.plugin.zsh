# opensandbox.plugin.zsh
# OpenSandbox CLI (`osb`) — aliases and cached, CLI-generated completion
# (pattern: plugins/uv).

# Return immediately if osb is not found
if (( ! ${+commands[osb]} )); then
  return
fi

# Aliases cover the core sandbox workflow: list -> create -> run.
alias osbl='osb sandbox list'
alias osbnew='osb sandbox create'
alias osbrun='osb command run'

# If the completion file doesn't exist yet, we need to autoload it and
# bind it. Otherwise, compinit will have already done that.
# (The cache file is named after the CLI's own completion function,
# `_osb_completion`.)
if [[ ! -f "$ZSH_CACHE_DIR/completions/_osb_completion" ]]; then
  typeset -g -A _comps
  autoload -Uz _osb_completion
  _comps[osb]=_osb_completion
fi

# Overwrite the file each shell start: completions may change with
# `osb` releases (uv-style, atomic move via zf_mv). The file's
# `#compdef osb` header is what compinit binds.
zmodload -F zsh/files b:zf_mv
() {
  local TMPPREFIX="$ZSH_CACHE_DIR/completions/._osb_completion"
  zf_mv -f -- =( _OSB_COMPLETE=zsh_source osb 2> /dev/null ) "$ZSH_CACHE_DIR/completions/_osb_completion"
} &|
