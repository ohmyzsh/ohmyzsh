# ------------------------------------------------------------------------------
# Description
# -----------
#
# This is one for the system administrator, operation and maintenance.
#
# ------------------------------------------------------------------------------
# Authors
# -------
#
# * Dongweiming <ciici123@gmail.com>
#
# ------------------------------------------------------------------------------

function retlog() {
  if [[ -z $1 ]];then
    echo '/var/log/nginx/access.log'
  else
    echo $1
  fi
}

alias ping='ping -c 5'
alias ping6='ping6 -c 5'
alias clr='clear; echo Currently logged in on $TTY, as $USERNAME in directory $PWD.'
alias path='print -l $path'
alias mkdir='mkdir -pv'
# get top process eating memory
alias psmem='ps -e -orss=,args= | sort -b -k1 -nr'
alias psmem10='ps -e -orss=,args= | sort -b -k1 -nr | head -n 10'
# list all zombie processes with ownership and parent process details
alias pszombie="ps -eo user,pid,ppid,state,comm | awk '\$4==\"Z\"'"
# get top process eating cpu if not work try execute : export LC_ALL='C'
alias pscpu='ps -e -o pcpu,cpu,nice,state,cputime,args | sort -k1,1n -nr'
alias pscpu10='ps -e -o pcpu,cpu,nice,state,cputime,args | sort -k1,1n -nr | head -n 10'
# top10 of the history
alias hist10='print -l ${(o)history%% *} | uniq -c | sort -nr | head -n 10'

function ip() {
  if [ -t 1 ]; then
    command ip -color "$@"
  else
    command ip "$@"
  fi
}

# directory LS
function dls() {
  print -l *(/)
}
function psgrep() {
  ps aux | grep "${1:-.}" | grep -v grep
}
# Kills any process that matches a regexp passed to it
function killit() {
  ps aux | grep -v "grep" | grep "$@" | awk '{print $2}' | xargs sudo kill
}

# list contents of directories in a tree-like format
if ! (( $+commands[tree] )); then
  function tree() {
    find $@ -print | sed -e 's;[^/]*/;|____;g;s;____|; |;g'
  }
fi

# Sort connection state
function sortcons() {
  if (( $+commands[ss] )); then
    LANG= ss -nat | awk 'NR > 1 {print $1}'
  else
    LANG= netstat -nat | awk 'NR > 2 {print $6}'
  fi | sort | uniq -c | sort -rn
}

function _systemadmin_validate_ports() {
  local port
  for port in "$@"; do
    if [[ $port != <0-65535> || ( $port == 0* && $port != 0 ) ]]; then
      print -u2 "systemadmin: invalid port '$port' (expected 0 to 65535 without leading zeros)"
      return 1
    fi
  done
}

# View all connections on the given ports (default 80 and 443)
function con80() {
  local -a ports=("$@")
  (( $# )) || ports=(80 443)
  _systemadmin_validate_ports "${ports[@]}" || return
  if (( $+commands[ss] )); then
    LANG= ss -nat
  else
    LANG= netstat -nat
  fi | grep -E ":(${(j:|:)ports})([[:space:]]|$)" | wc -l
}

# On the connected IP sorted by the number of connections
function sortconip() {
  if (( $+commands[ss] )); then
    LANG= ss -ntu | awk 'NR > 1 {print $6}'
  else
    LANG= netstat -ntu | awk 'NR > 2 {print $5}'
  fi | sed 's/:[^:]*$//' | sort | uniq -c | sort -n
}

# top20 of Find the number of requests on the given ports (default 80 and 443)
function req20() {
  local -a ports=("$@")
  (( $# )) || ports=(80 443)
  _systemadmin_validate_ports "${ports[@]}" || return
  if (( $+commands[ss] )); then
    LANG= ss -tn
  else
    LANG= netstat -tn
  fi | awk -v ports="${(j:|:)ports}" '$4 ~ ":("ports")$" {print $5}' \
    | sed 's/:[^:]*$//' | sort | uniq -c | sort -nr | head -n 20
}

# top20 of Using tcpdump to view access to the given ports (default 80 and 443)
function http20() {
  local -a ports=("$@")
  (( $# )) || ports=(80 443)
  _systemadmin_validate_ports "${ports[@]}" || return
  sudo tcpdump -i eth0 -tnn -c 1000 "dst port ${(j: or :)ports}" | awk -F"." '{print $1"."$2"."$3"."$4}' | sort | uniq -c | sort -nr | head -n 20
}

# top20 of Find time_wait connection
function timewait20() {
  if (( $+commands[ss] )); then
    LANG= ss -nat
  else
    LANG= netstat -nat
  fi | awk '/TIME[-_]WAIT/ {print $5}' | sort | uniq -c | sort -rn | head -n 20
}

# top20 of Find SYN connection
function syn20() {
  if (( $+commands[ss] )); then
    LANG= ss -an | awk '/SYN/ {print $6}'
  else
    LANG= netstat -an | awk '/SYN/ {print $5}'
  fi | sed 's/:[^:]*$//' | sort | uniq -c | sort -nr | head -n20
}

# Printing process according to the port number
function port_pro() {
  (( ! $# )) || _systemadmin_validate_ports "$1" || return
  if (( $+commands[ss] )); then
    LANG= ss -ntlp | awk -v port="${1:-.*}" 'NR > 1 && $4 ~ ":"port"$" {print $6}' | sed 's/.*pid=\([^,]*\).*/\1/'
  else
    LANG= netstat -ntlp | awk -v port="${1:-.*}" 'NR > 2 && $4 ~ ":"port"$" {print $7}' | cut -d/ -f1
  fi
}

# top10 of gain access to the ip address
function accessip10() {
  awk '{print $1}' "$(retlog "$1")" | sort | uniq -c | sort -nr | head -n 10
}

# top20 of Most Visited file or page
function visitpage20() {
  awk '{print $7}' "$(retlog "$1")" | sort | uniq -c | sort -nr | head -n 20
}

# top100 of Page lists the most time-consuming (more than 60 seconds) as well as the corresponding page number of occurrences
function consume100() {
  awk '($NF > 60 && $7~/\.php/){print $7}' "$(retlog "$1")" | sort -n | uniq -c | sort -nr | head -n 100
  # if django website or other website make by no suffix language
  # awk '{print $7}' "$(retlog "$1")" | sort -n | uniq -c | sort -nr | head -n 100
}

# Website traffic statistics (G)
function webtraffic() {
  awk '{sum+=$10} END {print sum/1024/1024/1024}' "$(retlog "$1")"
}

# Statistical connections 404
function c404() {
  awk '($9 ~ /404/)' "$(retlog "$1")" | awk '{print $9,$7}' | sort
}

# Statistical http status.
function httpstatus() {
  awk '{counts[$(9)]+=1}; END {for(code in counts) print code, counts[code]}' "$(retlog "$1")"
}

# Delete 0 byte file
function d0() {
  find "${1:-.}" -type f -size 0 -exec rm -rf {} \;
}

# gather external ip address
function geteip() {
  curl -s -S -4 https://icanhazip.com

  # handle case when there is no IPv6 external IP, which shows error
  # curl: (7) Couldn't connect to server
  curl -s -S -6 https://icanhazip.com 2>/dev/null
  local ret=$?
  (( ret == 7 )) && print -P -u2 "%F{red}error: no IPv6 route to host%f"
  return $ret
}

# determine local IP address(es)
function getip() {
  if (( ${+commands[ip]} )); then
    ip addr | awk '/inet /{print $2}' | command grep -v 127.0.0.1
  else
    ifconfig | awk '/inet /{print $2}' | command grep -v 127.0.0.1
  fi
}

# Second concurrent
function conssec() {
  awk '{if($9~/200|30|404/)COUNT[$4]++}END{for( a in COUNT) print a,COUNT[a]}' "$(retlog "$1")" | sort -k 2 -nr | head -n10
}
