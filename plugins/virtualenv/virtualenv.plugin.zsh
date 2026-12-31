zmodload -F zsh/stat b:zstat 2>/dev/null

# Identifies the current virtual environment, to know when the cached
# version is outdated. Sets REPLY.
function _virtualenv_cache_key() {
  local python_exe=${commands[python]:-$commands[python3]} inode mtime
  zstat -A inode +inode -- "$VIRTUAL_ENV/pyvenv.cfg" 2>/dev/null
  zstat -A mtime +mtime -- "$VIRTUAL_ENV/pyvenv.cfg" 2>/dev/null
  REPLY="$VIRTUAL_ENV:$python_exe:$inode:$mtime"
}

function _virtualenv_update_python_version() {
  local python_exe=${commands[python]:-$commands[python3]}

  if [[ -z $VIRTUAL_ENV \
    || $ZSH_THEME_VIRTUALENV_SHOW_VERSION != true \
    || $python_exe != "$VIRTUAL_ENV"/* ]]; then
    _virtualenv_cache_key_value=
    _virtualenv_python_version=
    return
  fi

  # Only run python again if the virtual environment changed (activated,
  # switched, recreated), unless asked to check at every prompt
  _virtualenv_cache_key
  if [[ $ZSH_THEME_VIRTUALENV_CHECK_EVERY_PROMPT != true \
    && $REPLY == "$_virtualenv_cache_key_value" ]]; then
    return
  fi

  _virtualenv_cache_key_value=$REPLY
  # The "t" suffix marks free-threaded builds (GIL disabled)
  local python_code='import sys
v = sys.version_info
gil = getattr(sys, "_is_gil_enabled", lambda: True)()
print("%d.%d.%d%s" % (v[0], v[1], v[2], "" if gil else "t"))'
  _virtualenv_python_version=$("$python_exe" -c "$python_code" 2>/dev/null)
}

# Sets REPLY to the prompt info, to avoid a subshell when called from a hook
function _virtualenv_prompt_info() {
  REPLY=
  [[ -n ${VIRTUAL_ENV} ]] || return

  local name=${VIRTUAL_ENV_PROMPT:-${VIRTUAL_ENV:t}}
  # Some venv versions set VIRTUAL_ENV_PROMPT to "(name) "
  name=${name%"${name##*[^[:space:]]}"}
  [[ $name == \(*\) ]] && name=${${name#\(}%\)}

  local details python_exe=${commands[python]:-$commands[python3]}
  if [[ $ZSH_THEME_VIRTUALENV_SHOW_ERRORS == true && -z $python_exe ]]; then
    details=": python not found"
  elif [[ $ZSH_THEME_VIRTUALENV_SHOW_ERRORS == true \
    && $python_exe != "$VIRTUAL_ENV"/* ]]; then
    details=": python not from virtualenv"
  elif [[ $ZSH_THEME_VIRTUALENV_SHOW_VERSION == true ]]; then
    _virtualenv_cache_key
    [[ $REPLY == "$_virtualenv_cache_key_value" ]] \
      || _virtualenv_update_python_version
    [[ -z $_virtualenv_python_version ]] \
      || details=" $_virtualenv_python_version"
  fi

  local icon=${ZSH_THEME_VIRTUALENV_ICON:+$ZSH_THEME_VIRTUALENV_ICON }
  REPLY="${ZSH_THEME_VIRTUALENV_PREFIX=[}${icon}${name:gs/%/%%}${details}"
  REPLY+="${ZSH_THEME_VIRTUALENV_SUFFIX=]}"
}

function virtualenv_prompt_info(){
  _virtualenv_prompt_info && echo "$REPLY"
}

function _virtualenv_precmd() {
  _virtualenv_update_python_version

  # Remove the prefix added at the previous prompt, if the theme didn't
  # reset PROMPT
  if [[ -n $_virtualenv_prompt_prefix \
    && $PROMPT == "$_virtualenv_prompt_prefix"* ]]; then
    PROMPT=${PROMPT#"$_virtualenv_prompt_prefix"}
  fi
  _virtualenv_prompt_prefix=

  [[ $ZSH_THEME_VIRTUALENV_AUTO_PROMPT == true ]] || return
  _virtualenv_prompt_info || return
  _virtualenv_prompt_prefix="$REPLY "
  PROMPT="$_virtualenv_prompt_prefix$PROMPT"
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _virtualenv_precmd

# disables prompt mangling in virtual_env/bin/activate
export VIRTUAL_ENV_DISABLE_PROMPT=1
