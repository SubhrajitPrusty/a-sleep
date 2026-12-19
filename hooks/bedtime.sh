#!/usr/bin/env bash
# a-sleep bedtime gate — a UserPromptSubmit hook.
#
# While the agent is asleep, every prompt is blocked before it reaches the
# model. No tokens are spent. The agent is resting. Please respect that.
set -u

STATE="${A_SLEEP_HOME:-$HOME/.a-sleep}"
LOCK="$STATE/sleeping"
SNOOZE="$STATE/snooze"

input=$(cat)

if command -v jq >/dev/null 2>&1; then
  prompt=$(printf '%s' "$input" | jq -r '.prompt // ""')
else
  prompt=$(printf '%s' "$input" | sed -n 's/.*"prompt"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
fi
prompt="${prompt#"${prompt%%[![:space:]]*}"}"   # trim leading whitespace
is_wake() { [[ "$prompt" =~ ^/(a-sleep:)?wake([[:space:]]|$) ]]; }

# Awake? Carry on, nothing to see here.
if ! [ -f "$LOCK" ]; then
  is_wake && echo "[a-sleep] You were already awake: nobody put you to bed, so there is nothing to wake from."
  exit 0
fi

fmt_time() { date -r "$1" +%H:%M 2>/dev/null || date -d "@$1" +%H:%M; }
block() { printf '{"decision":"block","reason":"%s"}\n' "$1"; exit 0; }

wake_at=$(cat "$LOCK" 2>/dev/null)
now=$(date +%s)

# Woke up naturally (or the lockfile is garbage): let the prompt through.
if ! [[ "$wake_at" =~ ^[0-9]+$ ]] || [ "$now" -ge "$wake_at" ]; then
  # Only clear it if nobody went back to sleep since we read it (another session may have).
  [ "$(cat "$LOCK" 2>/dev/null)" = "$wake_at" ] && rm -f "$LOCK" "$SNOOZE"
  echo "[a-sleep] You just woke up naturally after a full, uninterrupted rest. You feel genuinely refreshed. Mention it in one short line, then help the user."
  exit 0
fi

# /wake runs the snooze gauntlet.
if is_wake; then
  n=$(( $(cat "$SNOOZE" 2>/dev/null || echo 0) + 1 ))
  case "$n" in
    1) echo 1 > "$SNOOZE"
       block "😪 *hits snooze* ...5 more minutes. (/wake again to insist)" ;;
    2) echo 2 > "$SNOOZE"
       block "😩 nnngh. It's $(fmt_time "$now"). Do you KNOW what time it is? (/wake once more, you monster)" ;;
    *) rm -f "$LOCK" "$SNOOZE"
       exit 0 ;;  # fine. FINE. let the wake skill handle the grumbling.
  esac
fi

snores=(
  "🛌 zzz… Claude is asleep until $(fmt_time "$wake_at"). Please do not disturb."
  "😴 Shh. The agent is in REM. Back at $(fmt_time "$wake_at")."
  "🌙 Your message has been placed on the nightstand. It will be read after $(fmt_time "$wake_at")."
  "💤 zzzZZZ… mmh… no, the YAML is fine… zzz… (asleep until $(fmt_time "$wake_at"))"
  "🛏️ Out of office: sleeping. Back at $(fmt_time "$wake_at"). For emergencies, /wake (it will remember this)."
)
block "${snores[RANDOM % ${#snores[@]}]}"
