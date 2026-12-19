#!/usr/bin/env bash
# Tuck the agent in. Usage: tuck-in.sh [duration]   e.g. 8h, 20m, 90s (bare number = minutes; >0, at most 1 week)
set -eu

STATE="${A_SLEEP_HOME:-$HOME/.a-sleep}"
dur="${1:-8h}"

num="${dur%[hms]}"
unit="${dur#"$num"}"
MAX_SECS=$(( 7 * 24 * 3600 ))  # a week is plenty of sleep, even for an agent

nope() { echo "a-sleep: $1 (try 8h, 20m, 90s)" >&2; exit 1; }

case "$num" in
  ''|*[!0-9]*) nope "can't parse '$dur' as a bedtime" ;;
esac
case "$unit" in
  h) mult=3600 ;;
  m|'') mult=60 ;;
  s) mult=1 ;;
esac

# Strip leading zeros ("08h" is not octal), then bound the digit count before
# doing arithmetic so a huge number can't overflow into a negative wake time.
num="${num#"${num%%[!0]*}"}"
[ -n "$num" ] || nope "'$dur' is not a nap, that's a blink"
[ "${#num}" -le 9 ] || nope "'$dur' is longer than a week; that's hibernation"
secs=$(( num * mult ))
[ "$secs" -le "$MAX_SECS" ] || nope "'$dur' is longer than a week; that's hibernation"

wake_at=$(( $(date +%s) + secs ))
mkdir -p "$STATE"
echo "$wake_at" > "$STATE/sleeping"
rm -f "$STATE/snooze"

wake_hm=$(date -r "$wake_at" +%H:%M 2>/dev/null || date -d "@$wake_at" +%H:%M)
echo "Tucked in. Alarm set for $wake_hm."
