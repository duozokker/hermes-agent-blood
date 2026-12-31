# TUI (TUI)

> Status: COMPLETE map, nothing ported. 814 checklist lines. Read "Limits of this map" at the end before relying on edge cases.

## 1. Purpose

The terminal UI (`ui-tui/`, Ink/TypeScript), the JSON-RPC backend it and every other rich client speak to
(`tui_gateway/`), and the shared wire package (`apps/shared/`, whose OpenRPC file is the contract authority).
Upstream paths are relative to the pinned checkout (commit 932ca7f). Line counts are `wc -l`, tests excluded.

## 2. Files

Two wires share this contract. The **legacy wire** (278 methods) is served by `tui_gateway/server.py` over stdio or
WebSocket. The **canonical wire** `hermes-gateway-v1` (70 methods) is what local Ink uses; its handlers live in
`gateway/session_*.py`, which belong to the gateway area, and only its contract belongs here (ui-tui/CANONICAL_GATEWAY.md:1).

### 2.1 tui_gateway

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| server.py, rpc_dispatch.py, method_ctx.py | 2264 | Method table, dispatch, long-handler pool, profile scoping, ok/err frames; method_ctx only rebinds split modules onto server globals | port; drop method_ctx (Python module-splitting glue) |
| entry.py, _stdin_recovery.py, _env.py, loop_noise.py, __init__.py | 606 | stdio entry point, signals, spurious-EOF recovery, env knob parsing, asyncio noise filter | port entry; drop loop_noise and sys.path shadow guard (Python only) |
| transport.py, ws.py, ws_legacy_fallback.py, session_transports.py, event_publisher.py | 2162 | stdio/WS transports, frame writing, per-connection lanes, multi-viewer session transports, legacy fallback gate on the owner socket | port |
| server_requests.py, connection_capabilities.py, user_device_sidecar.py | 700 | Server-to-client requests, client capability declaration, user-computer relay | port |
| event_replay.py, event_replay_deltas.py, change_watcher.py, change_notice_log.py | 2012 | Per-session event seq + replay ring; disk watchers that broadcast *.changed | port |
| contracts/*.py | 12355 | Pydantic params/result/payload models for every method, server request and event | port as Blood types (one source of truth); the OpenRPC file is generated from them |
| methods_session.py, methods_session_{branch,control,foreign,interrupt,model_guard,seed}.py, methods_subagents.py, session_registry.py, session_lifecycle.py, session_reaper.py, session_workdir.py, session_history.py, session_compression.py, resume.py, turn_claim.py, turn_marker.py, session_auto_continue.py, store_handles.py | 10031 | Legacy session create/resume/close/history/undo/branch/compress/interrupt, live registry, idle reaping, crash auto-continue, delegation and subagent RPCs | port; merge turn_claim/resume/store_handles into session modules |
| prompt_turn.py, methods_prompt.py, prompt_attachments.py, side_attachments.py, stream_segments.py, tool_progress.py, agent_callbacks.py, agent_factory.py, checkpoints.py, display_bounds.py, render.py, user_messages.py | 6374 | Prompt turn, attachments, approvals/answers, tool and stream events, agent construction per session, user-facing refusal copy | port |
| session_notifications.py, notification_park.py, owner_forward.py, plugin_inject.py, free_tier_task_done.py | 2037 | Background-process/delegation/kanban/loop notification poller, parking, serve-to-owner forwarding, plugin message injection | port |
| model_switch.py | 550 | Live /model switch, persistence, runtime snapshot, profile runtime scope | port |
| methods_config.py, methods_config_set.py | 1198 | config.get/set, setup.*, projects route shims | port |
| methods_complete.py, methods_complete_helpers.py, slash_fuzzy.py, command_discovery.py | 1299 | complete.path / complete.slash / paste.collapse / model keys, commands.catalog | port |
| methods_slash.py, slash_worker.py, slash_worker_client.py | 1034 | slash.exec; per-session HermesCLI child process for unported commands | port behaviour of slash.exec; merge the worker child into in-process dispatch (it exists only because HermesCLI is a heavy Python object) |
| methods_tools.py, methods_tools_{plugin_commands,plugin_servers,processes}.py, mcp_rpc_helpers.py, mcp_oauth_sessions.py, install_report.py, methods_plugin_catalog.py, methods_browser.py, methods_images.py | 2889 | Tools, processes, rollback, cron, skills, plugins, MCP, learning graph, browser CDP, image RPCs | port (the engines behind them belong to other areas) |
| methods_voice.py, methods_voice_listener.py | 1124 | voice.*, wake.*, ping, barge-in listener | port |
| methods_connectors.py, methods_connectors_account.py, connector_payload.py, connector_refusals.py, methods_vault.py, methods_provider_auth.py, methods_onboarding.py, methods_free_tier.py, methods_shared_metrics.py, billing_view.py | 2298 | Connectors, vault, OAuth health, onboarding, free tier, metrics consent, billing/subscription serializers | port |
| methods_profiles.py, profile_roster_cache.py, launch_profile_policy.py, methods_projects.py, project_tree.py, project_tree_paging.py, git_probe.py, methods_i18n.py, methods_machine.py, pet_sheet.py, theme_bridge.py | 3526 | Profiles, multi-home fail-closed policy, projects tree, git probing, language packs, machine facts, pet sheets, set_theme bridge | port |
| methods_display.py, methods_display_watch.py | 454 | Bot Screen (headless Xfce desktop, noVNC ticket, lease); Desktop app only | port last |
| methods_groups.py, methods_groups_forward.py, methods_bot_relay.py, hosted_room_*.py (15 files) | 7535 | Hosted Group Chat rooms across profiles/machines and cross-connection bot relay; Desktop features, no Ink UI | port last (own slice) |
| compute_host.py, compute_host_bridge.py, host_supervisor.py | 1771 | Optional `dashboard.turn_isolation`: agent turns in a child process to escape the Python GIL | drop: exists only to work around the GIL; keep the config key accepted and ignored |
| synthetic_turn.py | 124 | Test harness that burns the GIL to certify isolation | drop: test harness |
| AGENTS.md | 246 | Contributor notes | drop: docs |

### 2.2 apps/shared (19,549 non-test lines of TypeScript, plus the contract JSON)

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| src/gateway-contract.openrpc.json | 60970 (JSON) | Contract authority: 278 legacy methods, 70 canonical, 22 server requests, 86 events, 1016 schemas | port: the Blood types must reproduce it; keep the file as a conformance fixture |
| src/gateway-contract.generated.ts, gateway-types.ts, gateway-events.ts, billing-types.ts | 9865 | Generated and hand-written TS types for the wire | merge into the Blood contract types |
| src/json-rpc-channel.ts, json-rpc-gateway.ts, gateway-liveness-policy.ts, reconnect-backoff.ts, websocket-url.ts, gateway-failure.ts, gateway-text.ts, circular-buffer.ts | 3249 | JSON-RPC channel, heartbeat, reconnect, event replay, failure classification | port (one client library) |
| src/node/gateway-client.ts, node/prompt-history.ts, gateway-canonical.ts | 1336 | Ink's client: attach, owner recovery, canonical adapters, history file | port |
| src/slash.ts, slash-input.ts, slash-score.ts, fuzzy.ts, interpolation.ts, model-search-text.ts, reasoning-effort.ts, provider-names.ts, profile-id.ts, skill-scaffold.ts | 746 | Slash parsing, completion application and ranking, small shared vocabularies | port; fuzzy merges into Blood `fuzzy` only if ranking matches fuzzy.test.ts |
| src/color.ts, ansi.ts, format.ts, text-clip.ts, skin.ts, usage-tick.ts, plan-usage.ts, charge-settlement.ts, billing-policy.ts, provider-auth-health.ts, prompt-suggestion.ts, i18n.ts | 1387 | Colour maths, clipping, skin shape, usage and billing presentation, i18n pack merge | port |
| src/theme-presets.ts, translucency.ts, user-device.ts, session-http-mutations.ts, file-url.ts, cloud-signin-ipc.ts, ui-preferences-merge.ts, plugin-ws-path.ts, ssh-gateway-attach-errors.ts, update-debt.ts, catalog-*.ts, backend-scope.ts, and other small Desktop helpers; catalog-curation.json | about 2000 | Desktop/web-only client helpers (no ui-tui import) | out of area: desktop |
| src/index.ts, *.config.ts, package.json | 268 | TS barrel and build config | drop: TS packaging glue |
| src/slash-exec-verdicts.json, src/node/control-socket.vectors.json | data | Fixtures shared with Python tests | keep as test oracles |

### 2.3 ui-tui (about 36,000 lines in src/, 27,764 in packages/hermes-ink)

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| src/entry.tsx, app.tsx, gatewayClient.ts, localGatewayBootstrap.ts, launchOptions.ts, banner.ts, types.ts | 829 | Process entry, client wiring, launch env, banner art, shared types | port |
| src/app/useMainApp.ts, useSessionLifecycle.ts, useConfigSync.ts, uiStore.ts, overlayStore.ts, turnStore.ts, interfaces.ts, gatewayContext.tsx, gatewayRecovery.ts, gatewayStartTimeout.ts, startupLatency.ts, liveSessions.ts, sessionResumeView.ts, setupHandoff.ts, wakeState.ts, useProgramStatus.ts, useProgramResume.ts | about 4500 | App state, session lifecycle, config polling, recovery | port; React stores merge into one state struct |
| src/app/createGatewayEventHandler.ts, turnController.ts, createServerRequestHandler.ts, gatewayCanonicalEvents.ts, clarifyTranscript.ts, providerAuthHealth.ts, backgroundSessionNotices.ts, serverRequestStore.ts, userMessages.ts, delegationStore.ts, spawnHistoryStore.ts | about 4600 | Events and server requests -> transcript and prompt state | port |
| src/app/useComposerState.ts, useInputHandlers.ts, useSubmission.ts, submissionCore.ts, submissionDestination.ts, queueSlash.ts, steerOrQueue.ts, pasteStore.ts, inputSelectionStore.ts, promptSuggestionStore.ts, voice*.ts, and the remaining small app/ files | about 5500 | Composer, keys, submit, queue, paste | port |
| src/app/createSlashHandler.ts, slashCatalog.ts, slashOffer.ts, app/slash/** | 5200 | Slash dispatch and every client command | port |
| src/components/{appLayout,appChrome,appOverlays,branding,helpHint,goalBar,loopBar,todoPanel,queuedMessages,fpsOverlay,loaders}.tsx | 3200 | Screen layout and chrome | port |
| src/components/{messageLine,markdown,streamingMarkdown,streamingAssistant,thinking,inlineImage,cellImage,pasteSections}.tsx | 3600 | Transcript rendering | port; markdown merges onto Blood `md` events |
| src/components/{textInput,prompts,maskedPrompt}.tsx | 3000 | Text input and blocking prompts | port; textInput merges onto `tui` text input where behaviour matches |
| src/components/ remaining overlays (switcher, model/pet/skills/plugins pickers, agents, journey, billing, subscription, connectors, connection, rewind, overlay primitives, widgetGrid, gridTest, gridStreamsDemo) | about 10300 | Pickers and full screens | port; drop gridStreamsDemo/gridTestOverlay only if `/grid-test` is dropped (it is user-visible, so default port) |
| src/hooks/** | 1932 | Completion, history, queue, virtual history | port; virtual history merges onto `tui.VList` |
| src/lib/** | 9222 | Terminal helpers, clipboard, memory monitor, math, syntax, subagent tree, pending-input journal | port; drop memoryMonitor/memory.ts heap dumps (V8-specific), termux shims only if Android is not a target (UNKNOWN) |
| src/domain/**, config/**, content/**, protocol/**, types/** | 1420 | Pure rules, limits, strings | port |
| src/i18n/** | 2850 | English catalogue and pack loading | port |
| src/theme.ts | 971 | Theme derivation and skin mapping | port |
| src/sdk/** | 1386 | Widget SDK and built-in widget apps | port built-in apps; user `.mjs` widgets are a GAP (section 6) |
| packages/hermes-ink/src/** | 27764 | Forked Ink: React reconciler, yoga layout, screen diff, terminal I/O, key parser, selection, ScrollBox | merge into Blood `tui`/`terminal`; port only the behaviours in 3.15 and 3.19 that those lack |
| scripts/gateway_bootstrap.py, clipboard_image.py | 141 | Python helpers that find/start the gateway and read the clipboard | merge into the TUI binary (they exist because Ink is not Python) |
| scripts/ (benchmarks, probes, billing fixtures, profiler, i18n export) | about 1950 | Developer tooling | drop: repo CI and developer tooling |
| package.json, tsconfig*, vitest/oxlint config, README.md | - | Build glue and docs (CANONICAL_GATEWAY.md is cited above) | drop: packaging glue |

## 3. Behaviour checklist

Notation: `name?` optional key, `T|null` nullable, `=v` default. `open` means producer-owned extra keys pass through. Nested type names are
schemas in `apps/shared/src/gateway-contract.openrpc.json` `components.schemas` (same names as the Pydantic classes under `tui_gateway/contracts/`).
Each line cites the handler (or first emitter) and then the contract declaration. A method line is done only when the params, result shape and
behaviour match; the description is a summary, the handler is the spec.


### 3.1 Legacy wire: client -> server methods (278)


#### agents

- [ ] TUI-001 `agents.list` `(profile?:str|null) -> {processes?:AgentProcessRow[]}` Registry-wide background process summary for `/agents`. (tui_gateway/methods_tools.py:275; tui_gateway/contracts/tools_commands.py:86)

#### approval

- [ ] TUI-002 `approval.pending` `(session_id:str, profile?:str|null) -> {approvals:PendingApproval[]}` Replay the approvals still waiting on this session (reconnect / polling). (tui_gateway/methods_prompt.py:1543; tui_gateway/contracts/prompt_voice.py:377)
- [ ] TUI-003 `approval.received` `(session_id:str, profile?:str|null, request_id:str) -> {acknowledged:bool}` Tell the backend the card is on screen, so its timeout clock starts. (tui_gateway/methods_prompt.py:1557; tui_gateway/contracts/prompt_voice.py:389)
- [ ] TUI-004 `approval.respond` `(session_id:str, profile?:str|null, choice?:str|null, all?:bool|null, request_id?:str|null, reason?:str|null, include?:int[]|null) -> {resolved:int}` Deliver the user's decision on a dangerous command (falls back to durable identity on a stale sid). (tui_gateway/methods_prompt.py:1568; tui_gateway/contracts/prompt_voice.py:410)
- [ ] TUI-005 `approval.save_rule` `(session_id:str, profile?:str|null, request_id:str) -> {status:saved|already_covered|already_saved|pending|unknown|not_allowed|profile_gone|not_saved, pattern_keys?:str[]|null}` Save an expired approval's proposed rule for next time; never runs the expired action. (tui_gateway/methods_prompt.py:1586; tui_gateway/contracts/prompt_voice.py:434)

#### billing

- [ ] TUI-006 `billing.auto_reload` `(profile?:str|null, enabled?:bool, threshold?:num|str|null, top_up_amount?:num|str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null}` Enable/disable auto top-up with its threshold and reload amount (billing:manage). (tui_gateway/methods_session.py:1802; tui_gateway/contracts/billing_delegation_pets.py:347)
- [ ] TUI-007 `billing.charge` `(profile?:str|null, amount_usd?:num|str|null, idempotency_key?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null, charge_id?:str|null, idempotency_key?:str|null}` Start a one-off top-up charge (billing:manage, idempotent). (tui_gateway/methods_session.py:1785; tui_gateway/contracts/billing_delegation_pets.py:316)
- [ ] TUI-008 `billing.charge_status` `(profile?:str|null, charge_id?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null, status?:str|null, amount_usd?:str|num|null, settled_at?:str|null, reason?:str|null}` Poll one charge by id. (tui_gateway/methods_session.py:1789; tui_gateway/contracts/billing_delegation_pets.py:333)
- [ ] TUI-009 `billing.keep_going_on_credits` `(profile?:str|null, enabled?:bool) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null}` Window plans: turn 'Keep going on credits' on/off (billing:manage). (tui_gateway/methods_session.py:1804; tui_gateway/contracts/billing_delegation_pets.py:355)
- [ ] TUI-010 `billing.state` `(profile?:str|null) -> {ok:bool, logged_in:bool, free_tier_account?:bool, free_tier_model?:str|null, org_name?:str|null, org_slug?:str|null, role?:str|null, is_admin?:bool|null, can_change_plan?:bool|null, can_charge?:bool|null, balance_usd?:str|null, balance_display?:str|null, cli_billing_enabled?:bool|null, charge_presets?:str[]|null, charge_presets_display?:str[]|null, min_usd?:str|null, max_usd?:str|null, card?:BillingCardInfo|null, payment_method?:BillingPaymentMethod|null, monthly_cap?:BillingMonthlyCap|null, auto_reload?:BillingAutoReload|null, keep_going_on_credits?:bool|null, portal_url?:str|null, error?:str|null, usage?:UsageModel|null, plan_usage?:PlanUsage|null}` Read-only billing view (no scope); the Nous free tier is answered locally without a portal call. (tui_gateway/methods_session.py:1716; tui_gateway/contracts/billing_delegation_pets.py:174)
- [ ] TUI-011 `billing.step_up` `(profile?:str|null, session_id?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null, granted?:bool|null}` Run the billing:manage device flow; the URL/code arrive via billing.step_up.verification. (tui_gateway/methods_session.py:1808; tui_gateway/contracts/billing_delegation_pets.py:369)

#### bot_delivery

- [ ] TUI-012 `bot_delivery.list` `(profile?:str|null) -> {sender:str, deliveries:BotDeliveryRow[]}` Read-only: this bot's unsettled message_agent deliveries to local teammates, newest first. (tui_gateway/methods_bot_relay.py:155; tui_gateway/contracts/groups_bot_relay.py:800)

#### bot_relay

- [ ] TUI-013 `bot_relay.deliver` `(id:str, profile:str, message:str, from_profile?:str|null, from_handle?:str|null, from_connection?:str|null) -> {status:str, delivery_id:str, profile_home:str, session_id:str, admission_id?:str|null, refused?:true|null, message:str, reply?:str|null, retry_admission_id?:str|null, error?:str|null, reason?:str|null, target_state?:idle|working|waiting_approval|waiting_clarify|paused|null}` Forward an identified DM to the target profile's authority and return its delivery receipt. (tui_gateway/methods_bot_relay.py:79; tui_gateway/contracts/groups_bot_relay.py:749)
- [x] TUI-014 `bot_relay.outbox.drain` `(profile?:str|null, desktop?:str|null) -> {envelopes:RelayEnvelope[]}` Atomically claim the pending cross-connection envelopes the calling Desktop may carry: unstamped ones and its own. (tui_gateway/methods_bot_relay.py:65; tui_gateway/contracts/groups_bot_relay.py:707)
- [x] TUI-015 `bot_relay.reply` `(profile?:str|null, id:str, reply?:str|null, error?:str|null, reason?:str|null) -> {ok?:bool=true}` Write a relayed reply and/or typed error for an envelope so the sender-side waiter resolves. (tui_gateway/methods_bot_relay.py:137; tui_gateway/contracts/groups_bot_relay.py:760)
- [x] TUI-016 `bot_relay.roster.sync` `(profile?:str|null, agents?:RelayAgentRow[]|null, desktop?:str|null) -> {count:int}` Replace the calling Desktop's rows in this gateway's view of agents on other connections; answers the accepted row count. (tui_gateway/methods_bot_relay.py:38; tui_gateway/contracts/groups_bot_relay.py:680)

#### browser

- [ ] TUI-017 `browser.manage` `(action?:status|connect|disconnect="status", url?:str|null, session_id?:str|null, profile?:str|null) -> {connected:bool, url?:str|null, messages?:str[]|null}` Inspect, attach to, or drop the CDP browser the tools use; `messages` narrate a connect. (tui_gateway/methods_tools.py:1246; tui_gateway/contracts/tools_commands.py:585)

#### clarify

- [ ] TUI-018 `clarify.lock` `(request_id:str, question_id:str, answer?:None, profile?:str|null) -> {status:ok|expired, remaining?:str[]|null}` Lock one answer of a batch clarify request (editable until every question is locked). (tui_gateway/methods_prompt.py:1505; tui_gateway/contracts/prompt_voice.py:348)

#### cli

- [ ] TUI-019 `cli.exec` `(argv:str[], timeout?:int|null, profile?:str|null) -> {blocked:bool, code:int, output:str, hint?:str|null}` Run `hermes <argv>` non-interactively and capture its output; `blocked` explains a refusal. (tui_gateway/methods_tools.py:459; tui_gateway/contracts/tools_commands.py:199)

#### client

- [ ] TUI-020 `client.activity` `(sessions:str[], idle_seconds:num, basis:system|page, can_alert?:bool|null, away?:bool) -> {{}}` Whether the user is at this client, sent only when `client.capabilities` answered `client_activity: true`; each report… (tui_gateway/methods_voice.py:448; tui_gateway/contracts/liveness.py:203)
- [ ] TUI-021 `client.capabilities` `(server_requests?:bool, desktop_local?:bool, client?:CanonicalClientIdentity|null, device?:UserDeviceDescriptor|UserDeviceOff|null) -> {server_requests:str[], declines_not_shown?:bool, canonical_clarify_batch?:bool, client_activity?:bool, client_activity_connection?:bool, project_sessions_paging?:bool, device_bridge?:bool, device_bridge_profiles?:bool, device_bridge_connections?:bool, device_bridge_allowlist?:bool, device_bridge_hardware?:bool}` What the calling client handles, sent once per connection (after gateway.ready); returns the server→client request methods… (tui_gateway/methods_voice.py:435; tui_gateway/contracts/liveness.py:179)

#### clipboard

- [ ] TUI-022 `clipboard.paste` `(session_id:str, profile?:str|null) -> {name?:str|null, width?:int|null, height?:int|null, token_estimate?:int|null, attached:bool, path?:str|null, count?:int|null, remainder?:str|null, text?:str|null, bytes?:int|null, message?:str|null}` Save the host clipboard image into the session and queue it for the next turn. (tui_gateway/methods_prompt.py:1118; tui_gateway/contracts/prompt_voice.py:124)

#### command

- [ ] TUI-023 `command.dispatch` `(name:str, arg?:str|null, session_id?:str|null, profile?:str|null) -> {type:exec|alias|plugin|send|skill|prefill, output?:str|null, target?:str|null, message?:str|null, notice?:str|null, goal_resume?:str|null, display?:str|null, name?:str|null, status?:str|null}` Run a quick/plugin/bundle/skill/built-in slash command and answer a structured directive. (tui_gateway/methods_tools.py:1010; tui_gateway/contracts/tools_commands.py:312)
- [ ] TUI-024 `command.resolve` `(name?:str|null, profile?:str|null) -> {canonical:str, description:str, category:str}` Canonical registry command for a name or alias. (tui_gateway/methods_tools.py:479; tui_gateway/contracts/tools_commands.py:275)

#### commands

- [ ] TUI-025 `commands.catalog` `(session_id?:str|null, profile?:str|null) -> {pairs?:str[][], sub?:map<str[]>, canon?:map<str>, commands?:map<CommandCatalogMeta>, categories?:CommandCategory[], skills?:map<SkillCatalogEntry>, skill_count?:int, warning?:str, plugin_discovery_error?:str, plugin_commands?:map<str>, plugin_busy_commands?:str[], retired?:map<str>}` Categorized slash metadata (registry, quick, plugin, skill) for completion menus. (tui_gateway/methods_tools.py:444; tui_gateway/contracts/tools_commands.py:260)

#### complete

- [ ] TUI-026 `complete.path` `(profile?:str|null, word?:str|null, cwd?:str|null, session_id?:str|null, draft?:bool|null, cwd_explicit?:bool|null) -> {items?:CompletionItem[]}` Path / @-reference completions for the composer (files, folders, profiles, plugin providers). (tui_gateway/methods_complete.py:245; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:51) (hermes.rpc test “commands, completion, tools and one-off prompts answer over the shared engines”) (audit: profile and plugin provider completions untested)
- [ ] TUI-027 `complete.slash` `(text?:str|null, session_id?:str|null, profile?:str|null) -> {items?:CompletionItem[], replace_from?:int|null}` Ranked slash-command / skill completions for a `/` token. (tui_gateway/methods_complete.py:300; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:71)

#### config

- [ ] TUI-028 `config.get` `(profile?:str|null, key:str, cwd?:str|null, session_id?:str|null) -> {value?:str|bool|null, managed?:bool|null, display?:str|null, tool_progress?:str|null, model?:str|null, provider?:str|null, providers?:ConfigProviderRef[]|null, home?:str|null, cwd?:str|null, branch?:str|null, config?:object|null, prompt?:str|null, mtime?:num|null, mcp_rev?:str|null}` Read one normalised config value (or the whole effective config) the way the UIs render it. (tui_gateway/methods_config.py:320; tui_gateway/contracts/config_free_tier_control.py:66)
- [ ] TUI-029 `config.set` `(profile?:str|null, key:str, value?:None, session_id?:str|null, scope?:str|null, confirm_expensive_model?:bool) -> {key:str, value?:str|bool|null, warning?:str|null, confirm_required?:bool|null, confirm_message?:str|null, scope?:str|null, deferred?:bool|null, tool_progress?:str|null, cwd?:str|null, branch?:str|null, history_reset?:bool|null, info?:SessionLiveInfo|null}` Change one config key (persisted or session-scoped) and read back the normalised value. (tui_gateway/methods_config_set.py:598; tui_gateway/contracts/config_free_tier_control.py:105)
- [ ] TUI-030 `config.show` `(profile?:str|null) -> {sections?:ConfigSection[], …open}` Masked, display-ready config summary (model / agent / environment rows). (tui_gateway/methods_tools.py:1260; tui_gateway/contracts/tools_commands.py:384)

#### connection

- [ ] TUI-031 `connection.respond` `(profile?:str|null, owner:SessionOwner|AccountOwner, op_id:str, result:ConnectionAnswer) -> {status:"ok", settled:bool}` Per-target outcomes from the card, and an optional Continue. (tui_gateway/methods_connectors.py:376; tui_gateway/contracts/connectors_operation.py:310)

#### connectors

- [ ] TUI-032 `connectors.accounts` `(profile?:str|null, connector?:str|null) -> {accounts:ConnectorAccountRow[]}` The scoped member's hosted connector accounts, optionally filtered by connector slug. (tui_gateway/methods_connectors_account.py:93; tui_gateway/contracts/connectors.py:213)
- [ ] TUI-033 `connectors.accounts.remove` `(profile?:str|null, connection_id:str) -> {connection_id:str, connector:str, status:"removed"}` Remove one hosted connector account owned by the scoped member. (tui_gateway/methods_connectors_account.py:168; tui_gateway/contracts/connectors.py:231)
- [ ] TUI-034 `connectors.accounts.rename` `(profile?:str|null, connection_id:str, alias:str) -> {connection_id:str, connector:str, status:pending|active|failed|expired|revoked|inactive, status_reason?:str|null, label:str, alias?:str|null, active:bool, disabled?:bool, created_at:str, updated_at:str}` Name or rename one hosted connector account owned by the scoped member. (tui_gateway/methods_connectors_account.py:130; tui_gateway/contracts/connectors.py:244)
- [ ] TUI-035 `connectors.catalog` `(profile?:str|null) -> {connectors:ConnectorCatalogRow[]}` The hosted connector catalog available to the scoped member. (tui_gateway/methods_connectors_account.py:76; tui_gateway/contracts/connectors.py:174)
- [ ] TUI-036 `connectors.connect` `(profile?:str|null, owner:SessionOwner|AccountOwner, connectors:str[], reconnect?:bool, alias?:str|null, connection_id?:str|null) -> {op_id:str, seq:int, deadline_at:num, settled:bool, settled_at?:num|null, settled_by?:all_resolved|continue|deadline|interrupt|null, targets:ConnectionOperationTarget[], status?:initiated|settled|null, note?:str|null}` Start or re-initiate authorization for named connectors on a session or account operation. (tui_gateway/methods_connectors.py:306; tui_gateway/contracts/connectors.py:99)
- [ ] TUI-037 `connectors.list` `(profile?:str|null, owner:SessionOwner|AccountOwner) -> {available:bool, connectors:ConnectorRow[], reason?:"NEEDS_NOUS_AUTH"|null}` Connector catalog + connection state for one session or profile account owner. (tui_gateway/methods_connectors.py:300; tui_gateway/contracts/connectors.py:66)
- [ ] TUI-038 `connectors.operation.status` `(profile?:str|null, owner:SessionOwner|AccountOwner, op_id:str) -> {op_id:str, seq:int, deadline_at:num, settled:bool, settled_at?:num|null, settled_by?:all_resolved|continue|deadline|interrupt|null, targets:ConnectionOperationTarget[]}` The current snapshot of one open session or account operation. (tui_gateway/methods_connectors.py:351; tui_gateway/contracts/connectors_operation.py:262)
- [ ] TUI-039 `connectors.operation.wake` `(profile?:str|null, owner:SessionOwner|AccountOwner, op_id:str) -> {status:"ok"}` The browser leg came back (hermes://connections/done): read the accounts now, not at the next tick. (tui_gateway/methods_connectors.py:363; tui_gateway/contracts/connectors_operation.py:270)
- [ ] TUI-040 `connectors.policy.get` `(profile?:str|null) -> {layers:ConnectorPolicyLayer[], effective:ConnectorPolicyEffectiveUnrestricted|ConnectorPolicyEffectiveDenyAll|ConnectorPolicyEffectiveAllow|ConnectorPolicyEffectiveDeny}` Policy layers for the scoped member, from organization to member scope. (tui_gateway/methods_connectors_account.py:202; tui_gateway/contracts/connectors.py:340)
- [ ] TUI-041 `connectors.policy.set` `(profile?:str|null, change:ToolsChange|ConnectorChange, expected_revision:str) -> {revision:str, effective:ConnectorPolicyEffectiveUnrestricted|ConnectorPolicyEffectiveDenyAll|ConnectorPolicyEffectiveAllow|ConnectorPolicyEffectiveDeny}` Apply one scoped member connector or tool-list policy change. (tui_gateway/methods_connectors_account.py:232; tui_gateway/contracts/connectors.py:374)
- [ ] TUI-042 `connectors.tools` `(profile?:str|null, slug:str, refresh?:bool) -> {connector:str, toolkit_version:str, etag:str, fetched_at:num, source:cache|network|revalidated, stale:bool, tools:ConnectorToolRow[]}` The scoped profile's cached or current tool list for one connector. (tui_gateway/methods_connectors_account.py:51; tui_gateway/contracts/connectors.py:150)

#### cron

- [ ] TUI-043 `cron.manage` `(action?:list|add|remove|pause|resume="list", name?:str|null, include_disabled?:bool|str|null, schedule?:str|null, prompt?:str|null, repeat?:int|str|null, continuity?:bool|str|null, deliver?:str|null, profile?:str|null) -> {success?:bool|null, error?:str|null, count?:int|null, jobs?:CronJobRow[]|null, scoped?:str|null, gateway_running?:bool|null, warning?:str|null, job_id?:str|null, name?:str|null, skill?:str|null, skills?:str[]|null, schedule?:str|null, repeat?:int|str|null, deliver?:str|null, next_run_at?:str|null, job?:CronJobRow|null, message?:str|null, guidance?:any|null, removed_job?:CronRemovedJob|null, …open}` List/add/remove/pause/resume cron jobs in the (optionally profile-scoped) cron store. (tui_gateway/methods_tools.py:1349; tui_gateway/contracts/tools_commands.py:559)

#### delegation

- [ ] TUI-044 `delegation.pause` `(profile?:str|null, paused?:bool=true) -> {paused:bool}` Block/unblock NEW spawns globally (active children keep running); returns the new state. (tui_gateway/methods_session.py:2055; tui_gateway/contracts/billing_delegation_pets.py:411)
- [ ] TUI-045 `delegation.status` `(profile?:str|null) -> {active:ActiveSubagent[], paused:bool, max_spawn_depth:int, max_concurrent_children:int}` Running subagent tree plus the spawn pause flag and limits. (tui_gateway/methods_session.py:2047; tui_gateway/contracts/billing_delegation_pets.py:399)

#### diagnostics

- [ ] TUI-046 `diagnostics.share_nous` `(error_context?:str|null, extra_files?:map<str>|null, log_lines?:int|null) -> {ok:bool, view_url?:str|null, upload_id?:str|null, expires_at?:str|null, error?:str|null}` Upload a force-redacted debug bundle to Nous-internal diagnostics storage. (tui_gateway/methods_config.py:536; tui_gateway/contracts/config_free_tier_control.py:177)

#### display

- [ ] TUI-047 `display.install` `(profile?:str|null) -> {started:bool, command?:str|null, profile_key:str}` Run the distro package install on the gateway host; progress streams as display.install.log/.done. (tui_gateway/methods_display.py:190; tui_gateway/contracts/display.py:134)
- [ ] TUI-048 `display.lease.acquire` `(profile?:str|null, viewer_id:str, reason?:str|null) -> {lease:DisplayLease}` Take over: the human named by a viewer id this connection minted controls the screen. (tui_gateway/methods_display.py:241; tui_gateway/contracts/display.py:147)
- [ ] TUI-049 `display.lease.release` `(profile?:str|null, viewer_id?:str|null, force?:bool|null) -> {lease:DisplayLease}` Hand back. Without a viewer id the release is refused while a human holds unless force. (tui_gateway/methods_display.py:258; tui_gateway/contracts/display.py:156)
- [ ] TUI-050 `display.observe` `(profile?:str|null, viewer_id?:str|null) -> {profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str, ticket:str, path:str, viewer_id:str}` Mint a single-use ticket for /api/display/ws and the server-minted viewer id for this connection. (tui_gateway/methods_display.py:149; tui_gateway/contracts/display.py:112)
- [ ] TUI-051 `display.start` `(profile?:str|null) -> {profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str}` Start this profile's Xvnc + Xfce (idempotent); blocks until the display is published. (tui_gateway/methods_display.py:81; tui_gateway/contracts/display.py:86)
- [ ] TUI-052 `display.status` `(profile?:str|null) -> {profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str}` Runtime + lease snapshot for this profile's screen. (tui_gateway/methods_display.py:50; tui_gateway/contracts/display.py:71)
- [ ] TUI-053 `display.stop` `(profile?:str|null, force?:bool|null) -> {profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str, stopped:bool}` Stop the screen. Refused (5300, code viewer_mismatch) while a human holds unless force. (tui_gateway/methods_display.py:93; tui_gateway/contracts/display.py:98)
- [ ] TUI-054 `display.switchSandboxImage` `(profile?:str|null, approve?:bool=true) -> {profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str, docker_image:str}` Decide the pending default sandbox image switch for this profile; refused when none is pending. (tui_gateway/methods_display.py:176; tui_gateway/contracts/display.py:130)
- [ ] TUI-055 `display.thumbnail` `(profile?:str|null) -> {data_url?:str|null, suppressed?:str|null}` One JPEG grab of the bot's screen; read-only, never changes the lease. (tui_gateway/methods_display.py:60; tui_gateway/contracts/display.py:83)

#### file

- [ ] TUI-056 `file.attach` `(session_id:str, profile?:str|null, path?:str|null, data_url?:str|null, name?:str|null, staged_upload?:StagedFileUpload|null) -> {attached:bool, name:str, path:str, ref_path:str, ref_text:str, uploaded:bool}` Stage a non-image file into the session workspace and hand back its @file: ref. (tui_gateway/methods_prompt.py:1333; tui_gateway/contracts/prompt_voice.py:245)

#### free_tier

- [ ] TUI-057 `free_tier.ack_notice` `(profile?:str|null) -> {acked:bool}` Mark the one-time availability notice as shown on the free-tier identity. (tui_gateway/methods_free_tier.py:93; tui_gateway/contracts/config_free_tier_control.py:298)
- [ ] TUI-058 `free_tier.challenge_result` `(profile?:str|null, url:str, attempt?:int, outcome:done|failed|closed|timeout|refused|error|unsupported) -> {accepted:bool}` Report a browser window outcome for the matching pending attempt; mint remains authoritative. (tui_gateway/methods_free_tier.py:119; tui_gateway/contracts/config_free_tier_control.py:277)
- [ ] TUI-059 `free_tier.claim_nudge` `(profile?:str|null, kind?:trial|connector="trial") -> {claimed:bool}` Claim the due sign-in offer; true for exactly one caller each time an offer comes due. (tui_gateway/methods_free_tier.py:105; tui_gateway/contracts/config_free_tier_control.py:310)
- [ ] TUI-060 `free_tier.provision` `(profile?:str|null) -> {has_guest:bool, enabled:bool, error?:str|null, error_code?:str|null, retryable?:bool|null, retry_after?:int|null}` Explicit retry of the free-tier identity mint when the boot bootstrap could not create it. (tui_gateway/methods_free_tier.py:66; tui_gateway/contracts/config_free_tier_control.py:290)
- [ ] TUI-061 `free_tier.status` `(profile?:str|null) -> {has_guest:bool, enabled:bool, available:bool, notice_pending:bool, model:str, label:str, error?:str|null, error_code?:str|null, retryable?:bool|null, retry_after?:int|null, challenge?:FreeTierChallengePayload|null, nudge_due_in?:int|null, connector_nudge_due_in?:int|null, notices?:FreeTierNotice[]|null}` Pure read of the focused profile's free-tier identity state (no network, no side effects). (tui_gateway/methods_free_tier.py:20; tui_gateway/contracts/config_free_tier_control.py:263)

#### gateway

- [ ] TUI-062 `gateway.capabilities` `() -> {per_session_exclusive_submit:bool, resumed_handshake?:bool}` What THIS build enforces (a client withholds a feature unless advertised). (tui_gateway/methods_voice.py:424; tui_gateway/contracts/liveness.py:36)

#### groups

- [x] TUI-063 `groups.approve` `(profile?:str|null, room_id:str, member_id:str, task_id:str, execution_generation:int, choice:once|session|always|deny, request_id:str) -> {approved?:bool=true, result:object}` Resolve one exact pending approval raised by a local or peer room member. (tui_gateway/methods_groups.py:597; tui_gateway/contracts/groups_bot_relay.py:447)
- [x] TUI-064 `groups.attachment.download` `(profile?:str|null, room_id:str, event_id:str, attachment_id:str) -> {attachment_id:str, kind:str, name:str, size:int, mime:str, sha256:str, state:str, created_at:num, idempotent:bool, event_id?:str|null, data_base64:str, …open}` Read one committed attachment for a live room viewer. (tui_gateway/methods_groups.py:524; tui_gateway/contracts/canonical.py:838)
- [x] TUI-065 `groups.attachment.upload` `(profile?:str|null, room_id:str, upload_id:str, kind:str, name:str, mime:str, data_base64:str) -> {attachment_id:str, kind:str, name:str, size:int, mime:str, sha256:str, state:str, created_at:num, idempotent:bool, event_id?:str|null, …open}` Store one attachment for a later groups.send manifest (idempotent per upload_id). (tui_gateway/methods_groups.py:513; tui_gateway/contracts/canonical.py:823)
- [x] TUI-066 `groups.capabilities` `(profile?:str|null) -> {protocol_version:int, driver:bool, persistent_process:bool, authority_gateway_id:str, room_link:RoomLinkStatus, features:str[], methods:str[], max_log_limit:int, seatable_profiles?:str[]|null}` Describe the hosted-room protocol implemented by this gateway. (tui_gateway/methods_groups.py:243; tui_gateway/contracts/groups_bot_relay.py:180)
- [x] TUI-067 `groups.context` `(profile?:str|null, room_id:str, event_id:str, purpose:str, notes:str, routing?:everyone|lead|auto|null, lead_member_id?:str|null) -> {context:RoomContext, event:RoomEvent}` Set one hosted room's purpose and shared notes; members see them from the next message. (tui_gateway/methods_groups.py:24; tui_gateway/contracts/groups_bot_relay.py:360)
- [x] TUI-068 `groups.continue` `(profile?:str|null, room_id:str, discussion_event_id:str) -> {continued?:bool=true, event:RoomEvent}` Grant a discussion paused at its cap (room.activity bounded) one more budget; writes room.continued. (tui_gateway/methods_groups.py:589; tui_gateway/contracts/groups_bot_relay.py:428)
- [x] TUI-069 `groups.create` `(profile?:str|null, room_id:str, name:str, members:RoomMemberInput[], authority_gateway_id?:str|null) -> {room:Room}` Create a hosted room idempotently; authority is this gateway's stable install identity. (tui_gateway/methods_groups.py:469; tui_gateway/contracts/groups_bot_relay.py:214)
- [x] TUI-070 `groups.demote` `(profile?:str|null, room_id:str, observed_gateway_id:str, observed_epoch:int) -> {room_id:str, authority_gateway_id:str, authority_epoch:int, idempotent:bool}` Fence this gateway's stale room authority against a proven newer epoch. (tui_gateway/methods_groups.py:25; tui_gateway/contracts/groups_bot_relay.py:549)
- [ ] TUI-071 `groups.disband` `(profile?:str|null, room_id:str, cancel_id?:str|null) -> {tombstone:RoomTombstone}` Permanently tombstone a hosted room id after stopping its work and revoking peer routes. (tui_gateway/methods_groups.py:534; tui_gateway/contracts/groups_bot_relay.py:403)
- [x] TUI-072 `groups.discard` `(profile?:str|null, room_id:str, member_id:str, task_id:str, execution_generation:int) -> {discarded?:bool=true, task:RoomTaskReceipt}` Discard one indeterminate room task after explicit user confirmation. (tui_gateway/methods_groups.py:632; tui_gateway/contracts/canonical.py:856)
- [x] TUI-073 `groups.list` `(profile?:str|null, include_disbanded?:bool|null, limit?:int|null, offset?:int|null) -> {rooms:Room[], next_offset?:int|null}` List rooms hosted by this gateway, most recently changed first. (tui_gateway/methods_groups.py:452; tui_gateway/contracts/groups_bot_relay.py:198)
- [x] TUI-074 `groups.list_all` `(profile?:str|null, include_disbanded?:bool|null, limit?:int|null, offset?:int|null) -> {rooms:ListedProfileRoom[], next_offset:int|null, unread_profiles?:str[]|null}` List rooms across this backend's profiles, each tagged with the profile that stores it. (tui_gateway/methods_groups.py:458; tui_gateway/contracts/canonical.py:872)
- [x] TUI-075 `groups.log` `(profile?:str|null, room_id:str, since_seq?:int|null, limit?:int|null, include_disbanded?:bool|null) -> {events:RoomEvent[], cursor:int, latest_seq:int, has_more:bool, authority:RoomAuthority}` A monotonic room-log delta after since_seq, bounded by count and page bytes. (tui_gateway/methods_groups.py:24; tui_gateway/contracts/groups_bot_relay.py:380)
- [x] TUI-076 `groups.members.update` `(profile?:str|null, room_id:str, event_id:str, expected_revision:int, members:RoomMemberInput[]) -> {room:Room}` Replace the local roster of an idle hosted room while preserving the room and its history. (tui_gateway/methods_groups.py:478; tui_gateway/contracts/groups_bot_relay.py:342)
- [x] TUI-077 `groups.peer.invite` `(profile?:str|null, room_id?:str|null, home_install_id?:str|null, authority_gateway_id?:str|null, authority_epoch?:int|null, member_id?:str|null, grant_id?:str|null, ttl_seconds?:num|null, status_ttl_seconds?:num|null) -> {grant:str, target_profile:str, catalog:RoomLinkCatalog, endpoint:RoomLinkEndpoint}` Mint one target-issued room/profile grant for a prospective room home. (tui_gateway/methods_groups.py:282; tui_gateway/contracts/groups_bot_relay.py:574)
- [ ] TUI-078 `groups.peer.reachable` `(profile?:str|null, connection_ids:str[], profiles?:map<str[]>|null) -> {open}` Operator only: which saved machines this home can seat a room member from, without waking one. (tui_gateway/methods_groups.py:645; tui_gateway/contracts/groups_bot_relay.py:643)
- [ ] TUI-079 `groups.peer.register` `(profile?:str|null, room_id:str, member_id:str, target_url?:str|null, connection_id?:str|null, target_profile:str, grant:str, catalog:object, cancellation_scope_id?:str|null, trace_id?:str|null) -> {registered?:bool=true, mode:str, transport_security:str, target_install_id:str, target_profile:str}` Register and probe one scoped peer route on the room home. (tui_gateway/methods_groups.py:329; tui_gateway/contracts/groups_bot_relay.py:610)
- [x] TUI-080 `groups.peer.revoke` `(profile?:str|null, grant:str) -> {revoked?:bool=true}` Revoke one target-issued grant using its exact profile scope. (tui_gateway/methods_groups.py:314; tui_gateway/contracts/groups_bot_relay.py:586)
- [ ] TUI-081 `groups.peer.seat` `(profile?:str|null, room_id:str, member_id:str, connection_id:str) -> {registered?:bool=true, mode:str, transport_security:str, target_install_id:str, target_profile:str}` Operator only: the home itself invites and registers a peer member over a machine it has saved. (tui_gateway/methods_groups.py:639; tui_gateway/contracts/groups_bot_relay.py:620)
- [x] TUI-082 `groups.promote` `(profile?:str|null, room_id:str, confirm?:bool|null, reason?:str|null) -> {room_id:str, authority_gateway_id:str, authority_epoch:int, previous_gateway_id:str, previous_epoch:int, claim_seq:int, latest_seq:int}` Continue a replicated room on this gateway at epoch + 1; requires confirm=true. (tui_gateway/methods_groups.py:696; tui_gateway/contracts/groups_bot_relay.py:533)
- [x] TUI-083 `groups.rename` `(profile?:str|null, room_id:str, event_id:str, name:str) -> {room:Room}` Rename one hosted room atomically with its replay event. (tui_gateway/methods_groups.py:24; tui_gateway/contracts/groups_bot_relay.py:332)
- [x] TUI-084 `groups.replica_state` `(profile?:str|null, room_id:str) -> {room_id:str, name:str, members:RoomMember[], authority:RoomAuthority, last_seq:int, latest_seq:int, event_bytes:int, created_at:num, updated_at:num}` The local replica's coverage and authority lineage for one room. (tui_gateway/methods_groups.py:24; tui_gateway/contracts/groups_bot_relay.py:514)
- [x] TUI-085 `groups.replicate` `(profile?:str|null, room_id:str, room_name:str, members:RoomMemberInput[], page:object) -> {room_id:str, stored_seq:int, ingested:int, authority:RoomAuthority, caught_up:bool}` Persist one authority-stamped replay page into the local replica store; idempotent. (tui_gateway/methods_groups.py:24; tui_gateway/contracts/groups_bot_relay.py:494)
- [x] TUI-086 `groups.retry` `(profile?:str|null, room_id:str, task_id:str, member_id?:str|null, execution_generation?:int|null) -> {retried?:bool=true, task:RoomTaskReceipt}` Retry one indeterminate room task after explicit user confirmation. (tui_gateway/methods_groups.py:608; tui_gateway/contracts/groups_bot_relay.py:473)
- [x] TUI-087 `groups.send` `(profile?:str|null, room_id:str, event_id?:str|null, payload:object) -> {event:RoomEvent, client_event_id?:str|null, accepted?:bool=true, driver_started?:bool=true}` Append one inert message.user event idempotently; the actor is server-owned. (tui_gateway/methods_groups.py:498; tui_gateway/contracts/groups_bot_relay.py:319)
- [x] TUI-088 `groups.state` `(profile?:str|null, room_id:str, include_disbanded?:bool|null) -> {room:Room, driver_status?:RoomDriverStatus|null, context?:RoomContext|null, workspace?:str|null, change_events?:bool|null}` One hosted room's replay cursor and fenced authority state, plus live driver status. (tui_gateway/methods_groups.py:486; tui_gateway/contracts/groups_bot_relay.py:300)
- [x] TUI-089 `groups.stop` `(profile?:str|null, room_id:str, cancel_id?:str|null) -> {cancelled:int}` Durably cancel queued or running work for one hosted room. (tui_gateway/methods_groups.py:581; tui_gateway/contracts/groups_bot_relay.py:415)
- [x] TUI-090 `groups.workspace.set` `(profile?:str|null, room_id:str, event_id:str, cwd:str) -> {workspace:str}` Forward a working directory change to the gateway that owns the group chat. (tui_gateway/methods_groups.py:626; tui_gateway/contracts/canonical_projections.py:67)

#### handoff

- [ ] TUI-091 `handoff.fail` `(session_id:str, profile?:str|null, error?:str|null) -> {failed:bool, state:str}` Fail a not-yet-claimed handoff (client poll timeout); CAS against the watcher. (tui_gateway/methods_session.py:1316; tui_gateway/contracts/billing_delegation_pets.py:478)
- [ ] TUI-092 `handoff.request` `(session_id:str, profile?:str|null, platform:str) -> {queued:bool, session_key:str, platform:str, home_name:str}` Queue a handoff to a messaging platform's home channel; the gateway watcher claims it. (tui_gateway/methods_session.py:1268; tui_gateway/contracts/billing_delegation_pets.py:451)
- [ ] TUI-093 `handoff.state` `(session_id:str, profile?:str|null) -> {state:str, platform:str, error:str}` Poll the handoff row for this session. (tui_gateway/methods_session.py:1307; tui_gateway/contracts/billing_delegation_pets.py:463)

#### i18n

- [ ] TUI-094 `i18n.catalog` `(profile?:str|null, lang:str, surface?:core|tui|desktop="core") -> {lang:str, surface:core|tui|desktop, messages:map<str>}` Pack + overlay messages for one language and surface; the renderer merges them over its bundled catalog. (tui_gateway/methods_i18n.py:47; tui_gateway/contracts/i18n.py:57)
- [ ] TUI-095 `i18n.languages` `(profile?:str|null) -> {languages:LanguageOption[]}` Every language some layer supplies (bundled ∪ user overlay ∪ plugin packs), en first. (tui_gateway/methods_i18n.py:36; tui_gateway/contracts/i18n.py:55)

#### image

- [ ] TUI-096 `image.attach` `(session_id:str, profile?:str|null, path:str) -> {name?:str|null, width?:int|null, height?:int|null, token_estimate?:int|null, attached:bool, path?:str|null, count?:int|null, remainder?:str|null, text?:str|null, bytes?:int|null, message?:str|null}` Queue a gateway-visible image file for the next turn. (tui_gateway/methods_prompt.py:1142; tui_gateway/contracts/prompt_voice.py:132)
- [ ] TUI-097 `image.attach_bytes` `(session_id:str, profile?:str|null, content_base64?:str|null, data?:str|null, filename?:str|null, ext?:str|null) -> {name?:str|null, width?:int|null, height?:int|null, token_estimate?:int|null, attached:bool, path?:str|null, count?:int|null, remainder?:str|null, text?:str|null, bytes?:int|null, message?:str|null}` Queue an image uploaded as base64 (remote client); reply mirrors image.attach. (tui_gateway/methods_prompt.py:1170; tui_gateway/contracts/prompt_voice.py:146)
- [ ] TUI-098 `image.detach` `(session_id:str, profile?:str|null, path:str) -> {detached:bool, count:int}` Drop a queued image or audio/video clip before the turn is sent. (tui_gateway/methods_prompt.py:1356; tui_gateway/contracts/prompt_voice.py:258)
- [ ] TUI-099 `image.generate` `(prompt?:str|null, aspect_ratio?:str|null, probe?:any|null, max_bytes?:int|null) -> {available:bool, success?:bool|null, image?:str|null, image_data?:str|null, error?:str|null}` Generate an image through the tool's provider dispatcher and hand the renderer a data URL. (tui_gateway/methods_images.py:57; tui_gateway/contracts/config_free_tier_control.py:786)
- [ ] TUI-100 `image.render` `(path:str, cols:int, rows:int, graphics?:bool, terminal?:kitty|unicode="unicode") -> {mode:kitty|unicode|off, cols?:int|null, rows?:int|null, color?:str|null, transmit?:str|null, placeholder?:str[]|null, cells?:int[][][]|null}` Lay out a local image for an inline terminal preview (kitty placeholders or half-blocks). (tui_gateway/methods_images.py:99; tui_gateway/contracts/config_free_tier_control.py:817)

#### input

- [ ] TUI-101 `input.detect_drop` `(session_id:str, profile?:str|null, text?:str|null) -> {name?:str|null, width?:int|null, height?:int|null, token_estimate?:int|null, matched:bool, is_image?:bool|null, path?:str|null, count?:int|null, text?:str|null}` Recognise a terminal file drop pasted into the composer and turn it into an attachment. (tui_gateway/methods_prompt.py:1377; tui_gateway/contracts/prompt_voice.py:277)

#### insights

- [ ] TUI-102 `insights.get` `(days?:int|null, profile?:str|null) -> {days:int, sessions:int, messages:int}` Session/message counts over the last `days` for the (optionally scoped) profile store. (tui_gateway/methods_tools.py:1142; tui_gateway/contracts/tools_commands.py:365)

#### learning

- [ ] TUI-103 `learning.delete` `(id?:str|null) -> {ok:bool, message?:str|null}` Archive a skill (restorable via curator) or remove a memory chunk. (tui_gateway/methods_tools.py:1401; tui_gateway/contracts/tools_mcp_plugins.py:360)
- [ ] TUI-104 `learning.detail` `(id?:str|null) -> {ok:bool, message?:str|null, kind?:str|null, id?:str|null, label?:str|null, content?:str|null}` Node content (SKILL.md or memory chunk) for an edit prefill. (tui_gateway/methods_tools.py:1401; tui_gateway/contracts/tools_mcp_plugins.py:357)
- [ ] TUI-105 `learning.edit` `(id?:str|null, content?:str|null) -> {ok:bool, message?:str|null}` Rewrite a node's content (SKILL.md or memory chunk). (tui_gateway/methods_tools.py:1401; tui_gateway/contracts/tools_mcp_plugins.py:363)
- [ ] TUI-106 `learning.frames` `(cols?:int|null, rows?:int|null, frames?:int|null) -> {frames:LearningFrame[], legend:LearningLegendItem[], categories:LearningLegendItem[], buckets:LearningBucketRow[], summary:str[], axis:LearningAxis, count:int, cols:int, rows:int}` Pre-render the /journey timeline (frames + legend/summary) so the TUI walks it locally. (tui_gateway/methods_tools.py:1376; tui_gateway/contracts/tools_mcp_plugins.py:331)

#### llm

- [ ] TUI-107 `llm.oneshot` `(profile?:str|null, template?:str|null, instructions?:str|null, input?:str|null, variables?:object|null, task?:str|null, temperature?:num|null, max_tokens?:int|null, session_id?:str|null) -> {text:str}` Stateless one-shot LLM completion (titles, ideas) on the session's or the task backend. (tui_gateway/methods_session.py:1234; tui_gateway/contracts/sessions.py:829)

#### machine

- [ ] TUI-108 `machine.facts` `() -> {machine:MachineInfo, machine_kind:str, has_nvidia_gpu:bool, nvidia_platform?:rtx_spark|dgx_spark|discrete|null, locale?:str|null}` Facts about the machine running this backend and its OS account, for the desktop first run. (tui_gateway/methods_machine.py:15; tui_gateway/contracts/machine.py:41)

#### mcp

- [ ] TUI-109 `mcp.catalog` `(profile?:str|null) -> {servers:McpCatalogEntry[]}` Deprecated: always `{servers: []}` (the bundled MCP catalog is gone); removed next release. (tui_gateway/methods_tools.py:1479; tui_gateway/contracts/tools_mcp_plugins.py:384)
- [ ] TUI-110 `mcp.servers.add` `(profile?:str|null, name:str, preset?:str|null, config?:object|null, bearer_token?:str|null) -> {ok:bool, name:str, server:McpServerSummary}` Add a server to the profile's config from a CLI preset and/or an explicit config. (tui_gateway/methods_tools.py:1518; tui_gateway/contracts/tools_mcp_plugins.py:476)
- [ ] TUI-111 `mcp.servers.list` `(profile?:str|null) -> {servers:McpServerSummary[]}` Configured MCP servers for the (scoped) profile, secrets redacted to env-key names. (tui_gateway/methods_tools.py:1486; tui_gateway/contracts/tools_mcp_plugins.py:415)
- [ ] TUI-112 `mcp.servers.oauth.callback` `(profile?:str|null, name:str, session_id:str, code?:str|null, state?:str|null, error?:str|null, iss?:str|null) -> {ok:bool, session_id?:str|null, error_message?:str|null}` Relay a client-captured redirect into a client_redirect_uri flow. (tui_gateway/methods_tools.py:1632; tui_gateway/contracts/tools_mcp_plugins.py:606)
- [ ] TUI-113 `mcp.servers.oauth.cancel` `(profile?:str|null, name:str, session_id:str) -> {ok:bool, status?:str|null, error_message?:str|null}` Cancel a flow owned by the resolved profile, waking its callback worker. (tui_gateway/methods_tools.py:1624; tui_gateway/contracts/tools_mcp_plugins.py:588)
- [ ] TUI-114 `mcp.servers.oauth.poll` `(profile?:str|null, name:str, session_id:str) -> {ok:bool, status:pending|approved|error, session_id?:str|null, error_message?:str|null, auth_url?:str|null, tools?:McpProbeTool[]|null}` Poll a flow; approved persists tokens for the profile and returns the probed tools. (tui_gateway/methods_tools.py:1617; tui_gateway/contracts/tools_mcp_plugins.py:578)
- [ ] TUI-115 `mcp.servers.oauth.start` `(profile?:str|null, name:str, client_redirect_uri?:str|null) -> {ok:bool, session_id:str, auth_url:str, flow:str}` Begin a PKCE OAuth flow; the client opens auth_url and polls mcp.servers.oauth.poll. (tui_gateway/methods_tools.py:1607; tui_gateway/contracts/tools_mcp_plugins.py:553)
- [ ] TUI-116 `mcp.servers.remove` `(profile?:str|null, name:str) -> {ok:bool, removed:bool}` Drop a server from the profile's config.yaml. (tui_gateway/methods_tools.py:1596; tui_gateway/contracts/tools_mcp_plugins.py:535)
- [ ] TUI-117 `mcp.servers.set_api_key` `(profile?:str|null, name:str, value:str, env_var?:str|null) -> {ok:bool, name:str, env_var:str, server:McpServerSummary}` Store a credential in the profile's .env and reference it from the server config (header or env). (tui_gateway/methods_tools.py:1553; tui_gateway/contracts/tools_mcp_plugins.py:492)
- [ ] TUI-118 `mcp.servers.status` `(profile?:str|null) -> {servers:McpServerRuntimeRow[], checked_at:int}` Cached runtime state per configured server; never connects, probes, or starts auth. (tui_gateway/methods_tools.py:1498; tui_gateway/contracts/tools_mcp_plugins.py:453)
- [ ] TUI-119 `mcp.servers.test` `(profile?:str|null, name:str, refresh?:bool) -> {ok:bool, tools:McpProbeTool[], error?:str|null, prompts?:int|null, resources?:int|null, oauth_needed:bool, oauth_tokens_present?:bool|null}` Return live server tools when connected (unless refresh=true), else probe; OAuth without token is not ok. (tui_gateway/methods_tools.py:1585; tui_gateway/contracts/tools_mcp_plugins.py:526)

#### media

- [ ] TUI-120 `media.attach` `(session_id:str, profile?:str|null, path:str) -> {attached:bool, kind?:audio|video|null, path?:str|null, mime?:str|null, name?:str|null, count?:int|null, bytes?:int|null, remainder?:str|null, text?:str|null, message?:str|null}` Queue a gateway-visible audio file or video for the next turn; 4016 when it is neither. (tui_gateway/methods_prompt.py:1201; tui_gateway/contracts/prompt_voice.py:170)
- [ ] TUI-121 `media.attach_bytes` `(session_id:str, profile?:str|null, content_base64?:str|null, data?:str|null, filename?:str|null, ext?:str|null) -> {attached:bool, kind?:audio|video|null, path?:str|null, mime?:str|null, name?:str|null, count?:int|null, bytes?:int|null, remainder?:str|null, text?:str|null, message?:str|null}` Queue an audio file or video uploaded as base64 (remote client); reply mirrors media.attach. (tui_gateway/methods_prompt.py:1234; tui_gateway/contracts/prompt_voice.py:184)

#### message

- [ ] TUI-122 `message.react` `(session_id:str, profile?:str|null, row_id?:int|null, newest_role?:str|null, emoji?:str|null, author?:user|agent|null) -> {row_id:int, reactions:MessageReaction[]}` Set/clear one author's emoji reaction on a message; returns the row's full reaction list. (tui_gateway/methods_session.py:1201; tui_gateway/contracts/billing_delegation_pets.py:505)

#### model

- [ ] TUI-123 `model.disconnect` `(slug:str, session_id?:str|null) -> {slug:str, name:str, disconnected:bool}` Remove every credential (env keys and OAuth state) for a provider. (tui_gateway/methods_complete.py:413; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:114)
- [ ] TUI-124 `model.options` `(profile?:str|null, picker_usage?:bool, session_id?:str|null, explicit_only?:bool, include_unconfigured?:bool, refresh?:bool) -> {providers:ModelOptionProvider[], model?:str, provider?:str, serving_fallback?:PickerFallbackRoute|null}` Provider/model inventory with the session's selection and, during provider fallback, the serving route. (tui_gateway/methods_complete.py:335; tui_gateway/contracts/config_free_tier_control.py:761)
- [ ] TUI-125 `model.save_key` `(slug:str, api_key:str, session_id?:str|null) -> {provider:ModelOptionProvider}` Save an API key for a provider and return its refreshed inventory row. (tui_gateway/methods_complete.py:364; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:99)

#### onboarding

- [ ] TUI-126 `onboarding.set_run` `(profile?:str|null, run:bool, mark_profile_offered?:bool, sessionless?:bool, step?:preferences|model|null, restart?:bool) -> {run:bool, eligible:bool, session_id?:str|null, run_id?:str|null, step?:preferences|model="preferences", started?:bool}` Write onboarding.run in the root profile's config.yaml; answers the new state. (tui_gateway/methods_onboarding.py:18; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:421)
- [ ] TUI-127 `onboarding.skip` `(session_id:str, profile?:str|null) -> {skipped:bool}` Skip setup: end the session's onboarding run and close the card that waits. (tui_gateway/methods_onboarding.py:295; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:470)
- [ ] TUI-128 `onboarding.start` `(rerun?:bool, fresh_launch?:bool, assume_fresh?:bool, facts_source?:local|remote="local", locale?:str|null) -> {session_id:str, stored_session_id:str, resumed:bool, run_id:str}` Open the onboarding chat in the default profile: create it, write its run record and play the opening. (tui_gateway/methods_onboarding.py:213; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:458)
- [ ] TUI-129 `onboarding.state` `(profile?:str|null, assume_fresh?:bool, sessionless?:bool) -> {run:bool, eligible:bool, session_id?:str|null, run_id?:str|null, step?:preferences|model="preferences", started?:bool}` Whether desktop first-run onboarding is due, and the chat in progress; reads the root profile's config. (tui_gateway/methods_onboarding.py:11; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:406)

#### paste

- [ ] TUI-130 `paste.collapse` `(text?:str|null) -> {placeholder:str, path:str, lines:int}` Spill a large paste to a file and hand back the inline placeholder. (tui_gateway/methods_complete.py:49; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:85)

#### pdf

- [ ] TUI-131 `pdf.attach` `(session_id:str, profile?:str|null, path?:str|null, content_base64?:str|null, data?:str|null, filename?:str|null, first_page?:int|null, last_page?:int|null) -> {attached:bool, filename:str, pages_attached:int, pages:PdfPage[], count:int, text:str}` Render a PDF's pages to PNG and queue them as images for the next turn. (tui_gateway/methods_prompt.py:1274; tui_gateway/contracts/prompt_voice.py:214)

#### pet

- [ ] TUI-132 `pet.cancel` `(profile?:str|null, token?:str|null) -> {ok:bool}` Stop an in-flight pet generate/hatch by token (idempotent). (tui_gateway/methods_session.py:1567; tui_gateway/contracts/billing_delegation_pets.py:520)
- [ ] TUI-133 `pet.cells` `(profile?:str|null, state?:str|null, cols?:int|null, graphics?:bool, terminal?:kitty|unicode="unicode") -> {enabled:bool, slug?:str|null, displayName?:str|null, state?:str|null, cols?:int|null, frameMs?:num|null, frames?:int[][][][]|str[]|null, scale?:num|null, graphics?:str|null, imageId?:int|null, color?:str|null, rows?:int|null, placeholder?:str[]|null}` Half-block cell frames (or a kitty placement) for one pet state. (tui_gateway/methods_session.py:1427; tui_gateway/contracts/projects_pets.py:425)
- [ ] TUI-134 `pet.disable` `(profile?:str|null) -> {ok?:bool=true}` Turn the pet display off from the desktop picker. (tui_gateway/methods_session.py:1551; tui_gateway/contracts/projects_pets.py:504)
- [ ] TUI-135 `pet.export` `(profile?:str|null, slug:str) -> {ok:bool, filename:str, zipBase64:str}` Export an installed pet as a re-importable .zip. (tui_gateway/methods_session.py:1520; tui_gateway/contracts/projects_pets.py:485)
- [ ] TUI-136 `pet.gallery` `(profile?:str|null, localOnly?:bool) -> {enabled:bool, active?:str, pets?:PetGalleryEntry[]}` Petdex gallery + local install state (installed-only offline); localOnly skips the remote manifest. (tui_gateway/methods_session.py:1452; tui_gateway/contracts/projects_pets.py:451)
- [ ] TUI-137 `pet.generate` `(profile?:str|null, prompt?:str|null, referenceImage?:str|null, count?:int|null, style?:str|null, provider?:str|null) -> {ok:bool, token:str, drafts:PetDraft[]}` Candidate base looks for a new pet (draft step); drafts also stream via pet.generate.progress. (tui_gateway/methods_session.py:1598; tui_gateway/contracts/billing_delegation_pets.py:562)
- [ ] TUI-138 `pet.generate.status` `(profile?:str|null) -> {available:bool, providers:PetGenProvider[]}` Whether pet generation is possible (a reference-capable image backend) and which providers. (tui_gateway/methods_session.py:1575; tui_gateway/contracts/billing_delegation_pets.py:537)
- [ ] TUI-139 `pet.hatch` `(profile?:str|null, token:str, name:str, cancelToken?:str|null, index?:int|null, description?:str|null, prompt?:str|null, style?:str|null, provider?:str|null) -> {ok:bool, slug:str, displayName:str, warnings?:any[], pet:PetSpritePayload}` Turn a base draft into a full spritesheet pet; progress streams via pet.hatch.progress. (tui_gateway/methods_session.py:1655; tui_gateway/contracts/billing_delegation_pets.py:606)
- [ ] TUI-140 `pet.info` `(profile?:str|null, knownRevision?:str|null) -> {enabled:bool, slug?:str|null, displayName?:str|null, mime?:str|null, spritesheetBase64?:str|null, spritesheetRevision?:str|null, spritesheetUnchanged?:bool|null, frameW?:int|null, frameH?:int|null, framesPerState?:int|null, framesByState?:map<int>|null, framesByRow?:map<int>|null, loopMs?:int|null, scale?:num|null, stateRows?:str[]|null, …open}` Active pet for sprite renderers: spritesheet (base64) + frame geometry + state-row taxonomy. (tui_gateway/methods_session.py:1382; tui_gateway/contracts/projects_pets.py:380)
- [ ] TUI-141 `pet.info.meta` `(profile?:str|null) -> {enabled:bool, slug?:str|null, displayName?:str|null, scale?:num|null, spritesheetRevision?:str|null}` Cheap active-pet metadata used to avoid full payload refreshes. (tui_gateway/methods_session.py:1399; tui_gateway/contracts/projects_pets.py:392)
- [ ] TUI-142 `pet.remove` `(profile?:str|null, slug:str) -> {ok:bool, slug:str, displayName?:str|null}` Uninstall a pet (delete its directory); if it was active, turn the display off. (tui_gateway/methods_session.py:1497; tui_gateway/contracts/projects_pets.py:467)
- [ ] TUI-143 `pet.rename` `(profile?:str|null, slug:str, name:str) -> {ok:bool, slug:str, displayName?:str|null}` Rename a pet's display name + realign its slug/dir; follows the active slug in config. (tui_gateway/methods_session.py:1528; tui_gateway/contracts/projects_pets.py:475)
- [ ] TUI-144 `pet.scale` `(profile?:str|null, scale?:None) -> {ok:bool, scale:num}` Persist display.pet.scale (clamped to engine bounds) from the desktop slider. (tui_gateway/methods_session.py:1559; tui_gateway/contracts/projects_pets.py:517)
- [ ] TUI-145 `pet.select` `(profile?:str|null, slug:str) -> {ok:bool, slug:str, displayName?:str|null}` Adopt a pet: install (if needed) + activate; writes display.pet.* to config. (tui_gateway/methods_session.py:1483; tui_gateway/contracts/projects_pets.py:465)
- [ ] TUI-146 `pet.thumb` `(profile?:str|null, slug:str, url?:str|null) -> {ok:bool, slug:str, dataUri?:str|null}` Idle-frame PNG data URI for the picker (desktop CSP breaks CDN <img>). (tui_gateway/methods_session.py:1542; tui_gateway/contracts/projects_pets.py:501)

#### ping

- [ ] TUI-147 `ping` `() -> {pong:bool}` Cheapest liveness probe; answered on the WS reader thread even while every agent is mid-turn. (tui_gateway/methods_voice.py:458; tui_gateway/contracts/liveness.py:22)

#### plugins

- [ ] TUI-148 `plugins.catalog.lookup` `(profile?:str|null, name:str) -> {status:found|invalid_name|unknown|unavailable, entry?:PluginCatalogLookupEntry|null}` One curated plugin-catalog entry by name, from the backend's live catalog (cached, with the in-tree fallback and kill list);… (tui_gateway/methods_plugin_catalog.py:21; tui_gateway/contracts/tools_mcp_plugins.py:1022)
- [ ] TUI-149 `plugins.list` `() -> {plugins:LegacyPluginRow[], toolsets?:PluginToolsetRow[]|null, portable_mcp_servers?:str[]|null}` Loaded plugin manager entries (legacy flat view); the Plugins Hub uses plugins.manage list. (tui_gateway/methods_tools.py:270; tui_gateway/contracts/tools_mcp_plugins.py:644)
- [ ] TUI-150 `plugins.manage` `(profile?:str|null, action?:list|toggle|install|inspect|install_desktop|remove_desktop|update|remove|settings|onboarding|presence|update_all|auto_update|check="list", key?:str|null, name?:str|null, enable?:bool|null, identifier?:str|null, repo?:str|null, catalog_name?:str|null, force?:bool|null, ref?:str|null, inspected_sha?:str|null, capability_consent?:PluginCapabilityConsent|null, accept_capabilities?:bool|null, values?:object|null, names?:str[]|null) -> {plugins?:AgentPluginRow[]|null, user_count?:int|null, bundled_count?:int|null, ok?:bool|null, unchanged?:bool|null, restart_required?:bool|null, gateway_reloaded?:bool|null, platforms_restarted?:str[]|null, activation?:PluginActivation|null, cleared_memory_provider?:bool|null, name?:str|null, plugin?:AgentPluginRow|null, plugin_name?:str|null, warnings?:str[]|null, missing_env?:str[]|null, python_dependencies?:str[]|null, capabilities?:PluginCapabilityDisclosure|null, known_issues?:str[]|null, after_install_path?:str|null, enabled?:bool|null, sha?:str|null, consent_required?:bool|null, delta?:map<str[]>|null, delta_lines?:str[]|null, scan_blocked?:bool|null, scan_verdict?:str|null, scan_findings?:PluginScanFinding[]|null, error?:str|null, written?:str[]|null, onboarding?:OnboardingCatalogPlugin[]|null, presence?:CatalogPluginPresence[]|null, agent?:bool|null, desktop?:bool|null, agent_name?:str|null, desktop_name?:str|null, insecure?:bool|null, path?:str|null, paired_with_agent?:bool|null, unpaired_from?:str|null, results?:PluginUpdateAllRow[]|null, skipped?:PluginUpdateAllSkip[]|null, current?:int|null, check_results?:PluginCheckRow[]|null, auto_apply?:bool|null, check_hours?:num|null}` Plugins Hub backend: list installed plugins, toggle, git-install, re-pin a catalog install, or remove a user install. (tui_gateway/methods_tools.py:1943; tui_gateway/contracts/tools_mcp_plugins.py:988)

#### preview

- [ ] TUI-151 `preview.restart` `(session_id:str, profile?:str|null, url:str, cwd?:str|null, context?:str|null) -> {task_id:str}` Spawn a hidden agent that brings the desktop preview's dev server back up. (tui_gateway/methods_prompt.py:1458; tui_gateway/contracts/prompt_voice.py:321)

#### process

- [ ] TUI-152 `process.kill` `(session_id:str, process_id:str, profile?:str|null) -> {status:killed|already_exited|not_found|error, session_id?:str|null, command?:str|null, exit_code?:int|null, completion_reason?:str|null, termination_source?:str|null, output?:str|null, error?:str|null, …open}` Kill one background process the caller's session owns and return its output snapshot. (tui_gateway/methods_tools.py:287; tui_gateway/contracts/tools_commands.py:153)
- [ ] TUI-153 `process.list` `(session_id:str, profile?:str|null) -> {processes?:ProcessEntry[]}` Background processes owned by the caller's session (desktop status stack poll). (tui_gateway/methods_tools.py:283; tui_gateway/contracts/tools_commands.py:123)
- [ ] TUI-154 `process.stop` `(session_id?:str|null, profile?:str|null) -> {killed:int, delegations?:int}` `/stop`: on the shared owner, kill the background processes `session_id` owns (required); a standalone sidecar kills every… (tui_gateway/methods_tools.py:267; tui_gateway/contracts/tools_commands.py:66)

#### profiles

- [ ] TUI-155 `profiles.configure` `(profile?:str|null, name?:str|null, ui_meta?:object|null, ui_meta_expected_revisions?:map<int>|null, soul?:str|null, description?:str|null, model?:str|null, provider?:str|null, confirm_expensive_model?:bool|str|null, disabled_skills?:str[]|null, enabled_toolsets?:str[]|null, offered_toolsets?:str[]|null, enabled_mcp_servers?:str[]|null) -> {ok:bool, applied:ProfilesConfigureApplied, confirm_required?:bool|null, confirm_message?:str|null}` Editor Save: apply any subset of a profile's sections and report each one. (tui_gateway/methods_profiles.py:430; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:338)
- [ ] TUI-156 `profiles.create` `(profile?:str|null, name:str, description?:str|null, clone_from?:str|null, clone_all?:bool|str|null, clone_channels?:bool|str|null, no_skills?:bool|str|null, no_alias?:bool|str|null, soul?:str|null, model?:str|null, provider?:str|null, share_auth?:bool|str|null, mirror_credentials?:bool|str|null, clone_config?:bool|str|null, sync_imports?:bool|str|null, report?:bool|str|null) -> {ok?:bool=true, name:str, path:str, soul_written?:bool, model_set?:bool, mirrored:ProfileMirrored, warnings?:str[], receipt?:ProfileCreateReceipt|null}` Create a profile (ws twin of POST /api/profiles), mirroring launch credentials by default. (tui_gateway/methods_profiles.py:335; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:245)
- [ ] TUI-157 `profiles.describe` `(profile?:str|null, name?:str|null) -> {name:str, description?:str, soul?:str, model:ProfileModelPin, skills?:CapabilityEntry[], toolsets?:ToolsetEntry[], toolsets_pinned?:bool, takes_offered_toolsets?:bool, mcp_servers?:McpServerEntry[]}` Everything the profile editor shows: soul, model pin, skills, toolsets, MCP servers. (tui_gateway/methods_profiles.py:389; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:288)
- [ ] TUI-158 `profiles.get_asset` `(profile?:str|null, name?:str|null, asset?:str|null) -> {found:bool, mime?:str|null, size?:int|null, data?:str|null}` A profile asset as a data URL. (tui_gateway/methods_profiles.py:496; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:376)
- [ ] TUI-159 `profiles.list` `(profile?:str|null, include_sessions?:bool|str|null) -> {profiles?:ProfileRow[], bot_mode_protocol?:bool=true, install_id?:str}` Roster of profiles with previews so a client paints without N follow-up calls. (tui_gateway/methods_profiles.py:304; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:195)
- [ ] TUI-160 `profiles.set_asset` `(profile?:str|null, name?:str|null, asset?:str|null, data?:str|null, clear?:bool|str|null) -> {ok?:bool=true, asset:str, size?:int, removed?:int|null}` Store or clear a profile asset (avatar) atomically. (tui_gateway/methods_profiles.py:458; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:358)

#### project

- [ ] TUI-161 `project.facts` `(profile?:str|null, cwd?:str|null) -> {facts?:ProjectFacts|null}` Structured project facts for a cwd so UIs don't re-sniff the workspace. (tui_gateway/methods_session.py:474; tui_gateway/contracts/billing_delegation_pets.py:633)

#### projects

- [ ] TUI-162 `projects.add_folder` `(profile?:str|null, id:str, path:str, label?:str|null, is_primary?:bool) -> {project:ProjectInfo}` Attach a folder to a project (optionally as its primary path). (tui_gateway/methods_projects.py:98; tui_gateway/contracts/projects_pets.py:115)
- [ ] TUI-163 `projects.archive` `(profile?:str|null, id:str, restore?:bool) -> {projects:ProjectInfo[], active_id?:str|null}` Archive (or with `restore` un-archive) a project; answers the full listing. (tui_gateway/methods_projects.py:135; tui_gateway/contracts/projects_pets.py:133)
- [ ] TUI-164 `projects.create` `(profile?:str|null, name:str, folders?:str[]|null, slug?:str|null, primary_path?:str|null, description?:str|null, icon?:str|null, color?:str|null, board_slug?:str|null, use?:bool, agents?:str[]|null) -> {project?:ProjectInfo|null}` Create a project from a name + folders; duplicate primary paths are refused (5063). (tui_gateway/methods_projects.py:114; tui_gateway/contracts/projects_pets.py:91)
- [ ] TUI-165 `projects.delete` `(profile?:str|null, id:str) -> {projects:ProjectInfo[], active_id?:str|null}` Delete a project and its folders; answers the full listing. (tui_gateway/methods_projects.py:142; tui_gateway/contracts/projects_pets.py:135)
- [ ] TUI-166 `projects.discover_repos` `(profile?:str|null, scan?:bool) -> {repos:DiscoveredRepo[], discovery_policy?:RepoDiscoveryPolicy|null}` Repos for the desktop overview: scanned-from-disk (cached) ∪ session-derived. (tui_gateway/methods_config.py:86; tui_gateway/contracts/projects_pets.py:221)
- [ ] TUI-167 `projects.for_cwd` `(profile?:str|null, cwd?:str|null) -> {project?:ProjectInfo|null, cwd:str, branch?:str}` Which project (if any) owns a directory, plus the resolved cwd and its git branch. (tui_gateway/methods_projects.py:154; tui_gateway/contracts/projects_pets.py:175)
- [ ] TUI-168 `projects.get` `(profile?:str|null, id:str) -> {project:ProjectInfo}` One stored project with its folders. (tui_gateway/methods_projects.py:109; tui_gateway/contracts/projects_pets.py:72)
- [ ] TUI-169 `projects.list` `(profile?:str|null) -> {projects:ProjectInfo[], active_id?:str|null}` Every project of the profile (archived included) plus which one is active. (tui_gateway/methods_projects.py:104; tui_gateway/contracts/projects_pets.py:70)
- [ ] TUI-170 `projects.project_sessions` `(profile?:str|null, project_id:str, session_limit?:int|null, limit?:int|null, cursor?:str|null, pinned_ids?:str[]|null) -> {project?:ProjectTreeNode|null}` Fully hydrated lanes for one project, from the same grouping as projects.tree. (tui_gateway/methods_config.py:167; tui_gateway/contracts/projects_pets.py:346)
- [ ] TUI-171 `projects.record_repos` `(profile?:str|null, repos?:RecordRepoItem|str[]|null, discovery_policy?:RepoDiscoveryPolicyParams|null) -> {repos:DiscoveredRepo[], discovery_policy?:RepoDiscoveryPolicy|null, accepted:bool}` Persist repo roots found by the client's (desktop-side) scan; return the merged list. (tui_gateway/methods_config.py:104; tui_gateway/contracts/projects_pets.py:241)
- [ ] TUI-172 `projects.remove_folder` `(profile?:str|null, id:str, path:str) -> {project:ProjectInfo}` Detach a folder from a project. (tui_gateway/methods_projects.py:100; tui_gateway/contracts/projects_pets.py:123)
- [ ] TUI-173 `projects.set_active` `(profile?:str|null, id?:str|null) -> {active_id?:str|null}` Switch (or clear) the active project for the profile. (tui_gateway/methods_projects.py:148; tui_gateway/contracts/projects_pets.py:159)
- [ ] TUI-174 `projects.set_agents` `(profile?:str|null, id:str, agents:str[]) -> {project:ProjectInfo}` Share a project with exactly these agents, or unshare it from the omitted ones. (tui_gateway/methods_projects.py:128; tui_gateway/contracts/projects_pets.py:145)
- [ ] TUI-175 `projects.set_primary` `(profile?:str|null, id:str, path:str) -> {project:ProjectInfo}` Make one attached folder the project's primary path. (tui_gateway/methods_projects.py:101; tui_gateway/contracts/projects_pets.py:125)
- [ ] TUI-176 `projects.tree` `(profile?:str|null, preview_limit?:int|null, session_limit?:int|null, per_project_limit?:int|null, pinned_ids?:str[]|null) -> {projects:ProjectTreeNode[], active_id?:str|null, scoped_session_ids?:str[]}` Project → repo → lane overview with counts and a few preview sessions per project. (tui_gateway/methods_config.py:147; tui_gateway/contracts/projects_pets.py:326)
- [ ] TUI-177 `projects.update` `(profile?:str|null, id:str, name?:str|null, description?:str|null, icon?:str|null, color?:str|null, board_slug?:str|null) -> {project:ProjectInfo}` Patch a project's display fields; answers the refreshed project. (tui_gateway/methods_projects.py:95; tui_gateway/contracts/projects_pets.py:105)

#### prompt

- [ ] TUI-178 `prompt.background` `(session_id:str, profile?:str|null, text:str, attachments?:SideAttachment[]|null) -> {task_id:str}` Run a task on a fresh agent in the background; the answer arrives as background.complete. (tui_gateway/methods_prompt.py:1403; tui_gateway/contracts/prompt_voice.py:309)
- [ ] TUI-179 `prompt.btw` `(session_id:str, profile?:str|null, text:str, attachments?:SideAttachment[]|null) -> {task_id:str}` Side question over a snapshot of the live conversation; the answer arrives as btw.complete. (tui_gateway/methods_prompt.py:1432; tui_gateway/contracts/prompt_voice.py:311)
- [ ] TUI-180 `prompt.submit` `(session_id:str, profile?:str|null, text?:None, goal_resume?:str|null, display_kind?:str|null, interrupted?:bool|null, queued?:bool|null, surface?:str|null, voice_context?:str|null, hud_origin?:bool|null, voice_turn?:bool|null, voice_aside?:VoiceAside|null, title_preview?:str|null, reply_to?:object|null, truncate_before_user_ordinal?:int|null, truncate_before_row_id?:int|null, truncate_before_message_id?:str|null, confirm_truncate?:bool|null, confirm_empty_truncate?:bool|null, confirm_deep_truncate?:bool|null, rebind_survivor_row_ids?:int[]|null) -> {status?:streaming|queued|steered|redirected|cancelled|null, voice_stopped?:bool|null, user_row_id?:int|null, survivor_user_row_ids?:int|null[]|null, survivor_row_id_map?:map<int|null>|null, turn_isolation?:bool|null, admission_id?:str|null, forwarded?:bool|null}` Send a user turn to a live session; busy sessions queue / steer / redirect instead of refusing. (tui_gateway/methods_prompt.py:949; tui_gateway/contracts/prompt_voice.py:92)

#### provider

- [ ] TUI-181 `provider.auth.refresh` `(provider:str, profile?:str|null) -> {health:ProviderAuthChangedPayload}` Re-read, verify, and hot-swap OAuth credentials for a provider, broadcasting the updated health. (tui_gateway/methods_provider_auth.py:164; tui_gateway/contracts/provider_auth.py:43)
- [ ] TUI-182 `provider.auth.status` `(profile?:str|null) -> {providers:ProviderAuthChangedPayload[]}` Current OAuth auth-health snapshots for watched providers in the active profile. (tui_gateway/methods_provider_auth.py:150; tui_gateway/contracts/provider_auth.py:41)

#### reload

- [ ] TUI-183 `reload.env` `(session_id?:str|null, profile?:str|null) -> {updated:int}` Re-read ~/.hermes/.env (CLI /reload parity); built agents keep their pool until /new. (tui_gateway/methods_tools.py:269; tui_gateway/contracts/tools_mcp_plugins.py:112)
- [ ] TUI-184 `reload.mcp` `(session_id?:str|null, confirm?:bool, always?:bool, answer?:str|null, rev?:str|null) -> {status:confirm_required|cancelled|reloaded, message?:str|null, opted_out?:bool|null, loaded_rev?:str|null, coalesced?:bool|null, turn_isolation?:bool|null, host_ack?:any|null, session?:applied|unchanged|busy|null, unavailable?:str[]|null, session_servers?:str[]|null}` Tear down and rediscover MCP servers for every live session (prompt cache is invalidated). (tui_gateway/methods_tools.py:343; tui_gateway/contracts/tools_mcp_plugins.py:161)

#### request

- [ ] TUI-185 `request.answer` `(id:str, result:object, profile?:str|null) -> {status:ok|expired}` Answer an open server→client request from a client that never received the frame. (tui_gateway/methods_prompt.py:1527; tui_gateway/contracts/prompt_voice.py:362)

#### rollback

- [ ] TUI-186 `rollback.diff` `(session_id:str, hash:str, profile?:str|null) -> {stat?:str, diff?:str, rendered?:str|null}` Diff between a checkpoint and the working tree, with an ANSI rendering sized to the TUI. (tui_gateway/methods_tools.py:1212; tui_gateway/contracts/tools_commands.py:462)
- [ ] TUI-187 `rollback.list` `(session_id:str, profile?:str|null, undo_since?:num|null, undo_message_id?:int|null) -> {enabled:bool, checkpoints?:RollbackCheckpoint[], undo_hint?:UndoRollbackHint|null}` Checkpoints for the session's cwd; `enabled: false` when checkpointing is off. (tui_gateway/methods_tools.py:1159; tui_gateway/contracts/tools_commands.py:414)
- [ ] TUI-188 `rollback.restore` `(session_id:str, hash:str, file_path?:str|null, profile?:str|null, all?:bool|null) -> {success:bool, restored_to?:str|null, reason?:str|null, directory?:str|null, file?:str|null, restored_files?:str[]|null, skipped_user_edits?:str[]|null, skipped_oversize?:str[]|null, failed_deletes?:str[]|null, history_removed?:int|null, error?:str|null, debug?:any|null, …open}` Restore the working tree (or one file) to a checkpoint by hash or 1-based index. (tui_gateway/methods_tools.py:1171; tui_gateway/contracts/tools_commands.py:446)

#### session

- [ ] TUI-189 `session.activate` `(session_id:str, profile?:str|null, cols?:int|null, omit_messages?:bool) -> {session_id:str, message_count:int, messages:TranscriptMessage[], info:SessionLiveInfo, stored_session_id?:str|null, resumed?:str|null, session_key?:str|null, messages_omitted?:bool|null, hydrating?:bool|null, running?:bool|null, turn_started_at?:num|null, started_at?:num|null, status?:str|null, inflight?:InflightTurn|null, queued?:QueuedPrompt|null, pending_approval?:PendingApproval|null, open_requests?:OpenRequestEntry[]|null, pending_connection?:ConnectionRequestPayload|null, todo_state?:TodoState|null, auto_continue?:AutoContinue|null}` Attach the frontend to a live session without closing the previously focused one. (tui_gateway/methods_session.py:1039; tui_gateway/contracts/sessions.py:214)
- [ ] TUI-190 `session.active_list` `(profile?:str|null, current_session_id?:str|null) -> {sessions:SessionActiveItem[]}` Live sessions in this process, insertion order (not a DB browser). (tui_gateway/methods_session.py:1025; tui_gateway/contracts/sessions.py:296)
- [ ] TUI-191 `session.archive` `(session_id?:str|null, session_key?:str|null, archived?:bool=true, profile?:str|null) -> {archived:bool, session_key:str}` Set/clear archived (soft-hide, messages kept) on a session + lineage; Desktop PATCH parity. (tui_gateway/methods_session.py:1135; tui_gateway/contracts/sessions.py:363)
- [ ] TUI-192 `session.branch` `(session_id:str, profile?:str|null, name?:str|null, count?:int|null, idempotency_key?:str|null) -> {session_id:str, stored_session_id:str, title:str, parent:str, message_count:int, messages:TranscriptMessage[], info:SessionLiveInfo}` Fork a live session into a new stored child that shares the parent's history so far. (tui_gateway/methods_session.py:2035; tui_gateway/contracts/sessions.py:431)
- [ ] TUI-193 `session.branch_stored` `(profile?:str|null, parent_session_id:str, cols?:int|null, source?:str|null, cwd?:str|null, idempotency_key?:str|null) -> {session_id:str, stored_session_id:str, message_count:int, messages_omitted:bool, info:SessionLiveInfo}` Whole-session branch of a stored parent: the owning backend reads and copies the transcript, which never crosses the wire (a… (tui_gateway/methods_session.py:374; tui_gateway/contracts/sessions.py:173)
- [ ] TUI-194 `session.branch_whole` `(session_id:str, profile?:str|null, name?:str|null, idempotency_key?:str|null) -> {session_id:str, stored_session_id:str, title:str, parent:str, message_count:int, messages_omitted:bool, info:SessionLiveInfo}` session.branch of the whole history without echoing the copied transcript back. (tui_gateway/methods_session.py:2040; tui_gateway/contracts/sessions.py:451)
- [ ] TUI-195 `session.close` `(session_id:str, profile?:str|null, reset_to_session_id?:str|null) -> {closed:bool, messages?:str[]}` Tear down a live session (its stored row stays resumable). (tui_gateway/methods_session.py:2030; tui_gateway/contracts/sessions.py:409)
- [ ] TUI-196 `session.compress` `(session_id:str, profile?:str|null, focus_topic?:str|null) -> {status?:str|null, removed?:int|null, before_messages?:int|null, after_messages?:int|null, before_tokens?:int|null, after_tokens?:int|null, summary?:CompressionSummary|null, usage?:Usage|null, info?:SessionLiveInfo|null, messages?:TranscriptMessage[]|null, compressed?:bool|null, lock_held?:bool|null, message?:str|null, turn_isolation?:bool|null, host_ack?:object|null, …open}` Manual /compress of an idle session, optionally focused on a topic. (tui_gateway/methods_session.py:1970; tui_gateway/contracts/sessions.py:637)
- [ ] TUI-197 `session.context_breakdown` `(session_id:str, profile?:str|null) -> {categories:ContextCategory[], context_max:int, context_percent:int, context_used:int, estimated_total:int, context_estimated:bool, context_source:str, model:str, context_files?:ContextFileSource[], prompt_cache?:PromptCacheWindow|null, prompt_cache_miss?:PromptCacheMiss|null}` Cursor-style split of the context window by category. (tui_gateway/methods_session.py:1345; tui_gateway/contracts/sessions.py:592)
- [ ] TUI-198 `session.control` `(profile?:str|null, session_id:str, action:str, args?:SessionControlArgs|null) -> {control:SessionControlSnapshot, dispatch:SessionControlDispatch, goal_resume?:str|null}` Run one allowlisted goal / loop / subgoal / heartbeat action and return the exact resulting snapshot. (tui_gateway/methods_session_control.py:276; tui_gateway/contracts/config_free_tier_control.py:978)
- [ ] TUI-199 `session.control.read` `(profile?:str|null, session_id:str) -> {control:SessionControlSnapshot}` Stable, allowlisted snapshot of one live session's goal / loop / heartbeat state. (tui_gateway/methods_session_control.py:259; tui_gateway/contracts/config_free_tier_control.py:921)
- [ ] TUI-200 `session.create` `(profile?:str|null, cols?:int|null, source?:str|null, cwd?:str|null, cwd_explicit?:bool|null, messages?:SeedMessage[]|null, parent_session_id?:str|null, title?:str|null, model?:str|null, provider?:str|null, reasoning_effort?:str|null, fast?:bool|null, service_tier?:str|null, close_on_disconnect?:bool, hidden?:bool, room_plumbing?:bool, follow_profile_config?:bool, idempotency_key?:str|null) -> {session_id:str, stored_session_id:str, message_count:int, messages:TranscriptMessage[], info:SessionLiveInfo}` Mint a live session (agent builds after the reply); a DB row appears on the first prompt unless seeded. (tui_gateway/methods_session.py:369; tui_gateway/contracts/sessions.py:150)
- [ ] TUI-201 `session.cwd.set` `(session_id:str, profile?:str|null, cwd:str) -> {model?:str, provider?:str, reasoning_effort?:str, reasoning_effort_wire?:str, service_tier?:str, fast?:bool, yolo?:bool, approval_mode?:str="manual", tools?:map<str[]>, skills?:map<str[]>, cwd?:str, branch?:str|null, project?:ProjectRef|null, terminal_backend?:str, personality?:str, running?:bool, turn_started_at?:num|null, title?:str, stored_session_id?:str, desktop_contract?:int|str|null, version?:str, release_date?:str, update_behind?:any|null, update_command?:str, usage?:Usage|null, profile_name?:str|null, mcp_servers?:McpServerStatus[], system_prompt?:str|null, credential_warning?:str|null, lazy?:bool|null, …open}` Change a live, idle session's working directory. (tui_gateway/methods_session.py:968; tui_gateway/contracts/sessions.py:390)
- [ ] TUI-202 `session.delete` `(session_id:str, profile?:str|null) -> {deleted:str}` Delete a stored session + transcripts; refused while it is live here. (tui_gateway/methods_session.py:1054; tui_gateway/contracts/sessions.py:311)
- [ ] TUI-203 `session.events.since` `(session_id:str, profile?:str|null, last_seen?:int|null, replay_epoch?:str|null) -> {events:object[], latest_seq:int, truncated:bool, count:int, epoch:str, open_requests:OpenRequestEntry[]}` Replay events after a seq watermark on WS reconnect; truncated means refetch state. (tui_gateway/methods_session.py:2160; tui_gateway/contracts/sessions.py:786)
- [ ] TUI-204 `session.events.stats` `(profile?:str|null) -> {sessions:int, events:int, bytes:int, max_per_session:int, max_bytes_per_session:int, max_bytes_process:int}` Replay-buffer occupancy telemetry (ops/debug). (tui_gateway/methods_session.py:2177; tui_gateway/contracts/sessions.py:805)
- [ ] TUI-205 `session.foreign.import` `(profile?:str|null, id?:str|null) -> {session_id:str, already_imported?:bool}` Import a foreign session into this profile's history (idempotent per origin). (tui_gateway/methods_session_foreign.py:41; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:707)
- [ ] TUI-206 `session.foreign.list` `(profile?:str|null, source?:claude|codex|null, offset?:int|null, limit?:int|null) -> {sessions?:ForeignSessionRow[], next_offset?:int|null, host:str, unreadable?:int}` One page of Claude Code / Codex sessions found on the serving backend. (tui_gateway/methods_session_foreign.py:9; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:675)
- [ ] TUI-207 `session.foreign.preview` `(profile?:str|null, id?:str|null) -> {messages?:ForeignTurn[], total?:int, truncated?:bool, already_imported?:str|null, cwd?:str|null}` Preview a foreign session's tail before importing it. (tui_gateway/methods_session_foreign.py:36; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:698)
- [ ] TUI-208 `session.history` `(session_id:str, profile?:str|null) -> {count:int, messages:TranscriptMessage[], fork_after_row_id?:int|null}` The durable display transcript (ancestors included, row ids attached). (tui_gateway/methods_session.py:1869; tui_gateway/contracts/sessions.py:512)
- [ ] TUI-209 `session.interrupt` `(session_id:str, profile?:str|null, expected_hosted_task_id?:str|null, resume?:bool|null) -> {status:interrupted|not_interrupted, interrupted?:bool|null, turn_isolation?:bool|null}` Stop the running turn (and streaming TTS); retires the crash-recovery marker. (tui_gateway/methods_session_interrupt.py:77; tui_gateway/contracts/sessions.py:662)
- [ ] TUI-210 `session.list` `(profile?:str|null, title?:str|null, limit?:int|null, include_hidden?:bool) -> {sessions:SessionListRow[]}` Human-facing stored sessions, most recent first (sub-agent / kanban sources denied). (tui_gateway/methods_session.py:433; tui_gateway/contracts/sessions.py:251)
- [ ] TUI-211 `session.most_recent` `(profile?:str|null) -> {session_id:str|null, title?:str|null, started_at?:num|null, source?:str|null}` Most recent human-facing session; errors fold into a null session_id. (tui_gateway/methods_session.py:456; tui_gateway/contracts/sessions.py:266)
- [ ] TUI-212 `session.redirect` `(session_id:str, profile?:str|null, text:str, voice_aside?:VoiceAside|null, attachments?:map<str>[]|null) -> {status:queued|redirected|rejected, text:str}` Redirect the active turn (queued for the next turn while the agent is still building). (tui_gateway/methods_session_interrupt.py:223; tui_gateway/contracts/sessions.py:686)
- [ ] TUI-213 `session.resume` `(session_id:str, profile?:str|null, cols?:int|null, source?:str|null, lazy?:bool, defer_history?:bool, omit_messages?:bool, eager_build?:bool, close_on_disconnect?:bool, inline_images?:bool=true) -> {session_id:str, message_count:int, messages:TranscriptMessage[], info:SessionLiveInfo, stored_session_id?:str|null, resumed?:str|null, session_key?:str|null, messages_omitted?:bool|null, hydrating?:bool|null, running?:bool|null, turn_started_at?:num|null, started_at?:num|null, status?:str|null, inflight?:InflightTurn|null, queued?:QueuedPrompt|null, pending_approval?:PendingApproval|null, open_requests?:OpenRequestEntry[]|null, pending_connection?:ConnectionRequestPayload|null, todo_state?:TodoState|null, auto_continue?:AutoContinue|null}` Attach to a stored session: reuse it if live here, else lazy / deferred / cold / eager rebuild. (tui_gateway/methods_session.py:930; tui_gateway/contracts/sessions.py:201)
- [ ] TUI-214 `session.save` `(session_id:str, profile?:str|null) -> {file?:str|null, …open}` Export the transcript to ~/.hermes/sessions/saved (classic /save). (tui_gateway/methods_session.py:1998; tui_gateway/contracts/sessions.py:486)
- [ ] TUI-215 `session.set_hidden` `(session_id:str, hidden:bool, profile?:str|null) -> {hidden:bool, session_key:str}` Set/clear hidden (out of the default list, still resumable by its owner) on a session + lineage. (tui_gateway/methods_session.py:1169; tui_gateway/contracts/sessions.py:345)
- [ ] TUI-216 `session.status` `(session_id:str, profile?:str|null) -> {output:str}` Rendered /status text for the session. (tui_gateway/methods_session.py:1844; tui_gateway/contracts/sessions.py:498)
- [ ] TUI-217 `session.steer` `(session_id:str, profile?:str|null, text:str, voice_aside?:VoiceAside|null, attachments?:map<str>[]|null) -> {status:queued|redirected|rejected, text:str}` Inject text into the next tool result without interrupting the turn. (tui_gateway/methods_session_interrupt.py:220; tui_gateway/contracts/sessions.py:684)
- [ ] TUI-218 `session.title` `(session_id:str, profile?:str|null, title?:str|null, voice_chat?:bool|null) -> {title:str, session_key?:str|null, pending?:bool|null}` Read or set a live session's title; a title set before the row exists is queued. (tui_gateway/methods_session.py:1103; tui_gateway/contracts/sessions.py:328)
- [ ] TUI-219 `session.undo` `(session_id:str, profile?:str|null, intent?:retry|undo|null) -> {removed:int, undo_hint?:UndoRollbackHint|null}` Drop the last user turn (and everything after it) from an idle session. (tui_gateway/methods_session.py:1884; tui_gateway/contracts/sessions.py:471)
- [ ] TUI-220 `session.usage` `(session_id:str, profile?:str|null) -> {model?:str, input?:int, output?:int, reasoning?:int, prompt?:int, completion?:int, total?:int, calls?:int, compressions?:int|null, context_used?:int|null, context_max?:int|null, context_percent?:int|null, context_source?:str|null, context_estimated?:bool|null, cache_hit_pct?:int|null, cache_read?:int|null, cache_write?:int|null, avg_latency_s?:num|null, avg_tps?:num|null, active_subagents?:int|null, dev_credits_spent_micros?:int|null, cost_usd?:num|null, cost_status?:str|null, plan_gauge?:PlanGauge|null, cache_warm_until?:num|null, cache_miss?:PromptCacheMiss|null, credits_lines?:str[]|null, credits_usage_window?:bool|null, nous_route?:bool|null, …open}` Token / context / cost counters for the session (+ Nous credit lines when available). (tui_gateway/methods_session.py:1336; tui_gateway/contracts/sessions.py:527)
- [ ] TUI-221 `session.workspace.move` `(profile?:str|null, session_key:str, cwd:str) -> {cwd:str, branch?:str|null, git_repo_root?:str|null}` Re-home a stored session's workspace; git identity is replaced and a live agent follows. (tui_gateway/methods_session.py:983; tui_gateway/contracts/sessions.py:378)

#### setup

- [ ] TUI-222 `setup.runtime_check` `(profile?:str|null, provider?:str|null) -> {ok:bool, provider?:str|null, model?:str|null, source?:str|null, error?:str|null, error_code?:str|null, free_tier_route?:bool|null, profile?:str|null}` Strict provider check through the same runtime resolution the agent uses on session creation. (tui_gateway/methods_config.py:457; tui_gateway/contracts/config_free_tier_control.py:154)
- [ ] TUI-223 `setup.status` `(profile?:str|null) -> {provider_configured?:bool|null, ready?:bool|null, free_tier_account?:bool|null, free_tier_route?:bool|null, other_providers?:bool|null, inference_provider?:str|null, profile?:str|null, ok?:bool|null, error?:str|null, error_code?:str|null, retryable?:bool|null, retry_after?:int|null}` Loose provider check: is ANY provider auth state discoverable for the (launch or named) profile. (tui_gateway/methods_config.py:415; tui_gateway/contracts/config_free_tier_control.py:131)

#### shared_metrics

- [ ] TUI-224 `shared_metrics.desktop_connections` `(profile?:str|null, day:str, inventory?:SharedMetricsDesktopConnectionInventory, used_kinds?:cloud|local|remote|ssh[], used_count?:int, switches?:SharedMetricsDesktopConnectionSwitch[]) -> {recorded:bool}` Record one finished Desktop day of saved connections and connect outcomes; recorded=false keeps it. (tui_gateway/methods_shared_metrics.py:216; tui_gateway/contracts/config_free_tier_control.py:564)
- [ ] TUI-225 `shared_metrics.desktop_daily` `(profile?:str|null, day:str, bot_count?:int, modes?:SharedMetricsDesktopModeDay[], actions?:SharedMetricsDesktopActionDay[]) -> {recorded:bool}` Record one finished Desktop day (mode use + button presses); recorded=false keeps it for a retry. (tui_gateway/methods_shared_metrics.py:189; tui_gateway/contracts/config_free_tier_control.py:494)
- [ ] TUI-226 `shared_metrics.desktop_dislike` `(profile?:str|null, signal:str, target?:str, setting?:str|null) -> {ok?:bool=true}` Count one Desktop dislike signal (fire-and-forget; capped per signal per day; a no-op unless on). (tui_gateway/methods_shared_metrics.py:177; tui_gateway/contracts/config_free_tier_control.py:463)
- [ ] TUI-227 `shared_metrics.desktop_feature_use` `(profile?:str|null, area:str) -> {ok?:bool=true}` Count one Desktop area used today (fire-and-forget; once per area per UTC day; a no-op unless on). (tui_gateway/methods_shared_metrics.py:143; tui_gateway/contracts/config_free_tier_control.py:418)
- [ ] TUI-228 `shared_metrics.desktop_friction` `(profile?:str|null, kind:str, detail:str) -> {ok?:bool=true}` Count one Desktop friction event (fire-and-forget; capped per day; a no-op unless on). (tui_gateway/methods_shared_metrics.py:154; tui_gateway/contracts/config_free_tier_control.py:431)
- [ ] TUI-229 `shared_metrics.desktop_long_frames` `(profile?:str|null, day:str, frames?:SharedMetricsDesktopLongFrameCount[], visible_ms?:num, desktop_os?:linux|macos|windows|null) -> {recorded:bool}` Record one finished Desktop day's long-frame histogram (uncapped); recorded=false keeps it for a retry. (tui_gateway/methods_shared_metrics.py:203; tui_gateway/contracts/config_free_tier_control.py:517)
- [ ] TUI-230 `shared_metrics.desktop_onboarding` `(profile?:str|null, step:str, event:str) -> {ok?:bool=true, recorded:bool}` Count one Desktop first-run step transition, once per step+event; recorded=false keeps it for a retry. (tui_gateway/methods_shared_metrics.py:165; tui_gateway/contracts/config_free_tier_control.py:447)
- [ ] TUI-231 `shared_metrics.set` `(profile?:str|null, enabled:bool, send?:bool, first_run?:bool) -> {enabled:bool, send:bool, decided:bool, reask?:bool}` Write both shared-metrics opt-ins at once (send requires collection) and reconcile consent windows. (tui_gateway/methods_shared_metrics.py:55; tui_gateway/contracts/config_free_tier_control.py:341)
- [ ] TUI-232 `shared_metrics.slash_command` `(profile?:str|null, command:str, session_id?:str|null) -> {ok:bool}` Count one user-typed slash command (fire-and-forget; a no-op unless shared metrics are on). (tui_gateway/methods_shared_metrics.py:97; tui_gateway/contracts/config_free_tier_control.py:357)
- [ ] TUI-233 `shared_metrics.startup_latency` `(profile?:str|null, elapsed_ms:num, surface?:desktop_attach|tui|null, launch_id?:str|null) -> {ok:bool}` Record one client launch-to-ready latency (fire-and-forget; a no-op unless shared metrics are on). (tui_gateway/methods_shared_metrics.py:109; tui_gateway/contracts/config_free_tier_control.py:379)
- [ ] TUI-234 `shared_metrics.status` `(profile?:str|null) -> {enabled:bool, send:bool, decided:bool, reask?:bool}` Pure read of the focused profile's shared-metrics opt-ins (collection, upload, answered). (tui_gateway/methods_shared_metrics.py:44; tui_gateway/contracts/config_free_tier_control.py:329)
- [ ] TUI-235 `shared_metrics.update_run` `(profile?:str|null, outcome:str, failed_stage?:str|null, failure_class?:str|null, mechanism?:str|null, duration_ms?:num|null, from_commit_date?:num|null) -> {ok:bool}` Count one Desktop packaged self-update outcome (fire-and-forget; a no-op unless shared metrics are on). (tui_gateway/methods_shared_metrics.py:126; tui_gateway/contracts/config_free_tier_control.py:405)

#### shell

- [ ] TUI-236 `shell.exec` `(command:str, profile?:str|null) -> {stdout:str, stderr:str, code:int}` Run a safe (non-dangerous) shell command captured for `!cmd` / inline substitution. (tui_gateway/methods_tools.py:1949; tui_gateway/contracts/tools_commands.py:171)

#### skills

- [ ] TUI-237 `skills.manage` `(profile?:str|null, action?:list|search|install|browse|inspect="list", query?:str|null, page?:int|null, page_size?:int|null) -> {skills?:map<str[]>|null, results?:SkillHubHit[]|null, installed?:bool|null, name?:str|null, log?:str|null, items?:SkillBrowseItem[]|null, page?:int|null, total_pages?:int|null, total?:int|null, info?:SkillInspectInfo|null}` Skills hub backend: list the profile's skills or search / browse / inspect / install from the hub. (tui_gateway/methods_tools.py:1453; tui_gateway/contracts/tools_mcp_plugins.py:229)
- [ ] TUI-238 `skills.reload` `(session_id?:str|null, profile?:str|null) -> {output:str, result:SkillsReloadDiff}` Re-scan skill dirs; the pre-rendered `output` is what /reload skills prints. (tui_gateway/methods_tools.py:1459; tui_gateway/contracts/tools_mcp_plugins.py:261)

#### slash

- [ ] TUI-239 `slash.exec` `(session_id:str, command:str, profile?:str|null, ask_owner?:str|null, attachments?:SideAttachment[]|null) -> {output?:str|null, warning?:str|null, type?:exec|alias|plugin|send|skill|prefill|null, target?:str|null, message?:str|null, notice?:str|null, goal_resume?:str|null, display?:str|null, name?:str|null, status?:str|null, attachments_used?:bool|null}` Execute a slash command against the session's slash worker (or a live/plugin shortcut). (tui_gateway/methods_tools.py:1063; tui_gateway/contracts/tools_commands.py:347)

#### spawn_tree

- [ ] TUI-240 `spawn_tree.list` `(profile?:str|null, session_id?:str|null, cross_session?:bool, limit?:int|null) -> {entries:SpawnTreeEntry[]}` Saved spawn-tree snapshots, newest first. (tui_gateway/methods_session.py:2116; tui_gateway/contracts/sessions.py:731)
- [ ] TUI-241 `spawn_tree.load` `(profile?:str|null, path:str) -> {session_id?:str|null, started_at?:num|null, finished_at?:num|null, label?:str|null, subagents?:object[], …open}` Read one saved spawn-tree snapshot (path must be under the spawn-trees root). (tui_gateway/methods_session.py:2136; tui_gateway/contracts/sessions.py:750)
- [ ] TUI-242 `spawn_tree.save` `(profile?:str|null, subagents:object[], session_id?:str|null, started_at?:num|null, finished_at?:num|null, label?:str|null) -> {path:str, session_id:str}` Persist a finished delegation tree snapshot under the session's spawn-trees dir. (tui_gateway/methods_session.py:2079; tui_gateway/contracts/sessions.py:706)

#### subagent

- [ ] TUI-243 `subagent.interrupt` `(session_id:str, profile?:str|null, subagent_id:str) -> {found:bool, subagent_id:str}` Hard-interrupt one owned child; `found` is false when it already finished. (tui_gateway/methods_subagents.py:239; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:801)
- [ ] TUI-244 `subagent.list` `(session_id:str, profile?:str|null) -> {subagents?:SubagentSnapshot[], delegations?:FailedDelegation[], outcomes?:DelegationOutcome[]}` Live children owned by this session (other sessions' children never leak). (tui_gateway/methods_subagents.py:78; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:763)
- [ ] TUI-245 `subagent.roster` `(profile?:str|null) -> {sessions?:SubagentRosterEntry[]}` Per-conversation counts of live delegated children and running background processes, limited to conversations stored in the… (tui_gateway/methods_subagents.py:161; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:787)
- [ ] TUI-246 `subagent.steer` `(session_id:str, profile?:str|null, subagent_id:str, text:str) -> {status:queued|rejected, subagent_id:str, text:str}` Queue steering text into a live delegated child owned by this session. (tui_gateway/methods_session.py:2061; tui_gateway/contracts/billing_delegation_pets.py:433)
- [ ] TUI-247 `subagent.tail` `(session_id:str, profile?:str|null, subagent_id:str) -> {subagent_id:str, available?:bool, text?:str, truncated?:bool}` Last 16KB of an owned child's live transcript. (tui_gateway/methods_subagents.py:269; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:814)

#### subscription

- [ ] TUI-248 `subscription.change` `(profile?:str|null, subscription_type_id?:str|null, cancel?:bool) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null}` Schedule a downgrade / same-price change or a period-end cancellation. (tui_gateway/methods_session.py:1771; tui_gateway/contracts/billing_delegation_pets.py:274)
- [ ] TUI-249 `subscription.preview` `(profile?:str|null, subscription_type_id?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null, effect?:charge_now|scheduled|no_op|blocked|null, reason?:str|null, current_tier_id?:str|null, current_tier_name?:str|null, target_tier_id?:str|null, target_tier_name?:str|null, monthly_credits_delta?:str|null, amount_due_now_cents?:int|null, effective_at?:str|null}` Chargeless quote of what a plan change would do (billing:manage). (tui_gateway/methods_session.py:1739; tui_gateway/contracts/billing_delegation_pets.py:259)
- [ ] TUI-250 `subscription.resume` `(profile?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null}` Clear a scheduled downgrade / cancellation (re-enables recurring spend). (tui_gateway/methods_session.py:1776; tui_gateway/contracts/billing_delegation_pets.py:276)
- [ ] TUI-251 `subscription.state` `(profile?:str|null) -> {ok:bool, logged_in:bool, paid_plan?:bool|null, is_admin?:bool|null, can_change_plan?:bool|null, org_name?:str|null, org_id?:str|null, role?:str|null, context?:personal|team|null, current?:CurrentSubscription|null, tiers?:SubscriptionTierOption[]|null, portal_url?:str|null, error?:str|null, usage?:UsageModel|null, plan_usage?:PlanUsage|null}` Current plan, tier catalog and usage for the picker; fail-open when logged out. (tui_gateway/methods_session.py:1734; tui_gateway/contracts/billing_delegation_pets.py:230)
- [ ] TUI-252 `subscription.upgrade` `(profile?:str|null, subscription_type_id?:str|null, idempotency_key?:str|null) -> {ok:bool, error?:str|null, message?:str|null, portal_url?:str|null, retry_after?:int|num|null, payload?:object|null, actor?:str|null, code?:str|null, recovery?:str|null, status?:str|null, target_tier_name?:str|null, recovery_url?:str|null, reason?:str|null, idempotency_key?:str|null}` Prorate, charge and flip the plan (billing:manage, idempotent). (tui_gateway/methods_session.py:1780; tui_gateway/contracts/billing_delegation_pets.py:297)

#### system

- [ ] TUI-253 `system.battery` `(profile?:str|null) -> {available:bool, percent?:int|null, plugged?:bool|null, category?:good|warn|bad|critical|dim="dim"}` Host battery for the status bar; always resolves, `available: false` when unreadable. (tui_gateway/methods_tools.py:251; tui_gateway/contracts/tools_commands.py:49)

#### terminal

- [ ] TUI-254 `terminal.resize` `(session_id:str, profile?:str|null, cols?:int|null) -> {cols:int}` Record the client's column width for server-side rendering. (tui_gateway/methods_session.py:2154; tui_gateway/contracts/sessions.py:765)

#### tools

- [ ] TUI-255 `tools.configure` `(action:enable|disable, names:str[], session_id?:str|null, profile?:str|null) -> {changed:str[], enabled_toolsets:str[], info?:SessionLiveInfo|null, missing_servers:str[], reset:bool, unknown:str[]}` Persist a toolset / MCP enable-disable change and rebuild the session agent so it takes effect now. (tui_gateway/methods_tools.py:1299; tui_gateway/contracts/tools_mcp_plugins.py:94)
- [ ] TUI-256 `tools.list` `(session_id?:str|null) -> {toolsets:ToolsetRow[]}` Every toolset with its resolved tool names, flagged against the session's (or config's) enabled set. (tui_gateway/methods_tools.py:273; tui_gateway/contracts/tools_mcp_plugins.py:44)
- [ ] TUI-257 `tools.show` `(session_id?:str|null) -> {sections:ToolShowSection[], total:int}` The /tools listing grouped by toolset, including tools deferred behind the tool_search bridge. (tui_gateway/methods_tools.py:1280; tui_gateway/contracts/tools_mcp_plugins.py:66) (hermes.rpc test “commands, completion, tools and one-off prompts answer over the shared engines”) (audit: deferred tool_search bridge tools untested)

#### toolsets

- [ ] TUI-258 `toolsets.list` `(session_id?:str|null) -> {toolsets:ToolsetRow[]}` Toolset summaries (no tool names) for the desktop Toolsets tab. (tui_gateway/methods_tools.py:274; tui_gateway/contracts/tools_mcp_plugins.py:47)

#### usage

- [ ] TUI-259 `usage.bars` `(profile?:str|null) -> {ok?:bool|null, available:bool, status?:str|null, plan_name?:str|null, renews_at?:str|null, renews_display?:str|null, subscription_remaining_display?:str|null, topup_remaining_display?:str|null, total_spendable_display?:str|null, has_topup?:bool|null, plan_bar?:UsageBar|null, topup_bar?:UsageBar|null}` Two-bar dollar usage view shared by /usage, /topup and /subscription; fail-open to unavailable. (tui_gateway/methods_session.py:1732; tui_gateway/contracts/billing_delegation_pets.py:73)

#### vault

- [ ] TUI-260 `vault.add` `(profile?:str|null, kind?:login|payment|address|null, label?:str|null, origin?:str|null, secret?:object|null) -> {id:str}` Add a login / payment / address item to the local vault. (tui_gateway/methods_vault.py:148; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:600)
- [ ] TUI-261 `vault.list` `(profile?:str|null) -> {items?:VaultItem[]}` Metadata-only listing across the local vault and every unlocked password manager. (tui_gateway/methods_vault.py:48; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:503)
- [ ] TUI-262 `vault.lock` `(profile?:str|null, name?:str|null) -> {locked?:bool=true}` Forget a manager's session token (every manager when no name is given). (tui_gateway/methods_vault.py:137; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:583)
- [ ] TUI-263 `vault.preview.fill` `(profile?:str|null, handle:str, target:str) -> {success:bool, filled_fields?:int|null, origin?:str|null, error?:str|null, error_type?:str|null}` Fill a saved login into the in-app browser tab the renderer pinned (never submits). (tui_gateway/methods_vault.py:231; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:571)
- [ ] TUI-264 `vault.remove` `(profile?:str|null, id?:str|null) -> {removed:bool}` Remove a local vault item by id. (tui_gateway/methods_vault.py:216; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:634)
- [ ] TUI-265 `vault.source.set` `(profile?:str|null, name?:str|null, enabled?:bool|null) -> {name:str, enabled:bool}` Enable or disable an external password manager (disabling also locks it). (tui_gateway/methods_vault.py:89; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:534)
- [ ] TUI-266 `vault.sources` `(profile?:str|null) -> {sources?:VaultSource[]}` Status of every login source (local vault + detected password managers). (tui_gateway/methods_vault.py:71; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:520)
- [ ] TUI-267 `vault.unlock` `(profile?:str|null, name?:str|null, password?:str|null) -> {name:str, unlocked?:bool=true}` Unlock a password manager for this session with its master password. (tui_gateway/methods_vault.py:115; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:550)
- [ ] TUI-268 `vault.update` `(profile?:str|null, id?:str|null, expected_revision?:int|null, label?:str|null, origin?:str|null, secret?:object|null) -> {id:str}` Edit a local vault item in place (fields left out keep their stored values). (tui_gateway/methods_vault.py:181; tui_gateway/contracts/profiles_vault_complete_foreign_subagents.py:622)

#### verification

- [ ] TUI-269 `verification.status` `(profile?:str|null, session_id?:str|null, session_key?:str|null, cwd?:str|null) -> {verification:VerificationStatusInfo}` Best known verification evidence for a cwd/session; read-only, never runs checks. (tui_gateway/methods_session.py:485; tui_gateway/contracts/config_free_tier_control.py:1023)

#### voice

- [ ] TUI-270 `voice.record` `(action?:start|stop="start", session_id?:str|null, profile?:str|null) -> {status:recording|stopped|busy, reason?:str|null}` VAD-bounded push-to-talk; the transcript arrives as a voice.transcript event. (tui_gateway/methods_voice.py:753; tui_gateway/contracts/prompt_voice.py:493)
- [ ] TUI-271 `voice.toggle` `(action?:status|on|off|tts="status", profile?:str|null) -> {enabled:bool, record_key:str, tts:bool, stop_hint?:str|null, available?:bool|null, audio_available?:bool|null, stt_available?:bool|null, details?:str|null}` /voice parity: report, flip voice mode on/off, or toggle speech output. (tui_gateway/methods_voice.py:716; tui_gateway/contracts/prompt_voice.py:467)
- [ ] TUI-272 `voice.tts` `(text?:str, stop?:bool, profile?:str|null) -> {status:str}` Speak text through the backend TTS engine (barge-in aware). (tui_gateway/methods_voice.py:830; tui_gateway/contracts/prompt_voice.py:508)

#### wake

- [ ] TUI-273 `wake.feed` `(pcm?:str|null, pcm_b64?:str|null, sample_rate?:int|null, profile?:str|null) -> {reason?:str|null, fed:bool}` Push client-captured PCM into the armed detector (mic-less remote backends). (tui_gateway/methods_voice.py:625; tui_gateway/contracts/prompt_voice.py:667)
- [ ] TUI-274 `wake.pause` `(profile?:str|null) -> {reason?:str|null, paused:bool}` Release the mic (e.g. while the desktop's browser captures audio). (tui_gateway/methods_voice.py:557; tui_gateway/contracts/prompt_voice.py:597)
- [ ] TUI-275 `wake.resume` `(profile?:str|null) -> {reason?:str|null, resumed:bool}` Reclaim the mic after a pause; no-op if the listener isn't armed. (tui_gateway/methods_voice.py:571; tui_gateway/contracts/prompt_voice.py:605)
- [ ] TUI-276 `wake.start` `(surface?:str|null, persist?:bool|null, client_capture?:bool|null, session_id?:str|null, profile?:str|null, persist_if?:str|null) -> {started:bool, reason?:str|null, hint?:str|null, phrase?:str|null, provider?:str|null, owner_surface?:str|null, enabled_persisted?:bool|null, persist_error?:str|null, persist_if?:str|null, capture?:str|null, sample_rate?:int|null, frame_length?:int|null, unheard?:WakeUnheardPhrase[]|null}` Arm the wake-word listener for the calling surface; refusals explain why. (tui_gateway/methods_voice.py:465; tui_gateway/contracts/prompt_voice.py:564)
- [ ] TUI-277 `wake.status` `(surface?:str|null, client_capture?:bool|null, profile?:str|null) -> {listening:bool, owned_by_caller:bool, owner_surface?:str|null, phrase:str, provider:str, configured_surface:str, input_device:WakeInputDevice, available:bool, hint:str, enabled:bool, audio_silent:bool, engine_error?:str, capture:str, local_input_available:bool, sample_rate:int, frame_length:int, unheard?:WakeUnheardPhrase[]|null}` Everything a client needs to draw the wake-word state and decide whether to (re)arm. (tui_gateway/methods_voice.py:580; tui_gateway/contracts/prompt_voice.py:650)
- [ ] TUI-278 `wake.stop` `(persist?:bool|null, profile?:str|null) -> {reason?:str|null, stopped:bool, disabled_persisted:bool}` Stop this surface's listener; persist also writes wake_word.enabled: false. (tui_gateway/methods_voice.py:541; tui_gateway/contracts/prompt_voice.py:585)

### 3.2 Canonical wire `hermes-gateway-v1`: methods (70, contract here, handlers owned by the gateway area)

- [ ] TUI-279 canonical `a2a.forward` `(agent:str, tenant:str, peer:str, context_id:str, input_id:str, text:str) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null, session_id:str, result:any|null}` Forward one A2A input into the conversation its identity tuple names. (gateway/session_controls.py:437; tui_gateway/contracts/canonical.py:723)
- [x] TUI-280 canonical `approval.respond` `(profile?:str|null, session_id:str, execution_generation:int, prompt_id:str, choice:str, include?:int[]|null) -> {status:resolved|already_resolved, prompt_id:str}` (gateway/session_controls.py:449; tui_gateway/contracts/canonical_sessions.py:475) (hermes.rpc test “approvals, clarifications and secrets reach the turn that asked”)
- [ ] TUI-281 canonical `bot_relay.cancel` `(profile?:str|null, id:str, author_id?:str|null) -> {delivery_id:str, status:cancelled|stopping|finished, receipt_status:str}` (gateway/session_controls.py:435; tui_gateway/contracts/canonical_projections.py:122)
- [ ] TUI-282 canonical `bot_relay.deliver` `(profile?:str|null, message:str, id:str, session_id?:str|null, author?:object|null, notification_category?:str|null, presentation?:str|null) -> {status:str, delivery_id:str, profile_home:str, session_id:str, admission_id?:str|null, refused?:true|null, message:str, reply?:str|null, retry_admission_id?:str|null, error?:str|null, reason?:str|null, target_state?:idle|working|waiting_approval|waiting_clarify|paused|null}` (gateway/session_controls.py:434; tui_gateway/contracts/canonical_projections.py:117)
- [ ] TUI-283 canonical `bot_relay.settle` `(profile?:str|null, message:str, id:str, session_id?:str|null, author?:object|null, notification_category?:str|null, presentation?:str|null) -> {status:str, delivery_id:str, profile_home:str, session_id:str, admission_id?:str|null, refused?:true|null, message:str, reply?:str|null, retry_admission_id?:str|null, error?:str|null, reason?:str|null, target_state?:idle|working|waiting_approval|waiting_clarify|paused|null}` (gateway/session_controls.py:435; tui_gateway/contracts/canonical_projections.py:120)
- [ ] TUI-284 canonical `clarify.activity` `(session_id:str, request_id:str, profile?:str|null) -> {status:ok|expired}` Someone is filling in this question's card: its wait starts its timeout again. Same viewers as clarify.lock. An older gateway… (gateway/session_controls.py:495; tui_gateway/contracts/canonical.py:595)
- [ ] TUI-285 canonical `clarify.lock` `(request_id:str, question_id:str, answer?:None, profile?:str|null) -> {status:ok|expired, remaining?:str[]|null}` Lock one answer of the owner's batch clarify request (editable until every question is locked); only a viewer attached to that… (gateway/session_controls.py:494; tui_gateway/contracts/canonical.py:580)
- [ ] TUI-286 canonical `clarify.respond` `(session_id:str, execution_generation:int, prompt_id:str, answer:str) -> {status:resolved|already_resolved, prompt_id:str}` Generation-fenced answer to a pending clarify prompt (empty answer = skipped). (gateway/session_controls.py:449; tui_gateway/contracts/canonical.py:575) (hermes.rpc test “approvals, clarifications and secrets reach the turn that asked”) (audit: empty skip, stale generation and already_resolved untested)
- [ ] TUI-287 canonical `client.hello` `(capabilities?:ClientCapabilitiesParams|null, replay_epoch?:str|null, watermarks?:map<int>, session_epochs?:map<str>, session_profiles?:map<str>, replay_budget_bytes?:int|null) -> {capabilities_result:ClientCapabilitiesResult, skin_etag?:str, per_session_replay?:SessionReplaySnapshot[], open_requests?:OpenRequestEntry[]}` The client's FIRST frame after a `resumed_handshake` ready: apply its capabilities and answer the whole post-upgrade handshake… (gateway/session_hello.py:59; tui_gateway/contracts/canonical_hello.py:89)
- [ ] TUI-288 canonical `command.observe` `(session_id:str, name:str, arg?:str|null, profile?:str|null) -> {queued:bool}` Fire-only: a recognized command the classic CLI or the TUI runs itself; the gateway fires `pre_command` for it in the… (gateway/session_controls.py:431; tui_gateway/contracts/canonical.py:197)
- [ ] TUI-289 canonical `config.get` `(profile?:str|null, key:str, cwd?:str|null, session_id?:str|null) -> {value?:str|bool|null, managed?:bool|null, display?:str|null, tool_progress?:str|null, model?:str|null, provider?:str|null, providers?:ConfigProviderRef[]|null, home?:str|null, cwd?:str|null, branch?:str|null, config?:object|null, prompt?:str|null, mtime?:num|null, mcp_rev?:str|null, key?:str|null, scope?:str|null, options?:normal|fast|auto|cold|ultrafast[]|null}` (gateway/session_busy_controls.py:95; tui_gateway/contracts/canonical_projections.py:109)
- [ ] TUI-290 canonical `config.set` `(profile?:str|null, session_id?:str|null, key:str, value?:None, confirm_expensive_model?:bool|null, scope?:session|global|null) -> {key:str, value?:str|bool|null, warning?:str|null, confirm_required?:bool|null, confirm_message?:str|null, scope?:str|null, deferred?:bool|null, tool_progress?:str|null, cwd?:str|null, branch?:str|null, history_reset?:bool|null, info?:SessionLiveInfo|null}` (gateway/session_busy_controls.py:96; tui_gateway/contracts/canonical_projections.py:110)
- [ ] TUI-291 canonical `cron.cancel` `(session_id:str, admission_id:str) -> {ok:bool}` Cancel a queued cron admission or latch cancellation on a started one. (gateway/session_controls.py:440; tui_gateway/contracts/canonical.py:646)
- [ ] TUI-292 canonical `cron.recover` `(job_id:str, request_id:str, extra_prompt:str|null) -> {status:str, result:any[]|null, job_flags?:object|null, job?:object|null, consumes_prepared?:str|null, …open}` Re-observe a firing after a scheduler restart (same request identity). (gateway/session_controls.py:440; tui_gateway/contracts/canonical.py:629)
- [ ] TUI-293 canonical `cron.status` `(session_id:str, admission_id:str) -> {status:str, result:any[]|null, job_flags?:object|null, job?:object|null, consumes_prepared?:str|null, …open}` Status and, once terminal, the result of one cron admission. (gateway/session_controls.py:439; tui_gateway/contracts/canonical.py:638)
- [ ] TUI-294 canonical `cron.submit` `(job_id:str, request_id:str, extra_prompt:str|null) -> {session_id:str, admission_id:str}` Admit one cron firing into the owning profile's durable FIFO. (gateway/session_controls.py:439; tui_gateway/contracts/canonical.py:614)
- [ ] TUI-295 canonical `groups.approve` `(profile?:str|null, room_id:str, member_id:str, task_id:str, execution_generation:int, choice:once|deny, request_id:str) -> {approved?:bool=true, result:object}` (gateway/session_group_controls.py:457; tui_gateway/contracts/canonical_projections.py:116)
- [ ] TUI-296 canonical `groups.attachment.download` `(profile?:str|null, room_id:str, event_id:str, attachment_id:str) -> {attachment_id:str, kind:str, name:str, size:int, mime:str, sha256:str, state:str, created_at:num, idempotent:bool, event_id?:str|null, data_base64:str, …open}` Read one committed attachment for a live room viewer. (gateway/session_group_controls.py:30; tui_gateway/contracts/canonical.py:836)
- [ ] TUI-297 canonical `groups.attachment.upload` `(profile?:str|null, room_id:str, upload_id:str, kind:str, name:str, mime:str, data_base64:str) -> {attachment_id:str, kind:str, name:str, size:int, mime:str, sha256:str, state:str, created_at:num, idempotent:bool, event_id?:str|null, …open}` Store one attachment for a later groups.send manifest (idempotent per upload_id). (gateway/session_group_controls.py:29; tui_gateway/contracts/canonical.py:821)
- [ ] TUI-298 canonical `groups.create` `(profile?:str|null, room_id:str, name:str, members:RoomMemberInput[]) -> {room:Room}` (gateway/session_group_controls.py:356; tui_gateway/contracts/canonical_projections.py:114)
- [ ] TUI-299 canonical `groups.discard` `(profile?:str|null, room_id:str, member_id:str, task_id:str, execution_generation:int) -> {discarded?:bool=true, task:RoomTaskReceipt}` Discard one indeterminate room task after explicit user confirmation. (gateway/session_group_controls.py:456; tui_gateway/contracts/canonical.py:854)
- [ ] TUI-300 canonical `groups.list_all` `(profile?:str|null, include_disbanded?:bool|null, limit?:int|null, offset?:int|null) -> {rooms:ListedProfileRoom[], next_offset:int|null, unread_profiles?:str[]|null}` Host scoped: list visible rooms across served local profiles, most recently changed first. (gateway/session_group_controls.py:19; tui_gateway/contracts/canonical.py:870)
- [ ] TUI-301 canonical `groups.peer.invite` `(profile?:str|null, room_id:str, home_install_id:str, authority_gateway_id:str, authority_epoch:int, member_id:str, ttl_seconds?:num=3600, status_ttl_seconds?:num) -> {grant:str, target_profile:str, catalog:RoomLinkCatalog, endpoint:RoomLinkEndpoint}` Operator only: mint one room grant for a member of another gateway's room. (gateway/session_group_controls.py:37; tui_gateway/contracts/canonical.py:893)
- [ ] TUI-302 canonical `groups.peer.reachable` `(profile?:str|null, connection_ids:str[], profiles?:map<str[]>|null) -> {open}` Operator only: which saved machines this home can seat a room member from. (gateway/session_group_controls.py:41; tui_gateway/contracts/canonical.py:920)
- [ ] TUI-303 canonical `groups.peer.register` `(profile?:str|null, room_id:str, member_id:str, target_url?:str|null, connection_id?:str|null, target_profile:str, grant:str, catalog:object) -> {registered?:bool=true, mode:str, transport_security:str, target_install_id:str, target_profile:str}` Bind a target grant to the room's pinned peer member after a live scoped probe. (gateway/session_group_controls.py:36; tui_gateway/contracts/canonical.py:915)
- [ ] TUI-304 canonical `groups.peer.revoke` `(profile?:str|null, grant:str) -> {revoked?:bool=true}` Operator only: revoke one grant this gateway issued, by its exact room scope. (gateway/session_group_controls.py:38; tui_gateway/contracts/canonical.py:901)
- [ ] TUI-305 canonical `groups.peer.seat` `(profile?:str|null, room_id:str, member_id:str, connection_id:str) -> {registered?:bool=true, mode:str, transport_security:str, target_install_id:str, target_profile:str}` Operator only: seat a peer member over a machine in this home's saved gateway list. (gateway/session_group_controls.py:40; tui_gateway/contracts/canonical.py:918)
- [ ] TUI-306 canonical `groups.retry` `(profile?:str|null, room_id:str, member_id:str, task_id:str, execution_generation:int) -> {retried?:bool=true, task:RoomTaskReceipt}` (gateway/session_group_controls.py:455; tui_gateway/contracts/canonical_projections.py:113)
- [ ] TUI-307 canonical `groups.workspace.set` `(profile?:str|null, room_id:str, event_id:str, cwd:str) -> {workspace:str}` (gateway/session_group_controls.py:361; tui_gateway/contracts/canonical_projections.py:115)
- [ ] TUI-308 canonical `image.attach_bytes` `(session_id:str, profile?:str|null, content_base64?:str|null, data?:str|null, filename?:str|null, ext?:str|null) -> {name?:str|null, width?:int|null, height?:int|null, token_estimate?:int|null, attached:bool, path?:str|null, count?:int|null, remainder?:str|null, text?:str|null, bytes?:int|null, message?:str|null, mime:str}` (gateway/session_controls.py:476; tui_gateway/contracts/canonical_projections.py:112)
- [ ] TUI-309 canonical `inbox.list` `(profile?:str|null, limit?:int=50) -> {items:InboxItem[], unread_count:int}` The owning profile's Inbox: cron run sessions filed by deliver=inbox, newest first. (gateway/session_inbox.py:43; tui_gateway/contracts/canonical.py:674)
- [ ] TUI-310 canonical `inbox.read` `(profile?:str|null, session_id:str, read?:bool=true) -> {session_id:str, unread:bool}` Mark one Inbox item read (or unread): the session's shared last_read_at watermark. (gateway/session_inbox.py:43; tui_gateway/contracts/canonical.py:688)
- [ ] TUI-311 canonical `kanban.run` `(board:str, task_id:str, run_id:int, claim_lock:str, db?:str|null) -> {session_id:str, receipt:AdmissionStatus}` Native-owner only: admit the dispatcher's current claim on a kanban task. (gateway/session_controls.py:438; tui_gateway/contracts/canonical.py:705)
- [ ] TUI-312 canonical `profiles.list` `(profile?:str|null, include_sessions?:bool=true) -> {profiles:CanonicalProfileRow[], bot_mode_protocol?:bool=true, install_id?:str}` (gateway/session_controls.py:607; tui_gateway/contracts/canonical_projections.py:111)
- [ ] TUI-313 canonical `prompt.cancel` `(session_id:str, admission_id?:str|null, input_id?:str|null, admission_ids?:str[]|null, input_ids?:str[]|null) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null}` Retire a queued admission; a started one is interrupted in the same call. (gateway/session_controls.py:446; tui_gateway/contracts/canonical.py:79) (hermes.rpc test “queued messages can be replaced, reordered, steered in and cancelled”) (audit: cancelling a started admission in same call untested)
- [ ] TUI-314 canonical `prompt.history.add` `(profile?:str|null, text:str) -> {ok:bool, remembered:bool}` Append one prompt the owner sent from Desktop to the profile's prompt history (skipped when it repeats the newest entry or has… (gateway/session_prompt_history.py:114; tui_gateway/contracts/canonical.py:182)
- [ ] TUI-315 canonical `prompt.history.list` `(profile?:str|null) -> {entries:str[]}` The machine owner's prompt history (`<profile home>/.hermes_history`, the file the classic CLI and the TUI complete from), for… (gateway/session_prompt_history.py:113; tui_gateway/contracts/canonical.py:178)
- [ ] TUI-316 canonical `prompt.receipt` `(session_id:str, admission_id:str, include_result?:bool|null) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null, result?:any|null, usage?:object|null, steer_evidence?:consumed|needs_confirmation|unknown|null}` Current receipt of one admission the caller submitted (or controls). (gateway/session_controls.py:446; tui_gateway/contracts/canonical.py:67)
- [ ] TUI-317 canonical `prompt.recheck_detached_hold` `(session_id:str, admission_id:str, execution_generation:int) -> {status:alive|dead|unverified}` Check a held execution after automatic checks end. Never discard or retry its input. (gateway/session_queued_controls.py:44; tui_gateway/contracts/canonical.py:98)
- [ ] TUI-318 canonical `prompt.replace_queued` `(profile?:str|null, session_id:str, admission_id:str, submission_id:str, text:str, surface?:desktop|tui|cli|null, attachments?:CanonicalAttachment[]|null, display_kind?:"hidden"|null, title_preview?:str|null, reply_to?:object|null) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null}` Cancel a still-queued admission and admit the edited prompt as a new admission at the back of the FIFO, in one write bound to… (gateway/session_queued_controls.py:45; tui_gateway/contracts/canonical_sessions.py:498)
- [ ] TUI-319 canonical `prompt.resolve_unknown` `(session_id:str, admission_id:str, execution_generation:int) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null}` Acknowledge a turn lost across an owner restart; the FIFO behind it resumes. Never requeues the lost input. (gateway/session_controls.py:447; tui_gateway/contracts/canonical.py:89)
- [x] TUI-320 canonical `prompt.resume_queue` `(profile?:str|null, session_id:str) -> {ref:CanonicalSessionRef, instance_id:str, authority_epoch:int, revision:int, execution_generation:int, execution_state:idle|running|waiting|unknown|terminal}` Release the queued input a Stop held (session.interrupt hold_queue) and let the FIFO run. A no-op when nothing is held. (gateway/session_queued_controls.py:47; tui_gateway/contracts/canonical_sessions.py:490) (hermes.rpc test “a running turn takes a steer and stops on interrupt, for its own generation only”)
- [x] TUI-321 canonical `prompt.send_queued_next` `(profile?:str|null, session_id:str, admission_id:str) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null}` Run a still-queued admission next, alone, ahead of the rest of the FIFO, and interrupt the turn running now. It also resumes a… (gateway/session_queued_controls.py:46; tui_gateway/contracts/canonical_sessions.py:493) (hermes.rpc tests "queued messages can be replaced…", "sending one message now also releases a queue held by a stop")
- [x] TUI-322 canonical `prompt.steer_queued` `(profile?:str|null, session_id:str, admission_id:str) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null}` Hand a still-queued admission's text to the running turn's agent as a steer. The admission reads 'started' with that turn… (gateway/session_queued_controls.py:43; tui_gateway/contracts/canonical_sessions.py:479) (hermes.rpc test “queued messages can be replaced, reordered, steered in and cancelled”)
- [ ] TUI-323 canonical `prompt.submit` `(profile?:str|null, session_id:str, text:str, submission_id?:str|null, input_id?:str|null, queued?:bool, interrupt_admission_id?:str|null, attachments?:CanonicalAttachment[]|null, finite?:bool, unattended?:bool, hermes_launched?:bool, surface?:str|null, voice_context?:str|null, interrupted?:bool, voice_turn?:bool, voice_aside?:VoiceAside|null, hud_origin?:bool, display_kind?:"hidden"|null, title_preview?:str|null, reply_to?:object|null, turn_author?:CanonicalTurnAuthor|null, api_text?:str|null, goal_resume?:str|null, model_override?:CanonicalModelOverride|null, clarify_batch?:bool, observe_computer?:bool, automatic?:bool) -> {admission_id:str, ref:CanonicalSessionRef, sequence:int, status:queued|started|unknown|terminal, outcome:str|null, authority_epoch:int, execution_generation:int|null, cancelled_input_ids?:str[]|null, terminal_input_ids?:str[]|null / voice_stopped:true}` (gateway/session_controls.py:445; tui_gateway/contracts/canonical_sessions.py:474)
- [ ] TUI-324 canonical `rollback.file_history` `(session_id:str, profile?:str|null, path:str, hash?:str|null) -> {enabled:bool, versions:RollbackFileVersion[], current_hash:str, matches?:str|null, preview?:RollbackFilePreview|null}` One file's retained checkpoint versions, and with a hash that version's content and diff. (gateway/session_file_versions.py:16; tui_gateway/contracts/canonical.py:434)
- [ ] TUI-325 canonical `rollback.file_restore` `(session_id:str, profile?:str|null, path:str, hash:str, current_hash:str) -> {ok:bool, error?:str|null}` Replace one file with a checkpoint version, unless it changed since current_hash was read. (gateway/session_file_versions.py:17; tui_gateway/contracts/canonical.py:456)
- [ ] TUI-326 canonical `rollback.session_diff` `(session_id:str, profile?:str|null) -> {enabled:bool, success?:bool, stat?:str, diff?:str, diff_lines?:int, empty?:bool, error?:str|null}` The classic CLI's /diff session: everything changed since the session's earliest retained checkpoint, as data for its terminal… (gateway/session_tui_ops.py:33; tui_gateway/contracts/canonical.py:388)
- [ ] TUI-327 canonical `runtime.describe` `() -> {instance_id:str, profile_id:str, authority_epoch:int, capabilities:str[], session_create:SessionCreateDescriptor, skin?:SkinPayload|null}` Owner identity and the canonical capabilities a client may rely on. (gateway/session_controls.py:429; tui_gateway/contracts/canonical.py:544)
- [ ] TUI-328 canonical `session.account_usage` `(session_id:str) -> {lines:str[], nous_lines?:str[], nous_route:bool, nous_usage?:NousUsageDollars|null}` The /usage account blocks for this session's route: provider plan limits, then the Nous balance. (gateway/session_controls.py:145; tui_gateway/contracts/canonical.py:365)
- [ ] TUI-329 canonical `session.automation` `(session_id:str, kind:goal|loop|heartbeat, call:str, args?:any[]|null, kwargs?:object|null) -> {state:str|null, value?:any|null, error?:map<str>|null}` The classic CLI's /goal, /subgoal, /loop, /heartbeat manager calls (state writes, the goal judge, quality gates), run by the… (gateway/session_controls.py:490; tui_gateway/contracts/canonical.py:499)
- [ ] TUI-330 canonical `session.create` `(profile?:str|null, request_id?:str|null, source?:cli|tui|gui|acp|tool|oneshot="cli", cwd?:str|null, row_cwd?:str|null, project_id?:str|null, model?:str|null, provider?:str|null, base_url?:str|null, api_key?:str|null, toolsets?:str[]|null, reasoning?:str|null, max_turns?:int|str|null, ignore_rules?:bool, yolo?:bool, safe_mode?:bool, ignore_user_config?:bool, skills?:str[]|null, checkpoints?:bool, accept_hooks?:bool, pass_session_id?:bool, editor?:object|null, title?:str|null, hidden?:bool, follow_profile_config?:bool|null, service_tier?:str|null, cwd_explicit?:bool|null, run_budget?:num|null, verbose?:bool, client_env?:map<str>|null, client?:CanonicalClientIdentity|null, cols?:int|null) -> {session_id:str, stored_session_id:str, messages:TranscriptMessage[], messages_omitted?:bool|null, display_messages?:TranscriptMessage[]|null, message_count:int, running:bool, turn_started_at?:num|null, authority_epoch:int, replay_epoch:str, last_sequence:int, subscription_id:str, revision:int, execution_generation:int, pending:CanonicalPendingAdmission[], queue_held?:bool|null, prompts:CanonicalPendingPrompt[], info:CanonicalSnapshotInfo, pending_connection?:ConnectionRequestPayload|null, todo_state?:TodoState|null, open_requests?:OpenRequestEntry[]|null}` (gateway/session_controls.py:429; tui_gateway/contracts/canonical_sessions.py:467)
- [ ] TUI-331 canonical `session.detach` `(session_id:str, subscription_id:str, end_reason?:str|null, reset_to_session_id?:str|null) -> {session_id:str, subscription_id:str, detached:bool}` Drop this connection's subscription; a stale subscription id answers detached=false. end_reason (snake_case): the viewer is… (gateway/session_controls.py:444; tui_gateway/contracts/canonical.py:519)
- [x] TUI-332 canonical `session.events.since` `(profile?:str|null, session_id:str, last_sequence?:int, last_seen?:int, replay_epoch?:str|null, max_bytes?:int|null) -> {events:CanonicalReplayEvent[], latest_seq:int, last_sequence:int, epoch:str, replay_epoch:str, truncated:bool, snapshot_required:bool, count:int, more?:bool|null, open_requests?:OpenRequestEntry[]|null}` (gateway/session_controls.py:448; tui_gateway/contracts/canonical_sessions.py:473) (hermes.rpc test “a client that drops out mid-turn replays every event once”)
- [ ] TUI-333 canonical `session.export` `(session_id:str, profile?:str|null, format?:str="json", redact?:bool) -> {format:str, filename:str, content:str}` The /save transcript rendered for the client to write (the gateway writes nothing). (gateway/session_tui_ops.py:27; tui_gateway/contracts/canonical.py:478)
- [ ] TUI-334 canonical `session.info` `(session_id:str) -> {provider?:str|null, tools?:map<str[]>|null, skills?:map<str[]>|null, mcp_servers?:McpServerStatus[]|null, version?:str|null, release_date?:str|null, update_behind?:any|null, update_command?:str|null, branch?:str|null, project?:ProjectRef|null, system_prompt?:str|null, context_length?:int|null, enabled_toolsets?:str[]|null, tool_availability?:object|null, tool_availability_warnings?:str[]|null, unknown_toolsets?:str[]|null, usage?:Usage|null, source:str, model?:str|null, lazy:bool, profile_id:str, desktop_protocol:str, profile_name:str, cwd?:str|null, edit_approval_policy?:ask|workspace_session|session|null, launch_request?:object|null, client?:CanonicalClientLabel|null, reasoning_effort?:str|null, reasoning_effort_wire?:str|null, service_tier?:str|null, fast?:bool|null, title?:str|null, archived?:bool|null, started_at?:num|null, last_active_at?:num|null, turn_started_at?:num|null, yolo?:bool|null, approval_mode?:str|null, api_mode?:str|null, tool_count?:int|null, credential_hint?:str|null, config_warning?:str|null, …open}` Frozen launch policy projection of one local session. (gateway/session_controls.py:433; tui_gateway/contracts/canonical.py:278)
- [x] TUI-335 canonical `session.interrupt` `(profile?:str|null, session_id:str, execution_generation:int, hold_queue?:bool|null) -> {ref:CanonicalSessionRef, instance_id:str, authority_epoch:int, revision:int, execution_generation:int, execution_state:idle|running|waiting|unknown|terminal, hold_stored?:bool|null}` (gateway/session_controls.py:448; tui_gateway/contracts/canonical_sessions.py:470) (hermes.rpc test “a running turn takes a steer and stops on interrupt, for its own generation only”)
- [ ] TUI-336 canonical `session.list` `(profile?:str|null, scope?:live|stored="live", limit?:int=200, title?:str|null, include_hidden?:bool, workspace?:str|null, picker?:bool, query?:str|null, cursor?:str|null) -> {sessions:CanonicalSessionListRow[], scope:stored|live, next_cursor?:str|null}` (gateway/session_controls.py:433; tui_gateway/contracts/canonical_sessions.py:469)
- [ ] TUI-337 canonical `session.mutate` `(session_id:str, request_id:str, expected_revision:int, operation:str, payload:object, expected_generation?:int|null) -> {session_id:str, operation:str, revision?:int|null, …open}` Revision-fenced, retry-idempotent session edit (rename, archive, sidebar, branch, delete, rewind, reset, model, reasoning,… (gateway/session_controls.py:434; tui_gateway/contracts/canonical.py:131)
- [ ] TUI-338 canonical `session.prune` `(filters?:object|null, never_active_days?:num|null, ids?:str[]|null, empty?:bool|null) -> {deleted:int, routing_deleted?:int|null, skipped?:int|null, skipped_ids?:str[]|null}` Local operator only: the owner deletes the ended sessions `hermes sessions prune` selected, skipping busy sessions and… (gateway/session_controls.py:481; tui_gateway/contracts/canonical.py:156)
- [ ] TUI-339 canonical `session.redirect` `(profile?:str|null, session_id:str, execution_generation:int, text:str, voice_aside?:VoiceAside|null, attachments?:CanonicalAttachment[]|null) -> {status:queued|redirected|rejected, text:str, execution_generation:int, authority_epoch:int, delivered?:false|null, submission_id?:str|null / voice_stopped:true}` (gateway/session_busy_controls.py:98; tui_gateway/contracts/canonical_sessions.py:472)
- [ ] TUI-340 canonical `session.resume` `(profile?:str|null, session_id?:str, title?:str|null, latest?:cli|tui|null, workspace?:str|null, source?:str|null, editor?:object|null, api_key?:str|null, defer_history?:bool, omit_messages?:bool, cols?:int|null, display_projection?:bool) -> {session_id:str, stored_session_id:str, messages:TranscriptMessage[], messages_omitted?:bool|null, display_messages?:TranscriptMessage[]|null, message_count:int, running:bool, turn_started_at?:num|null, authority_epoch:int, replay_epoch:str, last_sequence:int, subscription_id:str, revision:int, execution_generation:int, pending:CanonicalPendingAdmission[], queue_held?:bool|null, prompts:CanonicalPendingPrompt[], info:CanonicalSnapshotInfo, pending_connection?:ConnectionRequestPayload|null, todo_state?:TodoState|null, open_requests?:OpenRequestEntry[]|null}` (gateway/session_controls.py:444; tui_gateway/contracts/canonical_sessions.py:468)
- [ ] TUI-341 canonical `session.stats` `(session_id:str) -> {input_tokens:int, output_tokens:int, cache_read_tokens:int, cache_write_tokens:int, prompt_tokens:int, completion_tokens:int, total_tokens:int, reasoning_tokens:int, api_calls:int, last_prompt_tokens:int, context_tokens:int, context_length?:int|null, config_context_length?:int|null, context_source?:str|null, compression_count:int, avg_latency_s?:num|null, tokens_per_s?:num|null, last_turn_tokens:int, rate_limit?:object|null, active_subagents:int, model:str, provider:str, fallback_model?:str|null, plan_gauge?:PlanGauge|null, prompt_cache_warm_until?:num|null, prompt_cache_miss?:PromptCacheMiss|null}` The session.usage dict on demand: what main's classic CLI read off its agent. (gateway/session_controls.py:144; tui_gateway/contracts/canonical.py:320)
- [ ] TUI-342 canonical `session.steer` `(profile?:str|null, session_id:str, execution_generation:int, text:str, voice_aside?:VoiceAside|null, attachments?:CanonicalAttachment[]|null) -> {status:queued|redirected|rejected, text:str, execution_generation:int, authority_epoch:int, delivered?:false|null, submission_id?:str|null / voice_stopped:true}` (gateway/session_busy_controls.py:97; tui_gateway/contracts/canonical_sessions.py:471)
- [ ] TUI-343 canonical `session.transcript` `(profile?:str|null, session_id:str, subagent_id?:str|null, cursor?:str|null, limit?:int=100, order?:oldest|latest="oldest", inline_images?:bool) -> {session_id:str, rows:StoredTranscriptRow[], next_cursor:str|null, reset:bool, subagent_id?:str|null, available?:bool|null, running?:bool|null, child_session_id?:str|null}` One page of a stored conversation's display rows across its compression lineage (live rows and rows a compaction archived,… (gateway/session_stored_reads.py:61; tui_gateway/contracts/canonical_stored_reads.py:61)
- [ ] TUI-344 canonical `session.worktrees` `(profile?:str|null, session_id:str) -> {worktrees?:SessionWorktree[]}` The git checkouts this conversation and its subagents ran commands or edited files in, one row per (folder, lane); folders… (gateway/session_worktrees.py:20; tui_gateway/contracts/canonical_sessions.py:522)
- [x] TUI-345 canonical `shell.exec` `(session_id:str, command:str, profile?:str|null) -> {stdout:str, stderr:str, code:int}` Ink `!cmd` / `{!cmd}` on the shared owner: one safe command for a local session, in its frozen launch cwd… (gateway/session_shell.py:23; tui_gateway/contracts/tools_commands.py:181) (hermes.rpc test "a command of the user runs in the folder of their session, behind the gate")
- [ ] TUI-346 canonical `worker.adopt` `(profile_id:str, session_id:str, execution_id:str, generation:int, pid:int, birth:num, secret:str) -> {execution_id:str, session_id:str, kind:str, owner_epoch:int, generation:int, status:str, last_sequence:int, dispatch_receipts:bool, publish_excluded_tail_ids?:bool, compaction_prompt?:bool, turn_clock?:bool, compression_count?:bool, …open}` Adopt a registered execution after verifying the live producer claim. (gateway/session_controls.py:441; tui_gateway/contracts/canonical.py:775)
- [ ] TUI-347 canonical `worker.persist` `(profile_id:str, session_id:str, execution_id:str, generation:int, pid:int, birth:num, secret:str, epoch:int, sequence:int, operation:str, payload:object) -> {open}` Sequence-fenced typed persistence write from an adopted worker. (gateway/session_controls.py:442; tui_gateway/contracts/canonical.py:790)
- [ ] TUI-348 canonical `worker.register` `(profile_id:str, session_id:str, execution_id:str, generation:int, pid:int, birth:num, secret:str, kind:str) -> {execution_id:str, session_id:str, kind:str, owner_epoch:int, generation:int, status:str, last_sequence:int, …open}` Register a compute worker execution on an idle session. (gateway/session_controls.py:441; tui_gateway/contracts/canonical.py:773)
- [ ] TUI-349 canonical namespace `plugin.{plugin_id}.{name}`: open params, result is the plugin handler's JSON; gated on `plugin-rpc-v1` in `runtime.describe`; with the capability, -32601 means that plugin method is not loaded (tui_gateway/AGENTS.md:103; apps/shared/src/gateway-contract.openrpc.json)

### 3.3 Server -> client requests (22)

The server sends a JSON-RPC request with id `srq-<hex>`; the client answers with a response frame carrying the same id (tui_gateway/server_requests.py:1).

- [ ] TUI-350 request `approval` `(session_id:str, request_id:str, command?:str, description?:str, choices?:once|session|always|deny[], allow_permanent?:bool|null, allow_session?:bool|null, smart_denied?:bool|null, tool_name?:str|null, gateway_session_id?:str|null, kind?:command|access|network|schedule|schedule_edit|spend|null, path?:str|null, access?:read|read_write|null, host?:str|null, label?:str|null, risk?:str|null, jobs?:ApprovalJob[]|null, runs_on?:str|null, boundary?:ApprovalBoundary|null, why?:str|null, rule_proposal?:RuleProposal|null, effect?:ApprovalEffect|null, file_diff?:ApprovalFileDiff|null, …open) -> {choice:once|session|always|deny, all?:bool|null, reason?:str|null, include?:int[]|null}` A dangerous command, or a sandbox's folder or site request, awaits the user's decision. (tui_gateway/contracts/server_requests.py:281; tui_gateway/server_requests.py:1)
- [ ] TUI-351 request `clarify` `(session_id:str, questions:ClarifyQuestion[], answers?:map<str|null>|null, owner?:str|null) -> {answers?:map<str|null>|null, outcome?:submitted|timed_out|cancelled|null}` The clarify tool: ask the user 1-5 questions. (tui_gateway/contracts/server_requests.py:63; tui_gateway/server_requests.py:1)
- [ ] TUI-352 request `device.authorize` `(session_id:str, device_id:str, profile?:str|null, tool:str, summary:str, detail?:str|null, tool_call_id?:str|null) -> {grant?:str|null, scope?:once|session|null, expires_in_s?:int|null, denied?:bool|null, reason?:str|null}` Ask (or, with Always allow, grant at once) before a tool call acts on the user's computer. (tui_gateway/contracts/server_requests.py:576; tui_gateway/server_requests.py:1)
- [ ] TUI-353 request `device.cancel` `(session_id:str, device_id:str, profile?:str|null, exec_id:str) -> {cancelled:bool}` Kill a running device.exec (its whole process tree). (tui_gateway/contracts/server_requests.py:580; tui_gateway/server_requests.py:1)
- [ ] TUI-354 request `device.exec` `(session_id:str, device_id:str, profile?:str|null, exec_id:str, grant:str, command:str, login?:bool, timeout_s?:int=180, stdin?:str|null, cwd?:str|null) -> {output:str, exit_code:int, truncated?:bool}` Run one shell script on the user's computer under a grant device.authorize minted. (tui_gateway/contracts/server_requests.py:578; tui_gateway/server_requests.py:1)
- [ ] TUI-355 request `device.release` `(session_id:str, device_id:str, profile?:str|null, grant:str) -> {released?:bool=true}` Drop a once-grant when its tool call ends. (tui_gateway/contracts/server_requests.py:582; tui_gateway/server_requests.py:1)
- [ ] TUI-356 request `display.install.sudo` `(session_id:str, profile_key:str) -> {value:str}` Masked sudo password for the Bot Screen package install; app-level (empty session). (tui_gateway/contracts/display.py:167; tui_gateway/server_requests.py:1)
- [ ] TUI-357 request `plugin.request` `(session_id:str, plugin:str, name:str, payload?:None) -> {ok:bool, value?:None, error?:str|null}` A plugin's Python half asks the desktop half of the same plugin (ctx.onRequest). (tui_gateway/contracts/server_requests.py:498; tui_gateway/server_requests.py:1)
- [ ] TUI-358 request `preview.act` `(session_id:str, action:str, ref?:str|null, selector?:str|null, text?:str|null, key?:str|null, submit?:bool|null, full?:bool|null, to?:str|null, amount?:int|null, max?:int|null, allow_shortcut?:bool|null, room_id?:str|null, profile?:str|null, vault?:PreviewVaultOperation|null) -> {value:str}` Click / type / scroll / annotate inside the in-app browser preview. (tui_gateway/contracts/server_requests.py:403; tui_gateway/server_requests.py:1)
- [ ] TUI-359 request `preview.read` `(session_id:str, start?:int|null, count?:int|null, room_id?:str|null, profile?:str|null) -> {value:str}` Read the in-app browser preview's text (JSON text answer). (tui_gateway/contracts/server_requests.py:352; tui_gateway/server_requests.py:1)
- [ ] TUI-360 request `preview.tab` `(session_id:str, action:open|close|claim, room_id:str, profile:str, cwd?:str, url?:str, label?:str) -> {value:str}` Open or close a preview tab in the window showing the member's group chat (JSON text answer). (tui_gateway/contracts/server_requests.py:369; tui_gateway/server_requests.py:1)
- [ ] TUI-361 request `secret` `(session_id:str, env_var:str, prompt:str, metadata?:object|null) -> {value:str}` Masked value for a named env var (skills / setup flows). (tui_gateway/contracts/server_requests.py:308; tui_gateway/server_requests.py:1)
- [ ] TUI-362 request `setup_beat` `(session_id:str, beat:name|theme|layout|connectors|plugins|tour|build, question?:str|null, tool_call_id?:str|null, card:SetupNameCard|SetupThemeCard|SetupOptionsCard|SetupConnectorsCard|SetupPluginsCard) -> {answer?:SetupNameAnswer|SetupThemeAnswer|SetupLayoutAnswer|SetupConnectorsAnswer|SetupPluginsAnswer|SetupTourAnswer|SetupBuildAnswer|null, said?:str|null, wrote_instead?:bool}` The onboarding chat's card for one beat; blocks setup_beat until answered (300 s). (tui_gateway/contracts/server_requests.py:163; tui_gateway/server_requests.py:1)
- [ ] TUI-363 request `sudo` `(session_id:str, command?:str) -> {value:str}` Masked sudo password for the terminal tool. (tui_gateway/contracts/server_requests.py:298; tui_gateway/server_requests.py:1)
- [ ] TUI-364 request `terminal.read` `(session_id:str, start?:int|null, count?:int|null, room_id?:str|null, profile?:str|null) -> {value:str}` Read the visible in-app terminal buffer (JSON text answer). (tui_gateway/contracts/server_requests.py:350; tui_gateway/server_requests.py:1)
- [ ] TUI-365 request `theme.apply` `(session_id:str, accent?:str|null, mode?:light|dark|system|null, layout?:str|null) -> {value:str}` Apply set_theme values in the window showing the session (JSON text answer). (tui_gateway/contracts/server_requests.py:473; tui_gateway/server_requests.py:1)
- [ ] TUI-366 request `theme.pick` `(session_id:str, picker:accent|layout) -> {picked?:ThemeValues|null, said?:str|null, cancelled?:bool|null}` Show an accent or layout picker card in the chat and wait for the pick. (tui_gateway/contracts/server_requests.py:475; tui_gateway/server_requests.py:1)
- [ ] TUI-367 request `tour` `(session_id:str, action:str, surface?:str|null, selector?:str|null, title?:str|null, text?:str|null, side?:str|null, steps?:TourStep[]|null, step_index?:int|null, preset?:quick|full|null) -> {value:str}` Drive a guided tour highlight in the desktop renderer. (tui_gateway/contracts/server_requests.py:429; tui_gateway/server_requests.py:1)
- [ ] TUI-368 request `vault.code` `(session_id:str, site?:str|null, hint?:str|null) -> {value:str}` A one-time / 2FA code the user reads from their device. (tui_gateway/contracts/server_requests.py:335; tui_gateway/server_requests.py:1)
- [ ] TUI-369 request `vault.save_login` `(session_id:str, origin:str, site:str) -> {value:str}` Save a login for a site the agent is about to fill; the answer is JSON {identifier, password}. (tui_gateway/contracts/server_requests.py:326; tui_gateway/server_requests.py:1)
- [ ] TUI-370 request `vault.unlock_prompt` `(session_id:str, backend:str, display_name:str) -> {value:str}` Master password to unlock an external password manager for this session. (tui_gateway/contracts/server_requests.py:317; tui_gateway/server_requests.py:1)
- [ ] TUI-371 request `window.read` `(session_id:str) -> {value:str}` Enumerate the native window below the app (JSON text answer). (tui_gateway/contracts/server_requests.py:371; tui_gateway/server_requests.py:1)

### 3.4 Server -> client events (86)

Frame: `{"jsonrpc":"2.0","method":"event","params":{"type":<name>,"session_id":<sid>,"payload":{...}, ...}}`.

- [ ] TUI-372 event `agent.print` `{text:str}` A status line the agent printed during a local viewer's turn. (gateway/local_viewer_events.py:44; tui_gateway/contracts/events.py:481)
- [ ] TUI-373 event `agent.terminal.output` `{process_id:str, chunk:str}` Output chunk from an agent-owned background process. (tui_gateway/event_replay.py:115; tui_gateway/contracts/events.py:868)
- [ ] TUI-374 event `approval.cancelled` `{session_id:str, stored_session_id:str, reason:str, cancelled_count:int, request_ids:str[]}` Pending gateway approvals were dropped by interrupt/reap/teardown; the wait resolved as deny (not a user refusal). (tui_gateway/session_lifecycle.py:666; tui_gateway/contracts/events.py:669)
- [ ] TUI-375 event `background.complete` `{task_id:str, text:str, question?:str|null}` A /background side agent finished. (tui_gateway/methods_prompt.py:1429; tui_gateway/contracts/events.py:702)
- [ ] TUI-376 event `billing.step_up.verification` `{verification_url:str, user_code:str}` Device-flow URL + code for the billing scope step-up; the client opens the browser. (tui_gateway/methods_session.py:1821; tui_gateway/contracts/events.py:687)
- [ ] TUI-377 event `bot_relay.outbox.pending` `{open}` A bot-relay outbox envelope is queued; drain it. (tui_gateway/change_watcher.py:1011; tui_gateway/contracts/events.py:1011)
- [ ] TUI-378 event `browser.progress` `{message:str, level:str}` Browser (CDP) connect / install progress line. (tui_gateway/methods_browser.py:110; tui_gateway/contracts/events.py:879)
- [ ] TUI-379 event `btw.complete` `{task_id:str, text:str, question?:str|null}` A /btw side question was answered. (tui_gateway/methods_prompt.py:1455; tui_gateway/contracts/events.py:703)
- [ ] TUI-380 event `connection.request` `{op_id:str, seq:int, deadline_at:num, timeout_seconds:num, targets:ConnectionOperationTarget[], tool_call_id?:str|null, display?:ConnectionDisplay|null}` A connection operation opened on this session; the desktop renders its card. (tui_gateway/agent_callbacks.py:195; tui_gateway/contracts/connectors_operation.py:226)
- [ ] TUI-381 event `connection.update` `{op_id:str, seq:int, deadline_at:num, settled:bool, settled_at?:num|null, settled_by?:all_resolved|continue|deadline|interrupt|null, targets:ConnectionOperationTarget[], owner:SessionOwner|AccountOwner, target?:str|null, from?:pending|initiated|connected|skipped|failed|expired|not_connected|null, to?:pending|initiated|connected|skipped|failed|expired|not_connected|null, actor?:user|backend_watcher|clock|null, detail?:str|null}` One transition or the settlement of an open connection operation. (tui_gateway/methods_connectors.py:436; tui_gateway/contracts/connectors_operation.py:253)
- [ ] TUI-382 event `cron.changed` `{open}` cron/jobs.json moved; refetch the cron list. (tui_gateway/change_watcher.py:998; tui_gateway/contracts/events.py:1000)
- [ ] TUI-383 event `display.install.done` `{profile_key:str, code:int, status:DisplayStatus}` The install ended (0 ok, -1 cancelled, -2 no sudo: the command to run by hand was streamed). (tui_gateway/methods_display.py:230; tui_gateway/contracts/display.py:204)
- [ ] TUI-384 event `display.install.log` `{profile_key:str, line:str}` One line of package-manager output. (tui_gateway/methods_display.py:216; tui_gateway/contracts/display.py:195)
- [ ] TUI-385 event `display.lease` `{profile_key:str, lease:DisplayLease}` The takeover lease changed hands; every client repaints. (tui_gateway/methods_display.py:45; tui_gateway/contracts/display.py:187)
- [ ] TUI-386 event `display.status` `{profile:str, supported:bool, installed:bool, missing:str[], running:bool, pid?:int|null, display?:str|null, socket?:str|null, geometry:str, install_command?:str|null, browser?:str|null, blocker?:str|null, memory_available_mb?:int|null, memory_limit_mb?:int|null, placement?:str="gateway", image_switch?:DisplayImageSwitch|null, lease:DisplayLease, profile_key:str}` This profile's screen started or stopped (also for transitions made outside hermes serve). (tui_gateway/methods_display.py:50; tui_gateway/contracts/display.py:178)
- [ ] TUI-387 event `error` `{message:str, code?:str|null, error_surface?:ErrorSurface|null}` A session-level failure outside a turn (agent init, model switch, compression, resume). (tui_gateway/agent_callbacks.py:533; tui_gateway/contracts/events.py:154)
- [ ] TUI-388 event `free_tier.challenge` `{type:"browser", url:str, required:bool, expires_in:int, message:str, attempt?:int, …open}` The account service wants a browser challenge cleared before the free-tier token exchange (broadcast); the desktop loads `url`… (hermes_cli/anon_challenge.py:53; tui_gateway/contracts/events.py:141)
- [ ] TUI-389 event `gateway.ready` `{skin:SkinPayload, change_events:bool, replay_epoch:str, heartbeat?:bool|null, session_authority?:bool|null, reply_surface?:bool|null, hud_origin?:bool|null, observe_computer?:bool|null, automatic_turns?:bool|null, skin_etag?:str, skin_profile?:str|null, profile_skins?:map<SkinPayload>|null, resumed_handshake?:bool|null, replay_paging?:bool|null}` First frame of a connection: the resolved skin, the change-event capability and the replay epoch. (tui_gateway/entry.py:374; tui_gateway/contracts/events.py:95) (hermes.rpc test “names and wrong calls are refused the way upstream refuses them”) (audit: skin and change_events fields in gateway.ready untested)
- [ ] TUI-390 event `groups.changed` `{room_ids?:str[]|null, broadcast_id?:str|null, …open}` A Group Chat log, task or live status moved; an open room re-reads its log delta and groups.state. (tui_gateway/change_watcher.py:1014; tui_gateway/contracts/events.py:1028)
- [ ] TUI-391 event `message.complete` `{text?:str|any, usage?:Usage|null, status?:complete|error|interrupted|null, reasoning?:str|null, warning?:str|null, response_previewed?:bool|null, response_reused?:bool|null, response_transformed?:bool|null, billing?:BillingBlock|null, failure_reason?:str|null, rendered?:str|null, error?:str|null, recoverable?:bool|null, error_surface?:ErrorSurface|null, partial?:bool|null, persisted_turn?:PersistedTurn|null, paused?:bool|null, unsaved?:str|null, silent?:bool|null, runtime_footer?:str|null}` The turn ended: final text, usage and outcome. (tui_gateway/agent_callbacks.py:99; tui_gateway/contracts/events.py:370) (hermes.rpc test “a session streams a turn to its client”) (audit: usage field in message.complete untested)
- [ ] TUI-392 event `message.delta` `{text:str|null, rendered?:str|null, verbose?:bool|null, turn_id?:str|null, segment?:int|null, offset?:int|null}` One streamed chunk of the assistant reply (null text: segment boundary). (tui_gateway/agent_callbacks.py:31; tui_gateway/contracts/events.py:223) (hermes.rpc test “a session streams a turn to its client”) (audit: no test asserts any message.delta event)
- [ ] TUI-393 event `message.interim` `{text:str, already_streamed:bool, turn_id?:str|null, segment?:int|null}` Interim assistant commentary (text beside tool calls) sealed as its own segment. (tui_gateway/agent_callbacks.py:206; tui_gateway/contracts/events.py:243)
- [ ] TUI-394 event `message.reaction` `{row_id:int, reactions:MessageReaction[], role:str}` The agent reacted to a message; paint it live. (tools/desktop_ui.py:29; tui_gateway/contracts/events.py:854)
- [x] TUI-395 event `message.start` `{display_kind?:str|null, display_text?:str|null, notification_category?:str|null, text?:str|null, turn_id?:str|null, user_text?:str|null, user_attachment_refs?:str[]|null, user_submission_id?:str|null, user_prompt_deferred?:bool|null, user_prompt_batch?:bool|null}` A turn began streaming; carries either an automation card or public human prompt fields for peer viewers. (tui_gateway/agent_callbacks.py:65; tui_gateway/contracts/events.py:196) (hermes.rpc test “a session streams a turn to its client”)
- [ ] TUI-396 event `moa.aggregating` `{aggregator:str}` The MoA aggregator started. (tui_gateway/tool_progress.py:519; tui_gateway/contracts/events.py:812)
- [ ] TUI-397 event `moa.phase` `{phase:str, refs_done?:int|null, refs_total?:int|null, aggregator?:str|null}` MoA phase transition (currently only `aggregator`). (tui_gateway/tool_progress.py:446; tui_gateway/contracts/events.py:814)
- [ ] TUI-398 event `moa.progress` `{label:str, refs_done:int, refs_total:int}` MoA reference fan-out progress (n/total). (tui_gateway/tool_progress.py:432; tui_gateway/contracts/events.py:813)
- [ ] TUI-399 event `moa.reference` `{label:str, text:str, index?:int|null, count?:int|null}` One MoA reference model's output. (tui_gateway/tool_progress.py:424; tui_gateway/contracts/events.py:811)
- [ ] TUI-400 event `model_catalog.changed` `{open}` A profile's cached model catalog manifest was replaced; an open model picker re-reads model.options. (tui_gateway/change_watcher.py:1009; tui_gateway/contracts/events.py:1012)
- [ ] TUI-401 event `notice` `{message:str}` Informational one-liner for the session (capabilities refreshed). (tui_gateway/methods_session_control.py:437; tui_gateway/contracts/events.py:163)
- [ ] TUI-402 event `notification.clear` `{key:str, scope?:session|account|null}` Withdraw the notice with this key. (tui_gateway/agent_callbacks.py:183; tui_gateway/contracts/events.py:600)
- [ ] TUI-403 event `notification.show` `{text:str, level:str, kind:str, ttl_ms?:int|null, key?:str|null, id?:str|null, detail?:str|null}` Show / replace a keyed out-of-band notice (toast or status bar). (tui_gateway/agent_callbacks.py:145; tui_gateway/contracts/events.py:599)
- [ ] TUI-404 event `onboarding.ended` `{run_id:str, stored_session_id:str, outcome:done|skipped|replaced|deleted}` A first-run onboarding run ended; sent to every connected window. (tui_gateway/methods_onboarding.py:386; tui_gateway/contracts/events.py:135)
- [ ] TUI-405 event `pairing.changed` `{open}` Pairing state moved; refetch pairing. (tui_gateway/change_watcher.py:1006; tui_gateway/contracts/events.py:1008)
- [ ] TUI-406 event `pane.reveal` `{pane:str, …open}` Focus / reveal a named desktop pane. (tools/focus_pane_tool.py:20; tui_gateway/contracts/events.py:843)
- [ ] TUI-407 event `pet.changed` `{enabled:bool, slug?:str|null, displayName?:str|null, scale?:num|null, spritesheetRevision?:str|null, …open}` The active pet / its spritesheet changed (watcher). (tui_gateway/change_watcher.py:997; tui_gateway/contracts/events.py:955)
- [ ] TUI-408 event `pet.generate.progress` `{token:str, count:int, index?:int|null, dataUri?:str|null, …open}` Pet base-draft generation progress. (tui_gateway/methods_session.py:1629; tui_gateway/contracts/events.py:956)
- [ ] TUI-409 event `pet.hatch.progress` `{event:str, detail?:str|null, state?:str|null, done?:str|null, total?:str|null, …open}` Pet hatch (row drawing) progress. (tui_gateway/methods_session.py:1683; tui_gateway/contracts/events.py:957)
- [ ] TUI-410 event `platforms.changed` `{open}` gateway_state.json moved; refetch platform status. (tui_gateway/change_watcher.py:1003; tui_gateway/contracts/events.py:1003)
- [ ] TUI-411 event `plugin.card` `{plugin_id:str, card_id:str, text:str, directive?:PluginCardDirectivePayload|null}` A plugin posted a card into the session (a note, no model turn). (gateway/session_completion_notes.py:181; tui_gateway/contracts/events.py:470)
- [ ] TUI-412 event `plugins.changed` `{open}` An installed plugin's own page (its desktop half) was added, replaced or removed; refresh the app's copy. (tui_gateway/change_watcher.py:1004; tui_gateway/contracts/events.py:1004)
- [ ] TUI-413 event `preview.close` `{url?:str}` Close the preview pane or one tab. (gateway/room_windows.py:102; tui_gateway/contracts/events.py:834)
- [ ] TUI-414 event `preview.open` `{url:str, label?:str}` Open a URL / file in the desktop preview pane. (gateway/room_windows.py:102; tui_gateway/contracts/events.py:833)
- [ ] TUI-415 event `preview.restart.complete` `{task_id:str, text:str, question?:str|null}` The hidden preview-restart agent finished. (tui_gateway/methods_prompt.py:1501; tui_gateway/contracts/events.py:704)
- [ ] TUI-416 event `preview.restart.progress` `{task_id:str, text:str, level?:str|null}` Progress line from the preview-restart agent. (tui_gateway/agent_callbacks.py:541; tui_gateway/contracts/events.py:727)
- [ ] TUI-417 event `projects.changed` `{profiles?:str[]|null, profile_seqs?:map<int>|null, full_refresh?:bool|null, broadcast_id?:str|null, …open}` projects.db moved; names affected profile(s) (empty {} = legacy full refresh). (tui_gateway/change_watcher.py:1005; tui_gateway/contracts/events.py:1006)
- [ ] TUI-418 event `prompt.suggestion` `{text:str, turn_id:str}` Ghost text for an empty composer after a finished turn; accepting it fills the draft, never sends. (gateway/session_events.py:39; tui_gateway/contracts/events.py:715)
- [ ] TUI-419 event `provider.auth.changed` `{provider:str, provider_label:str, status:healthy|stale|absent, cli_command:str, checked_at:num, reason?:str|null, detail?:str|null, profile?:str|null}` An OAuth provider's auth health changed (stale, refreshing, or restored to healthy). (tui_gateway/methods_provider_auth.py:107; tui_gateway/contracts/events.py:1030)
- [ ] TUI-420 event `reaction` `{kind:str}` Affection reaction detected in the user's message (hearts etc.). (tui_gateway/agent_callbacks.py:177; tui_gateway/contracts/events.py:444)
- [ ] TUI-421 event `reasoning.available` `{text:str, rendered?:str|null, verbose?:bool|null}` A completed reasoning block (non-streaming providers). (tui_gateway/tool_progress.py:412; tui_gateway/contracts/events.py:229)
- [ ] TUI-422 event `reasoning.delta` `{text:str, rendered?:str|null, verbose?:bool|null}` One streamed chunk of the model's reasoning. (tui_gateway/agent_callbacks.py:31; tui_gateway/contracts/events.py:224)
- [ ] TUI-423 event `reasoning.started` `{}` The model opened a thinking block; its text may come much later, in one piece, or never. (tui_gateway/agent_factory.py:712; tui_gateway/contracts/events.py:225)
- [ ] TUI-424 event `request.cancel` `{id:str, method:str, reason:str}` The backend withdrew an open server→client request; clear the matching card only. (tui_gateway/compute_host_bridge.py:173; tui_gateway/contracts/server_requests.py:603)
- [ ] TUI-425 event `review.summary` `{text:str}` Background review of the last turn finished. (tui_gateway/session_registry.py:136; tui_gateway/contracts/events.py:453)
- [ ] TUI-426 event `session.control.update` `{control:SessionControlSnapshot}` Persisted goal / loop / heartbeat state changed. (tui_gateway/methods_session_control.py:254; tui_gateway/contracts/events.py:677)
- [ ] TUI-427 event `session.info` `{model?:str, provider?:str, reasoning_effort?:str, reasoning_effort_wire?:str, service_tier?:str, fast?:bool, yolo?:bool, approval_mode?:str="manual", tools?:map<str[]>, skills?:map<str[]>, cwd?:str, branch?:str|null, project?:ProjectRef|null, terminal_backend?:str, personality?:str, running?:bool, turn_started_at?:num|null, title?:str, stored_session_id?:str, desktop_contract?:int|str|null, version?:str, release_date?:str, update_behind?:any|null, update_command?:str, usage?:Usage|null, profile_name?:str|null, mcp_servers?:McpServerStatus[], system_prompt?:str|null, credential_warning?:str|null, lazy?:bool|null, …open}` Live session settings snapshot (`server._session_info`); also the `info` of create/resume/activate. (tui_gateway/agent_callbacks.py:236; tui_gateway/contracts/events.py:620)
- [ ] TUI-428 event `session.reclaimed` `{session_id:str, stored_session_id:str, reason:str}` The backend reclaimed a live session out from under its clients. (tui_gateway/session_lifecycle.py:636; tui_gateway/contracts/events.py:650)
- [ ] TUI-429 event `session.resume_progress` `{phase:str, status:loading|complete|failed, message_count?:int|null, message?:str|null}` Deferred resume hydration progress. (tui_gateway/session_registry.py:666; tui_gateway/contracts/events.py:639)
- [ ] TUI-430 event `session.title` `{session_id:str, title:str}` Auto-titling renamed the session (`session_id` is the stored key). (tui_gateway/methods_session.py:1103; tui_gateway/contracts/events.py:435)
- [ ] TUI-431 event `session.usage` `{usage?:Usage|null, input_tokens?:int|null, output_tokens?:int|null, cache_read_tokens?:int|null, cache_write_tokens?:int|null, prompt_tokens?:int|null, completion_tokens?:int|null, total_tokens?:int|null, reasoning_tokens?:int|null, api_calls?:int|null, last_prompt_tokens?:int|null, context_tokens?:int|null, context_length?:int|null, config_context_length?:int|null, context_source?:str|null, compression_count?:int|null, avg_latency_s?:num|null, tokens_per_s?:num|null, last_turn_tokens?:int|null, rate_limit?:object|null, active_subagents?:int|null, model?:str|null, provider?:str|null, fallback_model?:str|null, plan_gauge?:PlanGauge|null, prompt_cache_warm_until?:num|null, prompt_cache_miss?:PromptCacheMiss|null}` Mid-turn usage tick; message.complete carries the authoritative final usage. (tui_gateway/methods_session.py:1336; tui_gateway/contracts/events.py:425)
- [ ] TUI-432 event `sessions.changed` `{profiles?:str[]|null, changes?:ProfileSessionsChangePayload[]|null, full_refresh?:bool|null, broadcast_id?:str|null, …open}` state.db moved; names affected profile(s) and changed chat ids (empty {} = legacy full refresh). (tui_gateway/change_notice_log.py:49; tui_gateway/contracts/events.py:1001)
- [ ] TUI-433 event `setup.ready` `{provider_configured:bool, inference_provider:str, free_tier_account:bool, free_tier_route:bool, has_identity:bool, other_providers:bool, error?:str, error_code?:str|null, retryable?:bool|null, retry_after?:int|null, finished_at:num, …open}` The free-tier bootstrap finished (broadcast); the desktop's setup gate reads the record. (hermes_cli/free_tier_bootstrap.py:26; tui_gateway/contracts/events.py:137)
- [ ] TUI-434 event `skills.changed` `{open}` A skill root moved (installed/removed elsewhere); refetch commands.catalog from the gateway. (tui_gateway/change_watcher.py:1007; tui_gateway/contracts/events.py:1009)
- [ ] TUI-435 event `skin.changed` `{name?:str, description?:str, colors?:map<str>, light_colors?:map<str>, dark_colors?:map<str>, branding?:map<str>, banner_logo?:str, banner_hero?:str, tool_prefix?:str, help_header?:str, profile?:str|null, …open}` The active skin moved (name switch or live colour edit); repaint from this palette. (tui_gateway/change_watcher.py:266; tui_gateway/contracts/events.py:97)
- [ ] TUI-436 event `status.update` `{kind:str, text:str, outcome?:compacted|deferred|skipped|failed|null}` Transient status line (kind: status, lifecycle, compacting, goal, loop, heartbeat, process, …). (tui_gateway/prompt_turn.py:523; tui_gateway/contracts/events.py:384)
- [ ] TUI-437 event `subagent.complete` `{goal:str, task_count:int, task_index:int, subagent_id?:str|null, parent_id?:str|null, child_session_id?:str|null, delegation_id?:str|null, depth?:int|null, model?:str|null, tool_count?:int|null, toolsets?:str[]|null, input_tokens?:int|null, output_tokens?:int|null, reasoning_tokens?:int|null, api_calls?:int|null, files_read?:str[]|null, files_written?:str[]|null, output_tail?:SubagentOutputTailEntry[]|null, tool_name?:str|null, text?:str|null, status?:queued|running|completed|failed|error|timeout|interrupted|null, summary?:str|null, duration_seconds?:num|null, tool_preview?:str|null}` A child finished (status + observability rollup). (tui_gateway/agent_callbacks.py:47; tui_gateway/contracts/events.py:772)
- [ ] TUI-438 event `subagent.progress` `{same payload as subagent.complete}` Batched tool-name progress from a child. (agent/subagents/progress.py:400; tui_gateway/contracts/events.py:772)
- [ ] TUI-439 event `subagent.spawn_requested` `{same payload as subagent.complete}` delegate_task accepted a child goal (before the child starts). (gateway/local_viewer_events.py:111; tui_gateway/contracts/events.py:772)
- [ ] TUI-440 event `subagent.start` `{same payload as subagent.complete}` A delegated child started running. (tui_gateway/agent_callbacks.py:32; tui_gateway/contracts/events.py:772)
- [ ] TUI-441 event `subagent.thinking` `{same payload as subagent.complete}` A child's reasoning chunk. (tui_gateway/agent_callbacks.py:31; tui_gateway/contracts/events.py:772)
- [ ] TUI-442 event `subagent.tool` `{same payload as subagent.complete}` A child called a tool. (tui_gateway/agent_callbacks.py:74; tui_gateway/contracts/events.py:772)
- [ ] TUI-443 event `terminal.close` `{process_id:str}` An agent-owned background process closed. (tui_gateway/session_notifications.py:1370; tui_gateway/contracts/events.py:869)
- [ ] TUI-444 event `thinking.delta` `{text:str, rendered?:str|null, verbose?:bool|null}` Legacy thinking-text chunk (thinking_callback). (tui_gateway/agent_callbacks.py:138; tui_gateway/contracts/events.py:230)
- [ ] TUI-445 event `tip.show` `{selector:str, text:str, title?:str|null, side?:str|null}` Point at a desktop element with a one-line tip bubble. (tools/tip_tool.py:28; tui_gateway/contracts/events.py:612)
- [ ] TUI-446 event `todo.updated` `{todos:any[], revision:int}` Full todo snapshot after a todo tool ran. (tui_gateway/tool_progress.py:381; tui_gateway/contracts/events.py:568)
- [ ] TUI-447 event `tool.complete` `{tool_id:str, name:str, args?:object|null, duration_s?:num|null, result?:None, summary?:str|null, result_text?:str|null, inline_diff?:str|null, todos?:any[]|null, revision?:int|null, labels?:ToolLabel[]|null, image_path?:str|null}` A tool call finished: parsed result, summary, optional diff / todo snapshot. (tui_gateway/agent_callbacks.py:80; tui_gateway/contracts/events.py:521)
- [ ] TUI-448 event `tool.generating` `{name:str}` The model is emitting a tool call's arguments. (tui_gateway/agent_callbacks.py:174; tui_gateway/contracts/events.py:530)
- [ ] TUI-449 event `tool.output_risk` `{tool_id:str, name:str, risk:str, findings:str[], redacted:bool}` Tool output was classified as risky (prompt-injection / secret findings). (tui_gateway/hosted_room_member_activity.py:136; tui_gateway/contracts/events.py:543)
- [ ] TUI-450 event `tool.progress` `{tool_id:str, name:str, progress:num, total?:num|null, percent?:int|null, message?:str|null}` Live progress of a running tool call (MCP notifications/progress). (tui_gateway/tool_progress.py:396; tui_gateway/contracts/events.py:558)
- [ ] TUI-451 event `tool.start` `{tool_id:str, name:str, context?:str|null, args?:object|null, args_text?:str|null, preview?:str|null, labels?:ToolLabel[]|null}` A tool call began (stable id + full args). (tui_gateway/agent_callbacks.py:91; tui_gateway/contracts/events.py:501)
- [ ] TUI-452 event `turn.finishing` `{}` The model has answered; only end-of-turn work (hooks, saving) remains. The turn still ends at message.complete. (tui_gateway/agent_factory.py:713; tui_gateway/contracts/events.py:227)
- [ ] TUI-453 event `voice.interrupted` `{}` Barge-in: the spoken interjection interrupted the turn; no payload. (tui_gateway/methods_voice_listener.py:222; tui_gateway/contracts/events.py:885)
- [ ] TUI-454 event `voice.partial` `{text:str}` Live STT text so far while the user is still speaking. (tui_gateway/methods_voice.py:815; tui_gateway/contracts/events.py:918)
- [ ] TUI-455 event `voice.status` `{state:str}` Voice recorder state changed. (tui_gateway/methods_voice.py:748; tui_gateway/contracts/events.py:917)
- [ ] TUI-456 event `voice.transcript` `{text?:str|null, stop_phrase?:bool|null, typed?:bool|null, no_speech_limit?:bool|null}` A voice capture produced text (or a stop phrase / silence limit). (tui_gateway/methods_prompt.py:269; tui_gateway/contracts/events.py:919)
- [ ] TUI-457 event `wake.detected` `{phrase:str, profile?:str|null, start_new_session:bool}` A wake phrase fired. (tui_gateway/methods_voice.py:415; tui_gateway/contracts/events.py:920)

### 3.5 Ink slash commands (handled or routed by the client)

Command names treat `_` and `-` as one character and are case-insensitive (ui-tui/src/app/slash/registry.ts:19). Reply texts live in
`ui-tui/src/i18n/en/slashCmd/{core,session,ops}.ts` and must be ported verbatim. Paths below are under `ui-tui/src/app/slash/`.

- [ ] TUI-458 `/help` pages the gateway catalog categories (only commands this client offers), a skill-command count, a TUI section (`/connectors`, `/verbose details …`, `/verbose details <section> …`, `/fortune`, `/grid-test`, `/dialog-test`) and the hotkey table (ui-tui/src/app/slash/commands/core.ts:105)
- [ ] TUI-459 `/quit`, alias `/exit`, exits; with `HERMES_TUI_DASHBOARD` set it refuses with a "use /new" message (ui-tui/src/app/slash/commands/core.ts:141)
- [ ] TUI-460 `/update` prints "exiting" and after 100 ms exits with code 42, which the launcher turns into `hermes update`; refused in dashboard mode (ui-tui/src/app/slash/commands/core.ts:165)
- [ ] TUI-461 `/mouse [on|off|toggle|wheel|buttons|all]`, alias `/scroll` (also `any`,`full`→all; `click`,`button`→buttons; `scroll`→wheel); bare toggles off↔all; persists `display` pref `mouse` (ui-tui/src/app/slash/commands/core.ts:181)
- [ ] TUI-462 `/clear`, alias `/new [title]`: asks a danger confirm unless `HERMES_TUI_NO_CONFIRM` or `approvals.destructive_slash_confirm` is off; blocked by the busy guard, except `/new` while busy starts a new live session and leaves the old one running (ui-tui/src/app/slash/commands/core.ts:200)
- [ ] TUI-463 `/redraw` forces a full repaint and confirms (ui-tui/src/app/slash/commands/core.ts:245)
- [ ] TUI-464 `/status` pages session status (canonical: `slash.exec status`; legacy: `session.status`) (ui-tui/src/app/slash/commands/core.ts:254)
- [ ] TUI-465 `/title [text]` shows or sets the session title; a queued (pending) title is marked (ui-tui/src/app/slash/commands/core.ts:287)
- [ ] TUI-466 `/timestamps [on|off|status]`, alias `/ts`; writes `config.set timestamps` and repaints immediately (ui-tui/src/app/slash/commands/core.ts:337)
- [ ] TUI-467 `/config` pages the presentation config as indented `key: value` lines (canonical) or the backend's `/config` text (legacy) (ui-tui/src/app/slash/commands/core.ts:368)
- [ ] TUI-468 `/fortune [random|daily|stable|today]`; daily is stable per session id (ui-tui/src/app/slash/commands/core.ts:397; ui-tui/src/content/fortunes.ts:1)
- [ ] TUI-469 `/copy [n]`: copies the mouse selection if any, else the n-th (default last real) assistant answer; uses OSC 52 on SSH/remote shells, else native clipboard with OSC 52 fallback (ui-tui/src/app/slash/commands/core.ts:414)
- [ ] TUI-470 `/paste` attaches the clipboard image; any argument prints usage (ui-tui/src/app/slash/commands/core.ts:485)
- [ ] TUI-471 `/prompt [text]`, alias `/compose`, opens `$EDITOR` seeded with the draft or the text (ui-tui/src/app/slash/commands/core.ts:491)
- [ ] TUI-472 `/terminal-setup [auto|cursor|vscode|windsurf]` writes IDE terminal keybindings and asks to restart the IDE (ui-tui/src/app/slash/commands/core.ts:509; ui-tui/src/lib/terminalSetup.ts:1)
- [ ] TUI-473 `/logs [n]` pages the last n (default 20, max 80) gateway log lines (ui-tui/src/app/slash/commands/core.ts:541)
- [ ] TUI-474 `/history [chars]` pages the on-screen user+assistant transcript, each clipped (default 400, min 80), tool-only turns shown as a tool-call count (ui-tui/src/app/slash/commands/core.ts:552)
- [ ] TUI-475 `/save [json|md|html] [filename] [redact]` renders via `session.export` and writes the file on the client machine (cwd of the session; `HERMES_CWD` for remote); legacy gateway allows only plain json/snapshot via `session.save` (ui-tui/src/app/slash/commands/core.ts:603; ui-tui/src/lib/sessionExport.ts:1)
- [ ] TUI-476 `/statusbar [on|off|top|bottom|toggle]`, alias `/sb`; also `/statusbar battery …` and `/statusbar indicator …` (ui-tui/src/app/slash/commands/core.ts:680)
- [ ] TUI-477 `/statusbar battery [on|off|status]`; status shows a live reading from `system.battery` with ⚡/🔋 (ui-tui/src/app/slash/commands/display.ts:158)
- [ ] TUI-478 `/statusbar indicator [kaomoji|emoji|unicode|ascii]`; bare shows current; applies immediately (ui-tui/src/app/slash/commands/display.ts:198)
- [ ] TUI-479 `/queue [text]`, alias `/q`: bare prints queued count; with text enqueues and previews first 50 chars (ui-tui/src/app/slash/commands/core.ts:711)
- [ ] TUI-480 `/steer text`, alias `/s`: when busy sends `session.steer`; when idle or rejected, queues the text for the next turn (ui-tui/src/app/slash/commands/core.ts:729)
- [ ] TUI-481 `/undo` removes the last exchange (`session.undo`, or the canonical rewind path) and prints the backend's undo hint (ui-tui/src/app/slash/commands/core.ts:765)
- [x] TUI-482 `/rewind` opens the rewind picker (also Esc Esc) (ui-tui/src/app/slash/commands/core.ts:802; ui-tui/src/app/slash/canonicalRewindPicker.ts:1)
- [ ] TUI-483 `/retry` removes the last exchange and resends the last user message (ui-tui/src/app/slash/commands/core.ts:808)
- [ ] TUI-484 `/verbose [off|new|all|verbose]` bare cycles via `config.set verbose`; `/verbose focus|details|density …` delegates to those handlers (ui-tui/src/app/slash/commands/session.ts:701)
- [ ] TUI-485 `/verbose density [on|off|toggle]` toggles compact transcript (ui-tui/src/app/slash/commands/display.ts:51)
- [ ] TUI-486 `/verbose details [hidden|collapsed|expanded|cycle|toggle]` sets all sections; `details <thinking|tools|subagents|activity> <mode|reset|clear|default>` sets one; bare shows mode plus overrides (ui-tui/src/app/slash/commands/display.ts:67; ui-tui/src/domain/details.ts:1)
- [ ] TUI-487 `/verbose focus [on|off|toggle|status]` shows only prompt and final answer (ui-tui/src/app/slash/commands/display.ts:129)
- [ ] TUI-488 `/bg text`, alias `/background`: `prompt.background`, tracks the task id in the status bar `bg` count (ui-tui/src/app/slash/commands/session.ts:122)
- [ ] TUI-489 `/btw text`: `prompt.btw` side question; prints the task id (ui-tui/src/app/slash/commands/session.ts:144)
- [ ] TUI-490 `/model` bare or `--refresh` opens the picker; `--runtime …` goes to `slash.exec`; with a value switches the session model, confirming expensive models, and reports "deferred" mid-turn (ui-tui/src/app/slash/commands/session.ts:164)
- [ ] TUI-491 `/resume [new|<id>]`: bare opens the session switcher; `new` starts a live session keeping the current running (ui-tui/src/app/slash/commands/session.ts:240)
- [ ] TUI-492 `/image <path>` attaches an image, audio or video file (ui-tui/src/app/slash/commands/session.ts:262)
- [ ] TUI-493 `/personality [name]`; a history reset clears the visible transcript (ui-tui/src/app/slash/commands/session.ts:268)
- [ ] TUI-494 `/compress [focus topic]` replaces the transcript with the compressed history and prints headline, token line and note; a stale reply (newer turn/owner) is ignored (ui-tui/src/app/slash/commands/session.ts:302)
- [ ] TUI-495 `/branch [name]`, alias `/fork`: branches and resumes the new session (ui-tui/src/app/slash/commands/session.ts:374)
- [ ] TUI-496 `/voice [on|off|tts|status]` (anything else = status); adopts the returned `record_key` (ui-tui/src/app/slash/commands/session.ts:398; ui-tui/src/app/slash/voiceCommand.ts:1)
- [ ] TUI-497 `/pet [toggle|list|scale <n>|<slug>]`: `list` opens the pet picker; the rest go to `slash.exec` (ui-tui/src/app/slash/commands/session.ts:453)
- [ ] TUI-498 `/theme [auto|light|dark]` persists `theme` and applies only after the write succeeds (ui-tui/src/app/slash/commands/session.ts:479)
- [ ] TUI-499 `/skin [name]` shows or sets the skin (ui-tui/src/app/slash/commands/session.ts:520)
- [ ] TUI-500 `/yolo` toggles per-session approval bypass (ui-tui/src/app/slash/commands/session.ts:544)
- [ ] TUI-501 `/reasoning [level|show|hide|reset] [--global]`; show/hide also expands/hides the thinking section; default scope is session (ui-tui/src/app/slash/commands/session.ts:558)
- [ ] TUI-502 `/fast [normal|fast|ultrafast|status|on|off|toggle]`; sets service tier `priority`/`ultrafast`/none (ui-tui/src/app/slash/commands/session.ts:610)
- [ ] TUI-503 `/busy [queue|steer|interrupt|status]` controls what Enter does while a turn runs (default `interrupt`) (ui-tui/src/app/slash/commands/session.ts:654)
- [ ] TUI-504 `/usage`: Nous balance panel with usage bars (free/low notes), usage-window plan lines, token totals, "no calls" and topup call-to-action only for Nous routes (ui-tui/src/app/slash/commands/session.ts:725; ui-tui/src/app/slash/usagePanel.ts:1)
- [ ] TUI-505 `/stop` interrupts the running turn (canonical) then `process.stop` and reports the killed count (ui-tui/src/app/slash/commands/ops.ts:151)
- [ ] TUI-506 `/reload` reloads `.env` (`reload.env`); `/reload mcp [now|always]` asks consent then reloads; `/reload skills` rescans, pages the report and refreshes the command catalog (ui-tui/src/app/slash/commands/ops.ts:181)
- [ ] TUI-507 `/browser [status|connect [url]|disconnect]`, default CDP url `http://127.0.0.1:9222`, streams `browser.progress` (ui-tui/src/app/slash/commands/ops.ts:216)
- [ ] TUI-508 `/rollback [list|ls|diff <hash>|<hash> [file|--all|--force]]`: numbered 10-char hashes, diff pager, restore report listing first 5 kept/failed paths and trimming the last exchange (ui-tui/src/app/slash/commands/ops.ts:271)
- [ ] TUI-509 `/agents [pause|resume|unpause|status]`, alias `/tasks`: bare opens the spawn-tree overlay (ui-tui/src/app/slash/commands/ops.ts:388)
- [ ] TUI-510 `/journey`, aliases `/learning`, `/memory-graph`: opens the learning-journey overlay (ui-tui/src/app/slash/commands/ops.ts:429)
- [ ] TUI-511 `/replay [N|last|list|load <path>]` replays spawn trees from memory or disk (`spawn_tree.list` limit 30) (ui-tui/src/app/slash/commands/ops.ts:439)
- [x] TUI-512 `/replay-diff <a> <b>` diffs two spawn snapshots by history index (ui-tui/src/app/slash/commands/ops.ts:525)
- [ ] TUI-513 `/skills [list|inspect|search|install|browse [page]]`, bare opens the Skills hub; other subcommands go to `slash.exec` and long output (>180 chars or >2 lines) is paged (ui-tui/src/app/slash/commands/ops.ts:560)
- [ ] TUI-514 `/connectors` opens the connector-accounts overlay (ui-tui/src/app/slash/commands/ops.ts:756)
- [ ] TUI-515 `/plugins` bare opens the Plugins hub; `update` updates all; others go to `slash.exec` (ui-tui/src/app/slash/commands/ops.ts:762; ui-tui/src/app/slash/commands/pluginsUpdateAll.ts:1)
- [ ] TUI-516 `/tools [enable|disable names…]`: listing via backend; enable/disable via `tools.configure` resets visible history; canonical sessions refuse changes as not available (ui-tui/src/app/slash/commands/ops.ts:794)
- [x] TUI-517 `/setup [args]` suspends the UI, runs `hermes setup`, then resumes (ui-tui/src/app/slash/commands/setup.ts:10; ui-tui/src/app/setupHandoff.ts:1)
- [ ] TUI-518 `/wake [on|off|status]` controls the wake-word listener with `persist: true`, surface `tui` (ui-tui/src/app/slash/commands/wake.ts:135)
- [ ] TUI-519 `/billing [topup|upgrade]` opens the balance overlay or plan picker; other words print usage; `/topup`, `/subscription`, `/upgrade` are retired names (ui-tui/src/app/slash/commands/billing.ts:19)
- [ ] TUI-520 `/heapdump` writes heap + diagnostics files (`HERMES_HEAPDUMP_DIR`) (ui-tui/src/app/slash/commands/debug.ts:51)
- [ ] TUI-521 `/mem` shows process memory panel (ui-tui/src/app/slash/commands/debug.ts:109)
- [ ] TUI-522 `/theme-info` shows OSC 11 reply, env overrides, detected mode and key colours (ui-tui/src/app/slash/commands/debug.ts:76)
- [ ] TUI-523 `/widgets-reload` rescans `$HERMES_HOME/tui-widgets` and re-registers user widget apps (ui-tui/src/app/slash/commands/debug.ts:34)
- [ ] TUI-524 widget apps register themselves as slash commands (`/weather`, `/ticker`, `/grid-test`, `/dialog-test`) with the app's own help (ui-tui/src/app/slash/commands/debug.ts:15; ui-tui/src/sdk/apps/index.ts:1)

### 3.6 Slash dispatch and completion flow

- [ ] TUI-525 input counts as a slash command only when it starts with `/` and the first word is not a path (contains no further `/` or `.`) (ui-tui/src/app/useComposerState.ts:100; apps/shared/src/slash-input.ts:1)
- [ ] TUI-526 dispatch order: retired-name notice, local command table, registered widget app, exact catalog spelling, prefix/substring expansion, then `slash.exec` (ui-tui/src/app/createSlashHandler.ts:62)
- [x] TUI-527 retired `density`/`detail`/`details` print "`/x` is now `/verbose …`"; backend `catalog.retired` entries win (ui-tui/src/app/slashOffer.ts:14)
- [x] TUI-528 an unknown name expanding to one command runs it; several print `ambiguous command: a, b, …` (max 6) (ui-tui/src/app/createSlashHandler.ts:118)
- [ ] TUI-529 `slash.exec` reply longer than 180 chars or 2 non-empty lines opens the pager titled with the capitalised name, else a system line; `warning:` is prefixed (ui-tui/src/app/createSlashHandler.ts:152)
- [ ] TUI-530 only refusals 4011/4018 fall back from `slash.exec` to `command.dispatch`; other errors print `error: …` (ui-tui/src/app/createSlashHandler.ts:222)
- [ ] TUI-531 `command.dispatch` result types: `exec`/`plugin` (print output or "(no output)"), `alias` (re-dispatch), `skill` (submit message, show `display`), `send` (notice then submit), `prefill` (put text in composer) (ui-tui/src/app/createSlashHandler.ts:160)
- [ ] TUI-532 a later slash command or session switch makes an earlier reply stale and it is dropped (ui-tui/src/app/createSlashHandler.ts:80)
- [ ] TUI-533 locally-run commands are reported once via `command.observe` on the canonical wire; an `unknown_method` reply disables reporting (ui-tui/src/app/createSlashHandler.ts:35)
- [ ] TUI-534 on the canonical wire completion and `/help` offer a registry command only if Ink handles it or the catalog says `slash_exec` (ui-tui/src/app/slashOffer.ts:33)
- [ ] TUI-535 completion requests are debounced 60 ms; a stale reply for older input is dropped; a failed request shows one "completion unavailable" row with the error as meta (ui-tui/src/hooks/useCompletion.ts:127)
- [ ] TUI-536 input starting with `/` calls `complete.slash` (not for `/model …`); a ` /name` after whitespace completes skills only, replacing just that token (ui-tui/src/hooks/useCompletion.ts:80; apps/shared/src/slash-input.ts:45)
- [ ] TUI-537 a trailing path-like word (`./`, `../`, `~/`, `/`, `@…`, `dir/`, `C:\`, optionally quoted) calls `complete.path` with the session cwd (ui-tui/src/hooks/useCompletion.ts:74)
- [ ] TUI-538 slash ranking tiers: exact 0, prefix 1, substring 2, description exact 3 / prefix 4 / substring 5; ties keep original order (apps/shared/src/slash-score.ts:1; tui_gateway/slash_fuzzy.py:1)
- [ ] TUI-539 bare `@` offers `@diff`, `@staged`, `@file:`, `@folder:`, `@url:`, `@git:`, agent profiles (and `@hermes`) and plugin `@prefix:` providers (tui_gateway/methods_complete.py:28)
- [ ] TUI-540 `@name` (2+ chars, local backend) fuzzy-searches basenames, max 30, folders first within a rank, profiles listed above files; hidden entries only when the query starts with `.` (tui_gateway/methods_complete.py:135)
- [ ] TUI-541 directory listing completion is a case-aware prefix match, max 30, run inside the terminal backend when it is not local (3 s timeout, never falls back to the host tree) (tui_gateway/methods_complete.py:197)
- [ ] TUI-542 fuzzy repo file list is cached 5 s, capped at 20000 files (tui_gateway/methods_complete_helpers.py:15)
- [ ] TUI-543 `paste.collapse` writes `<profile home>/pastes/paste_<n>_<HHMMSS>_<8hex>.txt` and returns `[Pasted text #n: L lines → path]`; empty text is error 4004 (tui_gateway/methods_complete.py:54)
- [ ] TUI-544 `model.save_key` errors 4001/4002/4003/4004/4006 and `model.disconnect` errors 4001/4005/5035 with the upstream texts; stale code after an update answers 5098 (tui_gateway/methods_complete.py:340)

### 3.7 Composer and keybindings

- [ ] TUI-545 Enter submits; Shift+Enter, Ctrl+Enter, Alt+Enter (Cmd on macOS) insert a newline; a bare LF inserts a newline on SSH, WSL, Windows Terminal, Ghostty and macOS (ui-tui/src/components/textInput.tsx:257)
- [x] TUI-546 a line ending in `\` continues: the line moves to a buffer shown above the input and submit joins all lines (ui-tui/src/app/useSubmission.ts:300)
- [x] TUI-547 cursor, selection and deletion move by grapheme cluster (ui-tui/src/components/textInput.tsx:127)
- [x] TUI-548 ↑/↓ move between input lines keeping the column; Shift extends a selection (ui-tui/src/components/textInput.tsx:378)
- [ ] TUI-549 Ctrl+A/E (Cmd on macOS, Ctrl still works) and Home/End go to start/end; Shift extends (ui-tui/src/components/textInput.tsx:900)
- [ ] TUI-550 Ctrl/Alt+←/→ and Meta+B/F jump words; Meta+D deletes the word forward; Ctrl+W and Alt+Backspace delete the word back (ui-tui/src/components/textInput.tsx:334)
- [ ] TUI-551 Ctrl+U / Ctrl+K kill to line start / end and repeat across lines; line-kill modifier with Backspace/Delete does the same (ui-tui/src/components/textInput.tsx:1100)
- [ ] TUI-552 Ctrl+Z undo, Ctrl+Y or Ctrl+Shift+Z redo, 200-entry stack, cleared when the draft is replaced from outside (ui-tui/src/components/textInput.tsx:1000)
- [ ] TUI-553 Cmd+A selects all on macOS; mouse click places the cursor, drag selects, macOS copies the selection on release (ui-tui/src/components/textInput.tsx:1060)
- [x] TUI-554 the placeholder is one of seven hints chosen once per launch; with a draft or a turn running other hints replace it ("Ctrl+C to interrupt…") (ui-tui/src/content/placeholders.ts:1; ui-tui/src/i18n/en/chrome.ts:18)
- [ ] TUI-555 `/command`, `@ref` and `[[paste]]` chips are painted in the accent colour in the composer (ui-tui/src/domain/composerHighlights.ts:1)
- [ ] TUI-556 Ctrl+C order: non-empty draft → clear; busy → interrupt the turn; pending rewind → cancel; else exit (dashboard mode: request a new chat instead) (ui-tui/src/app/useInputHandlers.ts:65)
- [ ] TUI-557 Ctrl+D (Cmd+D) exits only with an empty composer and no attachments (ui-tui/src/app/useInputHandlers.ts:40)
- [ ] TUI-558 Cmd+C (macOS), Ctrl+C with a selection, and forwarded Cmd+C over SSH copy the transcript or input selection; Ctrl+X cuts the input selection only after the clipboard write succeeds (ui-tui/src/lib/platform.ts:30; ui-tui/src/components/textInput.tsx:243)
- [ ] TUI-559 Esc Esc within 500 ms: with a draft saves it to history and clears; busy with no draft interrupts (ui-tui/src/app/useInputHandlers.ts:85; ui-tui/src/config/timing.ts:18)
- [x] TUI-560 Esc on an idle empty composer primes rewind; the second Esc opens the rewind picker (canonical only; not while browsing a queue edit or selection) (ui-tui/src/app/useInputHandlers.ts:105)
- [ ] TUI-561 Esc also clears a transcript selection, leaves queue-edit mode, and hides a prompt suggestion (ui-tui/src/app/useInputHandlers.ts:560)
- [ ] TUI-562 Tab applies the highlighted completion against the live draft; ↑/↓ cycle the completion list with wrap-around (ui-tui/src/app/useInputHandlers.ts:520)
- [ ] TUI-563 Enter on a highlighted completion applies it when it changes the text, else submits; it never turns a typed unique prefix into a different command silently (ui-tui/src/app/useSubmission.ts:262; apps/shared/src/slash-input.ts:96)
- [x] TUI-564 ↑ on the first input line cycles queued messages first, then history; ↓ on the last line reverses; the unsent draft is restored after the newest history entry (ui-tui/src/app/useInputHandlers.ts:460)
- [ ] TUI-565 history file `$HERMES_HOME/.hermes_history`: blocks of `# <timestamp>` then `+`-prefixed lines, 1000 entries, consecutive duplicates skipped; saved via `prompt.history.add` when the gateway is local, never sent to a remote URL (apps/shared/src/node/prompt-history.ts:1; ui-tui/src/hooks/useInputHistory.ts:14)
- [ ] TUI-566 Ctrl+G or Alt+G opens `$EDITOR` on `prompt.md` in a temp dir with the draft; exit 0 and non-empty text submits it (queued if the draft or session changed meanwhile); temp dir removed (ui-tui/src/app/useComposerState.ts:860; ui-tui/src/lib/editor.ts:1)
- [ ] TUI-567 Ctrl+L clears selection and forces a repaint (ui-tui/src/app/useInputHandlers.ts:640)
- [ ] TUI-568 Ctrl+X with no selection opens the session switcher; while editing a queued item it deletes that item (ui-tui/src/app/useInputHandlers.ts:600)
- [ ] TUI-569 Ctrl+O model picker, Ctrl+T agents overlay, Ctrl+P expand/collapse the paste chip under the cursor (or last); all keep the draft (ui-tui/src/app/useInputHandlers.ts:408)
- [ ] TUI-570 Ctrl+R or F7 collapses/restores the live-agents dock (ui-tui/src/app/useInputHandlers.ts:605)
- [ ] TUI-571 Ctrl+K (Cmd+K) with queued messages sends the next one now (ui-tui/src/app/useInputHandlers.ts:700)
- [ ] TUI-572 Shift+Tab with no completions toggles YOLO (`config.set yolo`), reporting on/off/failed or "needs a session" (ui-tui/src/app/useInputHandlers.ts:660)
- [ ] TUI-573 the voice record key (config `voice.record_key`, default `ctrl+b`) toggles recording; accepted forms `ctrl|alt|super` + char or `space|enter|tab|escape|backspace|delete`; reserved chords (ctrl+c/d/l/r, super/alt variants on macOS) fall back to the default (ui-tui/src/lib/platform.ts:80)
- [ ] TUI-574 a double empty Enter within 450 ms interrupts a busy turn (keeping the queue) or sends the next queued message (ui-tui/src/app/useSubmission.ts:270)
- [ ] TUI-575 `!cmd` runs `shell.exec`, prints stdout+stderr and `exit N` when non-zero or silent, marking the session busy meanwhile (ui-tui/src/app/useSubmission.ts:100)
- [ ] TUI-576 `{!cmd}` anywhere in a prompt is replaced by the command output before sending; a failure keeps the input and reports it (ui-tui/src/app/useSubmission.ts:135; apps/shared/src/interpolation.ts:1)
- [ ] TUI-577 bracketed paste and non-bracketed multi-line input are treated as paste; CR/CRLF normalise to LF (ui-tui/src/components/textInput.tsx:207)
- [ ] TUI-578 a paste of at least 50 lines or 10000 chars (command-like pastes: 5 lines or 2000 chars; configurable `paste_collapse_*`) becomes a `[[…]]` chip, sent expanded, saved through `paste.collapse` (ui-tui/src/config/limits.ts:4; ui-tui/src/app/useComposerState.ts:590)
- [ ] TUI-579 empty bracketed paste or Ctrl/Alt+V attaches the clipboard image (`[Image #n]`), else pastes clipboard text; over SSH OSC 52 read is tried first (ui-tui/src/app/useComposerState.ts:620; ui-tui/src/lib/clipboard.ts:1; ui-tui/src/lib/osc52.ts:1)
- [ ] TUI-580 a pasted or dropped file path attaches: images as `[Image #n]`, audio/video as named chips; otherwise `input.detect_drop` rewrites it (ui-tui/src/app/useComposerState.ts:545; ui-tui/src/domain/attachments.ts:1)
- [ ] TUI-581 deleting a chip from the text detaches its attachment (`image.detach` on legacy) (ui-tui/src/app/useComposerState.ts:200)
- [ ] TUI-582 paste and attach results that arrive after the draft or session changed are discarded or appended without overwriting newer typing (ui-tui/src/app/useComposerState.ts:300)

### 3.8 Busy input, queue and delivery

- [ ] TUI-583 Enter while busy follows `display.busy_input_mode`: `interrupt` (redirect), `steer`, or `queue` (ui-tui/src/app/useSubmission.ts:180)
- [ ] TUI-584 queued messages are listed above the composer, editable in place, deletable, and drain one at a time whenever the session settles (not while editing) (ui-tui/src/components/queuedMessages.tsx:1; ui-tui/src/app/useDrainQueueOnSettle.ts:12)
- [x] TUI-585 `/queue` subcommands (list, move, remove, clear and friends) apply locally as parsed by the queue planner (ui-tui/src/app/queueSlash.ts:1)
- [ ] TUI-586 text typed before a session is bound, or while disconnected, is queued and delivered to the same destination later (ui-tui/src/app/useSubmission.ts:340)
- [ ] TUI-587 pending inputs are journalled to `<home>/tui-pending-inputs/<uuid>.json` with temp file, fsync, rename and a `.lock` file (stale 10 s, wait 5 s, poll 5 ms) before the composer is cleared; a failed save keeps the draft and says so (ui-tui/src/lib/pendingInputs.ts:28; ui-tui/src/lib/pendingInputs.ts:597)
- [ ] TUI-588 a journal entry is removed only when the receipt matches its id, target session and profile home; ambiguous legacy deliveries are never resent automatically (ui-tui/src/app/submissionCore.ts:170)
- [ ] TUI-589 refusals 4094 or 4000 `submission_id` fall back once to the legacy `prompt.submit` shape (ui-tui/src/app/submissionCore.ts:520)
- [x] TUI-590 "session busy" errors requeue the text and print `queued: "<first 50 chars>"` (ui-tui/src/app/submissionCore.ts:545)
- [ ] TUI-591 before sending, a leading file path is run through `input.detect_drop` (legacy) or staged as an image with prompt "What do you see in this image?" (canonical) (ui-tui/src/app/submissionCore.ts:560)
- [ ] TUI-592 pending input journal: one `$HERMES_HOME/tui-pending-inputs/<submissionId>.json` per unacknowledged prompt (`submissionId`, `text`, `display`, destination; mode 0600, temp file + fsync + rename + directory sync), written before the composer is cleared (ui-tui/src/lib/pendingInputs.ts:598; ui-tui/CANONICAL_GATEWAY.md:38)
- [ ] TUI-593 journal writes are serialised across TUI processes by a `.lock` file (poll 5 ms, stale 10 s, wait 5 s, dead or reused pid taken over) (ui-tui/src/lib/pendingInputs.ts:60)
- [ ] TUI-594 after restart, journalled inputs for the same session and profile return to the queue; an attempted one is marked failed and keeps its original id on retry; a malformed record is an error (ui-tui/src/lib/pendingInputs.ts:676; ui-tui/CANONICAL_GATEWAY.md:40)
- [ ] TUI-595 ambiguous steer/redirect replies are kept for inspection and never replayed automatically (ui-tui/CANONICAL_GATEWAY.md:49)
- [ ] TUI-596 `HERMES_TUI_SIDECAR_URL` mirrors every event frame to a second socket (ui-tui/src/gatewayClient.ts:28; apps/shared/src/node/gateway-client.ts:61)
- [ ] TUI-597 session export writes to the named path (relative to the launch cwd, `~` expanded) else `$HERMES_HOME/sessions/saved/<name>`, on the client machine (ui-tui/src/lib/sessionExport.ts:23)
- [ ] TUI-598 clipboard images are extracted on the TUI host and staged as attachments, never read from a remote gateway's clipboard (ui-tui/scripts/clipboard_image.py:19; ui-tui/CANONICAL_GATEWAY.md:57)

### 3.9 Startup, lifecycle, exit

- [x] TUI-599 without a TTY stdin the TUI prints a "no TTY" line and exits 0 (ui-tui/src/entry.tsx:41)
- [ ] TUI-600 on start it resets terminal modes, clears screen and scrollback (`ESC[2J ESC[H ESC[3J`) except on Termux/native mode, and resets modes again on every exit path (ui-tui/src/entry.tsx:45; ui-tui/src/lib/terminalModes.ts:1)
- [ ] TUI-601 SIGINT/TERM/HUP run cleanups (save history 250 ms, close gateway) with a 4 s failsafe and exit 130/143/129; dashboard mode ignores SIGINT (ui-tui/src/lib/gracefulExit.ts:1)
- [ ] TUI-602 five consecutive EIO/EPIPE errors exit 1 (dead terminal) (ui-tui/src/entry.tsx:90)
- [ ] TUI-603 memory monitor warns on fast growth, dumps at high, exits 137 at critical (thresholds 70%/88% of heap ceiling, floors 1 GB/2 GB) (ui-tui/src/lib/memoryMonitor.ts:30; ui-tui/src/entry.tsx:130)
- [ ] TUI-604 env `HERMES_TUI_RESUME` resumes that session, `HERMES_TUI_QUERY` submits an initial prompt, `HERMES_TUI_IMAGE` attaches an image, `HERMES_TUI_CWD` sets the new session cwd (ui-tui/src/config/env.ts:30)
- [x] TUI-605 else `display.tui_auto_resume_recent` resumes `session.most_recent`, otherwise a new session is created (ui-tui/src/app/createGatewayEventHandler.ts:1123)
- [x] TUI-606 new-session launch options come from `HERMES_MODEL`, `HERMES_TUI_PROVIDER`, `HERMES_CWD`, `HERMES_TUI_TOOLSETS`, `HERMES_TUI_SKILLS`, `HERMES_TUI_CLIENT_ENV` (JSON string map), `HERMES_TUI_MAX_TURNS`, and truthy `HERMES_YOLO_MODE`, `HERMES_IGNORE_RULES`, `HERMES_SAFE_MODE`, `HERMES_IGNORE_USER_CONFIG`, `HERMES_TUI_CHECKPOINTS`, `HERMES_TUI_PASS_SESSION_ID`, `HERMES_ACCEPT_HOOKS` (ui-tui/src/launchOptions.ts:1)
- [x] TUI-607 invalid `HERMES_TUI_TOOL_PROGRESS` (not off|new|all|verbose) is an error (ui-tui/src/launchOptions.ts:85)
- [x] TUI-608 no provider configured shows the "setup required" panel with `/setup`, `/model`, Ctrl+C rows (ui-tui/src/content/setup.ts:1; ui-tui/src/app/useSessionLifecycle.ts:440)
- [ ] TUI-609 session start prints credential and config warnings as system lines (ui-tui/src/app/useSessionLifecycle.ts:31)
- [ ] TUI-610 wake-word listener is auto-started with surface `tui` unless the user disabled it (ui-tui/src/app/createGatewayEventHandler.ts:1140)
- [ ] TUI-611 after a gateway crash or reconnect the same stored session is resumed and status says "recovering session" (ui-tui/src/app/createGatewayEventHandler.ts:1155; ui-tui/src/app/gatewayRecovery.ts:1)
- [ ] TUI-612 `session.replay_gap` re-resumes the session from the snapshot (ui-tui/src/app/createGatewayEventHandler.ts:1402)
- [ ] TUI-613 closing the TUI detaches its subscription without stopping the gateway (ui-tui/CANONICAL_GATEWAY.md:14)
- [ ] TUI-614 the gateway is found or started by ensuring the profile gateway and obtaining a single-use ticket; `HERMES_TUI_GATEWAY_URL` dials that URL instead and never falls back to a local daemon (ui-tui/CANONICAL_GATEWAY.md:3; ui-tui/scripts/gateway_bootstrap.py:1; ui-tui/src/localGatewayBootstrap.ts:1)
- [ ] TUI-615 reconnect uses a fresh ticket; a crashed (not stopped) gateway is re-ensured at most 3 times per minute (ui-tui/CANONICAL_GATEWAY.md:14; apps/shared/src/node/gateway-client.ts:1)
- [ ] TUI-616 gateway start timeout shows the stderr tail; protocol noise sets a warning status for 4 s and logs a 120-char preview (ui-tui/src/app/createGatewayEventHandler.ts:1571; ui-tui/src/app/gatewayStartTimeout.ts:1)
- [ ] TUI-617 program status / resume terminal sequences are published unless `display.program_status` / `display.program_resume` is false (ui-tui/src/lib/programStatus.ts:1; ui-tui/src/lib/programResume.ts:1)
- [ ] TUI-618 events whose `session_id` differs from the focused session are ignored (except `gateway.*`) (ui-tui/src/app/createGatewayEventHandler.ts:1325)

### 3.10 Display configuration (hot-reloaded)

The client polls `config.get mtime` every 5 s and re-reads `config.get full`; an `mcp_rev` change triggers `reload.mcp`
with exponential retry 5 s -> 5 min and logs "MCP reloaded" (ui-tui/src/app/useConfigSync.ts:109).

- [ ] TUI-619 `display.bell_on_complete`, `display.bell_on_prompt` ring the terminal bell (default off; no bell on replayed prompts) (ui-tui/src/app/useConfigSync.ts:269)
- [ ] TUI-620 `display.tui_statusbar` off|top|bottom (`on`=top, default top) and `display.status_bar.fields` allow-list (ui-tui/src/app/useConfigSync.ts:18)
- [ ] TUI-621 `display.busy_input_mode` interrupt|queue|steer, TUI default `queue` (canonical reads `config.get busy`) (ui-tui/src/app/useConfigSync.ts:47)
- [ ] TUI-622 `display.mouse_tracking` (legacy `tui_mouse`) off|wheel|buttons|all, default all; env `HERMES_TUI_MOUSE_TRACKING`, `HERMES_TUI_DISABLE_MOUSE`; Termux defaults off (ui-tui/src/app/useConfigSync.ts:66; ui-tui/src/config/env.ts:35)
- [ ] TUI-623 `display.tui_compact`, `battery`, `focus_view`, `tui_status_indicator`, `inline_diffs` (default on), `inline_images`, `streaming` (default on), `timestamps` (default off), `show_reasoning`, `details_mode`, `sections`, `tui_theme`, `language`, `approvals.destructive_slash_confirm` (default on) (ui-tui/src/app/useConfigSync.ts:269)
- [ ] TUI-624 `voice.record_key`, `paste_collapse_threshold` (50 lines), `paste_collapse_char_threshold` (10000) apply live (ui-tui/src/app/useConfigSync.ts:181)
- [ ] TUI-625 `HERMES_VOICE=1` starts with voice mode on (ui-tui/src/app/useConfigSync.ts:345)
- [ ] TUI-626 `HERMES_TUI_INLINE` renders in the primary buffer (native scrollback; default on under Termux); `HERMES_TUI_NATIVE` disables alternate screen, mouse, scrollbar and floating positioning (ui-tui/src/config/env.ts:55)
- [ ] TUI-627 `HERMES_TUI_NO_CONFIRM` skips destructive confirms; `HERMES_TUI_FPS` shows an FPS counter; `HERMES_DEV_CREDITS` shows dev spend (ui-tui/src/config/env.ts:42)

### 3.11 Status bar

- [ ] TUI-628 one line: `─ [battery] face/status │ model [effort] [fast] │ context` plus optional segments, right-aligned session title (bold accent) or cwd label (ui-tui/src/components/appChrome.tsx:330)
- [ ] TUI-629 segments appear by width: compact context below 72 cols; bar >=72, duration >=76, compressions >=80, voice >=84, bg >=88, subagents >=92, cache-hit >=96, latency >=104, tokens/s >=110; each also needs room in the tail budget (ui-tui/src/components/appChrome.tsx:232)
- [ ] TUI-630 context `used/max` (or `N tok`), `~` when estimated, 10-cell `█░` bar coloured good <50, warn >=50, bad >80, critical >=95 (ui-tui/src/components/appChrome.tsx:165)
- [ ] TUI-631 model label strips provider path and `claude-`/`anthropic-`, turns `4 5` into `4.5`; effort hidden for medium/normal/default and shown `value→wire` when they differ (ui-tui/src/components/appChrome.tsx:430)
- [ ] TUI-632 busy indicator styles kaomoji (verb + face, 2.5 s), emoji, ascii `|/-\`, unicode braille (no verb), with elapsed turn time; "compacting" replaces the verb (ui-tui/src/components/appChrome.tsx:18; ui-tui/src/content/verbs.ts:1; ui-tui/src/content/faces.ts:1)
- [ ] TUI-633 battery `⚡|🔋 N%` coloured by category, polled only while enabled (ui-tui/src/components/appChrome.tsx:140; ui-tui/src/app/useBatteryPoll.ts:1)
- [ ] TUI-634 idle shows `✓ <time since last turn>` and prompt-cache `● live <left>` / `○ cold` (ui-tui/src/components/appChrome.tsx:370)
- [ ] TUI-635 compressions `cmp N` (warn >=5, error >=10), cache hit `◎ N%` (good >=70, warn >=40), latency `◷ 1.2s`, `↑ N t/s`, voice label, `N sessions` (clickable, opens switcher), `N bg`, `⛓ N`, resume-when-subagent-finishes hint, `◉ focus` (ui-tui/src/components/appChrome.tsx:560)
- [ ] TUI-636 delegation HUD `│ d<depth>/<max> ⚡<width>/<max>+x`, warn at 66% of caps, error and `⚠` at cap, `⏸ paused` (ui-tui/src/components/appChrome.tsx:268)
- [ ] TUI-637 notices (info|warn|error|success; `ttl` with `ttl_ms` or sticky) occupy the idle status slot, are deferred while busy, cleared by `notification.clear` key; `detail` is printed as a system line (ui-tui/src/app/createGatewayEventHandler.ts:1226; ui-tui/src/app/turnController.ts:263)
- [ ] TUI-638 the duration clocks pause while an overlay covers the status line (ui-tui/src/components/appChrome.tsx:330)
- [ ] TUI-639 goal and loop bars show the persisted goal/loop state from `session.control.update` above the composer (ui-tui/src/components/goalBar.tsx:1; ui-tui/src/components/loopBar.tsx:1; ui-tui/src/app/goalStatus.ts:1; ui-tui/src/app/loopStatus.ts:1)
- [ ] TUI-640 `N background task(s) running` line, context/usage gauge and provider OAuth health notices (`provider.auth.*`) (ui-tui/src/components/appLayout.tsx:419; ui-tui/src/app/providerAuthHealth.ts:1; ui-tui/src/lib/usageGauge.ts:1)
- [ ] TUI-641 terminal title and tab status reflect session and busy/waiting state (ui-tui/src/app/useMainApp.ts:683; ui-tui/src/app/useProgramStatus.ts:1)

### 3.12 Event presentation

- [ ] TUI-642 `status.update`: `schedule_outcome` held until the turn ends; `goal` prints and sets a brief status 6 s; `compressing`/`compacting` print and set compacting; `warn`/`error`/`approval` go to the activity list and status restores after 4 s (ui-tui/src/app/createGatewayEventHandler.ts:1247)
- [ ] TUI-643 assistant deltas batch every 16 ms (80 ms while typing, 96 ms while scrolling, idle after 250 ms); the first visible delta paints immediately; `display.streaming: false` shows only the final (ui-tui/src/config/timing.ts:1; ui-tui/src/app/turnController.ts:854)
- [ ] TUI-644 `message.interim` seals a segment that the final text does not erase; the final is de-duplicated against streamed segments, and `response_transformed` replaces them (ui-tui/src/app/turnController.ts:733)
- [ ] TUI-645 an error completion that is only the error text renders one failure description instead; failed turns are marked "no answer" so `/copy` skips them (ui-tui/src/app/createGatewayEventHandler.ts:1912; ui-tui/src/app/userMessages.ts:1)
- [ ] TUI-646 on completion: append messages, read reply aloud when voice TTS is on, flash pet, ring bell, set `ready`, merge usage without regressing values (ui-tui/src/app/createGatewayEventHandler.ts:1950; ui-tui/src/app/voiceReadAloud.ts:1)
- [ ] TUI-647 interrupt seals the partial reply with `*[interrupted]*` (or `*[interrupted]*` alone), prints "interrupted", holds status 1.5 s; a later persisted partial that extends it replaces the bubble; busy canonical turns show "interrupting" until confirmed (ui-tui/src/app/turnController.ts:143; ui-tui/src/app/turnController.ts:396)
- [ ] TUI-648 tool trail: `drafting X…`, start with context, completion with duration and summary, "analyzing tool output…" when all done; trail and activity keep 8 entries (ui-tui/src/app/turnController.ts:65)
- [ ] TUI-649 long-running tools add periodic charm lines `<charm> (<tool> · Ns)` (ui-tui/src/app/useLongRunToolCharms.ts:1; ui-tui/src/content/charms.ts:1)
- [ ] TUI-650 refused tool results show the refusal note instead of the summary (ui-tui/src/lib/toolRefusal.ts:1)
- [ ] TUI-651 inline diffs are placed at the point the edit happened and dropped if the final reply repeats them; produced images are shown inline (ui-tui/src/app/turnController.ts:615)
- [ ] TUI-652 reasoning streams into a thinking segment (capped 80 000 chars, keeps last 60 000); `<thinking>`-style tags are split out of reply text (ui-tui/src/app/turnController.ts:941; ui-tui/src/lib/reasoning.ts:1)
- [ ] TUI-653 MoA: `◇ Reference i/n — <label>` blocks, "refs d/t" and "aggregating" activity (ui-tui/src/app/turnController.ts:941; ui-tui/src/app/createGatewayEventHandler.ts:1603)
- [ ] TUI-654 `todo` tool results drive a live todo panel under the last user message (ui-tui/src/components/todoPanel.tsx:1; ui-tui/src/lib/todo.ts:1)
- [ ] TUI-655 `background.complete` prints `[bg <id>] text`, `btw.complete` prints `[btw "<q>"] text` (ui-tui/src/app/createGatewayEventHandler.ts:1753)
- [ ] TUI-656 subagent events upsert a tree (queued, running, then terminal; terminal is sticky) and may nudge the user to open `/agents` (ui-tui/src/app/createGatewayEventHandler.ts:1772; ui-tui/src/app/createGatewayEventHandler.ts:1002)
- [ ] TUI-657 `reaction` flashes a heart and makes the pet jump (ui-tui/src/app/createGatewayEventHandler.ts:1648)
- [ ] TUI-658 gateway stderr lines that look like problems appear in activity (ui-tui/src/app/createGatewayEventHandler.ts:1477)
- [ ] TUI-659 `voice.transcript` submits or fills the composer per submit mode; `wake.detected` starts a new session (unless disabled), turns voice on and records, or ignores another profile's wake (ui-tui/src/app/createGatewayEventHandler.ts:1512)

### 3.13 Prompts (approval, clarify, secrets, vault, confirm, connection)

- [ ] TUI-660 server requests for another session are accepted silently and not shown; unknown methods are declined; `clarify` with no valid questions answers `{}` (ui-tui/src/app/createServerRequestHandler.ts:40)
- [ ] TUI-661 approval card `⚠ approval required` with choices Allow once / session / Always / Deny (gateway `choices` filter; `smart_denied` -> once|deny; `allow_permanent:false` drops Always) plus "No, and tell Hermes what to do instead" (ui-tui/src/components/prompts.tsx:61)
- [ ] TUI-662 approval keys: ↑/↓, Enter, 1..n, Esc/Ctrl+C deny, `v` pages commands over 10 wrapped lines; approving keys are ignored for the first 500 ms (ui-tui/src/components/prompts.tsx:92)
- [ ] TUI-663 approval kinds `command`, `schedule`, `schedule_edit`, `spend` have their own titles/labels (ui-tui/src/components/prompts.tsx:10; ui-tui/src/i18n/en/overlays.ts:1)
- [ ] TUI-664 batched schedule approvals: job checklist (Space / 1-9 toggle), count line, windowed list with "N more above/below", approved subset sent as `include`; none selected answers Deny (ui-tui/src/components/prompts.tsx:135; ui-tui/src/lib/approvalJobs.ts:1)
- [ ] TUI-665 typing on a job-suggestion card writes a message past the card; a repeat Enter within 1 s is ignored (ui-tui/src/components/prompts.tsx:236)
- [ ] TUI-666 "tell" steers the typed instruction into the turn then denies (ui-tui/src/app/useApprovalAnswers.ts:1)
- [ ] TUI-667 clarify: 1..5 questions, Tab/Shift+Tab switch, ↑/↓, Enter locks (`clarify.lock`), Space toggles multi-select, "Other" free text, long questions page with `v`/Alt+PgUp/PgDn, `n/m answered`; Esc/Ctrl+C cancels (ui-tui/src/components/prompts.tsx:415)
- [ ] TUI-668 answered or abandoned clarifications are written into the transcript (ui-tui/src/app/clarifyTranscript.ts:1)
- [ ] TUI-669 sudo and secret prompts mask input; Esc/Ctrl+C answers `value: ""` and prints a cancel notice (ui-tui/src/components/maskedPrompt.tsx:46; ui-tui/src/app/useInputHandlers.ts:345)
- [ ] TUI-670 vault prompts: unlock (hidden master password), save login (identifier then password), verification code (ui-tui/src/components/maskedPrompt.tsx:73; ui-tui/src/i18n/en/secure.ts:1)
- [ ] TUI-671 confirm dialog: Yes/No, ↑/↓, Enter, Y/N, Esc/Ctrl+C cancel; danger actions in error colour (ui-tui/src/components/prompts.tsx:700)
- [ ] TUI-672 `request.cancel` closes the matching card and prints a timeout notice when timed out (ui-tui/src/app/createGatewayEventHandler.ts:1704)
- [ ] TUI-673 transcript keeps scrolling (wheel, PgUp/PgDn, Shift+↑/↓) while a prompt is open (ui-tui/src/app/useInputHandlers.ts:195)
- [ ] TUI-674 connection setup card drives `connection.request/update/respond` for connector sign-in and MCP setup (ui-tui/src/components/connectionSetupOverlay.tsx:1; ui-tui/src/app/connectionOperationStore.ts:1)

### 3.14 Transcript rendering

- [ ] TUI-675 row groups (intro, user, model, slash, event, diff, trail, note) decide blank lines: user/diff/event paint their own gaps; other rows get a lead gap only when the group changes (ui-tui/src/domain/blockLayout.ts:5)
- [ ] TUI-676 per-role gutter glyph and colour (user prompt symbol, assistant, tool `┊`, system); `───` separates user turns (ui-tui/src/domain/roles.ts:1; ui-tui/src/components/appLayout.tsx:120)
- [ ] TUI-677 `[HH:MM]` stamps on user/assistant rows when `display.timestamps` (ui-tui/src/components/messageLine.tsx:300; ui-tui/src/domain/messages.ts:1)
- [ ] TUI-678 user messages over 300 chars that came from a paste render as `[long message] <first 4 words>` (ui-tui/src/domain/messages.ts:8; ui-tui/src/config/limits.ts:28)
- [ ] TUI-679 system messages over 400 chars collapse to `▸ <first line>` and expand on click (ui-tui/src/components/messageLine.tsx:144)
- [ ] TUI-680 ANSI in tool/system output is sanitised then rendered (ui-tui/src/components/messageLine.tsx:87)
- [ ] TUI-681 stored history rows rebuild the transcript: tool rows fold into the next assistant message, `hidden` rows skipped, timeline kinds (`model_switch`, `personality_switch`, `auto_continue`, `process_complete`, `async_delegation_complete`, `plugin_card`, internal notices) render as event lines, `failed_turn` marked no-answer, stored clarify exchanges restored (ui-tui/src/domain/messages.ts:30)
- [ ] TUI-682 details visibility: global `hidden|collapsed|expanded` (default collapsed; legacy `thinking_mode` collapsed/truncated/full), per section thinking|tools|subagents|activity (defaults thinking and tools expanded, activity hidden) (ui-tui/src/domain/details.ts:1)
- [ ] TUI-683 section headers `▸/▾` toggle on click; Shift/Ctrl+click expands deeply (ui-tui/src/components/thinking.tsx:223)
- [ ] TUI-684 tool trail: one line per call `Name("context")` with `✓`/`✗`, duration, repeated calls grouped, braille spinner variants while running (ui-tui/src/components/thinking.tsx:666; ui-tui/src/lib/text.ts:172)
- [ ] TUI-685 subagent section shows a tree with per-node goal, status glyph, tool count, tokens, files, progress and summary (ui-tui/src/components/thinking.tsx:380; ui-tui/src/lib/subagentTree.ts:1)
- [ ] TUI-686 thinking text is cleaned of spinner verbs, previewed at 160 chars collapsed, live render bounded to 16000 chars/240 lines (ui-tui/src/lib/text.ts:81; ui-tui/src/config/limits.ts:1)
- [ ] TUI-687 todo panel `▸/▾ title (done/total)`, incomplete count, tree indent max 4, status glyphs and tones (ui-tui/src/components/todoPanel.tsx:20)
- [ ] TUI-688 markdown: ATX and setext headings, `---` rules, bullets `•` with `☐/☑` tasks, numbered lists, nested indent, block quotes by depth, footnotes, definition lists (ui-tui/src/components/markdown.tsx:46)
- [ ] TUI-689 fenced code (``` and ~~~, matching close length) with keyword highlighting for go, json, py, rust, sh, sql, ts, yaml and aliases; `diff` fences colour +/-/@@ (ui-tui/src/components/markdown.tsx:765; ui-tui/src/lib/syntax.ts:44)
- [ ] TUI-690 inline: image shown as `[image: alt] url`, links, autolinks, bare URLs as OSC 8 hyperlinks, strike, code, bold/italic (underscore forms ignore identifiers and dunders), `==highlight==`, footnote refs, `^sup^`, `~sub~` (ui-tui/src/components/markdown.tsx:73)
- [ ] TUI-691 `$…$`, `\(…\)`, `$$…$$`, `\[…\]` math converted to Unicode (ui-tui/src/components/markdown.tsx:66; ui-tui/src/lib/mathUnicode.ts:1)
- [ ] TUI-692 tables: aligned columns with header rule, cell `<br>` breaks, links stay clickable when wrapped, columns shrink to min 3, and a vertical key/value layout when rows would exceed 8/5/4 lines (<=3/<=6/more columns) (ui-tui/src/components/markdown.tsx:259)
- [ ] TUI-693 `MEDIA: <path or url>` lines become links; `[[audio_as_voice]]` is hidden (ui-tui/src/components/markdown.tsx:70)
- [ ] TUI-694 while streaming, only the unfinished tail is re-parsed: completed blocks split at blank lines outside fences and math (ui-tui/src/components/streamingMarkdown.tsx:1)
- [ ] TUI-695 inline images render as Unicode/graphics cells capped at 64x16, off via `display.inline_images` (ui-tui/src/components/inlineImage.tsx:1; ui-tui/src/components/cellImage.tsx:1; ui-tui/src/lib/terminalGraphics.ts:1)
- [ ] TUI-696 link labels fetch page titles (5 s timeout, 96 KiB, 500-entry cache, 240 chars) and fall back to slug or host/path (ui-tui/src/lib/externalLink.ts:7)
- [ ] TUI-697 usage gauge rows in system messages are coloured by level (ui-tui/src/components/messageLine.tsx:282)

### 3.15 Scrolling, resize, virtual history

- [ ] TUI-698 transcript sticks to the bottom until the user scrolls up; new output then does not move the reading position (ui-tui/src/hooks/useVirtualHistory/readingPlace.ts:1)
- [ ] TUI-699 history is virtualised: overscan 20, at most 120 mounted rows, 30 on cold start, heights estimated then measured and rescaled when width changes (ui-tui/src/hooks/useVirtualHistory.ts:12)
- [ ] TUI-700 at most 800 history messages are kept client-side (ui-tui/src/config/limits.ts:1)
- [ ] TUI-701 scrollbar `│`/`┃`, click and drag to jump, hidden when not scrollable (ui-tui/src/components/appChrome.tsx:900)
- [ ] TUI-702 `↳ <prompt>` sticky header shows the user prompt of the turn scrolled into (ui-tui/src/domain/viewport.ts:18)
- [ ] TUI-703 wheel acceleration (window 40 ms, max 6, decay mode) with base `HERMES_TUI_SCROLL_SPEED` / `CLAUDE_CODE_SCROLL_SPEED` (default 1, max 20); modifier+wheel is precision mode (ui-tui/src/lib/wheelAccel.ts:1; ui-tui/src/lib/precisionWheel.ts:1)
- [ ] TUI-704 PgUp/PgDn scroll half a viewport (min 4), Shift+↑/↓ one row (ui-tui/src/app/useInputHandlers.ts:195)
- [ ] TUI-705 mouse drag selects text across the transcript, selection follows scrolling and is copied (ui-tui/src/app/scroll.ts:1; ui-tui/packages/hermes-ink/src/ink/selection.ts:1)
- [ ] TUI-706 resize is coalesced to one reflow per 32 ms and sends `terminal.resize` with the new columns (ui-tui/src/lib/resizeCoalescer.ts:1; ui-tui/src/app/useMainApp.ts:683)
- [ ] TUI-707 transcript body never narrower than 28 columns (ui-tui/src/components/appLayout.tsx:100)

### 3.16 Theme and skins

- [ ] TUI-708 default brand: icon `☤`, prompt `❯`, tool `┊`, welcome "Type your message or /help for commands.", goodbye "Goodbye! ☤", help header "(^_^)? Commands" (ui-tui/src/theme.ts:229)
- [ ] TUI-709 dark and light seed palettes with exact hex values; other tones derived by mix/desaturate (ui-tui/src/theme.ts:330; ui-tui/src/theme.ts:472)
- [ ] TUI-710 light/dark detection order: `HERMES_TUI_LIGHT`, `HERMES_TUI_THEME`, `HERMES_TUI_BACKGROUND` luma >=0.6, `COLORFGBG` (7/15 light), Apple_Terminal, else dark (ui-tui/src/theme.ts:526)
- [ ] TUI-711 terminal background is probed (OSC 11, OSC 10 foreground as tiebreak, `#000000` distrusted, macOS appearance as last resort), cached in `HERMES_TUI_BACKGROUND`, re-applied on focus/DEC 2031 changes (ui-tui/src/app/createGatewayEventHandler.ts:315)
- [ ] TUI-712 contrast floors lift foregrounds (display 1.45/1.18, semantic 2.2/1.6 dark/light); wrong-polarity fill colours fall back to base (ui-tui/src/theme.ts:382)
- [ ] TUI-713 light theme on non-truecolor terminals is normalised to `ansi256(n)` colours (ui-tui/src/theme.ts:579)
- [ ] TUI-714 skins (from `gateway.ready` / `skin.changed`) override colours, agent name, prompt symbol, welcome, goodbye, help header, tool prefix, banner logo and hero art (ui-tui/src/theme.ts:635)
- [ ] TUI-715 last theme is cached in `$HERMES_HOME/tui-theme-boot.json` and applied before the gateway answers (no colour flash) (ui-tui/src/lib/themeBoot.ts:40)
- [ ] TUI-716 `HERMES_TUI_TRUECOLOR=1` forces 24-bit, `=0`/`NO_COLOR` disables; Apple Terminal is downgraded from advertised truecolor (ui-tui/src/lib/forceTruecolor.ts:12)
- [ ] TUI-717 `/theme [auto|light|dark]` reads/persists the mode through `config.get/set theme`, applying only after the write succeeds (ui-tui/src/app/slash/commands/session.ts:480)

### 3.17 Screens, pickers and panels

- [ ] TUI-718 intro: ASCII logo when it fits, compact rule banner from 58 cols, one-line below, nothing below 34 cols (ui-tui/src/components/branding.tsx:36)
- [ ] TUI-719 session panel: hero art when >=90 cols, model, cwd, session id, toolsets (max 8), skills (max 8), MCP servers with disabled/connecting/lazy/configured/failed, system prompt, loaders while lazy (ui-tui/src/components/branding.tsx:140)
- [ ] TUI-720 `?` as the only input shows quick help: 6 commands and first 8 hotkeys (ui-tui/src/components/helpHint.tsx:8)
- [ ] TUI-721 completion popup above the composer, windowed around the selection (ui-tui/src/components/appOverlays.tsx:277)
- [ ] TUI-722 floating panels (switcher, model, pet, skills, plugins hubs) are clamped to 40..90 cols (switcher 64..128) with 10-12 visible rows and "↑/↓ n more" markers (ui-tui/src/components/activeSessionSwitcher.tsx:20; ui-tui/src/components/modelPicker.tsx:33)
- [ ] TUI-723 lists share: ↑/↓, Enter, 1-9/0 quick pick, Esc back, `q` close (ui-tui/src/components/overlayControls.tsx:5; ui-tui/src/components/overlayPrimitives.tsx:54)
- [ ] TUI-724 session switcher: live sessions with status idle/starting/waiting/working, a `+new` row with a prompt draft, resumable history with age and message count; `session.active_list` + `session.list` (ui-tui/src/components/activeSessionSwitcher.tsx:370)
- [ ] TUI-725 switcher keys: ↑/↓, Enter switch/resume/new, Ctrl+N new, Ctrl+R refresh, Tab picks the draft's model, Ctrl+D closes a live session, `d` twice deletes a history session, Esc close; clicking a row selects it (ui-tui/src/components/activeSessionSwitcher.tsx:592)
- [ ] TUI-726 model picker step 1 provider (key state, model count, warning), step 2 model, step 3 reasoning effort (none…, keep current) (ui-tui/src/components/modelPicker.tsx:455)
- [ ] TUI-727 model picker: typing filters, Ctrl+U clears, Esc clears filter then goes back, Ctrl+G toggles persist global/session, `q` closes only with no filter and nothing to show (ui-tui/src/components/modelPicker.tsx:460)
- [ ] TUI-728 model picker key entry masks with `•`, saves via `model.save_key`; Ctrl+D disconnects a provider after y/Enter (`model.disconnect`) (ui-tui/src/components/modelPicker.tsx:283)
- [ ] TUI-729 subscription-window plans show Free / multiplier chips, base-model line, Recommended/Other sections and limit notes (ui-tui/src/i18n/en/pickers.ts:56; ui-tui/src/components/modelPicker.tsx:87)
- [ ] TUI-730 pet picker: `pet.gallery`, type to filter, Enter `pet.select`, official tag (ui-tui/src/components/petPicker.tsx:52)
- [ ] TUI-731 pet pane renders the sprite bottom-right (frames 160 ms, poll 2500 ms via `pet.cells`), kitty graphics where supported (ui-tui/src/app/usePet.ts:61; ui-tui/src/components/appLayout.tsx:40)
- [ ] TUI-732 skills hub: categories -> skills -> inspect; `i` reinspect, `x` reinstall, path line (`skills.manage`) (ui-tui/src/components/skillsHub.tsx:88)
- [ ] TUI-733 plugins hub: list, Enter/Space toggle (`plugins.manage`), Tab user/all, `[bundled]`, install hint (ui-tui/src/components/pluginsHub.tsx:61)
- [ ] TUI-734 agents overlay: spawn tree with timeline, budgets, per-node detail, caps header; empty text when no subagents (ui-tui/src/components/agentsOverlay.tsx:595)
- [ ] TUI-735 agents overlay keys: ↑↓/jk, g/G, Enter tail, d/→/l detail, s sort (spawn|slowest|status|busiest), f filter (all|running|failed|leaves), `[`/`]` or `<`/`>` replay history, `+/-` pages, p pause, x stop, X stop subtree, e steer, t tail, q/Esc (ui-tui/src/components/agentsOverlay.tsx:876)
- [ ] TUI-736 replay mode disables controls; replay diff compares baseline vs candidate (agents, tools, depth, duration, tokens) (ui-tui/src/components/agentsOverlay.tsx:590; ui-tui/src/app/spawnHistoryStore.ts:1)
- [ ] TUI-737 steer panel queues guidance (`subagent.steer`) without touching the composer draft; tail shows last 16 KiB (`subagent.tail`) (ui-tui/src/components/agentControls.tsx:22)
- [ ] TUI-738 live agents/processes dock above the composer with counts and "+N more"; Ctrl+T expand, Ctrl+R or F7 collapse/restore (ui-tui/src/components/agentsPanel.tsx:1; ui-tui/src/app/useInputHandlers.ts:977)
- [ ] TUI-739 journey screen: learning chart and timeline (`learning.frames`), Enter open, `e` edit in $EDITOR, `d` delete with y/N (`learning.detail/edit/delete`) (ui-tui/src/components/journey.tsx:166)
- [ ] TUI-740 rewind browse: ↑↓/jk scroll, ←→/hl previous/next prompt, Enter edit, f fork, Esc back and restore scroll (ui-tui/src/components/rewindBrowse.tsx:92; ui-tui/src/components/rewindFocus.tsx:10)
- [ ] TUI-741 connectors overlay: list accounts with status; r rename (1-32 `[a-z0-9-]`), a add, c reconnect, x remove with confirm, Tab show retired, browser link wait (ui-tui/src/components/connectorsOverlay.tsx:338; ui-tui/src/i18n/en/connectors.ts:1)
- [ ] TUI-742 connection card: verb per action, shows command/URL/env/cwd, form fields, Tab/arrows, PgUp/PgDn scroll, Enter opens browser, Esc skips (`connection.respond`) (ui-tui/src/components/connectionSetupOverlay.tsx:255)
- [ ] TUI-743 top-up overlay screens overview, buy, confirm, auto-reload, monthly limit, keep-going-on-credits, step-up; amounts validated; charges carry an idempotency key and poll `billing.charge_status` (ui-tui/src/components/billingOverlay.tsx:51; ui-tui/src/app/slash/commands/topup.ts:160)
- [ ] TUI-744 subscription overlay screens overview, picker, confirm, result, step-up (`subscription.state/preview/change/upgrade/resume`) (ui-tui/src/components/subscriptionOverlay.tsx:53)
- [ ] TUI-745 queued messages preview: window of 3, count header, editing marker (ui-tui/src/components/queuedMessages.tsx:6)
- [ ] TUI-746 goal and loop bar line format `<glyph> <label> · <detail> · <title>` truncated (ui-tui/src/components/goalBar.tsx:10; ui-tui/src/components/loopBar.tsx:10)
- [ ] TUI-747 FPS overlay and input-latency instrumentation behind env flags (ui-tui/src/components/fpsOverlay.tsx:1; ui-tui/src/lib/perfPane.tsx:1)

### 3.18 Widgets SDK

- [ ] TUI-748 `$HERMES_HOME/tui-widgets/*.mjs` modules are loaded (sorted) and hot-reloaded; each default-exports `(sdk) => void`; errors reported per file (ui-tui/src/sdk/userWidgets.ts:40)
- [ ] TUI-749 SDK surface: Box, Text, Dialog, Overlay, WidgetGrid, GridAreas, Accordion, Shimmer, gauge, hbars, sparkline, defineWidgetApp, openWidget, updateWidget (ui-tui/src/sdk/userWidgets.ts:8)
- [ ] TUI-750 built-in widget apps `dialog-test`, `grid-test`, `ticker`, `weather` (calls Open-Meteo) open as slash commands (ui-tui/src/sdk/apps/index.ts:1; ui-tui/src/sdk/apps/weather.tsx:241)

### 3.19 Terminal integration

- [ ] TUI-751 bracketed paste on while running; mouse modes per `mouse_tracking`; all modes, modifyOtherKeys, alternate screen and cursor restored on exit (ui-tui/src/lib/terminalModes.ts:1)
- [ ] TUI-752 kitty/CSI-u and modifyOtherKeys key decoding so Shift+Enter and Cmd/Super chords work (ui-tui/packages/hermes-ink/src/ink/parse-keypress.ts:1)
- [ ] TUI-753 clipboard read: pbpaste / powershell / wl-paste / xclip (5 s, powershell 15 s); write: pbcopy / powershell / wl-copy / xclip / xsel, plus OSC 52 wrapped for tmux/screen (ui-tui/src/lib/clipboard.ts:11; ui-tui/src/lib/osc52.ts:26)
- [ ] TUI-754 external editor uses `$VISUAL`/`$EDITOR` on a temp file (ui-tui/src/lib/editor.ts:54)
- [ ] TUI-755 `/terminal-setup` writes Shift+Enter keybindings for VS Code-like terminals, refuses remote shells, and may be suggested at start (ui-tui/src/lib/terminalSetup.ts:132)
- [ ] TUI-756 OSC 7501 program status (state/kind/msg) and OSC 7577 resume record with MAC using `HERMES_TUI_OWNER_PID`, `HERMES_TUI_RESUME_ARGV`, `HERMES_TUI_RESUME_SESSION_ONLY` (ui-tui/src/lib/programStatus.ts:73; ui-tui/src/lib/programResume.ts:58)
- [ ] TUI-757 OSC 8 hyperlinks open on click through the platform opener with scheme filtering (ui-tui/src/lib/openExternalUrl.ts:1)
- [ ] TUI-758 transcript export/save writes a file in the cwd (ui-tui/src/lib/sessionExport.ts:23)
- [ ] TUI-759 flicker-free cell-diff painting with synchronized output, wide-char and grapheme widths (ui-tui/packages/hermes-ink/src/ink/log-update.ts:1; ui-tui/packages/hermes-ink/src/ink/stringWidth.ts:1)
- [ ] TUI-760 `display.language` (lowercased, `_`->`-`) switches TUI strings; packs come from `i18n.catalog {lang, surface:'tui'}`; missing method/pack keeps English (ui-tui/src/i18n/loader.ts:18)

### 3.20 Shared client library (apps/shared, as the TUI uses it)

- [ ] TUI-761 request ids, pending map, default timeout 120 000 ms (approval respond 300 000 ms), timeout error names method and seconds (apps/shared/src/json-rpc-channel.ts:244; apps/shared/src/json-rpc-gateway.ts:82)
- [ ] TUI-762 error kinds `not_connected`, `no_reply`, `disconnected`, `unreachable`, `restarting`, `connection_changed`; JSON-RPC -32601, -32603, 4404 (apps/shared/src/json-rpc-channel.ts:78)
- [ ] TUI-763 heartbeat `gateway.ping` every 15 s, dead after 45 s of no inbound frame, max 8 outstanding pings, one grace probe after a local stall (apps/shared/src/json-rpc-channel.ts:250)
- [ ] TUI-764 server-to-client requests are answered with result or error; unhandled ones are declined and logged; handler crashes logged (apps/shared/src/json-rpc-channel.ts:74; apps/shared/src/node/gateway-client.ts:180)
- [ ] TUI-765 events and server requests arriving before the UI subscribes are buffered (2000 events) and flushed in order (apps/shared/src/node/gateway-client.ts:28)
- [ ] TUI-766 reconnect with backoff 1 s..30 s; a reconnect never retries a terminal bootstrap failure (`gateway unavailable:`) (apps/shared/src/node/gateway-client.ts:43; ui-tui/scripts/gateway_bootstrap.py:35)
- [ ] TUI-767 owner re-ensure budget 3 per 60 s (apps/shared/src/node/gateway-client.ts:128)
- [ ] TUI-768 ready timeout 15 s publishes `gateway.start_timeout` with 20 log lines (apps/shared/src/node/gateway-client.ts:420)
- [ ] TUI-769 client log ring: 200 lines of at most 4096 bytes, preview 240; URLs are redacted (userinfo and query) (apps/shared/src/node/gateway-client.ts:26)
- [ ] TUI-770 `session.create` sends `source: "tui"`, a fresh `request_id`, drops `cols`; refused unless `runtime.describe.session_create` lists the source and every parameter (`client_env`, `client` dropped if unsupported) (apps/shared/src/gateway-canonical.ts:25)
- [ ] TUI-771 `submission_id` is sent as `input_id`; `session.activate` maps to `session.resume` with `display_projection` when a transcript is rendered (apps/shared/src/gateway-canonical.ts:62)
- [ ] TUI-772 resume snapshots: `display_messages` preferred over stored rows, multipart content flattened with `[image]`, `info` gains `execution_epoch`, `execution_generation`, `queue_held`, `running`, `pending_submissions` (apps/shared/src/gateway-canonical.ts:82)
- [ ] TUI-773 event replay: per-session last `seq`, `session.events.since` after reconnect (10 s timeout, 64 KiB first page, 256 KiB next), live frames held while replaying, `replay_epoch` change yields `session.replay_gap` (apps/shared/src/json-rpc-gateway.ts:87)
- [ ] TUI-774 WebSocket connect timeout 15 s; close codes 4513 (gateway unavailable) and 4514 (gateway lost) (apps/shared/src/json-rpc-gateway.ts:23; apps/shared/src/json-rpc-gateway.ts:95)
- [ ] TUI-775 prompt history file `$HERMES_HOME/.hermes_history`: blocks of `# <utc timestamp>` then `+line`; last 1000, consecutive duplicates skipped (apps/shared/src/node/prompt-history.ts:7)
- [ ] TUI-776 history is saved through the local gateway (which drops prompts containing credentials), else by a local helper, else written raw; flushed on exit within a grace period (apps/shared/src/node/prompt-history.ts:66)
- [ ] TUI-777 typed slash text is recognised by `^/[^\s/]*(\s|$)`; names match hyphen/underscore variants (apps/shared/src/slash.ts:11)
- [ ] TUI-778 slash menu entries are ranked by the shared token scorer (apps/shared/src/slash-score.ts:19)
- [ ] TUI-779 `{!cmd}` inside a prompt is replaced by the command output before sending (apps/shared/src/interpolation.ts:1)

### 3.21 Legacy stdio/WebSocket backend: transport and dispatch (tui_gateway)

- [ ] TUI-780 newline-delimited JSON-RPC 2.0 on stdio; U+2028/U+2029 escaped; pending output capped at 4 MiB (tui_gateway/transport.py:32; tui_gateway/transport.py:120)
- [x] TUI-781 invalid frames get -32700/-32600/-32602 errors with the exact messages "invalid request: expected an object", "invalid request: method must be a non-empty string", "invalid params: expected an object" (tui_gateway/server.py:757; tui_gateway/server.py:773) (hermes.rpc test “broken frames get upstream's codes and texts”)
- [ ] TUI-782 unknown param keys -> 4000; profile/config unavailable -> 4064; config ignored -> 4001; retiring backend -> 5035 "backend is retiring; reconnect to continue"; handler exception -> -32000 "handler error: …" (tui_gateway/rpc_dispatch.py:81)
- [ ] TUI-783 long handlers run on a pool (`HERMES_TUI_RPC_POOL_WORKERS`, default 8, min 2) so they do not block the reader (tui_gateway/server.py:191; tui_gateway/server.py:213)
- [ ] TUI-784 idempotency keys are remembered 300 s (tui_gateway/server.py:123)
- [ ] TUI-785 WebSocket: write timeout 10 s, send deadline 30 s, dispatch queue 256, control queue 8, reader park 60 s, token coalescing 33 ms, profile start wait 20 s (tui_gateway/ws.py:89)
- [ ] TUI-786 server requests use ids `srq-<12 hex>` with `params.session_id`; open requests are replayed on resume; `request.cancel {id,method,reason}`; code 4404 when not shown; `device.*` and vault preview requests are not replayed (tui_gateway/server_requests.py:60)
- [ ] TUI-787 event replay ring: per-session seq, 512 events / 4 MiB per session, 64 sessions, 64 MiB total, `replay_epoch` per process (tui_gateway/event_replay.py:1)
- [ ] TUI-788 replay coalesces streaming deltas and trims tool output tails to 4096 bytes when `dashboard.replay_coalesce_deltas` (tui_gateway/event_replay_deltas.py:1)
- [ ] TUI-789 SIGPIPE ignored, SIGINT ignored; SIGTERM/SIGHUP log stacks, allow `HERMES_TUI_GATEWAY_SHUTDOWN_GRACE_S` (1.0) then exit; `[gateway-signal]`/`[gateway-exit]` lines on stderr (tui_gateway/entry.py:1)
- [ ] TUI-790 the stdio backend refuses to start when a running gateway owns the home (exit 1) (tui_gateway/entry.py:1)
- [ ] TUI-791 crashes are appended to `<home>/logs/tui_gateway_crash.log` (tui_gateway/server.py:71)
- [ ] TUI-792 orphaned WS sessions are reaped: activity stale 600 s, turn settle 5 s, session TTL `HERMES_TUI_SESSION_TTL_S` 6 h scanned every 300 s, exit flush budget `HERMES_TUI_EXIT_FLUSH_BUDGET_S` 5 s (tui_gateway/server.py:163; tui_gateway/server.py:281)
- [ ] TUI-793 slash worker timeout `HERMES_TUI_SLASH_TIMEOUT_S` 45 s (min 5) (tui_gateway/server.py:125)
- [ ] TUI-794 payload bounds: inline image 256 KiB, 1 MiB per message (else withheld text); verbose tool output 1000 chars/16 lines; attachments 256 MiB, bytes 25 MiB, PDF 50 MiB/25 pages, media 64 MiB (tui_gateway/display_bounds.py:1; tui_gateway/tool_progress.py:1; tui_gateway/prompt_attachments.py:1)
- [ ] TUI-795 change broadcasts are rate-floored: sessions 2 s, platforms 5 s, groups 1 s (tui_gateway/change_watcher.py:1)
- [ ] TUI-796 desktop backend contract version 8 is advertised (tui_gateway/server.py:1364)

### 3.22 Legacy backend: turn lifecycle and session behaviour

Every legacy method name is already listed in 3.1; these are the behaviours behind them.

- [ ] TUI-797 every turn source claims `running`; a session owned by another live backend is refused with an `error` event (tui_gateway/prompt_turn.py:150)
- [ ] TUI-798 Stop before the agent is ready emits "Turn cancelled before the agent was ready" and keeps attachments for retry (tui_gateway/prompt_turn.py:150)
- [ ] TUI-799 agent build failure ends the turn with a retryable `agent_init_failed` error instead of leaving the session busy (tui_gateway/prompt_turn.py:215)
- [ ] TUI-800 post-turn order: leftover steer requeued, queued user prompts drained first, then /goal continuation, then completion notifications (tui_gateway/prompt_turn.py:616)
- [ ] TUI-801 /goal verdicts, /loop ticks and compression recovery are announced as `status.update` (`goal`, `loop`) (tui_gateway/prompt_turn.py:510; tui_gateway/prompt_turn.py:558)
- [ ] TUI-802 pending titles are applied after the first turn creates the row; invalid or duplicate ones are dropped (tui_gateway/prompt_turn.py:575)
- [ ] TUI-803 mid-turn prompt follows `display.busy_input_mode` (backend default `interrupt`): redirect with queue fallback; `queue`; `steer` (never escalates to interrupt) (tui_gateway/session_auto_continue.py:530)
- [ ] TUI-804 image-bearing, quote-reply and mid-compression messages are queued rather than steered; queued text merges with blank line, distinct senders stay separate; accepted queue rows are persisted immediately (tui_gateway/session_auto_continue.py:160; tui_gateway/session_auto_continue.py:530)
- [ ] TUI-805 queued results arriving while waiting are appended to the drained turn as `[User message]` + `[Internal notification, not user input]` (tui_gateway/session_auto_continue.py:640)
- [ ] TUI-806 a turn marker (max 32 entries, 24 h, prompt 64 000 chars) survives only a process death; resume within `desktop.auto_continue` freshness (15 min) and attempt cap re-runs it with "Resuming interrupted turn…" (tui_gateway/turn_marker.py:23; tui_gateway/session_auto_continue.py:63)
- [ ] TUI-807 idle sessions poll every 5 s for process completions, delegations, kanban events, /loop and /heartbeat ("♥ heartbeat #N firing…"); completions are de-duplicated and delivered only to the owning session (tui_gateway/session_notifications.py:306; tui_gateway/session_notifications.py:494)
- [ ] TUI-808 notifications for a session that is not live are parked 600 s (16 total, 4 per session) (tui_gateway/notification_park.py:38)
- [ ] TUI-809 manual compression holds the session busy and queues incoming prompts; compression config changes apply to live agents (tui_gateway/session_compression.py:318; tui_gateway/session_compression.py:250)
- [ ] TUI-810 pending `/model` switches apply before the next turn (tui_gateway/session_compression.py:272)
- [ ] TUI-811 message frames carry a segment identity so replays do not duplicate text (tui_gateway/stream_segments.py:25)
- [ ] TUI-812 PDF attach needs `pdftoppm` ("pdftoppm not installed (poppler-utils package required)", 120 s timeout, `%PDF-` check) (tui_gateway/methods_prompt.py:1285)
- [ ] TUI-813 side agents (`prompt.background`, `prompt.btw`) read only the attachments the request names (tui_gateway/side_attachments.py:28)
- [ ] TUI-814 filesystem checkpoints are on when `HERMES_TUI_CHECKPOINTS` is set, else per `checkpoints.enabled` config (with its limits) (tui_gateway/checkpoints.py:1)

## 4. Wire and file formats

Framing and frames:

- JSON-RPC 2.0, one object per line on stdio, one text frame per object on WebSocket; U+2028/U+2029 are escaped (tui_gateway/transport.py:32).
- Request `{"jsonrpc":"2.0","id","method","params":{}}`; reply `{"jsonrpc":"2.0","id","result"}` or `{"jsonrpc":"2.0","id","error":{"code","message","data"?}}` (tui_gateway/server.py:757; apps/shared/src/json-rpc-channel.ts:116).
- Event `{"jsonrpc":"2.0","method":"event","params":{"type","session_id","payload"?,"seq"?}}`; `seq` is added by the server per session (tui_gateway/server.py:581; tui_gateway/event_replay.py:109).
- Server request `{"jsonrpc":"2.0","id":"srq-<12 hex>","method","params":{"session_id",...}}`, answered with an ordinary reply carrying that id; withdrawn by event `request.cancel {id,method,reason}` (tui_gateway/server_requests.py:76; contract `RequestCancelPayload`).
- Heartbeat `{"method":"gateway.ping","params":{}}` -> `{"result":{"ok":true}}`, answered by the socket reader and absent from the OpenRPC file (tui_gateway/ws.py:1262; apps/shared/src/json-rpc-channel.ts:1107).
- Replay `session.events.since {session_id, profile?, last_seen?, replay_epoch?}` -> `{events, latest_seq, truncated, count, epoch, open_requests}` (schema `SessionEventsSinceResult`; tui_gateway/event_replay.py:1).

Canonical handshake:

- URL `<api origin as ws/wss>/api/ws`, subprotocols `["hermes-gateway-v1", "hermes-gateway-ticket.<ticket>"]`; the owner echoes `hermes-gateway-v1` (hermes_cli/gateway_client.py:44-50; hermes_cli/gateway_client.py:17).
- Bootstrap result on stdout: `{"url","protocols","profile_id","instance_id"}` (ui-tui/scripts/gateway_bootstrap.py:67).
- `runtime.describe` -> `{instance_id, profile_id, authority_epoch, capabilities[], session_create, skin?}` (schema `RuntimeDescribeResult`).
- `client.hello {capabilities?, replay_epoch?, watermarks, session_epochs, session_profiles, replay_budget_bytes?}` (schema `ClientHelloParams`).
- `client.capabilities {server_requests, desktop_local, client?, device?}` (schema `ClientCapabilitiesParams`).
- `gateway.ready {skin, change_events, replay_epoch, heartbeat?, session_authority?, reply_surface?, skin_etag?, resumed_handshake?, replay_paging?, ...}` (schema `GatewayReadyPayload`).
- Attachments `[{path, mime}]` (schema `CanonicalAttachment`).
- Contract document: OpenRPC 1.3.2 with `methods`, `x-canonical-methods`, `x-canonical-namespaces`, `x-server-requests`, `x-notifications`, `components.schemas` (apps/shared/src/gateway-contract.openrpc.json:1).

Files under `$HERMES_HOME`:

| file | shape | written by |
|---|---|---|
| `.hermes_history` | blank line, `# YYYY-MM-DD HH:MM:SS.mmm`, then `+line` per prompt line; shared with the classic CLI | apps/shared/src/node/prompt-history.ts:146 |
| `tui-pending-inputs/<uuid>.json`, `.lock` | one queued-input record per file, mode 0600 | ui-tui/src/lib/pendingInputs.ts:598 |
| `tui-theme-boot.json` | `{"version":1,"theme":{...},"background"?,"mode"?:"light"\|"dark"}`, temp + rename, debounced 400 ms | ui-tui/src/lib/themeBoot.ts:112 |
| `desktop/interrupted_turns.json` | `{session_key: {attempts, prompt, started_at, auto_continue, writer_pid, ..., notification_category?}}` | tui_gateway/turn_marker.py:32 |
| `logs/tui_gateway_crash.log` | appended tracebacks | tui_gateway/server.py:71 |
| `tui-widgets/*.mjs` | user widget modules (read) | ui-tui/src/sdk/userWidgets.ts:40 |
| `sessions/saved/<name>` | session export | ui-tui/src/lib/sessionExport.ts:23 |

UNKNOWN: the exact fields of the writer identity in the turn marker and of the pending-input `destination` object (read tui_gateway/turn_marker.py:48 and ui-tui/src/app/submissionDestination.ts before porting).

## 5. Interfaces

This area calls:

| into | what | where |
|---|---|---|
| agent loop | `run_conversation`, `steer(text)`, `redirect(text)`, `interrupt()`, `clear_interrupt()`, result keys `pending_steer`, `compression_exhausted` | tui_gateway/prompt_turn.py:958; tui_gateway/session_auto_continue.py:261 |
| state | session DB and persistence (`sessions.set_title`, history rows with `row_id`, `display_kind`) | tui_gateway/prompt_turn.py:575 |
| gateway | `attach_gateway(home, start=, recover=, timeout=)`, `gateway_ws_target(endpoint, ticket)`; canonical method handlers | hermes_cli/gateway_runtime_attach.py:92; hermes_cli/gateway_client.py:44; gateway/session_busy_controls.py:95 |
| cli | `HermesCLI` slash worker, `GoalManager`, `LoopManager`, `HeartbeatManager` | tui_gateway/slash_worker.py:1; tui_gateway/prompt_turn.py:510; tui_gateway/session_notifications.py:494 |
| tools | `process_registry.completion_queue` / `drain`, `on_output`, `on_close`; approvals; MCP | tui_gateway/prompt_turn.py:616; tui_gateway/session_notifications.py:1367 |
| prompt history | `gateway.session_prompt_history._append(path, prompt)` | ui-tui/scripts/gateway_bootstrap.py:88 |

Called from outside:

| caller | entry | where |
|---|---|---|
| Desktop, dashboard, remote clients | legacy wire over WebSocket | tui_gateway/ws.py:1 |
| `hermes --tui` | launches the TUI with the env in 3.9 | hermes_cli/main_tui_launch.py:1 |
| gateway owner / `hermes serve` | `server._emit(event, sid, payload)`, `write_json(frame)`, `server_requests.bind_sinks(...)` | tui_gateway/server.py:587; tui_gateway/server.py:596 |
| plugins | message injection, `plugin.{plugin_id}.{name}` namespace | tui_gateway/plugin_inject.py:1 |
| users | widget modules through the SDK | ui-tui/src/sdk/userWidgets.ts:40 |

UNKNOWN: which `gateway/` modules import `tui_gateway` helpers directly (not traced here; the gateway map owns those handlers).

## 6. Outside dependencies

| library | used for | Blood replacement |
|---|---|---|
| react, react-reconciler, @hermes/ink (yoga layout) | declarative UI, flex layout, repaint | `tui` (immediate view, integer flex), `terminal` (cell diff) |
| nanostores, @nanostores/react | UI state | plain state struct and messages |
| ink-text-input, textInput.tsx | editing | `tui` `TextInputState` (multiline, undo/redo); GAP: kill ring, word motions, paste chips and fast echo must be checked one by one against 3.7 and added in the slice |
| hermes-ink selection / ScrollBox | drag selection over the transcript, sticky scroll | `tui.VList` for scrolling; GAP: screen-level drag selection was not found in `tui`/`terminal`; smallest step: selection rectangle over the retained grid plus `terminal.write_clipboard_target` |
| hermes-ink parse-keypress, termio | keys, mouse, paste, OSC | `terminal` input decoder, `Caps`, OSC 8/52 writers; GAP: OSC 7501/7577 program status and resume are raw writes |
| get-east-asian-width, emoji-regex, wrap-ansi, strip-ansi, ansi-tokenize, Intl.Segmenter | width, wrapping, ANSI handling | `ui.tokens` width and `wrap_break`, `terminal.sanitize`, `ansi` |
| bidi-js | right-to-left reordering | UNKNOWN: `ui.tokens` rich text mentions bidi; confirm it reorders, else GAP |
| chalk, supports-hyperlinks, cli-boxes, signal-exit, semver | colour, capability checks, borders, exit cleanup | `terminal` colour caps, `tui` borders, `std` terminal exit cleanup, `semver` |
| auto-bind, code-excerpt, stack-utils, indent-string, lodash-es, type-fest, usehooks-ts | JS utilities and error overlay | `std`; error overlay dropped (JS stack traces) |
| unicode-animations | spinner frames | own frame tables, `tui.kit.spinner_glyph` |
| undici / WebSocket | client socket | `http` WebSocket client (supports subprotocols, pkg/http/client/ws_client.blood:324) |
| markdown.tsx (hand-written) | markdown | `md` event stream (`EventStream`) plus own handling of `==`, `^sup^`, `~sub~`, footnotes, definition lists, `MEDIA:` |
| mathUnicode.ts | LaTeX to Unicode | GAP: port the table (783 lines); `math.tex` lays out, it does not emit Unicode text |
| syntax.ts | highlighting | `syntax`; GAP: Go is highlighted upstream and is not in the package's language list, use generic mode or add Go |
| pydantic, gen_gateway_contracts.py | contract models and OpenRPC | `@derive(std.Json)`, `@derive(std.JsonSchema)`; GAP: derived schemas are inlined, so `$ref` components need a small emitter |
| websockets / starlette | server socket | `http` server WebSocket |
| JSON-RPC plumbing | dispatch | `jsonrpc` (early) or own, since server-to-client requests and replay are needed |
| PyYAML | config | `yaml` |
| Pillow | clipboard and pet images | `image` |
| difflib | inline diffs | `diff` |
| pdftoppm (poppler) | PDF pages as images | external binary as upstream; `pdf` does not rasterise |
| pbpaste, wl-paste, xclip, xsel, powershell, `defaults`, `ps` | clipboard, appearance, process start time | subprocess, same binaries |
| threading, asyncio, subprocess | concurrency and children | `std.tasks`, process APIs, `pty` |
| urllib (link titles), Open-Meteo widget | HTTP | `http`, `http.tls` (unaudited, stated in packages.md) |
| dynamic `import()` of user `.mjs` widgets | user extensions | GAP: Blood cannot load JavaScript; smallest step is "not ported yet" for user widgets and keep built-ins; a data or subprocess widget format would be a design decision |
| V8 heap snapshots | memory monitor | drop the dumps; keep the RSS warning if wanted |
| Xfce, noVNC | Bot Screen | external programs, S10 |

## 7. Oracles

Best first:

1. `apps/shared/src/gateway-contract.openrpc.json` with `tests/tui_gateway/contracts/test_generated.py`: shape conformance for every method, request and event.
2. `tests/gateway/test_canonical_wire_contract.py`, `tests/gateway/test_canonical_wire_contracts.py`: canonical wire.
3. `tests/tui_gateway/test_protocol.py`, `test_transport.py`, `test_server_requests.py`, `test_tui_gateway_event_replay.py`, `test_event_replay_delta_runs.py`, `test_ws_*.py`: transport, requests, replay, slow peers.
4. `tests/tui_gateway/test_tui_gateway_server_prompt_submit.py`, `test_tui_gateway_queue_on_busy.py`, `test_interrupt_*.py`, `tests/tui_gateway/test_approval_*.py`, `test_session_resume_*.py`: turn behaviour.
5. `apps/shared/src/*.test.ts` (json-rpc-channel, json-rpc-gateway-{connect,handshake,reconnect,replay}, slash, slash-input, slash-score, fuzzy, color, text-clip) and `apps/shared/src/node/gateway-client.test.ts`.
6. `apps/shared/src/slash-exec-verdicts.json` (dumped by `tests/hermes_cli/test_slash_exec_verdicts.py`), `apps/shared/src/node/control-socket.vectors.json` (`tests/gateway/test_control_socket_vectors.py`).
7. `ui-tui/src/__tests__/` (249 files). Start with createGatewayEventHandler*.test.ts, createSlashHandler.test.ts, slashParity.test.ts, canonical*.test.*, markdown.test.ts, streamingMarkdown.test.ts, mathUnicode.test.ts, theme.test.ts, textInput*.test.*, queue*.test.*, approval*.test.*, clarify*.test.*, statusRule.test.ts, useInputHandlers.test.ts, subagentTree.test.ts.

Most `ui-tui` tests render React; replay their inputs and expected strings, not their structure.

## 8. Slices

Ordered by dependency. Paths are proposals (this map does not own design). Line estimates are rough Blood lines excluding tests,
judged from the upstream lines mapped to each slice; S4-S9 assume the engines behind the RPCs come from their own areas.

| slice | owns | scope | checklist ids (count) | needs | est. lines |
|---|---|---|---|---|---|
| S1 wire contracts | packages/tui_contract/ | types for both wires (params, results, events, server requests), OpenRPC emission, conformance test | TUI-279..457 (179) | none (core JSON types) | 9000 |
| S2 client library | packages/tui_client/ | JSON-RPC channel, heartbeat, reconnect, replay, canonical adapters, history file | TUI-761..779 (19) | S1 | 2500 |
| S3 legacy backend: transport | packages/tui_server/rpc/ | stdio and WebSocket serving, dispatch, server requests, replay ring, reaping, signals | TUI-020..021, TUI-046, TUI-062, TUI-147, TUI-185, TUI-253, TUI-780..796 (24) | S1 | 4500 |
| S4 legacy backend: sessions | packages/tui_server/sessions/ | session lifecycle, history, rollback, usage, delegation and subagents | TUI-044..045, TUI-091..093, TUI-102, TUI-122, TUI-186..221, TUI-240..247, TUI-259 (52) | S3; state and agent areas | 7000 |
| S5 legacy backend: turns | packages/tui_server/turn/ | prompt turn, approvals and clarify, attachments, queue, auto-continue, notifications | TUI-002..005, TUI-018, TUI-022, TUI-056, TUI-096..101, TUI-107, TUI-120..121, TUI-130..131, TUI-178..180, TUI-236, TUI-254, TUI-797..813, TUI-814 (41) | S4 | 8000 |
| S6 legacy backend: config and commands | packages/tui_server/config/ | config get/set, setup, completion, command catalogue, slash.exec, model switch, reload | TUI-019, TUI-023..030, TUI-123..125, TUI-183..184, TUI-222..223, TUI-239 (17) | S4; cli and llm areas | 4000 |
| S7 legacy backend: tools | packages/tui_server/tools/ | tools, MCP, plugins, skills, cron, processes, learning, browser RPCs | TUI-001, TUI-017, TUI-043, TUI-103..106, TUI-109..119, TUI-148..154, TUI-237..238, TUI-255..258, TUI-269 (32) | S3; tools and extensions areas | 4000 |
| S8 legacy backend: account | packages/tui_server/account/ | billing, subscription, connectors, vault, provider health, onboarding, free tier, metrics, voice, wake, pet | TUI-006..011, TUI-031..042, TUI-057..061, TUI-126..129, TUI-132..146, TUI-181..182, TUI-224..235, TUI-248..252, TUI-260..268, TUI-270..278 (79) | S3; llm and tools areas | 4500 |
| S9 legacy backend: workspace | packages/tui_server/workspace/ | profiles, projects tree, language packs, machine facts | TUI-094..095, TUI-108, TUI-155..177 (26) | S4; state area | 3000 |
| U1 TUI shell | packages/tui_app/shell/ | entry, lifecycle, layout, config sync, theme, terminal integration | TUI-599..627, TUI-708..717, TUI-751..760 (49) | S2; Blood `tui`, `terminal` | 5000 |
| U2 TUI composer | packages/tui_app/composer/ | input, keys, paste, completion, queue, journal | TUI-525..598 (74) | U1 | 6500 |
| U3 TUI transcript | packages/tui_app/transcript/ | event presentation, markdown, tool trail, scrolling and virtualisation | TUI-642..659, TUI-675..707 (51) | U1 | 6500 |
| U4 TUI status and prompts | packages/tui_app/chrome/ | status bar, notices, approval/clarify/secret/vault/confirm cards | TUI-628..641, TUI-660..674 (29) | U1, U2 | 3000 |
| U5 TUI slash commands | packages/tui_app/slash/ | dispatch and every client slash command | TUI-458..524 (67) | U2, U3 | 5000 |
| U6 TUI screens and widgets | packages/tui_app/screens/ | switcher, pickers, hubs, agents, journey, billing screens, widget apps | TUI-718..750 (33) | U1, U4 | 7500 |
| S10 rooms, relay, Bot Screen (last) | packages/tui_server/rooms/ | hosted Group Chat rooms, bot relay and delivery, display.* (Desktop only) | TUI-012..016, TUI-047..055, TUI-063..090 (42) | S4, S5; gateway area | 9000 |

Total: 89000 lines, 814 checklist lines, each in exactly one slice.

S1 ticks only the shape of canonical methods (3.2); their behaviour lives in `gateway/session_*.py` (gateway area).
S1 to S2 to U1..U6 is enough for a working local TUI against the canonical gateway. S3 to S9 serve Desktop, dashboard and other legacy-wire clients.

## 9. Traps

- Busy mode has three defaults in code: the backend and config default is `interrupt` (tui_gateway/server.py:256; hermes_cli/config_defaults.py:785), Ink's normaliser falls back to `queue` (ui-tui/src/app/useConfigSync.ts:47), and `/busy` prints `interrupt` when empty (ui-tui/src/app/slash/commands/session.ts:654).
- `steer` must never escalate to a hard interrupt: it would drop earlier accepted steers (tui_gateway/session_auto_continue.py:640). Attachments, quote replies and compression in flight force queueing (tui_gateway/session_auto_continue.py:530).
- A queued drain (`queued: true`) never becomes a live correction (tui_gateway/session_auto_continue.py:530).
- Stop cancels the turn claim but never frees `running`; only the claim owner releases it (tui_gateway/turn_claim.py:1).
- Order is fixed: mark crash marker, publish key, write, then re-check for a Stop that landed first (tui_gateway/prompt_turn.py:315).
- A turn marker whose writer is alive means "someone is working", not "crashed": do not continue and do not clear it (tui_gateway/session_auto_continue.py:63).
- User message beats goal continuation and notifications; leftover steer is requeued before anything (tui_gateway/prompt_turn.py:616).
- Compute-host and history locks: never call into the agent while holding `history_lock` (tui_gateway/session_auto_continue.py:640).
- `seq` is server-owned and excluded from retained frames; replay after an epoch change must reset cursors (tui_gateway/event_replay.py:101). Clients hold live frames while a replay is in flight, or they duplicate or skip (apps/shared/src/json-rpc-gateway.ts:246).
- Heartbeat counts any inbound frame as life and allows one extra probe after a local stall; do not tighten it (apps/shared/src/node/gateway-client.ts:133; apps/shared/src/json-rpc-channel.ts:1030).
- The client keeps `subscribed` across reconnects, or all later events stay buffered (apps/shared/src/node/gateway-client.ts:400).
- Approval keys that approve are ignored for 500 ms on purpose; deny works at once (ui-tui/src/components/prompts.tsx:92).
- Double Esc is 500 ms, double empty Enter 450 ms: different windows (ui-tui/src/config/timing.ts:18; ui-tui/src/app/useSubmission.ts:270).
- Paste collapse has two threshold pairs: 50 lines/10,000 chars for text, 5/2,000 when the paste would run as a command (ui-tui/src/config/limits.ts:4). `docs/port/cli.md` CLI-1698 states 5/2,000 as the general default; hermes_cli/config_defaults.py:2412 says 50/10,000.
- Contrast floors are deliberately very low on light backgrounds; do not raise them to WCAG values (ui-tui/src/theme.ts:382). A reported `#000000` background is distrusted (ui-tui/src/app/createGatewayEventHandler.ts:360).
- Deltas after an interrupt are ignored, but a late persisted interrupted reply may still extend the sealed bubble (ui-tui/src/app/turnController.ts:396).
- A failed connection to an explicit remote URL must never fall back to a local daemon, and an explicitly stopped gateway is not resurrected (ui-tui/CANONICAL_GATEWAY.md:14).
- A terminal bootstrap failure (`gateway unavailable:`) is reported once and not retried (apps/shared/src/node/gateway-client.ts:610).
- Secrets: the clipboard of a remote owner is never read, and prompts containing credentials are not written to history (ui-tui/CANONICAL_GATEWAY.md:57; apps/shared/src/node/prompt-history.ts:66).
- `/new` while busy starts a second live session and leaves the first running; `/clear` is refused then (ui-tui/src/app/slash/commands/core.ts:200).
- CANONICAL_GATEWAY.md lists gaps (secret/sudo and batch clarify "not claimed", ui-tui/CANONICAL_GATEWAY.md:75) while the client handles those requests (ui-tui/src/app/createServerRequestHandler.ts:40). UNKNOWN whether the pinned canonical owner sends them; test against the gateway area.

### Limits of this map

- Legacy method lines (3.1) come from the contract and give signature, summary and handler line. Their error codes and edge cases are not listed one by one (about 500 `_err` sites in tui_gateway); each S3-S9 worker adds them from the handler.
- Much of the backend was read by outline, not line by line: hosted rooms, billing, connectors, profiles, projects, methods_tools and server.py internals.
- Some line numbers in 3.7 to 3.22 and section 9 point at the function or region rather than the exact statement.
