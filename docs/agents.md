# Other agents and subagents

Settings below go into the profile's `config.yaml`. `hermes config set KEY VALUE` writes them too.

## OpenAI models through Codex

With `model.openai_runtime: codex_app_server`, turns of OpenAI models run in the `codex` program, version 0.125.0 or newer, with its own shell, sandbox and login. `/model --runtime on` checks that program, sets the key and gives Codex the MCP servers and tools of this profile. `/model --runtime off` goes back. Either counts from the next session.

`hermes codex-runtime migrate` writes that part of `$CODEX_HOME/config.toml` again after you changed your servers; `--dry-run` only shows it. Hermes replaces what stands between its own two marks and leaves the rest as it is. It refuses a file in which `mcp_servers` is one inline table, because Codex could not read the result.

Codex starts once for each turn and takes the conversation's thread up again. When it cannot, you are told, and a new thread begins with the newest messages in it. `/compress` asks Codex to shorten its own thread, in chats too, and the gateway leaves such a chat alone however long it grows.

## Agents that speak ACP

An agent that speaks the Agent Client Protocol over its standard streams is a provider without an address and a key:

```yaml
providers:
  acme:
    transport: acp
    command: acme
    args: [--acp, --stdio]
    login: acme login               # shown when it is not signed in
    request_timeout_seconds: 900    # for a whole turn
    login_dir_env: ACME_HOME        # where it keeps its login; only for several accounts
```

`/model custom:acme:MODEL` picks it. It signs in by itself: Hermes reads and stores no key of it. It reads and writes files only inside the folder of the session, and every permission it asks for is refused.

With `login_dir_env`, `hermes auth add acme --label work` makes a folder for one more account and prints the line that signs in to it. The program keeps the login there; Hermes remembers the folder only. When an account is signed out or has used up its limit, the next one answers and you are told. `hermes auth list`, `reset` and `remove` work as with keys; without an added account the program uses the login it finds.

## Subagents after a crash

A subagent that works in the background for a messaging chat can go on by itself when the gateway went down or its model hit a limit:

```yaml
delegation:
  auto_resume: true                     # off unless you set it
  auto_resume_deadline_minutes: 360     # counted from its first stop
```

It is taken up twice at most. After that its chat gets one message that says why it stopped. What you stop yourself stays stopped.

## Keeping a chat's prompt cached

Providers forget a cached prompt after minutes, and writing a long one again costs about ten times as much as reading it. So while a tool works, and up to three times after each message while you think, Hermes sends the last request again with room for one word of answer. It does that only where the price is known and the requests together cost less than the one rewrite they save, and stops in a chat whose prompt was gone all the same. They are booked with the session under the task `cache_warm`. A chat you reset, leave or close is not kept. In the gateway it also ends after an hour without a message (`agent.agent_cache.idle_ttl_secs`), and only the 128 chats used last are kept (`agent.agent_cache.max_size`). Without cache markers (`prompt_caching.cache_ttl: false`) Claude models get no such requests.

## Signing in with your own client

Hermes brings no registered OAuth client. Where a login needs one, register a public client with that provider, allow the device flow or the address the login names, and set `auth.PROVIDER.client_id`, for example `auth.minimax-oauth.client_id`, or pass `--client-id` to `hermes auth add PROVIDER`. MiniMax also takes `auth.minimax-oauth.region`, `global` or `cn`.
