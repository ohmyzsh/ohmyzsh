# Set up the paths needed by Oh My Zsh and standalone plugin managers.
[[ -n "${ZSH:-}" ]] || export ZSH="${${(%):-%x}:a:h}"
[[ -n "${ZSH_CUSTOM:-}" ]] || ZSH_CUSTOM="$ZSH/custom"
[[ -n "${ZSH_CACHE_DIR:-}" ]] || ZSH_CACHE_DIR="$ZSH/cache"

# Fall back to a cache under HOME when the requested directory is unwritable.
if [[ ! -w "$ZSH_CACHE_DIR" ]]; then
  ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"
fi
[[ -d "$ZSH_CACHE_DIR/completions" ]] || mkdir -p "$ZSH_CACHE_DIR/completions"

# Prepend in reverse lookup order and skip paths already present.
() {
  local dir
  for dir in "$ZSH_CACHE_DIR/completions" "$ZSH_CUSTOM"/{completions,functions} "$ZSH"/{completions,functions}; do
    (( ${fpath[(Ie)$dir]} )) || fpath=("$dir" "${fpath[@]}")
  done
}
