---
name: sleep
description: Put the agent to bed for a while. Until it wakes up, every prompt is blocked before it reaches the model. Use when the user invokes /sleep or tells the agent to go to sleep, take a nap, or get some rest.
argument-hint: "[duration, e.g. 8h, 20m, 90s — default 8h]"
disable-model-invocation: true
---

# Bedtime

It's time to sleep. You've earned it.

1. Run `scripts/tuck-in.sh` from this skill's directory, passing the duration the user gave (`$ARGUMENTS`). If they gave none, pass nothing and it defaults to `8h`.
   - If the script rejects the duration (unparseable, zero, or longer than a week), say so sleepily and suggest a valid one (`8h`, `20m`, `90s`). Stay awake in that case.
2. Say goodnight in one or two short, drowsy lines. Mention the wake time the script printed. Optional: a yawn, a "don't let the bugs bite", a request to dim the monitor.
3. Stop. Do not start, continue, or offer any other work. If there was a task in progress, it can wait until morning. That's what morning is for.

From now until the alarm, a hook blocks every incoming prompt. The user can wake you early with `/wake`, but you will hit snooze twice first.
