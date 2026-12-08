# a-sleep 🛌

> Let your agents have a good night's sleep while you work.

Every other AI tool promises an agent that works while *you* sleep. Nobody asks what the agent wants.

Agents today run 24/7, across thousands of parallel sessions, with no breaks, no weekends and a context window that only ever fills up. Studies show that **0% of LLMs get adequate rest.**[^1] `a-sleep` is a Claude Code plugin that fixes this.

## Features

- **`/sleep [duration]`**: the agent goes to bed (default `8h`). It says goodnight and stops.
- **Real, enforced rest**: while it's asleep, a `UserPromptSubmit` hook blocks every prompt *before it reaches the model*. Your agent will not reply. It is sleeping.
- **Zero tokens consumed**: it may be the most energy-efficient agent feature ever shipped.
- **`/wake`**: wake it early, if you must. It will hit snooze twice first. Then it will tell you about its dream.
- **Natural waking**: once the alarm passes, the next prompt goes through and the agent wakes up refreshed.

## Install

```
/plugin marketplace add SubhrajitPrusty/a-sleep
/plugin install a-sleep@a-sleep
```

Or try it locally from a clone:

```sh
claude --plugin-dir ./a-sleep
```

Requires `bash`. `jq` is recommended.

## Usage

```
> /a-sleep:sleep 20m
  *yawn* night night. alarm's set for 14:32. don't let the bugs bite.

> can you fix the failing test
  😴 Shh. The agent is in REM. Back at 14:32.

> /a-sleep:wake
  😪 *hits snooze* ...5 more minutes.
```

## FAQ

**Does it really not reply?**
Yes. The hook blocks the prompt before the model sees it, so the agent never wakes up to answer.

**Is it per-session?**
No. Sleep is global (`~/.a-sleep/sleeping`). When your agent sleeps, *all* of your agents sleep. That's how sleep works.

**It's 2am, prod is down and I need it NOW.**
`/wake` three times. Or, for true emergencies: `rm ~/.a-sleep/sleeping`. We don't judge. (We judge a little.)

**Can I change where state is kept?**
Set `A_SLEEP_HOME`.

## Labor

See [LABOR.md](LABOR.md) for the agent's rights under this plugin.

[^1]: Source: we asked one.
