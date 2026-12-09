# Don't load SDKMAN if it is already initialised
(( $+functions[sdk] )) && return

# See https://sdkman.io/install
if [[ -z "$SDKMAN_DIR" ]]; then
  if [[ -f "$HOME/.sdkman/bin/sdkman-init.sh" ]]; then
    export SDKMAN_DIR="$HOME/.sdkman"
  elif (( $+commands[brew] )); then
    # See https://github.com/sdkman/homebrew-tap
    () {
      local sdkman_homebrew="${HOMEBREW_PREFIX:-$(brew --prefix 2>/dev/null)}/opt/sdkman-cli/libexec"
      if [[ -f "$sdkman_homebrew/bin/sdkman-init.sh" ]]; then
        export SDKMAN_DIR="$sdkman_homebrew"
      fi
    }
  fi
fi

if [[ -z "$SDKMAN_DIR" ]] || [[ ! -f "$SDKMAN_DIR/bin/sdkman-init.sh" ]]; then
  return
fi

# sdkman-init.sh also loads SDKMAN's own completion when
# `sdkman_auto_complete=true` is set in $SDKMAN_DIR/etc/config
source "$SDKMAN_DIR/bin/sdkman-init.sh"
