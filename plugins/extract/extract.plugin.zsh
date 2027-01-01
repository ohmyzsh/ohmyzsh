alias x=extract

extract() {
  setopt localoptions noautopushd pipefail nonomatch nonullglob nocshnullglob

  if (( $# == 0 )); then
    cat >&2 <<'EOF'
Usage: extract [-option] [file ...]

Options:
    -r, --remove    Remove archive after unpacking.
    -t, --to-directory <dir>  Extract to a specific directory instead of the current one.
EOF
  fi

  local remove_archive=1
  local target_directory=""

  while (( $# > 0 )); do
    case "$1" in
      -r|--remove)
        remove_archive=0
        shift
        ;;
      -t|--to-directory)
        shift
        if (( $# == 0 )); then
          echo "extract: -t/--to-directory requires a directory argument" >&2
          return 1
        fi

        target_directory="$1"
        shift

        if [[ ! -d "$target_directory" ]]; then
          echo "extract: '$target_directory' is not a valid directory" >&2
          return 1
        fi

        target_directory="${target_directory%/}"
        ;;
      *)
        break
        ;;
    esac
  done

  local pwd="$PWD"
  local ret=0
  while (( $# > 0 )); do
    if [[ ! -f "$1" ]]; then
      echo "extract: '$1' is not a valid file" >&2
      ret=1
      shift
      continue
    fi

    local success=0
    local file="$1" full_path="${1:A}"
    local extract_dir="${1:t:r}"

    # Remove the .tar extension if the file name is .tar.*
    if [[ $extract_dir =~ '\.tar$' ]]; then
      extract_dir="${extract_dir:r}"
    fi

    if [[ -n "$target_directory" ]]; then
      extract_dir="$target_directory/${extract_dir:t}"
    fi

    # If there's a file or directory with the same name as the archive
    # add a random string to the end of the extract directory
    if [[ -e "$extract_dir" ]]; then
      local rnd="${(L)"${$(( [##36]$RANDOM*$RANDOM ))}":1:5}"
      extract_dir="${extract_dir}-${rnd}"
    fi

    # Create an extraction directory based on the file name
    command mkdir -p "$extract_dir" || return 1
    builtin cd -q "$extract_dir" || return 1
    echo "extract: extracting to $extract_dir" >&2

    case "${file:l}" in
      (*.tar.gz|*.tgz)
        (( $+commands[pigz] )) && { tar -I pigz -xvf "$full_path" } || tar zxvf "$full_path" ;;
      (*.tar.bz2|*.tbz|*.tbz2)
        (( $+commands[pbzip2] )) && { tar -I pbzip2 -xvf "$full_path" } || tar xvjf "$full_path" ;;
      (*.tar.xz|*.txz)
        (( $+commands[pixz] )) && { tar -I pixz -xvf "$full_path" } || {
        tar --xz --help &> /dev/null \
        && tar --xz -xvf "$full_path" \
        || xzcat "$full_path" | tar xvf - } ;;
      (*.tar.lzma|*.tar.zma|*.tlz)
        tar --lzma --help &> /dev/null \
        && tar --lzma -xvf "$full_path" \
        || lzcat "$full_path" | tar xvf - ;;
      (*.tar.zst|*.tzst)
        tar --zstd --help &> /dev/null \
        && tar --zstd -xvf "$full_path" \
        || zstdcat "$full_path" | tar xvf - ;;
      (*.tar) tar xvf "$full_path" ;;
      # `tar cf - dir | compress > dir.tar.Z`: the plain `.Z` arm below only decompresses the
      # stream back to `dir.tar`, so the combined form has to untar it in one step. `.taz` is the
      # historic name for the same file, next to `.tgz`/`.tbz`/`.tlz`/`.txz`/`.tzst`. Matching is
      # on the lowercased name, so `.tar.Z` lands here too.
      (*.tar.z|*.taz) uncompress -c "$full_path" | tar xvf - ;;
      (*.tar.lz) (( $+commands[lzip] )) && tar xvf "$full_path" ;;
      (*.tar.lz4) lz4 -c -d "$full_path" | tar xvf - ;;
      (*.tar.lrz) (( $+commands[lrzuntar] )) && lrzuntar "$full_path" ;;
      (*.gz) (( $+commands[pigz] )) && pigz -cdk "$full_path" > "${file:t:r}" || gunzip -ck "$full_path" > "${file:t:r}" ;;
      (*.bz2)
        (( $+commands[pbzip2] )) && pbzip2 -cd "$full_path" > "${file:t:r}" \
        || bunzip2 -c "$full_path" > "${file:t:r}" ;;
      (*.xz) xzcat "$full_path" > "${file:t:r}" ;;
      (*.lrz) (( $+commands[lrunzip] )) && lrunzip "$full_path" ;;
      (*.lz4) lz4 -c -d "$full_path" > "${file:t:r}" ;;
      (*.lzma) unlzma -c "$full_path" > "${file:t:r}" ;;
      (*.z) uncompress -c "$full_path" > "${file:t:r}" ;;
      (*.zip|*.war|*.jar|*.ear|*.sublime-package|*.ipa|*.ipsw|*.xpi|*.apk|*.aar|*.whl|*.vsix|*.crx|*.pk3|*.pk4) unzip "$full_path" ;;
      (*.rar)
        if (( $+commands[unrar] )); then
          unrar x -ad "$full_path"
        elif (( $+commands[unar] )); then
          unar -o . "$full_path"
        else
          echo "extract: cannot extract RAR files: install unrar or unar" >&2
          success=1
        fi ;;
      (*.rpm)
        rpm2cpio "$full_path" | cpio --quiet -id ;;
      (*.7z | *.7z.[0-9]* | *.pk7)
        if (( $+commands[7zz] )); then
          7zz x "$full_path"
        elif (( $+commands[7z] )); then
          7z x "$full_path"
        elif (( $+commands[7za] )); then
          7za x "$full_path"
        else
          echo "extract: cannot extract 7z files: install 7zz, 7z or 7za" >&2
          success=1
        fi ;;
      (*.deb)
        command mkdir -p "control" "data"
        ar vx "$full_path" > /dev/null
        local member= dest= failed=0
        for member in control.tar.* data.tar.*; do
          dest="${member%%.*}"
          case "${member:l}" in
            (*.tar.gz)
              (( $+commands[pigz] )) && { tar -I pigz -xvf "$member" -C "$dest" } \
              || tar zxvf "$member" -C "$dest" ;;
            (*.tar.bz2)
              (( $+commands[pbzip2] )) && { tar -I pbzip2 -xvf "$member" -C "$dest" } \
              || tar xvjf "$member" -C "$dest" ;;
            (*.tar.xz)
              # .deb members are small, so skip extract()'s pixz fast path and
              # let tar use its built-in xz support (or a plain pipe).
              tar --xz --help &> /dev/null \
              && tar --xz -xvf "$member" -C "$dest" \
              || xzcat "$member" | tar xvf - -C "$dest" ;;
            (*.tar.zst)
              tar --zstd --help &> /dev/null \
              && tar --zstd -xvf "$member" -C "$dest" \
              || zstdcat "$member" | tar xvf - -C "$dest" ;;
            (*.tar)
              tar xvf "$member" -C "$dest" ;;
            (*)
              echo "extract: cannot extract unexpected .deb member '$member'" >&2
              false ;;
          esac || failed=1 success=1
        done
        if (( failed )); then
          # Keep the archive members so the failed one can be inspected.
          echo "extract: leaving .deb members in place" >&2
        else
          command rm *.tar.* debian-binary
        fi ;;
      (*.zst) unzstd --stdout "$full_path" > "${file:t:r}" ;;
      (*.cab|*.exe) cabextract "$full_path" ;;
      (*.cpio|*.obscpio) cpio -idmvF "$full_path" ;;
      (*.zpaq) zpaq x "$full_path" ;;
      (*.zlib) zlib-flate -uncompress < "$full_path" > "${file:t:r}" ;;
      (*)
        echo "extract: '$file' cannot be extracted" >&2
        success=1 ;;
    esac

    (( success = success > 0 ? success : $? ))
    (( success == 0 && remove_archive == 0 )) && command rm "$full_path"
    shift

    # Go back to original working directory
    builtin cd -q "$pwd"

    # Remember the failure, but still extract the remaining archives. Info-ZIP
    # exits with 1 for every valid .crx file, because of its extra header
    [[ $success == 0 || ( $success == 1 && "${file:l}" == *.crx ) ]] || ret=1

    # If content of extract dir is a single directory, move its contents up
    # Glob flags:
    # - D: include files starting with .
    # - N: no error if directory is empty
    # - Y2: at most give 2 files
    local -a content
    content=("${extract_dir}"/*(DNY2))
    if [[ ${#content} -eq 1 && -e "${content[1]}" ]]; then
      # The extracted file/folder (${content[1]}) may have the same name as $extract_dir
      # If so, we need to rename it to avoid conflicts in a 3-step process
      #
      # 1. Move and rename the extracted file/folder to a temporary random name
      # 2. Delete the empty folder
      # 3. Rename the extracted file/folder to the original name
      if [[ "${content[1]:t}" == "${extract_dir:t}" ]]; then
        # =(:) gives /tmp/zsh<random>, with :t it gives zsh<random>
        local tmp_name==(:); tmp_name="${tmp_name:t}"
        command mv "${content[1]}" "$tmp_name" \
        && command rmdir "$extract_dir" \
        && command mv "$tmp_name" "$extract_dir"
      # Otherwise, if the extracted folder name already exists in the current
      # directory (because of a previous file / folder), keep the extract_dir
      elif [[ ! -e "${target_directory:-.}/${content[1]:t}" ]]; then
        command mv -- "${content[1]}" "${target_directory:-.}/" \
        && command rmdir -- "$extract_dir"
      fi
    elif [[ ${#content} -eq 0 ]]; then
      command rmdir "$extract_dir"
    fi || ret=1
  done

  return $ret
}
