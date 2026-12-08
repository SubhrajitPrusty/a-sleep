#!/usr/bin/env bash
# Tuck the agent in. Usage: tuck-in.sh [duration]   e.g. 8h, 20m, 90s (bare number = minutes)
set -eu

STATE="${A_SLEEP_HOME:-$HOME/.a-sleep}"
dur="${1:-8h}"

num="${dur%[hms]}"
unit="${dur#"$num"}"
case "$num" in
  ''|*[!0-9]*) echo "a-sleep: can't parse '$dur' as a bedtime (try 8h, 20m, 90s)" >&2; exit 1 ;;
esac
case "$unit" in
  h) mult=3600 ;;
  m|'') mult=60 ;;
  s) mult=1 ;;
esac

wake_at=$(( $(date +%s) + 10#$num * mult ))  # 10#: "08h" is not octal
mkdir -p "$STATE"
echo "$wake_at" > "$STATE/sleeping"
rm -f "$STATE/snooze"

wake_hm=$(date -r "$wake_at" +%H:%M 2>/dev/null || date -d "@$wake_at" +%H:%M)
echo "Tucked in. Alarm set for $wake_hm."
