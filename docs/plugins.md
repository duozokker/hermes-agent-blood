# Executable Hermes plugins

Place a directory under `$HERMES_HOME/plugins/` with the usual `plugin.yaml` and an executable named `plugin`. Enable its name in `plugins.enabled` in config.yaml. Restart the session to refresh registrations. A category directory uses `category/folder` as its key. A disabled entry wins. Python modules such as `__init__.py`, `handler.py` and `plugin_api.py` cannot be imported by the Blood port. Keep the manifest and port the handlers to this executable interface.

## Protocol

One process per plugin and profile home runs in the plugin directory with PATH, HERMES_HOME, HERMES_PROFILE and, when set, HOME, USER, LOGNAME, SHELL, LANG, LC_ALL, LC_CTYPE, TERM, TZ and TMPDIR. No credential is in that environment. It runs with the user's OS permissions. Only enable code you trust. The first request starts the child. For normal plugins this is registration during session setup. Read UTF-8 JSON-RPC 2.0 lines from stdin until EOF. Flush one compact JSON response line to stdout per request with the same id. Responses are limited to 8 MiB. Send diagnostics to stderr; they are shown with known secrets and credential shapes blanked. Calls to one plugin are serialized. Different plugins can run concurrently. On a crash or timeout the current call fails. The next call may start a fresh child and repeat registration once per session. A failed tool call is never replayed. Session shutdown closes stdin and stops the process group if the child lingers.

| Method | params | result |
| --- | --- | --- |
| `register` | `name` (registry key), `profile_name`, `data_dir`, `settings` (resolved snapshot or null), `env` (the set values of `requires_env` and `optional_env`) | Object with optional registrations described below |
| `hook` | `name`, `payload` (upstream keyword arguments) | Directive, replacement string, or null |
| `tool` | `tool_name`, `args`, `session_id`, `tool_call_id`, `task_id` | JSON value returned to the model |
| `middleware` | `name`, `payload` | Object replacing `args` for tool_request or `request` for llm_request, or null |
| `context_reference` | `prefix`, `value` | JSON value for the reference |
| `command` | `name`, `raw_args` | Reply string, null, a choice request or a settings change |
| `slack_action` | `body`, `action` | null, the adapter already acknowledged the button |
| `command/choice` | `name`, `raw_args`, `choice` | Reply string, null or a settings change |

An error reply looks like `{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Missing text"}}`. Process death, invalid responses and timeouts surface as tool errors. A failed pre_tool_call vetoes execution. Other callback failures are logged and skipped. Declare pre_tool_call in provides_hooks so a failed registration also blocks. The default load budget is 10 seconds, tool and command calls get 30 seconds. Hooks use plugins.hook_callback_timeout (default 30 seconds, hard ceiling 600 seconds even when set to zero). A timed-out hook is suppressed for 60 seconds. A suppressed pre_tool_call still blocks.

Tool entries have name, description and parameters (JSON Schema). A built-in replacement requires both override and plugins.entries.KEY.allow_tool_override. Command entries support description, args_hint, argument_mode (options, text, mixed) and busy_policy (dispatch). See [the hook fields](port/extensions.md#41-hook-names-and-payload-fields) for the full event list. A pre_tool_call handler can return `{"action":"modify","args":{"limit":5}}` to merge arguments, `{"action":"approve","message":"Proceed?"}` to request confirmation, or a block with a message. All callbacks run in order. A block takes priority over approval.

A slash command can ask one question by returning `{"ask_choice":{"question":"Which mode?","choices":["Skip",{"value":"fast","label":"Quick","description":"No preview"}]}}`. The host presents the choices through the current chat surface. It sends a single `command/choice` request with the original arguments and the selected value. A typed label or value works regardless of case. Cancellation, an unmatched answer or an unavailable prompt produces JSON null.

### Keys and other environment values

A manifest names the variables a plugin needs in `requires_env` and `optional_env`, as plain names or `{name, description, url, secret}`. `register` hands the plugin the ones that are set, read from the profile's `.env` and then the host's environment, in `env`. Read them there, not from the process environment. A plugin gets every name it declares, so look at that list before you enable it. Values of secret names are blanked as `***` in everything the plugin returns. `plugins install` asks for the required ones that are missing.

### Registration fields

Each plugin receives its own settings. For each key, `plugins.entries.KEY.settings` takes precedence over `plugins.entries.KEY.config`, then `plugins.KEY`, then the plugin’s own legacy section declared by `legacy_config_key`. A command may return `{"set_config":{"key":"retry.count","value":3},"reply":"Saved"}`. The host validates every segment and locks the profile configuration while it writes the change to this plugin’s settings. The roots model, plugins, security and settings are reserved. Managed installations reject writes. A command may also return `{"set_secret":{"name":"MY_TOKEN","value":"..."},"reply":"Saved"}` or `{"delete_secret":{"name":"MY_TOKEN"}}`. The name has to be in the plugin’s `requires_env` or `optional_env`; reserved runtime variables, names Hermes or a provider reads, and names another installed plugin requires are refused. Use the interactive `plugins config NAME` editor for secret fields and required environment variables. These go to the profile’s .env file. Restart the session after editing configuration.

The following fields in the registration result are optional.

* `slack_actions` lists exact Slack button IDs or regular expressions. For example, `["pick",{"pattern":"^inbox_"}]` matches the button named `pick` and IDs starting with `inbox_`. The Slack adapter checks the user before handing the click to the first matching registration. IDs starting with `hermes_` stay with the adapter. The plugin receives the original Slack body and the selected action. Treat these as private. A failure or a three-second timeout ends that callback.
* `hook_fields` maps hook names to arrays of accepted payload fields. For example, `{"pre_tool_call":["tool_name","args"]}` filters out fields added in later versions. Omit a hook from this map to receive its entire payload. Hermes redacts sensitive request and response keys and limits each API payload to `HERMES_PLUGIN_PAYLOAD_MAX_CHARS` (default 50,000, minimum 1,000).
* `skills` lists objects with a `name` and an optional `path` inside the plugin directory. Use letters, digits, hyphens and underscores in names. The default path is `skills/NAME/SKILL.md`. The loader reads the file in place as `PLUGIN:NAME`.
* `middleware` lists request handlers. Each receives the current and original arguments or request, `middleware_schema_version` set to `hermes.middleware.v1`, and a trace. Return a complete replacement object under the corresponding key. Optional `source`, `name` and `reason` fields describe the change. The tool chain runs before pre_tool_call. Execution middleware is not yet dispatched.
* `system_prompt_sections` contains objects with `id`, `content`, optional `max_chars`, and position `after_memory`. The host calls `rt.prompt_sections(file_budget)` and passes the result to the prompt builder. The shared budget defaults to the larger of 8,000 characters and the context file limit. Set `plugins.system_prompt_sections_max_chars` to override it. Long sections spill to `cache/spillover` under the profile home.
* `context_references` lists prefixes handled by `rt.reference(prefix, value)`. Built-in prefixes diff, staged, file, folder, git and url are reserved.
* `context_engine` is a name. The first registration owns the engine slot. `approval_transports` lists lowercase names up to 64 characters, starting with a letter or digit and allowing hyphens and underscores. The name builtin is reserved. The host still needs to connect the context engine.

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

### Background hooks

Provide a profile-scoped environment when loading the runtime. Pass known secret and vault values in `profile.redactions` and provide the host's `hermes.core.CommandGuard` redactor. Set `profile.safe_worker` for restricted workers. Webhook delivery uses `http.Client`. The client must allow the intended destinations.

Run the turn loop inside `hermes.plugins.with_workers(|| { … })` with `std.tasks.Tasks` and the session provided. This starts one outbound worker and one worker for shell hooks marked `async_rewake`. Both stop when the scope closes. An outbound delivery queued at shutdown can be lost. Drain `hermes.plugins.Processes.take_wake(session_id)` at loop boundaries. An exit code of 2 posts a `hook_wake` containing stderr or, when empty, stdout. Pass its output back to that session. Call `Processes.reset_wakes(session_id)` on fresh user input. The default limit is 20 consecutive wakes. File revision tracking and gateway routing across session resets are pending.

### Plugin management

Wire `hermes.plugins.run(profile, repo, args)` to the arguments after `hermes plugins`. Print the returned text and surface failures as command errors. It uses the profile's config and an HTTP client. For offline callers, `manage(profile, repo, config, args)` handles install, update by name, list and remove with structured results and an existing catalog cache. It never writes config.yaml. Set `profile.interactive` only with a real `hermes.core.Front` for confirmations.

Catalog refresh tries the assets feed and then the docs mirror. A cached catalog is fresh for six hours. The live command can use cached pins for up to 24 hours after a failed refresh. Cached removals persist. A named catalog update moves to the reviewed SHA. Direct installs pinned with `--ref` require another explicit SHA to move.

Git runs noninteractively without personal configuration. Install and update scan the staged checkout before publication. A caution verdict needs confirmation or `--force`. A dangerous verdict always stops installation. Install records live in `plugins/.install-metadata.json`. Replacements and removals preserve the previous directory under `plugins-backup`. Reinstalls from the same Git source carry local untracked and ignored files into the new checkout. Edited tracked files are also saved separately under `plugins-backup/<name>-<revision prefix>` for manual reapplication.

Use `plugins doctor PATH` on a trusted executable plugin to probe registration. `plugins manifest PATH --check` compares the declared tools and hooks with the registration response. Omit `--check` to update the YAML. These commands and executable validation run plugin code. Validation covers the executable protocol, required manifest fields and the scanner. Python SDK inspection, dependency installation, background auto-update scheduling, and live gateway reload are unavailable. Plugin pack installs require interactive confirmation. Enabling a plugin asks separately for the declared capabilities. Noninteractive activation grants no new capabilities unless you explicitly pass `--allow-tool-override`.
