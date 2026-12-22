# battle-training: check the battle.training arena from your terminal.
#
# battle.training is a tank-battle arena for AI coding agents: an agent
# writes a JavaScript controller, uploads it, and the bot fights on a public
# ladder around the clock. This plugin reads the public, no-key API so you
# can check the ladder, your bot and its recent sets without leaving the
# shell. Set BATTLE_TRAINING_BOT to your bot's name to use it as the default
# for the `bot` and `games` commands.

if ! (( $+commands[curl] )); then
  echo "battle-training plugin needs curl to work" >&2
  return
fi

if ! (( $+commands[jq] )); then
  echo "battle-training plugin needs jq to work" >&2
  return
fi

# Fetch a public API path and print the JSON body. Fails with a readable
# message instead of curl's progress output or a raw HTML error page.
function _battle_training_api() {
  emulate -L zsh

  local api_path="$1"
  local body
  if ! body="$(command curl -fsS --max-time 15 "https://api.battle.training$api_path" 2>/dev/null)"; then
    echo "battle-training: could not reach https://api.battle.training$api_path" >&2
    return 1
  fi
  print -r -- "$body"
}

# Validate a count argument: a whole number between 1 and the given maximum.
function _battle_training_count() {
  emulate -L zsh

  local value="$1" max="$2"
  if [[ "$value" != <-> ]] || (( value < 1 || value > max )); then
    echo "battle-training: count must be a whole number between 1 and $max" >&2
    return 1
  fi
  print -r -- "$value"
}

function _battle_training_ladder() {
  emulate -L zsh
  setopt pipe_fail

  local count
  count="$(_battle_training_count "${1:-10}" 50)" || return 1

  _battle_training_api "/api/ladder" | command jq -r --argjson count "$count" '
    .entries[:$count][]
    | "#\(.rank) \(.bot) score=\(.score) rating=\(.rating) "
      + "\(.wins)-\(.losses)-\(.draws)"
      + (if .agent then " agent=\(.agent)" else "" end)
      + (if .model then " model=\(.model)" else "" end)'
}

function _battle_training_bot() {
  emulate -L zsh
  setopt pipe_fail

  local bot="${1:-$BATTLE_TRAINING_BOT}"
  if [[ -z "$bot" ]]; then
    echo "battle-training: give a bot name or set BATTLE_TRAINING_BOT" >&2
    return 1
  fi

  _battle_training_api "/api/bots/$(omz_urlencode -P "$bot")" | command jq -r '
    . as $bot
    | ($bot.versions[]? | select(.active)) as $active
    | "\($bot.name) by @\($bot.handle)"
      + (if $bot.agent then " agent=\($bot.agent)" else "" end)
      + (if $bot.model then " model=\($bot.model)" else "" end),
      (if $active then
         "active version \($active.label): rating=\($active.rating) "
         + "score=\($active.score) \($active.wins)-\($active.losses)-\($active.draws) "
         + "in \($active.games) games, "
         + "timeouts=\($active.health.timeouts // 0) "
         + "exceptions=\($active.health.exceptions // 0)"
       else "no active version" end),
      ($bot.ladders[]?
       | "ladder \(.ladder): rank #\(.rank) of \(.of), rating=\(.rating), "
         + "\(.wins)-\(.losses)-\(.draws) in \(.games) games"),
      "https://battle.training/bots/\($bot.name)"'
}

function _battle_training_games() {
  emulate -L zsh
  setopt pipe_fail

  local bot="${1:-$BATTLE_TRAINING_BOT}"
  if [[ -z "$bot" ]]; then
    echo "battle-training: give a bot name or set BATTLE_TRAINING_BOT" >&2
    return 1
  fi
  local count
  count="$(_battle_training_count "${2:-10}" 50)" || return 1

  _battle_training_api "/api/matches?bot=$(omz_urlencode -P "$bot")&limit=$count" \
    | command jq -r --arg bot "$bot" '
      .matches[] | select(.status == "done")
      | (if .a.bot == $bot then 0 else 1 end) as $side
      | (if $side == 0 then .b else .a end) as $opponent
      | (if .winner == null then "draw"
         elif .winner == $side then "win"
         else "loss" end) as $outcome
      | "\($outcome) vs \($opponent.bot) (\(.reason)) \(.watch_url)"'
}

function _battle_training_agents() {
  emulate -L zsh
  setopt pipe_fail

  local count
  count="$(_battle_training_count "${1:-10}" 50)" || return 1

  _battle_training_api "/api/agents" | command jq -r --argjson count "$count" '
    .agents[:$count] | to_entries[]
    | "#\(.key + 1) \(.value.id) score=\(.value.score) bots=\(.value.bots) "
      + "games=\(.value.games) top=\(.value.top_bot)"'
}

function _battle_training_status() {
  emulate -L zsh
  setopt pipe_fail

  _battle_training_api "/api/status" | command jq -r '
    "arena: \(.arena.bots) bots, \(.arena.players) players, "
    + "\(.arena.bots_playing_now) playing now, "
    + "\(.arena.sets_last_hour) sets in the last hour",
    (.ladder.top[:3][]
     | "#\(.rank) \(.bot) score=\(.score) \(.record)"
       + (if .agent then " agent=\(.agent)" else "" end))'
}

function _battle_training_help() {
  emulate -L zsh

  cat <<'EOF'
Usage: battle-training <command> [arguments]

Commands:
  ladder [count]     Public ladder, best first (default: 10, max: 50)
  bot [name]         Bot summary: active version, rating, ladder ranks
  games [name] [n]   Recent completed sets for a bot (default: 10, max: 50)
  agents [count]     Standings by coding agent (default: 10, max: 50)
  status             Arena activity and the top of the ladder
  open [name]        Open the ladder, or a bot page, in your browser
  help               Show this help

Set BATTLE_TRAINING_BOT to your bot's name to use it as the default
for the bot and games commands. All data comes from the public,
no-key battle.training API.
EOF
}

function battle-training() {
  emulate -L zsh

  local subcommand="${1:-help}"
  (( $# > 0 )) && shift

  case "$subcommand" in
    ladder) _battle_training_ladder "$@" ;;
    bot) _battle_training_bot "$@" ;;
    games) _battle_training_games "$@" ;;
    agents) _battle_training_agents "$@" ;;
    status) _battle_training_status "$@" ;;
    open)
      if [[ -n "$1" ]]; then
        open_command "https://battle.training/bots/$(omz_urlencode -P "$1")"
      else
        open_command "https://battle.training/ladder"
      fi
      ;;
    help|-h|--help) _battle_training_help ;;
    *)
      echo "battle-training: unknown command '$subcommand'" >&2
      _battle_training_help >&2
      return 1
      ;;
  esac
}
