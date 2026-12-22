# Author:
#   Remco Verhoef <remco@dutchcoders.io>
#   https://gist.github.com/nl5887/a511f172d3fb3cd0e42d
#   Modified to use tar command instead of zip
#

transfer() {
  if [[ $# -eq 0 ]]; then
    cat <<EOF
Error: no arguments specified.

Usage: transfer [file/folder] [options]

Examples:
  transfer /tmp/test.md
  transfer /tmp/test.md -ca
  cat /tmp/test.md | transfer test.md
  cat /tmp/test.md | transfer test.md -ca

Options:
  -ca  Encrypt file with symmetric cipher and create ASCII armored output
EOF
    return 1
  fi

  if (( ! $+commands[curl] )); then
    echo "Error: curl is not installed" >&2
    return 1
  fi

  local tmpfile tarfile item basename

  # mktemp stores the response, including the progress-free download URL
  tmpfile=$(mktemp -t transferXXX) || {
    echo "Error: could not create a temporary file" >&2
    return 1
  }

  item="$1"

  local crypt=0
  if [[ "$2" = -ca ]]; then
    crypt=1
    if (( ! $+commands[gpg] )); then
      rm -f -- "$tmpfile"
      echo "Error: gpg is not installed" >&2
      return 1
    fi
  elif [[ -n "$2" ]]; then
    rm -f -- "$tmpfile"
    echo "Error: unknown option $2" >&2
    return 1
  fi

  if [[ ! -t 0 ]]; then
    basename=$(basename "$item" | sed 's/[^a-zA-Z0-9._-]/-/g')

    if (( crypt )); then
      gpg -ac -o - | curl --fail --progress-bar --upload-file - "https://transfer.sh/$basename.gpg" >> "$tmpfile"
      local pipeline_status=("${pipestatus[@]}")
    else
      curl --fail --progress-bar --upload-file - "https://transfer.sh/$basename" >> "$tmpfile"
      local pipeline_status=("$?")
    fi
    if (( pipeline_status[1] != 0 || ${pipeline_status[2]:-0} != 0 )); then
      rm -f -- "$tmpfile"
      echo "Error: transfer failed" >&2
      return 1
    fi
  else
    basename=$(basename "$item" | sed -e 's/[^a-zA-Z0-9._-]/-/g')

    if [[ ! -e "$item" ]]; then
      rm -f -- "$tmpfile"
      echo "File $item doesn't exist." >&2
      return 1
    fi

    if [[ -d "$item" ]]; then
      if (( ! $+commands[tar] )); then
        rm -f -- "$tmpfile"
        echo "Error: tar is not installed" >&2
        return 1
      fi

      tarfile=$(mktemp -t transferXXX.tar.gz) || {
        rm -f -- "$tmpfile"
        echo "Error: could not create a temporary archive" >&2
        return 1
      }

      if ! tar -czf "$tarfile" -C "$(dirname -- "$item")" "$(basename -- "$item")"; then
        rm -f -- "$tmpfile" "$tarfile"
        echo "Error: could not create the directory archive" >&2
        return 1
      fi

      if (( crypt )); then
        gpg -ac -o - "$tarfile" | curl --fail --progress-bar --upload-file - "https://transfer.sh/$basename.tar.gz.gpg" >> "$tmpfile"
        local pipeline_status=("${pipestatus[@]}")
      else
        curl --fail --progress-bar --upload-file "$tarfile" "https://transfer.sh/$basename.tar.gz" >> "$tmpfile"
        local pipeline_status=("$?")
      fi
      rm -f -- "$tarfile"

      if (( pipeline_status[1] != 0 || ${pipeline_status[2]:-0} != 0 )); then
        rm -f -- "$tmpfile"
        echo "Error: transfer failed" >&2
        return 1
      fi
    else
      if (( crypt )); then
        gpg -ac -o - "$item" | curl --fail --progress-bar --upload-file - "https://transfer.sh/$basename.gpg" >> "$tmpfile"
        local pipeline_status=("${pipestatus[@]}")
      else
        curl --fail --progress-bar --upload-file "$item" "https://transfer.sh/$basename" >> "$tmpfile"
        local pipeline_status=("$?")
      fi

      if (( pipeline_status[1] != 0 || ${pipeline_status[2]:-0} != 0 )); then
        rm -f -- "$tmpfile"
        echo "Error: transfer failed" >&2
        return 1
      fi
    fi
  fi

  cat "$tmpfile"
  if [[ -s "$tmpfile" ]]; then
    echo
  fi

  rm -f -- "$tmpfile"
}
