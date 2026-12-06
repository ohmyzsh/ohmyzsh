# Control whether to force a redraw on each mode change.
#
# Resetting the prompt on every mode change can cause lag when switching modes.
# This is especially true if the prompt does things like checking git status.
#
# Set to "true" to force the prompt to reset on each mode change.
# Unset or set to any other value to do the opposite.
#
# The default is not to reset, unless we're showing the mode in RPS1.
typeset -g VI_MODE_RESET_PROMPT_ON_MODE_CHANGE
# Control whether to change the cursor style on mode change.
#
# Set to "true" to change the cursor on each mode change.
# Unset or set to any other value to do the opposite.
typeset -g VI_MODE_SET_CURSOR

# Control how the cursor appears in the various vim modes. This only applies
# if $VI_MODE_SET_CURSOR=true.
#
# See https://vt100.net/docs/vt510-rm/DECSCUSR for cursor styles
typeset -g VI_MODE_CURSOR_NORMAL=${VI_MODE_CURSOR_NORMAL:=2}
typeset -g VI_MODE_CURSOR_VISUAL=${VI_MODE_CURSOR_VISUAL:=6}
typeset -g VI_MODE_CURSOR_INSERT=${VI_MODE_CURSOR_INSERT:=6}
typeset -g VI_MODE_CURSOR_OPPEND=${VI_MODE_CURSOR_OPPEND:=0}

typeset -g VI_KEYMAP=${VI_KEYMAP:=main}
typeset -gi _OMZ_VI_VISUAL_REGION=0

function _vi-mode-set-cursor-shape-for-keymap() {
  [[ "$VI_MODE_SET_CURSOR" = true ]] || return 0

  # https://vt100.net/docs/vt510-rm/DECSCUSR
  local _shape=0
  case "${1:-${VI_KEYMAP:-main}}" in
    main)    _shape=$VI_MODE_CURSOR_INSERT ;; # vi insert: line
    viins)   _shape=$VI_MODE_CURSOR_INSERT ;; # vi insert: line
    isearch) _shape=$VI_MODE_CURSOR_INSERT ;; # inc search: line
    command) _shape=$VI_MODE_CURSOR_INSERT ;; # read a command name
    vicmd)   _shape=$VI_MODE_CURSOR_NORMAL ;; # vi cmd: block
    visual)  _shape=$VI_MODE_CURSOR_VISUAL ;; # vi visual mode: block
    viopp)   _shape=$VI_MODE_CURSOR_OPPEND ;; # vi operation pending: blinking block
    *)       _shape=0 ;;
  esac
  printf $'\e[%d q' "${_shape}"
}

autoload -Uz is-at-least
if is-at-least 5.3; then
  # Visual mode doesn't change $KEYMAP, it only activates the region, so
  # zle-keymap-select never runs when it starts or ends
  function _vi-mode-zle-line-pre-redraw() {
    local keymap=$KEYMAP
    local -i visual_region=0
    if [[ "$KEYMAP" = vicmd ]] && (( REGION_ACTIVE )); then
      keymap=visual
      visual_region=$REGION_ACTIVE
    fi
    if [[ "$VI_KEYMAP" = "$keymap" ]] && (( _OMZ_VI_VISUAL_REGION == visual_region )); then
      return 0
    fi

    _OMZ_VI_VISUAL_REGION=$visual_region
    if [[ "$VI_KEYMAP" != "$keymap" ]]; then
      typeset -g VI_KEYMAP=$keymap
      _vi-mode-set-cursor-shape-for-keymap "$VI_KEYMAP"
    fi
    if _vi-mode-should-reset-prompt; then
      zle reset-prompt
    fi
  }
  autoload -Uz add-zle-hook-widget
  add-zle-hook-widget zle-line-pre-redraw _vi-mode-zle-line-pre-redraw
else
  # zle-line-pre-redraw needs zsh 5.3
  function _visual-mode {
    typeset -g VI_KEYMAP=visual
    _vi-mode-set-cursor-shape-for-keymap "$VI_KEYMAP"
    zle .visual-mode
  }
  zle -N visual-mode _visual-mode
fi

function _vi-mode-should-reset-prompt() {
  # If $VI_MODE_RESET_PROMPT_ON_MODE_CHANGE is unset (default), dynamically
  # check whether we're using the prompt to display vi-mode info
  if [[ -z "${VI_MODE_RESET_PROMPT_ON_MODE_CHANGE:-}" ]]; then
    [[ "${PS1} ${RPS1}" = *'$(vi_mode_prompt_info)'* ]]
    return $?
  fi

  # If $VI_MODE_RESET_PROMPT_ON_MODE_CHANGE was manually set, let's check
  # if it was specifically set to true or it was disabled with any other value
  [[ "${VI_MODE_RESET_PROMPT_ON_MODE_CHANGE}" = true ]]
}

# Updates editor information when the keymap changes.
function zle-keymap-select() {
  # update keymap variable for the prompt
  typeset -g VI_KEYMAP=$KEYMAP

  if _vi-mode-should-reset-prompt; then
    zle reset-prompt
    zle -R
  fi
  _vi-mode-set-cursor-shape-for-keymap "${VI_KEYMAP}"
}
zle -N zle-keymap-select

# These "echoti" statements were originally set in lib/key-bindings.zsh
# Not sure the best way to extend without overriding.
function zle-line-init() {
  local prev_vi_keymap="${VI_KEYMAP:-}"
  typeset -g VI_KEYMAP=main
  [[ "$prev_vi_keymap" != 'main' ]] && _vi-mode-should-reset-prompt && zle reset-prompt
  (( ! ${+terminfo[smkx]} )) || echoti smkx
  _vi-mode-set-cursor-shape-for-keymap "${VI_KEYMAP}"
}
zle -N zle-line-init

function zle-line-finish() {
  typeset -g VI_KEYMAP=main
  (( ! ${+terminfo[rmkx]} )) || echoti rmkx
  _vi-mode-set-cursor-shape-for-keymap default
}
zle -N zle-line-finish

bindkey -v

# allow vv to edit the command line (standard behaviour)
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'vv' edit-command-line

# allow ctrl-p, ctrl-n for navigate history (standard behaviour)
bindkey '^P' up-history
bindkey '^N' down-history

# allow ctrl-h, ctrl-w, ctrl-? for char and word deletion (standard behaviour)
bindkey '^?' backward-delete-char
bindkey '^h' backward-delete-char
bindkey '^w' backward-kill-word

# allow ctrl-r and ctrl-s to search the history
bindkey '^r' history-incremental-search-backward
bindkey '^s' history-incremental-search-forward

# allow ctrl-a and ctrl-e to move to beginning/end of line
bindkey '^a' beginning-of-line
bindkey '^e' end-of-line

# Snapshot of the clipboard taken when the most recent push to it failed.
# While the marker is set, put widgets compare the live clipboard against the
# snapshot: unchanged means the clipboard is stale (it never received the
# kill), so the internal CUTBUFFER is used instead. As soon as the clipboard
# differs again - e.g. an external copy - it is trusted immediately, so
# external copies are never lost for longer than the failure itself.
typeset -g _OMZ_VI_CLIPBOARD_STALE=""
typeset -g _OMZ_VI_CLIPBOARD_STALE_SET=""

function wrap_clipboard_widgets() {
  # NB: Assume we are the first wrapper and that we only wrap native widgets
  # See zsh-autosuggestions.zsh for a more generic and more robust wrapper
  local verb="$1"
  shift

  local widget
  local wrapped_name
  for widget in "$@"; do
    wrapped_name="_zsh-vi-${verb}-${widget}"
    if [ "${verb}" = copy ]; then
      eval "
        function ${wrapped_name}() {
          zle .${widget}
          # On a failed push, snapshot the clipboard so put widgets can tell
          # stale content (which never received this kill) apart from later
          # external copies.
          if printf %s \"\${CUTBUFFER}\" | clipcopy 2>/dev/null; then
            _OMZ_VI_CLIPBOARD_STALE_SET=\"\"
          else
            _OMZ_VI_CLIPBOARD_STALE=\"\$(clippaste 2>/dev/null)\"
            _OMZ_VI_CLIPBOARD_STALE_SET=1
          fi
        }
      "
    else
      eval "
        function ${wrapped_name}() {
          if [[ -n \"\${_OMZ_VI_CLIPBOARD_STALE_SET:-}\" ]]; then
            # Last push failed. If the clipboard still matches the snapshot
            # taken at the failure, it is stale: keep the internal CUTBUFFER.
            # If it differs, an external copy arrived since - trust it again
            # and clear the stale state.
            local _clip=\"\$(clippaste 2>/dev/null)\"
            if [[ \"\$_clip\" != \"\${_OMZ_VI_CLIPBOARD_STALE}\" ]]; then
              CUTBUFFER=\"\$_clip\"
              _OMZ_VI_CLIPBOARD_STALE_SET=\"\"
            fi
          else
            CUTBUFFER=\"\$(clippaste 2>/dev/null || echo \$CUTBUFFER)\"
          fi
          zle .${widget}
        }
      "
    fi
    zle -N "${widget}" "${wrapped_name}"
  done
}

if [[ -z "${VI_MODE_DISABLE_CLIPBOARD:-}" ]]; then
  wrap_clipboard_widgets copy \
      vi-yank vi-yank-eol vi-yank-whole-line \
      vi-change vi-change-eol vi-change-whole-line \
      vi-kill-line vi-kill-eol vi-backward-kill-word \
      vi-delete vi-delete-char vi-backward-delete-char

  wrap_clipboard_widgets paste \
      vi-put-{before,after} \
      put-replace-selection

  unfunction wrap_clipboard_widgets
fi

# if mode indicator wasn't setup by theme, define default, we'll leave INSERT_MODE_INDICATOR empty by default
typeset -g MODE_INDICATOR=${MODE_INDICATOR:='%B%F{red}<%b<<%f'}

function vi_mode_prompt_info() {
  case "$VI_KEYMAP" in
    vicmd) print -r -- "$MODE_INDICATOR" ;;
    main|viins) print -r -- "${INSERT_MODE_INDICATOR-}" ;;
    visual)
      # ZLE marks linewise selections with REGION_ACTIVE=2.
      if (( _OMZ_VI_VISUAL_REGION == 2 )); then
        print -r -- "${VISUAL_LINE_MODE_INDICATOR-visual line}"
      else
        print -r -- "${VISUAL_MODE_INDICATOR-visual}"
      fi
      ;;
    *) print -r -- "$VI_KEYMAP" ;;
  esac
}

# define right prompt, if it wasn't defined by a theme
if [[ -z "$RPS1" && -z "$RPROMPT" ]]; then
  RPS1='$(vi_mode_prompt_info)'
fi
