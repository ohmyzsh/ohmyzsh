# Plugin for envmgr: https://github.com/andradev-io/environment-manager
# The prompt shows names only, never values, URLs or keys.

# Default envmgr home; ENVMGR_HOME wins when the prompt is drawn.
case "$OSTYPE" in
  darwin*) __envmgr_prompt_home="$HOME/Library/Application Support/envmgr" ;;
  msys*|cygwin*) __envmgr_prompt_home="${APPDATA-}/envmgr" ;;
  *) __envmgr_prompt_home="${XDG_CONFIG_HOME:-$HOME/.config}/envmgr" ;;
esac

# Sets REPLY to the prompt segment, using builtins only.
function _envmgr_prompt_text() {
  local bang=''
  [[ -o promptbang ]] && bang=1
  emulate -L zsh

  local profile="${ENVMGR_PROFILE-}" server="${ENVMGR_CONFIG_SERVER-}" access="" rest=""
  if [[ -z "$server" && -n "${ENVMGR_CONFIG_URL-}" ]]; then
    server=env-url
  elif [[ -z "$server" ]]; then
    local file="${ENVMGR_HOME:-$__envmgr_prompt_home}/config-server.current"
    if [[ -f "$file" ]]; then
      { IFS=$' \t\r\n' read -r server access rest < "$file" } 2>/dev/null
    fi
  fi

  # Keep only characters that mean nothing to a prompt. They are listed one by
  # one because a range such as A-Z depends on the locale.
  profile="${profile//[!ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]/}"
  server="${server//[!ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]/}"

  local text="${profile:+envmgr:$profile}"
  if [[ -n "$server" ]]; then
    text+="${text:+ }"
    if [[ "$access" == write ]]; then
      text+="%F{red}cfg:$server!%f"
    else
      text+="cfg:$server"
    fi
  fi
  # A "!" is doubled where the shell gives it a meaning (PROMPT_BANG).
  [[ -n "$bang" ]] && text="${text//'!'/!!}"

  REPLY=""
  [[ -n "$text" ]] && REPLY="${ZSH_THEME_ENVMGR_PROMPT_PREFIX-}${text}${ZSH_THEME_ENVMGR_PROMPT_SUFFIX-}"
}

# For themes. Defined even without envmgr, so that a theme using it still works.
function envmgr_prompt_info() {
  local ret=$? REPLY
  _envmgr_prompt_text
  print -rn -- "$REPLY"
  return $ret
}

if (( ! $+commands[envmgr] )); then
  return
fi

# Completion. The script is generated right away the first time, and in the
# background when the envmgr binary is newer than the cached file.
function _envmgr_generate_completion() {
  zmodload -F zsh/files b:zf_mv b:zf_rm
  local file="$ZSH_CACHE_DIR/completions/_envmgr"
  local tmp="$ZSH_CACHE_DIR/completions/._envmgr.$$"
  {
    command envmgr completion zsh >| "$tmp" </dev/null &&
      [[ "$(<$tmp)" == '#compdef'* ]] &&
      zf_mv -f -- "$tmp" "$file"
    zf_rm -f -- "$tmp"
  } 2>/dev/null
}

if [[ ! -s "$ZSH_CACHE_DIR/completions/_envmgr" ]]; then
  _envmgr_generate_completion
elif [[ "$commands[envmgr]" -nt "$ZSH_CACHE_DIR/completions/_envmgr" ]]; then
  _envmgr_generate_completion &|
fi

# compinit has already run, so a file created just now has to be bound here.
if [[ -s "$ZSH_CACHE_DIR/completions/_envmgr" ]]; then
  typeset -g -A _comps
  autoload -Uz _envmgr
  _comps[envmgr]=_envmgr
fi

# Show the segment on the right, without touching the theme.
if zstyle -t ':omz:plugins:envmgr' rprompt; then
  function __envmgr_prompt() {
    local ret=$? REPLY
    if [[ -z "${__envmgr_prompt_last-}" ]]; then
      # First prompt: go after everything the rest of .zshrc added, and let the
      # envmgr hook set the profile first if it was added later than this.
      typeset -g __envmgr_prompt_last=1
      add-zsh-hook -d precmd __envmgr_prompt
      add-zsh-hook precmd __envmgr_prompt
      (( $+functions[__envmgr_hook] )) && __envmgr_hook
    fi
    _envmgr_prompt_text
    # The segment sits between two markers that print nothing, so the previous
    # one is found and replaced wherever it is.
    local mark='%{%}%{%}'
    local base="${(S)${RPROMPT-}//"$mark"*"$mark"/}"
    [[ -n "$REPLY" ]] && base+="$mark${base:+ }$REPLY$mark"
    typeset -g RPROMPT="$base"
    return $ret
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd __envmgr_prompt
fi

# Follow the profile selected with `envmgr select` or the tray. The code is only
# evaluated: nothing is written to your files.
if zstyle -t ':omz:plugins:envmgr' hook; then
  () {
    local code
    code="$(command envmgr hook zsh 2>/dev/null)" &&
      [[ "$code" == '# envmgr hook (zsh)'* ]] &&
      eval "$code"
  }
fi

if zstyle -t ':omz:plugins:envmgr' aliases; then
  alias em=envmgr

  # A program cannot change the shell that runs it, so its output is evaluated;
  # anything that is not shell code (--help) is only printed.
  function _envmgr_eval() {
    local code
    code="$(command envmgr "$@" --shell zsh)" || return
    if [[ "$code" == (export|unset)' '* ]]; then
      eval "$code"
    elif [[ -n "$code" ]]; then
      print -r -- "$code"
    fi
  }
  function emu() { _envmgr_eval use "$@" }
  function emd() { _envmgr_eval deactivate "$@" }
fi
