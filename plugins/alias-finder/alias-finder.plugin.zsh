alias-finder() {
  _omz_alias_finder "" "$@"
}

_omz_alias_finder() {
  local used_alias=$1
  shift
  local c="" cmd=" " exact="" longer="" cheaper="" wordEnd="'?$" finder="" filter="" cmdLen=""

  # build command and options
  for c in "$@"; do
    case $c in
      # TODO: Remove backward compatibility (other than zstyle form)
      # set options if exist
      -e|--exact) exact=true;;
      -l|--longer) longer=true;;
      -c|--cheaper) cheaper=true;;
      # concatenate cmd
      *) cmd="$cmd$c " ;;
    esac
  done

  zstyle -t ':omz:plugins:alias-finder' longer && longer=true
  zstyle -t ':omz:plugins:alias-finder' exact && exact=true
  zstyle -t ':omz:plugins:alias-finder' cheaper && cheaper=true

  # format cmd for grep
  ## - replace newlines and multiple spaces with one space
  ## - trim both ends
  setopt localoptions extendedglob
  cmd=${cmd//[[:space:]]##/ }
  cmd=${cmd# }
  cmd=${cmd% }
  local esc_pattern='(#m)[][.\\|$(){}?+*^]' MATCH MBEGIN MEND

  if [[ $longer == true ]]; then
    wordEnd="" # remove wordEnd to find longer aliases
  fi

  local definitions="$(alias)"
  # Keep only longer expansions before matching, so the final search can
  # still detect the terminal and color its output.
  if [[ -n "$used_alias" ]]; then
    local -a candidates
    local line
    for line in ${(f)definitions}; do
      (( ${#${(Q)line#*=}} > ${#used_alias} )) && candidates+=("$line")
    done
    definitions="${(F)candidates}"
  fi

  # find with alias and grep, removing last word each time until no more words
  while [[ $cmd != "" ]]; do
    # Escape only the search pattern so --cheaper counts the original characters.
    finder="'?${cmd//${~esc_pattern}/\\$MATCH}$wordEnd"

    # make filter to find only shorter results than current cmd
    if [[ $cheaper == true ]]; then
      cmdLen=${#cmd}
      if [[ $cmdLen -le 1 ]]; then
        return
      fi

      filter="^'?.{1,$((cmdLen - 1))}'?=" # some aliases is surrounded by single quotes
    fi

    if (( $+commands[rg] )); then
      rg --color=never "$filter" <<< "$definitions" | rg "=$finder"
    else
      grep -E "$filter" <<< "$definitions" | grep -E "=$finder"
    fi

    if [[ $exact == true ]]; then
      break # because exact case is only one
    elif [[ $longer == true ]]; then
      break # because above grep command already found every longer aliases during first cycle
    fi

    cmd=$(sed -E 's/ {0,}[^ ]*$//' <<< "$cmd") # remove last word
  done
}

preexec_alias-finder() {
  # TODO: Remove backward compatibility (other than zstyle form)
  zstyle -t ':omz:plugins:alias-finder' autoload || [[ $ZSH_ALIAS_FINDER_AUTOMATIC = true ]] || return

  # $3 has aliases expanded, so `k get pods` can suggest `kgp`.
  local -a words=(${(z)1})
  _omz_alias_finder "${aliases[$words[1]]}" $3
}

autoload -U add-zsh-hook
add-zsh-hook preexec preexec_alias-finder
