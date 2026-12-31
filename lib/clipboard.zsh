# System clipboard integration
#
# This file has support for doing system clipboard copy and paste operations
# from the command line in a generic cross-platform fashion.
#
# This is uses essentially the same heuristic as neovim, with the additional
# special support for Cygwin.
# See: https://github.com/neovim/neovim/blob/e682d799fa3cf2e80a02d00c6ea874599d58f0e7/runtime/autoload/provider/clipboard.vim#L55-L121
#
# - pbcopy, pbpaste (macOS)
# - cygwin (Windows running Cygwin)
# - wl-copy, wl-paste (if $WAYLAND_DISPLAY is set)
# - xsel (if $DISPLAY is set)
# - xclip (if $DISPLAY is set)
# - lemonade (for SSH) https://github.com/pocke/lemonade
# - doitclient (for SSH) http://www.chiark.greenend.org.uk/~sgtatham/doit/
# - win32yank (Windows)
# - tmux (if $TMUX is set)
#   By default clippaste reads the most recent tmux buffer. To query the
#   terminal instead, set ZSH_TMUX_CLIPBOARD=client. This requires OSC 52
#   reads and tmux options set-clipboard on and get-clipboard request or both.
#   With both, tmux also saves the reply in its shared buffer history.
# - OSC 52 (when no clipboard tool is available, e.g. over SSH or in a container)
#
# Set ZSH_CLIPBOARD_OSC52 to "always" to copy through OSC 52 even if a
# clipboard tool is available, or to "never" to disable the fallback.
# OSC 52 copies larger than 100 KB (after base64 encoding) fail with an error,
# since many terminals drop or truncate payloads that size.
#
# Defines two functions, clipcopy and clippaste, based on the detected platform.
##
#
# clipcopy - Copy data to clipboard
#
# Usage:
#
#  <command> | clipcopy    - copies stdin to clipboard
#
#  clipcopy <file>         - copies a file's contents to clipboard
#
##
#
# clippaste - "Paste" data from clipboard to stdout
#
# Usage:
#
#   clippaste   - writes clipboard's contents to stdout
#
#   clippaste | <command>    - pastes contents and pipes it to another process
#
#   clippaste > <file>      - paste contents to a file
#
# Examples:
#
#   # Pipe to another process
#   clippaste | grep foo
#
#   # Paste to a file
#   clippaste > file.txt
#
function _has_osc52_clipboard() {
  [[ -n "${TTY:-}" ]] && [[ -w "${TTY}" ]] && (( ${+commands[base64]} ))
}

function _clipcopy_osc52() {
  emulate -L zsh
  local content
  content=$(cat "${1:-/dev/stdin}" | base64 | tr -d '\n') || return 1
  if (( ${#content} > 100000 )); then
    print "clipcopy: too large for OSC 52 (${#content} bytes encoded, limit 100000)" >&2
    return 1
  fi
  print -rn -- $'\e]52;c;'"${content}"$'\e\\' > /dev/tty
}

function _clippaste_osc52() {
  print 'clippaste: OSC 52 is write-only and no other clipboard tool was found' >&2
  return 1
}

function _clippaste_tmux() {
  emulate -L zsh
  if [[ ${ZSH_TMUX_CLIPBOARD:-} != client ]]; then
    tmux save-buffer -
    return
  fi

  # refresh-client -l updates a shared buffer asynchronously. Ask tmux to
  # route the reply to this pane instead, even if another pane copies data.
  if [[ $(tmux show-options -sv get-clipboard 2>/dev/null) != (request|both) ||
        $(tmux show-options -sv set-clipboard) != on ]]; then
    print -u2 'clippaste: tmux needs get-clipboard request and set-clipboard on'
    return 1
  fi

  if ! _has_osc52_clipboard; then
    print -u2 'clippaste: client paste requires a terminal and base64'
    return 1
  fi
  zmodload zsh/system || return 1
  local saved chunk reply= prefix=$'\e]52;c;'
  saved=$(stty -g </dev/tty) || return 1
  {
    # Keep the reply out of terminal echo and time out after 2s of inactivity.
    stty -echo -icanon min 1 time 0 </dev/tty || return 1
    print -rn -- "$prefix"$'?\a' >/dev/tty || return 1
    until [[ $reply == *$'\a' ]]; do
      if ! sysread -t 2 -s 65536 chunk </dev/tty; then
        print -u2 'clippaste: no complete OSC 52 reply from tmux'
        return 1
      fi
      reply+=$chunk
    done
  } always {
    stty "$saved" </dev/tty
  }
  if [[ $reply != "$prefix"* ]]; then
    print -u2 'clippaste: unexpected OSC 52 reply from tmux'
    return 1
  fi
  reply=${reply#$prefix}
  reply=${reply%$'\a'}
  if [[ $reply == *[^A-Za-z0-9+/=]* ]] || (( ${#reply} % 4 )); then
    print -u2 'clippaste: invalid base64 in tmux reply'
    return 1
  fi
  print -rn -- "$reply" | base64 -d
}

function detect-clipboard() {
  emulate -L zsh

  if [[ "${OSTYPE}" == darwin* ]] && (( ${+commands[pbcopy]} )) && (( ${+commands[pbpaste]} )); then
    function clipcopy() {
      if [[ -z "${1:-}" || "$1" == - ]]; then
        pbcopy
      else
        pbcopy < "$1"
      fi
    }
    function clippaste() { pbpaste; }
  elif [[ "${OSTYPE}" == (cygwin|msys)* ]]; then
    function clipcopy() { cat "${1:-/dev/stdin}" > /dev/clipboard; }
    function clippaste() { cat /dev/clipboard; }
  elif (( $+commands[clip.exe] )) && (( $+commands[powershell.exe] )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | clip.exe; }
    function clippaste() {
      setopt localoptions pipefail
      powershell.exe -noprofile -command Get-Clipboard | tr -d '\r'
    }
  elif [ -n "${WAYLAND_DISPLAY:-}" ] && (( ${+commands[wl-copy]} )) && (( ${+commands[wl-paste]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | wl-copy &>/dev/null &|; }
    function clippaste() { wl-paste --no-newline; }
  elif [ -n "${DISPLAY:-}" ] && (( ${+commands[xsel]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | xsel --clipboard --input; }
    function clippaste() { xsel --clipboard --output; }
  elif [ -n "${DISPLAY:-}" ] && (( ${+commands[xclip]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | xclip -selection clipboard -in &>/dev/null &|; }
    function clippaste() { xclip -out -selection clipboard; }
  elif (( ${+commands[lemonade]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | lemonade copy; }
    function clippaste() { lemonade paste; }
  elif (( ${+commands[doitclient]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | doitclient wclip; }
    function clippaste() { doitclient wclip -r; }
  elif (( ${+commands[win32yank]} )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | win32yank -i; }
    function clippaste() { win32yank -o; }
  elif [[ $OSTYPE == linux-android* ]] && (( $+commands[termux-clipboard-set] )); then
    function clipcopy() { cat "${1:-/dev/stdin}" | termux-clipboard-set; }
    function clippaste() { termux-clipboard-get; }
  elif [ -n "${TMUX:-}" ] && (( ${+commands[tmux]} )); then
    function clipcopy() { tmux load-buffer -w "${1:--}"; }
    function clippaste() { _clippaste_tmux; }
  elif [[ "${ZSH_CLIPBOARD_OSC52:-}" != never ]] && _has_osc52_clipboard; then
    function clipcopy() { _clipcopy_osc52 "$@"; }
    function clippaste() { _clippaste_osc52; }
  else
    function _retry_clipboard_detection_or_fail() {
      local clipcmd="${1}"; shift
      if detect-clipboard; then
        "${clipcmd}" "$@"
      else
        print "${clipcmd}: Platform $OSTYPE not supported or xclip/xsel not installed" >&2
        return 1
      fi
    }
    function clipcopy() { _retry_clipboard_detection_or_fail clipcopy "$@"; }
    function clippaste() { _retry_clipboard_detection_or_fail clippaste "$@"; }
    return 1
  fi

  if [[ "${ZSH_CLIPBOARD_OSC52:-}" == always ]] && _has_osc52_clipboard; then
    function clipcopy() { _clipcopy_osc52 "$@"; }
  fi
}

function clipcopy clippaste {
  unfunction clipcopy clippaste
  detect-clipboard || true # let one retry
  "$0" "$@"
}
