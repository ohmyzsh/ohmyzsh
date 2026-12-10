#!/usr/bin/env zsh

emulate -LR zsh

source "${1:-${0:A:h:h}/systemadmin.plugin.zsh}"

test_dir=$(mktemp -d) || exit 1
trap 'command rm -rf -- "$test_dir"' EXIT

typeset -i failures=0

check() {
  local description="$1" expected="$2" actual="$3"
  if [[ "$actual" == "$expected" ]]; then
    print -r -- "PASS: $description"
  else
    print -u2 -r -- "FAIL: $description"
    print -u2 -r -- "  got ${(qqq)actual} (expected ${(qqq)expected})"
    (( failures++ ))
  fi
}

# Sample in nginx's default "combined" format
log="$test_dir/access.log"
log_line() {
  print -r -- "$1 - - [02/Dec/2026:14:04:38 +0000] \"GET $2 HTTP/1.1\" 200 612 \"$3\" \"Mozilla/5.0 (X11; Linux x86_64)\""
}
{
  log_line 192.0.2.10 /index.html -
  log_line 192.0.2.20 /about.html https://example.com/
  log_line 192.0.2.10 /index.html https://example.com/
  log_line 192.0.2.10 /about.html https://example.com/
  log_line 192.0.2.30 /index.html https://example.com/
  log_line 192.0.2.20 /index.html https://example.com/
} > "$log"

check 'accessip10 counts requests per client address' \
  $'3 192.0.2.10\n2 192.0.2.20\n1 192.0.2.30' \
  "$(accessip10 "$log" | sed 's/^ *//')"

check 'visitpage20 counts requests per page' \
  $'4 /index.html\n2 /about.html' \
  "$(visitpage20 "$log" | sed 's/^ *//')"

for i in {1..12}; do log_line "198.51.100.$i" / -; done > "$log"
check 'accessip10 prints at most 10 addresses' 10 "$(( $(accessip10 "$log" | wc -l) ))"

exit $(( failures > 0 ))
