#!/bin/sh
# Install the Zsh under test: the distribution package (stable) or a build of
# the zsh-users/zsh development branch (dev, installed in $HOME/zsh-dev).
set -eu

case "${1:-}" in
stable)
  sudo apt-get update
  sudo apt-get install -y zsh
  # The runner image leaves /usr/share/zsh writable by everyone, which makes
  # compinit stop and ask about insecure directories.
  sudo chmod -R go-w /usr/share/zsh
  ;;
dev)
  sudo apt-get update
  sudo apt-get install -y autoconf build-essential libncursesw5-dev libpcre2-dev
  src="${RUNNER_TEMP:-/tmp}/zsh-src"
  git clone --depth 1 https://github.com/zsh-users/zsh.git "$src"
  cd "$src"
  git log -1 --format='Building zsh-users/zsh %h (%cs): %s'
  ./Util/preconfig
  ./configure --prefix="$HOME/zsh-dev" --enable-pcre --enable-multibyte
  # Only the shell and its modules and functions: the manual needs yodl.
  make -C Src -j"$(nproc)"
  make install.bin install.modules install.fns
  ;;
*)
  echo "usage: install.sh stable|dev" >&2
  exit 2
  ;;
esac
