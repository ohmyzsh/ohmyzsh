#!/usr/bin/env zsh

# Run with: zsh -df plugins/universalarchive/tests/universalarchive.test.zsh
emulate -L zsh
setopt err_return

for tool in zip unzip; do
  (( $+commands[$tool] )) || {
    print -u2 -r -- "These tests require $tool."
    exit 1
  }
done

source "${0:A:h:h}/universalarchive.plugin.zsh"
local test_dir=$(mktemp -d) original_dir=$PWD

# A zip archive must store files byte for byte, including CRLF line endings.
check_zip_preserves_bytes() {
  local case_dir="$test_dir/zip"
  mkdir -p "$case_dir/src/docs" "$case_dir/out"
  builtin cd "$case_dir/src"
  printf 'line1\r\nline2\r\n' > script.bat
  printf 'unix\nline\n' > docs/notes.txt
  printf '\x89PNG\r\n\x1a\nabc\r\nabc\r\n' > docs/image.png

  # Run the plugin without the test's ERR_RETURN option.
  () {
    emulate -L zsh
    ua zip script.bat docs >/dev/null
  } || return 1

  unzip -q src.zip -d "$case_dir/out"
  local file
  for file in script.bat docs/notes.txt docs/image.png; do
    cmp "$case_dir/src/$file" "$case_dir/out/$file"
  done
  print -r -- "PASS: zip preserves file contents"
}

{
  check_zip_preserves_bytes
} always {
  builtin cd "$original_dir"
  rm -rf "$test_dir"
}
