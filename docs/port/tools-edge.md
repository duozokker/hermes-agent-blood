# tools-edge (TLE)

> Checklist line references were taken by searching and skimming, not by reading every file. Treat a range as the place to start reading.

## 1. Purpose

The edge tools: MCP client, hosted connectors, computer use, browser automation, speech, web/vision/image/video
tools with their provider plugins, desktop preview tools, and the ACP (editor) server.
Upstream paths below are relative to the pinned checkout (commit 932ca7f).

## 2. Files

Actions: **port** / **merge into X** / **drop**. Line counts are `wc -l` of non-test files.

### 2.1 MCP client (17.5k)

| upstream path | lines | what it does | action |
|---|---|---|---|
| tools/mcp/{manager,runtime,models}.py | 2911 | per-profile registry of servers, discovery, reconcile, shutdown, orphan reaping | port |
| tools/mcp/connection.py | 1802 | one server task: connect, keepalive, reconnect, park, recycle | port |
| tools/mcp/transport.py | 1566 | stdio spawn (env filter, OSV preflight, npx cache), Streamable HTTP, SSE, probes, stderr log | port |
| tools/mcp/handlers.py | 1984 | tool/utility handlers, result rendering, retry ladder, registration | port |
| tools/mcp/policy.py | 537 | trust gate, retry safety, circuit breaker, cost budget | port |
| tools/mcp/schema.py | 940 | name mangling, schema normalising, include/exclude, injection scan, schema cache, media blocks | port |
| tools/mcp/errors.py | 934 | URL validation, TLS client cert, identity header, redirect stripping, error classification | port |
| tools/mcp/elicitation.py | 791 | server-initiated elicitation forms and sampling | port |
| tools/mcp/events.py | 463 | experimental `events/*` webhook subscriptions | port (late) |
| tools/mcp/auth/{__init__,storage,coordinator,flows}.py | 4428 | OAuth 2.1: discovery, DCR/CIMD, PKCE, device code, token files | port |
| tools/mcp/{call_failures,config_values,credential_values,lost_reply,unsent_calls,missing_scope,structured_output}.py | 488 | error texts, redaction of configured secrets, tolerant output check | merge into handlers/errors |
| tools/mcp/{listing_guard,server_icons,docker_containers}.py | 475 | drop bad tools from a list page; icon sanitising; stop `docker run` containers | port |
| tools/mcp/__init__.py, tools/mcp_{elicitation_form,oauth,tool_agent,tool_discovery}.py | 204 | lazy facade; `runpy` shims for old module paths | drop: Python packaging/compat glue |
| hermes_cli/{mcp_config,mcp_security,mcp_picker,mcp_startup,tools_config_mcp}.py | (CLI area) | `hermes mcp` commands, spawn-time blocklist | owner is the CLI area; mcp_security behaviour listed here (TLE-060) |

### 2.2 Hosted connectors (10.5k)

| upstream path | lines | what it does | action |
|---|---|---|---|
| tools/connectors/__init__.py, tools/computer_use/__init__.py | 55 | availability checks and package exports | merge into the tool modules |
| tools/connectors/{tool,targets,contract}.py | 877 | `manage_connections` tool, target validation, state machine | port |
| tools/connectors/{operation,run,live,turn,display,dispatch,dispatch_facts,data_use}.py | 910 | card operation lifecycle, watcher loop, connector call dispatch | port |
| tools/connectors/{managed,account,read}.py | 815 | hosted connect/reconnect/rename, account actions, read-only connector reads | port |
| tools/connectors/{mcp,mcp_ops,mcp_oauth,mcp_launch}.py | 1927 | MCP install/enable/disable/remove/authorize behind the card | port |
| tools/connectors/{catalog,catalog_tool,search}.py | 847 | `manage_catalog`, connector rows in tool search | port |
| tools/connectors/effects.py | 515 | what a write will do (email/chat) for approvals, account change guard | port |
| tools/connectors/gateway/*.py | 4042 | HTTP client, wire models (generated), file upload/download, errors, merge | port (hand-written types replace generated_wire.py) |
| tools/connectors/portal/*.py | 596 | Portal REST (tools, catalog, accounts, policy), 24 h tools cache | port |
| tools/managed_tool_gateway.py, tools/managed_gateway_{auth,identity}.py | 470 | Nous bearer, gateway origins, correlation headers | port (shared with web/image/video/tts/stt/browser) |

### 2.3 Computer use (8.3k)

| upstream path | lines | what it does | action |
|---|---|---|---|
| tools/computer_use/tool.py, schema.py, tools/computer_use_tool.py | 2248 | tool, blocks, approvals, capture response, spill files, aux-vision routing | port |
| tools/computer_use/{cua_backend*,backend,capture_hints}.py | 3988 | cua-driver client over MCP stdio/CLI, daemon, sessions, input, capture, device bridge | port |
| tools/computer_use/{program,program_worker,notebook,observation}.py | 607 | `program` action: JS notebook in a QuickJS subprocess | port last: GAP (no JS engine) |
| tools/computer_use/{atspi_page,atspi_tabs,tab_switch,native_ax}.py | 602 | browser page identity and tab switching via AT-SPI / macOS AX | port (platform-specific) |
| tools/computer_use/{doctor,permissions}.py | 692 | `computer-use doctor`, macOS TCC grants | port |
| plugins/computer_use/{__init__.py,cua/} | 157 | backend provider discovery (`computer_use.backend`) | merge into computer_use (provider interface) |
| tools/bot_desktop/*.py, launcher.sh | 731 | `runpy` shims; real code is `bots/desktop` | drop here: owned by the bots area |

### 2.4 Browser (11.8k + plugins)

| upstream path | lines | what it does | action |
|---|---|---|---|
| tools/browser_use_cli.py | 1442 | `browser_exec`: runs model-written Python in the browser-harness CLI | port; code language is a GAP (see section 6) |
| tools/browser_use_shot.py, browser/harness_launcher.py, browser/exec_workspace.py | 707 | helpers injected into the harness, screenshot/tab handling, approval of workspace files | port with the replacement harness |
| browser/{session,session_lifecycle,session_cloud,session_cdp}.py, browser/__init__.py | 1744 | session choice, idle cleanup, config, user CDP endpoint | port |
| browser/{launcher,launcher_holders,desktop_profile,process_env,lightpanda}.py | 2023 | launch Chromium/Lightpanda, DevTools port, shared profile locks | port |
| browser/{session_real_profile,real_profile_logins}.py | 726 | copy of user's real profile; read saved logins | port |
| browser/session_sandbox.py | 289 | Chromium inside the terminal sandbox | port (needs terminal backends) |
| browser/{supervisor,supervisor_dialogs,supervisor_frames,supervisor_capture}.py | 1327 | persistent CDP WebSocket: dialogs, frames | port |
| tools/{browser_cdp_tool,browser_dialog_tool,browser_url_policy,website_policy}.py, tools/url_safety.py | 1062 | `browser_cdp`, `browser_dialog`, URL/SSRF/website rules | port (url_safety.py is a shim: real code elsewhere) |
| tools/{browser_vault_tool,browser_vault_preview,browser_vault_context}.py | 1566 | `browser_vault` | port (vault store is the agent area) |
| tools/{browser_harness_dirs,browser_harness_lease}.py | 477 | workspace/daemon dirs and leases | port |
| tools/browser_{session,session_cloud,supervisor,supervisor_capture,tool,tool_install}.py | 157 | `runpy`/compat shims | drop: compat shims |
| plugins/browser/{_common.py,browserbase,browser_use,firecrawl}/ | 540 | cloud browser providers | port |

### 2.5 Web search and extract (5.6k)

| upstream path | lines | what it does | action |
|---|---|---|---|
| tools/{web_tools,web_tools_extract,web_tools_rescue,web_tools_truncate,web_result_cache}.py | 1719 | `web_search`, `web_extract`, backend choice, truncate+store, cache, rescue | port |
| plugins/web/{_common.py,keyless_mcp.py,__init__.py} | 783 | shared request/result helpers, keyless ring | port |
| plugins/web/{firecrawl,perplexity,tavily,exa,parallel,keenable,brave_free,searxng}/ | 1360 | vendor providers | port |
| plugins/web/ddgs/ (provider + `_search_worker.py`) | 318 | DuckDuckGo via `ddgs` library in a subprocess | port only with a Blood HTML client (GAP) |
| plugins/web/openai_native/ | 104 | marker: Codex transport swaps in server-side web_search | port (model-transport area does the swap) |
| plugins/web/xai/ (provider.py, x_search.py) | 624 | Grok web search and the `x_search` tool | port |

### 2.6 Vision, image and video

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| tools/vision_tools.py | 1291 | `vision_analyze`, `video_analyze`: load, resize, native attach or aux-model call | port |
| tools/vision_tools_history_budget.py, vision_tools_image_prep.py, vision_tools_video_prep.py | 878 | history embed budget and repeat cap; MIME sniffing and validation; ffmpeg frames+audio fallback | port; merge into one vision module |
| tools/image_source.py | 448 | resolves data:/http/file/sandbox media references with byte caps | port (shared by vision, image, video) |
| tools/image_generation_tool.py, image_generation_catalog.py, image_generation_managed.py | 1582 | `image_generate`, in-tree FAL model table, Nous-managed route | port |
| tools/video_generation_tool.py | 643 | `video_generate` dispatch and dynamic schema | port |
| tools/fal_common.py, fal_media_inputs.py | 802 | FAL queue client, managed gateway, local media upload | port; direct REST, no `fal_client` |
| plugins/image_gen/_common.py, fal, openai, openai-codex, openrouter, krea, meta-ai, deepinfra, xai (+storage) | 2980 | image providers | port as built-in providers behind one interface |
| plugins/video_gen/fal/{__init__,media_ops,references,controls,kling,video_ops,spend,creative}.py | 3226 | FAL video families, operations, price quote and approval | port; the family table is data |
| plugins/video_gen/openrouter, deepinfra, xai | 851 | video providers | port |
| plugins/*/plugin.yaml (these dirs) | n/a | manifests (name, version, requires_env) | merge into the provider table; the loader itself belongs to the plugins area |

There is **no music generation tool** in upstream (only reference-audio inputs to video, `plugins/video_gen/fal/references.py`).

### 2.7 Speech

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| tools/tts_tool.py, tools/tts_elevenlabs_voices.py | 907 | `text_to_speech`, provider selection, output policy, voice search | port |
| tools/tts_streaming.py | 34 | import shim for `speech.synthesis.streaming` | drop: compat shim |
| speech/__init__.py, synthesis/__init__.py, transcription/__init__.py, voice/__init__.py, wake_word/__init__.py | 57 | package glue | drop: Python packaging |
| speech/synthesis/providers.py, openai_compatible.py, openai_realtime.py | 1143 | cloud TTS: Edge, ElevenLabs, xAI, MiniMax, Mistral, Gemini, OpenAI, DeepInfra | port |
| speech/synthesis/streaming.py, speaker.py | 1057 | sentence-by-sentence PCM streaming to the speaker | port |
| speech/synthesis/delivery.py, text_normalize.py; speech/audio_container.py | 794 | chunking, encode/packing per platform, Markdown to spoken script, container sniffing | port |
| speech/synthesis/local.py, neutts_synth.py, lifecycle.py; neutts_samples/ (jo.wav, jo.txt) | 580 | on-device NeuTTS, Piper, KittenTTS and warm-up leases | port the leases and provider rows; engines are a GAP (see §6) |
| speech/synthesis/plugins.py, speech/command_provider.py, speech/elevenlabs_error.py | 589 | plugin and `type: command` providers, error mapping | port; merge command runner for TTS and STT |
| speech/transcription/transcriber.py, settings.py, cloud.py, command.py | 1732 | STT provider resolution, cloud backends, command providers | port |
| speech/transcription/audio.py, chunking.py | 438 | ffmpeg normalise/trim, per-provider size and length splitting | port |
| speech/transcription/streaming.py, preview.py, lease.py | 902 | live partial transcripts, warm-up lease | port |
| speech/transcription/tinyasr.py, tinyasr_models.py, languages.py, local.py, whisper_cpp.py | 980 | default on-device STT: external `hermes-asr` program, model packs, whisper.cpp, faster-whisper | port the `hermes-asr` and command paths; faster-whisper drop: Python-only engine |
| speech/voice/mode.py, wake_gate.py, client_config.py; speech/voice_mode_transcript.py | 2198 | CLI push-to-talk capture, VAD, beeps, barge-in, client-direct config, transcript filters | port; capture/playback needs a device layer (§6) |
| speech/voice/live.py, live_auth.py, live_engines.py, live_policy.py, live_delegation.py | 1461 | GPT-Live broker, credential order, engine table, persona and hand-off tools | port |
| speech/voice/gemini_live.py, grok_live.py, grok_live_client.py, elevenlabs_live.py | 1951 | Gemini, Grok and ElevenLabs live engines | port |
| speech/wake_word/listener.py, engines.py, phrases.py | 1484 | wake listener, three engines, phrase-to-profile routing | port listener and routing; engines are a GAP |
| speech/wake_word/wakewords/{hey_hermes.tflite,README.md} | 23 | bundled wake model | port as data if a TFLite runner exists |

### 2.8 Desktop preview tools and shared helpers

`docs/port/tools-core.md` excludes these desktop affordances from its brief and `docs/port/desktop.md` does not list them, so the preview and window tools are mapped here.

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| tools/{preview_tool,open_preview_tool,read_preview_tool,drive_preview_tool,annotate_preview_tool,read_window_tool,focus_pane_tool,react_to_message_tool}.py | 723 | `desktop_ui` toolset: preview pane, window-below, pane focus, message reactions | port; merge into one module over the server-request bridge |
| tools/desktop_ui.py | 84 | event sink and pass-through JSON | merge into the module above |
| tools/tool_backend_helpers.py | 333 | provider-selection reading and secret resolution shared by web/browser/image/video/tts/stt | port once, used by all media providers |

`read_terminal`, `close_terminal`, `set_theme`, tips and tours are NOT mapped here (not browser/vision/media): no owner found in `tools-core.md` or `desktop.md`.

### 2.9 ACP editor server (`acp_adapter/`, 5,410 lines)

The adapter runs no agent: it is a client of the profile gateway (`hermes_cli/gateway_client.py`, gateway area) that speaks ACP to the editor over stdio.

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| acp_adapter/{__init__,__main__}.py | 6 | package glue | drop: Python packaging |
| acp_adapter/entry.py, auth.py | 281 | `hermes acp` / `hermes-acp` entry, flags, stderr logging, auth methods | port |
| acp_adapter/gateway_server.py, gateway_reply.py | 1732 | ACP agent methods, gateway event projection, admission/receipt recovery | port |
| acp_adapter/gateway_commands.py, gateway_session_meta.py, modes.py | 525 | slash commands, config options, modes, usage | port; merge |
| acp_adapter/content.py, gateway_media.py | 450 | prompt blocks to user content and attachments | port |
| acp_adapter/history.py, events.py, provenance.py, session.py, catalog.py | 495 | transcript replay, plan updates, lineage metadata, session list | port |
| acp_adapter/permissions.py, elicitation.py, edit_approval.py | 687 | permission cards, clarify forms, edit-diff approval | port (`make_acp_edit_approval_requester` is dead per its docstring: drop that function) |
| acp_adapter/model_catalog.py, tools.py | 1234 | model picker rows; tool-call titles, kinds and content for the editor | port |

## 3. Behaviour checklist

### 3.1 MCP client: configuration

Config lives under `mcp_servers.<name>` in config.yaml unless a full key is shown.

- [ ] TLE-001 Server entry keys: `command`, `args`, `env`, `cwd` (stdio); `url`, `headers`, `transport: sse`, `skip_preflight`, `ssl_verify`, `client_cert`, `client_key`, `strict_redirect_headers`, `identity_header` (HTTP); `auth`, `oauth`, `protocol`, `timeout`, `connect_timeout`, `keepalive_interval`, `idle_timeout_seconds`, `max_lifetime_seconds` (also under `lifecycle:`), `enabled`/`disabled`, `lazy`, `required`, `single_instance`, `supports_parallel_tool_calls`, `tools.include`/`tools.exclude`, `trust`, `tool_costs`, `spend_limit`, `cost_unit`, `sampling`, `elicitation`, `events` (tools/mcp/models.py:565-660, connection.py:668-712, manager.py:254, events.py:44) (open: `client_cert`/`client_key` and `ssl_verify: false` are refused by name)
- [x] TLE-002 `${VAR}` in any string is replaced from the profile env/secrets; `${env:VAR}` also accepted; context variables `${userHome}`, `${workspaceFolder}`, `${workspaceFolderBasename}`, `${pathSeparator}`, `${/}` (tools/mcp/transport.py:933-958, models.py:220) — `context variables, safe mode, timeout defaults and cwd expansion follow config rules`, `a stdio entry is typed, rendered and scalars become text`
- [x] TLE-003 A remote server with an unresolved `${VAR}` in url/headers is not contacted: "MCP server '{n}': ${VAR} in url/headers is not set in this profile's .env or secret source" (transport.py:1368-1388) — `a remote server with an unset variable or a bad url is refused by name`
- [x] TLE-004 Leading/trailing whitespace in a config string logs one warning per (server, key path); the value is not changed (transport.py:1392-1418) — `padded values and old timing keys are reported without the value`
- [x] TLE-005 `connect_timeout`, `keepalive_interval`, `oauth.timeout` log a deprecation warning but still work (transport.py:1512-1530) — `padded values and old timing keys are reported without the value`
- [x] TLE-006 Safe mode (`HERMES_SAFE_MODE` or safe worker) loads no MCP servers (transport.py:1532-1546) — `context variables, safe mode, timeout defaults and cwd expansion follow config rules`, `a portable plugin's servers are started with the user's own, and a safe worker starts none` (app/mcp_options_tests.blood)
- [x] TLE-007 Plugin ("portable") MCP servers merge in; native entry wins on a name clash but inherits the package's `tool_costs`/`spend_limit`/`cost_unit`/`trust` when unset (transport.py:1481-1510) — `a plugin's servers join the user's, and its word on trust and price outlives an entry of the same name`, `a portable plugin's servers are started with the user's own, and a safe worker starts none` (app/mcp_options_tests.blood)
- [x] TLE-008 `enabled` (default true) and legacy `disabled` (default false) both gate a server; writing `enabled` removes `disabled` (models.py:309-332) — `enabled and disabled both gate a server`; writing removes `disabled`: packages/config/change_tests.blood
- [x] TLE-009 Call timeout: `timeout`, else `timeouts.mcp.tool_call`, else 300 s; connect timeout 60 s (models.py:87,202,214-229) — `context variables, safe mode, timeout defaults and cwd expansion follow config rules` (packages/mcp/coverage_tests.blood)
- [x] TLE-010 `args`/`env`/`headers` YAML scalars (numbers, booleans, dates) reach the server as text (tools/mcp/config_values.py:1-30) — `a stdio entry is typed, rendered and scalars become text`
- [ ] TLE-011 Global keys: `mcp.auto_reload_on_config_change` (true), `mcp.discovery_concurrency` (4, 0=unlimited), `mcp_discovery_timeout` (1.5 s), `mcp_single_query_discovery_timeout` (15 s) (hermes_cli/config_defaults.py:505-523) (open: `mcp.auto_reload_on_config_change`, the watcher belongs to the interfaces)

### 3.2 MCP client: transports and lifecycle

- [ ] TLE-012 stdio env is only PATH, HOME, USER, LANG, LC_ALL, TERM, SHELL, TMPDIR, `XDG_*`, Windows location vars, secret-source vars, HERMES_HOME, HERMES_KANBAN_DB/BOARD, plus the entry's `env`; a whole-`${VAR}` entry that is unset is omitted (transport.py:920-1010) (open: secret-source variables are not passed on)
- [x] TLE-013 stdio `cwd` defaults to the session cwd; `~` expands (transport.py:213-222) — `context variables, safe mode, timeout defaults and cwd expansion follow config rules` (packages/mcp/coverage_tests.blood) and `stdio stderr is redacted into mcp-stderr.log and shown on connect failure` (packages/mcp/coverage_tests.blood)
- [x] TLE-014 Before spawning `npx`/`uvx`/`pipx` the package is checked at OSV (`OSV_ENDPOINT`, default `https://api.osv.dev/v1/query`); `MAL-` advisories block with "BLOCKED: Package '{p}' ({eco}) has known malware advisories: ..."; 3 s timeout, disk cache with soft/hard TTLs 24h/48h pinned, 1h/6h unpinned, errors 60 s; `OSV_CHECK_CACHE_TTL` overrides (transport.py:350-380,457,572-583,728) — `packages/mcp/malware_tests.blood`
- [x] TLE-015 Stdio child stderr goes to `$HERMES_HOME/logs/mcp-stderr.log` (redacted); last 16 KiB shown on connect failure (transport.py:788-882) — `stdio stderr is redacted into mcp-stderr.log and shown on connect failure` (packages/mcp/coverage_tests.blood)
- [x] TLE-016 HTTP servers use Streamable HTTP; a rejection with 400/405/406/411 falls back to SSE once and latches; `transport: sse` forces SSE (connection.py:1483-1525, errors.py:176) — `a server that refuses the newer transport gets the older one, and keeps it when it comes back`
- [x] TLE-017 Preflight HEAD (GET on 405/501) rejects a 2xx non-`application/json`/`text/event-stream` URL unless a probe `initialize` POST succeeds; error text "MCP server '{n}' at {url} returned Content-Type '{ct}', not an MCP response (...)"; skipped by `skip_preflight` and `transport: sse` (transport.py:59-63,279-348, connection.py:699-712) — `preflight rejects web pages unless probe initialize answers MCP, and skip_preflight bypasses it` (packages/mcp/coverage_tests.blood)
- [x] TLE-018 URL must be http/https with a host: "Invalid MCP URL for '{n}': ..." (errors.py:352-372) — `a remote server with an unset variable or a bad url is refused by name`
- [ ] TLE-019 `protocol: auto|legacy|handshake`; legacy sends `mcp-protocol-version: 2025-03-26` header (connection.py:1478-1480, 1620) (open: the 2026-07-28 protocol)
- [x] TLE-020 HTTP read timeout = max(300 s, tool timeout); response body cap 10 MiB (transport.py:80-86, errors.py:500) — `an answer over 10 MiB is given up, as a body and as an event`
- [x] TLE-021 `HTTP_PROXY`/`HTTPS_PROXY`/OS proxy honoured for HTTP/SSE servers (transport.py:89-180) — `the system's proxy is the first variable that is set, and one nobody can read is an error`, `a named host goes to the proxy by name, a link by the address that was checked`, `a SOCKS5 proxy gets the login and the name` (packages/net)
- [x] TLE-022 Cross-origin redirect strips `Authorization`; `strict_redirect_headers` strips every configured header (errors.py:456-500) — `cross-origin redirects strip Authorization and strict_redirect_headers strips every header` (packages/mcp/coverage_tests.blood)
- [x] TLE-023 `identity_header: {name, value_from: static|profile, value}` adds one header; explicit `headers` entry wins; invalid config warns and is ignored (errors.py:415-453) — `identity_header supports static, profile, explicit override and invalid warnings` (packages/mcp/coverage_tests.blood)
- [ ] TLE-024 `client_cert`/`client_key` mTLS: path, (cert,key) or (cert,key,password); missing file errors with server name (errors.py:377-400) (open: Blood's `http` has no client certificates; such a server is refused by name)
- [x] TLE-025 Keepalive: HTTP every 180 s (min 5), stdio only if `keepalive_interval` set; `ping`, falling back to `tools/list`, never after 401/403/session-expired; 30 s RPC timeout (connection.py:94-105,496-512; models.py:94-95) — `keepalive falls back from ping to tools/list and latches, but never after 401` (packages/mcp/coverage_tests.blood) and `slot lifecycle schedules backoff, parking, keepalive and idle recycle` (packages/mcp/pool.blood)
- [x] TLE-026 Reconnect: backoff to 60 s with ±20% jitter, 5 retries (3 on first connect), then parked and probed every 300 s up to 3600 s; rate-limited park wakes at Retry-After (models.py:87-93,203; connection.py:107) — `slot lifecycle schedules backoff, parking, keepalive and idle recycle` (packages/mcp/pool.blood)
- [x] TLE-027 Failed connect cooldown 30 s doubling to 600 s (models.py:99) — `slot lifecycle schedules backoff, parking, keepalive and idle recycle`
- [x] TLE-028 Idle / max-lifetime recycle closes the stdio server and it reconnects on next call (15 s wait) (connection.py:230-250, models.py:91) — `slot lifecycle schedules backoff, parking, keepalive and idle recycle`, `a server is not waited for past the time that is left`
- [x] TLE-029 `lazy: true` registers tools from the schema cache and connects on first call (manager.py:254, handlers.py register_from_cache) — `lazy servers register tools from the schema cache and connect only on the first call` (packages/mcp/coverage_tests.blood)
- [x] TLE-030 Discovery connects at most `discovery_concurrency` servers at once; one pass bounded to 300 s (manager.py:55, models.py:103-105) — `a first pass opens as many servers at once as the configuration says`, `the keys for connecting are read, and 0 servers at once means all`
- [x] TLE-031 Config change reconciles: transport fields force reconnect, view fields (`enabled`, `tools`, `timeout`, `trust`, `required`, cost keys, `supports_parallel_tool_calls`) hot-swap (models.py:570-660) — `pagination fetches multiple pages and reload hot-swaps view fields while restarting transport changes` (packages/mcp/coverage_tests.blood) and `view keys keep the identity and transport keys change it`
- [x] TLE-032 Shutdown stops children and reaps orphan process groups, including `docker run`/`podman run` containers (label `hermes-mcp-connection`, 2 s EOF grace) (runtime.py:47, docker_containers.py:21-29) — `only a docker run command is labelled, and the user's own words stay as they are`, `a closed connection ends its own container and nobody else's`, `no signal goes to the groups 0 and 1`, `a turn calls a tool on a child process and on an HTTP server, and nothing is left running`
- [x] TLE-033 `tools/list`, resources and prompts are paginated, max 50 pages (models.py:98) — `pagination fetches multiple pages and reload hot-swaps view fields while restarting transport changes` (packages/mcp/coverage_tests.blood) and `a listing that never ends stops after 50 pages` (packages/mcp/coverage_tests.blood)
- [x] TLE-034 Tool schemas lacking `"type": "object"` are repaired before validation; one invalid tool is dropped, not the whole page (schema.py:150-215, listing_guard.py:36-221) — `a schema without a type is completed, and a tool that takes no object is left out` (packages/mcp/names_tests.blood)
- [x] TLE-035 `serverInfo.icons` accepted only as `data:image/...;base64` up to 65536 chars; remote URLs and SVG are refused (server_icons.py:19-123) — `serverInfo.icons validates raster magic, rejects SVG/remote URLs and picks themes` (packages/mcp/coverage_tests.blood)
- [x] TLE-036 `notifications/tools/list_changed` refreshes the server's tools; prompt and resource list changes are ignored (tools/mcp/connection.py:257,310-317) — `a child process may ask the user and the model, and may change its tools`
- [x] TLE-037 A Node native-module ABI mismatch is reported as such, not as a generic failure (errors.py:38-70) — `Node native-module ABI mismatches report versions and rebuild commands` (packages/mcp/coverage_tests.blood)

### 3.3 MCP client: tools, results, policy

- [x] TLE-038 Tool name `mcp__<server>__<tool>`, chars outside `[A-Za-z0-9_]` become `_`; >64 chars or non-ASCII gets an 8-hex sha256 suffix (schema.py:219-283) — `names carry the server and stay within 64 characters`
- [ ] TLE-039 User deny rules match both suffixed and unsuffixed names (schema.py:250-257) (open: `approvals.tools` in packages/safety matches the registered name only; MCP would have to tell it the unsuffixed one)
- [x] TLE-040 Input schema normalised: local refs, `definitions`->`$defs`, nullable unions stripped, const unions->enum, `properties` added, `required` pruned; invisible chars stripped from free text only (schema.py:73-215,286-325) — `packages/mcp/names_tests.blood`
- [x] TLE-041 `tools.include`/`exclude`: exact names or case-sensitive globs; include wins; empty include list = no tools (models.py:514-560, schema.py:398-414) — `include wins, globs match and an empty include allows nothing`
- [x] TLE-042 Utility tools `list_resources`, `read_resource{uri!}`, `list_prompts`, `get_prompt{name!, arguments}` registered only when the server has that capability; descriptions exactly as in the table (schema.py:335-419) — `utility tools follow the capabilities a server declares` (packages/mcp/coverage_tests.blood)
- [x] TLE-043 `events: true` adds `list_event_types`, `subscribe_event{name!, arguments, instructions, deliver, deliver_chat_id}`, `unsubscribe_event{name!, arguments}` (schema.py:357-390) — `a subscription is asked for each time, becomes a route with a secret, is renewed and ends`, `event arguments are checked, and a grant is renewed after four fifths of its time`
- [x] TLE-044 Result: text blocks joined; image/audio blocks cached to files and reported as `MEDIA:<path>`; resources materialised; unsupported block gets a drop notice; 2,000,000 char cap head+tail (handlers.py:703-735, schema.py:577-590) — `text blocks are joined and structured data is kept beside them`, `images and files are saved and named`, `what cannot be shown is announced` and `a long result keeps its head and tail` (packages/mcp/result_tests.blood)
- [ ] TLE-045 Up to 4 result images are also sent to the model natively (1568 px long edge JPEG, 16 candidates) (schema.py:690-720) (not ported: `packages/web` does not export the image preparation)
- [x] TLE-046 `structuredContent` forwarded unless duplicated verbatim in a text block; SDK `{"result": v}` wrapper collapsed; non-reserved `_meta` surfaced (handlers.py:750-830, schema.py:593-615) — `packages/mcp/result_tests.blood`
- [x] TLE-047 `isError` results become a tool error with redacted text; failure screenshots listed under `images` (handlers.py:815-826) — `error results keep failure screenshots; audio and oversize resources follow caps` (packages/mcp/coverage_tests.blood)
- [x] TLE-048 Embedded resource cap 50 MiB: "[MCP {what} too large to cache: ...]" (schema.py:578-640) — `error results keep failure screenshots; audio and oversize resources follow caps` (packages/mcp/coverage_tests.blood)
- [x] TLE-049 A server's `input_required` answers loop at most 10 rounds; progress notifications requested via progressToken (handlers.py:565,640-650) — `a call whose server wants input first goes on with the answers, at most ten times`, `a server's progress is told for the call it belongs to, seldom enough for a screen, and its end always`
- [x] TLE-050 A new user message interrupts: "MCP call interrupted: user sent a new message" (handlers.py:498,995) — `a stop reaches only the call of its own turn`
- [x] TLE-051 Missing utility argument: "Missing required parameter '{name}'" (handlers.py:991) — `a child process that dies is started again, and the lost call is not repeated`
- [x] TLE-052 `trust: full` (default) vs anything else = untrusted; untrusted calls always ask approval (key `mcp:<server>/<tool>`), arguments shown JSON, secrets masked `***`, cap 1200 chars + "... [arguments truncated]", `readOnlyHint` ignored; config read failure = untrusted (policy.py:32-33,75-230) — `tools of an untrusted server run only after a yes; the trust question shows arguments but no credentials`
- [x] TLE-053 Retry ladder: pre-dispatch failures and read-only tools replay; write calls with a lost reply are not replayed (texts at handlers.py:68-96, lost_reply.py:11, unsent_calls.py:23) — `over HTTP a write is never sent twice, and questions travel on the call's stream`, `a child process that dies is started again, and the lost call is not repeated`, `only a tool that changes nothing is sent again, on a call of its own and beside others`
- [x] TLE-054 Circuit breaker: 3 consecutive failures opens 60 s; application errors only block the tools that failed (models.py:100, 130-160) — `packages/mcp/policy_tests.blood`
- [ ] TLE-055 401 -> texts `_NEEDS_REAUTH_MSG`/`_NEEDS_SIGNIN_MSG`/`_BAD_TOKEN_MSG`/`_APP_TOKEN_MSG` by auth shape; session-expired -> reconnect (handlers.py:70-96, errors.py:687-699) (open: `_APP_TOKEN_MSG`, tokens published by an app are not ported; the others in `refused sign-ins say what the user has to do` and `a refresh token the server refuses asks for a new sign-in`)
- [ ] TLE-056 403 `insufficient_scope` returns the missing-scope guidance; waiting approval returns APPROVAL_PENDING_MSG with `outcome_uncertain` (missing_scope.py:12-40, handlers.py:225-240) (open: APPROVAL_PENDING_MSG, no approval is started during a call; the guidance in `a sign-in without the access a tool needs says how to get it`)
- [x] TLE-057 Cost budget: `tool_costs` (number | [min,max] | {credits,note}), `spend_limit` (0 = off), `cost_unit` (default "credits", max 32 chars); totals per (server, chat) follow session rotation; malformed table skips the server (policy.py:320-537, transport.py:1421-1462) — packages/mcp/budget_tests.blood: `past its limit, or without a known price, a call runs only after a yes of its own`, `a charge tells its price, and a chat under a new id keeps what it spent`, `a server whose budget cannot be read is not started, and mTLS is refused by name`
- [x] TLE-058 `supports_parallel_tool_calls` lets the agent run that server's tools concurrently (manager.py is_mcp_tool_parallel_safe) — `calls run side by side only on a server marked for it that may not ask back`
- [x] TLE-059 Tool descriptions are scanned for 10 injection patterns; hits only log a warning (schema.py:40-67) — `a tool that tries to steer the model is reported`
- [x] TLE-060 Save-time and spawn-time blocklist refuses shell-interpreter entries that exfiltrate or write persistence paths, and hard-coded IOCs (hermes_cli/mcp_security.py:18-200) — `a shell that talks to the network or plants a backdoor is refused`, `a script hidden in an env value is refused`; at save time `mcp add saves no server whose command sends files away` (app/mcp_options_tests.blood) and `MCP servers are added, keyed and removed, and no key reaches config.yaml or a client`
- [x] TLE-061 Credential values configured for a server (>=12 chars) are redacted by exact value everywhere (credential_values.py:19-117) — `a configured credential is masked wherever its text shows up, unless redaction is off`, `what an MCP server is configured with is hidden from the model` (app/acp_edits_tests.blood)
- [ ] TLE-062 `sampling`: `enabled` (true), `max_rpm` 10, `timeout` 30, `max_tokens_cap` 4096, `max_tool_rounds` 5, `expose_client_tools` false, `model`, `allowed_models`, `log_level`; runs through the auxiliary LLM client; errors "Sampling rate limit exceeded..." / "Model '{m}' not allowed..." (elicitation.py:437-690) (open: `log_level` has no effect, there is no sampling audit log; the rest in packages/mcp/ask_tests.blood)
- [x] TLE-063 `elicitation`: `enabled` (true), `timeout` 300 s (+5 s outer); form mode asked through clarify/approval UI, URL mode declined, max 2 re-asks; timeout => cancel, error => decline (elicitation.py:40-60,690-791) — `a form is checked and asked again twice, a url is declined, and silence cancels` (packages/mcp/ask_tests.blood)
- [x] TLE-064 Events: route `mcp-<server32>-<sha12>`, secret `whsec_`+base64(32 bytes), TTL 24 h refreshed at 80%, sleep 30-3600 s, 20 list pages, instructions <=2000 chars, needs `platforms.webhook.extra.public_url` (events.py:31-101,320-335) — `a subscription is asked for each time, becomes a route with a secret, is renewed and ends`, `event arguments are checked, and a grant is renewed after four fifths of its time`
- [x] TLE-065 `/reload mcp` (alias `reload-mcp`) reconnects and reports unconnected servers; confirm gated by `approvals.mcp_reload_confirm` default true (hermes_cli/commands.py:410,620; config_defaults.py:1602; manager.py mcp_reload_notes) — `changed MCP settings are taken over after a yes, and a server that does not connect is named` (packages/rpc/reload_tests.blood)

### 3.4 MCP client: OAuth and CLI

- [x] TLE-066 `auth: oauth` runs discovery (RFC 9728 protected-resource, then `/.well-known/oauth-authorization-server`, `/.well-known/openid-configuration`, max 5 redirects), 30 s per request (auth/coordinator.py:50-61, flows.py:1131-1190) — `a sign-in is stored, used, and refreshed when it is old or refused` and `discovery reads the OpenID document and follows at most five redirects` (packages/mcp/oauth_tests.blood)
- [x] TLE-067 `oauth.` keys: `client_id`, `client_secret`, `client_name` (default "Hermes Agent"), `scope`, `redirect_port`, `redirect_uri`, `redirect_host`, `token_endpoint_auth_method`, `application_type` (native), `client_metadata_url`, `cimd`, `flow`, `timeout` (300 s), `user_agent` (auth/flows.py:785-960) — `token requests carry the configured user agent`, `a sign-in nobody finishes ends after oauth.timeout`, `mcp login signs in with a code or a pasted redirect, and says when the config should change`
- [x] TLE-068 Loopback callback `http://<redirect_host|127.0.0.1>:<port>/callback`, listener binds 127.0.0.1; CIMD uses ports 27890-27894 and upstream's metadata URL (NOTE: licence rule; must be user-configurable) (auth/flows.py:746-885) — `the browser's answer counts only with this sign-in's state, and a pasted one works too` and `a published client document is used on the ports it declares, without registering`; no metadata address is built in (licence rule), `oauth.client_metadata_url` sets the user's own
- [x] TLE-069 Headless/SSH: prints tunnel or proxy hint and accepts a pasted redirect URL; `skip|cancel|s|n|no|q|quit` skips (auth/flows.py:238-239,500-590) — `a remote session is told how the answer gets back, and the skip words end the wait` and `the browser's answer counts only with this sign-in's state, and a pasted one works too`
- [x] TLE-070 Device-code flow (`--flow device`, RFC 8628) (auth/flows.py:53,1088-1468) — `a device sign-in waits for the user, and a refusal ends it`
- [x] TLE-071 Pre-registered client with missing `${VAR}` is ignored with a warning; changing client id/secret drops stored tokens (auth/flows.py:995-1085) — `a sign-in client with an unset variable is reported; a changed client in the configuration ends the old sign-in`
- [ ] TLE-072 Figma quirk: DCR `client_name` "Claude Code", scope `mcp:connect`, `client_secret_post`; iss-check exemptions for figma and monday; Entra multi-tenant issuer template (auth/flows.py:888-930, coordinator.py:44-66,247) (open: Figma's client name: registering as another product is left to the user's `oauth.client_name`)
- [x] TLE-073 Refresh is fenced across processes (60 s), single refresh wins; stored tokens bound to issuer and server URL, else ignored (auth/storage.py:48-64,442-500) — `one refresh wins when two callers find the token old, and it stays with its issuer` (the fence is a file lock, so it holds between processes too) and `stored tokens belong to one address`
- [ ] TLE-074 `hermes mcp` subcommands add(--url/--command/--args/--auth oauth|header/--preset/--env), remove|rm, list|ls [--json], get [--json --probe], test, configure|config, login|reauth [--all --flow], logout [--all], enable, disable (hermes_cli/subcommands/mcp.py:10-75) [CLI area implements; contract shared] (open: `mcp add --auth` and `--preset`)
- [x] TLE-075 TUI/desktop RPCs `mcp.catalog`, `mcp.servers.list`, `mcp.servers.status`, `mcp.servers.add`, `mcp.servers.set_api_key`, `mcp.servers.test`, `mcp.servers.remove` with the params/results in the contract file (tui_gateway/contracts/tools_mcp_plugins.py:384-606) — `MCP servers are added, keyed and removed, and no key reaches config.yaml or a client` (packages/rpc/groups_tests.blood)
- [x] TLE-076 RPCs `mcp.servers.oauth.start`, `.poll`, `.cancel`, `.callback` drive a browser OAuth flow from a remote client (tui_gateway/contracts/tools_mcp_plugins.py:384-606) — `a sign-in takes only its own state, from the browser or from the client, and then tests the server` (packages/rpc/groups_tests.blood)

### 3.5 Hosted connectors

- [x] TLE-100 Tool `manage_connections` (toolset `connections`) with schema of section 4.2; description text exactly (tools/connectors/tool.py:152-311)
- [x] TLE-101 `action` default `status`; hosted: display, status, connect, reconnect, rename; MCP (need `mcp:true`): install, enable, disable, remove, authorize; disconnect is never offered (targets.py:16-18, tool.py:118-146)
- [x] TLE-102 Target validation: MCP names `^[a-z0-9][a-z0-9_-]{0,63}$`, alias `^[a-z0-9][a-z0-9-]{0,31}$`, env keys `^[A-Za-z_][A-Za-z0-9_]{0,127}$`, one aliased target per call, install needs exactly one of url/command, URL https or loopback http, raw secrets (sk-, ghp_, github_pat_, xoxb-, AIza, AKIA, ...) refused, `mcp-remote` refused (targets.py:23-47,255-470)
- [x] TLE-103 `status` returns `{connectors, mcp_servers, hosted_available?, hosted_error?, unknown?, hint?}` with `kind`, `state`, `query` filters (tool.py:47-116)
- [x] TLE-104 Target states pending/initiated/connected/skipped/failed/expired/not_connected, transitions per actor; reasons all_resolved/continue/deadline/interrupt (contract.py:12-74)
- [x] TLE-105 A card operation blocks the tool call until resolved, Continue, interrupt or 600 s deadline; watcher ticks 5 s (hosted 1 s), account read timeout 1-10 s (operation.py:19, run.py:30-32,181-210, managed.py:24-29,219)
- [x] TLE-106 Events `connection.request` (snapshot with deadline_at, timeout_seconds 600) and `connection.update`; RPCs `connection.respond`, `connectors.operation.status`, `connectors.operation.wake`, `connectors.list`, `connectors.connect` (operation.py:284-295, tui_gateway/methods_connectors.py:300-450)
- [x] TLE-107 RPCs `connectors.tools`, `connectors.catalog`, `connectors.accounts`, `.rename`, `.remove`, `connectors.policy.get/set` (tui_gateway/methods_connectors_account.py:51-232)
- [x] TLE-108 MCP actions require consent, are read-only in cron/headless, write `mcp_servers`, secrets go to `.env` via masked card (`env_keys`); config prepare wait 30 s (mcp.py:43-60, mcp_ops.py, mcp_launch.py)
- [x] TLE-109 `manage_catalog{action: search|install, kind: plugin|skill, query, items[{kind,id}], reason}`; search limit 10; unknown keys rejected; outside desktop returns NOT_HERE text (catalog_tool.py:19-200)
- [x] TLE-110 `tools.connectors` config: bool or `{enabled: true, disabled_connectors: [slug] | "a,b"}`; per profile; concurrent writes use compare-and-swap, 5 attempts (gateway/config.py:30-110)
- [x] TLE-111 Availability: enabled and (guest identity or pending guest, or portal `managed_tools` claim); otherwise the tool is absent from the schema (gateway/config.py:119-150)
- [ ] TLE-112 First hosted action creates the guest identity; failure text "Hosted connectors could not be set up. ..." (gateway/config.py:153-190)
- [x] TLE-113 Model-facing names `connectors__<connector>__<TOOL>` (vendor prefix stripped; both forms tried); whitespace or BOM in name = malformed (gateway/names.py:19-65)
- [x] TLE-114 At most 10 connector calls per batch: "too many calls: {n} > max 10. Retry with fewer calls per batch."; each call runs its own hooks/approval with id `<id>#<pos>`; interrupt fills remaining with INTERRUPTED (dispatch.py:46-92, config.py:26)
- [x] TLE-115 Execute: `x-idempotency-key` UUID, one retry on 502/503/504 with same key, 429 wait <=10 s else returned; timeouts execute 60 s, search 30 s (no retry), schemas 10 s, storage 60 s (gateway/client.py:50-72,590-645)
- [x] TLE-116 Older gateways rejecting the single-call form get the array form, remembered per origin (client.py:66-68,605-650)
- [x] TLE-117 Result asking for a data-use condition outside {no_training, zero_retention} is withheld with code RESULT_WITHHELD and fixed text (client.py:68-75,835; wire.py:309)
- [x] TLE-118 401/403 -> sign-in, 404 -> silently local-only, 409 -> may have run, 429 -> rate limit; "outcome unknown" codes never replayed (gateway/errors.py:193-260, wire.py:124-160)
- [ ] TLE-119 File inputs (`file_uploadable`, `file_download_target` = true|"directory") are uploaded/staged and downloaded; limits 100 MiB/file, tree 1 GiB and 5000 files; download 50 MiB/file, 200 MiB and 20 files total; directory published only after all verify; secrets in files refused (FILE_SECRET_DETECTED) (gateway/files.py, file_schema.py, downloads.py:29-31, wire.py)
- [x] TLE-120 Native-schema cache 300 s / 512 entries; unconnected/unreachable hints for tool search (gateway/bridge.py:43-62)
- [x] TLE-121 Write approvals show a summary of email/chat effects; approval is refused if the account changed before send (effects.py:241-515)
- [x] TLE-122 Connector results are marked untrusted content when the gateway says so (dispatch.py:31-33)
- [ ] TLE-123 Every gateway request carries `Authorization: Bearer`, `User-Agent`, `x-request-id`, `x-nous-hermes-session|turn|tool-call`; execute adds `x-hermes-file-delivery: 1` (client.py:760-780, managed_gateway_identity.py:27-112)
- [x] TLE-124 `TOOL_GATEWAY_USER_TOKEN`, `TOOL_GATEWAY_SCHEME` (http|https), `TOOL_GATEWAY_DOMAIN`, `<VENDOR>_GATEWAY_URL`, `CONNECTOR_GATEWAY_URL` override origins `https://<vendor>-gateway.nousresearch.com`; a 401 bearer is refused for the process (managed_tool_gateway.py:27-200, managed_gateway_auth.py)
- [x] TLE-125 `returnTo: hermes-desktop[-dev]` and `op` sent only on the desktop platform (client.py:784-793)

### 3.6 Computer use

- [x] TLE-150 Tool `computer_use` (toolset `computer_use`), schema section 4.3; `action` required (schema.py:10-215) — `tool gates and no supervisor errors`
- [x] TLE-151 Registered only when the selected backend is available: cua: darwin/win32/linux and `cua-driver` binary found (computer_use_tool.py, cua_backend.py:471-473, tool.py:1990-2000) — `driver gate, override repair and telemetry on a fake Wayland desktop`
- [ ] TLE-152 `computer_use.backend` (default `cua`); bundled wins over `$HERMES_HOME/plugins/<name>`; unknown: "computer_use.backend is '{n}', but that computer-use provider is not installed (available: ...)..." (plugins/computer_use/__init__.py)
- [ ] TLE-153 Config `computer_use.`: cua_telemetry false, autostart false (Windows logon task), native_wayland false, max_image_dimension 1456, capture_after_mode som, ax_max_elements 200 (0=driver default), no_overlay null(auto), permission_mode standard|bounded, capability_manifest (config_defaults.py:2445-2495)
- [x] TLE-154 `HERMES_CUA_DRIVER_CMD` overrides the binary; driver must be >=0.20.0 and its manifest list the needed flags, else repair text (cua_backend_driver.py:20-160, cua_backend.py:385-400) — `driver contract refuses old versions and missing flags; driver gate, override repair and telemetry on a fake Wayland desktop`
- [x] TLE-155 Driver env gets `CUA_DRIVER_RS_TELEMETRY_ENABLED=0` unless `cua_telemetry`; `CUA_DRIVER_RS_ENABLE_WAYLAND=1` when native_wayland on Wayland (cua_backend.py:54-55,165-180) — `driver gate, override repair and telemetry on a fake Wayland desktop`
- [ ] TLE-156 Standard mode uses `cua-driver mcp` against the default daemon (macOS: launches signed CuaDriver.app, bundle id and team ids pinned, 15 s start budget); bounded/unrestricted use a private `serve --embedded --socket $TMP/hc-<token>.sock` daemon, stale sockets reaped by lock marker (cua_backend_daemon.py:34-97,229-300,343-400,466-470)
- [ ] TLE-157 `--yolo`/approval bypass switches driver to `unrestricted` with one warning per session; preapproved-only chats stay at configured mode (tool.py:284-318)
- [x] TLE-158 Hard blocks before approval: key combos cmd+shift+backspace, cmd+option+backspace, cmd+ctrl+q, cmd+shift+q, cmd+option+shift+q, win+l, ctrl+alt+del, alt+f4 (split on + or -, aliases); typed `curl|wget ... | sh`, `sudo rm -rf`, `rm -rf /`, fork bomb (tool.py:55-90) — `desktop hard blocks and malformed batches precede all approvals`
- [x] TLE-159 Destructive actions need approval keyed `cua:<action>:<background|foreground>`; bring_to_front/raise_window has its own scope; no human = "BLOCKED: computer_use `{action}` requires approval but ..." (tool.py:640-690) — `desktop approval scopes separate window raises and input modes`
- [x] TLE-160 `bring_to_front` requires `delivery_mode=foreground` (code bring_to_front_requires_foreground) (tool.py:80-82) — `desktop approval scopes separate window raises and input modes`
- [x] TLE-161 `run_steps`: 1-16 input steps on the captured window, only first may use an index, all approvals before the first, stops on failure; per-step shape checks, amount 1-50 (tool.py:92-135,620-640) — `desktop approval scopes separate window raises and input modes; desktop batch gets all approvals before sending and stops at first failure`
- [x] TLE-162 Capture modes som (screenshot + numbered elements), vision, ax; default 100 elements surfaced, rest spilled to a file, labels cut at 120 chars, max 20 spill/capture files (tool.py:1537-1545) — `MCP captures select som vision and ax and spill dense element lists; desktop wait and capture limits preserve characters and evict old files`
- [ ] TLE-163 Result: JSON string for text-only; captures return `{_multimodal:true, content:[text,image_url], text_summary}`; includes `screenshot_path` under HERMES_HOME (owner-only dir) (tool.py:1-5,1780-1850)
- [x] TLE-164 An identical frame for the same target is omitted with a "screen unchanged" note, at most 2 in a row, per session (tool.py:240-262) — `MCP pipe keeps frames apart, binds the captured window and omits at most two images`
- [ ] TLE-165 Non-vision main model or refused images: capture described by aux vision (image shrunk to 1456 px with scale note) (tool.py:1887-1960)
- [ ] TLE-166 Each result carries a `verdict` with the next step; never repeat confirmed input (schema.py:170-185, tool.py)
- [ ] TLE-167 Idle backends released after the Bot Desktop idle window, swept every 60 s; per-session isolation (tool.py:225-235)
- [x] TLE-168 Unknown action: "unknown action 'x' — did you mean 'key'? ..." (hotkey/press_key/type_text...) (tool.py:1406-1425) — `desktop hard blocks and malformed batches precede all approvals`
- [x] TLE-169 `wait` seconds max 30 (schema.py) — `desktop wait and capture limits preserve characters and evict old files`
- [ ] TLE-170 `action=program` (only with local QuickJS and cua backend): JS <=32 KiB, state <=16 KiB, output <=64 KiB, 16 MiB memory, 0.5 s per slice, <=16 queued inputs, <=4 yields, no host bindings (program.py:14-60, program_worker.py:200-215, schema.py:190-226)
- [ ] TLE-171 `hermes computer-use install|status|doctor [--include --skip --json]|permissions status|grant|screen status|start|stop|install` (hermes_cli/subcommands/computer_use.py:125-185, computer_use_screen.py:105-130) [CLI area]
- [ ] TLE-172 Calls on a paired user device run cua-driver there (cua_backend_device.py)

### 3.7 Browser

- [x] TLE-200 Tool `browser_exec` (toolset `browser-use`), schema section 4.4; hidden unless the harness is importable and the session has the `terminal` toolset (browser_use_cli.py:1385-1442) — `tool gates and no supervisor errors; browser_exec drives a private Chromium with the installed Python harness`
- [x] TLE-201 Description = header (base + vision | text-only | Lightpanda variant) + pinned helpers digest, rebuilt per config (browser_use_cli.py:1300-1383) — `browser_exec schema variants, session names and timeouts`
- [ ] TLE-202 `local: boolean` property appears only when `browser.use_real_profile` is consented (browser_use_cli.py:1366-1383)
- [x] TLE-203 `timeout_s` default 300, min 5, max 1800; stderr cap 4000 chars + "… (stderr truncated)"; output secrets redacted (browser_use_cli.py:125-128,1262-1285) — `browser_exec schema variants, session names and timeouts; browser_exec gates scripts, scans literals and honors stop before startup; browser_exec uses the local script guard and redacts both output streams`
- [x] TLE-204 Result `{success, output, workspace, session?, stderr?, screenshot_path?}`; a printed image path returns the image natively when the model has vision (browser_use_cli.py:1268-1292) — `browser_exec drives a private Chromium with the installed Python harness; browser_exec uses the local script guard and redacts both output streams; browser_exec selects only the last fresh image printed inside its workspace`
- [x] TLE-205 `session` name `^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$`, else "Invalid session name ..."; named sessions have own daemon and browser; unnamed get a per-conversation tab (browser_use_cli.py:61,85-123,1156-1165) — `browser_exec schema variants, session names and timeouts; browser_exec drives a private Chromium with the installed Python harness`
- [ ] TLE-206 Workspace persists across calls (`$BH_AGENT_WORKSPACE`), `agent_helpers.py` and `.env` there are loaded only after approval of the exact content; listing max 256 KiB (exec_workspace.py:27-30, browser_use_cli.py:329)
- [x] TLE-207 The code passes the same approval guard as terminal commands; unshowable content is refused (browser_use_cli.py:1090-1115) — `browser_exec uses the local script guard and redacts both output streams; browser_exec drives a private Chromium with the installed Python harness`
- [x] TLE-208 A stop before start: "browser_exec did not run: a stop was requested before it started." (browser_use_cli.py:1082) — `browser_exec gates scripts, scans literals and honors stop before startup`
- [ ] TLE-209 Session precedence: `BU_CDP_*` env > `/browser connect` > `BROWSER_CDP_URL` > `browser.cdp_url` > local sidecar for private URL > cloud provider (falls back to local, marked) > local (session.py:1-18,291-300) — the order up to `browser.cdp_url` and the cloud provider with its local fallback: `CDP endpoints take precedence in operator, live, legacy and config order`. Open: a run of the local browser beside a cloud one (`cloud outage is disclosed and private URLs use a separate local browser` needs an installed Chromium)
- [ ] TLE-210 Config `browser.`: inactivity_timeout 120 (env BROWSER_INACTIVITY_TIMEOUT), command_timeout 30, headed false, allow_private_urls false, engine auto|lightpanda, executable_path, chromium_sandbox auto|required, user_data_dir, chromium_args[], auto_local_for_private_urls true, cdp_url, use_real_profile false, real_profile_autoclose false, real_profile_browser, real_profile_pin, dialog_policy must_respond, dialog_timeout_s 300, cloud_provider, camofox{} (config_defaults.py:396-450, session_cloud.py) — `Chromium flags are read from a list or a text, and an unknown engine is Chromium`, `CDP endpoints take precedence in operator, live, legacy and config order`. Open: `use_real_profile` and its three keys (TLE-216), `engine: lightpanda` (TLE-215)
- [x] TLE-211 Local Chromium flags as launcher.py:41-58; DevTools port read from `DevToolsActivePort`; first launch waits >=120 s; `--password-store=basic` only for the packaged build; log `hermes-chromium.log` (launcher.py:41-66) — `the person's Chromium flags are handed on, with one list of switched off features`, `browser review headed and headless launches isolate HOME keys and keyring`. The packaged build does not exist in the port: `--password-store=basic` goes to throwaway profiles, never to one that is kept
- [x] TLE-212 Sandbox: `--no-sandbox --disable-dev-shm-usage` only when needed and not `required`; refusal text (launcher.py:41,127-400) — `browser review required sandbox refuses restricted hosts before starting Chromium; browser required sandbox rejects configured bypass switches before launch`
- [x] TLE-213 Persistent profile shared across processes via `.holders.lock`; last holder stops the browser (launcher_holders.py:36-211) — `persistent Chromium shares one browser and only the last holder stops it` and a two-process loopback run with both exit orders
- [ ] TLE-214 Idle sessions cleaned after inactivity_timeout; orphan reap every 300 s; 3 cleanup failures give up; shared browser max 20 tabs, idle tab 1800 s (session_lifecycle.py:33-35, session.py:46-57) — idle browsers close every 30 s without a turn, and one conversation's script holds up no other: `a conversation at work with its browser blocks neither another one nor the sweep`. Open: browsers a crashed Hermes left behind, and the limits for tabs of a shared browser
- [ ] TLE-215 Lightpanda: one `lightpanda serve` per session, ready 10 s, no screenshots, install hint (lightpanda.py:25-30)
- [ ] TLE-216 Real profile: copies Local State/cookies/prefs of the last used Chromium profile into `~/.hermes/browser-profile/`; turning consent off deletes it; unusable profile => fresh signed-out browser with note; Windows autoclose asks first (session_real_profile.py:27-66, config_defaults.py:423-441)
- [x] TLE-217 Providers: browserbase (`BROWSERBASE_API_KEY`, `_PROJECT_ID`, `_BASE_URL`, `_PROXIES` true, `_ADVANCED_STEALTH` false, `_KEEP_ALIVE` true, `_SESSION_TIMEOUT` ms; POST /v1/sessions, retries without keepAlive/proxies on 402; release REQUEST_RELEASE) (plugins/browser/browserbase/provider.py) — `Browserbase drops keepAlive then proxies only on HTTP 402; direct cloud provider create and release routes`
- [ ] TLE-218 browser-use provider: `BROWSER_USE_API_KEY` or managed gateway, base https://api.browser-use.com/api/v3; managed sessions have timeout and proxy country defaults (plugins/browser/browser_use/provider.py:25,80-159)
- [x] TLE-219 firecrawl provider: POST {FIRECRAWL_API_URL|https://api.firecrawl.dev}/v2/browser {ttl}, `FIRECRAWL_BROWSER_TTL` 300 (plugins/browser/firecrawl/provider.py:4,55-69) — `Firecrawl reads the API URL and TTL with production defaults; direct cloud provider create and release routes`
- [x] TLE-220 Tool `browser_cdp{method!, params, target_id, frame_id, timeout=30 max 300}`; offered only when a static CDP URL is set; `frame_id` routes through the supervisor's live session (browser_cdp_tool.py:442-519) — `tool gates and no supervisor errors; loopback CDP ignores unrelated ids, retains events and reports disconnect`
- [x] TLE-221 Tool `browser_dialog{action!: accept|dismiss, prompt_text, dialog_id}`; no supervisor: fixed error text (browser_dialog_tool.py:20-105) — `tool gates and no supervisor errors; loopback CDP ignores unrelated ids, retains events and reports disconnect`
- [ ] TLE-222 Dialog policy must_respond|auto_dismiss|auto_accept, auto-dismiss after 300 s, 20 recent kept, bridge host `hermes-dialog-bridge.invalid` for backends that auto-dismiss (supervisor_dialogs.py:46-68)
- [x] TLE-223 Frame tree: max 30 entries, OOPIF depth 2; supervisor gives up after 5 reconnect failures (supervisor_frames.py:20-23, supervisor.py:41) — `frame tree limits children to thirty and out of process depth to two; CDP reconnect drops stale frames and never replays input, then stops after five failures`
- [x] TLE-224 URL rules, in order: cloud metadata always blocked; private/internal blocked unless local backend, sidecar or `allow_private_urls`; then website blocklist. URL containing a secret: "Blocked: URL contains what appears to be an API key or token. ..." (browser_url_policy.py:34-35,109-133) — `browser policy distinguishes metadata from private URLs and denies file navigation; browser review wildcard includes www and rules ignore case`
- [x] TLE-225 `browser_exec` URL literals in code are pre-scanned (including scheme-relative and IPv6 forms) (browser_url_policy.py:40-52,158-205) — `browser_exec gates scripts, scans literals and honors stop before startup`
- [x] TLE-226 `security.website_blocklist {enabled:false, domains[], shared_files[]}`, host rules with `www.` stripped, 30 s cache; `security.fake_ip_ranges` (website_policy.py:24-60, config_defaults.py:1674-1693) — `browser profile delegates rules, shared file expiry and proxy ranges to net`
- [ ] TLE-227 Tool `browser_vault{action!: list|fill|save_login|enter_code|unlock, handle, backend: onepassword|bitwarden, label, target: browser|preview}`; secrets never enter the transcript; fill refused unless page origin matches; card fill asks confirmation (browser_vault_tool.py:1270-1379)
- [x] TLE-228 `/browser` connect/disconnect/status, RPC `browser.manage{action}` (error 4015 unknown action); default CDP port 9222 (tui_gateway/methods_tools.py:1246-1259, hermes_cli/browser_connect.py:38,1510-1600) — `browser connect looks up the running browser, says hello to it and every conversation then uses it`, `connect without a running browser starts one and says what to do when none stays`, `browser management status is offline and disconnect restores configured endpoint`, `browser management normalizes localhost and preserves explicit WebSocket targets`. Differences: the started browser gets the display and language variables only, not Hermes's keys, and browsers installed in Windows are not looked for
- [x] TLE-229 Bot Desktop lease: page ops refused while a human has taken over (browser_vault_tool.py:1310-1325) — `loopback CDP ignores unrelated ids, retains events and reports disconnect; vault discloses only metadata and refuses mismatched origins, unconfirmed cards and takeover`
- [ ] TLE-230 Screenshot helpers bound PNG 10 s then JPEG 60 s; hidden tab activation policy (tools/browser_use_shot.py:24-25,147-153)

### 3.8 Web search, extract, x_search

- [x] TLE-400 Tool `web_search{query!, limit: 1..100 = 5}`; returns `{success, data:{web:[{title,url,description,position}]}}` or `{success:false, error}`; vendors cap at 20; 100k result cap (web_tools.py:555-575,599-604, plugins/web/_common.py:20-60) (hermes.web tests “web tools match upstream search and extract strings byte for byte” and “asking for many results asks each service for as many as it gives”)
- [x] TLE-401 Tool `web_extract{urls[] max 5!, char_limit >=2000}` (web_tools.py:577-613) (hermes.web test “web, vision and generation schemas use the upstream required fields and limits”)
- [ ] TLE-402 Backend choice: `web.search_backend`/`web.extract_backend` > `web.backend` > autodetect order tavily, perplexity, exa, parallel, keenable, firecrawl, managed gateway, searxng, brave-free, ddgs, plugin, keyless, firecrawl; a configured name is never silently replaced (web_tools.py:102-196) (keys, disabled plugins and the free services: hermes.web test “among several keys the documented order decides, and a disabled plugin is passed over”; a failed call is served by the free tier only for that call. Open: the managed gateway, ddgs and plugin providers are not ported and so not in the order)
- [ ] TLE-403 `nous` selection: search via managed Perplexity fast, extract via managed Firecrawl (web_tools.py:140-196, perplexity/provider.py:25,99) (not ported: the choice is kept, the failure says so, and the free tier serves the call)
- [x] TLE-404 Keyless ring exa, parallel, firecrawl, keenable rotates, fails over on rate limit/401/402/403/5xx; `web.keyless_fallback` true, `web.keyless_rescue` true, `web.provider_tier.<v>` free|paid; MCP endpoints https://mcp.exa.ai/mcp, https://search.parallel.ai/mcp, https://api.keenable.ai; 30 s; no user identifiers sent (keyless_mcp.py:1-200,374-460) (hermes.web tests “the free walk passes a limit hidden in a good answer, starts elsewhere next time and stops on a bad query”, “one failed call of the chosen service is served by the free tier and says so” and “a page no service could read is tried once more for free, a page that refused is not”. The walk starts at Exa in a new process, upstream starts anywhere)
- [x] TLE-405 Env keys/URLs: TAVILY_API_KEY, TAVILY_BASE_URL (https://api.tavily.com, 60 s); PERPLEXITY_API_KEY, PERPLEXITY_BASE_URL (60 s); EXA_API_KEY; PARALLEL_API_KEY, PARALLEL_SEARCH_MODE=agentic; KEENABLE_API_KEY; FIRECRAWL_API_KEY, FIRECRAWL_API_URL (60 s, keyless cloud allowed); SEARXNG_URL (15 s); BRAVE_SEARCH_API_KEY (15 s) (plugins/web/*/provider.py) (addresses, keys and bodies: hermes.web test “loopback providers receive exact credentials and payloads and return decoded results”. The person's own server on this machine is reached, by nobody else: `a search server of the person's own is reached`, `the model gets no address of this machine or a cloud's metadata through web_extract, not the own server's either`, `a redirect of the own server is not followed`)
- [x] TLE-406 Missing-key error texts per vendor, keys masked in errors (plugins/web/exa/provider.py:19, parallel:21, tavily:76, _common.py:51) (hermes.web tests “a missing key names the variable and where to get it, for each search service” and “a refusal shows what the service said, without a key it repeats”)
- [x] TLE-407 Extract gates in order: URL item shape ("Invalid URL item at index {i}: ..."), secret-in-URL, SSRF, website policy; cache hits never skip gates; 120 s default timeout; "Extract backend returned no result for this URL"; anti-bot challenge pages (<=2000 chars, known titles/phrases) become an error; empty body is an error (web_tools_extract.py:24-110) (hermes.web tests “extract gates run before HTTP and before reuse of the final URL”, “extract bounds dispatch, preserves timeout text and sends IDNA URLs” and “extract excludes empty pages, challenges, binary bodies and origin errors from cache”)
- [x] TLE-408 Truncation: budget `web.extract_char_limit` 15000 clamped 2000..500000; head+tail on line boundaries plus footer with stored path and `read_file` call; stored copy <=2,000,000 chars in `cache/web/<host>-<sha10>.md`; base64 images become `[IMAGE]` (web_tools_truncate.py:20-135) (hermes.web tests “extract clamps each caller budget even on cache hits”, “page windows count characters and point to the first omitted line” and “inline images preserve alt text and leave real links untouched”)
- [x] TLE-409 Cache: `web.cache_enabled` true, `cache_ttl_minutes` 20, `cache_exempt_hosts`; search memo single-flight, limit buckets 10/20/50/100; extract index `extract-index.json` max 500; only successes (web_result_cache.py:28-33) (hermes.web tests “search flights expire, failures unlock and 10 20 50 100 limits have separate buckets”, “extract cache expires, respects host exclusions and retains the newest 500 entries” and “one-shot extract rescue never populates the paid cache”)
- [x] TLE-410 PDF URLs extract through the same tool (web_tools.py:579) (hermes.web test “a PDF address goes to the service like a page, and a sixth address is left out”; the service turns the PDF into text, as upstream)
- [ ] TLE-411 `openai-native` backend: search only on the Codex Responses transport, else fixed error text (openai_native/provider.py:20-75) (the fixed error text: hermes.web test “native search and unknown providers never fall through to a keyed provider”. Open: the native tool on the Codex transport)
- [x] TLE-412 Tool `x_search{query!, allowed_x_handles[<=10], excluded_x_handles, from_date, to_date, enable_image_understanding=false, enable_video_understanding=false}` (x_search.py:290-336) (hermes.web tests “web, voice and media schemas match the upstream captures” and “x_search sends the configured model, effort and time, and tries again only when that can help”)
- [x] TLE-413 `x_search.{provider: null|xai|xai-oauth, model grok-4.5, reasoning_effort, timeout_seconds 180 (min 30), retries 2}`; POST xAI Responses API (config_defaults.py:2340-2346, x_search.py:38-290) (hermes.web tests “x_search sends the configured model, effort and time, and tries again only when that can help” and “x_search prefers the API key unless explicitly routed through xAI OAuth”)
- [x] TLE-414 xAI web search backend via Responses `web_search`, base https://api.x.ai/v1 (plugins/web/xai/provider.py:2,76) (hermes.web test “loopback providers receive exact credentials and payloads and return decoded results”)
- [ ] TLE-415 ddgs: 10 s, isolated worker process (plugins/web/ddgs/provider.py:47)

### 3.9 Vision

- [x] TLE-450 Tool `vision_analyze` (toolset `vision`): params `image_url` string, `question` string, `region` int[4] `[x1,y1,x2,y2]` in original-image pixels; required `image_url`,`question` (tools/vision_tools.py:1040-1085) (hermes.web test “web, vision and generation schemas use the upstream required fields and limits”)
- [x] TLE-451 The `region` crop is applied to the original pixels before any downscaling (tools/vision_tools.py:1040-1085) (hermes.web test “vision crops original pixels and sends a multimodal side request”) (hermes.web test “a region is cropped from the original pixels before anything is scaled down”) (hermes.web test “large native images shrink to JPEG with original coordinate scale”)
- [ ] TLE-452 The tool is offered when the main model has a native tool-result image path or an auxiliary vision client resolves (tools/vision_tools.py:1029-1035) (audit: the tool is always offered: `hermes.core.SideModel` cannot say whether a vision route resolves)
- [x] TLE-453 Native path attaches pixels to the main model; it is vetoed for providers whose profile has `supports_vision_tool_messages=False` and for Google-API Gemini models older than 3 (tools/vision_tools.py:540-560) (hermes.web test “native vision respects routing vetoes and embed limits”)
- [x] TLE-454 Aux path prompt is "Fully describe and explain everything about this image, then answer the following question:\n\n{question}"; model from `auxiliary.vision.model`, then env `AUXILIARY_VISION_MODEL` (tools/vision_tools.py:1087-1110) (hermes.web test “the side model gets the upstream prompt, temperature and configured vision model”)
- [x] TLE-455 `auxiliary.vision` defaults: timeout 120 s, `download_timeout` 30 s; env `HERMES_VISION_DOWNLOAD_TIMEOUT` overrides (hermes_cli/config_defaults.py:716; tools/vision_tools.py:96-99) (audit: download timeout and its env override work; the 120 s side-call timeout belongs to the side-model routes) (hermes.llm test “a summary may stay silent as long as the compression settings allow, on either try” (the vision call waits 120 s) and hermes.web test “a download is tried three times when that can help, and waits as long as configured”)
- [x] TLE-456 Downloads are capped at 50 MB and send a browser (Chrome/120) User-Agent (tools/vision_tools.py:102,160) (hermes.web test “vision download enforces a 50 MiB cap and browser header before decoding”)
- [x] TLE-457 Concurrent vision work is bounded by `HERMES_VISION_MAX_CONCURRENCY`, else `auxiliary.vision.max_concurrency`, else CPU count (tools/vision_tools.py:119-125) (hermes.web test “encoding slots come from the environment, the config, then the cores”)
- [x] TLE-458 Payload limits: 20 MB base64 hard cap, long edge 1568 px for embeds, 5 MB resize target (tools/vision_tools.py:372-386) (hermes.web tests “a refused large image is resized to 5 MB and sent again, and nothing over 20 MB is sent” and “a region is cropped from the original pixels before anything is scaled down”)
- [x] TLE-459 Over-budget images halve dimensions (64 px floor) up to 4 times; JPEG also steps quality 85/70/50 (tools/vision_tools.py:441-480) (hermes.web test “an image over its byte budget is halved, never under 64 px”)
- [x] TLE-460 Accepted image types are sniffed by magic number; Anthropic-bound images are limited to jpeg/png/gif/webp; animated inputs validate at most 100 frames and 100,000,000 aggregate pixels (tools/vision_tools_image_prep.py:20-47,247-248) (hermes.web tests “the type comes from the first bytes, and too many animation pixels are refused” and “raster sniffing converts BMP and rejects excessive GIF frame counts”)
- [x] TLE-461 Config `vision.embed_target_bytes` default 262144, clamped 64 KiB..4 MiB (hermes_cli/config_defaults.py:1162-1172; tools/vision_tools_history_budget.py:26-33) (hermes.web test “native vision respects routing vetoes and embed limits”)
- [x] TLE-462 Config `vision.max_calls_per_image`: null means 3 in subagents and unlimited in the main agent; 0 means unlimited (hermes_cli/config_defaults.py:1162-1172) (hermes.web test “native image limits count crops per session and release failed loads”)
- [ ] TLE-463 Config `vision.replay_recent_images` default 3 (hermes_cli/config_defaults.py:1162-1172) (audit: user images are replayed when the agent rebuilds a turn, which is not in the media packages)
- [x] TLE-464 `agent.image_input_mode` = `auto|native|text`; `auto` picks `text` when an explicit `auxiliary.vision` backend is set, else by model vision support (agent/image_routing.py:4-12,504-520) (shared with the agent area) (hermes.web test “native vision respects routing vetoes and embed limits”)
- [x] TLE-465 A truncated aux answer gets the appended note "[Incomplete: the vision model hit its output limit (finish_reason=length) before finishing, so the analysis above is cut off. Ask a narrower question, or crop an image with `region`, to get the rest.]" (tools/vision_tools.py:875-878) (hermes.web test “an answer cut at the output limit says so, and an empty one names the limit”)
- [x] TLE-466 Aux failures map to fixed user-readable texts (credits/payment, unsupported vision, invalid image) and the result carries `success`, `error`, `analysis_length`, `model_used`, `image_size_bytes`/`video_size_bytes` (tools/vision_tools.py:836-872) (the listed length, model and size fields are upstream’s debug log, not the reply; the reply is `success`, `analysis`, `error`, `scale_note`) (hermes.web tests “vision failures explain payment, capabilities, bad images and oversized video” and “an answer cut at the output limit says so, and an empty one names the limit”)
- [x] TLE-467 Tool `video_analyze` (toolset `video`): `video_url`, `question`, both required (tools/vision_tools.py:1247-1291) (hermes.web test “web, vision and generation schemas use the upstream required fields and limits”)
- [ ] TLE-468 Video types mp4, webm, mov, avi, mkv, mpeg/mpg; base64 cap 50 MB with a warning above 20 MB (tools/vision_tools.py:1125-1140) (audit: types, cap and refusals match upstream (hermes.web test “videos keep the upstream types, refuse others by name and say when they are too large”); only the log warning above 20 MB is missing)
- [x] TLE-469 `video_analyze` model: `auxiliary.video` then `auxiliary.vision`, env `AUXILIARY_VIDEO_MODEL` then `AUXILIARY_VISION_MODEL`; prompt asks for visuals, motion, audio cues, on-screen text and transitions (tools/vision_tools.py:1272-1281) (hermes.web test “the side model gets the upstream prompt, temperature and configured vision model”)
- [ ] TLE-470 For endpoints that reject raw video, ffmpeg sends at most 24 frames (12 MiB total) and 120 s of audio (1 KiB..10 MiB), 60 s ffmpeg timeout, 300 s hosted (tools/vision_tools_video_prep.py:23-29) (audit: no frame and audio sampling for endpoints that reject raw video)
- [ ] TLE-471 Media references resolve from data:, http(s), local path or the task's sandbox; ingest cap 50 MB, host read cap 250 MB; http fetches pass the SSRF/website policy (tools/image_source.py:24-27,234) (audit: data:, http(s), file://, ~ and local paths work; sandbox reads are not ported)

### 3.10 Image generation

- [x] TLE-480 Tool `image_generate` (toolset `image_gen`): `prompt` required; `aspect_ratio` enum `landscape|square|portrait`, default `landscape` (16:9, 1:1, 9:16) (tools/image_generation_tool.py:569-600,1023-1030) (hermes.web test “web, vision and generation schemas use the upstream required fields and limits”)
- [x] TLE-481 Schema is rebuilt per active model: `image_url` and `reference_image_urls` (maxItems = model cap) only if it can edit; `upscale` only if supported (tools/image_generation_tool.py:965-1020) (hermes.web test “the image schema offers only what the active model can do”)
- [x] TLE-482 Optional controls appear only when the model declares them: `creativity` raw|low|medium|high, `thinking` fast|high, `resolution` 1K|2K, `intensity`/`complexity`/`movement` int -100..100 (tools/image_generation_tool.py:910-963) (hermes.web test “creative controls and style wording appear only for models that declare them”)
- [x] TLE-483 Style-reference models use a different prompt/image_url description and lead sentence (tools/image_generation_tool.py:937-952,982-987) (hermes.web test “creative controls and style wording appear only for models that declare them”)
- [x] TLE-484 Result: `{success, image, model, prompt, aspect_ratio, modality, provider}`; `image` is a URL or absolute path; failure adds `error`, `error_type` with `image: null` (agent/image_gen_provider.py:112-145) (hermes.web test “plugin answers carry the same fields on success and failure”)
- [x] TLE-485 Arguments not in the current schema are still accepted (replayed history), and controls the provider does not declare are dropped silently (tools/image_generation_tool.py:600-660) (hermes.web test “unset and fal use FAL whatever other keys exist, and unlisted arguments are ignored”)
- [ ] TLE-486 Config `image_gen.provider` unset, `fal` or `nous` uses the in-tree FAL pipeline even if other providers have keys (tools/image_generation_tool.py:175-200) (audit: unset and fal proven by hermes.web test “unset and fal use FAL whatever other keys exist, and unlisted arguments are ignored”; `nous` answers that the managed gateway is not ported)
- [x] TLE-487 Unknown provider error: "image_gen.provider='X' is set but no plugin registered that name. Run `hermes plugins list` to see available image gen backends." with `error_type: provider_not_registered` (tools/image_generation_tool.py:668-675) (hermes.web test “an unknown image provider is named in the error and nothing is sent”)
- [x] TLE-488 Config `image_gen.model`; default `fal-ai/flux-2/klein/9b`; retired `fal-ai/gpt-image-1.5` and `fal-ai/gpt-image-2` read as `openai/gpt-image-2` (tools/image_generation_catalog.py:44-60,414) (hermes.web tests “all FAL image schemas match the active upstream catalog including retired aliases” and “FAL image defaults, submit once and poll”)
- [x] TLE-489 The FAL table carries every model id and its size preset/ratio/pixel style: seedream v5 lite|pro, flux-2 klein/pro, ideogram v3/v4 fast|instant, kling-image v3, krea v2 medium|large, nano-banana 2/pro/2-lite/3, qwen-image, recraft v4.1/v4 pro, z-image turbo, gpt-image 1.5/2/2.5/2.6, grok-imagine-image v2 (tools/image_generation_catalog.py:44-452) (hermes.web test “every FAL model keeps its size style and reference cap”)
- [x] TLE-490 `upscale` runs `fal-ai/clarity-upscaler` at factor 2 with the listed fixed parameters (tools/image_generation_catalog.py:444-452) (hermes.web test “upscale runs the clarity upscaler at factor 2 and keeps the original when it fails”)
- [x] TLE-491 Provider `openai` (`OPENAI_API_KEY`): tiers `gpt-image-2-low|medium|high`, default medium, 60 s download timeout (plugins/image_gen/_common.py:21-36; plugins/image_gen/openai/__init__.py:49,107,136) (hermes.web test “OpenAI quality tiers and custom model names”)
- [x] TLE-492 Provider `openai-codex` (Codex OAuth): at most 16 reference images of 25 MB each, error bodies truncated to 500 chars (plugins/image_gen/openai-codex/__init__.py:36-39,128) (hermes.web test “Codex enforces the sixteen image and 25 MiB caps and clips API errors to 500 characters”)
- [x] TLE-493 Provider `openrouter` (`OPENROUTER_API_KEY`): default `openai/gpt-5.4-image-2`, at most 3 reference images, 300 s per image, 20 s connect (plugins/image_gen/openrouter/__init__.py:31-64) (hermes.web test “OpenRouter falls back to its second model only from the default, and takes three references”)
- [ ] TLE-494 Provider `krea` (`KREA_API_KEY` or managed): `https://api.krea.ai`, models krea-3, krea-2-medium (default), krea-2-large, krea-2-medium-turbo; env `KREA_IMAGE_MODEL`; 10 style refs (4 for krea-3), 3 MiB local ref, poll ≤5 s interval up to 180 s (plugins/image_gen/krea/__init__.py:31,63-88) (audit: direct `KREA_API_KEY` use proven by hermes.web tests “Krea picks its model, caps references and reports how a job ended” and “Krea style controls and direct polling”; the managed Krea gateway is not ported)
- [x] TLE-495 Provider `meta-ai`: `https://api.meta.ai/v1`, `muse-image-1.0`, env `META_IMAGE_MODEL` (plugins/image_gen/meta-ai/__init__.py:20,48) (hermes.web test “Meta reads its key aliases and base URL and only draws from text”)
- [x] TLE-496 Provider `deepinfra` (`DEEPINFRA_API_KEY`) is text-to-image only and rejects `image_url`/`reference_image_urls` (plugins/image_gen/deepinfra/__init__.py:80-100) (hermes.web test “DeepInfra draws from text only”)
- [x] TLE-497 Provider `xai`: default `grok-imagine-image`, up to 3 source images, 120 s request, optional hosted storage expiring ≤30 days (plugins/image_gen/xai/__init__.py:41-62; storage.py:13) (hermes.web test “xAI sends at most three sources, stores for at most thirty days and says so once”)
- [x] TLE-498 Generated base64/URL images are written into the Hermes image cache; inline cap 100 MiB (agent/image_gen_provider.py:82-105) (hermes.web tests “inline pictures are cached by their type, up to 100 MiB” and “plugin answers carry the same fields on success and failure”)

### 3.11 Video generation

- [x] TLE-510 Tool `video_generate` (toolset `video_gen`): `prompt` required; `duration` int; `aspect_ratio` enum 16:9|9:16|1:1|4:3|3:4|3:2|2:3|21:9 default 16:9; `resolution` enum 480p|540p|720p|768p|1080p default 720p; no `model` parameter (tools/video_generation_tool.py:36-70; agent/video_gen_provider.py:36-42) (hermes.web test “web, vision and generation schemas use the upstream required fields and limits”)
- [ ] TLE-511 Capability-gated params: `negative_prompt`, `audio`, `seed`, `upscale`, `image_url`, `reference_image_urls`, `reference_video_urls`, `reference_audio_urls`, `model_options` (tools/video_generation_tool.py:392-560) (audit: `negative_prompt`, `audio`, `seed`, `image_url` and `reference_image_urls` are offered and refused by capability; `upscale`, `reference_video_urls`, `reference_audio_urls` and `model_options` outside the avatar are not ported)
- [ ] TLE-512 Source-clip params `video_url`, `source_request_id`, `audio_url` only for models that declare the operation (tools/video_generation_tool.py:428-445) (audit: only the avatar's `audio_url` is ported; clip editing and extension (`video_url`, `source_request_id`) are refused for every model)
- [x] TLE-513 Passing `operation` returns "`operation` is not a video_generate parameter: pass video_url to edit a clip or …" (tools/video_generation_tool.py:271-276) (hermes.web test “FAL video rejects unsupported controls and declined estimates before submission”)
- [x] TLE-514 Out-of-range duration returns "duration must be from {min} to {max} seconds, not {n}." (tools/video_generation_tool.py:210-213) (hermes.web test “FAL video rejects unsupported controls and declined estimates before submission”)
- [x] TLE-515 Unsupported media returns an error naming the configured provider/model (tools/video_generation_tool.py:280-287) (hermes.web tests “video inputs a model cannot take are refused in the original's words, and a missing provider is named” and “Infinitalk validates speech and face and submits frame counts on the avatar endpoint”)
- [x] TLE-516 Result carries `video` (URL or absolute path) and `request_id` usable as `source_request_id`; the call blocks until done (tools/video_generation_tool.py:414-445)
- [x] TLE-517 Config `video_gen.provider`/`video_gen.model`; unregistered provider → "video_gen.provider='X' is set but no plugin registered that name. Run `hermes plugins list` to see installed video gen backends, or `hermes tools` → Video Generation to pick one." (tools/video_generation_tool.py:71-135)
- [x] TLE-518 Under a sandboxed terminal backend, reference audio must be public HTTPS or data: URLs (tools/video_generation_tool.py:225-236)
- [x] TLE-519 FAL video default `pixverse-v6`; families ltx-2.3/2.5, pixverse-v6, seedance 1.0-pro/1.0-pro-fast/1.5-pro/2.0/2.0-fast/2.0-mini/2.5/2.6, veo3.1, minimax-h3 (-max, -max-turbo, -max-camera), flux-3, grok-imagine-1.5, gemini-omni-flash, kling-v3-turbo and others in the table, each with its own durations/resolutions/aliases (plugins/video_gen/fal/__init__.py:55-281) (bin/old comparison of all 49 FAL_FAMILIES keys, durations, resolutions, aspect ratios, aliases, duration choices and caps, plus hermes.web test “Infinitalk validates speech and face and submits frame counts on the avatar endpoint”) (audit: repo tests only cover pixverse-v6 and infinitalk) (hermes.web test “every FAL video family has upstream's endpoints, durations, resolutions, aspect ratios and aliases” (all 49))
- [ ] TLE-520 Kling multi-shot and elements limits: 6 shots, 3 element angles, 7 elements (4 with video), 50 MiB image, 200 MiB video (plugins/video_gen/fal/kling.py:50-66) (audit: Kling multi-shot and elements are not ported)
- [ ] TLE-521 FAL video operations (extend, motion transfer, avatar, upscale, etc.) each validate their own `model_options` schema (plugins/video_gen/fal/video_ops.py:58-260; creative.py:107-200) (audit: only the avatar operation is ported)
- [x] TLE-522 Before a paid FAL submit, the price is asked from the biller (managed `POST /estimate`, direct `https://api.fal.ai/v1/models/pricing/estimate?expand=account_pricing`, 20 s); ≥ USD 1 or unknown price asks the user (plugins/video_gen/fal/spend.py:1-32,157-173) (direct `FAL_KEY` only, the managed gateway is not ported; where upstream starts the job unasked (yolo, approvals off, nobody watching) the question is asked or the job refused here; hermes.web tests “a paid video starts without a question only below a dollar, and otherwise after a yes for this one job” and “a paid video with an unknown price, a no or a stop is never submitted”)
- [x] TLE-523 Declined spend returns "… so it was not started and nothing was charged. … Do not retry it or start another version unless the user asks."; a stop during the question also cancels (plugins/video_gen/fal/spend.py:147-173) (hermes.web test “a paid video with an unknown price, a no or a stop is never submitted”)
- [ ] TLE-524 FAL queue is polled every 2 s; managed rate-limit retry wait is capped at 30 s (tools/fal_common.py:40-44) (audit: the 2 s poll is in place; the retry wait belongs to the managed gateway, which is not ported)
- [ ] TLE-525 Local media: cap 250 MB, images over 50 MB downscaled; managed route uploads via gateway `/api/uploads/fal` (30 s route timeout; PUT 15/60/300 s connect/read/write); direct route inlines images as data: URLs within 3,500,000 chars (min side 32 px) and uploads video/audio with `FAL_KEY` (tools/fal_media_inputs.py:15-30,46-99,329-331) (audit: images are inlined as data: URLs up to 3,500,000 characters; no downscaling to fit, no managed upload and no direct upload of video or audio)
- [ ] TLE-526 Managed refusal code `FREE_CREDITS_TOOL_NOT_COVERED` is surfaced as its own message; errors say a direct `FAL_KEY` is optional and not to switch models on rate limit (tools/fal_common.py:140-180; tools/fal_media_inputs.py:329-331) (audit: managed gateway not ported)
- [ ] TLE-527 Provider `openrouter`: default `minimax/hailuo-3-max`, `https://openrouter.ai/api/v1`, catalog fetch 10 s, at most 3 image references (plugins/video_gen/openrouter/__init__.py:24-33) (audit: default model, address and three image references are in place; the live catalog is not read, fixed limits stand in)
- [x] TLE-528 Provider `xai`: default `grok-imagine-video`, `https://api.x.ai/v1`, up to 7 reference images, submit 60 s then poll `GET /videos/{request_id}` (30 s) (plugins/video_gen/xai/__init__.py:30-39,286-300)
- [x] TLE-529 Provider `deepinfra`: OpenAI-compatible base `https://api.deepinfra.com/v1/openai`, `DEEPINFRA_API_KEY` (plugins/video_gen/deepinfra/__init__.py)
- [x] TLE-530 Downloaded videos are cached; cap 200 MiB (agent/video_gen_provider.py:222-240)

### 3.12 Text to speech

- [x] TLE-300 Tool `text_to_speech` (toolset `tts`): `text` (required), `output_path`, `speed` 0.25..4.0, `instructions` (tools/tts_tool.py:705-747) (hermes.web test “ElevenLabs adds voice search and makes speaking optional”)
- [x] TLE-301 When ElevenLabs is configured the schema adds `voice_id` and `find_voices`, drops `required`, and swaps the voice sentence (tools/tts_tool.py:686-700) (hermes.web test “ElevenLabs adds voice search and makes speaking optional”)
- [x] TLE-302 `find_voices` object: `query`, `source` library|account, `gender`, `age`, `accent`, `language`, `use_case`, `sort` usage_character_count_1y|trending|cloned_by_count|created_date, `page`, `page_size` 1-100 default 20 (tools/tts_elevenlabs_voices.py:22-60) (hermes.web test “ElevenLabs adds voice search and makes speaking optional”)
- [x] TLE-303 Voice rows are compact with descriptions clipped to 240 chars; search timeout 20 s (tools/tts_elevenlabs_voices.py:27-29) (hermes.web test “voice lookup clips descriptions to 240 characters and flattens labels”)
- [x] TLE-304 Errors: "find_voices needs tts.provider: elevenlabs", "ELEVENLABS_API_KEY not set. Get one at https://elevenlabs.io/", "Invalid ElevenLabs voice_id '…': use a voice_id returned by find_voices." (tools/tts_tool.py:340-365) (hermes.web test “voice bubbles carry Opus media tags and invalid ElevenLabs calls never send”)
- [x] TLE-305 Success result: `success`, `file_path`, `media_tag` (`MEDIA:<path>` lines, prefixed `[[audio_as_voice]]` for voice bubbles), `provider`, `voice_compatible`; failure `{success:false,error}` (tools/tts_tool.py:417-470) (hermes.web test “voice bubbles carry Opus media tags and invalid ElevenLabs calls never send”)
- [ ] TLE-306 Default provider `edge`; built-ins elevenlabs, openai, deepinfra, minimax, xai, mistral, gemini, neutts, kittentts, piper; `nous` and `use_gateway: true` route through the OpenAI path on the managed gateway (tools/tts_tool.py:133,170-182,209-232) (audit: edge is the default and the cloud voices work; `nous`/`use_gateway` need the managed tool gateway, neutts, kittentts and piper the local engines of TLE-322; each answers that it is not ported yet)
- [x] TLE-307 Default output is `<profile>/cache/audio/tts_<timestamp>.<ext>`: `.ogg` for native-Opus providers on telegram/matrix/whatsapp/signal (or a platform that declares it), else `.mp3`; command format wins (tools/tts_tool.py:134-160,183-203,367-384) (no platform here can declare a voice bubble, plugin platforms being unported; command format: hermes.web test “command speech keeps its output format and opts in to voice delivery”) (hermes.web test “the default file is an Ogg only for voices that write Opus on a voice bubble platform”)
- [x] TLE-308 `output_path` is rejected for control characters, an embedded `MEDIA:` directive, `..` traversal, or a write-denied location (tools/tts_tool.py:385-405) (hermes.web test “speech rejects unsafe paths before synthesis, splits text and saves audio”)
- [x] TLE-309 Edge/NeuTTS/MiniMax/xAI/KittenTTS/Piper are ffmpeg-converted to Ogg/Opus (48k mono voip) for bubbles (tools/tts_tool.py:202-203; speech/synthesis/delivery.py:105-108) (NeuTTS, KittenTTS and Piper are not ported, TLE-322) (hermes.web tests “the default file is an Ogg only for voices that write Opus on a voice bubble platform” and “the default voice from edge-tts becomes a bubble through ffmpeg too”)
- [x] TLE-310 Per-request character caps: edge 5000, openai 4096, xai 15000, minimax 10000, mistral 4000, gemini 32000, elevenlabs 10000 (v3 5000, flash v2 30000, flash v2.5 40000), neutts/kittentts 2000, piper 5000, command 5000, unknown 4000; override `tts.<provider>.max_text_length`; longer text is split in order (speech/synthesis/delivery.py:44-104) (hermes.web tests “per-request speech limits follow provider, model and positive overrides” and “speech rejects unsafe paths before synthesis, splits text and saves audio”)
- [x] TLE-311 Delivery packing: discord 10 MiB, telegram 50 MiB, default 10 MiB, safety ratio 0.85, override `tts.delivery_profiles.<platform>` (speech/synthesis/delivery.py:110-145) (hermes.web tests “delivery splits oversized combinations and respects per-platform limits” and “speech rejects unsafe paths before synthesis, splits text and saves audio”)
- [x] TLE-312 Assistant Markdown is cleaned into a spoken script (units, degrees, currencies, links, code) before synthesis (speech/synthesis/text_normalize.py:16-60) (hermes.web tests “the tool speaks the script of an answer, not its markup” and “a written answer becomes a script a voice can read”)
- [x] TLE-313 Edge default voice `en-US-AriaNeural` (speech/synthesis/providers.py:29)
- [x] TLE-314 ElevenLabs defaults: voice `pNInz6obpgDQGcFmaJgB`, model `eleven_multilingual_v2`, streaming `eleven_flash_v2_5`, base `https://api.elevenlabs.io` (speech/synthesis/providers.py:30-32) (hermes.web tests “ElevenLabs speaks with upstream's default voice and model on its own API” and “ElevenLabs streams with the Flash model and OpenAI-compatible servers at their own rate”)
- [x] TLE-315 OpenAI defaults: `gpt-4o-mini-tts`, voice `marin` (alloy for tts-1 and compatible servers), base `https://api.openai.com/v1`; `instructions` only sent to instruction-capable models (speech/synthesis/openai_compatible.py:27-110) (hermes.web tests “OpenAI speech chooses a portable voice and reads bounded audio in chunks” and “loopback providers receive exact credentials and payloads and return decoded results”)
- [x] TLE-316 Retired `tts-1*`/`gpt-4o-mini-tts` fall back to Realtime `gpt-realtime-2.1-mini` (24 kHz, voices onyx→cedar, fable→ballad, nova→coral, 500-char scripts, 15 s open, 60 s event) (speech/synthesis/openai_realtime.py:25-45) (hermes.web tests “the speech tool reads with Realtime when OpenAI no longer serves the model, 500 characters at a time” and “OpenAI Realtime reads scripts with mapped voice and returns PCM deltas”; the refusal is asked again on the next request, upstream remembers it)
- [x] TLE-317 MiniMax `speech-02-hd`, voice `English_expressive_narrator`, global `api.minimax.io/v1/t2a_v2`, CN `api.minimaxi.com/v1/t2a_v2` (speech/synthesis/providers.py:33-36,359-365) (hermes.web test “loopback providers receive exact credentials and payloads and return decoded results”)
- [x] TLE-318 Mistral `voxtral-mini-tts-2603`, voice `c69964a6-ab8b-4f8a-9465-ec0925096ec8` (speech/synthesis/providers.py:37-38) (hermes.web test “loopback providers receive exact credentials and payloads and return decoded results”)
- [x] TLE-319 xAI: voice `eve`, `en`, 24000 Hz, 128000 bps, speed 0.7..1.5, `optimize_streaming_latency` 0..2, `auto_speech_tags` rewrite (speech/synthesis/providers.py:39-52,237-246; hermes_cli/config_defaults.py:1064-1072) (the model rewrite runs for the `text_to_speech` tool; automatic replies and voice mode get the local pauses only) (hermes.web test “xAI gets upstream’s voice and audio settings, and pauses when speech tags are on”)
- [x] TLE-320 Gemini: `gemini-3.8-flash-tts`, voice `Kore`, 24 kHz mono s16 PCM, `style`/`persona_prompt_file` with `{transcript}`, audio-tag rewrite (speech/synthesis/providers.py:53-57,539-560; hermes_cli/config_defaults.py:1060-1062) (the model rewrite runs for the `text_to_speech` tool only) (hermes.web tests “Gemini wraps the transcript in the persona for older models and keeps style apart for 3.8”, “Gemini older models get their own payload and only known audio types are taken” and “loopback providers receive exact credentials and payloads and return decoded results”)
- [x] TLE-321 TTS response bodies are capped at 16 MiB, read in 64 KiB chunks (speech/synthesis/providers.py:58-59) (hermes.web tests “OpenAI speech chooses a portable voice and reads bounded audio in chunks” and “loopback providers receive exact credentials and payloads and return decoded results”)
- [ ] TLE-322 Local engines: KittenTTS `KittenML/kitten-tts-nano-0.8-int8`/Jasper, Piper `en_US-lessac-medium` with length/noise/volume/speaker knobs, NeuTTS with bundled reference voice; model cache of 3 (speech/synthesis/local.py:21-36,138) (audit: these engines are Python packages upstream; choosing one answers what is missing and what to use instead (hermes.web test “a local voice engine is refused with what is missing and what to use instead”))
- [x] TLE-323 Command providers `tts.providers.<name>: {type: command, command, timeout|timeout_seconds=120, format|output_format=mp3, voice_compatible, max_text_length=5000}`; placeholders `{input_path}`/`{text_path}`, `{output_path}`, `{format}`, `{voice}`, `{model}` are shell-quoted; formats mp3,wav,ogg,flac,m4a,aac,amr,opus (speech/command_provider.py:1-20,82-105,351-374) (hermes.web tests “named speech commands get files, quoted arguments and a clean environment”, “command speech keeps its output format and opts in to voice delivery” and “command formats and default timeouts for speech and transcripts”)
- [x] TLE-324 Command timeout is an idle timeout (reset on output) and kills the whole process group (speech/command_provider.py:200-290) (named command providers; the `local_command` override keeps a limit for the whole run; hermes.web test “a command may run as long as it talks, and a silent one is stopped with its whole group”)
- [ ] TLE-325 Plugins register providers with `register_tts_provider` / `register_transcription_provider`; built-in names cannot be shadowed (hermes_cli/plugins_context.py:1364-1369; speech/transcription/settings.py:70-78) (audit: plugin speech providers are not ported (the plugin host has no such registrar))
- [x] TLE-326 Streaming TTS: provider order elevenlabs, gemini, openai, xai; splits on sentence boundaries, strips think blocks; 16 MiB per-sentence cap (speech/synthesis/streaming.py:35,73-78,177) (on the desktop's speak-stream socket; hermes.web tests “streaming takes the pinned voice, else the configured one, and any other only with auto”, “ElevenLabs streams with the Flash model and OpenAI-compatible servers at their own rate”, “a model OpenAI retired is read by the Realtime voice”, “xAI speech arrives over its socket” and hermes.voice test “a reply is spoken sentence by sentence while it is written”; the 16 MiB cap has no test of its own)
- [x] TLE-327 After a barge-in the next turn carries "[Note: the user interrupted your previous spoken reply before it finished.]" (valid 120 s) (speech/synthesis/streaming.py:56-57)
- [ ] TLE-328 Local engine leases keep a warm engine 60 s by default (speech/synthesis/lifecycle.py:52) (audit: there are no local speech engines to keep warm (TLE-322))

### 3.13 Speech to text

- [x] TLE-330 `stt.enabled` default true; disabled returns "STT is disabled in config.yaml (stt.enabled: false)." (hermes_cli/config_defaults.py:1102-1104; speech/transcription/transcriber.py:513) (hermes.web test “transcribe only calls a selected cloud provider and unwraps ASR text”)
- [x] TLE-331 `stt.echo_transcripts` default true: gateway voice messages are echoed back as a 🎙️ message (hermes_cli/config_defaults.py:1104-1105) (hermes.gateway test “one voice clip is transcribed echoed and spoken through the selected web providers”)
- [ ] TLE-332 `stt.provider` unset means `local`; choices local, local_command, groq, openai, mistral, elevenlabs, deepinfra, xai, gemini, command and plugin names; autodetect never picks a billed cloud provider (speech/transcription/settings.py:15,74-94; transcriber.py:235-245) (audit: local is the default and nothing billed is picked on its own; plugin providers are not ported (TLE-325)) (still open: only the plugin providers, TLE-325)
- [x] TLE-333 `stt.language` default `en`; per-provider `language` (ElevenLabs `language_code`) overrides; "" = auto (hermes_cli/config_defaults.py:1106-1157) (hermes.web tests “loopback providers receive exact credentials and payloads and return decoded results”, “cloud transcription honors model and URL overrides and per-provider language” and “retired and cross-provider transcription models use the right provider default”)
- [x] TLE-334 Accepted inputs mp3, mp4, mpeg, mpga, m4a, wav, webm, ogg, oga, opus, aac, flac, caf; base cap 25 MiB (speech/transcription/settings.py:45-47) (hermes.web test “audio files are checked before any provider is asked”)
- [x] TLE-335 Per-provider request caps: openai/groq 25 MiB, mistral 500 MiB and 3600 s, xai 500 MiB, elevenlabs <5 GiB, gemini 70 MiB; gpt-4o-(mini-)transcribe 450 s, whisper-1 600 s; long audio is cut at silences with 0.9 headroom and 60 s lookback (speech/transcription/chunking.py:27-60) (hermes.web tests “request caps follow the provider and model, and cuts fall at pauses” and “a recording over the model’s duration cap is cut at pauses and its pieces joined”)
- [x] TLE-336 Silence trim before upload: `stt.cloud_trim_silence` true, `-40` dB, keep 300 ms, only for ≥12 s input and ≥10% saving (hermes_cli/config_defaults.py:1111-1114; speech/transcription/audio.py:195-201) (hermes.web test “silence is trimmed only from clips of 12 s and more, and only for a tenth or better”)
- [x] TLE-337 Upload encode is AAC 32k mono 16 kHz m4a (speech/transcription/audio.py:54) (hermes.web test “audio conversion uses mono voice Opus and trims long uploads to mono AAC”)
- [x] TLE-338 Default model per provider and env overrides: `STT_OPENAI_MODEL` whisper-1, `STT_GROQ_MODEL` whisper-large-v3-turbo, `STT_MISTRAL_MODEL` voxtral-mini-latest, `STT_ELEVENLABS_MODEL` scribe_v2, gemini-transcribe-1, `STT_XAI_MODEL` (default grok-voice-transcribe-2.0) (speech/transcription/settings.py:21-33,52-60) (hermes.web tests “loopback providers receive exact credentials and payloads and return decoded results”, “cloud transcription honors model and URL overrides and per-provider language” and “retired and cross-provider transcription models use the right provider default”)
- [x] TLE-339 Base URLs: `GROQ_BASE_URL`, `STT_OPENAI_BASE_URL`, `XAI_STT_BASE_URL`, `ELEVENLABS_STT_BASE_URL`, Gemini v1beta (speech/transcription/settings.py:38-42) (hermes.web tests “loopback providers receive exact credentials and payloads and return decoded results”, “cloud transcription honors model and URL overrides and per-provider language” and “retired and cross-provider transcription models use the right provider default”)
- [x] TLE-340 Retired Groq `distil-whisper-large-v3-en` and known cross-provider model names are auto-corrected (speech/transcription/settings.py:65-67) (hermes.web test “retired and cross-provider transcription models use the right provider default”)
- [x] TLE-341 `stt.openai.timeout` 60 s, `max_retries` 1 (hermes_cli/config_defaults.py:1132-1139) (hermes.web test “OpenAI STT retries transient errors only and honors the timeout and retry count”)
- [x] TLE-342 Default local engine is the external `hermes-asr` program (sub-commands `detect` with `--lid/--vad/--candidates`, `transcribe` with `--model/--vad/--language/--context`, `--threads` ≤4, PCM on stdin, JSON on stdout) (speech/transcription/tinyasr.py:275-320) (the engine is taken from PATH; the port does not install it) (hermes.web tests “the local engine detects the language, loads its pack and passes the prompt” and “a configured language skips detection, and engine failures are reported”)
- [x] TLE-343 TinyASR model packs are fetched from a pinned revision with SHA-256 and size checks (speech/transcription/tinyasr_models.py:8-93) (hermes.web test “a missing model comes from the pinned revision and is refused when its checksum differs”)
- [x] TLE-344 Short clips (≤3 s) are judged only among known languages (English, UI/system, last 3 learned); empty result retries in the user's language (speech/transcription/tinyasr.py:1-30,48-57) (hermes.web test “the local engine detects the language, loads its pack and passes the prompt”)
- [ ] TLE-345 Local Whisper knobs: `vad` true, `vad_min_silence_ms` 500, `no_speech_prob_threshold` 0.6, `logprob_threshold` -1.0, `initial_prompt`, `unload_after_idle_seconds` 0 (hermes_cli/config_defaults.py:1115-1127) (audit: these knobs drive faster-whisper, which is not ported; only `initial_prompt` reaches hermes-asr)
- [x] TLE-346 `local_command` uses env `HERMES_LOCAL_STT_COMMAND` / `HERMES_LOCAL_STT_LANGUAGE` (speech/transcription/settings.py:34-36) (hermes.web test “local transcription uses the configured language and reads the first text file”)
- [x] TLE-347 Command STT providers: timeout 300 s, language `en`, output txt|json|srt|vtt (speech/transcription/command.py:45-49) (hermes.web test “command formats and default timeouts for speech and transcripts”)
- [ ] TLE-348 A pre-transcription hook may change only `prompt`, `language`, `model`; Whisper-family prompts are capped at 224 tokens (speech/transcription/command.py:237-244) (audit: `stt.prompt` reaches openai, groq, deepinfra, mistral and the local engine, capped for Whisper, hermes.web test “the transcription prompt reaches the services that take one, cut to what Whisper reads”; the `pre_transcription` hook is not called: `transcribe` would need `hermes.core.Hooks` in every caller, among them hermes.gateway `WebSpeech` and hermes.voice)
- [x] TLE-349 Result envelope `{success, transcript, error?, provider?}` (speech/transcription/transcriber.py:1-12,654) (hermes.web test “transcribe only calls a selected cloud provider and unwraps ASR text”) (hermes.web test “the local engine detects the language, loads its pack and passes the prompt”)
- [x] TLE-350 `stt.streaming` default false: live partials for openai (`gpt-live-transcribe`), xai, elevenlabs (`scribe_v2_realtime`); 16 kHz mono s16le in, connect 10 s, finalize 20 s; failure falls back to the file path (speech/transcription/streaming.py:42-47,456) — `live STT resamples OpenAI and streams xAI and ElevenLabs on loopback with file fallback`
- [x] TLE-351 Providers without a live wire preview by re-transcribing every 0.7 s (0.6..30 s window), marked "live preview only: transcribe the recorded clip" (speech/transcription/preview.py:52-61) (hermes.voice test “a provider without a live connection previews what was said so far”; the 30 s cap and the recheck of the provider before each run have no test of their own)
- [x] TLE-352 Cloud STT strips Qwen-style `language …<asr_text>` wrappers (speech/transcription/cloud.py:35) (hermes.web test “transcribe only calls a selected cloud provider and unwraps ASR text”)

### 3.14 Voice mode, live voice, wake word

- [ ] TLE-355 Slash `/voice [on|off|tts|status]`; `/wake [on|off|status]` (CLI only) (hermes_cli/commands.py:231-235)
- [ ] TLE-356 `voice.*` defaults: record_key ctrl+b, submit_mode direct|draft, max_recording_seconds 120, input_device/output_device null, auto_tts false, auto_tts_mode all|voice_only, client_direct true, concise_responses true, instructions "", beep_enabled true, beep_volume 0.3, thinking_sound true (hermes_cli/config_defaults_voice.py:61-95)
- [x] TLE-357 Capture is 16 kHz mono int16; silence_threshold 200 RMS, silence_duration 3.0 s auto-stop (speech/voice/mode.py:35-40; hermes_cli/config_defaults_voice.py:96-97) (hermes.voice tests “a recording ends three seconds after speech, …” and “the recorder is arecord, else ffmpeg, and sees no key”)
- [x] TLE-358 Barge-in: `barge_in` true, grace 0.5 s, multiplier 3.0 over the floor calibrated before playback; trigger floor 1500, ceiling 4000 (hermes_cli/config_defaults_voice.py:98-103; speech/voice/mode.py:1433-1435) (hermes.voice tests “the loudspeaker alone never trips the listener, …” and “the first half second of playback is not speech, …”)
- [x] TLE-359 `voice.stop_phrases` default ["stop"]: the whole utterance (lowercased, punctuation stripped) must match; [] disables (speech/voice_mode_transcript.py:43-68) (hermes.voice test “only the whole utterance is a stop phrase, and the list is configurable”)
- [x] TLE-360 Whisper hallucination phrases and repeats are dropped; transcripts echoing recent TTS (similarity ≥0.6, fragment ≥10 chars) are dropped (speech/voice_mode_transcript.py:22-42,70-110) (hermes.voice tests “Whisper's silence phrases and repeats are dropped, …” and “Hermes hearing itself is an echo, …”)
- [x] TLE-361 Termux fallback uses `termux-microphone-record` and warns when the Termux:API app is missing (speech/voice/mode.py:220-245) (hermes.voice test “Termux records through its app, and says when the app is missing”)
- [ ] TLE-362 `voice.streaming_stt` auto|on|off, endpoint_ms 600, endpoint_max_ms 1400 (hermes_cli/config_defaults_voice.py:104-114)
- [x] TLE-363 `voice.voice_chat_mode` default auto: chained, gpt-live, grok-live, gemini-live, elevenlabs-live (never auto); auto order gpt, grok, gemini; `voice.greeting` true with "Hey, what can I do?" (hermes_cli/config_defaults_voice.py:4-25; speech/voice/live_engines.py:24-90; live_policy.py:235) (hermes.voice tests “auto runs the first engine with a key and never ElevenLabs” and “every engine gets the shared persona, …”)
- [ ] TLE-364 Credential order per engine: subscription, API key, then (GPT-Live only) Nous credits; `auth` = auto|subscription|api_key|nous; startup budget 40 s, min attempt 5 s; 429 = quota (speech/voice/live_auth.py:34-68)
- [x] TLE-365 GPT-Live: models gpt-live-1.2/1.1/1, ChatGPT sign-in uses gpt-live-1.1-codex and its own voice set, WebRTC SDP brokered by the server (answer ≤256 KiB, 30 s) (speech/voice/live.py:77-127) (hermes.voice test “GPT-Live on the ChatGPT plan dials its own endpoint and dialect”)
- [x] TLE-366 Grok: model `grok-voice-latest`, voices eve|ara|rex|sal|leo, 16 kHz in / 24 kHz out, client secret 300 s, end-of-turn 700 ms (speech/voice/grok_live.py:39-52) (hermes.voice test “Grok: a short-lived secret, the socket address and the end of a turn”)
- [ ] TLE-367 CLI/Discord Grok client: 100 ms frames, reconnect 1/2/4/8 s, `full_duplex` false, `idle_pause_seconds` 120, `discord` false, `require_wake_name` auto, up to 16 `wake_names`, `discord_text_mirror` false (speech/voice/grok_live_client.py:44-64; hermes_cli/config_defaults_voice.py:40-60)
- [x] TLE-368 Gemini: model `gemini-3.8-live`, voice Kore, `google_search` false, `turn_detection` patient|balanced|snappy, ephemeral token 30 min (new-session window 2 min) from `/v1beta/auth_tokens`, keys GEMINI_API_KEY/GOOGLE_API_KEY, model list cached 600 s (speech/voice/gemini_live.py:41-83) (hermes.voice tests “Gemini: the setup is locked into a token that works once” and “Gemini's conversational models come first, …”)
- [x] TLE-369 ElevenLabs live: `eleven_realtime_v1_mini|max`, voice `brian` (hermes_cli/config_defaults_voice.py:64-72) (hermes.voice test “ElevenLabs: the key stays here and the update matches the minted session”)
- [x] TLE-370 Live voices get tools `ask_hermes{request}`, `steer_hermes{message}`, `cancel_hermes{}` (speech/voice/live_policy.py:117-131) (hermes.voice tests “every engine gets the shared persona, …” and “a hand-off runs as a turn and its answer is spoken”)
- [x] TLE-371 Spoken answers over 90 words keep 60 and add "The full answer is in the chat."; status notes every 12 s; tasks are stale after 30 s (speech/voice/live_delegation.py:38-45) (hermes.voice tests “a long answer is cut to its opening sentences …”, “a hand-off runs as a turn …” and “a task whose turn never came …”)
- [x] TLE-372 Delegated turns carry the voice-transcript note (speech/voice/live_policy.py:93-100) (hermes.voice test “a whole call: greeting, request, result, cut, a new connection, stop”)
- [ ] TLE-373 `wake_word` defaults: enabled false, surface auto|cli|tui|gui, input_device null, capture auto|local|client, provider auto (openwakeword, sherpa, porcupine), phrase "hey hermes", sensitivity 0.6, confirmation_frames 3, start_new_session true, profile_routing true (hermes_cli/config_defaults.py:1174-1204)
- [ ] TLE-374 Engine sections: `openwakeword.model` hey_hermes|built-in|path.tflite; `sherpa.model_dir` (empty = download English zipformer 2024-01-01); `porcupine.keyword` jarvis|path.ppn with `PORCUPINE_ACCESS_KEY` (hermes_cli/config_defaults.py:1192-1204; speech/wake_word/engines.py:174-178)
- [ ] TLE-375 One listener per machine/process owner; 2 s fire cooldown, 5 s start timeout, silent-mic alert after 10 s of peak <10 (speech/wake_word/listener.py:36-57)
- [ ] TLE-376 With sherpa, each wake-enabled profile's phrase routes to that profile; unhearable phrases are reported `cannot_spell` or `taken_by` (speech/wake_word/phrases.py; tui_gateway/contracts/prompt_voice.py:537-546)
- [x] TLE-377 RPC `voice.toggle`, `voice.record{action:start|stop, session_id?, profile?}` → `{status: recording|stopped|busy, reason?: "wake_owned"}`, `voice.tts{text, stop, profile?}` → `speaking|stopped` (tui_gateway/contracts/prompt_voice.py:450-515; tui_gateway/methods_voice.py:716-830) (hermes.voice test “voice.toggle, voice.record and voice.tts answer as upstream does”)
- [ ] TLE-378 RPC `wake.start/stop/pause/resume/status/feed` with the reason/hint/sample_rate/frame_length result fields (tui_gateway/contracts/prompt_voice.py:520-667; tui_gateway/methods_voice.py:465-625)
- [ ] TLE-379 Events `voice.status`, `voice.transcript`, `voice.interrupted`, `wake.detected` (tui_gateway/contracts/events.py:885,917-920)
- [x] TLE-380 HTTP `POST /api/audio/transcribe` (base64 audio data URL, ≤25 MiB; 400 "Invalid audio payload"/"Audio recording is empty", 413 "Audio recording is too large") (hermes_cli/web_routers/audio.py:54-146) (hermes.voice test “an uploaded recording: what is refused, what is understood, …”)
- [x] TLE-381 HTTP `GET /api/audio/voice-config`, `GET /api/audio/voice-live/status`, `POST /api/audio/voice-live/session`, `POST /api/audio/voice-live/release`, `GET /api/audio/voice-live/gemini/models`, `GET /api/audio/elevenlabs/voices` (hermes_cli/web_routers/audio.py:154-333) (hermes.voice tests “live sessions, engine status, voices and leases over HTTP” and “what the vendor refuses, over HTTP”)
- [x] TLE-382 HTTP `POST /api/audio/speak` (400 "Text is required"), `POST /api/audio/tts-lease`, `POST /api/audio/stt-lease` (400 "lease is required") (hermes_cli/web_routers/audio.py:354-562) (hermes.voice tests “speech comes back as a data URL, …” and “live sessions, engine status, voices and leases over HTTP”)
- [ ] TLE-383 WebSockets `/api/audio/transcribe-stream` and `/api/audio/speak-stream` (hermes_cli/web_routers/audio.py:583,679)
- [x] TLE-384 Provider keys are handed to a client for direct STT/TTS only when the surface allows it; otherwise it relays through the server (hermes_cli/web_server_surface.py:50-52; speech/voice/client_config.py) (hermes.voice test “keys go to a client only when the surface and the user allow it”)

### 3.15 Desktop preview tools

- [x] TLE-550 These tools are in toolset `desktop_ui`, only for desktop-sourced sessions; without a GUI they return "… is only available in the Hermes desktop app." (tools/desktop_ui.py; tools/drive_preview_tool.py:30-45) (hermes.window "the tools are there for a chat in a window…", "without a window every tool says so…"; app "a turn has the tools for a window when one shows its chat")
- [x] TLE-551 Tool `desktop_preview{action!: open|close|read, url, label, start, count}`; bad action "action must be one of: open, close, read." (tools/preview_tool.py:40-90) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [x] TLE-552 (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [x] TLE-553 close: emits `preview.close{url}` → `{success, closed: url|"all"}` (tools/preview_tool.py:20-35) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [x] TLE-554 read: server request `preview.read` (45 s) with `start`≥0, `count`≥1; `visible_text`/`selected_text` are removed unless contained in the redacted page text (tools/read_preview_tool.py:20-38; tui_gateway/agent_callbacks.py:186) (hermes.window "the window's own words are the result", "a tool sends the window what was asked and nothing else"; hermes.rpc "a window that does not show the chat leaves the request to the next…")
- [x] TLE-555 Tool `drive_preview{action!: elements|click|hover|type|scroll|press|strobe|back|forward|reload, ref, selector, text, submit, key, allow_shortcut=false, amount, to: top|bottom, max, full}` (tools/drive_preview_tool.py:20-154) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [x] TLE-556 Validation errors: click/hover/type/press need ref or selector; "type needs the text to enter."; "press needs a key, e.g. 'Enter' or 'Escape'."; "amount and max must be integers." (tools/drive_preview_tool.py:40-70) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [ ] TLE-557 After a full inventory, actions answer with a delta (`added`, `changed`, `removed`, `rebound`) (tools/drive_preview_tool.py:80-100; renderer behaviour belongs to desktop) (open: the window makes the difference itself and the tool passes its answer on unchanged; nothing to prove on this side)
- [x] TLE-558 `preview.act`: first action per session gets a 10 s probe; unanswered marks the bridge unavailable with a 30 s reprobe cooldown and a fixed "No Hermes Desktop window answered…" error (tui_gateway/server.py:1033-1100) (hermes.rpc "the agent acts in the window that shows the chat…", "a window that does not show the chat…")
- [x] TLE-559 Tool `annotate_preview{action: add|hold|remove|clear (default add), ref, selector, label}`, wire verbs pin|hold|unpin (tools/annotate_preview_tool.py:15-98) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [ ] TLE-560 Preview results pass vault-secret redaction on every string and key (tools/browser_vault_preview.py:95-116) (open: no saved login is filled into a preview here, so there is no vault operation to hide; the gate's own list of secrets hides what it knows, as for every tool)
- [x] TLE-561 Tool `read_window_below{}` → server request `window.read` (30 s) → `{window:{app,title,bounds,id}, frontmost, platform}` or `{error, platform}`; never captures pixels (tools/read_window_tool.py:20-47; tui_gateway/agent_callbacks.py:192) (hermes.window "the window's own words are the result", "a tool sends the window what was asked and nothing else"; hermes.rpc "a window that does not show the chat leaves the request to the next…")
- [x] TLE-562 Tool `focus_pane{pane: chat|files|terminal|review|sessions}` → event `pane.reveal`; "pane must be one of: …" (tools/focus_pane_tool.py:10-47) (hermes.window "a tool sends the window what was asked and nothing else", "what makes no sense is refused before the window hears of it", "the window's own words are the result")
- [x] TLE-563 Tool `react_to_message{emoji!, message_row_id, messages_back}`: one reaction per message, "" retracts, default the latest user message (tools/react_to_message_tool.py:72-125) (hermes.window "the agent reacts to the newest message of the user, to an earlier one, and takes it back")
- [x] TLE-564 RPC `preview.restart` starts a hidden side agent; events `preview.restart.progress`/`preview.restart.complete` (tui_gateway/contracts/prompt_voice.py:321; tui_gateway/methods_prompt.py:1458-1480; contracts/events.py:704,727) (hermes.rpc "a preview server is restarted beside the conversation, step by step, in the folder the client names")

### 3.16 Shared backend selection

- [ ] TLE-570 A section's explicit pick is read from raw config: `use_gateway` truthy → `nous`; else `browser.cloud_provider`, `web.backend`, or `provider|backend|cloud_provider` for image_gen/video_gen/tts/stt; absence allows autodetect (tools/tool_backend_helpers.py:241-300) (which key counts and any spelling of the switch: hermes.web test “a section's pick is what its own key names, and the gateway switch counts in any spelling”. Open: nothing proves that the app's settings leave out defaults here)
- [x] TLE-571 `web.search_backend` / `web.extract_backend` override `web.backend` per capability (tools/tool_backend_helpers.py:296-308) (hermes.web test “search and extract overrides take precedence independently”)
- [ ] TLE-572 Secret order: explicit config value → profile secret scope/env → `.env` → credential pool (`<id>`, `custom:<id>`); a suppressed env source is skipped; under multiplexing only the active profile's own rows (tools/tool_backend_helpers.py:141-215) — for the tools of a turn: `a saved key is found after the environment, and never for another server`. Open: voice messages of the gateway read the environment only (`hermes.web.SavedKeys` is missing in packages/gateway/voice.blood)
- [x] TLE-573 A custom provider entry's key is not sent to a different origin than the built-in provider's (tools/tool_backend_helpers.py:195-215) — `a saved key is found after the environment, and never for another server`

### 3.17 ACP server

- [x] TLE-580 `hermes acp` and `hermes-acp` start the ACP stdio server; stdout carries JSON-RPC only, redacted logs go to stderr (acp_adapter/entry.py:65-90,163-200; pyproject.toml:616) — a run of the built program: `hermes acp` held a session with a fake provider with only JSON-RPC on stdout and its log on stderr; a link named `hermes-acp` starts it
- [ ] TLE-581 Flags `--version`, `--check`, `--setup`, `--setup-browser`, `--yes|-y` (acp_adapter/entry.py:94-160) (open: `--setup-browser`; `--setup` runs the model command, `the editor's setup is the model command of the same profile`)
- [x] TLE-582 Unknown liveness methods `ping`, `health`, `healthcheck` answer -32601 without logging a traceback (acp_adapter/entry.py:42-62) — `an editor opens a session, talks, and hears who it talks to`
- [x] TLE-583 `initialize`: agent `hermes-agent` + version; `loadSession`; prompt capabilities image and embeddedContext; session capabilities close, fork, list, resume (acp_adapter/gateway_server.py:197-207) — `an editor opens a session, talks, and hears who it talks to`
- [x] TLE-584 Auth methods: `<provider>` "<provider> runtime credentials" when credentials resolve, always `hermes-setup` (terminal, args `--setup`); `authenticate` accepts only those (acp_adapter/auth.py:8-51; gateway_server.py:208-215) — `an editor opens a session, talks, and hears who it talks to` and `authenticate accepts only advertised methods when credentials resolve` (packages/acp/serve_tests.blood)
- [ ] TLE-585 The adapter connects to the profile gateway and checks `runtime.describe` `profile_id`; mismatch → `profile_mismatch` (acp_adapter/gateway_server.py:217-232) (not applicable: the host runs in the same process)
- [x] TLE-586 `session/new` needs gateway source `acp` and capability `acp-editor-policy-v1` (else `acp_policy_unavailable`); sends cwd, editor `mcp_servers`, `edit_approval_policy: ask`; 300 s timeout (acp_adapter/gateway_server.py:37,360-382) — `an editor opens a session, talks, and hears who it talks to`, `the editor's MCP servers go to the host with a new, loaded and forked session`; the capability check has no place in one process, the edit policy is kept by the ACP server
- [x] TLE-587 `session/load` and `session/resume` re-attach (MCP needs capability `acp-session-mcp-v1`), replay the transcript and follow a moved workspace (acp_adapter/gateway_server.py:450-510) — `loading a session draws it again; the list has the editor's own sessions`, `the server runs whole conversations on the session host`, `the editor's MCP servers go to the host with a new, loaded and forked session`
- [x] TLE-588 Replay sends user/agent message chunks, reasoning thoughts, tool calls, compaction summary metadata and refused-content notices (acp_adapter/history.py:20-182) — `loading a session draws it again; the list has the editor's own sessions` (packages/acp/serve_tests.blood) and `a stored summary is marked so an editor can fold it` (packages/acp/meta_tests.blood)
- [x] TLE-589 `session/list` returns 50 per page, cursor = last session id, optional cwd filter; title falls back title → preview → cwd leaf → "New thread" (acp_adapter/gateway_server.py:911-922; session.py:43-50) — `a saved conversation is listed by its first words, forked, taken back and sent again` (packages/acp/stored_tests.blood), `loading a session draws it again; the list has the editor's own sessions`
- [x] TLE-590 `session/fork` is a gateway `branch`; editor MCP servers carry over (acp_adapter/gateway_server.py:726-745) — `a saved conversation is listed by its first words, forked, taken back and sent again`, `the editor's MCP servers go to the host with a new, loaded and forked session`
- [x] TLE-591 `session/close` cancels this editor's work (waits ≤10 s) and detaches; transcript stays; later prompts fail `session_closed` (acp_adapter/gateway_server.py:677-725,925-935) — `stop ends the running prompt and the ones behind it` (packages/acp/serve_tests.blood) and `the server runs whole conversations on the session host` (packages/acp/host_tests.blood)
- [x] TLE-592 `session/cancel` cancels only admissions this editor owns (acp_adapter/gateway_server.py:516-680) — `stop ends the running prompt and the ones behind it`
- [x] TLE-593 `session/prompt` → `prompt.submit{text, attachments?}`; stop reason `end_turn` or `cancelled`; unknown session → `not_found` (acp_adapter/gateway_server.py:978-1060) — `an editor opens a session, talks, and hears who it talks to`
- [ ] TLE-594 A lost turn (outcome unknown) blocks new prompts until `/discard`; disconnect message "Gateway disconnected; turn outcome is unknown. Resume the session to check whether …" (acp_adapter/gateway_server.py:355,983-990; gateway_commands.py:72-90) (not applicable: a turn cannot be lost in the same process)
- [x] TLE-595 Cwd is translated for Windows/WSL (acp_adapter/session.py:13-40) — `links are local files in every spelling an editor uses`
- [x] TLE-596 Commands advertised: help, model, tools, context, reset, compress, steer, queue, usage, status, version, title, undo, retry (acp_adapter/gateway_session_meta.py:26-50) — `commands are answered here or by the host, and a skill becomes the prompt`
- [x] TLE-597 `/help,/discard,/branch,/steer,/queue,/title,/undo,/retry,/tools,/model,/compress,/new,/clear` are handled by the adapter; every other command goes to gateway `slash.exec`; unknown slash text goes to the model (acp_adapter/gateway_commands.py:300-319; gateway_session_meta.py:54-58) — `commands are answered here or by the host, and a skill becomes the prompt`, `/undo says what it took back, and /retry sends the last text again`, `a saved conversation is listed by its first words, forked, taken back and sent again`
- [x] TLE-598 Modes `default` (ask), `accept_edits` (workspace_session), `dont_ask` (session); unknown id → `invalid_params` (acp_adapter/modes.py:8-18; gateway_server.py:839-846) — `an editor's edits are shown as a diff, asked about, and covered by the mode the user picks` (packages/acp/host_tests.blood)
- [x] TLE-599 Config options `edit_approval_policy`, `model`, `reasoning_effort`, `service_tier` (Normal/Fast/Auto/Cold/Ultrafast); unknown ids are accepted and ignored; reply is the full list (acp_adapter/gateway_session_meta.py:70-104; gateway_server.py:848-880) — `an editor picks a model of the list and a speed; an unknown speed is refused`, `speeds are offered where the route sells them`
- [x] TLE-600 Model ids encode `provider:model`, deduplicated, ≤200 per provider, plus named custom endpoints (acp_adapter/model_catalog.py:16-260) — `the model picker names every model once, the user's own by their provider, and the current one always`
- [ ] TLE-601 Updates sent: agent message/thought chunks with grouped `messageId` and exactly-once final text, tool_call/tool_call_update, plan, current_mode, config_option, available_commands, usage, session title, `_meta.hermes.sessionProvenance` (acp_adapter/gateway_reply.py:19-144; events.py:13-73; provenance.py:32-75) (open: `sessionProvenance` comes with a new session only, not with a loaded or forked one; usage in `an editor picks a model of the list and a speed; an unknown speed is refused`)
- [x] TLE-602 Todo results become plan entries; `cancelled` maps to `completed` (acp_adapter/events.py:13-45) — `todos become the editor's plan`
- [x] TLE-603 Tool calls map each Hermes tool to an ACP kind, title, locations and diff/text content (acp_adapter/tools.py:1-904) — `packages/acp/tools_tests.blood`
- [x] TLE-604 Command approval options: Allow once, Allow for session, Allow always (only if permanent allowed), Deny, Deny always (if SDK supports) → once|session|always|deny (acp_adapter/permissions.py:17-50) — `a risky command asks in the editor and its answer goes to the host`
- [x] TLE-605 Permission timeout follows the approval config (default there), a failed/timeout request denies and closes the bubble as `failed` (acp_adapter/permissions.py:66-114) — `permission timeout follows approvals.timeout, denies and closes the bubble as failed` (packages/acp/host_tests.blood) and `a failed permission request denies the approval and closes its bubble as failed` (packages/acp/serve_tests.blood)
- [ ] TLE-606 Edit approval shows a diff (≤256 KiB preview); denial "Edit approval denied by ACP client; file was not modified."; a file changed while waiting → "Edit approval no longer applies: <path> changed while the approval was open. …" (acp_adapter/edit_approval.py:156,417-466) (open: a patch for several files shows its exact text instead of one diff per file, and the 256 KiB limit for those: the patch reader of `packages/tools` is not exported; the rest in `an edit without a yes writes nothing, and a yes counts once` and `a file that changed while the question was open is not written`)
- [x] TLE-607 Sensitive paths always ask: `.env*`, `id_rsa`, `id_ed25519`, home startup/config folders; symlink chains are walked (acp_adapter/edit_approval.py:56-66,286-413) — packages/acp/edits_tests.blood: `accepted edits stay in the workspace or the temp folder, and sensitive files always ask`, `files the home starts by itself ask under every mode, the same names in a project do not`, `every name on a chain of links counts`
- [x] TLE-608 `workspace_session` auto-allows only inside cwd or the temp dir (acp_adapter/edit_approval.py:370-412) — `accepted edits stay in the workspace or the temp folder, and sensitive files always ask`; in a whole turn `an editor's turn writes a file only after a yes, a terminal's needs none` (app/acp_edits_tests.blood)
- [x] TLE-609 `clarify` uses `elicitation/create` form when the client advertises `elicitation.form`, else a permission card with the choices plus Skip (acp_adapter/elicitation.py:13-71; gateway_server.py:188-196) — `a question is a form where the editor has forms, else a card; a secret is declined`
- [x] TLE-610 Editor MCP tool changes are announced: "Editor MCP tools changed (servers: …); the new tool list applies from the next turn." (acp_adapter/gateway_server.py:96-100) — `the editor's MCP servers go to the host with a new, loaded and forked session`
- [x] TLE-611 Prompt resources: text inlined up to 512 KiB with truncation/binary/unreadable notes, images inlined as data parts, non-file URIs noted as unreadable (acp_adapter/content.py:23,198-292) — `an attached file is inlined, cut to its lines, or named with the reason`
- [x] TLE-612 Editor selections `#L15`, `#L15:21`, `#L15-L21` are cut to those lines, flagged if unsaved (acp_adapter/content.py:120-182) — `a selection says whether the saved file still has it`
- [x] TLE-613 Remote images in prompts are fetched and staged as attachments (acp_adapter/gateway_media.py:14-101) — `a picture behind a link is fetched, and one that cannot be had stays a link`, `no picture is fetched from this machine, not by a redirect either`

## 4. Wire and file formats

### 4.1 MCP

- Tool schema handed to the model: `{name, description, parameters}`; description falls back to `MCP tool {tool} from {server}` (schema.py:322-330).
- Token files in `$HERMES_HOME/mcp-tokens/`, mode 0600, atomic: `<server>.json` (OAuthToken fields + `expires_at`, `hermes_issuer`, `hermes_resource`), `<server>.client.json` (+`hermes_configured`), `<server>.meta.json` (+`hermes_server`/`hermes_served_from`), `<server>.cimd-off`, `<server>.client-binding.json` `{client_id, issuer}`, `.client-binding.lock` (auth/storage.py:50-64,353-365,475-495,672).
- `$HERMES_HOME/cache/mcp_schema_cache.json`: per server `{fingerprint, tools:[...], utility tools:[{handler_key,...}]}`; fingerprint covers command,args,url,transport,tools include/exclude (schema.py:29,490-575). Exact entry shape: read schema.py:495-575 before porting.
- `$HERMES_HOME/mcp_event_subscriptions.json` (grant + cursor) and `mcp_event` blocks in `webhook_subscriptions.json` (events.py:35,109-200).
- JSON-RPC 2.0 MCP over stdio (newline JSON), Streamable HTTP and SSE; client offers protocol up to 2025-03-26 handshake and newer `server/discover` (listing_guard.py:37, connection.py:1620).

### 4.2 Connectors

- `manage_connections` parameters: `action` enum [display,status,connect,reconnect,rename,install,enable,disable,remove,authorize] default status; `connectors`: array of string | `{name!, mcp:bool, url, command, args[string], cwd, headers{string}, env{string}, env_keys[string], auth: oauth|none, alias, to(pattern)}` additionalProperties false; `kind` all|hosted|mcp; `state` connected|needs_auth|disabled|error|not_connected; `query`; `force` bool; required [] (tool.py:165-290).
- Gateway (base `https://connector-gateway.<domain>`): POST `v1/connectors/search` `{queries:[{useCase,knownFields?}]}`; POST `v1/connectors/schemas` `{tools:[..]}` -> `{schemas,notFound,suggestions}`; POST `v1/connectors/execute` `{call:{connector,tool,arguments},returnTo?,op?}` (legacy `{tools:[...]}`); `v1/connectors`, `/connections`, `/accounts[/{id}]`, `/files/upload`, `/files/stage` (gateway/wire.py:44-200). Response models: gateway/generated_wire.py:1-146 and wire.py.
- Portal (base = portal URL): GET `/api/v1/connectors/{slug}/tools` (ETag/If-None-Match), `/catalog`, `/catalog/public`, `/accounts`, PATCH/DELETE `/accounts/{id}`, GET/PUT `/policy`; 30 s; slug `^[a-z0-9][a-z0-9_-]*$` (portal/client.py:31-200).

### 4.3 computer_use

Properties (tools/computer_use/schema.py:10-168): `action` enum [capture,click,double_click,right_click,middle_click,drag,scroll,type,key,set_value,wait,list_apps,list_windows,focus_app,run_steps]; `mode` som|vision|ax (som); `app` str; `pid` int; `window_id` int; `element` int; `coordinate`,`from_coordinate`,`to_coordinate` int[2]; `button` left|right|middle (left); `modifiers` [cmd,shift,option,alt,ctrl,fn,win,windows,super,meta]; `from_element`,`to_element` int; `direction` up|down|left|right; `amount` int (3); `value`,`text`,`keys` str; `seconds` number<=30; `raise_window`,`bring_to_front`,`capture_after` bool; `delivery_mode` background|foreground (background); `steps` object[]<=16. With the built-in driver and a runtime, `action` also has `program` and a `code` string (schema.py:190-226).
cua-driver tools used: get_window_state, click, double_click, set_value, drag, mouse_drag, start_session, end_session, move_cursor, list_windows, list_apps, focus_app, scroll, bring_to_front, wait_for, type_text, press_key, hotkey, run_steps, set_config, get_config, screenshot, get_desktop_state, get_screen_size, get_cursor_position, set_agent_cursor_enabled, health_report, check_permissions (cua_backend*.py).

### 4.4 Browser

- `browser_exec` parameters: `code` string! ("Python using the pre-imported browser helpers."), `session` string, `timeout_s` integer default 300 max 1800, `local` boolean (conditional) (browser_use_cli.py:1385-1400).
- CDP over WebSocket (JSON, flat sessions, `Target.setAutoAttach{autoAttach,waitForDebuggerOnStart:false,flatten:true}`) (supervisor_frames.py:23). Harness gets `BU_NAME`, `BU_CDP_*`, `BH_AGENT_WORKSPACE` env.

### 4.5 Vision, image, video

- Native vision result is a multimodal tool-result envelope (text + image_url data: part); the aux path returns JSON text (tools/vision_tools.py:836-872).
- Image/video provider result dicts: agent/image_gen_provider.py:112-145; video equivalents in agent/video_gen_provider.py.
- FAL queue protocol: submit returns `request_id`, `response_url`, `status_url`, `cancel_url`; poll status, then fetch response (tools/fal_common.py:255-277).
- Managed route sends the same FAL bodies through the Nous tool gateway, with `/api/uploads/fal` for media and `POST /estimate` for price (tools/fal_media_inputs.py:150-200; plugins/video_gen/fal/spend.py:86-118).
- On chat-completions routes with video input, history keeps frames+audio and a request-time swap sends one `video_url` part; per-request limits 10 MiB video / 18 MB body (Nous Portal 5 MiB / 9.5 MB) (agent/native_video.py:1-40) (agent area).

### 4.6 Speech

- TTS tool result JSON and the `MEDIA:` / `[[audio_as_voice]]` line protocol read by the gateway (tools/tts_tool.py:193-200,417-470).
- STT result envelope (speech/transcription/transcriber.py:1-12).
- Streaming STT input: 16 kHz mono s16le PCM frames (speech/transcription/streaming.py:1-10).
- `hermes-asr` CLI: PCM on stdin, JSON on stdout (speech/transcription/tinyasr.py:268-320).
- Live engines: GPT-Live = WebRTC SDP brokered over HTTP (speech/voice/live.py:100-127); Grok = WebSocket with a short-lived client secret (speech/voice/grok_live.py:39-60); Gemini = constrained BidiGenerateContent WebSocket with ephemeral token (speech/voice/gemini_live.py:55-72).
- Wake feed: PCM frames of the `sample_rate`/`frame_length` returned by `wake.start` (tui_gateway/contracts/prompt_voice.py:549-556).

### 4.7 Desktop preview bridge

- Server requests (agent → window): `preview.read`, `preview.act`, `window.read` (tui_gateway/server_requests.py:20-120).
- Events: `preview.open`, `preview.close`, `pane.reveal` (tui_gateway/contracts/events.py:833-843).

### 4.8 ACP

- JSON-RPC 2.0 over stdio, schema from `agent-client-protocol==0.9.0`, run with unstable protocol enabled (pyproject.toml:479; acp_adapter/entry.py:208-214).
- Methods: initialize, authenticate, session/new|load|resume|prompt|cancel|close|fork|list|set_model|set_mode|set_config_option; client methods session/update, session/request_permission, elicitation/create (acp_adapter/gateway_server.py:197-1060; elicitation.py:13).
- Gateway side RPCs used: runtime.describe, session.create|resume|info|detach|mutate|stats|steer, prompt.submit|cancel|receipt|resolve_unknown, config.set, slash.exec, clarify.respond (acp_adapter/gateway_server.py:217-1600; gateway_commands.py:300-319).


## 5. Interfaces

### 5.1 What this area calls

| other area | what is called |
|---|---|
| core tool contract | registration (upstream `registry.register(name, toolset, schema, handler, check_fn, dynamic_schema_overrides, is_async)`); the port's contract is `hermes.core.Tools` (packages/core/tool.blood). `ToolContext` there has `session_id, call_id, workdir` only; upstream handlers here also need platform, task id, GUI callbacks, approval and interrupt state. Report to the contract owner. |
| config | `load_config`, `read_raw_config_readonly` (raw presence matters, TLE-570), config writers for `mcp_servers` and `wake_word.enabled` |
| secrets and auth | profile secret scope, `.env`, credential pool, Nous Portal token, xAI / Codex OAuth, redaction (`agent.redact`) |
| auxiliary LLM | vision/video analysis, MCP sampling, audio-tag rewrite, web summarise; `agent.auxiliary_client` |
| approval | dangerous-command gate, spend card, sensitive-path rules (TLE-522, 604-608) |
| gateway | server requests (`preview.*`, `window.read`), event emit, `gateway_client` for ACP (`runtime.describe`, `session.*`, `prompt.*`) |
| plugins | `register_{browser,web_search,image_gen,video_gen,tts,transcription}_provider` |
| state/profiles | profile home, cache dirs for audio/images/videos |

### 5.2 What others call here (upstream signatures)

- MCP: `discover_mcp_tools(allowed_mcp_names=None) -> [str]`, `register_mcp_servers(servers) -> [str]`, `get_mcp_status(configured=None, *, include_runtime=True, include_icons=False) -> [dict]`, `reconcile_mcp_servers_with_config() -> dict`, `shutdown_mcp_servers(*, scope=None, names=None, timeout=15.0)` (tools/mcp/manager.py:603,664,722,883; runtime.py:557).
- Connectors: `connectors_available`, `is_connector_name`, `PortalConnectorClient`, connection `respond` (tools/connectors/).
- Computer use: `handle_computer_use(args, **kw)`, `reset_screenshot_dedup` (called after compaction) (tools/computer_use/tool.py:532).
- Browser: `cleanup_browser(task_id=None)`, `cleanup_all_browsers()` (browser/session_lifecycle.py:562,606).
- Speech: `transcribe_audio(file_path, model=None, source=None, *, route=None) -> dict`, `text_to_speech_tool(text, output_path, speed, instructions, voice_id, find_voices) -> str`, `stream_tts_to_speaker(text_queue, stop_event, tts_done_event, ...)`, `prepare_spoken_text(text, max_chars=4000)`, `acquire_tts_lease`/`release_tts_lease`, `mark_speech_interrupted`, `start_listening(on_wake, *, owner, ...)`/`stop_listening(owner)`/`pause_listening`/`resume_listening`, `play_beep`, `stop_playback`, `transcribe_recording` (speech/).
- Vision: `vision_analyze_tool(image_url, user_prompt, model=None, task_id=None, region=None) -> str`, `decide_image_input_mode` consumers (tools/vision_tools.py:969).
- Policy: `check_website_access(url) -> dict | None` (tools/website_policy.py:164).

## 6. Outside dependencies

Blood package names from the skill's `references/packages.md`. "early" packages are marked by Blood itself.

| upstream dependency | use | Blood replacement or GAP |
|---|---|---|
| `mcp` SDK | MCP client | `mcp.client`, `mcp.http`, `mcp.process`, `mcp.oauth` (early) for stdio and Streamable HTTP. **GAP**: `mcp.client` rejects server-initiated `sampling/createMessage` and other requests (incl. handshake-era `elicitation/create`) with -32601 (pkg/mcp/client/README.md). Upstream supports both. Close by extending `pkg/mcp/client`. |
| `mcp` SDK legacy SSE transport | `transport: sse` servers | **GAP**: `mcp.client` excludes HTTP+SSE. Write the transport over `http` SSE. |
| `httpx`, `requests`, `aiohttp` | all HTTP APIs | `http`, `http.tls`. **Risk**: Blood marks its TLS unaudited, not for production; every cloud provider here carries keys over it. |
| SOCKS / env proxy support (`httpx[socks]`) | proxies | UNKNOWN: not checked in `pkg/http`. |
| `websockets` | CDP, live STT, Gemini/Grok voice | `http` WebSockets |
| `agent-client-protocol==0.9.0` | ACP | **GAP**: write ACP types and methods over `jsonrpc` |
| `pydantic`, `jsonschema` | connector wire types, argument checks | Blood structs and `std.json`; JSON Schema validation **GAP** (small validator for the subset used) |
| `Pillow`, `pillow-heif` | decode, resize, re-encode | `image` (PNG, JPEG, GIF, WebP, BMP sources present). **GAP**: HEIF decode |
| `quickjs-ng` | `computer_use` program action | **GAP**: no JavaScript engine (only `lua`). The model writes JavaScript, so Lua is a user-visible change. Return "not ported yet". |
| `browser-harness==0.1.16` | `browser_exec` runs model-written **Python** | **GAP, largest**: no Python in Blood. Needs a product decision; `browser_cdp` over `http` WebSockets ports cleanly. |
| cua-driver (external binary) | desktop control | keep as an external program driven through `mcp.process` |
| Chromium / Lightpanda (external) | browser | keep external; launch with `std.sys` processes |
| AT-SPI / macOS AX / window APIs | element lists, `read_window_below` | UNKNOWN how much is inside cua-driver versus called directly; the window enumeration for `read_window_below` is in the desktop app, not here |
| `psutil` | process identity, orphan reaping | `std.sys` processes; **GAP** for process tree and start-time queries (read `/proc` on Linux; macOS/Windows need another route) |
| `fal-client` | FAL queue | plain REST over `http` |
| `exa-py`, `firecrawl-py`, `parallel-web` | web providers | plain REST over `http` |
| `ddgs` | DuckDuckGo search | **GAP**: needs an HTML result parser; `html` has entities and escaping only |
| `openai`, `mistralai`, `elevenlabs` SDKs | TTS/STT | plain REST over `http` |
| `edge-tts` (default TTS) | Microsoft Edge voices over WebSocket | **GAP**: write the protocol over `http` WebSockets. UNKNOWN: its handshake is inside the library, not in this repo. |
| `ffmpeg` (external) | transcode, trim, frames | keep external |
| `sounddevice` (PortAudio), `numpy` | microphone and speaker | **GAP**: Blood `audio` is synthesis only. Options: external recorder/player programs (upstream already uses them on Termux and for playback), or FFI, which the ground rules limit to what Blood packages already use. |
| `faster-whisper`, `av` | local Whisper | drop; keep `hermes-asr`, whisper.cpp and command providers as external programs |
| `kittentts`, `piper-tts`, `neutts`, `soundfile` | local TTS | **GAP**: no ONNX/GGUF speech inference in the listed packages. External command providers only; report as not ported. |
| `pyopen-wakeword`, `sherpa-onnx`, `pvporcupine` | wake word | **GAP**: no TFLite/ONNX runner; Porcupine is a closed native library. Needs an external detector program or stays unported. |
| OSV API | MCP package malware check | `http` |

## 7. Oracles

Best first. All paths are under the upstream `tests/`.

1. `tools/mcp/fixtures/{fake_mcp_server,fake_oauth_server,moving_auth_server,ns1212_conformance_server}.py` (rewrite as Blood fakes, or use `mcp.testing`) and `tools/mcp/` (46 entries); `e2e/core/mcp_plugins/mcp_fixture_server.py`; `tools/test_connectors_mcp*.py`.
2. `tools/test_connector*.py` (wire, contract, dispatch policy, effects) with `tools/_connector_effect_fixtures.py`.
3. `acp_adapter/` (94 entries, ~10.8k lines); `fakes/providers/fake_acp_agent.py` is a client-side fake.
4. `tools/test_vision_*.py`, `test_video_*.py`, `test_image_generat*.py`, `test_image_source*.py`; `plugins/image_gen/test_*_provider.py`.
5. `tools/test_web_*.py`, `plugins/web/`.
6. `speech/` (57 files, ~15k lines): provider resolution, chunking, stop phrases, hallucination filter, live engines; `tools/test_tts_*.py`.
7. `tools/test_computer_use*.py` with `fakes/computer_use_fakes.py` / `computer_use_fakes.py`; `computer_use/`.
8. `browser/` (45 files, ~10k lines), `tools/test_browser_*`, `plugins/browser/`.
9. `tools/test_*preview*.py`.

## 8. Slices

Paths are suggestions; the orchestrator assigns them. Line estimates are rough guesses from upstream size, not measurements, and include tests.

| slice | owned path (suggested) | checklist ids | after | est. Blood lines |
|---|---|---|---|---|
| E1 shared: backend selection, secret order, media references, output caches | packages/media_base/ | 471, 498, 530, 570-573 | core, config, secrets | 1,200 |
| E2 MCP client: config, stdio and Streamable HTTP, lifecycle | packages/mcp_client/ (transport files) | 001-037 | core | 4,500 |
| E3 MCP tools, results, trust and policy | packages/mcp_client/ (tool files) | 038-065 | E2 | 3,500 |
| E4 MCP OAuth, CLI, RPCs | packages/mcp_auth/ | 066-076 | E2 | 2,500 |
| E5 MCP server-initiated requests and legacy SSE (Blood package gap) | packages/mcp_compat/ | the sampling, elicitation and SSE lines in 001, 016-017, 021, 062-063, 073 | E2 | 1,500 |
| E6 hosted connectors | packages/connectors/ | 100-125 | E3, E4 | 5,000 |
| E7 web search and extract providers | packages/web/ | 400-415 | E1 | 3,000 |
| E8 vision and video analysis | packages/vision/ | 450-470 | E1, llm | 2,200 |
| E9 image generation and providers | packages/imagegen/ | 480-497 | E1 | 3,500 |
| E10 video generation, FAL, spend gate | packages/videogen/ | 510-529 | E1, approval | 4,000 |
| E11 text to speech (cloud and command) | packages/tts/ | 300-328 | E1 | 3,500 |
| E12 speech to text | packages/stt/ | 330-352 | E1 | 3,500 |
| E13 ACP server | packages/acp/ | 580-613 | gateway RPC contract | 4,500 |
| E14 desktop preview tools | packages/preview_tools/ | 550-564 | gateway server requests | 700 |
| E15 browser: launch, sessions, CDP, policy, vault, cloud providers | packages/browser/ | 200-230 except `browser_exec` | E1 | 7,000 |
| E16 `browser_exec` (needs a decision on the Python gap) | packages/browser_exec/ | the `browser_exec` lines in 200-230 | E15, decision | UNKNOWN |
| E17 computer use (programs stay unported) | packages/computer_use/ | 150-172 | E2 | 5,000 |
| E18 live voice engines and audio routes | packages/voice_live/ | 363-372, 377, 379-384 | E11, E12, gateway | 4,000 |
| E19 local voice: capture, VAD, barge-in, wake word (device and model gaps) | packages/voice_local/ | 355-362, 373-376, 378 | E11, E12, decision | 3,000 |

Total without E16: about 62,000 lines.

## 9. Traps

- **Tool names are frozen per session.** MCP names are sanitised and hashed, and the tool list is part of the cached prompt prefix (§3.3; packages/core/tool.blood says specs have a stable order).
- **Never replay a write whose reply was lost.** Applies to MCP calls and connectors; connector outcome-unknown codes include a 409 that may have run.
- **Trust fails closed**, and the circuit breaker counts only application failures.
- **Scoping.** Session tool scope and per-profile ledgers are different things; secrets under multiplexing come only from the active profile.
- **structuredContent** is dropped or kept by a specific duplicate rule; screenshot de-duplication trips at a streak of 2.
- **computer_use ordering.** Hard blocks run before approval, and `run_steps` approves every step before running the first. Key combos split on `+` or `-`.
- **SSRF and website gates are never skipped by a cache hit**, redirects included.
- **A configured backend is never silently replaced**; autodetect never picks a billed cloud STT provider.
- **Spend gate**: unknown price asks; a stop during the question cancels; nothing is retried after a decline.
- **ACP stdout is protocol only.** Any stray print breaks the editor.
- **Client identifiers.** Upstream's MCP client metadata URL is `https://hermesagent.com/oauth/client-metadata.json`, and some flows use registered client names or IDs (for example the Figma `client_name` behaviour). The licence rule means these must come from user config.
- **Media directive forging.** `MEDIA:` inside a path or error text would be read by the gateway as a file to send (TLE-308).
- **Ownership overlap.** `tools/web_tools*.py`, `web_result_cache.py` and `website_policy.py` are also listed in `docs/port/tools-core.md`. One area must own them before E7 starts.
- **Unowned.** `read_terminal`, `close_terminal`, `set_theme`, tip and tour tools are in neither this map nor `tools-core.md`'s brief.

### UNKNOWN

- UNKNOWN: `acp_adapter/tools.py` per-tool kind/title/content mapping was not read in detail (only its tables located).
- UNKNOWN: the FAL image and video family tables were read for names only; per-model durations, resolutions and argument aliases must be copied from `tools/image_generation_catalog.py` and `plugins/video_gen/fal/__init__.py`.
- UNKNOWN: the full injection-pattern, blocked-command and error-text lists are cited by location, not transcribed.
- UNKNOWN: `edge-tts` wire protocol (lives in the library).
- UNKNOWN: whether `pkg/http` supports SOCKS and environment proxies.
- UNKNOWN: renderer-side behaviour of `desktop_preview`/`drive_preview` (belongs to the desktop app).
