# `llm`: providers, wire protocols, credentials, catalog, caching, compaction

Upstream commit `932ca7f`. Ids are `LLM-NNN`. Paths are relative to the upstream root.

## 1. Purpose

Everything between "the agent has a message list and tool schemas" and "normalised assistant turn, usage and cost":
pick a route (provider, model, base URL, credential, api_mode), build the request, stream it, classify failures, retry, rotate or fall back.
Also owns side-task (auxiliary) calls, prompt caching, context-length metadata and context compaction.

## 2. Files

Line counts are raw `wc -l`. Generated `moved to` forwarders are listed once, at the end.

### Provider registry and profiles

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `providers/base.py` | 962 | `ProviderProfile`: declarative auth/endpoint/quirk hooks every provider answers; default `/models` fetch | port as `llm/provider` trait + record; drop `LazyHeaders` (Python import-cost hack) |
| `providers/__init__.py` | 1195 | Discovery (bundled, `$HERMES_HOME/plugins/model-providers`, entry points), alias lookup, host-to-provider lookup | port lookup; out-of-tree loading is a plugin-system decision (report) |
| `providers/model.py` | 424 | Declarative `ModelProvider` form lowered into a profile; ACP launch options | merge into `llm/provider` |
| `providers/plugin_reload.py` | 369 | Hot swap of user provider plugins | drop unless Blood gets runtime plugins (see Traps) |
| `providers/README.md` | 81 | Author docs | drop: docs |
| `plugins/model-providers/*/__init__.py` | 2293 | 37 directories, about 50 registered profiles (table in section 4.1) | port as data table + per-provider quirk functions |
| `plugins/model-providers/*/plugin.yaml`, `plugins/model-providers/README.md` | 256 | Plugin manifests | drop: Python packaging glue |
| `hermes_cli/providers.py` | 720 | Provider identity: overlays, alias table, `determine_api_mode`, host-mandated modes, user/custom provider defs | port; single source of aliases in `llm/provider` |
| `hermes_cli/models_catalog_static.py` | 724 | Curated model lists, picker order, provider groups | port as data |

### Transports and request building (api_mode)

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/transports/base.py`, `agent/transports/types.py`, `agent/transports/__init__.py` | 211 | Transport interface and `NormalizedResponse`/`ToolCall`/`Usage` types | port as `llm/wire` types |
| `agent/transports/chat_completions.py` | 880 | `chat_completions` request build + response normalise | port |
| `agent/transports/codex.py`, `agent/codex_responses_adapter.py`, `agent/codex_headers.py` | 3325 | `codex_responses` (OpenAI Responses) request build, item conversion, stream/response normalise, Codex identity headers | port |
| `agent/codex_runtime.py`, `agent/transports/codex_websocket.py` | 2144 | Responses streaming drivers (SSE and persistent WebSocket with HTTP fallback) | port |
| `agent/codex_persistent_turn.py`, `agent/transports/video_read.py` | 1178 | Model-specific Responses features (persistent turns, native `video_read`) | port, last |
| `agent/transports/codex_app_server.py`, `agent/transports/codex_app_server_session.py`, `agent/transports/codex_event_projector.py`, `agent/transports/hermes_tools_mcp_server.py`, `agent/codex_runtime_history_seed.py`, `hermes_cli/codex_runtime_switch.py`, `hermes_cli/codex_runtime_plugin_migration.py` | 2511 | `codex_app_server` runtime: drives the `codex` CLI over JSON-RPC stdio; exposes Hermes tools back as MCP | port as its own slice; the config migration into `~/.codex/config.toml` is user-visible behaviour, not a release migration |
| `agent/transports/anthropic.py`, `agent/anthropic_adapter.py`, `agent/anthropic_message_convert.py`, `agent/anthropic_endpoints.py`, `agent/anthropic_thinking_policy.py`, `agent/anthropic_thinking_replay.py`, `agent/chat_completion_helpers_anthropic.py` | 2774 | `anthropic_messages`: client, headers, message/tool/thinking conversion, endpoint-family detection | port |
| `agent/transports/bedrock.py`, `agent/bedrock_adapter.py`, `agent/bedrock_service_tiers.py` | 1991 | `bedrock_converse` request/stream, AWS credential detection, discovery | port; SigV4 and event-stream decoding are a GAP |
| `agent/gemini_model_family.py`, `agent/gemini_urls.py`, `agent/vertex_adapter.py` | 574 | Gemini family rules, Vertex OAuth token and URL | port (RS256 signing is a GAP) |
| `agent/azure_identity_adapter.py`, `hermes_cli/azure_detect.py` | 628 | Azure Entra ID token provider and endpoint probing | port |
| `agent/moonshot_schema.py`, `agent/nous_wire.py`, `agent/portal_tags.py`, `agent/opencode_affinity.py`, `agent/lmstudio_reasoning.py`, `agent/wire_projection.py`, `agent/header_merge.py`, `agent/request_compat.py`, `agent/tool_history_as_text.py`, `agent/message_sanitization.py` | 2090 | Per-route schema, header, message hygiene rules | merge into `llm/wire` and `llm/provider` |
| `agent/reasoning_effort.py`, `agent/reasoning_params.py`, `agent/reasoning_carriers.py`, `agent/reasoning_summaries.py`, `agent/reasoning_promotion.py`, `agent/reasoning_timeouts.py`, `agent/think_scrubber.py`, `agent/thinking_timeout_guidance.py`, `agent/fast_mode.py` | 1923 | Reasoning-effort vocabulary, reasoning replay fields, `<think>` scrubbing, fast mode | port as `llm/reasoning` |
| `agent/chat_completion_helpers.py`, `agent/chat_completion_helpers_relay.py`, `agent/chat_completion_helpers_tool_calls.py`, `agent/chat_completion_headers.py`, `agent/chat_completion_local.py` | 4166 | kwargs builder, stream/non-stream drivers, tool-call delta assembly, fallback activation | port; split into `llm/client` and `llm/stream`; relay accumulator drop with Relay (report) |
| `agent/chat_completion_nonstream.py`, `agent/chat_completion_stream_monitor.py`, `agent/chat_completion_wait_notice.py`, `agent/stream_delivery.py`, `agent/stream_diag.py`, `agent/stream_max_lifetime.py`, `agent/stream_single_writer.py`, `agent/local_prompt_progress.py`, `agent/output_budget_timeout.py` | 2456 | Watchdogs, heartbeats, stale-stream kill, delta delivery to UI | merge into `llm/stream` (Blood structured concurrency replaces the worker threads) |
| `agent/client_lifecycle.py`, `agent/process_bootstrap.py`, `agent/ssl_verify.py`, `agent/proxy_bypass.py`, `agent/sdk_transform_bypass.py`, `agent/deadline.py`, `agent/sleep_clock.py` | 3045 | HTTP client construction, proxy/TLS env, timeouts, client rebuild, tool-resource teardown | port proxy/TLS/timeout rules into `llm/http`; SDK bypass drop (no SDK); teardown part belongs to the agent-loop area |
| `agent/acp_client.py`, `agent/acp_openai_bridge.py`, `agent/copilot_acp_client.py`, `agent/command_token_source.py`, `agent/provider_projection.py` | 1158 | Agent-as-provider over ACP stdio; `key_cmd` token minting | port `acp_client`, `command_token_source`; `copilot_acp_client` drop: deprecated alias |

### Errors, retries, fallback, turn-level recovery

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/error_classifier.py`, `agent/error_classifier_missing_model.py`, `agent/errors.py`, `agent/google_quota_errors.py`, `agent/provider_error_resets.py`, `agent/bounded_response.py` | 2332 | Error taxonomy `FailoverReason` and recovery hints | port as `llm/errors` |
| `agent/api_error_summary.py`, `agent/timeout_error_summary.py`, `agent/error_surface.py` | 804 | User-facing and UI error text | port into `llm/errors` |
| `agent/retry_utils.py`, `agent/rate_limit_tracker.py`, `agent/rate_limit_credits.py`, `agent/nous_rate_guard.py`, `agent/fallback_cooldown.py`, `agent/fallback_notice.py`, `agent/provider_outage_budget.py` | 2127 | Backoff, Retry-After, header capture, cross-session cooldowns, outage budget | port as `llm/retry` |
| `agent/turn_api_call.py`, `agent/turn_api_error.py`, `agent/turn_api_request.py`, `agent/turn_recovery.py`, `agent/turn_recovery_codex.py`, `agent/turn_recovery_autorecover.py`, `agent/turn_retry_state.py`, `agent/turn_retry_receipt.py`, `agent/turn_overflow.py`, `agent/turn_truncation.py`, `agent/turn_response_check.py`, `agent/turn_response_intake.py`, `agent/turn_empty_response.py` | 7015 | The per-call retry ladder inside the conversation loop | port as `llm/recovery`; boundary with the agent-loop area must be agreed (see Interfaces) |
| `agent/backend_identity.py`, `agent/route_binding.py`, `agent/route_verdicts.py`, `agent/post_fallback_transition.py`, `agent/primary_auth_fallback.py`, `agent/primary_runtime_snapshot.py`, `agent/agent_init_fallback.py`, `agent/provider_route_hooks.py`, `agent/served_model.py`, `agent/api_request_hooks.py` | 1637 | Route identity, switching a live agent between routes, restoring primary | merge into `llm/route` |
| `hermes_cli/fallback_config.py`, `hermes_cli/fallback_cmd.py`, `hermes_cli/fallback_check.py`, `hermes_cli/key_only_route.py` | 1059 | `fallback_providers` chain config and `hermes fallback` | port |
| `agent/turn_usage.py` | 708 | Per-response token/cost accounting | port into `llm/usage` |

### Credentials, auth, secrets

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/credential_pool_*.py` | 2101 | Credential pool satellites: selection strategies, cooldowns, refresh failures, plugin refresh, admin | port as `llm/pool` |
| `agent/credential_pool/*.py` | 3352 | Pool core: entries, storage, leases, OAuth refresh | port as `llm/pool` |
| `agent/credential_sources.py`, `agent/credential_persistence.py`, `agent/credential_source.py`, `agent/credential_auth_recovery.py`, `agent/agent_runtime_credentials.py`, `hermes_cli/credential_lifecycle.py`, `hermes_cli/credential_presence.py` | 1154 | Where credentials come from, what may reach disk, removal and 401 recovery | port into `llm/pool` |
| `agent/secret_scope.py` | 355 | Per-profile secret scope (no `os.environ` bleed between profiles) | port as `llm/secrets`; shared with gateway area |
| `agent/secret_sources/*.py`, `hermes_cli/env_loader.py`, `hermes_cli/secrets_cli.py`, `hermes_cli/onepassword_secrets_cli.py`, `hermes_cli/_secrets_common.py`, `hermes_cli/secret_snapshot.py`, `hermes_cli/secret_prompt.py`, `hermes_cli/subcommands/secrets.py` | 5433 | External secret managers (Bitwarden, 1Password, command), `.env` loading, `hermes secrets` | port; `.env` parsing via `config` package |
| `hermes_cli/auth.py`, `hermes_cli/auth_constants.py`, `hermes_cli/auth_store_paths.py`, `hermes_cli/auth_store_read.py`, `hermes_cli/auth_declared_providers.py`, `hermes_cli/auth_plugin_providers.py`, `hermes_cli/auth_commands.py`, `hermes_cli/auth_error_copy.py`, `hermes_cli/auth_external_process.py`, `hermes_cli/auth_oauth_grants.py`, `hermes_cli/login_inheritance.py`, `hermes_cli/subcommands/auth.py`, `hermes_cli/subcommands/login.py`, `hermes_cli/subcommands/logout.py` | 5941 | Provider registry rows, `auth.json` store, `hermes auth` subcommands | port |
| `hermes_cli/auth_device_flow.py`, `hermes_cli/auth_loopback_tls.py`, `hermes_cli/oauth_callback_page.py`, `hermes_cli/auth_codex.py`, `hermes_cli/auth_codex_browser.py`, `hermes_cli/auth_xai.py`, `hermes_cli/auth_minimax.py`, `hermes_cli/auth_qwen.py`, `hermes_cli/auth_openrouter.py`, `hermes_cli/auth_oauth_pkce_plugin.py`, `hermes_cli/plugin_oauth.py`, `hermes_cli/auth_zai_kimi.py`, `agent/anthropic_credentials.py` | 7340 | OAuth logins and token refresh per provider | port; client ids come from user config (section 4.4) |
| `hermes_cli/auth_nous.py`, `hermes_cli/anon_auth.py`, `hermes_cli/nous_account.py`, `hermes_cli/nous_auth_keepalive.py`, `hermes_cli/nous_logout.py`, `hermes_cli/nous_auth/*.py`, `hermes_cli/browser_credential.py` | 4615 | Nous Portal login, free-tier anonymous identity, keepalive | port login/refresh; anonymous free tier needs an owner decision (it uses a Nous-registered client id) |
| `hermes_cli/web_server_oauth.py`, `hermes_cli/web_routers/oauth*.py` | 2386 | Dashboard OAuth HTTP routes | belongs to the web/dashboard area; listed so it is not lost |

### Runtime resolution, model catalog, context length, pricing, usage

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `hermes_cli/runtime_provider.py`, `hermes_cli/runtime_provider_backends.py`, `hermes_cli/runtime_provider_custom.py`, `hermes_cli/runtime_provider_missing_key.py`, `hermes_cli/runtime_readiness.py`, `hermes_cli/config_providers.py`, `hermes_cli/config_model_section.py`, `hermes_cli/config_provider_env.py` | 4633 | Config/env/CLI to `{provider, base_url, api_key, api_mode, headers}` | port as `llm/route` |
| `agent/model_metadata.py`, `agent/model_metadata_*.py`, `agent/models_dev.py` | 4487 | Context length resolution, endpoint probes, models.dev cache, token estimates | port as `llm/catalog` |
| `agent/usage_pricing.py` | 1003 | Canonical usage and USD cost estimate | port as `llm/usage` |
| `hermes_cli/models.py`, `hermes_cli/models_*.py`, `hermes_cli/model_catalog.py`, `hermes_cli/chat_catalog.py`, `hermes_cli/codex_models.py`, `hermes_cli/model_normalize.py`, `hermes_cli/model_retirement.py`, `hermes_cli/xai_retirement.py`, `hermes_cli/model_search.py`, `agent/codex_service_tiers.py` | 7890 | Live/cached model lists, pricing columns, id normalisation, validation | port; retirement maps are data; `xai_retirement` config rewrite is a user-visible check |
| `hermes_cli/model_switch.py`, `hermes_cli/model_switch_providers.py`, `hermes_cli/inventory.py`, `hermes_cli/model_assignment.py`, `hermes_cli/context_switch_guard.py`, `hermes_cli/model_cost_guard.py`, `hermes_cli/model_data_policy_guard.py`, `hermes_cli/model_selection_guards.py`, `hermes_cli/model_picker_usage.py`, `hermes_cli/cli_model_switch_mixin.py`, `hermes_cli/reasoning_persistent.py`, `hermes_cli/profile_model_seed.py` | 8194 | `/model` switching, picker rows, guards | port the switch/validate core into `llm/route`; pickers belong to the CLI/TUI areas |
| `hermes_cli/model_setup*.py`, `hermes_cli/main_provider_setup.py`, `hermes_cli/subcommands/model.py`, `hermes_cli/subcommands/fallback.py` | 3668 | `hermes model` wizards | belongs to CLI setup area; consumes `llm/route` |
| `agent/account_usage.py`, `agent/account_usage_*.py`, `agent/usage_gauges.py`, `agent/plan_limits.py`, `agent/allowance/*.py`, `agent/insights.py`, `hermes_cli/subcommands/insights.py` | 3070 | `/usage` account windows, plan limits, `hermes insights` | port `/usage`; insights may belong to the session-store area |
| `agent/billing_*.py`, `agent/subscription_view.py`, `agent/credits_tracker.py`, `hermes_cli/nous_billing.py`, `hermes_cli/nous_subscription.py`, `hermes_cli/cli_billing_mixin.py`, `hermes_cli/free_tier_bootstrap.py`, `hermes_cli/free_tier_offer.py` | 4835 | Nous credits, billing and subscription screens | port credit headers into `llm/usage`; billing screens are CLI/TUI area |

### Auxiliary client, MoA, plugin LLM access

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/auxiliary_*.py`, `agent/aux_accounting.py`, `hermes_cli/config_defaults_auxiliary.py` | 10824 | Side-task LLM router (title, compression, vision, ...) with its own resolution and recovery chain | port as `llm/aux`, built on the same `llm/route` + `llm/errors` (do not re-implement a second ladder) |
| `agent/moa_loop.py`, `agent/moa_accounting.py`, `agent/moa_alternation.py`, `agent/moa_trace.py`, `hermes_cli/moa_config.py`, `hermes_cli/moa_cmd.py`, `hermes_cli/subcommands/moa.py` | 2454 | Mixture-of-Agents virtual provider `moa` | port as `llm/moa` |
| `agent/plugin_llm.py`, `agent/oneshot.py` | 777 | `ctx.llm` facade for plugins; one-off requests | port `oneshot`; plugin facade depends on the plugin design |

### Prompt caching

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/prompt_caching.py`, `agent/prompt_cache_boundary.py`, `agent/prompt_cache_routes.py`, `agent/prompt_cache_scope.py`, `agent/prompt_cache_clock.py` | 2156 | Cache markers, TTL tiers, `prompt_cache_key`, warm-until clock, learned routes | port as `llm/cache` |
| `agent/prompt_cache_lifecycle/*.py` | 2788 | Keep-alive warmer, cache-edge actions, miss diagnosis | port as `llm/cache` (second slice) |

### Compaction

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/compaction/context_compressor.py`, `agent/compaction/summary.py`, `agent/compaction/summary_input.py`, `agent/compaction/assembly.py`, `agent/compaction/attempt.py`, `agent/compaction/anchors.py`, `agent/compaction/transcript_anchors.py`, `agent/compaction/skills.py`, `agent/compaction/_scaffolding.py`, `agent/compaction/row_kinds.py` | 8813 | Summarise the middle, keep head/tail, handoff message | port as `llm/compaction/engine` |
| `agent/compaction/policy.py`, `agent/compaction/config.py`, `agent/compaction/decision.py`, `agent/compaction/guard.py`, `agent/compaction/_cut_planner.py`, `agent/compaction/cut_plan.py`, `agent/compaction/_tail_limits.py`, `agent/compaction/context_accounting.py`, `agent/compaction/output_reservation.py`, `agent/compaction/route_plan.py`, `agent/compaction/_feasibility.py` | 2842 | Pure trigger/cut/budget logic | port first; highest test value |
| `agent/compaction/stubs.py`, `agent/compaction/media.py` | 2338 | Tool-result pruning markers and image stripping/shrinking | port |
| `agent/compaction/modes/*.py` | 2648 | Manual `/compress`, native Responses compaction, prepare-ahead | port |
| `agent/compaction/persistence/*.py` | 2758 | Session-DB rows, cross-process lease/lock, recovery | port with the session-store area |
| `agent/compaction/conversation_compression.py`, `agent/compaction/turn/*.py`, `agent/compaction/session.py`, `agent/compaction/turn_state.py`, `agent/compaction/turn_state_access.py`, `agent/compaction/ui/*.py` | 7370 | Per-turn glue and user-facing notices | port |
| `agent/compaction/__init__.py`, `agent/compaction/facts.py`, `agent/compaction/protocols.py`, `agent/compaction/host_views.py`, `agent/compaction/host_defaults.py`, `agent/compaction/_engine_bindings.py`, `agent/compaction/_in_place.py` | 1595 | Python seams: protocols, typed views of the agent object | merge into the modules above; `_in_place` keeps one behaviour (retired key warning) |

### Media (image, audio, video parts)

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/image_routing.py`, `agent/image_replay.py`, `agent/image_eviction_policy.py`, `agent/media_input.py`, `agent/native_video.py`, `agent/vision_message_prep.py` | 3029 | Native-vs-text image routing, replay, size limits, audio/video parts | port as `llm/media` |
| `agent/image_gen_provider.py`, `agent/image_gen_registry.py` | 192 | Image *generation* provider ABC | drop from this area: owned by the image-gen tool area |

### Adjacent code found outside the named folders

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `hermes_cli/local_runtime/*.py`, `hermes_cli/web_routers/local_models.py`, `hermes_cli/web_routers/models.py` | 7260 | Managed llama.cpp server (hardware probe, GGUF, download, supervise) behind the `llamacpp` route | separate area/decision (report); `llm` only needs the endpoint resolver |
| `hermes_cli/proxy/*.py`, `hermes_cli/proxy/adapters/*.py` | 1009 | Local OpenAI-compatible proxy re-serving an OAuth subscription | port later, own slice |
| `agent/proxy_sources/*.py`, `hermes_cli/subcommands/egress.py` | 985 | iron-proxy egress credential injection | belongs to the security/sandbox area |
| `agent/iteration_summary/*.py`, `agent/model_guidance/*.py` | 120 | Iteration-limit summary call; model-family prompt text | belongs to the agent-loop/prompt area |

### Compat shims

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/{context_compressor*,conversation_compression*,native_compaction,...}.py`, `agent/compaction/{context_pin,conversation_compression_*,...}.py` | 2788 | 64 generated 34-line `moved to` forwarders (`scripts/move/generate_shims.py`) | drop: compat shim (SHIM) |

### Conversation-loop files that touch the LLM call (owned by the agent-loop area)

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `agent/turn_*.py` | 9555 | Turn assembly, request assembly, finalisation, tool round. `turn_request_assembly.py`, `turn_context.py`, `turn_failure_copy.py`, `turn_final_response.py` call into this area | belongs to the agent-loop area; the `llm` call boundary is in section 5 |

Total listed: 196518 lines in 594 files.

## 3. Behaviour checklist

### 3A. Config keys and provider resolution

- [x] LLM-001 `model` in `config.yaml` may be a string (model id) or a mapping `{default|model, provider, base_url, api_key|api, key_env, api_mode, openai_runtime, context_length, ...}`; `model.model` is read as `default` (hermes_cli/runtime_provider.py:664)
- [x] LLM-002 A dict-valued `model.default` is split into model and provider; root-level legacy keys and `model.api_base` are folded into the `model` block (hermes_cli/runtime_provider.py:664, hermes_cli/config_model_section.py:1)
- [x] LLM-003 With no model configured and `model.base_url` on `localhost`/`127.0.0.1`, the single model the server lists is auto-selected (hermes_cli/runtime_provider.py:647, :683)
- [x] LLM-004 Requested provider precedence: explicit argument, then `model.provider`, then env `HERMES_INFERENCE_PROVIDER`, then `auto` (config beats env) (hermes_cli/runtime_provider.py:693)
- [x] LLM-005 Resolution ladder order is behaviour: (1) `providers.<name>.enabled: false` guard, (2) name shortcuts `moa`, anthropic on an azure.com URL, `azure-foundry`, vertex aliases, (3) named custom provider / llamacpp / direct alias, (4) local-endpoint bypass, (5) explicit key/URL, (6) credential pool, (7) OAuth, minimax-oauth, external process, anthropic env, bedrock, api-key registry, (8) OpenRouter/custom fallback, (9) `openai_runtime` overlay (hermes_cli/runtime_provider.py:1424, :1509) <!-- packages/llm/route_matrix_tests.blood (recorded upstream answers) -->
- [x] LLM-006 Disabled provider error: `provider 'X' is disabled in config (providers.X.enabled: false)` (hermes_cli/runtime_provider.py:1279)
- [x] LLM-007 A local alias (`ollama`, `vllm`, ...) with no endpoint anywhere fails with `provider 'X' has no endpoint configured, so the request is not sent anywhere (it would otherwise fall back to OpenRouter). Set providers.X.base_url or model.base_url in config.yaml.` code `missing_base_url` (hermes_cli/runtime_provider.py:1290)
- [x] LLM-008 Provider `auto`/unset plus a non-cloud `model.base_url` (not openrouter.ai, anthropic.com, openai.com by host) goes to the OpenAI-compatible custom path and never picks up cloud keys from env (hermes_cli/runtime_provider.py:1383)
- [x] LLM-009 A named provider that no rung can serve fails with `No usable credentials for provider 'X'. Run `hermes auth add X` to sign in.` or a cooldown/billing message; it does not fall back to OpenRouter (hermes_cli/runtime_provider.py:1491)
- [x] LLM-010 Bare `custom` with no key at all fails with `provider 'custom' resolved without credentials (no endpoint or API key configured). ...` code `missing_api_key` (hermes_cli/runtime_provider.py:1471)
- [x] LLM-011 `provider: openai` is rewritten to `custom` with endpoint = explicit URL, else `OPENAI_BASE_URL`, else `https://api.openai.com/v1`, unless a `providers.openai` entry exists (hermes_cli/runtime_provider_custom.py:1098-1116)
- [x] LLM-012 The typed alias `openai` resolves to `openrouter` in the alias table, but host inference of api.openai.com stays `openai` (hermes_cli/providers.py:146-170, `_HOST_IDENTITY_ALIAS_EXCEPTIONS`)
- [x] LLM-013 All provider aliases in the table of section 4.1 and `_ALIAS_GROUPS` resolve case-insensitively (hermes_cli/providers.py:140-170, :400)
- [ ] LLM-014 api_mode values: `chat_completions`, `codex_responses`, `anthropic_messages`, `bedrock_converse`, `codex_app_server` (plus modes registered by plugin transports) (hermes_cli/runtime_provider.py:142, :176) — open: `codex_app_server` answers "not ported yet"; the other modes are chosen as upstream does (route_matrix_tests.blood)
- [x] LLM-015 api_mode spelling aliases accepted: `openai|openai_chat|openai-chat|chat-completions|chatcompletions` -> chat_completions; `responses|openai_responses|openai-responses` -> codex_responses; `anthropic|anthropic-messages|messages` -> anthropic_messages; `bedrock|bedrock-converse` -> bedrock_converse (hermes_cli/config_providers.py:41)
- [x] LLM-016 Host-mandated modes: api.x.ai, cli-chat-proxy.grok.com, api.meta.ai, api.router.com, official OpenAI hosts -> codex_responses; api.anthropic.com or a path ending `/anthropic[/v1]` or api.kimi.com `/coding` -> anthropic_messages; api.actual.inc -> chat_completions; `bedrock-runtime.*.amazonaws.com` -> bedrock_converse; exact hostname match only (hermes_cli/runtime_provider.py:135-173, hermes_cli/providers.py:460-485)
- [x] LLM-017 A persisted `model.api_mode` is honoured only when `model.provider` matches the resolved provider (no leak across switches) (hermes_cli/runtime_provider.py:251-262)
- [x] LLM-018 Plain `custom`: persisted `codex_responses` on a non-OpenAI host is ignored with an info log (hermes_cli/runtime_provider.py:229)
- [x] LLM-019 A provider's declared `anthropic_messages` is kept only on its own endpoint; a custom `base_url` elsewhere falls to chat_completions (hermes_cli/runtime_provider.py:188-227)
- [x] LLM-020 Azure Foundry upgrades GPT-5.x/codex/o1-o4 deployments to codex_responses unless mode is anthropic_messages (hermes_cli/runtime_provider.py:305, hermes_cli/models_catalog_static.py:724)
- [x] LLM-021 OpenCode Zen/Go pick api_mode per model and add or remove `/v1` to match (hermes_cli/runtime_provider.py:316, :630; hermes_cli/runtime_provider_custom.py:1148-1180)
- [x] LLM-022 `model.openai_runtime: codex_app_server` rewrites api_mode for `openai`, `openai-codex` and named custom providers only (hermes_cli/runtime_provider.py:345)
- [x] LLM-023 `providers.<name>` entry keys: `name, api|url|base_url, api_key, key_env (api_key_env), key_cmd, api_mode|transport, model, default_model, models, models_discovered, context_length, rate_limit_delay, request_timeout_seconds, stale_timeout_seconds, discover_models, extra_body, extra_headers, capabilities, ssl_ca_cert, ssl_verify, catalog_provider, session_affinity_header, gemini_api, enabled`; unknown keys warn once (hermes_cli/config_providers.py:119-130, :195)
- [x] LLM-024 camelCase `apiKey, baseUrl, apiMode, keyEnv, apiKeyEnv, ...` are mapped to snake_case with a one-time warning (hermes_cli/config_providers.py:103)
- [x] LLM-025 Legacy `custom_providers:` list is read together with `providers:`; `providers:` wins; custom ids are `custom:<slug>` where slug = provider key or lowercased name with spaces -> `-` (hermes_cli/config_providers.py:291-372, hermes_cli/providers.py:580-640)
- [x] LLM-026 A `providers.<name>` block without an endpoint only tunes the built-in of that name; it does not shadow its transport (hermes_cli/providers.py `resolve_user_provider`, ~:560)
- [x] LLM-027 A `providers.<name>` block unknown to the registry but with an endpoint is a usable provider (hermes_cli/auth_declared_providers.py:59)
- [x] LLM-028 `key_env` names the env var holding the key; a declared `key_env` that is empty raises instead of silently sending another key (hermes_cli/runtime_provider_missing_key.py:1)
- [x] LLM-029 `key_cmd` mints a key from a command's stdout and caches it until expiry (agent/command_token_source.py:1-166)
- [x] LLM-030 Env keys are host-gated: `OPENAI_API_KEY` goes only to OpenAI hosts or the exact `OPENAI_BASE_URL`; `OPENROUTER_API_KEY` only to openrouter; otherwise a `<VENDOR>_API_KEY` derived from the hostname label (hermes_cli/runtime_provider.py:572-608)
- [x] LLM-031 OpenRouter/custom base-URL precedence and `OPENROUTER_BASE_URL`, `CUSTOM_BASE_URL`, `OPENAI_BASE_URL` handling (hermes_cli/runtime_provider_backends.py:231-309)
- [x] LLM-032 No-auth local endpoints get a placeholder key (`no-key-required`; LM Studio and Actual-local use their own placeholders) so the client still sends a bearer (hermes_cli/runtime_provider_custom.py:1089, hermes_cli/auth_constants.py:120-126)
- [x] LLM-033 Per-provider base-URL env overrides exist as listed in section 4.1 (hermes_cli/auth.py:178-245)
- [x] LLM-034 Kimi keys starting `sk-kimi-` select `https://api.kimi.com/coding` (anthropic wire) unless a URL env is set (plugins/model-providers/kimi-coding/__init__.py:40)
- [x] LLM-035 Z.AI auto-detects the working endpoint for a key by probing and caches it (hermes_cli/auth_zai_kimi.py:1, plugins/model-providers/zai/__init__.py:61)
- [x] LLM-036 LM Studio URLs ending `/api/v1`, `/api`, `/v1` normalise to `<root>/v1`, default `http://127.0.0.1:1234` (plugins/model-providers/lmstudio/__init__.py:26)
- [x] LLM-037 Actual: a bare hosted or loopback root gets `/v1` appended (hermes_cli/auth.py:134-145)
- [ ] LLM-038 `$HERMES_HOME/plugins/model-providers/<name>/` overrides a bundled provider of the same name (providers/__init__.py, plugins/model-providers/README.md:25-35) <!-- open: a folder there is listed by `hermes plugins` but its provider profile is not read -->
- [x] LLM-039 Resolution-time fallback: only an auth failure of the primary walks `fallback_providers`; `ValueError` (typo, bad config) propagates; if every entry fails the primary error is raised; logs `Primary provider ... Falling back to p/m` (hermes_cli/runtime_provider.py:1616)
- [x] LLM-040 `hermes --provider X --base-url URL` sends X's own key (one stored for that URL first) to URL (hermes_cli/runtime_provider.py:1584)
- [x] LLM-041 Vertex missing-credential error text names `GOOGLE_APPLICATION_CREDENTIALS`, `VERTEX_CREDENTIALS_PATH`, ADC and the `vertex:` config block (hermes_cli/runtime_provider.py:1321)
- [ ] LLM-042 Custom entry `ssl_verify` / `ssl_ca_cert` and `extra_headers` apply to every client for that endpoint; header values are never logged (hermes_cli/config_providers.py:441-541, hermes_cli/runtime_provider_custom.py:213) — open: Blood's HTTP client has one trust store for all connections (`std.sys.TlsRoots`), no CA file or bundle per request or client, no client certificate (mutual TLS) and no way to switch verification off; `SSL_CERT_FILE` is not read by that store. So `client_cert`/`client_key` are refused, and `ssl_ca_cert`/`ssl_verify: false` are said to have no effect.
- [x] LLM-043 `session_affinity_header` names a header that carries a stable conversation key to a relay (hermes_cli/config_providers.py:543, agent/opencode_affinity.py:1)
- [x] LLM-044 `model_overrides`, `model_aliases` config maps override metadata and define short model names (hermes_cli/config_defaults.py:1968, hermes_cli/runtime_provider_custom.py:1118)

### 3B. `chat_completions` request and response

- [x] LLM-045 Request is `{model, messages[, temperature][, timeout][, tools]}` plus profile and config extras; `request_overrides` win last (`extra_body` inside them is merged) (agent/transports/chat_completions.py:346, :732)
- [x] LLM-046 Temperature: profile `fixed_temperature` beats caller; the omit sentinel sends none (Kimi) (agent/transports/chat_completions.py:346)
- [x] LLM-047 Internal message keys never reach the wire: `codex_reasoning_items, codex_message_items, tool_name, effect_disposition, timestamp, platform_message_id, message_id, api_content, anthropic_content_blocks, bedrock_content_blocks`, message uid/data-use markers, and any key starting `_` (agent/transports/chat_completions.py:41, :443)
- [x] LLM-048 Tool results lose `name`; assistant `tool_calls: []` or `null` is removed; Responses fields `call_id, response_item_id, _codex_output_index` are removed, `id` filled from `call_id` if missing and `tool_call_id` re-paired (agent/transports/chat_completions.py:443-572)
- [x] LLM-049 Reasoning keys `reasoning_content, reasoning, reasoning_details` are replayed only on routes that read them; private `<provider>.native_assistant` details go only to the declaring profile (agent/transports/chat_completions.py:225, :609; agent/message_sanitization.py `route_reasoning_carriers`)
- [x] LLM-050 Gemini `extra_content.thought_signature` (or `.google.thought_signature`) is replayed only for gemini/gemma models, gemini/vertex providers, Google hosts or opted-in profiles; blank signatures are dropped (agent/transports/chat_completions.py:191-260)
- [x] LLM-051 Mistral routes remap tool call ids to 9 base62 chars from SHA-256, consistently on call and result (agent/transports/chat_completions.py:385-442)
- [x] LLM-052 Native mistral.ai (not `/openai/v1`) sends assistant reasoning as a leading `thinking` content part (agent/transports/chat_completions.py:403-430)
- [x] LLM-053 Claude models on this wire get inline data-URL image media types relabelled from the bytes (agent/transports/chat_completions.py:573)
- [x] LLM-054 System role becomes `developer` when the route's compat says so (agent/transports/chat_completions.py:304; agent/request_compat.py:1-109)
- [x] LLM-055 Output cap precedence: ephemeral recovery value, then `max_tokens`, then profile cap; parameter name `max_tokens` vs `max_completion_tokens` chosen per route; Gemini thinking models get the cap raised (agent/transports/chat_completions.py:183, :313; providers/base.py:635)
- [x] LLM-056 `request_compat.unsupported_params` are removed from the final kwargs (agent/transports/chat_completions.py:341)
- [x] LLM-057 `prompt_cache_key` is added only where the route supports it; content-addressed over static system prompt + tools + cache scope; caller keys are bounded to 64 chars (agent/transports/chat_completions.py:78-117)
- [x] LLM-058 Moonshot models get tool schemas rewritten to Moonshot's JSON-Schema subset; Gemini models get required `$ref` loops cut (agent/transports/chat_completions.py:346, agent/moonshot_schema.py:1)
- [x] LLM-059 Unregistered providers use flag paths: Kimi `reasoning_effort` + `thinking.type`, TokenHub `reasoning_effort`, OpenRouter `extra_body.provider`/pareto plugin, generic `extra_body.reasoning={enabled,effort}` (default medium), Gemini `thinking_config` (agent/transports/chat_completions.py:645-731) <!-- hermes.llm · chat_request_tests, effort_rows_tests, reasoning_known_tests -->
- [ ] LLM-060 Effort `ultra` is clamped to the OpenAI wire set `none|minimal|low|medium|high|xhigh|max`; managed local models clamp to the chat template's levels (agent/transports/chat_completions.py:159, agent/reasoning_effort.py) — open: the clamp is in (effort_rows_tests); the levels of managed local models need the local runtime wired as a provider and its catalogue entries carrying them
- [x] LLM-061 Native Gemini base URLs keep only `thinking_config, thinkingConfig, max_output_tokens` from extra_body (agent/transports/chat_completions.py:768) <!-- hermes.llm · wire/gemini_tests "of a configured extra_body only the thinking settings and the cap reach Google" -->
- [x] LLM-062 Response normalises to content, tool calls, finish_reason (default `stop`; integers accepted), reasoning, `reasoning_content`, `reasoning_details`, `extra_content`, declared reasoning carriers, usage (agent/transports/chat_completions.py:778)
- [x] LLM-063 A structured `refusal` with no text and no tool calls becomes the reply with finish_reason `content_filter` (agent/transports/chat_completions.py:270, :815)
- [x] LLM-064 Tool calls missing a function or name are dropped; missing arguments become `"{}"`; missing id is filled later by the loop (agent/transports/chat_completions.py:833, agent/transports/types.py:16-30)
- [x] LLM-065 xAI: tool `tool_search` is aliased to `hermes_tool_search` on the wire and mapped back (agent/transports/chat_completions.py:37-60)
- [x] LLM-066 Invalid response (retried): no choices, provider error finish_reason, or the router shim (sole content exactly `Connect timeout, please try again later.`, no tool calls, no completion tokens) (agent/transports/chat_completions.py:120-156, :858)
- [x] LLM-067 A streamed text that is still a prefix of that shim is held back from the UI (agent/transports/chat_completions.py:132)
- [x] LLM-068 Cache stats read `prompt_tokens_details.cached_tokens|cache_write_tokens` or DeepSeek `prompt_cache_hit_tokens` (agent/transports/chat_completions.py:866)
- [x] LLM-069 Per-profile body quirks in section 4.1 are applied exactly (plugins/model-providers/*/__init__.py) <!-- hermes.llm · chat_request_tests, effort_rows_tests: every registered provider against upstream's recorded bodies -->

### 3C. Streaming, tool-call deltas, watchdogs

- [x] LLM-070 Chat streams send `stream: true` (plus usage via `stream_options`); a 400/422 naming `stream_options` as unknown retries without it and remembers for the route (agent/chat_completion_helpers.py:2285, :3450)
- [x] LLM-071 Delta fields consumed: `content`, `reasoning_content` or `reasoning` (also from unknown extras), `reasoning_details`, `refusal`, `tool_calls`, `usage`, `finish_reason`; choiceless chunks may carry usage/finish (agent/chat_completion_helpers.py:2903-3107)
- [x] LLM-072 Empty `{}` usage never replaces real counts (agent/chat_completion_helpers.py:2980, :3000)
- [x] LLM-073 Tool-call delta assembly by `index`; a new id at a reused index opens a new call only if it is named and either the name differs or current args are bracket-closed (Ollama, LM Studio, Kimi, MiniMax quirks) (agent/chat_completion_helpers_tool_calls.py:36-72)
- [x] LLM-074 Integer tool-call ids are stringified; object-valued `arguments` are JSON-encoded; `extra_content` and `function.thought_signature` are kept (agent/chat_completion_helpers_tool_calls.py:72-123)
- [x] LLM-075 Tool-start notification fires once per call when its name is first complete (agent/chat_completion_helpers_tool_calls.py:118)
- [x] LLM-076 After tool calls begin, further text is suppressed from display (tool preambles) but still recorded (agent/chat_completion_helpers.py:3040-3060, :2716)
- [x] LLM-077 Unparseable args: with finish_reason, repair JSON; if unrepairable and not ending `}`/`]`, turn into `finish_reason: length`; with none, treat as truncated (agent/chat_completion_helpers.py:3152)
- [x] LLM-078 Stream ends with no finish_reason and nothing delivered -> `Provider returned an empty stream with no finish_reason (possible upstream error or malformed SSE response).` (retryable) (agent/chat_completion_helpers.py:3207)
- [x] LLM-079 Clean EOF with partial tool args, or text without finish_reason and without usage -> partial stub with `finish_reason=length` so the loop continues instead of accepting it (agent/chat_completion_helpers.py:2222, :3215-3230)
- [x] LLM-080 Runaway repetition in content/reasoning cuts the stream, reported as `length` and flagged (agent/chat_completion_helpers.py:3050, :3110)
- [x] LLM-081 Provider errors encoded as stream text or SSE-looking frames are turned into errors with status code; SSE-looking pending text is held (agent/chat_completion_helpers.py:102-360)
- [x] LLM-082 A server that returns a full response to `stream:true` switches the route to non-streaming and replays content as deltas (agent/chat_completion_helpers.py:3114-3143)
- [x] LLM-083 In-call stream retries: `HERMES_STREAM_RETRIES` (default 2) for timeouts, connection errors, SSE parse errors, empty streams; not after visible text was delivered, except mid tool call, which shows a reconnect notice and resends (agent/chat_completion_helpers.py:3450-3530, :3586) <!-- hermes.llm · a stream lost inside a tool call or before anything to read is opened again, one lost in an answer is not -->
- [x] LLM-084 Cert verification failures are not treated as transient (agent/chat_completion_helpers.py:3460)
- [x] LLM-085 Pre-delta 5xx on chat_completions: one non-streaming probe per 60 s to surface the real error or deliver the answer, without latching non-streaming; skipped for llama.cpp and `x-should-retry: false` (agent/chat_completion_helpers.py:3529, :79)
- [x] LLM-086 Streaming is turned off for the route on: empty SSE keepalive frame, "stream not supported", Anthropic out-of-order events, Bedrock IAM denial of InvokeModelWithResponseStream; each prints its warning (agent/chat_completion_helpers.py:3400-3449); config `display.streaming: false` also disables <!-- hermes.llm.wire · a route that cannot stream says why once: events in the wrong order, and a Bedrock account that may not; anthropic messages: an endpoint that cannot stream is asked for the whole answer, and remembered; chat_config_tests (model.streaming: false, the setting upstream reads for this) -->
- [x] LLM-087 Single-writer rule: only the newest attempt may emit deltas; superseded chunks are dropped (agent/stream_delivery.py:365-430, agent/chat_completion_helpers.py:2658-2698) <!-- hermes.llm · a stream lost inside a tool call or before anything to read is opened again, one lost in an answer is not; attempts run one after the other: the next begins when the reader of the last has returned, so no old stream can write -->
- [x] LLM-088 `<think>`, `<thinking>`, `<reasoning>`, `<thought>`, `<REASONING_SCRATCHPAD>`, `<mm:think>` and CJK variants are scrubbed from visible streamed text, only at block boundaries; unterminated blocks are discarded at end (agent/think_scrubber.py:24-188)
- [x] LLM-089 Socket timeouts: total = `providers.<p>.request_timeout_seconds` (per model) else `HERMES_API_TIMEOUT` 1800; read = `HERMES_STREAM_READ_TIMEOUT` 120 (raised to total on local endpoints, or to the stale timeout); connect 30 (<=60 when configured) (agent/chat_completion_helpers.py:2770)
- [x] LLM-090 Stale-stream timeout: `providers.<p>.stale_timeout_seconds` wins; else `HERMES_STREAM_STALE_TIMEOUT` or provider default or 180 s, raised to 240/300 above 50k/100k est. tokens and floored for reasoning models, capped at half the remaining run budget (>=60 s) (agent/chat_completion_helpers.py:609-690, agent/reasoning_timeouts.py) <!-- hermes.llm · the budget of `agent.run_budget_seconds` counts from the first request of the turn -->
- [x] LLM-091 Local endpoints: stale default `agent.local_stream_stale_timeout` 900 s or `HERMES_LOCAL_STREAM_STALE_TIMEOUT` (agent/chat_completion_helpers.py:621)
- [x] LLM-092 `HERMES_STREAM_STALE_GIVEUP` consecutive stale attempts abort with `Provider has been unresponsive (no response received) for N consecutive stale attempts — ...`; an interrupt after >=30 s without output counts as one (agent/chat_completion_helpers.py:558-608)
- [x] LLM-093 Opt-in `agent.stream_max_lifetime` caps one attempt's total duration (agent/stream_max_lifetime.py:1-74) <!-- hermes.llm.wire · stale_tests (an answer that never ends is cut at `agent.stream_max_lifetime`), hermes.llm · chat_timeouts_tests (the setting is read) -->
- [x] LLM-094 Codex watchdogs: first-event 120 s (`HERMES_CODEX_TTFB_TIMEOUT_SECONDS`, 0 disables; `_DISABLE_ABOVE_TOKENS` 10000, `_STRICT`, `_MAX_SECONDS`), event idle 12/60/120/180 s by context (`HERMES_CODEX_EVENT_STALE_TIMEOUT_SECONDS`), first progress 300 s, hard 1500 s (`HERMES_CODEX_HARD_TIMEOUT_SECONDS`), stale floors 600/900/1200 s above 10k/50k/100k tokens, 300 s floor for effort >= high (agent/chat_completion_helpers.py:413-440, :1136-1260) <!-- hermes.llm · a Codex stream gets its time by phase, by the size of the request and by the effort; hermes.llm · the HERMES_CODEX settings change each time, 0 switches it off and nonsense counts as unset; hermes.llm · before the model begins only the start counts, afterwards the last event; hermes.llm.wire · a Codex stream is given up by phase: without an event, and in a gap between two; the stale floors bound any silence, the hard limit the whole call: an answer that keeps coming is not cut at the stale time as upstream does; a local server keeps the patience of local servers between events too -->
- [x] LLM-095 Long silences show a status line "waiting ... (watchdog fires in Ns)"; gateway gets heartbeats every ~15 s (agent/chat_completion_wait_notice.py:14-94, agent/chat_completion_stream_monitor.py:418) <!-- hermes.agent · a silent model is named after a minute, once more before the call is given up, and no longer when it speaks (a sign of life every half minute, not every 15 s); hermes.llm · chat_timeouts_tests (`patience`) -->
- [x] LLM-096 Interrupt closes the stream/socket promptly and interrupts backoff sleeps (0.1 s steps) (agent/chat_completion_stream_monitor.py:630, agent/chat_completion_helpers.py:2297)
- [ ] LLM-097 Every metered attempt is booked exactly once, including discarded and killed ones (agent/chat_completion_stream_monitor.py:86-170) <!-- open: an answer that arrived is booked once; an attempt that was cut off or thrown away reports no tokens here and nothing is estimated for it -->
- [ ] LLM-098 llama.cpp prompt-processing and model-load progress are surfaced and count as liveness (agent/local_prompt_progress.py:1-124, agent/chat_completion_stream_monitor.py:348-405) <!-- open: nothing asks a llama.cpp server for its progress yet; such a server has 900 s of silence instead (`agent.local_stream_stale_timeout`) -->
- [ ] LLM-099 Sleep/suspend time is excluded from timeouts for same-machine servers (agent/sleep_clock.py, agent/chat_completion_stream_monitor.py:406) <!-- void: Blood's monotonic clock is CLOCK_MONOTONIC on Linux and CLOCK_UPTIME_RAW on macOS. Both stand still while the computer sleeps, so no time limit counts it -->
- [x] LLM-100 Interim assistant text (including Codex `phase=commentary`) is delivered mid-turn once, de-duplicated against streamed text (agent/stream_delivery.py:125-362) <!-- hermes.llm.wire · what Codex tells between its steps is shown apart from the answer and is no part of it -->
- [x] LLM-101 Iteration-limit summary call; empty result text `I reached the iteration limit and couldn't generate a summary.` (agent/chat_completion_helpers.py:2040-2198) <!-- hermes.agent · the iteration cap asks for a summary without tools; a summary that stays empty is said to be missing -->

### 3D. `codex_responses` (OpenAI Responses)

`wire/responses_tests.blood` compares 49 request bodies and 20 streams in “responses bodies equal upstream's” and “responses streams read as upstream reads them”. The same file tests replay refusals, standalone IDs, cron requests captured at the SDK boundary, route settings, cache retention, native search and aliases, split citations, malformed streams and persistent Astra. `wire/loopback_tests.blood` runs “responses: a turn with a tool call”.

- [x] LLM-102 Body: `model, instructions (system prompt; default agent identity), input, store:false, tools + tool_choice:auto + parallel_tool_calls:true`; `-900k` style context suffixes are stripped from the model id (agent/transports/codex.py:907)
- [x] LLM-103 Chat history converts to typed input items: role messages (`type: message` required), `function_call` / `function_call_output` paired by `call_id` (<=64 chars; `fc_` item ids), images as `input_image`, audio as `input_audio` (agent/codex_responses_adapter.py:580-933)
- [x] LLM-104 Encrypted reasoning is requested with `include:["reasoning.encrypted_content"]`, persisted as `codex_reasoning_items` stamped with issuer and model, and replayed only to the same issuer (agent/codex_responses_adapter.py:60-135, :715, :1647)
- [x] LLM-105 `invalid_encrypted_content`: first drop the replayed blobs the request could not verify, then disable replay (agent/codex_responses_adapter.py:129, agent/turn_recovery_codex.py:1-130)
- [x] LLM-106 Azure: only the newest assistant row keeps reasoning items; Azure Foundry post-tool replay sends none (agent/transports/codex.py:656-732)
- [x] LLM-107 Stored assistant `message` items (id, phase) are replayed for prefix-cache hits unless the endpoint quirk drops ids (agent/codex_responses_adapter.py:684-800)
- [ ] LLM-108 `reasoning: {effort, summary:"auto"}` (plus `context:"all_turns"` on eligible api.openai.com models, removed after a 400 naming it); disabled reasoning sends `{effort:"none"}` only where the vocabulary has none, else warns once (agent/transports/codex.py:360-420, :764-823, :839) — open: everything is sent as upstream sends it (effort_rows_tests, responses_tests); the one log line about a model that cannot stop thinking is missing, the wire has no `std.Log`
- [x] LLM-109 Effort vocabulary per route: catalog/profile declared, xAI legacy vs Grok 4.6, legacy GPT for Astra on relays, nothing for chat-era OpenAI models on api.openai.com (agent/transports/codex.py:360-494, agent/reasoning_effort.py) <!-- hermes.llm · effort_rows_tests "each effort becomes what a Responses model takes" -->
- [x] LLM-110 `prompt_cache_key` = `pck_<sha256[:24]>` of (scope, instructions, name-sorted tools), <=64 chars; retention `24h` for Meta and Bedrock Mantle listed models (agent/transports/codex.py:55-72, :419-450, :588)
- [x] LLM-111 Cache scope is stable across compaction rotation; cron session ids drop the timestamp suffix (agent/transports/codex.py:33-55, agent/prompt_cache_scope.py)
- [x] LLM-112 Reserved tool names are aliased with `hermes_` prefix per backend (OpenCode: web_search, search_files; Perplexity: + fetch_url, people_search, finance_search; xAI/OpenAI: tool_search; persistent: clock) and mapped back (agent/transports/codex.py:83-300)
- [x] LLM-113 xAI native `web_search` and OpenAI server-side web search replace the client tool when the search backend selects them (agent/transports/codex.py:177-235)
- [x] LLM-114 Codex backend: headers `session_id`, `x-client-request-id`; no `max_output_tokens`; `prompt_cache_retention` is dropped at the last boundary (agent/transports/codex.py:1085, agent/codex_runtime.py:1430)
- [x] LLM-115 Official Codex endpoint identity: `User-Agent: HermesAgent/<ver>`, `originator: hermes-agent`; other hosts `codex_cli_rs` identity; `ChatGPT-Account-ID` and `x-openai-internal-codex-residency` decoded from the OAuth JWT; a malformed token omits them (agent/codex_headers.py:55-107)
- [x] LLM-116 xAI Responses: `x-grok-conv-id` header and `extra_body.prompt_cache_key`; `service_tier` removed except priority on Grok 4.6 (agent/transports/codex.py:1070-1100)
- [x] LLM-117 Data-use restrictions on messages add `extra_body.provider` policy where the profile supports it (agent/transports/codex.py:495, :1100)
- [x] LLM-118 Preflight rejects unknown request fields and malformed items with `Codex Responses ...` errors; `store` must be false (agent/codex_responses_adapter.py:1412-1592) <!-- hermes.llm.wire · responses preflight refuses malformed overrides before HTTP -->
- [x] LLM-119 Normalise output: message text joined by blank lines, reasoning summaries, function/custom tool calls, encrypted items; `failed|cancelled` status raises `<code>: <message>`; no output raises `Responses API returned no output items` (output_text is used if present) (agent/codex_responses_adapter.py:1779)
- [x] LLM-120 finish_reason: tool_calls, content_filter, `incomplete` (incomplete items, commentary without final answer, reasoning-only from untrusted issuer, leaked tool-call text), `reasoning_deadline_exceeded`, else stop (agent/codex_responses_adapter.py:1850-1877)
- [x] LLM-121 Tool-call text leaked into content (`to=functions.X`, bare `{"cmd":...}`) is discarded and the turn continues (agent/codex_responses_adapter.py:159-187)
- [x] LLM-122 xAI answers found after `<response>` inside reasoning are promoted to content (agent/codex_responses_adapter.py:1825)
- [x] LLM-123 ChatGPT private-use citation tokens are stripped from stored and streamed text (agent/codex_responses_adapter.py:281-325)
- [x] LLM-124 Literal Harmony control tokens in input are neutralised for the Codex backend (agent/codex_responses_adapter.py:188, :369-409)
- [x] LLM-125 Raw video parts raise a typed unsupported-video error; audio only in user messages (agent/codex_responses_adapter.py:202-215, :537)
- [x] LLM-126 Official Codex backend: request bodies zstd-compressed (`agent.codex_request_compression`, default true); a bare 400 resends once as plain JSON (agent/codex_headers.py:125-234) <!-- hermes.llm.wire · ChatGPT's backend gets its requests compressed, and once more as they are when it refuses that -->
- [ ] LLM-127 `agent.codex_websocket` (default true, ChatGPT login only): one WebSocket per session, `previous_response_id` with only new items when provably a continuation, header `openai-beta: responses_websockets=2026-02-06` (agent/transports/codex_websocket.py:1-60, :315) <!-- open: answers stream over HTTP, which upstream falls back to as well -->
- [ ] LLM-128 WebSocket limits: open 10 s, first frame 30 s, max age 55 min, idle 10 min, ping after 20 s idle, 2 failures then HTTP for that agent; non-http proxy or `llm_http_response` hooks force HTTP (agent/transports/codex_websocket.py:40-55, :315) <!-- open: answers stream over HTTP, which upstream falls back to as well -->
- [x] LLM-129 Responses SSE is assembled from raw events (not an SDK final object); `type: error` frames raise with code/message/param (agent/codex_runtime.py:1039, :1073-1430)
- [x] LLM-130 Terminal event missing: retried stream; a completed answer is returned rather than retried; an answer cut mid-sentence is marked for continuation (agent/codex_runtime.py:1454, :1474) <!-- hermes.llm.wire · how a broken responses stream ends; hermes.agent · a lost connection continues after the shown text and never repeats it -->
- [x] LLM-131 Post-terminal SSE drain bounded by `agent.stream_drain_timeout` (2.0 s) (agent/codex_runtime.py:40-60) <!-- hermes.llm.wire · an answer that is complete does not wait for the server to hang up; nothing here reads on after the end, so the limit is always 0 and the setting has nothing to change -->
- [x] LLM-132 Persistent mode (`reasoning_effort: persistent`, GPT-6.3 Astra): Codex OAuth sends `reasoning.effort="disabled"`; public API sends `reasoning.experimental.persistent.deadline="24h"` plus `clock` tool; timing items replayed (agent/transports/codex.py:304-360, agent/codex_persistent_turn.py:1-774)
- [ ] LLM-133 Client-side `video_read` tool for video-capable models on api.openai.com only (agent/transports/video_read.py:1-404) <!-- open: not ported. Films go along as `video_url`, or as pictures with their sound (LLM-441) -->
- [ ] LLM-134 Codex account catalog drives speed tiers (`fast`, `ultrafast`) and `daybreak` efforts; `agent.service_tier`, `agent.daybreak` (agent/codex_service_tiers.py:1-418) <!-- open: the account's catalogue is not read; tiers and efforts come from the built-in table -->

### 3E. `codex_app_server` runtime (optional hand-off of a whole turn to the `codex` CLI)

- [ ] LLM-135 `/codex-runtime` (and `/model --runtime`) accepts `auto` or `codex_app_server`; synonyms `on`/`codex`/`enable` mean `codex_app_server`, `off`/`default`/`disable`/`hermes` mean `auto`; the reply says which tools exist only on the default runtime (hermes_cli/codex_runtime_switch.py) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-136 Requires `codex` 0.125.0 or newer; the binary is checked before the runtime is enabled (agent/transports/codex_app_server.py:24, :360)
- [x] LLM-137 Wire is newline-delimited JSON-RPC 2.0 over stdio of `codex app-server`; `initialize` then `initialized` handshake (agent/transports/codex_app_server.py:1, :163)
- [x] LLM-138 Child env is the served profile's LLM credentials only (no gateway, GitHub or infra secrets); `CODEX_HOME` honoured; `RUST_LOG` defaults to `warn` (agent/transports/codex_app_server.py:99-140)
- [ ] LLM-139 Closing kills the whole process tree, including stdio MCP grandchildren; transport loss raises error code -32000 (agent/transports/codex_app_server.py:56-85, :179-189) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-140 Permission profile maps `auto`→`workspace-write`, `approval-required`→`read-only-with-approval`, `unrestricted`/`yolo`→`full-access` (agent/transports/codex_app_server_session.py:40)
- [ ] LLM-141 `thread/start` (15 s) or `thread/resume` (15 s); the thread id is stored on the Hermes session row and a failed resume fails closed instead of starting a fresh thread (agent/transports/codex_app_server_session.py:300-340, agent/codex_runtime.py:626-648) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [ ] LLM-142 A client that exited between turns is respawned and the same thread resumed, with a redacted stderr tail in the log (agent/transports/codex_app_server_session.py:_drop_exited_client) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-143 Turns use `turn/start`; a mid-turn user steer uses `turn/steer` with `expectedTurnId` (10 s); interrupt uses `turn/interrupt` (5 s) (agent/transports/codex_app_server_session.py:357-375, :741)
- [ ] LLM-144 After a tool result, 90 s without events logs one warning and keeps waiting until the turn deadline (agent/transports/codex_app_server_session.py:502, :550-565) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-145 `item/commandExecution/requestApproval` and `item/fileChange/requestApproval` go to the Hermes approval prompt with no "always allow" option; choice once→`accept`, session/always→`acceptForSession`, no callback or callback error→`decline` (agent/transports/codex_app_server_session.py:798-828, :893) <!-- hermes.llm · a yes for always lasts one Codex session, and where nobody answers Codex hears no -->
- [x] LLM-146 `item/permissions/requestApproval` is always declined; MCP elicitation is accepted only for server `hermes-tools`; unknown server requests get JSON-RPC error -32601 `Unsupported method: <m>` (agent/transports/codex_app_server_session.py:748-785)
- [x] LLM-147 Expired login is reported with a hint to run `codex login`; `contextWindowExceeded` is detected as a context error (agent/transports/codex_app_server_session.py:179, :852)
- [ ] LLM-148 Codex items are projected into Hermes history as assistant tool calls plus tool results (command, fileChange, mcpToolCall, dynamicToolCall, webSearch) with deterministic call ids (agent/transports/codex_event_projector.py:18) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [ ] LLM-149 Token usage from `thread/tokenUsage/updated` feeds session accounting; `thread/compacted` or a `contextCompaction` item records a compaction (agent/transports/codex_app_server_session.py:866-890, agent/codex_runtime.py:166, :281) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-150 Hermes tools are exposed to codex as MCP server `hermes-tools`: web_search, web_extract, vision_analyze, image_generate, skill_view, skills_list, text_to_speech, kanban_* (agent/transports/hermes_tools_mcp_server.py:32, :65) <!-- hermes.mcp · another agent lists and calls the tools meant for it -->
- [ ] LLM-151 Enabling the runtime migrates Hermes MCP server config and plugins into `~/.codex/config.toml` (hermes_cli/codex_runtime_plugin_migration.py) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-152 A dispatcher-owned kanban worker gets sandbox `workspace-write`, the kanban root as the only extra writable root, and network off (agent/transports/codex_app_server.py:115-135)
- [x] LLM-153 Per-turn reasoning effort and service tier are forwarded; Hermes system prompt goes as `developerInstructions` (agent/codex_runtime.py:611, :690, :726)

### 3F. `anthropic_messages`

`wire/anthropic_tests.blood` compares 43 request bodies against upstream's converter, tests screenshot eviction, interleaved thinking/tool replay, stream endings, endpoint URLs/headers/betas, tool choice, context clamping and client timeouts. `wire/loopback_tests.blood` runs tool-call streaming with non-stream fallback, eager tool-argument fallback and same-origin/cross-origin redirects. Claude subscription OAuth is not ported: `LLM-174..176` by decision (this program does not pose as another vendor's client), and with them the OAuth Bearer case of `LLM-173`.

- [x] LLM-154 Request is `{model, messages, max_tokens, system?, tools?, tool_choice?}`; system messages move to `system` (string, or block list when a block has `cache_control`) (agent/anthropic_adapter.py:840-890, agent/anthropic_message_convert.py:766-800)
- [x] LLM-155 `max_tokens` defaults to the model's output ceiling (table, default 128000), must be a positive finite number, and is clamped to `context_length - 1` (agent/anthropic_adapter.py:133-180, :868-870)
- [x] LLM-156 Model id: leading `anthropic/` stripped; Claude version dots become hyphens except Bedrock ids, preserve-dots providers and Nous Portal (agent/anthropic_message_convert.py:106-124, agent/anthropic_endpoints.py:123)
- [x] LLM-157 `tool_choice`: unset/`auto`→`{type:auto}`, `required`→`{type:any}`, a name→`{type:tool,name}`, `none` drops `tools` (agent/anthropic_adapter.py:837, :878-884)
- [x] LLM-158 Tools become `{name, description, input_schema}` with normalised schema; a duplicate name is dropped with a warning (agent/anthropic_message_convert.py:135-177)
- [x] LLM-159 Tool ids are sanitised to `[a-zA-Z0-9_-]` (agent/anthropic_message_convert.py:126-134)
- [x] LLM-160 `tool_use` without a `tool_result` in the next user turn (and the reverse) is removed, leaving `(tool call removed)` / `(tool result removed)` (agent/anthropic_message_convert.py:514-552)
- [x] LLM-161 Consecutive same-role messages are merged as blocks (strings are never concatenated, to keep the cache prefix stable); a leading assistant turn gets a filler user turn (agent/anthropic_message_convert.py:553-581, :710-724)
- [x] LLM-162 Blank text blocks are dropped or replaced (`(empty)`, `(empty message)`, `(no output)`) as the last pass (agent/anthropic_message_convert.py:24, :743-765)
- [x] LLM-163 OpenAI `image_url` parts become `image` blocks (base64 or URL) (agent/anthropic_message_convert.py:178-228)
- [x] LLM-164 Old tool-result screenshots are replaced by `[screenshot removed to save context]` once image-count or byte budgets are exceeded (agent/anthropic_message_convert.py:659-709)
- [x] LLM-165 Signed thinking blocks replay unchanged and in original order around `tool_use`; unsigned or invalidated ones are demoted to text or dropped (agent/anthropic_message_convert.py:364-405, :582-599)
- [x] LLM-166 Thinking replay policy by route: unknown third-party relays strip all; Kimi replays as-is; DeepSeek keeps unsigned and strips signed; signed routes keep prior-turn thinking only for models that retain it (Opus 4.5+, Sonnet 4.6+, Haiku 5.5+) else only the in-flight tool loop (agent/anthropic_message_convert.py:614-651, agent/anthropic_thinking_policy.py:39-106)
- [x] LLM-167 Adaptive models send `thinking:{type:adaptive,display:summarized}` + `output_config.effort`; effort map persistent/ultra/max→max, minimal→low, xhigh→max on 4.6 (agent/anthropic_adapter.py:84-108, :807-830)
- [x] LLM-168 Legacy manual-thinking models send `thinking:{type:enabled,budget_tokens}` (xhigh 32000, high 16000, medium 8000, low 4000), `temperature:1`, `max_tokens` at least budget+4096; Haiku before 5.5 gets no thinking (agent/anthropic_adapter.py:80, :98-105, :831-836)
- [x] LLM-169 Reasoning off: `thinking:{type:disabled}`, `between_tools` on Sonnet 5.5, omitted for mandatory-thinking models (fable, mythos, opus 5.5/5.6, sonnet 5.6) and non-Claude (agent/anthropic_adapter.py:110-118, :197-209, :816-820)
- [x] LLM-170 `temperature`, `top_p`, `top_k` are removed for Claude models newer than 4.6 (agent/anthropic_adapter.py:220-228, :887-889)
- [x] LLM-171 Fast mode adds `speed:"fast"` and beta `fast-mode-2026-02-01`, only on first-party Anthropic and supported models (agent/anthropic_adapter.py:246, :890-895)
- [x] LLM-172 Beta header: `interleaved-thinking-2025-05-14`, `fine-grained-tool-streaming-2025-05-14`; `context-1m-2025-08-07` for endpoints that need it (Azure); MiniMax gets neither tool-streaming nor 1M (agent/anthropic_adapter.py:243-248, :397-411)
- [ ] LLM-173 Auth style by endpoint: Kimi coding (claude-code User-Agent), Bearer (MiniMax, Azure etc.), `x-api-key` for third parties, OAuth Bearer for subscription tokens (agent/anthropic_adapter.py:579-598, agent/anthropic_endpoints.py:155-168) <!-- open: by endpoint the key goes as Bearer or `x-api-key` as upstream; the Claude Code User-Agent and subscription tokens are not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-174 OAuth requests add betas `claude-code-20250219,oauth-2025-04-20`, a Claude Code User-Agent version (detected from `claude --version`, floor 2.1.280, fallback 2.1.332) and a first system block `You are Claude Code, Anthropic's official CLI for Claude.` (agent/anthropic_adapter.py:248-365, :779-790) — not ported by decision: this program does not pose as another vendor's client. A subscription token is refused with that reason before anything is sent. <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-175 OAuth requests rewrite "Hermes Agent"→"Claude Code" and "Nous Research"→"Anthropic" in system text while leaving file paths and quoted strings alone (agent/anthropic_adapter.py:718-778) — not ported by decision: this program does not pose as another vendor's client. A subscription token is refused with that reason before anything is sent. <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-176 OAuth tool names go on the wire as `mcp__<name>` (single `mcp_` upgraded), `session_search`→`chat_history_lookup`, `memory`→`context_notes`, unless that collides; replies are mapped back (agent/anthropic_adapter.py:366-396, :687-717, agent/transports/anthropic.py:12-32) — not ported by decision: this program does not pose as another vendor's client. A subscription token is refused with that reason before anything is sent. <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [x] LLM-177 Response: text blocks joined with `\n`, thinking joined with blank line into reasoning, `tool_use` input re-serialised as JSON string, `stop_reason` mapped to OpenAI finish reasons, `stop_details` kept (agent/transports/anthropic.py:61-122)
- [x] LLM-178 A Bedrock guardrail intervention surfaces as `content_filter` even with `stop_reason=end_turn` (agent/transports/anthropic.py:106-113)
- [x] LLM-179 Empty content is valid only for `end_turn` or `refusal`; otherwise the response is invalid and retried (agent/transports/anthropic.py:115-121)
- [x] LLM-180 Cache stats read `cache_read_input_tokens` and `cache_creation_input_tokens` (agent/transports/anthropic.py:123-132)
- [x] LLM-181 Non-loop calls also stream and aggregate, falling back to non-streaming only when the endpoint says streaming is unavailable (agent/anthropic_adapter.py:1085-1172)
- [x] LLM-182 Streams tolerate `usage:null` and uppercase `stop_reason`, and finish at `message_stop` with at most 50 ms of EOF drain (agent/anthropic_adapter.py:948-1084)
- [x] LLM-183 SDK retries are off; client timeouts are read 900 s (or configured) and connect 10 s (agent/anthropic_adapter.py:425-431, :483-497)
- [x] LLM-184 A redirect to a different origin is refused with `Refused a redirect from … to a different origin (…)` and not retried (agent/anthropic_adapter.py:446-482)
- [x] LLM-185 Trailing `/v1` is stripped from the base URL; Azure Anthropic adds query `api-version=2025-04-15` (agent/anthropic_adapter.py:483-497)
- [x] LLM-186 When a tool-argument stream fails to parse, the retry sets `eager_input_streaming:false` on every tool (agent/anthropic_adapter.py:933-947)

### 3G. Bedrock, Vertex, Gemini, Azure

`wire/converse_tests.blood` compares 32 bodies, stream usage, redacted retries and region precedence. “bedrock converse: a turn with a tool call” in `wire/loopback_tests.blood` checks SigV4, cache rejection and IAM fallback. `wire/effort_tests.blood` and `wire/gemini_tests.blood` cover Gemini generations. `wire/vertex_auth_tests.blood` and `wire/azure_auth_tests.blood` exercise profile credentials against fake token responses. Vertex service accounts use OpenSSL. ADC supports local authorized-user files. Managed identity is unported.

- [x] LLM-187 Bedrock routes three ways: bare in-region OpenAI ids → Mantle OpenAI Responses (SigV4 or bearer), Claude → Messages via the Anthropic Bedrock wire, everything else → Converse (hermes_cli/runtime_provider_backends.py:319, agent/bedrock_adapter.py:250-304, :821-832) <!-- hermes.llm.wire · Bedrock distinguishes bare OpenAI ids, Claude with and without bearer, and Converse profiles; bedrock converse: a turn with a tool call -->
- [x] LLM-188 Converse request is `{modelId, messages, system?, inferenceConfig{maxTokens,temperature,topP,stopSequences}, toolConfig{tools[toolSpec]}, guardrailConfig?, additionalModelRequestFields?}`; empty `inferenceConfig` is omitted (agent/bedrock_adapter.py:1474-1522)
- [x] LLM-189 `maxTokens` defaults to the Claude output ceiling for Claude and is omitted for other vendors; sampling params are dropped for newer Claude and xAI Grok (agent/bedrock_adapter.py:110, :1464-1508)
- [x] LLM-190 `cachePoint {type:default}` goes on tools, system and the second-newest message for Claude and Nova; a rejected placement is remembered per model and the request retried without it (agent/bedrock_adapter.py:657-766)
- [x] LLM-191 Redacted reasoning rejected by validation is stripped and retried (agent/bedrock_adapter.py:767-820)
- [x] LLM-192 Models without tool support (DeepSeek R1 and a deny list) get tools stripped with a warning (agent/bedrock_adapter.py:649-665, :1509-1515) <!-- hermes.llm.wire · a Bedrock model without tools gets none and that is said once, and a side request reads earlier calls as text -->
- [x] LLM-193 Blank text becomes `(empty)`; `data:` images are sent as raw bytes; system blank parts are dropped (agent/bedrock_adapter.py:844-893)
- [x] LLM-194 Converse reasoning replay depends on which model issued it (signed, stripped for DeepSeek R1/Kimi K3, issuer-bound for GPT-6) (agent/bedrock_adapter.py:1043-1142)
- [x] LLM-195 Claude on Converse takes the same `thinking`/`output_config` as Messages; Nova 2 takes `reasoningConfig` and drops sampling/max tokens at high (agent/bedrock_adapter.py:1413-1463)
- [x] LLM-196 Usage adds cache read/write tokens back into prompt tokens (Converse `inputTokens` excludes them) (agent/bedrock_adapter.py:1258-1285)
- [x] LLM-197 IAM denial of streaming or a "streaming unsupported" refusal switches to non-streaming; stale-socket errors evict the cached client and retry (agent/bedrock_adapter.py:232, :439-478) <!-- hermes.llm.wire · a route that cannot stream says why once: events in the wrong order, and a Bedrock account that may not; the pool of the HTTP client drops dead sockets itself -->
- [ ] LLM-198 AWS auth order: `AWS_BEARER_TOKEN_BEDROCK`, then access keys / profile / container / web identity / IMDS chain; scoped per profile (agent/bedrock_adapter.py:49-93, :479-542) <!-- open: bearer token, access keys and profiles are read; container, web identity and machine roles are not -->
- [x] LLM-199 Region: `bedrock.region`, then `AWS_REGION`, `AWS_DEFAULT_REGION`, AWS config file, `us-east-1` (agent/bedrock_adapter.py:543-571)
- [x] LLM-200 `bedrock.guardrail{guardrail_identifier,guardrail_version,stream_processing_mode,trace}` applies only when id and version are both set; Messages wire sends it as `X-Amzn-Bedrock-GuardrailIdentifier/Version/Trace` headers (agent/bedrock_adapter.py:572-604) <!-- hermes.llm.wire · a guardrail needs both its id and its version; Bedrock distinguishes … (the three headers of the Messages wire) -->
- [ ] LLM-201 Model discovery lists active streaming text foundation models plus inference profiles (`global.` first), cached 1 h; honours `bedrock.discovery.provider_filter` (agent/bedrock_adapter.py:1602-1686) <!-- open: Bedrock models are not listed; a configured model id works -->
- [ ] LLM-202 Context length: live over-length probe, then static table, then 128000 default with a warning; application inference profile ARNs resolve to the wrapped model (agent/bedrock_adapter.py:1697-1874) <!-- open: the built-in table and the 256000 default answer; no probe, no profile ARNs -->
- [x] LLM-203 Vertex is OpenAI-compatible at `https://[<region>-]aiplatform.googleapis.com/v1beta1/projects/<p>/locations/<region>/endpoints/openapi` (bare host for `global`) (agent/vertex_adapter.py:241-246)
- [x] LLM-204 Vertex credentials: `VERTEX_CREDENTIALS_PATH`, then `GOOGLE_APPLICATION_CREDENTIALS`, then ADC; `VERTEX_PROJECT_ID`/`VERTEX_REGION` override `vertex.project_id`/`vertex.region` (default `global`) (agent/vertex_adapter.py:65-102)
- [x] LLM-205 Vertex token is cached per credential-file content and refreshed within 5 min of expiry; concurrent callers share one exchange; failed ADC retries with the service-account file (agent/vertex_adapter.py:103-240) <!-- hermes.llm.wire · callers that come together share one Vertex exchange, and a failed machine login gives way to a file that came later -->
- [x] LLM-206 The model picker opens Vertex only on explicit Hermes settings, not on an ambient `GOOGLE_APPLICATION_CREDENTIALS` (agent/vertex_adapter.py:287-301)
- [x] LLM-207 Gemini thinking config: 2.5 uses `includeThoughts` (+`thinkingBudget:0` when off), 3.x uses `thinkingLevel` (pro: low/high; others: low/medium/high), 4.x clamps to low/medium/high (+minimal on helium) (agent/gemini_model_family.py:111-152)
- [x] LLM-208 Gemini omitted output cap becomes 65535 with headroom when thinking; 3.6+ drops temperature/top_p/top_k; 3+ needs explicit function call ids (agent/gemini_model_family.py:21-110)
- [x] LLM-209 Google thought deltas and `extra_content` thought signatures are routed to reasoning and replayed on the same route only (agent/reasoning_carriers.py:53-90, :316-342) <!-- hermes.llm · Google's flagged thoughts and the turn signature are kept apart from the answer; thoughts go back only where they are read; Gemini signatures on calls go only to Google, blank ones to nobody -->
- [x] LLM-210 Azure Foundry auth is an API key or Entra ID (`model.auth_mode`, `model.entra.scope`, default `https://ai.azure.com/.default`); the bearer token is minted per request (agent/azure_identity_adapter.py:27-100, :180, :313-358)
- [x] LLM-211 Entra probing is capped at 10 s and refused for a multiplexed profile with no `AZURE_*` credential of its own (agent/azure_identity_adapter.py:119-147, :191-230)

### 3H. Reasoning effort, thinking replay, fast mode

- [x] LLM-212 Effort ladder is `none, minimal, low, medium, high, xhigh, max, ultra, persistent`; an unsupported level clamps to the nearest weaker supported one (vendor override first), never stronger (agent/reasoning_effort.py:27, :226-258)
- [x] LLM-213 Per-model effort vocabularies for Codex/GPT-6 tiers, xAI, Kimi K2/K3, GLM-5.2/5.3, DeepSeek V4, Ollama Cloud, Meta, TokenHub, Nebius, Solar (agent/reasoning_effort.py:30-103) <!-- hermes.llm · effort_rows_tests, reasoning_known_tests -->
- [x] LLM-214 `providers.<name>.models.<model>.reasoning_efforts` declares a route's levels and wins (agent/reasoning_effort.py:259-390)
- [x] LLM-215 `agent.reasoning_effort` unset sends the provider profile's default (custom endpoints: medium) unless the model says no reasoning support (agent/reasoning_params.py:50-88) <!-- hermes.llm · effort_rows_tests, reasoning_known_tests "a local model that cannot think is not asked to" -->
- [x] LLM-216 `agent.reasoning_overrides` sets effort per model (hermes_cli/config_defaults.py:255) — `configured_effort` (`effort_choice_tests.blood`), used for every turn in `app/turns.blood`; a fallback model is asked with the first model's effort.
- [x] LLM-217 A 400 that lists the supported levels clamps and retries (agent/reasoning_effort.py:464-488)
- [x] LLM-218 `/reasoning [level|show|hide|on|off|full|clamp] [--global]`; `display.show_reasoning` default true, `display.reasoning_full` default false (hermes_cli/commands.py:222-224) <!-- hermes.cli · the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save; `on` and `off` are the other names of `show` and `hide` -->
- [x] LLM-219 Kimi: `thinking` toggle and `reasoning_effort` are never both sent; DeepSeek always sends the toggle (agent/reasoning_effort.py:614-642)
- [x] LLM-220 `reasoning_content` is echoed on replayed tool-call turns for DeepSeek, Kimi and MiMo thinking modes, or when `reasoning_echo: true` on `model:`/a fallback entry (agent/reasoning_params.py:197-249)
- [x] LLM-221 `reasoning` extra_body is sent only to routes known to accept it (Nous, AI Gateway, OpenRouter reasoning models, LM Studio options, Ollama `thinking` capability) (agent/reasoning_params.py:92-124) <!-- hermes.llm · reasoning_known_tests -->
- [x] LLM-222 Streamed reasoning summaries get a paragraph break between blocks; `reasoning_details` deltas are merged by index/signature (agent/reasoning_summaries.py:21-80)
- [x] LLM-223 A clean-stop reply that only has reasoning may be promoted to the answer on routes with `answer_in_reasoning` (agent/reasoning_promotion.py:15-77) <!-- hermes.llm · thoughts alone are the answer only where the user or a known local parser says so -->
- [x] LLM-224 Stale-stream timeout floors by model family: 600 s (R1/V4, o-series, gpt-5.6, gpt-6, fable, mythos, gemini-4, Nemotron ultra), 300 s, 240 s (claude-opus 4/5), 180 s (qwen3, sonnet) (agent/reasoning_timeouts.py:18-85)
- [x] LLM-225 `/fast [normal|fast|auto|cold|ultrafast|status] [--global]` sets `agent.service_tier` (default normal) (hermes_cli/commands.py:225-228, agent/fast_mode.py:18-58) <!-- hermes.gateway · the fast lane holds for its conversation, a saved one for every chat, and only where the maker sells it; hermes.learn · a window for the faster lane opens with a message and closes in its middle -->
- [x] LLM-226 `auto` makes the first `agent.fast_auto_seconds` (60) of every user turn fast; `cold` only the first turn of a session (agent/fast_mode.py:59-96, hermes_cli/config_defaults.py:133-136) <!-- hermes.learn · a window for the faster lane opens with a message and closes in its middle -->
- [x] LLM-227 A 429 on `speed:"fast"` whose fast-limit header is 0 disables fast for that model for the session and retries once (agent/fast_mode.py:97-120) <!-- hermes.llm · an account without a faster lane is answered at the usual speed, at once and from then on -->

### 3I. Errors, retries, rate limits, fallback

- [x] LLM-228 Every API failure is classified into one reason (`auth, auth_permanent, billing, rate_limit, upstream_rate_limit, upstream_blocked, region_blocked, overloaded, server_error, timeout, ssl_cert_verification, context_overflow, payload_too_large, image_too_large, image_corrupt, model_not_found, provider_policy_blocked, data_policy_denied, content_policy_blocked, guardrail_blocked, model_entitlement, incomplete_response, format_error, role_alternation, invalid_encrypted_content, multimodal_tool_content_unsupported, reasoning_mandatory, reasoning_configuration, thinking_signature, long_context_tier, oauth_long_context_beta_forbidden, llama_cpp_grammar_pattern, unknown`) (agent/error_classifier.py:44-82)
- [x] LLM-229 Each verdict carries `retryable, should_compress, should_rotate_credential, should_fallback` (agent/error_classifier.py:91-110)
- [ ] LLM-230 Order of judges: plugin hook, provider profile hook, provider special cases, HTTP status, MoA, error code, message text, transport type, last-resort code; else `unknown` (agent/error_classifier.py:1210-1215) <!-- open: special cases, status, code, message and `unknown` in this order (error_tests). The hook `transform_api_error_classification` is not fired and provider plugins have no error hook -->
- [x] LLM-231 `x-should-retry: false` turns overloaded/5xx/timeout/unknown into a non-retryable failover (agent/error_classifier.py:1907-1920)
- [x] LLM-232 402 and ambiguous 429 are split into a resetting quota (rate_limit, retry) versus spent credits (billing) by message signals (agent/error_classifier.py:1434-1500)
- [x] LLM-233 An aggregator's "Provider returned error" 429 is `upstream_rate_limit`: fall back without benching the key (agent/error_classifier.py:1442-1445, :1984-1996)
- [x] LLM-234 Context-overflow text inside a 4xx/5xx triggers compaction, not failover; byte-size overflow is `payload_too_large` (agent/error_classifier.py:217-347, :780-786)
- [x] LLM-235 Auth errors from a non-default endpoint append ` (endpoint: <host>)` (agent/error_classifier.py:1250-1254)
- [x] LLM-236 Backoff is `min(base*2^(n-1), max)` plus up to 50% jitter; the main loop uses base 2 s, max 60 s; `agent.api_max_retries` default 3 (agent/retry_utils.py:390-405, agent/turn_recovery.py:1513, hermes_cli/config_defaults.py:113)
- [x] LLM-237 `Retry-After` (seconds or HTTP date), body `retry_after`, and reset phrases in text are honoured, capped at 600 s; waits over 60 s are announced at once (agent/retry_utils.py:32-200, :448-453, :570-586)
- [x] LLM-238 Retry status lines are buffered and shown only if every retry fails: `⏱️ Rate limited. Resets in X. Waiting Ns (attempt i/n)...`, `⏳ Retrying in Ns (attempt i/n)...` (agent/turn_recovery.py:1535-1566)
- [x] LLM-239 Terminal lines: `❌ Billing or credits exhausted — …`, `❌ Rate limited after N retries — … (resets in ~X)`, `❌ API failed after N retries — …`, then `💀 Final error: …` (agent/turn_recovery.py:1288-1312)
- [x] LLM-240 Z.AI coding-plan overload gets 3 short then 30/60/90/120 s waits (agent/retry_utils.py:28-29, :412-447)
- [x] LLM-241 A Cloudflare `cloudflare_error` 5xx page is retried once in under a second on attended turns (agent/retry_utils.py:541-556, agent/turn_recovery.py:1522-1526)
- [x] LLM-242 After retries and fallbacks are spent on a transient outage with nothing streamed, up to `agent.auto_recovery_cycles` (5) extra cycles wait 15/30/60/60/60 s (Retry-After up to 120 s) with a countdown and a stop hint (agent/turn_recovery_autorecover.py:45-102, hermes_cli/config_defaults.py:116-119)
- [x] LLM-243 If the machine cannot reach the provider's first hop, the turn parks up to `agent.offline_wait_minutes` (360) and resumes, staggering reconnects (agent/turn_recovery_autorecover.py:103-322) <!-- hermes.llm · a turn without a network waits, says so and goes on by itself; hermes.llm · the network wait has a limit, can be off and is not for a server that took the connection; hermes.llm · turns that waited for the same server go on one after the other -->
- [x] LLM-244 One outage has a durable 3600 s budget per chat and route across restarts; expired or exhausted refuses until a window passes; success or user stop closes it (agent/provider_outage_budget.py:61-70, :237-455)
- [x] LLM-245 Recovery notices and one-off repairs: strip surrogates/non-ASCII, drop rejected images, disable fast mode, drop replayed reasoning, strip llama.cpp grammar keywords, clamp or floor reasoning effort, Bedrock Converse fallback, then retry (agent/turn_recovery.py:171-720) <!-- hermes.llm · each refusal that one change can mend is answered with that change, on the same model and once; hermes.llm · what a server's grammar or its tool answers cannot take is left out, and from then on at once; hermes.llm · an account without a faster lane is answered at the usual speed, at once and from then on; text in Blood is always valid UTF-8, so there are no lone surrogates to strip; Bedrock is always asked through Converse -->
- [x] LLM-246 Context overflow or 413 compresses and retries, at most 3 compression attempts per turn (agent/turn_overflow.py:176-200, agent/conversation_loop.py:1687) <!-- hermes.agent · overflows that never end stop after three compressions (a 413); an overflow is compressed and the request sent again; hermes.llm · a long conversation is recognised in every server's wording, so it is compacted -->
- [x] LLM-247 A `length` finish is continued up to 4 times (`↻ Requesting continuation (n/4)...`), then the partial text is kept; a dropped mid-tool-call stream asks for a chunked retry (agent/turn_truncation.py:336-380) <!-- hermes.agent · a reply that stays cut ends the turn with what there is; a connection lost in the middle of a tool call asks for smaller calls -->
- [x] LLM-248 A window-filled response is not continued and reports prompt/context token counts (agent/turn_truncation.py:352-395)
- [x] LLM-249 Empty replies retry 3 times (1 when the prompt is ≥50,000 tokens); two identical zero-output empties stop early; `agent.empty_response_guard.enabled` default true (agent/empty_response_guard.py:36-40, :154-181, hermes_cli/config_defaults.py:126-132)
- [x] LLM-250 Fallback chain is `fallback_providers` then legacy `fallback_model`, de-duplicated by (provider, model, base_url); invalid entries are warned once and dropped (hermes_cli/fallback_config.py:120-226)
- [x] LLM-251 Each entry takes `provider, model, base_url?, api_mode?, api_key?|key_env?, reasoning_echo?` (hermes_cli/fallback_config.py:45-76)
- [x] LLM-252 Switching shows `⚠️ Model fallback: <old> via <p> could not respond (<reason>: <detail ≤200>); using <new> via <p2>.` plus ` Primary retry eligible in ~N s; recovery is not guaranteed.`; secrets are masked; a `fallback` status kind (agent/chat_completion_helpers.py:2012-2018, agent/fallback_notice.py:17-139)
- [x] LLM-253 A rate-limit or billing switch benches the primary until the provider reset, else 60 s doubling to 4 h; the next turn after the cooldown restores it with a recovery line (agent/fallback_cooldown.py:81-112, agent/fallback_notice.py:90-118)
- [x] LLM-254 `fallback.min_switch_reset_seconds` (0=off) waits out a short reset instead of switching; `fallback.on_usage_window` (false) opts usage-window plan limits into fallback (agent/fallback_cooldown.py:42-64, hermes_cli/config_schema.py:351-370)
- [x] LLM-255 A model rejected as unentitled for the account is remembered and skipped (agent/fallback_cooldown.py:113-187)
- [ ] LLM-256 `hermes fallback [list|add|remove|clear|check]` (aliases `ls`, `rm`); `check [--live] [--json]` exits 1 if any entry is not ready (hermes_cli/fallback_cmd.py:147-281, hermes_cli/fallback_check.py:325) <!-- open: list, add, remove, clear and check are asserted in hermes.cli; `check --live` is not ported yet and says so -->
- [x] LLM-257 `x-ratelimit-{limit,remaining,reset}-{requests,tokens}[-1h]` headers are tracked and shown with 20-cell bars in `/usage` (agent/rate_limit_tracker.py:15-191) <!-- hermes.llm · what a provider's headers say about its limits is kept for /usage, and a used-up Nous account is not asked twice; rate buckets render remaining units and share only genuine Nous limits; hermes.rpc · `session.account_usage`. A messenger's `/usage` does not show them yet -->
- [x] LLM-258 A genuine Nous account limit (empty bucket with ≥60 s reset) is written to a shared state file so other sessions do not hammer it; cleared on success (agent/nous_rate_guard.py:30-268)

### 3J. Credential pool

- [x] LLM-259 Each provider has a pool of credentials in `auth.json` `credential_pool.<provider>`: fields `id` (6 hex), `label`, `auth_type` (`oauth`|`api_key`), `priority`, `source`, `access_token`, `refresh_token`, status and error fields, `base_url`, expiry, `request_count`, `model_cooldowns` (agent/credential_pool/entries.py:152-231) <!-- hermes.llm · auth file survives corruption and preserves foreign fields without borrowed keys; hermes.llm · pool strategies choose available rows by priority, usage or rotation within each custom endpoint; hermes.llm · a key that is used up is not asked again by the next process, until its time is over or the user resets it -->
- [x] LLM-260 Borrowed secrets (env, Claude Code, external stores) are stripped before writing; env rows are stored without the key and re-read on every load (agent/credential_pool/entries.py:218-231, seeding.py:483-509)
- [x] LLM-261 `VAR`, `VAR_2`, `VAR_3`, … env keys each become a pooled credential (`source: env:VAR`) until the first gap (agent/credential_pool/seeding.py:483-509)
- [ ] LLM-262 Anthropic source order: `ANTHROPIC_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`, Hermes PKCE, Claude Code login, `ANTHROPIC_API_KEY`; an API key with no OAuth env drops the OAuth logins (agent/credential_pool/seeding.py:143-151, :209-260) — open: the three variables are read in this order; the logins of Hermes and Claude Code for Anthropic are not ported by decision, see BLOOD-NOTES
- [x] LLM-263 Stale seeded rows are pruned when their source disappears; manual rows are kept (agent/credential_pool/seeding.py:553-583) <!-- a pool row whose login is gone is not listed nor used; the user's rows and keys of the environment stay -->
- [x] LLM-264 `credential_pool_strategies.<provider>`: `fill_first` (default), `round_robin`, `random`, `least_used` (agent/credential_pool/providers.py:130-139, entries.py:60-69)
- [x] LLM-265 Concurrent users lease the least-leased credential (soft cap 1 each); never blocks (agent/credential_pool/pool.py:88, :1645-1686)
- [x] LLM-266 Rate limit: retry once on the same key, then rotate; rotate at once on spent allowance, long reset with an idle sibling, or billing; auth refreshes before rotating (agent/agent_runtime_helpers.py:561-600, agent/credential_pool_model_cooldowns.py:68-94) <!-- hermes.llm · a throttled key is tried once more, a used-up, unpaid or long barred one gives way at once, and the only key waits; hermes.llm · a request refused with 401 goes again with the renewed login, before the fallback, and the turn keeps it; hermes.llm · a login refused in the middle of a turn is renewed or taken from the process that did, a key of the user's never -->
- [x] LLM-267 Cooldown: provider reset time if known; else 401 5 min, 429/other 1 h, sole credential 60 s unless billing; transient throttles 30 s, 2 min, 5 min (streak resets after 15 min) (agent/credential_pool/entries.py:76-82, :326-379, agent/credential_pool_errors.py:17-135)
- [x] LLM-268 Cooldown kinds: `window`, `quota`, `transient`, `entitlement`; per-model cooldowns for Anthropic per-model 429s and Codex entitlement, shared by entries with the same key (agent/credential_pool_errors.py:17-21, agent/credential_pool_model_cooldowns.py:105-300) <!-- hermes.llm · a key that is used up is not asked again by the next process, until its time is over or the user resets it; hermes.llm · what one model is refused for costs the key nothing for the others: a throttled Claude model, a model outside the plan; hermes.llm · a key of the environment rests by name only, a new key under that name does not, and a borrowed login rests where it is from; hermes.llm · how long a key rests follows from what the refusal says -->
- [x] LLM-269 Revoked or reused grants (`token_invalidated, token_revoked, invalid_token, invalid_grant, unauthorized_client, refresh_token_reused`) mark the row `dead`; dead manual rows are pruned after 24 h (agent/credential_pool/entries.py:23-52, pool.py:1455-1475)
- [ ] LLM-270 Single-use refresh tokens (codex, xAI, Anthropic) are refreshed under a cross-process lock, outside the pool lock, saved before use; an unsaved rotation quarantines the row (agent/credential_pool/pool.py:304-315, :961-1060, :1356-1380) <!-- open: logins are renewed before a turn and after a 401, under the lock and saved before use; a rotation that could not be saved does not yet bar the old token -->
- [x] LLM-271 A token rotated by another process or by Claude Code is adopted instead of refreshed again (agent/credential_pool/pool.py:598-900)
- [x] LLM-272 `HERMES_CODEX_REFRESH_TIMEOUT_SECONDS`, `HERMES_XAI_REFRESH_TIMEOUT_SECONDS` bound refresh POSTs (agent/credential_pool/pool.py:339-345)
- [x] LLM-273 A profile with no rows of its own borrows the default profile's single-use logins; only that owner's file is updated; `auth.inherit_default_logins` turns it off (agent/credential_pool/pool.py:118-292, agent/credential_pool_selection.py:106-135) <!-- hermes.llm · a profile without a login of its own uses the default profile's, and renews it only in that profile's file -->
- [x] LLM-274 Custom endpoints pool under `providers.<key>` (legacy `custom:<name>`); a row is only used for the endpoint it serves (agent/credential_pool/providers.py:75-286)
- [x] LLM-275 A fallback provider's failures never mutate the primary's pool (agent/agent_runtime_helpers.py:583-594)
- [ ] LLM-276 `hermes auth add <provider> [--type oauth|api-key] [--label] [--priority] [--api-key] [--portal-url] [--inference-url] [--client-id] [--scope] [--no-browser] [--browser] [--force-consent] [--timeout] [--insecure] [--ca-bundle]` (hermes_cli/subcommands/auth.py:12-41) <!-- open: type, label, priority, key, `--no-browser` and `--browser` work; `--ca-bundle`, `--insecure`, `--timeout`, `--force-consent` and endpoints of your own are refused by name -->
- [x] LLM-277 `hermes auth list [provider]`, `remove <p> <index|id|label>`, `reset <p> [target]`, `priority <p> <target> <n>`, `refresh <p> [target]` (hermes_cli/subcommands/auth.py:42-64) <!-- hermes.cli · pool commands use exact ids before indices and unique labels ignoring case; auth list shows keys of the environment, and remove clears and suppresses their source; auth refresh renews one login by its label and says what is dead -->
- [ ] LLM-278 `hermes auth status <p>`, `logout <p> [--sub]`, `disconnect <p> [--sub]`, `upgrade [--no-browser] [--timeout]` (hermes_cli/subcommands/auth.py:65-80) — open: status, logout and disconnect answer like upstream (no provider here has accounts for `--sub`); `upgrade` belongs to the Nous guest tier (LLM-311)
- [x] LLM-279 `hermes auth remove` of a seeded source suppresses it so it is not re-added (agent/credential_pool/seeding.py:62-73, :185-207) <!-- hermes.cli · auth list shows keys of the environment, and remove clears and suppresses their source; auth remove of a stored Codex login clears its tokens and keeps it from coming back -->

### 3K. Secrets, `.env`, profile scope

- [x] LLM-280 `<HERMES_HOME>/.env` overrides stale shell exports; a project `.env` only fills gaps when the user `.env` exists; the managed `.env` is applied last and wins (hermes_cli/env_loader.py:1095-1100, :1267) <!-- hermes.config · layers: home over shell, project fills gaps, the administrator wins -->
- [x] LLM-281 Non-ASCII characters are stripped from credential env vars (`_API_KEY, _TOKEN, _SECRET, _KEY`) with a `Warning: … contained N non-ASCII character(s)` message (hermes_cli/env_loader.py:41, :504-541) <!-- hermes.config · layers: home over shell, project fills gaps, the administrator wins (`X_API_KEY contained 1 non-ASCII character`) -->
- [x] LLM-282 `.env` values: bare, single-quoted, or double-quoted with `\"` and `\\` escapes; BOM and encoding are sanitised first (agent/secret_scope.py:294-311, hermes_cli/env_loader.py:992-1028) <!-- hermes.config · every shape python-dotenv reads; quoting is exact; whatever is quoted reads back; utf-16 is rewritten to utf-8, utf-8 bom and nuls are sanitized -->
- [x] LLM-283 Under multiplexing a secret read with no profile scope raises `UnscopedSecretError`; a routed profile never falls back to the process env (agent/secret_scope.py:245-278) <!-- hermes.secrets · profile secrets layer without process fallback or cross-profile values -->
- [x] LLM-284 External sources run after dotenv, in `secrets.sources` order; mapped sources before bulk; first claim wins and a conflict is warned (agent/secret_sources/registry.py:288-311, :414-465)
- [x] LLM-285 A source replaces an existing value only with `override_existing`, never for names in `secrets.preserve_existing`; launch-only and protected names are never written (agent/secret_sources/registry.py:375-413)
- [x] LLM-286 `secrets.profile_alias` (true): `FOO_<PROFILE>` (key/token/secret/password suffixes) also fills `FOO` (agent/secret_sources/registry.py:334-345, :414-450)
- [x] LLM-287 A source that exceeds its time budget (`secrets.<name>.timeout_seconds`, default 120) is reported and startup continues (agent/secret_sources/registry.py:245-282, agent/secret_sources/base.py:31) <!-- hermes.llm · a helper's lines become secrets, and one that is slow, loud or fails gives none and holds nobody up -->
- [x] LLM-288 `command` source: `/bin/sh -c` helper, KEY=VALUE output, `helper_timeout_seconds` 3, 1 MiB cap, process group killed, stderr discarded; POSIX only (agent/secret_sources/command.py:42-189) <!-- hermes.llm · a helper's lines become secrets, and one that is slow, loud or fails gives none and holds nobody up -->
- [x] LLM-289 Bitwarden: `bws secret list` (30 s, 2 retries on 429), keys `secrets.bitwarden.*`; cache `bws_cache.json` 0600, optional AES-GCM last-good `bws_cache.enc.json` (agent/secret_sources/bitwarden.py:39-66, :266-335, hermes_cli/config_defaults.py:2367)
- [x] LLM-290 1Password: `op` reads mapped `op://` references (30 s) with an allowlisted child env; cache `op_cache.json` (agent/secret_sources/onepassword.py:32-200)
- [x] LLM-291 `hermes secrets bitwarden|bw setup|status|token|sync [--apply]|disable|install [--force]`; setup flags `--project-id --access-token --server-url` (hermes_cli/secrets_cli.py:65-95) <!-- hermes.cli · Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address; hermes.cli · the program of Bitwarden is installed only when it is the pinned one -->
- [x] LLM-292 `hermes secrets onepassword|op|1password setup|status|token|set|remove|sync [--apply]|disable`; setup flags `--account --token-env --token --binary-path` (hermes_cli/onepassword_secrets_cli.py:60-90) <!-- hermes.cli · 1Password is set up, mapped, read and switched off, and no value is shown or handed on -->
- [x] LLM-293 `providers.<name>.key_cmd` runs a shell command (15 s) that prints a token or JSON `{access_token, expires_in|expiry|expiresOn}`; cached until 60 s before expiry (900 s without a TTL); beats `api_key`/`key_env`, loses to `--api-key` (agent/command_token_source.py:1-166)
- [x] LLM-294 `key_cmd` errors name the provider: timeout, non-zero exit, no output, JSON without `access_token`, multiple lines (agent/command_token_source.py:60-120)

### 3L. Auth store, provider selection, OAuth logins

Client ids are never copied into this port (section 4.4).

- [x] LLM-295 `<HERMES_HOME>/auth.json` is `{version:1, updated_at, active_provider, providers{<id>:{…}}, credential_pool{<id>:[…]}, suppressed sources}`, mode 0600 in a 0700 parent, written atomically (hermes_cli/auth.py:710-784, hermes_cli/auth_constants.py:52)
- [x] LLM-296 A corrupt `auth.json` is copied to `auth.json.corrupt` and treated as empty; a read error is raised, never treated as empty; legacy `systems` format is read (hermes_cli/auth.py:714-757)
- [x] LLM-297 All read-modify-write holds a cross-process file lock (15 s timeout) stamped with the holder pid (hermes_cli/auth.py:572-708, hermes_cli/auth_constants.py:53)
- [ ] LLM-298 Auto provider order: CLI `--api-key`/`--base-url` → openrouter; `model.provider`; `OPENROUTER_API_KEY` or `sk-or-` in `OPENAI_API_KEY`; OpenRouter pool; provider env keys; logged-in `active_provider`; Nous free tier; AWS chain; error `no_provider_configured` (hermes_cli/auth.py:1594-1700) <!-- open: the order is in (route_matrix_tests, `auto uses a saved non-OpenRouter pool key when the profile has no active provider`); the Nous free tier is missing (LLM-311) -->
- [x] LLM-299 Unknown provider errors as `Unknown provider '<name>'.` plus a hint or `Check 'hermes model' …` (hermes_cli/auth.py:1610-1620)
- [x] LLM-300 Placeholder or shorter-than-4 secrets are ignored; `openrouter` keys must start `sk-or-` (hermes_cli/auth.py:294-356)
- [x] LLM-301 Auth errors that need re-login append `Run `hermes model` to re-authenticate.` (hermes_cli/auth.py:457-477)
- [ ] LLM-302 Anthropic login is PKCE S256 at `claude.ai/oauth/authorize` with a pasted `code#state`; state mismatch aborts; tokens stored in `<HERMES_HOME>/.anthropic_oauth.json` (agent/anthropic_credentials.py:1107-1186) <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-303 Anthropic refresh tries `platform.claude.com` then `console.anthropic.com`, under a shared lock, adopting a token already rotated by Claude Code; `HERMES_ANTHROPIC_REFRESH_TIMEOUT_SECONDS` 20 (agent/anthropic_credentials.py:38, :573-745) <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-304 Claude Code logins are read from `~/.claude/.credentials.json` (`CLAUDE_CONFIG_DIR`-aware) or the macOS Keychain item `Claude Code-credentials`; rotations are written back to both (agent/anthropic_credentials.py:363-540, :746-955) <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [ ] LLM-305 A spent-but-unsaved rotation is recorded as a fingerprint and never replayed (agent/anthropic_credentials.py:266-362) <!-- void: not ported by decision: this program does not pose as another vendor's client -->
- [x] LLM-306 Codex device login: POST `<issuer>/api/accounts/deviceauth/usercode`, user opens `auth.openai.com/codex/device`, poll `…/deviceauth/token` (interval ≥3 s), then exchange code (hermes_cli/auth_codex.py:1390-1521)
- [ ] LLM-307 `--browser` or `auth.codex_login_flow: browser` uses PKCE on `http://localhost:1455/auth/callback` (300 s); busy port falls back to device code (hermes_cli/auth_codex_browser.py:33-170, hermes_cli/config_defaults.py:1671) — open: `codex_browser_login` is ported and tested (credential_browser_tests.blood); `hermes auth add` does not call it yet
- [x] LLM-308 Codex tokens refresh 120 s before expiry; 429 during login has its own error (hermes_cli/auth_codex.py:373-500, :1374-1389)
- [x] LLM-309 xAI login is RFC 8628 device code against issuer `https://auth.x.ai` with OIDC discovery; refresh skew 3600 s (hermes_cli/auth_xai.py:187-200, :601-832)
- [x] LLM-310 Nous login is device code on the portal (`--portal-url`, `--inference-url`, `--client-id`, `--scope`), scopes `inference:invoke billing:manage cloud_agents:manage` (hermes_cli/auth_nous.py:1663-1998, hermes_cli/auth_constants.py)
- [ ] LLM-311 Nous guest/free tier: anonymous identity, model `nous/welcome`, `nous.guest` (true) switches it off; specific `anon_*` error codes with fixed user copy; `hermes auth upgrade` signs in (hermes_cli/anon_auth.py:48-233) <!-- open: the Nous guest tier and account pages are not part of this port so far; the headers are kept and a used-up account is not asked twice -->
- [ ] LLM-312 MiniMax login is PKCE with `user_code` grant, regions `global`/`cn`; a terminal refresh error quarantines the login (hermes_cli/auth_minimax.py:64-407) <!-- open: the MiniMax login is not ported; its API key works -->
- [ ] LLM-313 OpenRouter login is PKCE returning an API key: loopback `127.0.0.1:<port>/callback/<nonce>` (300 s), or a pasted code on remote sessions (hermes_cli/auth_openrouter.py:27-112) — open: `openrouter_login` is ported and tested (credential_browser_tests.blood); `hermes auth add` does not call it yet
- [x] LLM-314 `qwen-oauth` only reuses `~/.qwen/oauth_creds.json`; new logins print the 2026-04-15 discontinuation text (hermes_cli/auth_qwen.py:22-160)
- [x] LLM-315 Device polling: `authorization_pending` waits, `slow_down` adds 5 s (cap 30), non-JSON 408/429/5xx back off to 60 s, cancellable (hermes_cli/auth_device_flow.py:390-451)
- [ ] LLM-316 Login prints `To continue: 1. Open: <url> 2. If prompted, enter code: <code>` and opens only a graphical browser; remote/SSH/cloud-IDE sessions get tunnel hints (hermes_cli/auth_device_flow.py:38-106, :237-265, :346-371) — open: browser choice and tunnel hint are ported and tested (credential_browser_tests.blood); the device logins do not open a browser yet
- [ ] LLM-317 Login HTTP honours `--insecure` and `--ca-bundle` (hermes_cli/auth_device_flow.py:266-310) <!-- open: Blood's HTTP client has one trust store for all connections; both switches are refused with that reason -->
- [ ] LLM-318 External-process providers authenticate through their own CLI; the pool stores login references, not tokens (hermes_cli/auth_external_process.py:1-113, agent/credential_pool/logins.py) <!-- open: providers that are programs of their own (ACP client side) are not ported; only the ACP server side is -->
- [ ] LLM-319 A provider plugin can declare its own PKCE or device OAuth login and it appears in `hermes auth add` (hermes_cli/auth_oauth_pkce_plugin.py, hermes_cli/auth_plugin_providers.py) <!-- open: provider plugins are not read (LLM-038) -->

### 3M. Model metadata, context length, catalog, `/model`

- [x] LLM-320 Context length order: `model.context_length` pin; MoA preset; `model_overrides`; custom-provider per-model value; endpoint-scoped table; profile value; persistent cache; Bedrock; custom endpoint probes; Anthropic `/v1/models`; provider-specific live sources and models.dev; OpenRouter; local probe; built-in table; 256000 (agent/model_metadata.py:2128-2243) <!-- hermes.llm · catalog distinguishes known, unknown, pinned and extended windows; hermes.llm · a pin in config.yaml wins and nothing is asked; hermes.llm · a window saved by an earlier run holds until the local server states another; hermes.llm · Ollama is asked for num_ctx before the trained context length; hermes.llm · known hosts are not asked and a saved value spares a remote endpoint; Bedrock is not asked (LLM-202) -->
- [ ] LLM-321 Fallback warns once per model+endpoint; probe tiers `256000,128000,64000,32000,16000,8000`; minimum usable context 64000 (agent/model_metadata.py:268-286, :274) <!-- open: the fallback is 256000, `/new` says that it is a guess, and less than 64000 is named with what helps (fresh_tests, ollama_tests); the probe tiers and the one log line are missing -->
- [x] LLM-322 Discovered lengths persist in `<HERMES_HOME>/context_length_cache.yaml` keyed `model@base_url` (trailing slash stripped); non-positive values refused (agent/model_metadata.py:1072-1165)
- [x] LLM-323 Local servers are detected as ollama, lm-studio, vllm or llamacpp; Ollama `num_ctx` comes from `/api/show` and is sent as `options.num_ctx` (agent/model_metadata.py:689-791, :1380-1395) <!-- hermes.llm · one probe: catalog_probe.blood tells the kinds apart, the requests take its num_ctx, no window is larger than that -->
- [x] LLM-324 `/models` probes are cached in memory and on disk (300 s), connect timeouts blackhole a host for 30 s (agent/model_metadata.py:80-101, :247-267)
- [x] LLM-325 A context-overflow error that states a smaller limit lowers the window; "max_tokens too large" errors are parsed to retry with a smaller output cap (agent/model_metadata.py:1189-1352)
- [x] LLM-326 Token estimate: CJK chars 1 token each, other text ceil(UTF-8 bytes/4); images priced per image, not by base64 length (agent/model_metadata.py:2256-2299, :2365-2455)
- [x] LLM-327 Codex `-900k` model variants raise the context budget only for allowlisted bases and are stripped on the wire (agent/model_metadata.py:1609-1695)
- [x] LLM-328 models.dev registry `https://models.dev/api.json` (override `models_dev.url`): disk cache 4 h, ETag revalidation, stale-while-revalidate, corrupt cache quarantined (agent/models_dev.py:29-30, :294-565)
- [x] LLM-329 `model_overrides.<provider>.<model>` sets `context_window, supports_tools, supports_vision, supports_reasoning, model_family`; `_default` only fills catalog misses (hermes_cli/config_defaults.py:1968, agent/models_dev.py:770-959)
- [x] LLM-330 Curated lists: `model_catalog{enabled,url,ttl_minutes:20,providers}`; conditional GET with `If-None-Match`; fallback URLs; stale cache used offline (hermes_cli/model_catalog.py:30-500, hermes_cli/config_defaults.py:1944)
- [ ] LLM-331 `hermes model [--refresh] [--portal-url --inference-url --client-id --scope --no-browser --timeout --ca-bundle --insecure]` picks provider and model (hermes_cli/subcommands/model.py) <!-- open: the picker works; the flags are accepted and not read -->
- [x] LLM-332 `/model [name|reset] [--provider p] [--reasoning level] [--global|--session|--once] [--refresh]`; error texts for `--once --global`, `--once` alone, bad reasoning, `reset` with flags (hermes_cli/commands.py:190-193, hermes_cli/model_switch.py:478-573) <!-- hermes.cli · slash model resolves scope before switching, supports reset and validates conflicting flags; hermes.llm · switch flags, shared error copy, first pick and explicit scope -->
- [x] LLM-333 A switch persists only with `--global`, on a first-ever pick, or with `model.persist_switch_by_default` (hermes_cli/model_switch.py:511-552)
- [x] LLM-334 `model_aliases.<name>{model,provider,base_url,api_key|key_env}` and `model.aliases` define aliases; an alias key never inherits the previous provider's secret (hermes_cli/model_switch.py:206-331)
- [x] LLM-335 Short aliases resolve against the provider's catalog; several matches list candidates; a bare vendor alias never silently hops to an aggregator (hermes_cli/model_switch.py:730-833, :1092-1124)
- [x] LLM-336 `provider:model` and `provider/model` input is accepted at startup (hermes_cli/model_switch.py:348-439)
- [x] LLM-337 The model is validated against the provider's live or declared list before switching (hermes_cli/models_validate.py)

### 3N. Usage, cost, account limits

- [x] LLM-338 Usage is normalised to `input, output, cache_read, cache_write, reasoning, request_count`; prompt = input+read+write; the three wire shapes have their own field paths (agent/usage_pricing.py:68-113, :782-853)
- [x] LLM-339 Chat `input` subtracts cache tokens unless `total_tokens` shows the provider already excluded them; a missing field is "unknown", never 0 (agent/usage_pricing.py:759-853)
- [x] LLM-340 Cache writes are split by TTL tier (5m, 1h, 30m); 1 h writes cost 2x input (agent/usage_pricing.py:732-744, :854-873)
- [x] LLM-341 Pricing source order: provider-reported cost, subscription `included` (openai-codex), OpenRouter `/models`, built-in official-price snapshot, endpoint `/models`, models.dev (agent/usage_pricing.py:474-521, :672-722, :903-920)
- [x] LLM-342 Served tier and `speed: fast` select the fast/priority/ultrafast price; unknown price gives status `unknown`, not zero (agent/usage_pricing.py:558-593, :874-961)
- [x] LLM-343 Cost labels: `$0.00`, `~$0.0046` under a cent, `~$<0.0001`, `~$1.23`, or `included` (agent/usage_pricing.py:41-52)
- [ ] LLM-344 `/usage` prints session model, input/output/reasoning/total tokens, API calls, duration, current context `used / length (pct%)`, messages, compressions, prompt-cache state, rate limits and account limits (hermes_cli/cli_info_mixin.py:838-930) <!-- open: all lines are there (`chat commands about a conversation`) except the state of the prompt cache -->
- [x] LLM-345 `/usage reset [--force]` redeems one banked Codex reset only if a window is exhausted, else explains why not (agent/account_usage.py:596-700) <!-- hermes.gateway · usage reset spends a banked Codex reset only when the limits are used up or it is forced, and wakes only that login; note: in chats only, the terminal does not know `reset` yet (CLI-080) -->
- [x] LLM-346 Codex limits come from `<base>/wham/usage` (ChatGPT) or `/api/codex/usage`; windows are labelled by duration (agent/account_usage.py:342-348, :439-575)
- [x] LLM-347 Anthropic limits from `api.anthropic.com/api/oauth/usage` (OAuth only, 15 s), refreshing once on rejection (agent/account_usage.py:702-807) <!-- hermes.llm · account windows use duration, OAuth gating, and per-account retry deadlines -->
- [x] LLM-348 OpenRouter shows `Credits balance: $X`, API key quota and today/week/month usage (10 s) (agent/account_usage.py:808-860)
- [ ] LLM-349 A usage endpoint 429 is not re-polled before its reset; profile policy controls display (`warn` 80, `danger` 95) (agent/account_usage.py:30-70, :168-227, providers/base.py:216-962) <!-- open: not asked again before the reset (usage_limits_tests); the warning levels of a provider profile are missing -->
- [ ] LLM-350 Nous `x-nous-credits-*` response headers raise once-per-band notices (e.g. `✓ Credit access restored`); `display.credits_notices` default true (agent/credits_tracker.py:335-640, hermes_cli/config_defaults.py:838) <!-- open: the Nous guest tier and account pages are not part of this port so far; the headers are kept and a used-up account is not asked twice -->
- [ ] LLM-351 `/billing [topup|upgrade]` shows Nous balance and plan (hermes_cli/commands.py:323-324, agent/billing_view.py:180-379) <!-- open: the Nous guest tier and account pages are not part of this port so far; the headers are kept and a used-up account is not asked twice -->
- [x] LLM-352 A billing failure shows provider-specific guidance with the billing page link (agent/billing_links.py:65-117) <!-- hermes.agent · the page to add credits is found by the provider's name, or by the host of a server set up by hand -->

### 3O. Auxiliary client (side LLM calls)

- [x] LLM-353 Each task has `auxiliary.<task>{provider:"auto", model, base_url, api_key, timeout, extra_body}` plus optional `key_env`/`api_key_env`, `api_mode`, `fallback_chain`, `max_concurrency`, `no_progress_timeout`, `reasoning_effort` (hermes_cli/config_defaults.py:695-760, agent/auxiliary_client.py:5846-5922, :6071-6123) <!-- every setting of a task reaches its request; side calls choose explicit options before task settings, then task fallbacks before main fallbacks; no more requests of a task run at once than max_concurrency allows -->
- [x] LLM-354 Tasks: `vision`(120 s, `download_timeout` 30), `compression`(120, floor 300), `approval`(30), `review`, `mcp`(30), `title_generation`(30, `enabled`, `model_upgrade_enabled`, `prefer_fast_model`, `language`), `memory_query_rewrite`(8), `tts_audio_tags`(30), `voice_chat`(120, effort none), `triage_specifier`(120), `kanban_decomposer`(180), `profile_describer`(60), `goal_judge`(60), `group_router`(20), `curator`(600), `monitor`(60), `background_review`(120), `moa_reference`/`moa_aggregator`(900) (hermes_cli/config_defaults.py:695-760) <!-- a side request waits as long as its task's timeout says; only titles take the fast model, and only when the user asks for it; hermes.agent · titling can be switched off -->
- [x] LLM-355 Resolution priority: call arguments, then task config, then `auto`; a bare `base_url` means `custom` (agent/auxiliary_client.py:5846-5922)
- [x] LLM-356 `auto` = main provider and model; then the task `fallback_chain`, then the main fallback chain; only with no main provider OpenRouter → Nous → custom → API-key providers (never openai-codex) (agent/auxiliary_client.py:3044-3055, :4310-4375) <!-- without a chosen provider side requests go to OpenRouter, Nous, the custom server or a provider with a key, never to Codex; side discovery only runs without a selected main provider and a paid fallback obeys free_only -->
- [x] LLM-357 Recovery ladder: drop rejected `temperature`/`response_format`/reasoning/`max_tokens` params, Nous refresh, credential refresh and pool rotation, then provider fallback (agent/auxiliary_client.py:7280-7673) <!-- hermes.llm · a server that refuses the shape or the length of an answer is asked again without them; hermes.llm · a server that refuses temperature is asked again without it, and not told it a second time; hermes.llm · a request refused with 401 goes again with the renewed login, before the fallback, and the turn keeps it -->
- [x] LLM-358 `auxiliary.transient_retries` (2, clamp 0-6) retries reset/timeout/5xx/408 with 1 s base backoff; `compression`, `vision`, `title_generation` go straight to fallback on timeout (agent/auxiliary_client.py:3160-3276)
- [x] LLM-359 A provider with a payment/credit error is skipped for 600 s (agent/auxiliary_client.py:3057-3137)
- [x] LLM-360 `auxiliary.free_only` skips paid OpenRouter fallbacks; `auxiliary.openrouter_model` overrides it; a paid lane is warned once (agent/auxiliary_client.py:2192-2224, hermes_cli/config_defaults.py:700-715) <!-- a paid fallback is announced once and an empty account rests for ten minutes, also over several turns; side discovery only runs without a selected main provider and a paid fallback obeys free_only -->
- [x] LLM-361 A 402 naming an affordable budget retries with that `max_tokens` (floor 512, margin 64) (agent/auxiliary_client.py:6699-6749)
- [ ] LLM-362 `auxiliary.stream_only_base_urls` and stream-only hosts are called with `stream:true` and aggregated; stall 60 s without content fails over; total ceiling max(600, 4×timeout) (agent/auxiliary_client.py:399, :6658-6698, :6819-6996) <!-- open: every side request streams, so no list of hosts is needed, and `auxiliary.<task>.no_progress_timeout` holds. Missing: 60 s between two pieces as the default (the HTTP client cannot shorten its wait within a stream) and the total ceiling -->
- [x] LLM-363 Fallback candidates whose context window is below the task minimum are skipped (compression) (agent/auxiliary_client.py:4035-4071)
- [x] LLM-364 Vision auto order: main model if it has vision, OpenRouter, Nous, DeepInfra; `kimi-coding-cn` has none; xiaomi/zai pick their own vision model (agent/auxiliary_client.py:850-871, :5196-5356) <!-- a picture goes to a model that can see: the provider's own, or OpenRouter, Nous and DeepInfra in that order; Z.AI's Anthropic address answers no pictures, so they go to the plan's other one. DeepInfra's model comes from the saved models.dev list, Nous' is the fixed one -->
- [x] LLM-365 Temperature is omitted for Kimi, OpenAI reasoning families, Gemini 3.6+ and routes that rejected it (agent/auxiliary_client.py:587-680)
- [x] LLM-366 Per-provider cheap aux model (profile `default_aux_model`, fallback table); title generation may pick the newest fast family model (agent/auxiliary_client.py:701-849) <!-- only titles take the fast model, and only when the user asks for it; the fast model is the newest small chat model of the list. The list is the saved one of the server or of models.dev; a title does not wait for a download -->
- [x] LLM-367 The main API key is only reused for an aux `base_url` of the exact same origin (agent/auxiliary_client.py:2429-2453)
- [x] LLM-368 Malformed proxy env URLs and base URLs fail fast with a readable error (agent/auxiliary_client.py:2773-2808)
- [x] LLM-369 Aux responses with only reasoning fall back to the reasoning text; `{data:{…},success}` envelopes and Responses-shaped bodies are unwrapped (agent/auxiliary_client.py:6567-6657, :7963-8010) <!-- an answer in an envelope or in the shape of the Responses API is read; a refusal in one is told -->
- [x] LLM-370 OpenRouter attribution headers `HTTP-Referer`, `X-Title: Hermes Agent`, `X-OpenRouter-Categories: productivity,cli-agent`; optional response cache `X-OpenRouter-Cache`/TTL; NVIDIA cloud `X-BILLING-INVOKE-ORIGIN` (agent/auxiliary_client.py:872-947, hermes_cli/config_defaults.py)
- [x] LLM-371 `model.default_headers` / `model.extra_headers` are merged over provider headers, user wins (agent/auxiliary_client.py:879-893, :2146-2191)
- [x] LLM-372 Plugins and tools call LLMs through `ctx.llm` with provider/model override permissions and structured output (agent/plugin_llm.py, agent/auxiliary_structured_output.py) <!-- hermes.plugins · a plugin asks the model the user chose, and each wish of its own needs a yes; hermes.plugins · a structured answer is JSON that fits its schema, in a fence or not -->

### 3P. Prompt caching and cache lifecycle

- [x] LLM-373 Cache markers apply to Claude on Anthropic wire, OpenRouter/Nous Claude and Kimi, Qwen/Alibaba on OpenCode and DashScope, LiteLLM Claude, routes whose catalog prices cache writes, or a custom model's `prompt_caching` capability (agent/agent_runtime_helpers.py:1287-1395)
- [x] LLM-374 At most 4 `cache_control` breakpoints: system (static prefix and full) plus the latest cacheable non-system messages; re-planning strips earlier markers first (agent/prompt_caching.py:335-377, :524-559)
- [x] LLM-375 With direct native tool cache the last tool also carries a marker and two completed-transaction endpoints are marked (agent/prompt_caching.py:453-522) <!-- hermes.compact, hermes.llm · the ends of finished rounds are marked beside the marker on the last tool -->
- [x] LLM-376 `prompt_caching.cache_ttl` `auto` (default): 5m for machine sources (subagent, cron, webhook, api…), 1h for typed chats starting at 5m until first expiry; Qwen/Alibaba clamp 1h→5m (agent/prompt_caching.py:161-233, hermes_cli/config_defaults.py:659) <!-- app · a person's chat keeps its cache for an hour once it paused, machines and one-shot runs never do; hermes.compact · a typed chat asks for an hour from the first message after its entry ran out; how long entries are asked to live. The program remembers the pause, no file does: after a restart a chat is on 5m until it pauses again -->
- [x] LLM-377 `prompt_caching.route_ttl_ceilings` caps the tier per route (agent/prompt_caching.py:293-318)
- [ ] LLM-378 `prompt_cache_key` is stable across compaction and resume (lineage root; `gwk_`/`sub_` hashed scopes, `::tag` for forks), ≤64 chars else `pck_<sha256[:24]>` (agent/prompt_cache_scope.py:21-313, agent/transports/codex.py:55-61) — open: the key is the session's, which survives compaction, cron runs share their job's, and long ones are shortened. Missing: one key for all subagents of a chat (`hermes.compact.subagent_scope`), for which a turn must name its parent
- [ ] LLM-379 A cache clock records per response the tier asked and proven, warm-until time and confidence (unknown/assumed/declared/proven) (agent/prompt_cache_clock.py:75-200, :544-668) <!-- open: the store has a place for the cache clock; nothing is learned, kept warm or explained from it yet -->
- [ ] LLM-380 Routes that miss or need write-on-hit are learned (500 entries, 7 days, ≥2 samples) and change marker placement (agent/prompt_cache_routes.py:44-264) <!-- open: the store has a place for the cache clock; nothing is learned, kept warm or explained from it yet -->
- [ ] LLM-381 Keep-alive requests refresh at 5/6 of the TTL, at most 3 per user turn, only when cheaper than a miss and prefix ≥1024 tokens; 2 real or 3 any misses disable warming (agent/prompt_cache_lifecycle/warmer.py:40-75, economics.py:13-73) <!-- open: the store has a place for the cache clock; nothing is learned, kept warm or explained from it yet -->
- [ ] LLM-382 When the warm budget ends on an idle human chat with context over 50% it compacts or offloads before the cache expires (agent/prompt_cache_lifecycle/edge.py:13-168) <!-- open: the store has a place for the cache clock; nothing is learned, kept warm or explained from it yet -->
- [ ] LLM-383 Cache misses are explained (compaction, route change, new session, tools/system/history changed, unexplained) and shown in `/context` (agent/prompt_cache_lifecycle/miss.py:56-160) <!-- open: the store has a place for the cache clock; nothing is learned, kept warm or explained from it yet -->

### 3Q. Compaction

- [x] LLM-384 `compression.enabled` (default true) gates every automatic pass; `/compress` still works when off (hermes_cli/config_defaults.py:548, agent/compaction/decision.py:139)
- [x] LLM-385 `compression.threshold` 0.50 of the window minus reserved output tokens; floor 64,000 tokens, ceiling 85% of that input window (agent/compaction/policy.py:33-36,82-92; context_compressor.py:1017-1031)
- [x] LLM-386 Windows under 512,000 raise the ratio to at least 0.75 (raise-only) (agent/compaction/context_compressor.py:258-259,1010-1014)
- [x] LLM-387 `compression.threshold_tokens` caps the trigger in absolute tokens; `model_thresholds` overrides the ratio per model; Codex Spark uses 0.70 (hermes_cli/config_defaults.py:548-600; agent/compaction/context_compressor.py:998; agent/auxiliary_client.py:610-700)
- [x] LLM-388 Unknown context length falls back to 256,000 (agent/compaction/policy.py:33)
- [x] LLM-389 `tail_mode` "lean" (default): verbatim tail budget = 2.5% of the window clamped to [10,000, 25,000] and at most 50% of the trigger; "legacy": `target_ratio` 0.20; other values become "lean" (agent/compaction/policy.py:94-105; context_compressor.py:896-898)
- [x] LLM-390 `protect_first_n` 3 (only until the first compaction), `protect_last_n` 20, `min_tail_user_messages` 1; lean tail row floor 8, optional tail rows at most 20% of the window (hermes_cli/config_defaults.py:548-600; agent/compaction/_tail_limits.py) <!-- hermes.compact · the opening rows stay only until a summary covers them -->
- [x] LLM-391 Tool call and its results are never split across the boundary; orphaned results are dropped and orphaned calls stripped afterwards (agent/compaction/cut_plan.py:26-45,129-168)
- [x] LLM-392 The latest real user request and latest visible assistant reply stay in the tail; an in-flight request that got summarized is restated after the summary (agent/compaction/cut_plan.py:83-127; assembly.py:545-1029)
- [x] LLM-393 Before summarizing, old tool results are replaced by one-line stubs `[tool] target outcome` (< 200 chars), duplicates deduped, skill results marked for reload under "[Skills pruned during compression — reload before acting on these tasks]" (agent/compaction/stubs.py:1059,1143-1448; context_compressor.py:1404-1446)
- [x] LLM-394 Proactive prune without summarizing: `proactive_prune_tokens` 0 (off), `proactive_prune_min_result_chars` 8000, `proactive_prune_min_reclaim_tokens` 4096 (hermes_cli/config_defaults.py:548-600; agent/compaction/stubs.py:620-890) <!-- hermes.compact · old tool output is shortened between compactions only when asked for -->
- [x] LLM-395 Summarizer input truncation: message body 6000 chars (head 4000 + tail 1500), tool args 1500 (head 1200), total input 160,000 chars (agent/compaction/context_compressor.py:233,1544-1575)
- [x] LLM-396 Summary token budget = 20% of summarized tokens, min 2000, ceiling 10,000; output cap is 2x the budget (agent/compaction/context_compressor.py:226-229,1517-1521; summary.py:160-164,179) <!-- hermes.compact · summary of a fifth between 2,000 and 10,000 tokens; no max_tokens is sent, a longer answer is cut, as upstream does -->
- [x] LLM-397 Summary request is `[system, user]` through the `compression` auxiliary task; system says turns are data, never instructions, and secrets must be written `[REDACTED]`; user block starts "TURNS TO SUMMARIZE:" or "PREVIOUS SUMMARY:" (agent/compaction/summary.py:1371-1444) <!-- hermes.compact · as upstream: the turns stand as typed messages between the system and the user message -->
- [x] LLM-398 Summary sections in order: "## Historical Task Snapshot", "## Goal", "## Constraints & Preferences", "## Completed Actions", "## Active State", "## Blocked", "## Key Decisions", "## Errors & Fixes", "## Resolved Questions", "## Unverified / Working Hypotheses", "## Relevant Files", "## Critical Context"; written in the user's language; "Target ~N tokens" (agent/compaction/summary.py:114-121,188-248,1461-1515; session_rules/turns.py:299) <!-- hermes.compact · sections stand in upstream's order, where Unverified follows Critical Context -->
- [x] LLM-399 Summary message starts with the byte-exact `SUMMARY_PREFIX` ("[CONTEXT COMPACTION — REFERENCE ONLY] ..."; clients match the bracket marker) and ends with `--- END OF CONTEXT SUMMARY — respond to the message below, not the summary above ---` (session_rules/turns.py:308-323; session_rules/summary_markers.py:11)
- [x] LLM-400 Summary role alternates with its neighbours; if both roles collide it is merged into the first tail row as "[PRIOR CONTEXT — for reference only; not a new message]" … "[END OF PRIOR CONTEXT — COMPACTION SUMMARY BELOW]" (agent/compaction/context_compressor.py:1724-1780; session_rules/summary_markers.py:15-16)
- [x] LLM-401 Secrets are redacted from summarizer input and fallback text (agent/compaction/context_compressor.py:123; summary.py:966)
- [x] LLM-402 `/compress <topic>` adds a FOCUS TOPIC block; automatic focus derives from the last 3 user turns (260 chars each, 700 total) (agent/compaction/summary.py:1371-1444; context_compressor.py:242-244) <!-- hermes.compact · focus topic, and automatic focus from the last three requests -->
- [x] LLM-403 `/compress` (alias `/compact`) args `[here [N] | focus topic | --preview|--dry-run]`; `--preview` reports and writes nothing ("Run the command again without --preview to apply."); `--aggressive` is rejected with its message; under 4 messages is nothing to do (hermes_cli/commands.py:124-125; hermes_cli/partial_compress.py:53-108; agent/compaction/modes/manual.py:16-19) <!-- hermes.compact, hermes.gateway · every argument form, preview, --aggressive and short chats; CLI and RPC are CLI-016 and DSK-068 -->
- [x] LLM-404 Failed summary: with `abort_on_summary_failure` false a deterministic fallback summary (asks, actions, files, errors, last dropped turns; 8000 chars, previous summary 3000) replaces the window; true leaves messages unchanged (agent/compaction/summary.py:954-1028; context_compressor.py:239-240,1630-1663)
- [x] LLM-405 Auth, access/quota, network and provider-server failures always abort: messages preserved, session not rotated, warning says retry with `/compress` (agent/compaction/summary.py:252-332)
- [x] LLM-406 Timeout cooldown ladder 60 s, 300 s, 900 s (never below the context timeout); other summary failures cool down 600 s; 3 consecutive overload aborts escalate; cooldown is persisted per session (agent/compaction/summary.py:174,333-334; context_compressor.py:746-844) <!-- hermes.compact · as upstream: 600 s is for a missing provider, other failures wait 30 or 60 s -->
- [x] LLM-407 Refused, truncated (`finish_reason=length`) or growing summaries are rejected ("⚠️ Compression refused: the generated summary would have GROWN the conversation …") (agent/compaction/summary.py:275-287,357-379; conversation_compression.py:205)
- [x] LLM-408 A summary failure on a non-main compression model retries once on the main model (agent/compaction/summary.py:1141-1165) <!-- hermes.compact · a summarizer of its own that fails is made up for by the main model -->
- [x] LLM-409 Ineffective passes are counted and persisted; a latched "ineffective" guard stops automatic compaction and tells the user when context is over threshold ("⚠ Context is over the compression threshold …") (agent/compaction/context_compressor.py:667-717; conversation_compression.py:213) <!-- hermes.compact · a latched ineffective guard stops automatic compaction and says so once -->
- [x] LLM-410 Block reasons `cooldown`, `structural_backoff`, `rapid_refill`, `unread_rows` are transient; on overflow a non-self-clearing block is overridden-to-failure after 2 deferrals (agent/compaction/decision.py:47-62,119-155)
- [x] LLM-411 `max_attempts` 3 compactions per turn; reaching it on overflow ends the turn as `compression_exhausted` (hermes_cli/config_defaults.py:548-600; agent/compaction/policy.py:117; agent/turn_overflow.py:176-200) <!-- hermes.agent, hermes.compact · overflows that never end stop after three compressions -->
- [x] LLM-412 Overflow errors are parsed for the provider's stated window (1,024..10M), ignoring output/TPM quota wording; `'messages'|'input': array too long` also counts as overflow (agent/compaction/policy.py:208-265)
- [x] LLM-413 Status lines: "🗜️ Compacting context — summarizing earlier conversation so I can continue...", heartbeat, "✓ Context compaction complete — continuing turn...", "📦 Pre-API compression: …", "📦 Preflight compression: …", "💤 Resumed after {n}s idle — compacting …"; `progress_notices` false by default (agent/compaction/conversation_compression.py:118-201) <!-- hermes.compact, hermes.gateway · a chat hears about compaction progress only with compression.progress_notices -->
- [x] LLM-414 `idle_compact_after_seconds` 0 (off): compact before the turn when the session sat idle that long (agent/compaction/turn/preflight_flow.py:385-480) <!-- hermes.compact · a session that comes back after a pause compacts first -->
- [x] LLM-415 `prepare_ahead` true: a summary is prepared in the background while the turn still fits and spliced in when needed (hermes_cli/config_defaults.py:548-600; agent/compaction/decision.py:146-149; modes/prepared.py) <!-- hermes.compact · a summary written ahead is spliced in without another call; hermes.compact · a running pass is not waited for while the request fits, is waited for beyond, and ends with the program; hermes.compact · an edited conversation is summarized again -->
- [x] LLM-416 Turn pause after 2 passes whose dropped content the turn immediately re-reads ("⚠ Automatic summaries keep dropping content …"); overflow recovery and `/compress` still run (agent/compaction/turn/preflight_flow.py:52-68,183-248)
- [x] LLM-417 One compaction per session across processes: `compression_locks(session_id, holder, acquired_at, expires_at)` row, TTL 300 s, refreshed while held; loser defers; commit is watermark-fenced so concurrently appended rows survive (persistence/sqlite/_schema_ddl.py:479; persistence/sqlite/authority/coordination.py:250; agent/compaction/persistence/locks.py:339-830) <!-- hermes.compact, hermes.store · a kept lock outlives its five minutes, the loser defers, concurrent appends are carried -->
- [x] LLM-418 Timeouts: `context_timeout_seconds` 120 (idle), `context_total_ceiling_seconds` 600, `context_hard_ceiling_seconds` 0; `auxiliary.compression.timeout` 120 with floor 300 (hermes_cli/config_defaults.py:548-600; agent/compaction/persistence/locks.py:125-126) <!-- hermes.compact, hermes.llm · the idle limit is that of the connection: no first byte or a gap between bytes; the ceilings are Patient's -->
- [x] LLM-419 Compaction keeps the same session id; summarized rows stay searchable; legacy `in_place: false` only warns (hermes_cli/config_defaults.py:642; agent/compaction/conversation_compression.py:1001-1050)
- [x] LLM-420 Hook event `session:compress` fires with `in_place` and session ids (agent/compaction/conversation_compression.py:1038-1050) <!-- hermes.compact, hermes.gateway · a stored compaction is announced; a chat whose conversation cannot shrink goes on in a new session -->
- [x] LLM-421 `checkpoint_required` false; true refuses to compact without a durable memory-provider checkpoint (agent/compaction/persistence/store.py:543-552)
- [x] LLM-422 Compression model smaller than the trigger: threshold is lowered to the aux window; probe runs once a request first reaches the minimum context length and re-runs after a model/route change (agent/compaction/_feasibility.py:1-130) <!-- hermes.compact, app · a summarizer smaller than the threshold lowers it and says once how to fix that -->
- [ ] LLM-423 Gateway session hygiene compacts before the agent runs at 85% of the window or `hygiene_hard_message_limit` 5000; `hygiene_timeout_seconds` 30, ceiling 600, failure cooldown 300, max turn hold 10; warns at 95% (gateway/run_turn_hygiene.py:49,224-260; hermes_cli/config_defaults.py:548-600) **Open:** the gateway compacts before the turn at 85% or 5000 rows and cools down after a failure; `hygiene_timeout_seconds`, the ceiling and the 10 s turn hold are not read (the turn waits under the ordinary summary limits, nothing finishes detached) and the 95% log line is missing.
- [x] LLM-424 Native server compaction: `codex_responses_native` "auto" sends `context_management=[{"type":"compaction","compact_threshold":N}]` only on api.openai.com / official Codex routes for eligible models (Codex subscription, else model contains `gpt-5.6`); never xAI (agent/compaction/modes/native.py:57-75,136-160,231-273) <!-- hermes.llm · the server is asked to compact only where it knows how -->
- [x] LLM-425 `codex_responses_compact_threshold`: positive int, clamped to local trigger − 8,192; default 200,000; Codex backend without explicit value uses the midpoint of trigger and window; invalid value warns (agent/compaction/modes/native.py:51-75,183-200,268-272) <!-- hermes.llm · native_compaction_tests (threshold rules); hermes · the end of a turn is in the log files, a failure in both, and no key in either (the warning for an unusable value) -->
- [ ] LLM-426 Native checkpoints replay in later requests; older shadowed `{"type":"compaction"}` items are dropped; retained user text budget 64,000 tokens, summary 32,000 (agent/compaction/summary.py:547-580; modes/native.py:274-275) **Open:** the newest checkpoint is replayed and older ones are left out; rows before it are sent whole (the server drops them), without the 64k/32k retention budgets.
- [ ] LLM-427 `codex_app_server_auto` "native": the app-server compacts its own thread; Hermes `/compress` uses `thread/compact/start` (hermes_cli/config_defaults.py:548-600; see LLM-135..153) <!-- open: the Codex app-server runtime is not ported; a route that asks for it is refused with that reason -->
- [x] LLM-428 `context.engine` "compressor" (built-in) or a plugin engine name from plugins/context_engine; engines can expose tools (unknown tool → `{"error": "Unknown context engine tool: <name>"}`) (agent/agent_init.py:1677-1715; agent/context_engine/contract.py:185-404) <!-- hermes.compact · the chosen engine decides and folds, with the system prompt as it was; hermes.plugins · the chosen engine is asked and folds, whether it lies there as an engine or is a plugin that brings one; its tools are registered like those of any plugin, so an unknown one cannot be called -->

### 3R. Images, audio, video on the wire

- [x] LLM-429 `agent.image_input_mode` / `audio_input_mode` / `video_input_mode` = "auto" | "native" | "text" (default "auto", invalid = auto) (hermes_cli/config_defaults.py:251; agent/image_routing.py:30,320; agent/media_input.py:51-97) <!-- hermes.llm · the sight tests in packages/llm/sight_tests.blood hold all three settings and their wrong values -->
- [x] LLM-430 Image auto: explicit `auxiliary.vision` backend → text; else native only when vision support is known true, otherwise text (agent/image_routing.py:504-531) <!-- hermes.llm · whether a model sees comes from the settings, the registry or a local server -->
- [ ] LLM-431 Capability lookup order: config `supports_vision`/`vision` (model, providers.<p>.models.<m>, custom_providers), managed local runtime caps, models.dev, Nous `/v1/models` input_modalities, Ollama `/api/show` for local endpoints (agent/image_routing.py:124-199,338-503; media_input.py:125-160)
- [ ] LLM-432 Image extensions recognized in text: png jpg jpeg gif webp bmp tiff tif heic; local paths and URLs, ignored inside code spans/fences (agent/image_routing.py:35-86) <!-- void: nothing calls `extract_image_refs` in the pinned upstream; files reach a turn as attachments -->
- [ ] LLM-433 MIME comes from magic bytes; only png/jpeg/gif/webp go out, others are transcoded to PNG or skipped; blocked paths (file safety) are refused (agent/image_routing.py:532-662) <!-- open: a picture is labelled by its bytes, asserted (hermes.llm.wire, an image is labelled by its bytes), and a barred path is refused; BMP, TIFF, HEIC and AVIF are refused with the turn, not changed to PNG -->
- [x] LLM-434 Native image turn: one text part (user text or "What do you see in this image?" plus `[Image attached at: <path>]` / `[Image attached: <url>]` lines) then `image_url` parts with data URLs or URLs (agent/image_routing.py:676-720) <!-- hermes.agent · images go to a model that sees as pictures and to others as paths; hermes · a picture goes to a model that sees, and to any other as a note -->
- [x] LLM-435 Non-native mode: image is described by the `vision` auxiliary task and injected as a "[The user sent/attached an image … image_url: …]" note (agent/image_routing.py:722-760; see LLM-353..372) <!-- hermes · a picture goes to a model that sees, and to any other as a note -->
- [x] LLM-436 `vision.replay_recent_images` 3: rebuilt turns re-send the newest user images (tool images all) from retained copies verified by content; 0 disables; unusable value warns (hermes_cli/config_defaults.py:1162-1170; agent/image_replay.py:53,226-238,352-425) <!-- hermes.llm.wire · of the pictures of earlier turns the newest go again, in batches, and those of this turn always -->
- [x] LLM-437 Replayed-but-not-visible attachments carry "sent earlier in this chat and not visible in this request; … never guess" (agent/image_replay.py:62-190) <!-- hermes.llm · old recordings leave a request in steps of half the budget, the newest stays and what went stays away; hermes.llm · a model that does not hear gets a note for each recording, and a refusal for their size is met once and remembered -->
- [x] LLM-438 Outbound image limits: 20 blocks (100 if every image is ≤ 2000 px), 24,000,000 bytes; oldest tool images retired in batches of 8, floor 3; user uploads never rewritten; retirement is latched per session (agent/image_eviction_policy.py:42-55,143-240) <!-- hermes.llm.wire · old screenshots leave the request in steps of eight and the user's own pictures stay; hermes.llm.wire · how many screenshots go -->
- [x] LLM-439 Audio extensions wav mp3 m4a aac ogg oga opus flac weba aiff aif amr; video mp4 mov m4v mkv avi mpeg mpg 3gp wmv flv webm; ambiguous containers probed with ffprobe (agent/media_input.py:46-49,205-260) <!-- hermes.core · a clip is known by its ending, whatever its case; hermes · a film goes as its pictures in order with its sound, and says why it cannot -->
- [x] LLM-440 Native audio only on chat_completions/codex_responses (or unset api_mode); max 20 min, 36 MiB inline; wav/mp3 pass through, others become mono 64 kbps MP3 (16 kHz WAV fallback) via ffmpeg, 120 s timeout (agent/media_input.py:53-62,281-358) <!-- hermes · a recording goes as it is or as MP3, and says why it cannot -->
- [x] LLM-441 Native video fallback: ≤ 32 JPEG frames, ≤ 2 fps, ≤ 768 px, plus soundtrack, labelled "[Video frames from <path> | N frames in order, …]" (agent/media_input.py:59-61,372-443) <!-- hermes.llm · a model that watches gets the film itself, and after a refusal its pictures, from then on at once; hermes.llm · a film's file is opened only when its pictures were taken from it and it is still the same; hermes.llm · the newest film goes whole first, and one without room stays as pictures -->
- [x] LLM-442 Whole-video `video_url` parts only on chat_completions routes that list video input; raw ≤ 10 MiB and body ≤ 18,000,000 (Nous 5 MiB / 9,500,000); re-encoded to fit; refusal retries with frames (agent/native_video.py:37-42,51-77,163-231) <!-- hermes.llm · a film that is too large or no MP4 is written anew once to fit, and stays as pictures when that fails; hermes · a film goes as its pictures in order with its sound, and says why it cannot; calls ffmpeg and ffprobe as upstream does and says so when they are missing; tested with a stand-in, not with the real ones -->
- [x] LLM-443 Audio budget per request 20 min / 64 MiB; oldest retired to a 50% watermark and replaced by `[audio omitted: <reason>; file at <path>]`; audio/video is stripped for routes without the capability (agent/audio_eviction_policy.py:39-67,160-264) <!-- hermes.llm · old recordings leave a request in steps of half the budget, the newest stays and what went stays away -->
- [x] LLM-444 `audio_too_large` rejection halves the session audio budget once; 413 with replayed clips drops them to notes (agent/audio_eviction_policy.py:269-297; agent/image_replay.py:564-588) <!-- hermes.llm · a model that does not hear gets a note for each recording, and a refusal for their size is met once and remembered -->
- [x] LLM-445 `image_too_large` rejection shrinks images and retries once; if nothing can shrink, fail over / surface (agent/turn_api_error.py:353-412; agent/compaction/conversation_compression_image_shrink.py) <!-- hermes.llm · a refused picture is sent again smaller, and from then on at once; the refusal says how large a side or a request may be; only pictures that weigh something are made smaller for the whole request -->
- [x] LLM-446 Token estimate: 1,500 per image until provider usage teaches better; audio ≈ 10 tokens/s (agent/compaction/policy.py:39; agent/media_input.py:63)

### 3S. Mixture of Agents, external-agent providers, local proxy, network

- [x] LLM-447 Provider `moa` is virtual: the model name is a preset; references advise, the aggregator is the acting model (hermes_cli/config_defaults.py:1325-1352; agent/moa_loop.py:147-156)
- [x] LLM-448 `moa.default_preset` "default", `active_preset` "", `save_traces` false, `trace_dir` "", `privacy_filter` "" | "display" | "full" (hermes_cli/config_defaults.py:1328-1345)
- [x] LLM-449 Preset keys: `enabled`, `reference_models[{provider, model, enabled, reasoning_effort}]`, `aggregator`, `reference_temperature`, `aggregator_temperature`, `reference_timeout`, `fanout` (`per_iteration` | `user_turn` | `every_n:N`, unparseable = `user_turn`), `degraded_reference_policy` "loud" | "silent" (hermes_cli/moa_config.py:62-80,195-234) <!-- hermes.llm · a preset that is off asks nobody, an unreadable cadence is once per message, and lost advice can go unsaid -->
- [x] LLM-450 `/moa <prompt>` runs one prompt through the default preset then restores the model; rejected while busy (hermes_cli/commands.py:173-174; hermes_cli/cli_model_switch_mixin.py:1201) <!-- hermes.gateway · moa runs one prompt on the default preset, and the turn after it on the chat's own model; hermes.rpc · /moa takes the preset for one turn and leaves the session its model -->
- [x] LLM-451 CLI `hermes moa list|ls`, `configure|config`, `delete|rm` (hermes_cli/subcommands/moa.py:14-22) <!-- hermes.cli · moa lists, changes and deletes presets without losing other settings -->
- [x] LLM-452 References run in parallel (max 8), see tool calls in full but tool results head+tail previewed to 4,000 chars, get the fixed advisor system prompt, and are trimmed to their own window (8,192 output reserve, 10% margin) (agent/moa_loop.py:161-223,520-621,752-890) <!-- hermes.llm · at most eight advisers work at the same time, and every one is heard; an adviser with a small window gets the newest part of the conversation, from a user's message on; MoA advisers see calls in full, only previews of results and a user turn last -->
- [x] LLM-453 A failed reference never fails the turn; interrupted slots read "[skipped: interrupted by user]"; reused guidance is prefixed with the stale-guidance warning (agent/moa_loop.py:463-519,626-799)
- [x] LLM-454 Each slot is priced with its own provider/api_mode and added to session usage (agent/moa_loop.py:426-446; agent/moa_accounting.py) <!-- hermes · a session knows what its answers cost and what its side models used; hermes.llm · MoA advises in parallel, keeps acting tools, reuses guidance and counts spend only once -->
- [x] LLM-455 `save_traces` appends each MoA turn to `<HERMES_HOME>/moa-traces/<session_id>.jsonl`; `privacy_filter` redacts emails, phones and secrets from display/traces ("full": also from the aggregator prompt) (agent/moa_trace.py:1-40; agent/moa_loop.py:49-124) <!-- hermes.llm · MoA advises in parallel, keeps acting tools, reuses guidance and counts spend only once; MoA resolves selected presets, cadence, privacy, slot controls and default routing; MoA advisers see calls in full (secrets, mail addresses and phone numbers are hidden) -->
- [ ] LLM-456 External-process providers speak ACP v1 over stdio JSON-RPC: `initialize` (fs read/write capabilities), `session/new {cwd, mcpServers: []}`, `session/prompt`, `session/update`; one 900 s budget for the whole session (agent/acp_client.py:47-64,475-590) <!-- open: providers that are programs of their own (ACP client side) are not ported; only the ACP server side is -->
- [ ] LLM-457 ACP client requests: `session/request_permission` answered `cancelled`; `fs/read_text_file` and `fs/write_text_file` confined to the session cwd; other methods get -32601 "ACP client method '<m>' is not supported by Hermes yet." (agent/acp_client.py:256-305,599-612) <!-- open: providers that are programs of their own (ACP client side) are not ported; only the ACP server side is -->
- [ ] LLM-458 The requested model is applied over ACP after `session/new`, only if the account advertises it; `--acp` support is probed so a CLI without it fails fast (agent/acp_client.py:65-93,191-222,541-575) <!-- open: providers that are programs of their own (ACP client side) are not ported; only the ACP server side is -->
- [x] LLM-459 `key_cmd`: operator shell command, 15 s timeout, stdin closed, profile env; output is a bare token or JSON with `access_token` and optional expiry; cached until 60 s before expiry, 900 s without TTL; failures raise with the provider label and never print the token (agent/command_token_source.py:28-33,49-166) <!-- hermes.llm · key_cmd uses only profile variables and never prints failed output; key_cmd timeout names the provider without exposing command or output; a command token refreshes a minute before expiry -->
- [x] LLM-460 `hermes proxy start [--provider nous|xai] [--host 127.0.0.1] [--port 8645]` re-serves an OAuth subscription as an OpenAI-compatible endpoint: `GET /health` (never upstream), `/v1/*` only for allowed paths (Nous: chat/completions, completions, embeddings, models; xAI: also responses) (hermes_cli/proxy/cli.py:196; server.py:47-48,321-322; adapters/nous_portal.py:25; adapters/xai.py:19) <!-- hermes.llm · proxy health stays local, restricts paths, and xAI rotates on 429 without refreshing; hermes.llm · Nous proxy rejects responses and retries a 401 with the saved replacement bearer; hermes.cli · the proxy says who is logged in, wants a login, a free port and a key only its owner can read -->
- [x] LLM-461 Proxy requires `Authorization: Bearer <proxy token>` (constant-time), checks Host and Origin (`host_not_allowed`, `origin_not_allowed`), publishes the token owner-only in HERMES_HOME and reuses it across restarts (hermes_cli/proxy/server.py:63-155; cli.py:40-145)
- [x] LLM-462 Proxy refreshes the credential on upstream 401; xAI rotates the pooled key on 429 without refreshing (hermes_cli/proxy/adapters/xai.py:67-80; adapters/nous_portal.py:58)
- [ ] LLM-463 LLM HTTP honours HTTPS_PROXY, HTTP_PROXY, ALL_PROXY (either case) and NO_PROXY (hosts and domain suffixes); loopback is added to NO_PROXY for child processes (agent/proxy_bypass.py:20-145; agent/process_bootstrap.py:203-216) <!-- open: proxies and NO_PROXY hold for every model request (hermes.net, tunnel_tests.blood); programs the agent starts do not get this machine added to NO_PROXY -->
- [ ] LLM-464 TLS trusts the OS store; an existing `SSL_CERT_FILE` is added on top; OAuth flows take `--ca-bundle` / HERMES_CA_BUNDLE, SSL_CERT_FILE, REQUESTS_CA_BUNDLE (agent/ssl_verify.py:38,182-260; hermes_cli/auth_device_flow.py:296-297; auth_nous.py:1928) <!-- open: the system's store is used. Blood's HTTP client has one trust store for all connections, so no bundle can be added for one of them -->
- [x] LLM-465 `network.force_ipv4` false; connections otherwise race IPv6/IPv4 (happy eyeballs) (hermes_cli/config_defaults.py:1976-1980; agent/process_bootstrap.py:44-130) <!-- hermes.net · network.force_ipv4 leaves IPv6 out, except for a host that has nothing else; without the switch the addresses are tried one after the other, not as a race -->
- [ ] LLM-466 Idle keep-alive 20 s, 120 s for inference-api.nousresearch.com without a proxy (agent/process_bootstrap.py:81-92) <!-- open: Blood's HTTP client keeps its own pool and has no setting for idle time -->

## 4. Wire and file formats

### 4.1 Provider table

"chat" = `chat_completions` + API key unless stated. `P/<x>` = `plugins/model-providers/<x>/__init__.py`. Registry rows: hermes_cli/auth.py:178-245; overlays: hermes_cli/providers.py:30-125; picker order: hermes_cli/models_catalog_static.py:358-396. Aggregators: nous, openrouter, ai-gateway, kilocode (models_catalog_static.py:679).

| provider (aliases) | base URL (override env) | auth | api_mode | quirks | source |
|---|---|---|---|---|---|
| actual (actual-computer, actualcomputer, aci) | https://api.actual.inc/v1 (ACTUAL_BASE_URL; local http://127.0.0.1:8080/v1) | ACTUAL_API_KEY; local placeholder `dummy-actual-local-api-key` | chat | thinking toggle; effort none sends thinking disabled | P/actual |
| ai-gateway (vercel, vercel-ai-gateway, ai_gateway, aigateway) | https://ai-gateway.vercel.sh/v1 (AI_GATEWAY_BASE_URL) | AI_GATEWAY_API_KEY | chat | HTTP-Referer + X-Title headers; extra_body.reasoning default medium; aux google/gemini-3-flash | P/ai-gateway:23 |
| alibaba (dashscope, alibaba-cloud, qwen-dashscope, aliyun) | https://dashscope-intl.aliyuncs.com/compatible-mode/v1 (DASHSCOPE_BASE_URL) | DASHSCOPE_API_KEY | chat | preserve-thinking extras (all alibaba rows) | P/alibaba:24 |
| alibaba-cn (dashscope-cn, alibaba-cloud-cn) | https://dashscope.aliyuncs.com/compatible-mode/v1 (DASHSCOPE_CN_BASE_URL) | DashScope key | chat | | P/alibaba:32 |
| alibaba-token-plan | https://token-plan.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1 | ALIBABA_TOKEN_PLAN_API_KEY | chat | | P/alibaba:40 |
| alibaba-token-plan-cn | https://token-plan.cn-beijing.maas.aliyuncs.com/compatible-mode/v1 | ALIBABA_TOKEN_PLAN_CN_API_KEY, ALIBABA_TOKEN_PLAN_API_KEY | chat | | P/alibaba:49 |
| alibaba-coding-plan (alibaba_coding, dashscope-coding) | https://coding-intl.dashscope.aliyuncs.com/v1 | ALIBABA_CODING_PLAN_API_KEY, DASHSCOPE_API_KEY | chat | | P/alibaba-coding-plan:28 |
| alibaba-coding-plan-cn | https://coding.dashscope.aliyuncs.com/v1 | ALIBABA_CODING_PLAN_CN_API_KEY first | chat | | P/alibaba-coding-plan:37 |
| anthropic (claude, claude-oauth, claude-code) | https://api.anthropic.com (ANTHROPIC_BASE_URL) | ANTHROPIC_API_KEY, ANTHROPIC_TOKEN, CLAUDE_CODE_OAUTH_TOKEN, PKCE OAuth | anthropic_messages | aux claude-haiku-4-5-20251001; /models paginated with `x-api-key`, `anthropic-version: 2023-06-01` | P/anthropic:56 |
| arcee (arcee-ai, arceeai) | https://api.arcee.ai/api/v1 (ARCEE_BASE_URL) | ARCEEAI_API_KEY | chat | | P/arcee |
| azure-foundry (azure, azure-ai-foundry, azure-ai) | none; AZURE_FOUNDRY_BASE_URL required | AZURE_FOUNDRY_API_KEY or Entra ID | model.api_mode; GPT-5/codex/o* → codex_responses | per-resource URL | P/azure-foundry:11 |
| bedrock (aws, aws-bedrock, amazon-bedrock, amazon) | https://bedrock-runtime.us-east-1.amazonaws.com (BEDROCK_BASE_URL) | AWS SDK chain | bedrock_converse (also Anthropic and Mantle routes) | no REST model listing; triple routing (runtime_provider_backends.py:319) | P/bedrock:14 |
| commandcode (commandcode-chat) | https://api.commandcode.ai/provider/v1 (COMMANDCODE_BASE_URL) | COMMANDCODE_API_KEY | chat | deepseek/ models use DeepSeek thinking controls | P/commandcode |
| commandcode-anthropic (commandcode-claude) | same host (COMMANDCODE_ANTHROPIC_BASE_URL) | COMMANDCODE_API_KEY as Bearer | anthropic_messages | | P/commandcode |
| custom (ollama, local, vllm, llamacpp, llama.cpp, llama-cpp) | user (CUSTOM_BASE_URL) | optional key | chat | default effort medium; `options.num_ctx`; disabled → effort none ("low" for some minimax) + `think:false` on Ollama; groq effort → "default" | P/custom:103 |
| deepinfra (deep-infra, deepinfra-ai) | https://api.deepinfra.com/v1/openai (DEEPINFRA_BASE_URL) | DEEPINFRA_API_KEY | chat | aux deepseek-ai/DeepSeek-V4-Flash; vision model discovered | P/deepinfra:56 |
| deepseek (deepseek-chat, deep-seek) | https://api.deepseek.com/v1 (DEEPSEEK_BASE_URL) | DEEPSEEK_API_KEY | chat | thinking toggle + reasoning_effort on V4+; no json_schema | P/deepseek:57 |
| fireworks (fireworks-ai, fw) | https://api.fireworks.ai/inference/v1 | FIREWORKS_API_KEY | chat | attribution headers; aux accounts/fireworks/models/glm-5p2 | P/fireworks:33 |
| gmi (gmi-cloud, gmicloud) | https://api.gmi-serving.com/v1 (GMI_BASE_URL) | GMI_API_KEY | chat | HermesAgent User-Agent | P/gmi:11 |
| huggingface (hf, hugging-face, huggingface-hub) | https://router.huggingface.co/v1 (HF_BASE_URL) | HF_TOKEN | chat | | P/huggingface:11 |
| kilocode (kilo-code, kilo, kilo-gateway) | https://api.kilo.ai/api/gateway (KILOCODE_BASE_URL) | KILOCODE_API_KEY | chat | aggregator | P/kilocode:8 |
| kimi-coding (kimi, moonshot, kimi-for-coding) | https://api.moonshot.ai/v1 (KIMI_BASE_URL); `sk-kimi-` keys → https://api.kimi.com/coding | KIMI_API_KEY, KIMI_CODING_API_KEY | chat; anthropic_messages on /coding | no temperature; max_tokens 32000; thinking xor effort; K2 `thinking.keep="all"` | P/kimi-coding |
| kimi-coding-cn (kimi-cn, moonshot-cn) | https://api.moonshot.cn/v1 | KIMI_CN_API_KEY | chat | no vision aux | P/kimi-coding |
| lmstudio | http://127.0.0.1:1234/v1 (LM_BASE_URL) | LM_API_KEY or `dummy-lm-api-key` | chat | effort clamped to allowed_options from `/api/v1/models` | P/lmstudio |
| meta-ai (meta, muse, muse-spark, model-api, msl) | https://api.meta.ai/v1 (META_BASE_URL) | MODEL_API_KEY, META_API_KEY, META_MODEL_API_KEY | codex_responses | disabled → minimal; max_tokens 16384; no images in tool results | P/meta-ai |
| minimax (mini-max) | https://api.minimax.io/anthropic (MINIMAX_BASE_URL) | MINIMAX_API_KEY | anthropic_messages | on /v1: `reasoning_split` + adaptive thinking | P/minimax:43 |
| minimax-cn (minimax-china, minimax_cn) | https://api.minimaxi.com/anthropic (MINIMAX_CN_BASE_URL) | MINIMAX_CN_API_KEY | anthropic_messages | | P/minimax:48 |
| minimax-oauth (minimax-portal, minimax-global, minimax-oauth-io) | https://api.minimax.io/anthropic | OAuth user-code flow | anthropic_messages | aux MiniMax-M2.7 | P/minimax:57 |
| moa | moa://local | key `moa-virtual-provider` | virtual | presets, section 3S | agent/moa_loop.py |
| nebius-token-factory (nebius, nebius-tf, token-factory, tokenfactory) | https://api.tokenfactory.nebius.com/v1 (NEBIUS_BASE_URL) | NEBIUS_API_KEY, NEBIUS_TOKEN_FACTORY_API_KEY | chat | catalog `?verbose=true` | P/nebius-token-factory:40 |
| nous (nous-portal, nousresearch) | https://inference-api.nousresearch.com/v1 | device code; NOUS_API_KEY | chat (anthropic/* → anthropic_messages only with `nous.anthropic_wire` native/auto) | extra_body tags, session_id, provider{data_collection: deny, zdr}; 1h cache TTL max | P/nous:75 |
| novita (novita-ai, novitaai) | https://api.novita.ai/openai/v1 (NOVITA_BASE_URL) | NOVITA_API_KEY | chat | | P/novita:11 |
| nvidia (nvidia-nim, nim, build-nvidia, nemotron) | https://integrate.api.nvidia.com/v1 (NVIDIA_BASE_URL) | NVIDIA_API_KEY | chat | max_tokens 16384; strips name/tool_name on tool messages | P/nvidia:31 |
| ollama-cloud (ollama_cloud) | https://ollama.com/v1 (OLLAMA_BASE_URL) | OLLAMA_API_KEY | chat | effort none/low/medium/high/max; aux nemotron-3-nano:30b | P/ollama-cloud:40 |
| openai-api | https://api.openai.com/v1 (OPENAI_BASE_URL) | OPENAI_API_KEY | codex_responses | registry row, no plugin | hermes_cli/auth.py:178-245 |
| openai-codex (codex, openai_codex) | https://chatgpt.com/backend-api/codex (HERMES_CODEX_BASE_URL) | ChatGPT OAuth | codex_responses (or codex_app_server runtime) | sections 3D, 3E | P/openai-codex:9 |
| opencode-zen (opencode, zen) | https://opencode.ai/zen/v1 (OPENCODE_ZEN_BASE_URL) | OPENCODE_ZEN_API_KEY | per model | aux gemini-3-flash | P/opencode-zen:135 |
| opencode-go (go, opencode-go-sub) | https://opencode.ai/zen/go/v1 | OPENCODE_GO_API_KEY | per model | usage `GET …/go/v1/usage`; 429 "upstream request failed" = upstream_rate_limit; no images in tool results | P/opencode-zen:141 |
| openrouter (or) | https://openrouter.ai/api/v1 (OPENROUTER_BASE_URL) | OPENROUTER_API_KEY or PKCE | chat | session_id, provider prefs, pareto plugin; `x-grok-conv-id`; response cache | P/openrouter:210 |
| qwen-oauth (qwen, qwen-portal, qwen-cli) | https://portal.qwen.ai/v1 (HERMES_QWEN_BASE_URL) | existing Qwen CLI login; QWEN_API_KEY | chat | discontinued for new logins; max_tokens 65536; cache_control on last system part | P/qwen-oauth:69 |
| router (ramp-router, ramp, router.com) | https://api.router.com/v1 (RAMP_ROUTER_BASE_URL) | RAMP_ROUTER_API_KEY, ROUTER_API_KEY | codex_responses | effort values cached; aux gpt-5.4-mini | P/router |
| stepfun (step, stepfun-coding-plan) | https://api.stepfun.ai/step_plan/v1 (STEPFUN_BASE_URL) | STEPFUN_API_KEY | chat | aux step-3.5-flash | P/stepfun:8 |
| tencent-tokenhub (tencent, tokenhub, tencentmaas) | https://tokenhub.tencentmaas.com/v1 (TOKENHUB_BASE_URL) | TOKENHUB_API_KEY | chat | effort low/medium/high, default high | P/tencent-tokenhub |
| tencent-tokenplan (tokenplan, tencent-lkeap) | https://api.lkeap.cloud.tencent.com/plan/anthropic (TOKENPLAN_BASE_URL) | TOKENPLAN_API_KEY | anthropic_messages | registry row, no plugin | hermes_cli/auth.py:178-245 |
| upstage (solar) | https://api.upstage.ai/v1 (UPSTAGE_BASE_URL) | UPSTAGE_API_KEY | chat | effort default medium, none for solar-mini/syn-pro | P/upstage:53 |
| vertex (google-vertex, vertex-ai, gcp-vertex, vertexai) | computed from `vertex.project_id`/`region` | user ADC or service account (VERTEX_CREDENTIALS_PATH, GOOGLE_APPLICATION_CREDENTIALS) | chat | `extra_body.extra_body.google.thinking_config`; aux google/gemini-3.6-flash | P/vertex:31 |
| xai (grok, x-ai, x.ai) | https://api.x.ai/v1 (XAI_BASE_URL) | XAI_API_KEY | codex_responses | | P/xai:9 |
| xai-oauth (grok-oauth, x-ai-oauth, xai-grok-oauth) | https://cli-chat-proxy.grok.com/v1 | device/OAuth | codex_responses | pool usable by `hermes proxy` | P/xai |
| xiaomi (mimo, xiaomi-mimo) | https://api.xiaomimimo.com/v1 (XIAOMI_BASE_URL) | XIAOMI_API_KEY | chat | vision but not in tool results; aux vision mimo-v2.5 | P/xiaomi:8 |
| zai (glm, z-ai, z.ai, zhipu) | https://api.z.ai/api/paas/v4 (GLM_BASE_URL) | GLM_API_KEY, ZAI_API_KEY, Z_AI_API_KEY | chat | `thinking{enabled, clear_thinking:false}`; GLM-5.3 cannot disable; aux glm-4.5-flash | P/zai:83 |

UNKNOWN: `copilot`, `copilot-acp` and the Google/Gemini plugin (native `generateContent` adapter, Google OAuth) are catalog plugins ("left core", hermes_cli/left_core_migration/rows.py:222-251) and their source is not in this snapshot. Core keeps only agent/gemini_urls.py and agent/gemini_model_family.py.

### 4.2 Internal shapes other areas depend on

- History row (OpenAI chat shape) with extensions: `role`, `content`, `tool_calls[{id, type, function{name, arguments, thought_signature?}, extra_content?, _codex_output_index?}]`, `tool_call_id`, `reasoning`, `reasoning_content`, `reasoning_details`, `finish_reason`, `anthropic_content_blocks`, `bedrock_content_blocks`, `codex_reasoning_items`, `codex_message_items`, timestamp (agent/chat_completion_helpers.py:1590-1720). `_`-prefixed keys are metadata stripped before the wire (session_rules/turns.py:326-330).
- `NormalizedResponse{content, tool_calls[ToolCall{id, name, arguments(JSON string), provider_data}], finish_reason: stop|tool_calls|length|content_filter, reasoning, usage, provider_data}` (agent/transports/types.py).
- `CanonicalUsage{input_tokens, output_tokens, cache_read_tokens, cache_write_tokens, reasoning_tokens, request_count=1, raw_usage, cache_write_by_ttl}` (agent/usage_pricing.py:68-80).
- `ClassifiedError{reason, status_code, provider, model, message, error_context, retryable, should_compress, should_rotate_credential, should_fallback}` (agent/error_classifier.py:93-106).
- `FailoverReason` values: auth, auth_permanent, billing, rate_limit, upstream_rate_limit, upstream_blocked, region_blocked, overloaded, server_error, timeout, ssl_cert_verification, context_overflow, payload_too_large, image_too_large, image_corrupt, model_not_found, provider_policy_blocked, data_policy_denied, content_policy_blocked, guardrail_blocked, model_entitlement, incomplete_response, format_error, role_alternation, invalid_encrypted_content, multimodal_tool_content_unsupported, reasoning_mandatory, reasoning_configuration, thinking_signature, long_context_tier, oauth_long_context_beta_forbidden, llama_cpp_grammar_pattern, unknown (agent/error_classifier.py:44-80).
- Compaction markers are byte-exact and matched by clients (session_rules/turns.py:308-323; session_rules/summary_markers.py:11-16).

### 4.3 Files under HERMES_HOME

| file | shape | source |
|---|---|---|
| `auth.json` (+ `auth.lock`) | `{version: 1, updated_at, active_provider, providers{id: state}, credential_pool{provider: [entry]}}`, owner-only, fsynced | hermes_cli/auth.py:485,711-793; auth_constants.py:52 |
| pool entry | `{id(6 hex), label, auth_type, priority, source, access_token, refresh_token, last_status, last_status_at, last_error_{code,reason,message,reset_at}, status_cleared_at, base_url, expires_at, expires_at_ms, last_refresh, inference_base_url, agent_key, agent_key_expires_at, request_count, model_cooldowns, model_cooldown_kinds}` + unknown keys preserved | agent/credential_pool/entries.py:152-290 |
| `.anthropic_oauth.json` | Anthropic PKCE tokens (profile, then root fallback) | agent/anthropic_credentials.py:1093-1102 |
| `nous_auth.json` | shared Nous login across profiles | hermes_cli/auth_nous.py:469 |
| `context_length_cache.yaml` | `{context_lengths{"model@base_url": n}, bedrock_confirmed_v1{key: n}}` | agent/model_metadata.py:1071-1150 |
| `models_dev_cache.json` + ETag sidecar | raw models.dev registry, TTL 4 h | agent/models_dev.py:30,245-336 |
| `cache/model_catalog.json` | `{version, providers{...}}`, TTL 20 min | hermes_cli/model_catalog.py:42-132,262 |
| `provider_models_cache.json`, `ollama_cloud_models_cache.json` | live model lists | hermes_cli/models.py:1818; models_local.py:634 |
| `cache/openrouter_curated_catalog.json`, `cache/nous_recommended_cache.json`, `cache/reasoning_caps.json` | catalog caches | hermes_cli/models.py:154,359; models_reasoning_caps.py:87 |
| `cache/router_catalog.json` | `{ts, efforts{model: [..]}}` | P/router:142-175 |
| `cache/prompt_cache_routes.json` | key `provider\|endpoint\|model\|explicit\|implicit`, entry with `updated`, counters and gap lists; 500 entries, 7 days | agent/prompt_cache_routes.py:29-112,44-45 |
| `bws_cache.json` / `bws_cache.enc.json` | `{key, secrets, fetched_at}`; encrypted form `{version:1, key, salt, nonce, ciphertext}` with HKDF-SHA256 + AES-GCM, AAD = key | agent/secret_sources/_cache.py:79-156; bitwarden.py:53-55,270-300 |
| `op_cache.json` | 1Password cache, same envelope | agent/secret_sources/onepassword.py:54 |
| `proxy_token` | one token line, owner-only | hermes_cli/home_data_layout.py:44; hermes_cli/proxy/cli.py:40-75 |
| `moa-traces/<session_id>.jsonl` | one MoA turn per line | agent/moa_trace.py:1-40 |
| `compression_locks` table in the session DB | `(session_id PK, holder, acquired_at, expires_at)` | persistence/sqlite/_schema_ddl.py:479 |

External files read (not owned): `~/.qwen/oauth_creds.json` (hermes_cli/auth_qwen.py:30), `$CODEX_HOME/auth.json` (hermes_cli/auth_codex.py:609), Claude Code credentials (section 3L).

### 4.4 OAuth flows and client ids

The port ships no registered client id. Each flow below reads the id from user config or a `--client-id` flag; upstream's constants are cited only so they can be excluded.

| flow | type | endpoints / scope | upstream id constant (do not copy) | user needs own |
|---|---|---|---|---|
| Anthropic | PKCE, paste code | authorize https://claude.ai/oauth/authorize; redirect https://console.anthropic.com/oauth/code/callback; `org:create_api_key user:profile user:inference` | agent/anthropic_credentials.py:36 (Claude Code's; UA :43) | yes; API key works without it |
| OpenAI Codex | loopback :1455 / device | https://auth.openai.com/oauth/authorize, /oauth/token; `openid profile email offline_access` | hermes_cli/auth_constants.py:99 | yes; or import an existing Codex CLI login |
| xAI | device code | https://auth.x.ai, /oauth2/device/code; `openid profile email offline_access grok-cli:access api:access` | hermes_cli/auth_constants.py:104 | yes |
| MiniMax | user code, grant `urn:ietf:params:oauth:grant-type:user_code` | https://api.minimax.io, https://api.minimaxi.com; `group_id profile model.completion` | hermes_cli/auth_constants.py:85 | yes |
| Qwen | refresh only | https://chat.qwen.ai/api/v1/oauth2/token | hermes_cli/auth_constants.py:111 | yes, for refresh |
| Nous Portal | device code | https://portal.nousresearch.com | hermes_cli/auth_constants.py:62 | yes |
| Nous free tier | anonymous | https://welcome-api.nousresearch.com/v1 | hermes_cli/anon_auth.py:49 | not in the port (DECISIONS.md D12) |
| OpenRouter | PKCE | no client id | none | no |
| Azure Entra | user's AZURE_CLIENT_ID / chain | n/a | none | user config |
| Vertex | ADC / service account | n/a | none | user's GCP identity |
| Google (Gemini plugin) | UNKNOWN: plugin not in snapshot | UNKNOWN | not in this repo | yes (upstream forbids redistribution) |
| plugin PKCE / declarative OAuth | profile hooks | per plugin (hermes_cli/auth_oauth_pkce_plugin.py) | per plugin | per plugin |

SSH/headless guide text points at https://hermes-agent.nousresearch.com/docs/guides/oauth-over-ssh.

## 5. Interfaces

Upstream names and signatures; the port's contract is owned elsewhere.

### Called by other areas

| caller | upstream call | source |
|---|---|---|
| agent loop | `resolve_runtime_provider(*, requested, explicit_api_key, explicit_base_url, target_model)` → {provider, api_mode, base_url, api_key, source, …} | hermes_cli/runtime_provider.py:1424 |
| agent loop | `build_api_kwargs(agent, api_messages, tools_for_api)` | agent/chat_completion_helpers.py:1485 |
| agent loop | `interruptible_api_call(agent, api_kwargs)`, `interruptible_streaming_api_call(agent, api_kwargs, *, on_first_delta)` | agent/chat_completion_helpers.py:1271,3795 |
| agent loop | `build_assistant_message(agent, assistant_message, finish_reason)` | agent/chat_completion_helpers.py:1617 |
| agent loop | `classify_api_error(error, *, provider, model, approx_tokens, context_length, num_messages, base_url, api_key)` | agent/error_classifier.py:1216 |
| agent loop | `try_activate_fallback(agent, reason, reset_at)`, `handle_max_iterations(...)` | agent/chat_completion_helpers.py:1976,2140 |
| agent loop, gateway, CLI | `compress_context(agent, messages, system_message, *, approx_tokens, task_id, focus_topic, force, …, trigger, overflow_reason)` | agent/compaction/conversation_compression.py:1520 |
| tools, gateway, state (titles), cron | `call_llm(task, *, provider, model, base_url, api_key, messages, temperature, max_tokens, tools, timeout, extra_body, reasoning_config, extra_headers, api_mode, stream, …)` and `async_call_llm` | agent/auxiliary_client.py:7720,8011 |
| vision/image tools | `resolve_vision_provider_client(...)`, `resolve_provider_client(...)` | agent/auxiliary_client.py:5359,5094 |
| status bar, `/usage`, gateway | `get_model_context_length(model, base_url, api_key, config_context_length, provider, custom_providers)`, `estimate_request_tokens_rough(messages, *, system_prompt, tools)` | agent/model_metadata.py:2128,2439 |
| accounting | `normalize_usage(usage, *, provider, api_mode)`, `estimate_usage_cost(model, usage, *, provider, base_url, api_key)` | agent/usage_pricing.py:782,903 |
| transports | `get_transport(api_mode)`; `convert_messages`, `convert_tools`, `build_kwargs`, `normalize_response`, `validate_response`, `extract_cache_stats`, `map_finish_reason` | agent/transports/__init__.py:21-26; base.py:25-51 |
| every area needing a secret | `get_secret(name, default)`, `set_secret_scope(secrets, *, profile_home)` | agent/secret_scope.py:194,245 |
| CLI/TUI/desktop | `load_pool(provider)`; auth, `/model`, `/usage`, `/moa`, `/compress` commands (sections 3J, 3L, 3M, 3N) | agent/credential_pool/seeding.py:655 |

### Called into other areas

| into | what | why |
|---|---|---|
| state | session rows (usage columns, compaction rewrite), `compression_locks`, cooldown and rearm records, session search | compaction, accounting (persistence/) |
| session_rules (tools-core doc) | summary markers, tool pairing, replay repair | session_rules/ |
| tools | tool schemas, file-safety read guard, `terminal` child env for `key_cmd`, todo snapshot | agent/image_routing.py:655; command_token_source.py:49 |
| plugins/hooks | provider profiles, `llm_request`/`llm_response` hooks, plugin error judge, context engine, memory checkpoint | providers/base.py; agent/error_classifier.py:1210 |
| config | config.yaml, `.env`, profile home | hermes_cli/config*.py |
| UI surfaces | stream deltas, reasoning deltas, status/notice callbacks, interrupt flag | agent/chat_completion_helpers.py:3795 |

## 6. Outside dependencies

Versions from pyproject.toml:40-700.

| dependency | used for | Blood replacement |
|---|---|---|
| openai 2.54.0 | chat completions, Responses, streaming, typed errors | own wire code on `http` (client + SSE) and `std.json` |
| anthropic 0.125.0 | Messages API, streaming events, OAuth headers | same, own wire code |
| boto3 / botocore | Bedrock Converse, ListFoundationModels, AWS credential chain, SigV4, event stream | GAP: SigV4 signer on `std.crypto` HMAC, `application/vnd.amazon.eventstream` decoder, credential chain (env, shared config/SSO, IMDS). Smallest: env + profile keys and bearer token first |
| google-auth | Vertex ADC and service-account tokens | GAP: RS256 JWT assertion with `jwt` (early) or `crypto.awslc` + token POST; ADC file and metadata server by hand |
| azure-identity | Entra ID credential chain | GAP: client-credentials and managed-identity token requests over `http`; document unsupported chain members |
| httpx / httpcore[socks], aiohttp, requests | HTTP/1.1+2, pooling, keep-alive, timeouts | `http` + `tls.awslc` for every real connection (DECISIONS.md D6). GAP: no HTTP(S)/SOCKS proxy support seen in pkg/http (needed for LLM-463); add CONNECT tunnelling to the client |
| truststore, certifi | OS trust store, extra CA bundles | `tls.TrustStore.system()` and `TrustStore.from_pem` exist. GAP to verify: passing a custom store into the `tls.awslc` client for SSL_CERT_FILE / `ssl_ca_cert` / `ssl_verify: false` |
| websockets 15.0.1 | Codex WebSocket transport | `http` WebSockets |
| PyJWT[crypto] | decoding token expiry/claims | `std.json` + base64 for unverified claims; `jwt` (early) to sign |
| cryptography 50.0.2 | AES-GCM + HKDF for the encrypted secret cache | `std.crypto` HKDF, `crypto.awslc` AES-GCM (FFI) or `crypto` |
| python-dotenv | `.env` | `config` |
| ruamel.yaml / PyYAML | config, context cache | `yaml` (early) |
| pydantic 2.14.4 | SDK response models | `std.json` decoding; keep unknown fields (`model_extra` carries reasoning) |
| Pillow 13, pillow-heif | resize/transcode images | `image`. GAP: HEIC/AVIF decode (skip with a clear note) |
| psutil | child process cleanup | `std` process APIs |
| zstd/gzip request compression | Codex request compression | `std.compress` |
| models.dev, OpenRouter, provider `/models` | catalog data | `http` + `cache` |
| retry/backoff, rate limit code | retries | `schedule`, `ratelimit`, `std.sync.SingleFlight` |
| secrets in memory/logs | redaction | `std.Redacted` |
| ffmpeg, ffprobe (binaries) | audio/video conversion | subprocess, same as upstream |
| `codex`, ACP agent CLIs, `bws`, `op` (binaries) | app-server runtime, external agents, secret sources | subprocess + `jsonrpc` (early) |
| tokenizer | none required: upstream estimates by characters (agent/model_metadata.py:2285) | n/a |

## 7. Oracles

Best first; paths are under upstream `tests/`.

1. `agent/transports/test_provider_wire_snapshot.py` + `fixtures/provider_wire_snapshot.json`: exact request sent to every registered provider.
2. `agent/transports/test_provider_wire_snapshot_variants.py` + `fixtures/provider_wire_snapshot_variants.json`.
3. `fakes/providers/{anthropic_messages,openai_responses,chat_variants,bedrock_converse,codex_app_server,fake_acp_agent,gemini_native,vertex,oauth_token_server,catalog_fake,catalog_oauth}.py` and `fakes/fake_llm_provider.py`: behaviour of the fake servers to rebuild in Blood.
4. `agent/error_classifier/` and `agent/test_error_classifier*.py`: error text → reason/flags tables.
5. `agent/transports/test_{chat_completions,codex_transport,codex_websocket,codex_app_server*,bedrock_transport,finish_reason_normalization,types}*.py`.
6. `agent/test_anthropic_*.py` (adapter, thinking replay, OAuth, pool, stream), `agent/test_bedrock_*.py`, `agent/test_codex_responses_*.py`.
7. `agent/compaction/` property tests (decision, policy, assembly, anchors, lifecycle), `agent/test_context_compressor_*.py`, `agent/test_413_*.py`.
8. `agent/prompt_cache_lifecycle/`, `agent/test_account_usage*.py`.
9. `hermes_cli/test_auth_*.py`, `providers/test_*.py` with `providers/fake_pkce_idp.py`.
10. `fixtures/spark_failing_turn_shape.json`, `fixtures/signed_thinking.py`, `fixtures/audio/`, `fixtures/context_engine_doubles.py`.
11. `contracts/conversation/` for how rows are stored and replayed.

## 8. Slices

Owners follow DECISIONS.md D1: wires, routes, providers, credentials, errors, retry, catalog and usage are `packages/llm/` (extend what is there); compaction, token estimates and prompt caching are `packages/compact/`; proxies and guarded HTTP are `packages/net/`; `.env` and profiles are `packages/config/`; redaction is `packages/safety/`; `compression_locks` is `packages/store/`. Estimates are product Blood lines without tests.

| # | slice | owned paths | checklist ids | needs | est. lines |
|---|---|---|---|---|---|
| S1 | HTTP client rules: SSE, timeouts, proxy, TLS, keep-alive (with the `net` owner) | `packages/net/` | 368, 463-466 | none (proxy GAP first) | 1,500 |
| S2 | secret lookup, profile scope, external sources, `key_cmd` (`.env` loading stays in `packages/config/`) | `packages/llm/secrets/` | 280-294, 459 | none | 2,500 |
| S3 | provider table, aliases, config keys, runtime resolution | `packages/llm/provider/` | 001-044 | S2 | 4,500 |
| S4 | chat_completions request + per-provider quirks, reasoning, fast mode | `packages/llm/chat*` | 045-069, 212-227 | S3 | 3,500 |
| S5 | streaming parsers, tool-call deltas, watchdogs | `packages/llm/stream/` | 070-101 | S1, S4 | 2,500 |
| S6 | error classifier, retries, rate limits, fallback chain | `packages/llm/error*`, `packages/llm/retry/` | 228-258 | S3 | 3,000 |
| S7 | auth store, credential pool | `packages/llm/auth/`, `packages/llm/pool/` | 259-279, 295-301, 318 | S2, S3 | 3,500 |
| S8 | anthropic_messages | `packages/llm/anthropic/` | 154-186 | S5, S6 | 3,500 |
| S9 | codex_responses + WebSocket | `packages/llm/responses/` | 102-134 | S5, S6 | 4,000 |
| S10 | OAuth logins and refresh | `packages/llm/oauth/` | 302-317, 319 | S7 | 3,500 |
| S11 | model metadata, context length, catalog, `/model` data | `packages/llm/models/` | 320-337 | S3 | 4,000 |
| S12 | usage, pricing, cost, account limits | `packages/llm/usage/` | 338-352 | S11 | 2,000 |
| S13 | auxiliary client | `packages/llm/aux/` | 353-372 | S4-S9 | 2,500 |
| S14 | prompt caching and cache lifecycle | `packages/compact/cache/` | 373-383 | S8, S9 | 1,500 |
| S15 | media input and eviction | `packages/llm/media/` | 429-446 | S4, S8, S13 | 3,000 |
| S16 | compaction: decision, cut, stubs, summary, lock | `packages/compact/` | 384-428 | S11, S13, `packages/store` | 7,000 |
| S17 | Bedrock, Vertex, Azure, Gemini compat | `packages/llm/cloud/` | 187-211 | S8, AWS/GCP GAPs | 4,000 |
| S18 | codex_app_server and ACP | `packages/llm/agentproc/` | 135-153, 456-458 | S6, tools approvals | 2,500 |
| S19 | Mixture of Agents | `packages/llm/moa/` | 447-455 | S13 | 1,500 |
| S20 | local subscription proxy | `packages/llm/proxy/` | 460-462 | S7, S10 | 600 |

Total about 60,600 lines.

## 9. Traps

- LLM-311 (anonymous Nous free tier) describes upstream only: DECISIONS.md D12 keeps it out of the port; the box stays unchecked and the command says so.
- Provider plugins written in Python cannot run (DECISIONS.md D3): the 37 bundled profiles become Blood data and functions; user plugins with provider hooks need the stdio JSON-RPC plugin contract.

- `SUMMARY_PREFIX` and the end marker are matched by clients and by later passes; byte changes break replay (session_rules/turns.py:308-323; summary_markers.py:11).
- A summary or a request may quote a marker; it is a boundary only in the exact paragraph positions the writer uses (session_rules/summary_markers.py:1-56).
- Resolution ladder order is behaviour; reordering silently sends a key to another host (hermes_cli/runtime_provider.py:1424-1600). Host matching is exact, never substring (runtime_provider.py:135-173).
- `_`-prefixed message keys are local metadata; strict gateways reject unknown keys, so they must be stripped (session_rules/turns.py:326-330).
- Signed/encrypted reasoning blocks must be replayed only to the route that produced them, in original order (agent/chat_completion_helpers.py:1678-1720; section 3H).
- Image retirement is a step function and latched per session to keep the cached prefix stable; an exact `count - limit` is wrong (agent/image_eviction_policy.py:148-208).
- Prompt-cache prefix stability: do not reorder or re-render earlier rows between calls (section 3P).
- A held compression lock means defer, not fail; a benign deferral must not be shown as a lost reply (agent/compaction/decision.py:97-155).
- Fatal vs transient block reasons differ: only `ineffective`-type latches count toward exhaustion (agent/compaction/decision.py:57-62,143-150).
- Auth/quota/network/server summary failures abort without rotating or trimming, even with `abort_on_summary_failure: false` (agent/compaction/summary.py:288-332).
- 429 is not one thing: account quota, upstream provider limit and temporary overload rotate, fail over or wait differently (section 3I).
- Single-use refresh tokens: never refresh twice concurrently, record a spent rotation before anything else can reuse it (agent/anthropic_credentials.py; LLM-303, LLM-305).
- `key_cmd` runs with the served profile's env, not the launcher's (agent/command_token_source.py:49-90).
- A missing secret inside a profile scope must not fall back to the process environment (agent/secret_scope.py:194-270).
- `SSL_CERT_FILE` is added to the OS store, not a replacement (agent/ssl_verify.py:182-260).
- Compat shim modules (old import paths) are not behaviour; drop them (section 2).
