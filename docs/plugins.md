# Executable Hermes plugins

Place a directory under `$HERMES_HOME/plugins/` with the usual `plugin.yaml` and an executable named `plugin`. Enable its name in `plugins.enabled` in config.yaml. Restart the session to refresh registrations. A category directory uses `category/folder` as its key. A disabled entry wins. Python modules such as `__init__.py`, `handler.py` and `plugin_api.py` cannot be imported by the Blood port. Keep the manifest and port the handlers to this executable interface.

## Protocol

One process per plugin and profile home runs in the plugin directory with PATH, HERMES_HOME, HERMES_PROFILE and, when set, HOME, USER, LOGNAME, SHELL, LANG, LC_ALL, LC_CTYPE, TERM, TZ and TMPDIR. No credential is in that environment. It runs with the user's OS permissions. Only enable code you trust. The first request starts the child. For normal plugins this is registration during session setup. Read UTF-8 JSON-RPC 2.0 lines from stdin until EOF. Flush one compact JSON response line to stdout per request with the same id. Responses are limited to 8 MiB. Send diagnostics to stderr; they are shown with known secrets and credential shapes blanked. Calls to one plugin are serialized. Different plugins can run concurrently. On a crash or timeout the current call fails. The next call may start a fresh child and repeat registration once per session. A failed tool call is never replayed. Session shutdown closes stdin and stops the process group if the child lingers.

| Method | params | result |
| --- | --- | --- |
| `register` | `name` (registry key), `profile_name`, `data_dir`, `settings` (resolved snapshot or null), `env` (the set values of `requires_env` and `optional_env`) | Object with optional registrations described below |
| `hook` | `name`, `payload` (upstream keyword arguments) | Directive, replacement string, or null |
| `tool` | `tool_name`, `args`, `session_id`, `tool_call_id`, `task_id` | A text or an object for the model, or `{"_multimodal":true,"content":[…],"text_summary":…}` with pictures. A list, a number or null is told as a mistake of the plugin |
| `middleware` | `name`, `payload` | Object replacing `args` for tool_request or `request` for llm_request, or null |
| `context_reference` | `prefix`, `value` | JSON value for the reference |
| `command` | `name`, `raw_args` | Reply string, null, a choice request or a settings change |
| `slack_action` | `body`, `action` | null, the adapter already acknowledged the button |
| `command/choice` | `name`, `raw_args`, `choice` | Reply string, null or a settings change |
| `event` | `name`, `payload`, `depth` | Ignored |
| `idle_task` | `name`, `idle_for_seconds`, `last_run_at`, `run_count` | A line that says what was done, or null |
| `cli` | `name`, `args`, `cwd` | The text to print, or an object with `output`, `error` and `code` |

An error reply looks like `{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Missing text"}}`. Process death, invalid responses and timeouts surface as tool errors. A failed pre_tool_call vetoes execution. Other callback failures are logged and skipped. Declare pre_tool_call in provides_hooks so a failed registration also blocks. The default load budget is 10 seconds, tool and command calls get 30 seconds. Hooks use plugins.hook_callback_timeout (default 30 seconds, hard ceiling 600 seconds even when set to zero). A timed-out hook is suppressed for 60 seconds. A suppressed pre_tool_call still blocks.

Tool entries have name, description and parameters (JSON Schema). `toolset` names the group the user turns on and off together; without it the tool belongs to a toolset named after the plugin. `default_platforms` lists the platforms the toolset is on for by itself, and a toolset with one tool that leaves it out is on everywhere. A toolset stays on until the user leaves it out of a saved list (`platform_toolsets`), names it in `agent.disabled_toolsets` or starts with `--toolsets` and does not name it; `spotify`, `a2a` and the other toolsets that are off by default have to be named. The model finds these tools with `tool_search`. A built-in replacement requires both override and plugins.entries.KEY.allow_tool_override. Command entries support description, args_hint, argument_mode (options, text, mixed) and busy_policy (dispatch). See [the hook fields](port/extensions.md#41-hook-names-and-payload-fields) for the full event list. A pre_tool_call handler can return `{"action":"modify","args":{"limit":5}}` to merge arguments, `{"action":"approve","message":"Proceed?"}` to request confirmation, or a block with a message. All callbacks run in order. A block takes priority over approval.

A slash command can ask one question by returning `{"ask_choice":{"question":"Which mode?","choices":["Skip",{"value":"fast","label":"Quick","description":"No preview"}]}}`. The host presents the choices through the current chat surface. It sends a single `command/choice` request with the original arguments and the selected value. A typed label or value works regardless of case. Cancellation, an unmatched answer or an unavailable prompt produces JSON null.

### Asking Hermes

While a plugin works on a request, it can ask Hermes for something. It writes a request of its own to stdout, `{"jsonrpc":"2.0","id":"q1","method":"ctx.get_config","params":{"key":"tone"}}`, and reads one line from stdin: the answer with the same id, a `result` or an `error` with a message. Then it goes on, or asks again. Its answer to Hermes' own request comes last. The time Hermes takes for an answer does not count against the plugin's limit. A question outside a request, or during `register`, gets an error.

Every answer is about the plugin that asks and the conversation it works for.

| Method | params | result |
| --- | --- | --- |
| `ctx.llm.complete` | `messages`, optional `max_tokens`, `temperature`, `timeout`, `purpose`, `provider`, `model`, `profile`, `agent_id`, `task` | `text`, `provider`, `model`, `usage`, `agent_id`, `audit` |
| `ctx.llm.complete_structured` | `instructions`, `input` (blocks `text` and `image` with `url` or base64 `data` and `mime_type`), optional `json_schema`, `schema_name`, `json_mode`, `system_prompt` and the options above | The same with `parsed` and `content_type` (`json` or `text`) |
| `ctx.call_mcp` | `server`, `tool`, `arguments`, `timeout` in seconds (1 to 600, default 30) | `ok` with `result` or `error`, `structuredContent`, `truncated` |
| `ctx.call_tool` | `name`, `args` | What the tool answered |
| `ctx.secret`, `ctx.set_secret`, `ctx.delete_secret` | `name`, `value` | The value or null |
| `ctx.get_config`, `ctx.set_config` | `key`, `default` or `value` | The setting, or null |
| `ctx.facts` | | `profile_name`, `process_role`, `session_id`, `session_cwd`, `session_surface`, `session_source`, `turn_origin`, `in_delegated_child`, `fork_origin` |
| `ctx.inventory`, `ctx.has_capability` | `capability` | Installed plugins and tools; true or false |
| `ctx.redact_text`, `ctx.tool_interrupted` | `text` | The text without secrets; whether the turn was stopped |
| `ctx.current_cron_execution` | | In the run of a scheduled job `job_id`, `job_name`, `execution_id`, `source`, `scheduled_instant`, `started_at`, `profile`; else null |
| `ctx.cron_delivery_platforms` | `job_id` (without it the job that runs) | The platforms a job's output goes to, or null. Never a chat |
| `ctx.cron_agent_scheduling_allowed` | | True when `cron.allow_agent_scheduling` is on |
| `ctx.cron_ensure_named_job` | `name`, `prompt`, `schedule`, `repeat`, `deliver`, `enabled_toolsets` | The job with this name, made when there is none |
| `ctx.ask_choice` | `question`, `choices` | The value picked, or null. Only in a slash command |
| `ctx.request_approval` | `action`, `reason`, `rule_key` | True for a yes to this one act. Only in a tool call |
| `ctx.emit` | `event`, `payload` | How many plugins hear of it |
| `ctx.broadcast_event` | `event`, `payload` | `null`. Every open window gets the event `plugin.<your key>.<event>` |
| `ctx.emit_to_session` | `session_id`, `event`, `payload` | `true` when a window shows that session and got it |
| `ctx.request_client` | `session_id`, `name`, `payload`, `timeout` in seconds (up to 600, default 60) | `ok` with `value`, or `ok: false` with `reason` (`unanswered` or `failed`) and `error`. Asks the plugin's own half in a window that shows the session, one window after another |
| `ctx.session_viewers`, `ctx.active_clients` | | The windows that show the conversation, or all that are connected: `name`, `kind`, `idle_seconds`, `basis`, `can_alert`, `connection_id`. Null is unknown. Empty for a subagent |
| `ctx.post_message`, `ctx.edit_message` | `text`, `message_id` | `ok` with `message_id`, or `error` and `detail` |
| `ctx.inject_message` | `content`, `role`, `session_key` | True when the message is in line for the conversation of the call, or the one with that key. In a window it starts at once when nothing runs there |

What the user decides under `plugins.entries.KEY` in config.yaml:

* `llm.allow_provider_override`, `llm.allow_model_override`, `llm.allow_agent_id_override`, `llm.allow_profile_override` and `llm.allow_task_override` each open one wish of `ctx.llm`. `llm.allowed_providers` and `llm.allowed_models` narrow the first two. A plugin may always use a `task` it registered in `auxiliary_tasks`.
* `mcp_allowlist` names the MCP servers the plugin may call. Without it there is none.
* `allow_gateway_injection: true` lets the plugin start a turn in a chat of the gateway. The text waits behind the chat's running turn and is never read as a command.

`ctx.call_tool` runs a tool with the same checks and questions as a call of the model, and only a tool this conversation offers, those behind `tool_search` included. A plugin cannot call its own tools that way, and its own hooks are not asked about such a call, because it is waiting for the answer. `ctx.post_message` writes to the chat or window the plugin works for. An edit replaces the message where the platform can; where it cannot, a new message is sent and the answer says `edited: false, fallback: true`. The keys `delivered` and `edit_error` of upstream are left out.

Work of its own a plugin starts in its own process; nothing has to be registered for it. When Hermes ends, or the plugin is switched off, stdin reaches its end: clean up then and leave.

Not available yet: `side_question`, `fork_session` and `post_card`.

### Keys and other environment values

A manifest names the variables a plugin needs in `requires_env` and `optional_env`, as plain names or `{name, description, url, secret}`. `register` hands the plugin the ones that are set, read from the profile's `.env` and then the host's environment, in `env`. Read them there, not from the process environment. A plugin gets every name it declares, so look at that list before you enable it. Values of secret names are blanked as `***` in everything the plugin returns. `plugins install` asks for the required ones that are missing.

### Registration fields

Each plugin receives its own settings. For each key, `plugins.entries.KEY.settings` takes precedence over `plugins.entries.KEY.config`, then `plugins.KEY`, then the plugin’s own legacy section declared by `legacy_config_key`. A command may return `{"set_config":{"key":"retry.count","value":3},"reply":"Saved"}`. The host validates every segment and locks the profile configuration while it writes the change to this plugin’s settings. The roots model, plugins, security and settings are reserved. Managed installations reject writes. A command may also return `{"set_secret":{"name":"MY_TOKEN","value":"..."},"reply":"Saved"}` or `{"delete_secret":{"name":"MY_TOKEN"}}`. The name has to be in the plugin’s `requires_env` or `optional_env`; reserved runtime variables, names Hermes or a provider reads, and names another installed plugin requires are refused. Use the interactive `plugins config NAME` editor for secret fields and required environment variables. These go to the profile’s .env file. Restart the session after editing configuration.

The following fields in the registration result are optional.

* `slack_actions` lists exact Slack button IDs or regular expressions. For example, `["pick",{"pattern":"^inbox_"}]` matches the button named `pick` and IDs starting with `inbox_`. The Slack adapter checks the user before handing the click to the first matching registration. IDs starting with `hermes_` stay with the adapter. The plugin receives the original Slack body and the selected action. Treat these as private. A failure or a three-second timeout ends that callback.
* `hook_fields` maps hook names to arrays of accepted payload fields. For example, `{"pre_tool_call":["tool_name","args"]}` filters out fields added in later versions. Omit a hook from this map to receive its entire payload. Hermes redacts sensitive request and response keys and limits each API payload to `HERMES_PLUGIN_PAYLOAD_MAX_CHARS` (default 50,000, minimum 1,000).
* `on_stream_start`, `on_stream_delta` (`delta`, `kind`), `on_stream_end` (`final_text`, `finished`, `error`) and `on_interim_message` come from behind a line while the model goes on. Pieces that wait for a slow plugin come as one, and when 64 wait the oldest is dropped. The model's thoughts (`kind: reasoning`) come only with `plugins.stream_reasoning_deltas: true`.
* `subscriptions` lists events of other plugins, `PLUGIN:EVENT`. The plugin gets each as the method `event`. An event a plugin emits in answer to one counts one level deeper; at the eighth it ends. At most 64 events wait.
* `auxiliary_tasks` lists `{"key":"summary"}` entries. The plugin may name the key as `task` in `ctx.llm`, and the user can give it a model of its own under `auxiliary.KEY` in config.yaml. An entry may bring `defaults` (`provider`, `model`, `timeout` and so on), which lie under what the user set, and `inherit_from`, the key of another task whose settings count where this one has none. From a task of Hermes itself the provider, the address and the key come along only with `llm.allow_task_override`.
* `automation_blueprints` lists jobs the user can fill in with `/blueprint`, as `{key, title, description, category, schedule_template, prompt_template, slots, deliver_default, skills, tags}`. A slot is `{name, type, label, default, options, optional, help, strict}`. They appear as `PLUGIN:KEY`. One that does not fit is named on stderr and left out. Nothing is scheduled before the user fills it in.
* `rpc_methods` lists names of methods for the plugin's own half in a window. A client calls `plugin.PLUGIN.NAME`; the plugin gets the method `rpc` with `name`, `params` and `session_id` (or null) and answers with any JSON value, or an error whose message the client sees. Any client the user signed in can call them. A plugin works on one request at a time, so a window must not call back while it answers `ctx.request_client`.
* `cli_commands` lists `{"name":"site","description":"…"}` entries, each a `hermes site …` of its own. Hermes hands every word after the name to the method `cli`, `--help` too, prints `output` and `error` and ends with `code`. A command has ten minutes. A name of Hermes itself cannot be taken, and the first plugin keeps a name that two ask for.
* `idle_tasks` lists `{"name":"tidy","interval_hours":24,"min_idle_hours":2,"first_run":"defer"}` entries: work of the plugin's own that belongs to no conversation. The gateway runs each at most once per interval, an hour at the least, in a process of its own that is told `register` first. The first run comes one interval after the task was first seen, or at once with `"first_run":"immediate"`. A gateway does not count its idle time, so there the interval alone decides. A task has an hour; keep it short and safe to repeat, because a gateway that stops cuts it and runs it again later. `hermes plugins idle-tasks` lists the tasks, `--pause TASK` and `--resume TASK` stop and restart one.
* `redaction_patterns` lists regular expressions for keys Hermes does not know. Each starts with at least two literal characters. Hermes hides what they match wherever it hides keys. A pattern can only add to that.
* `skills` lists objects with a `name` and an optional `path` inside the plugin directory. Use letters, digits, hyphens and underscores in names. The default path is `skills/NAME/SKILL.md`. The loader reads the file in place as `PLUGIN:NAME`.
* `middleware` lists request handlers. Each receives the current and original arguments or request, `middleware_schema_version` set to `hermes.middleware.v1`, and a trace. Return a complete replacement object under the corresponding key. Optional `source`, `name` and `reason` fields describe the change. The tool chain runs before pre_tool_call. Execution middleware is not yet dispatched.
* `system_prompt_sections` contains objects with `id`, `content`, optional `max_chars`, and position `after_memory`. They stand after the memory in the system prompt of a new conversation, and stay as they are for as long as it lasts: later words of the plugin are for new conversations. The shared budget defaults to the larger of 8,000 characters and the context file limit. Set `plugins.system_prompt_sections_max_chars` to override it. Long sections spill to `cache/spillover` under the profile home.
* `context_references` lists prefixes handled by `rt.reference(prefix, value)`. Built-in prefixes diff, staged, file, folder, git and url are reserved. What a person types as `@prefix:value` in the terminal, the full-screen interface, a window or a chat is looked up before the turn and stands below the message as attached context. Requests of the API server, scheduled jobs, editors over ACP and other agents are not looked up.
* `context_engine` is a name. The first registration owns the engine slot. `approval_transports` lists lowercase names up to 64 characters, starting with a letter or digit and allowing hyphens and underscores. The name builtin is reserved. How an engine is asked is told under "Context engines" below.

### Approval transports

`security.approval.transport: NAME` sends every question about a dangerous command or tool call to the plugin that registered `NAME`, in place of the built-in prompt. The plugin only shows the question and reports the answer. It decides nothing about what needs approval.

Hermes calls `approval_present` with `schema_version` 1, `request_id`, `digest`, `command`, `description`, `pattern_key`, `pattern_keys`, `surface`, `timeout_seconds` and `allowed_choices`. Secrets are already masked. Every reply repeats `request_id` and `digest`:

* `{"request_id":…,"digest":…,"pending":true}` while the person has not answered. Hermes then calls `approval_poll` with the `request_id` about five times a second.
* `{"request_id":…,"digest":…,"choice":"once"}` with one of `allowed_choices`.

Answer each call within ten seconds. When the time is up or the turn is stopped, Hermes calls `approval_withdraw` with the `request_id`, so that the plugin can take the question down.

A missing plugin, an error, a reply to another question or a choice that was not on offer counts as a no. The built-in prompt takes over only with `security.approval.transport_fallback: builtin`.

## Example

Save this as `plugins/echo/plugin.yaml` under the profile home.

```yaml
name: echo
description: Echo text and reject the word blocked.
version: "1.0"
provides_tools: [echo_text]
provides_hooks: [pre_tool_call]
```

Save the following as `plugins/echo/plugin`, make it executable with `chmod +x`, and add `echo` to `plugins.enabled`. It needs a POSIX shell and jq. Call echo_text with `{"text":"hello"}` or try the slash command `/say-hi world`. The guard vetoes the text `blocked`.

```sh
#!/bin/sh
exec jq --unbuffered -c '
  {jsonrpc:"2.0", id} +
  (if .method == "register" then
     {result:{
       hooks:["pre_tool_call"],
       commands:[{name:"Say Hi",args_hint:"<name>",busy_policy:"dispatch"}],
       tools:[{name:"echo_text",description:"Echo text",
               parameters:{type:"object",properties:{text:{type:"string"}},required:["text"]}}]
     }}
   elif .method == "hook" then
     {result:(if .params.payload.tool_name == "echo_text" and .params.payload.args.text == "blocked"
              then {action:"block",message:"Denied by echo"} else null end)}
   elif .method == "tool" then {result:{text:.params.args.text}}
   elif .method == "command" then {result:("Hello " + .params.raw_args)}
   else {error:{code:-32601,message:"Method not found"}} end)'
```

Some of upstream’s hooks, and the `tool_execution`, `llm_request` and `llm_execution` middleware, are not fired by this program yet. A plugin that registers one is told at start.

## Providers

Use `kind: exclusive` in plugin.yaml. Hermes selects the directory by memory.provider, context.engine, or the secret store name supplied by the caller. Bundled providers take precedence. The built-in defaults are empty, compressor and local respectively. The `provider` method receives `{kind,name,method,args}` with kind memory, context_engine or secret_store. For example, an external memory provider receives its prefetch request with method `prefetch`. Return the requested method's JSON result. A failed secret store selection is an error and must never fall back to local files.

## Host integration

Provide `hermes.plugins.Session` around loading and the entire session, including teardown. Call `hermes.plugins.load(profile, repo, config, builtins)` once per session with an absolute repository root, merged JSON settings, and the complete lists of reserved tool and command names. Set profile.accept_hooks from `--accept-hooks` and profile.interactive only when a person can answer a startup prompt. Use `Live(rt)` for hermes.core.Hooks and route plugin tool names to `PluginTools(rt)`. The registry calls `hermes.core.before_tool` once for every tool and passes the returned arguments on success. Loop observers use `Hooks.invoke`. Check `Hooks.has("transform_llm_output")` before streaming to a platform that cannot replace text. `HeldStage(rt)` over the host's `hermes.core.Stage` keeps the text back while a plugin's register reply has `hold_stream: true`; if that plugin's `transform_llm_output` then fails, the user gets a fixed notice instead of the reply. Use `rt.command` and `rt.run_command` for slash commands with the current `Front`. Call `rt.add_skills(mut skills)` for the session’s skill profile and pass `rt.portable` server declarations to the MCP loader. Bundled platforms register on demand when the host calls `rt.require_platform(key, config, builtins)` before first use.

Lay `HostCalls(rt, env, seat, desk)` over `Session` where a plugin may ask Hermes, with the conversation in `seat` and `errands()` as the desk of the turn. `HostSide` is what the program itself has to do for that: MCP servers, other model providers, messages. Lay `NestedTools(rt, desk)` over the tool registry, so that the tools a plugin calls go through it.

### Background hooks

Provide a profile-scoped environment when loading the runtime. Pass known secret and vault values in `profile.redactions` and provide the host's `hermes.core.CommandGuard` redactor. Set `profile.safe_worker` for restricted workers. Webhook delivery uses `http.Client`. The client must allow the intended destinations.

Run the turn loop inside `hermes.plugins.with_workers(|| { … })` with `std.tasks.Tasks` and the session provided. This starts one outbound worker, one worker for shell hooks marked `async_rewake` and one that brings the events of plugins to each other. They stop when the scope closes. An outbound delivery queued at shutdown can be lost. An exit code of 2 wakes the session whose turn fired the hook: ask `hermes.plugins.hook_news(session_id)` while that session rests and start a turn with the text it gives. The gateway, the chat and the app do so. `TurnHooks` starts the count of wakes again when a person writes.

A hook marked `async_rewake` waits once for each session, and for `post_tool_call` once for each edited file. Its next firing takes the place of the waiting run, which gets SIGTERM and two seconds to hand back what it holds. At most 64 runs wait at a time. A result about a file that was edited again since says so. After `max_consecutive_wakes` (20) wakes without a message from you, the wake asks the model to check with you, and the hook rests until you answer. `display.background_process_notifications: off` does not silence these wakes. A one-shot run (`-z`) ends without waiting for its hooks, and `/new` leaves a waiting hook running, but what it finds no longer starts a turn.

### Plugin management

Wire `hermes.plugins.run(profile, repo, args)` to the arguments after `hermes plugins`. Print the returned text and surface failures as command errors. It uses the profile's config and an HTTP client. For offline callers, `manage(profile, repo, config, args)` handles install, update by name, list and remove with structured results and an existing catalog cache. It never writes config.yaml. Set `profile.interactive` only with a real `hermes.core.Front` for confirmations.

Catalog refresh tries the assets feed and then the docs mirror. A cached catalog is fresh for six hours. The live command can use cached pins for up to 24 hours after a failed refresh. Cached removals persist. A named catalog update moves to the reviewed SHA. Direct installs pinned with `--ref` require another explicit SHA to move. A catalog plugin installed with `--ref` stays where it is until you name it in `plugins update NAME`.

`plugins update` without a name lists what has an update and asks once; `--yes` answers for a script. A failure does not stop the others. An update from the catalog that brings new tools, hooks, middleware, sign-ins, required variables, MCP servers or a Desktop half asks first, unless the plugin is an official one in use. A new capability always asks. Without a terminal such an update is left alone. For a Git source of your own, `plugins update NAME` tells what is new and goes on.

The gateway checks once a day and applies updates that need no decision, one after the other. What it finds is in its log and in `logs/update_receipts`. What it updated, and once for each version what waits for you, is told in the next turn you see. `plugins.auto_update_check_hours` sets the hours (0 turns the check off), `plugins auto-update off` only names the updates. New code loads in new sessions; restart the gateway for its own.

Git runs noninteractively without personal configuration. Install and update scan the staged checkout before publication. A caution verdict needs confirmation or `--force`. A dangerous verdict always stops installation. Install records live in `plugins/.install-metadata.json`. Replacements and removals preserve the previous directory under `plugins-backup`. Reinstalls from the same Git source carry local untracked and ignored files into the new checkout. Edited tracked files are also saved separately under `plugins-backup/<name>-<revision prefix>` for manual reapplication.

`plugins pack install FILE` installs a set of plugins from a `hermes-pack.yaml`, a local file or an https address of at most 1 MiB:

```yaml
name: voice
version: 1.0.0
author: someone
description: Speaks and listens.
plugins:
- {repo: owner/tts-plugin, ref: 0123456789abcdef0123456789abcdef01234567}
- {name: catalog-name, ref: 89abcdef0123456789abcdef0123456789abcdef}
config:
  tts-plugin: {settings: {voice: calm}}
skills: [owner/skill]
```

Every `ref` is a full commit. `plugins pack show FILE` prints what the pack would install and changes nothing. An install prints the same and needs a yes in a terminal; there is no `--yes`. Then each plugin goes through the scan and asks for its own capabilities, as if you had installed it alone. One that fails does not stop the others, and the command ends with an error. `config` only fills settings you have not set. A pack with a secret, a grant or an `mcp_allowlist` in `config` is refused. Skills are listed, not installed. `plugins pack export [--enabled-only] [--name NAME]` prints the pack of what you have installed; a plugin without a Git source becomes a comment.

Use `plugins doctor PATH` on a trusted executable plugin to probe registration. `plugins manifest PATH --check` compares the declared tools and hooks with the registration response. Omit `--check` to update the YAML. These commands and executable validation run plugin code. Validation covers the executable protocol, required manifest fields and the scanner. Python SDK inspection, dependency installation, and live gateway reload are unavailable. Plugin pack installs require interactive confirmation. Enabling a plugin asks separately for the declared capabilities. Noninteractive activation grants no new capabilities unless you explicitly pass `--allow-tool-override`.

## Hooks of the gateway

A folder `hooks/NAME/` in the profile home holds a `HOOK.yaml` and an executable `plugin`:

```yaml
name: watch
description: Writes down who asked what
events: ["agent:end", "command:*"]
```

The program speaks the protocol above. Each event comes as the method `hook` with `name` and `payload`. Upstream's `handler.py` is Python and is skipped with a line that says so. The gateway names every hook it loaded or skipped on its own output, never in a chat.

| Event | Payload |
| --- | --- |
| `gateway:startup` | `platforms` |
| `session:start`, `session:end`, `session:reset` | `platform`, `user_id`, `session_key`, and `session_id` where there is one |
| `agent:start` | `platform`, `user_id`, `chat_id`, `thread_id`, `chat_type`, `session_id`, `message` (500 characters) |
| `agent:step` | `platform`, `user_id`, `session_id`, `iteration`, and `tool_names` and `tools` of the round before. Once each time the model is asked |
| `agent:end` | as `agent:start`, with `response` (500 characters), `model` and `provider` |
| `command:NAME` | `platform`, `user_id`, `command`, `raw_command`, `args`, `raw_args` |

`session:*` stands for all events of a kind, a bare `session` for none. Each profile has its own folder and its hooks hear of that profile only.

Only `command:` events wait for the answer, ten seconds at most. The first that says `{"decision": "deny"}`, `"handled"` or `"rewrite"` with a `command_name` counts. All others go through one line in the order they happened, and no chat waits for them. A hook that fails or hangs is named on the output and the next one goes on; after a timeout it is left alone for a minute. When 64 events wait, new ones are dropped with a line that says so. A gateway that ends gives the rest five seconds.

## Messaging platforms

A plugin can bring a chat service Hermes does not know. Its manifest says so, and the gateway reads that without starting anything:

```yaml
name: parrot-platform
kind: platform
label: Parrot
requires_env: [{name: PARROT_TOKEN, secret: true}]
platform:
  name: parrot                       # default: the plugin's name without -platform
  can: [edit, delete, typing, files, buttons, threads, react]   # leave out what it cannot do
  max_message_length: 2000           # longer answers arrive in parts
  hint: No Markdown here.            # the model reads this in chats of the platform
  display_tier: medium               # high, medium, low or minimal
  pii_safe: true                     # with privacy.redact_pii, names and numbers of people leave the prompt
  target: '(#[a-z]+)(?:/(.+))?'      # how a place is written after "parrot:", chat and thread; default chat:thread
  allowed_users_env: PARROT_ALLOWED_USERS
  allow_all_env: PARROT_ALLOW_ALL_USERS
  cron_deliver_env_var: PARROT_HOME_CHANNEL
```

The name is a word of small letters, digits and `_`, and never that of a platform Hermes ships. The last three lines show the defaults. Enable the plugin in `plugins.enabled`. The platform is on once every variable of `requires_env` is set; `platforms.parrot.enabled` in config.yaml overrules that. Everything else under `platforms.parrot` reaches the plugin as its settings. From then on `/sethome`, `hermes send --to parrot:#nest`, scheduled jobs, pairing, `platform_hints`, `display.platforms` and the lists of people work as on every other platform.

For a platform the gateway starts the program a second time, beside the process that serves its tools and hooks, so that a chat never waits for a tool. That process hears no `register`. It is asked:

| Method | params | result |
| --- | --- | --- |
| `platform/open` | `name`, `data_dir`, `profile_name`, `settings`, `env`, `listen` | `{"account":"polly"}` once it is connected, within a minute. With `listen: false` (`hermes send`) only messages go out; do not fetch any |
| `platform/send` | `chat_id`, `chat_type`, `thread_id`, `reply_to`, `text`, `notify`, `status` | `{"id":"…"}` or `{"ids":[…]}` |
| `platform/edit` | the place, `message_id`, `text`, `final` | anything |
| `platform/delete` | the place, `message_id` | anything |
| `platform/files` | the place, `files` with `path` or `url`, `kind`, `caption`, `name` | `{"ids":[…]}` |
| `platform/ask` | the place, `kind`, `id`, `text`, `buttons` with `label`, `value`, `style` | `{"ids":[…]}` |
| `platform/settle` | the place, `id`, `token`, `message_id`, `toast`, `text` | anything. `text` replaces the question; without it the question stays |
| `platform/thread` | `chat_id`, `name` | `{"id":"…"}` |
| `platform/typing`, `platform/react` | the place; `message_id` and `outcome` | nothing: these have no `id` and want no answer |

A refusal is a JSON-RPC error. `data.kind` says what it was: `too_long`, `bad_format`, `forbidden`, `not_found`, `rate_limited` (with `retry_after_ms`), `transient` when the message surely did not arrive, `uncertain` when nobody knows. Hermes repeats only what surely did not arrive. For `platform/open`, `data.retryable: false` keeps the platform off until the gateway starts again. An answer may take thirty seconds, files ten minutes. Hermes sends the next question without waiting for the answer to the one before, so match answers by `id`.

The plugin writes what happens there whenever it comes, also while a question is open:

```json
{"jsonrpc":"2.0","id":1,"method":"platform.message","params":{"chat_id":"#nest","chat_type":"dm","user_id":"7","user_name":"Ann","message_id":"m1","text":"hello"}}
{"jsonrpc":"2.0","id":2,"method":"platform.pressed","params":{"chat_id":"#nest","user_id":"7","kind":"approval","id":"q1","value":"once","token":"…"}}
```

`chat_id` and `user_id` are required. `chat_type` is `dm`, `group`, `channel`, `thread` or `forum`, and `group` without a word about it. A message may also have `thread_id`, `chat_name`, `chat_topic`, `scope_id`, `is_bot`, `sent_at_ms`, `addressed` (whether the bot was meant), `reply` (`message_id`, `text`, `user_id`, `user_name`, `own`) and `files` (`path`, `name`, `mime`, `kind: voice`). Hermes answers a line with an `id` as soon as the message is safely in line; mark it as read then, not before. A `message_id` that comes again within five minutes is dropped.

The plugin does not decide who may write. It names the sender, and the gateway's lists and pairings decide as on every platform; a word like `admitted` or another platform's name changes nothing. Files of people who may not write are not read. Secret values are blanked in everything the plugin hands in or writes to stderr. When the program ends the gateway starts it again, later each time. To stop, Hermes closes stdin and ends what is left after a second.

## The kanban board in the dashboard

The board is a plugin in upstream and part of this program. Its requests are below `/api/plugins/kanban/`, its news come over the WebSocket `/api/plugins/kanban/events`. Both need the sign-in of the dashboard, like every other route there.

**All profiles of an installation share the same boards.** Whoever may sign in to the dashboard sees and changes every card, whichever profile made it, as in upstream. `profile` in the address of a request picks only whose settings, home channels and `plugins.disabled` count. A profile that lists `kanban` in `plugins.disabled` answers 404 and closes the socket with 1008. To keep work apart use boards of their own, or an installation of its own (`HERMES_KANBAN_HOME`).

## Context engines

A context engine decides when a long conversation is made shorter, and how. `context.engine: NAME` in config.yaml chooses it: a plugin that is on and registers `context_engine: "NAME"`, or the folder `plugins/NAME/` with `kind: exclusive` in its `plugin.yaml`, which needs no other switch. Without one the built-in compressor does this.

It starts with `register` like every plugin and may bring tools there, best in the toolset `context_engine`. Everything else is the method `provider` with `{kind: "context_engine", name, session_id, method, args}`. One process serves all conversations. All `args` hold `prompt_tokens` (counted by the model's provider for the last request, 0 before the first), `context_length`, `model` and `provider`.

| `method` | more `args` | result |
| --- | --- | --- |
| `should_compress` | `message_count` | `true` or `false`. Asked before every request, so answer at once; ten seconds at most |
| `compress` | `messages`, `force` (the provider refused the request as too large), `memory_context` (what the memory provider wants kept) | The messages to go on with. Five minutes at most; the user may stop it |

The system prompt stays as it was, whatever comes back. The rest needs a message of the user, and every tool call its result. An engine that fails, or returns something else, is named to the user, and the built-in compressor does that one. An engine that returns nothing shorter is not asked again in the same turn. `compression.enabled: false` turns engines off too. `/compress` uses the built-in compressor.

## Memory providers

A plugin with `kind: exclusive` in its `plugin.yaml` can be the external memory of a profile. It lies in `plugins/NAME/` and is chosen with `memory.provider: NAME` in config.yaml or `hermes memory setup NAME`. It gets the text of the conversation, so it is started only when it is chosen, and only one is. `plugins.disabled` turns it off.

It starts with `register` like every plugin and may register commands, skills and hooks. Everything else is the method `provider` with `{kind: "memory", name, session_id, method, args}`. One process serves all conversations of the profile, told apart by `session_id`. It is an empty text for calls about no conversation.

| `method` | `args` | result |
| --- | --- | --- |
| `is_available` | `{}` | `true` when it can work. Look at settings only, no network |
| `unavailable_reason` | `{}` | A sentence for the user |
| `get_config_schema` | `{}` | The fields `hermes memory setup` and the dashboard ask for: `key`, `label`, `description`, `type` (`text`, `boolean`, `integer`, `number`), `choices`, `default`, `required`, `minimum`, `maximum`, `when` (`{other: value}`), `url`. With `secret: true` and `env_var` the answer goes to the profile's `.env` and never to this process |
| `save_config` | `values`, `hermes_home` | Ignored. Keep the values in `hermes_home/NAME.json` or `hermes_home/NAME/config.json`, where Hermes looks to fill the form again. An error is shown to the user. Without this method Hermes keeps them under `memory.NAME` in config.yaml |
| `system_prompt_block` | `{}` | Text that never changes, for the system prompt |
| `get_tool_schemas` | `{}` | List of `{name, description, parameters}`. They belong to the toolset `memory` |
| `initialize` | `session_id`, `hermes_home`, `platform`, `agent_context` (`primary` or `cron`), `resumed`, `message_count` | Ignored. Comes once for a conversation, and again after a failure |
| `on_turn_start` | `turn_number`, `message`, `previous_message`, `model`, `author_id`, `author_name`, `author_is_bot` | Ignored |
| `prefetch` | `query`, `session_id` | What it recalls, as text. Not asked for a greeting or a thank-you |
| `sync_turn` | `user_content`, `assistant_content`, `session_id`, `messages` | Ignored. Not sent for a turn that was stopped or failed |
| `queue_prefetch` | `query`, `session_id` | Ignored |
| `handle_tool_call` | `tool_name`, `args`, `session_id`, `hermes_home`, `agent_identity` | JSON as text |
| `on_memory_write` | `action` (`add`, `replace`, `remove`), `target`, `content`, `metadata` | Ignored. The built-in memory saved a note |
| `on_delegation` | `task`, `result`, `child_session_id` | Ignored |
| `on_session_end` | `messages` | Ignored. A chat of the gateway ended for good |
| `on_session_switch` | `new_session_id`, `parent_session_id`, `reset`, `rewound`, `reason` | Ignored. Comes after `initialize` for a branch, with the session it was taken from; before the next turn with `rewound` when the user took turns back; and with both ids the same and `reason: "compression"` when older turns became a summary. `/new` starts with `initialize` |
| `on_pre_compress` | `messages` | What a summary of these messages should keep, as text, or nothing |
| `shutdown` | `{}` | Ignored. Hermes ends |

`external_dependencies` in the manifest names programs it needs: a list of `{name, check, install}`, each a shell line. The dashboard runs them when the user presses Setup, `check` also when it shows the provider.

The user waits for `initialize`, `on_turn_start` and `prefetch`, eight seconds each at most. When one fails or takes longer, the turn goes on without the provider, the user is told once, and nobody asks it for a minute. The calls after a turn wait in a line behind the answer. Known secrets and the provider's own key are blanked in everything it is sent.

During `initialize`, `on_turn_start` and `prefetch` the provider may call `ctx.rewrite_memory_query` with `{message}`. The model of `auxiliary.memory_query_rewrite` makes one question about the user of it, such as "Which tea does the user prefer?". The answer is an empty text when it cannot. Search with the message itself then.
