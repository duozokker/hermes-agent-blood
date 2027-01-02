# Parity map: cli

## 1. Purpose

The terminal front end of Hermes: the `hermes` command, its subcommands, the interactive REPL and slash commands.
Covers config.yaml, `.env`, profiles, setup, model and auth commands, skins, completion, doctor, logs and sessions.
Upstream paths are relative to the pinned checkout (commit 932ca7f).

## 2. Files

Paths in the first column are under `hermes_cli/` unless they start with another directory. Files of 700+ lines get their own row; smaller ones are grouped.
`out of area: X` rows are listed so that nothing is lost; another mapper owns them.

| upstream path | non-test lines | what it does | port / merge into X / drop + why |
|---|---:|---|---|
| `cli.py` (repo root) | 1847 | `HermesCLI` assembly, `process_command` dispatch, quick commands, `python cli.py` legacy entry | port (dispatch merges into the slash registry); drop the legacy `fire` entry: Python glue |
| `hermes` (repo root) | 11 | launcher script | drop: Python packaging glue |
| `cli-config.yaml.example` (repo root) | 2562 | annotated sample config.yaml shipped to users | port as a data file |
| `locales/*.yaml` (repo root) | 95495 (all languages; `en.yaml` 4285) | every user-visible CLI, gateway and tips string | port as data files |
| `agent/i18n.py`, `agent/i18n_layers.py`, `agent/i18n_languages.py` | 671 | string lookup, language layering (plugins, user), language list | port |
| `hermes_cli/AGENTS.md`, `hermes_cli/assets/*.png`, `hermes_cli/data/*.json`, `hermes_cli/process_supervisor.sh` | 1116 | contributor notes, two banner images, former default values / revoked skills / plugin API list, Windows-free process supervisor script | drop AGENTS.md (repo docs); `data/*.json` UNKNOWN: former_config_defaults serves migrations, revoked-skills and plugin_api belong to extensions; supervisor script belongs to server-ops |
| `main.py` | 3139 | Hermes CLI - Main entry point (entry point, argument parsing, startup, process plumbing) | port (merge into one `cli/main`; drop `_startup_fast` import tricks: Python packaging glue) |
| `__init__.py`, `_parser.py`, `_startup_fast.py`, `cpu_profile.py`, `gc_pace.py`, `hosting.py`, `install_identity.py`, `install_state.py`, `main_agent_cmds.py`, `main_ignored_config.py`, `main_profile_recovery.py`, `main_query_file.py`, `main_resume_args.py`, `mem_trim.py`, `relaunch.py`, `resource_limits.py`, `stdio.py`, `steward.py`, `termination_guard.py`, `timeouts.py` | 3401 | entry point, argument parsing, startup, process plumbing | port (merge into one `cli/main`; drop `_startup_fast` import tricks: Python packaging glue) |
| `subcommands/__init__.py`, `subcommands/_registry.py`, `subcommands/_shared.py`, `subcommands/acp.py`, `subcommands/approvals.py`, `subcommands/auth.py`, `subcommands/backup.py`, `subcommands/browser.py`, `subcommands/bundles.py`, `subcommands/checkpoints.py`, `subcommands/clipboard.py`, `subcommands/cloud.py`, `subcommands/codex_runtime.py`, `subcommands/completion.py`, `subcommands/computer_use.py`, `subcommands/computer_use_screen.py`, `subcommands/config.py`, `subcommands/connectors.py`, `subcommands/console.py`, `subcommands/cron.py`, `subcommands/curator.py`, `subcommands/dashboard.py`, `subcommands/debug.py`, `subcommands/doctor.py`, `subcommands/dump.py`, `subcommands/egress.py`, `subcommands/fallback.py`, `subcommands/gateway.py`, `subcommands/gui.py`, `subcommands/hooks.py`, `subcommands/import_cmd.py`, `subcommands/insights.py`, `subcommands/journey.py`, `subcommands/login.py`, `subcommands/logout.py`, `subcommands/logs.py`, `subcommands/machines.py`, `subcommands/mcp.py`, `subcommands/memory.py`, `subcommands/migrate.py`, `subcommands/moa.py`, `subcommands/model.py`, `subcommands/monitoring.py`, `subcommands/pairing.py`, `subcommands/pause.py`, `subcommands/peer.py`, `subcommands/pets.py`, `subcommands/plugins.py`, `subcommands/profile.py`, `subcommands/prompt_size.py`, `subcommands/secrets.py`, `subcommands/security.py`, `subcommands/sessions.py`, `subcommands/setup.py`, `subcommands/skills.py`, `subcommands/skin.py`, `subcommands/slack.py`, `subcommands/status.py`, `subcommands/tools.py`, `subcommands/uninstall.py`, `subcommands/update.py`, `subcommands/usage.py`, `subcommands/vault.py`, `subcommands/verify.py`, `subcommands/webapp.py`, `subcommands/webhook.py`, `subcommands/whatsapp.py`, `subcommands/worktree.py` | 5768 | one argparse builder per subcommand | port (merge into the command tree; `subcommands/peer.py` also holds the peer client) |
| `cli_backup_command.py`, `cli_reload_command.py`, `cli_unknown_command.py`, `commands.py`, `commands_platforms.py`, `slash_exec.py` | 1481 | slash command registry and dispatch | port (merge; platform derivations shared with gateway) |
| `commands_completion.py`, `completion.py`, `pt_input_extras.py` | 1152 | REPL completion, shell completion, extra key sequences | port (`pt_input_extras` merges into the line editor) |
| `cli_tui_mixin.py` | 2253 | prompt_toolkit TUI construction, key-binding handlers, and overlay display fragm (REPL input, layout, key bindings, clipboard, curses menus) | port (merge into a `cli/repl` + `cli/menu`) |
| `curses_ui.py` | 958 | Curses checklist / radiolist / single-select menus with keyboard navigation and  (REPL input, layout, key bindings, clipboard, curses menus) | port (merge into a `cli/repl` + `cli/menu`) |
| `callbacks.py`, `cli_enter_burst.py`, `cli_footer_split.py`, `cli_output.py`, `cli_panel.py`, `cli_terminal_input.py`, `cli_terminal_mixin.py`, `cli_tui/__init__.py`, `cli_tui/inline_commands.py`, `cli_tui_runtime_mixin.py`, `cli_tui_wrap.py`, `cli_typeahead.py`, `clipboard.py`, `clipboard_cmd.py`, `colors.py`, `input_sanitize.py`, `prompt_history.py`, `prompt_stash.py`, `prompt_suggestion.py`, `secret_prompt.py` | 3634 | REPL input, layout, key bindings, clipboard, curses menus | port (merge into a `cli/repl` + `cli/menu`) |
| `cli_render.py` | 1064 | Classic-CLI rendering helpers: reasoning-tag stripping, ANSI/skin colours, light (transcript rendering, streaming, terminal notifications) | port |
| `cli_stream_mixin.py` | 1013 | Streaming output, reasoning preview, tool progress callbacks, and busy-command s (transcript rendering, streaming, terminal notifications) | port |
| `cli_chat_error_copy.py`, `cli_inline_images.py`, `cli_modern_layout.py`, `cli_stream_output.py`, `focus_view.py`, `program_resume.py`, `sizefmt.py`, `terminal_notify.py`, `timefmt.py` | 1482 | transcript rendering, streaming, terminal notifications | port |
| `cli_status_bar_mixin.py` | 1326 | Status bar, spinner, turn-summary, pet pane, and prompt-stash rendering for the  (status bar, live-work dock, notices) | port |
| `cli_process_dock.py`, `cli_process_notifications.py`, `cli_session_dock.py`, `cli_subagent_monitor.py`, `status_bar_git.py`, `tool_availability_notices.py` | 1013 | status bar, live-work dock, notices | port |
| `cli_modal_mixin.py` | 1540 | Modal overlays for the interactive CLI: clarify, approval, sudo/secret capture,  (approval/clarify/secret modals and `hermes approvals`) | port (`approval_transport` is a plugin contract: see extensions.md) |
| `approval_mode.py`, `approval_transport.py`, `approvals_suggest.py`, `approvals_test.py`, `cli_approval_kinds.py`, `cli_approval_panel.py`, `write_approval_commands.py` | 1736 | approval/clarify/secret modals and `hermes approvals` | port (`approval_transport` is a plugin contract: see extensions.md) |
| `cli_agent_setup_mixin.py` | 970 | Agent construction + session-resume display for ``HermesCLI``: credential resolu (chat turn lifecycle, one-shot modes, `!` shell, voice in the REPL) | port (turns run in the gateway; drop in-process agent paths that the gateway replaced) |
| `cli_chat_turn_mixin.py` | 1084 | chat() and its per-turn phases: image routing, staging, agent thread, interrupt  (chat turn lifecycle, one-shot modes, `!` shell, voice in the REPL) | port (turns run in the gateway; drop in-process agent paths that the gateway replaced) |
| `cli_voice_mixin.py` | 886 | Voice mode (recording, STT, TTS, full-duplex barge-in) and wake-word listener ha (chat turn lifecycle, one-shot modes, `!` shell, voice in the REPL) | port (turns run in the gateway; drop in-process agent paths that the gateway replaced) |
| `bang_shell.py`, `chat_launch.py`, `cli_abandoned_turn.py`, `cli_auto_maintenance.py`, `cli_config_load.py`, `cli_init_mixin.py`, `cli_shutdown.py`, `cli_single_query.py`, `cli_voice_realtime_mixin.py`, `oneshot.py`, `quiet_single_query.py`, `single_query_steer.py`, `stream_json.py`, `turn_exit.py` | 3588 | chat turn lifecycle, one-shot modes, `!` shell, voice in the REPL | port (turns run in the gateway; drop in-process agent paths that the gateway replaced) |
| `gateway_agent.py` | 1936 | The AIAgent surface main's HermesCLI uses, backed by the shared gateway session  (the classic CLI as a JSON-RPC client of the gateway) | port (merge into one gateway client; main contract with the server area) |
| `gateway_chat_view.py` | 820 | Classic terminal presentation of authority events and fenced controls (the classic CLI as a JSON-RPC client of the gateway) | port (merge into one gateway client; main contract with the server area) |
| `gateway_session_store.py` | 796 | ``HermesCLI._session_db`` backed by the shared gateway session (CALLMAP §3.5) (the classic CLI as a JSON-RPC client of the gateway) | port (merge into one gateway client; main contract with the server area) |
| `cli_browser_gateway.py`, `cli_snapshot.py`, `gateway_automation.py`, `gateway_chat.py`, `gateway_chat_commands.py`, `gateway_chat_listing.py`, `gateway_chat_startup.py`, `gateway_cli_commands.py`, `gateway_connection.py`, `gateway_mutations.py`, `gateway_plugin_commands.py`, `gateway_queue.py`, `gateway_replay_gap.py`, `gateway_rollback.py`, `gateway_setting_commands.py`, `gateway_side.py`, `gateway_tools.py`, `gateway_tools_notify.py` | 3888 | the classic CLI as a JSON-RPC client of the gateway | port (merge into one gateway client; main contract with the server area) |
| `cli_billing_mixin.py` | 1162 | Billing and subscription handlers for the interactive CLI (mixed into ``HermesCL (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_commands_mixin.py` | 1933 | Slash-command handlers for the interactive CLI (``HermesCLI`` inherits ``CLIComm (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_info_mixin.py` | 1215 | Informational views and reload flows for the interactive CLI: banner, help, tool (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_loops_mixin.py` | 1006 | Simple slash-command wrappers plus goal/heartbeat/loop manager hooks for the int (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_model_switch_mixin.py` | 1225 | Model picker, /model switch application, runtime snapshot/restore, and codex run (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_session_mixin.py` | 1289 | Session lifecycle for the interactive CLI: new/resume/save, undo/retry rewinds,  (interactive slash handlers) | port (split by feature, not by mixin) |
| `cli_backtrack.py`, `cli_backtrack_browse.py`, `cli_commands_handoff.py`, `cli_commands_session_tools.py`, `cli_commands_worktree.py`, `cli_cron_lines.py`, `cli_info_lines.py`, `cli_session_switch.py`, `cli_undo_hint.py` | 1551 | interactive slash handlers | port (split by feature, not by mixin) |
| `config.py` | 3478 | Configuration management for Hermes Agent: config.yaml / .env loading, saving, v (config.yaml layering, validation, `config` command, defaults) | port (`config_backend*` is a deployment seam; `config_schema` merges into typed config) |
| `config_backend.py` | 802 | Where the user config layer lives: the ``ConfigBackend`` seam (config-config des (config.yaml layering, validation, `config` command, defaults) | port (`config_backend*` is a deployment seam; `config_schema` merges into typed config) |
| `config_defaults.py` | 3005 | Default configuration data for Hermes Agent: DEFAULT_CONFIG and OPTIONAL_ENV_VAR (config.yaml layering, validation, `config` command, defaults) | port (`config_backend*` is a deployment seam; `config_schema` merges into typed config) |
| `config_backend_selection.py`, `config_backups.py`, `config_check_diagnostics.py`, `config_credential_values.py`, `config_defaults_auxiliary.py`, `config_defaults_env.py`, `config_defaults_voice.py`, `config_effective.py`, `config_env_refs.py`, `config_env_routing.py`, `config_home.py`, `config_issues.py`, `config_key_notices.py`, `config_language.py`, `config_layers.py`, `config_model_section.py`, `config_provider_env.py`, `config_providers.py`, `config_read_errors.py`, `config_route_guard.py`, `config_runtime_keys.py`, `config_schema.py`, `config_secret_display.py`, `config_secret_refs.py`, `config_section_guard.py`, `config_set_scalars.py`, `config_show.py`, `config_store.py`, `config_strict_read.py`, `config_turn_limit.py`, `config_value_checks.py`, `config_version_stamp.py`, `config_worker_save.py`, `managed_scope.py`, `terminal_env.py` | 6360 | config.yaml layering, validation, `config` command, defaults | port (`config_backend*` is a deployment seam; `config_schema` merges into typed config) |
| `env_loader.py` | 1710 | Helpers for loading Hermes .env files consistently across entrypoints (.env and process environment) | port |
| `dotenv_parser.py`, `profile_env.py`, `secret_snapshot.py`, `setup_hidden_env.py` | 625 | .env and process environment | port |
| `_secrets_common.py`, `onepassword_secrets_cli.py`, `secrets_cli.py` | 1206 | Bitwarden / 1Password commands | port (secret sources also listed in llm.md) |
| `profile_distribution.py` | 856 | Profile distributions — shareable, packaged Hermes profiles via git (profiles: create, clone, export, distribution, delete, `hermes profile`) | port (`profile_transfer*` also serves cloud transfer) |
| `profiles.py` | 2314 | Profile management for multiple isolated Hermes instances (profiles: create, clone, export, distribution, delete, `hermes profile`) | port (`profile_transfer*` also serves cloud transfer) |
| `profile_channels.py`, `profile_cmd.py`, `profile_describer.py`, `profile_memory_config.py`, `profile_model_seed.py`, `profile_provision.py`, `profile_provision_gateway.py`, `profile_transfer.py`, `profile_transfer_receive.py`, `profiles_cache.py`, `profiles_config.py`, `profiles_export_scrub.py`, `profiles_initialization.py`, `profiles_remove.py`, `profiles_run_elsewhere.py`, `profiles_service_cleanup.py` | 5057 | profiles: create, clone, export, distribution, delete, `hermes profile` | port (`profile_transfer*` also serves cloud transfer) |
| `setup.py` | 789 | Interactive setup wizard for Hermes Agent (config lives in ~/.hermes/) (setup wizard and platform setup) | port (`onboarding_*` are desktop RPC helpers: server area) |
| `gateway_setup_wizard.py`, `main_platform_setup.py`, `onboarding_due.py`, `onboarding_run.py`, `setup_agent_import.py`, `setup_migration.py`, `setup_platforms.py`, `setup_quick.py`, `setup_summary.py`, `setup_terminal.py`, `setup_tts.py`, `slack_cli.py`, `telegram_managed_bot.py` | 3609 | setup wizard and platform setup | port (`onboarding_*` are desktop RPC helpers: server area) |
| `inventory.py` | 1457 | Provider/model inventory — shared substrate for the dashboard ``/api/model/optio (model/provider picker, `hermes model|moa|fallback`) | port (UI here; catalogs and resolution in llm.md) |
| `main_provider_setup.py` | 1002 | Provider setup wizard helpers: provider picker, custom-provider save/remove, aux (model/provider picker, `hermes model|moa|fallback`) | port (UI here; catalogs and resolution in llm.md) |
| `model_setup_flows.py` | 1074 | Per-provider model-selection wizard flows for ``hermes setup`` / ``hermes model` (model/provider picker, `hermes model|moa|fallback`) | port (UI here; catalogs and resolution in llm.md) |
| `auth_model_picker.py`, `context_switch_guard.py`, `fallback_check.py`, `fallback_cmd.py`, `fallback_config.py`, `moa_cmd.py`, `moa_config.py`, `model_assignment.py`, `model_cost_guard.py`, `model_data_policy_guard.py`, `model_picker_usage.py`, `model_search.py`, `model_selection_guards.py`, `model_setup.py`, `model_setup_flows_azure.py`, `model_setup_flows_bedrock.py`, `model_setup_flows_common.py`, `model_setup_flows_custom.py`, `model_setup_flows_local.py` | 4946 | model/provider picker, `hermes model|moa|fallback` | port (UI here; catalogs and resolution in llm.md) |
| `anon_auth.py` | 1291 | Nous free-tier identity: the ``anonymous`` auth method of the ``nous`` provider (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth.py` | 2367 | Multi-provider authentication system for Hermes Agent (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_codex.py` | 1521 | OpenAI Codex OAuth: token store, refresh, quota probe, device-code login (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_commands.py` | 1119 | Credential-pool auth subcommands (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_nous.py` | 1998 | Nous Portal OAuth: device-code login, refresh, shared-store mirroring, JWT selec (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_oauth_grants.py` | 908 | Single-use OAuth grant hygiene: strip cloned grants from profiles, heal forked g (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_oauth_pkce_plugin.py` | 780 | Declarative OAuth 2.0 Authorization-Code + PKCE login for out-of-tree model-prov (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `auth_xai.py` | 832 | xAI Grok OAuth: token store, discovery, refresh, device-code login (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `nous_account.py` | 847 | Normalized Nous Portal account entitlement helpers (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `nous_subscription.py` | 741 | Helpers for Nous subscription managed-tool capabilities (auth, sign-in, Nous account) | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `anon_challenge.py`, `anon_sign_in.py`, `anon_sign_in_cli.py`, `auth_codex_browser.py`, `auth_constants.py`, `auth_declared_providers.py`, `auth_device_flow.py`, `auth_error_copy.py`, `auth_external_process.py`, `auth_loopback_tls.py`, `auth_minimax.py`, `auth_openrouter.py`, `auth_plugin_providers.py`, `auth_qwen.py`, `auth_store_paths.py`, `auth_store_read.py`, `auth_zai_kimi.py`, `azure_detect.py`, `browser_credential.py`, `credential_lifecycle.py`, `credential_presence.py`, `free_tier_bootstrap.py`, `free_tier_offer.py`, `guest_handoff.py`, `login_inheritance.py`, `nous_auth/__init__.py`, `nous_auth/stored_url.py`, `nous_auth_keepalive.py`, `nous_billing.py`, `nous_logout.py`, `oauth_callback_page.py`, `pool_claim.py`, `provider_auth_health.py`, `provider_auth_monitor.py`, `provider_auth_notice.py`, `welcome_trial.py` | 7781 | auth, sign-in, Nous account | port (protocols owned by llm.md; this area ports only the commands and terminal output; `pool_claim` hosted-only) |
| `model_switch.py` | 2000 | Shared model-switching logic for the CLI and gateway /model commands (model catalogs and provider resolution) | port (owned by llm.md) |
| `model_switch_providers.py` | 1760 | Picker provider listing: credential discovery, curated/live model lists, row bui (model catalogs and provider resolution) | port (owned by llm.md) |
| `models.py` | 2615 | Provider/model catalogs: discovery, caching, and identity helpers (model catalogs and provider resolution) | port (owned by llm.md) |
| `models_catalog_static.py` | 724 | Static provider/model catalog tables (data only — no network) (model catalogs and provider resolution) | port (owned by llm.md) |
| `models_local.py` | 705 | Local / self-hosted model servers (model catalogs and provider resolution) | port (owned by llm.md) |
| `models_pricing.py` | 817 | Live model pricing (model catalogs and provider resolution) | port (owned by llm.md) |
| `models_validate.py` | 913 | Validate a requested ``/model`` value against the active provider's catalog (model catalogs and provider resolution) | port (owned by llm.md) |
| `providers.py` | 720 | Single source of truth for provider identity in Hermes Agent (model catalogs and provider resolution) | port (owned by llm.md) |
| `runtime_provider.py` | 1672 | Shared runtime provider resolution for CLI, gateway, cron, and helpers: the reso (model catalogs and provider resolution) | port (owned by llm.md) |
| `runtime_provider_custom.py` | 1240 | Custom-provider resolution: ``providers:`` / ``custom_providers:`` lookup, ident (model catalogs and provider resolution) | port (owned by llm.md) |
| `chat_catalog.py`, `codex_models.py`, `codex_runtime_switch.py`, `key_only_route.py`, `model_catalog.py`, `model_normalize.py`, `model_retirement.py`, `models_cache_lock.py`, `models_detect.py`, `models_fast_regions.py`, `models_process_fingerprint.py`, `models_profile_cache.py`, `models_reasoning_caps.py`, `provider_catalog.py`, `reasoning_persistent.py`, `route_identity.py`, `runtime_provider_backends.py`, `runtime_provider_missing_key.py`, `runtime_readiness.py`, `sandbox_image_switch.py`, `url_utils.py`, `urllib_security.py` | 4098 | model catalogs and provider resolution | port (owned by llm.md) |
| `codex_runtime_plugin_migration.py` | 577 | writes ~/.codex/config.toml managed block | port (codex runtime owner) |
| `portal_cli.py` | 201 | billing and portal | port |
| `skin_cmd.py`, `skin_engine.py` | 655 | skins | port |
| `banner.py` | 776 | Welcome banner, ASCII art, skills summary, and update check for the CLI (banner, tips, SOUL, personalities, shared slash logic) | port |
| `blueprint_cmd.py`, `default_soul.py`, `init_command.py`, `partial_compress.py`, `personality.py`, `session_listing.py`, `status_report.py`, `suggestions_cmd.py`, `tips.py`, `version_info.py`, `working_diff.py` | 2010 | banner, tips, SOUL, personalities, shared slash logic | port |
| `debug.py` | 760 | ``hermes debug`` debug tools for Hermes Agent (diagnostics: doctor, status, debug share, dump, logs, audit) | port |
| `doctor_config.py` | 874 | Configuration-file checks for hermes doctor: .env, config.yaml validation, drift (diagnostics: doctor, status, debug share, dump, logs, audit) | port |
| `doctor_platform.py` | 1101 | Host-platform checks for hermes doctor: interpreter, SQLite, certificates, macOS (diagnostics: doctor, status, debug share, dump, logs, audit) | port |
| `doctor_state.py` | 752 | HERMES_HOME state checks for hermes doctor: directories, memory files, state.db  (diagnostics: doctor, status, debug share, dump, logs, audit) | port |
| `debug_redaction.py`, `debug_summary.py`, `disk_full.py`, `doctor.py`, `doctor_connectivity.py`, `doctor_live.py`, `doctor_report.py`, `doctor_tools.py`, `doctor_web_surface.py`, `dump.py`, `logs.py`, `prompt_size.py`, `prune_advisor.py`, `security_advisories.py`, `security_audit.py`, `security_audit_startup.py`, `status.py`, `status_auth.py`, `stderr_timestamp.py`, `verify_cmd.py` | 5349 | diagnostics: doctor, status, debug share, dump, logs, audit | port |
| `backup.py` | 1998 | Backup and import commands for hermes CLI (backup/import, home layout, uninstall) | port (`backup_cron_prompts` is an update safety net: drop with update) |
| `backup_keep_host/policy.py` | 899 | ``hermes import --keep-host``: restore a backup over an agent whose host set par (backup/import, home layout, uninstall) | port (`backup_cron_prompts` is an update safety net: drop with update) |
| `backup_restore.py` | 1117 | SQLite-safe restore and archive-member publish plumbing for backups (backup/import, home layout, uninstall) | port (`backup_cron_prompts` is an update safety net: drop with update) |
| `uninstall.py` | 1428 | Hermes Agent Uninstaller (backup/import, home layout, uninstall) | port (`backup_cron_prompts` is an update safety net: drop with update) |
| `archive_safe.py`, `backup_atomic.py`, `backup_cron_prompts.py`, `backup_integrity.py`, `backup_keep_host/__init__.py`, `backup_keep_host/messaging.py`, `backup_keep_host/undo.py`, `backup_members/__init__.py`, `backup_members/file_mode.py`, `backup_members/folder.py`, `backup_members/sandbox.py`, `backup_members/zip_write.py`, `backup_sqlite.py`, `backup_staging.py`, `data_cleanup.py`, `data_cleanup_holders.py`, `fs_utils.py`, `home_data_layout.py`, `home_layout.py`, `import_record.py` | 3361 | backup/import, home layout, uninstall | port (`backup_cron_prompts` is an update safety net: drop with update) |
| `active_sessions.py` | 916 | Cross-process active chat session leases (`hermes sessions`, export, import of foreign sessions, leases) | port (store access goes through the state area) |
| `session_export_html.py` | 807 | Standalone single-file HTML export (single or multi-session with sidebar); no re (`hermes sessions`, export, import of foreign sessions, leases) | port (store access goes through the state area) |
| `sessions_cmd.py` | 1563 | ``hermes sessions`` command (`hermes sessions`, export, import of foreign sessions, leases) | port (store access goes through the state area) |
| `foreign_sessions.py`, `foreign_sessions_browser.py`, `session_export.py`, `session_export_md.py`, `session_filters.py`, `session_recovery.py`, `session_worktree.py`, `sessions_adopt.py`, `sessions_cmd_browse.py`, `sessions_cmd_journal_mode.py`, `sessions_cmd_repair_profiles.py`, `sessions_discard.py`, `sessions_owner.py`, `sessions_repair_profiles.py`, `sqlite_runtime.py`, `sqlite_safe_read.py`, `sqlite_util.py`, `terminal_breadcrumbs.py`, `tui_worktree_resume.py` | 3482 | `hermes sessions`, export, import of foreign sessions, leases | port (store access goes through the state area) |
| `worktree_ops.py` | 1431 | Git worktree isolation for ``hermes -w`` sessions: create, classify, prune (`-w` worktrees and `hermes worktree`) | port |
| `git_commit_graph.py`, `git_credentials.py`, `worktree_archive.py`, `worktree_cmd.py`, `worktree_exit.py`, `worktree_gc.py`, `worktree_registry.py`, `worktree_retention.py`, `worktree_space.py`, `worktree_sweep.py` | 2878 | `-w` worktrees and `hermes worktree` | port |
| `checkpoints.py` | 220 | `hermes checkpoints` | port |
| `tools_config.py` | 872 | Unified tool configuration for Hermes Agent (`hermes tools` configuration) | port |
| `tools_config_providers.py` | 1222 | Provider rows, active-provider detection, model pickers and provider-selection p (`hermes tools` configuration) | port |
| `tools_config_cua.py`, `tools_config_mcp.py`, `tools_config_post_setup.py`, `toolset_scope.py`, `toolset_validation.py` | 1223 | `hermes tools` configuration | port |
| `mcp_config.py` | 1908 | MCP Server Management CLI — ``hermes mcp`` subcommand (`hermes mcp`, `/mcp`, `hermes connectors`) | port (MCP client itself belongs to tools) |
| `connectors_cmd.py`, `mcp_picker.py`, `mcp_security.py`, `mcp_startup.py` | 1742 | `hermes mcp`, `/mcp`, `hermes connectors` | port (MCP client itself belongs to tools) |
| `skills_hub.py` | 1999 | Skills Hub CLI — Unified interface for the Hermes Skills Hub (`hermes skills`) | port (hub engine in extensions.md) |
| `skills_config.py` | 166 | `hermes skills` | port (hub engine in extensions.md) |
| `console_engine.py` | 890 | Safe Hermes Console command engine (smaller subcommands) | port |
| `cron.py` | 1125 | Cron subcommand for hermes CLI (smaller subcommands) | port |
| `curator.py` | 782 | CLI subcommand: `hermes curator <subcommand>` (smaller subcommands) | port |
| `projects_db.py` | 1221 | Per-profile first-class Projects store (smaller subcommands) | port |
| `bundles.py`, `hooks.py`, `journey.py`, `machine_facts.py`, `machine_notes.py`, `machines_cmd.py`, `memory_setup.py`, `pairing.py`, `pets.py`, `platforms.py`, `projects_cmd.py`, `send_cmd.py`, `vault.py`, `webhook.py` | 4145 | smaller subcommands | port |
| `goals/manager.py` | 1993 | Persistent session goals — the Ralph loop for Hermes (`/goal`, `/loop` managers) | port (judged turns run gateway-side; see agent-core) |
| `loops.py` | 827 | Recurring in-session wakeups — the /loop command (Claude Code parity) (`/goal`, `/loop` managers) | port (judged turns run gateway-side; see agent-core) |
| `goal_command.py`, `goals/__init__.py`, `goals/judge_route.py`, `goals/kanban_loop.py`, `goals/progress.py`, `goals/rotation.py`, `heartbeat.py` | 1096 | `/goal`, `/loop` managers | port (judged turns run gateway-side; see agent-core) |
| `cloud_agents/__init__.py`, `cloud_agents/accounts.py`, `cloud_agents/agents.py`, `cloud_agents/cli.py`, `cloud_agents/cli_profiles.py`, `cloud_agents/machines.py`, `cloud_agents/passes.py`, `cloud_agents/portal.py`, `cloud_agents/self_id.py`, `cloud_agents/state.py`, `cloud_agents/sync.py`, `cloud_agents/transfer.py`, `cloud_agents/transfer_profiles.py` | 2800 | `hermes cloud` and Cloud machines | port (CLI + client; `/api/cloud/*` routes are server area) |
| `proxy/__init__.py`, `proxy/adapters/__init__.py`, `proxy/adapters/base.py`, `proxy/adapters/nous_portal.py`, `proxy/adapters/xai.py`, `proxy/cli.py`, `proxy/server.py`, `proxy/sse_done.py`, `proxy_cli.py` | 1662 | `hermes egress` (iron-proxy) and `hermes proxy` | port |
| `browser_connect.py` | 1635 | Shared helpers for attaching Hermes to a local Chromium-family CDP port (`hermes browser`, `/browser` CDP attach) | port (browser tool itself belongs to tools) |
| `browser_preview_signins.py`, `browser_runtime.py` | 178 | `hermes browser`, `/browser` CDP attach | port (browser tool itself belongs to tools) |
| `relay_plugin_cutover.py`, `relay_plugin_migrate.py` | 294 | migration off a removed relay plugin | drop: migration from a release the port never had |
| `server_commands.py` | 67 | detects shell commands that start a Hermes server | port (guard used by the terminal tool: tools-core) |
| `vercel_auth.py` | 131 | Vercel Sandbox auth state for `status`/`doctor`/setup | port |
| `diagnostics_upload.py`, `github_pr_preview.py`, `inline_http_middleware.py`, `library_items_cache.py`, `linear_issue_preview.py`, `memory_oauth.py`, `pty_bridge.py`, `pty_session.py`, `ssh_workspace_fs.py`, `staged_uploads.py`, `ui_preferences.py`, `voice.py`, `web_asset_mime_types.py`, `web_build_limits.py`, `web_deps.py`, `web_fs_rename.py`, `web_git.py`, `web_host_terminal.py`, `web_host_terminal_sessions.py`, `web_host_terminal_ssh.py`, `web_models.py`, `web_read_coalescing.py`, `web_routers/__init__.py`, `web_routers/_common.py`, `web_routers/actions.py`, `web_routers/analytics.py`, `web_routers/audio.py`, `web_routers/backend_migration.py`, `web_routers/chat_image_decode.py`, `web_routers/chat_workspaces.py`, `web_routers/chat_ws.py`, `web_routers/chat_ws_errors.py`, `web_routers/cloud.py`, `web_routers/config_env.py`, `web_routers/cron.py`, `web_routers/dashboard_ui.py`, `web_routers/delegation.py`, `web_routers/desktop_plugins.py`, `web_routers/display.py`, `web_routers/files.py`, `web_routers/gateway_connections.py`, `web_routers/gateway_connections_reach.py`, `web_routers/git.py`, `web_routers/import_ops.py`, `web_routers/library_items.py`, `web_routers/linear.py`, `web_routers/local_models.py`, `web_routers/mcp.py`, `web_routers/memory_pending.py`, `web_routers/memory_providers.py`, `web_routers/messaging.py`, `web_routers/messaging_relay.py`, `web_routers/models.py`, `web_routers/oauth.py`, `web_routers/oauth_cli_login.py`, `web_routers/oauth_pkce.py`, `web_routers/ops.py`, `web_routers/peer.py`, `web_routers/peer_files.py`, `web_routers/profiles.py`, `web_routers/report_export.py`, `web_routers/room_link.py`, `web_routers/save_gate.py`, `web_routers/sessions.py`, `web_routers/shared_metrics.py`, `web_routers/skills.py`, `web_routers/status.py`, `web_routers/status_public.py`, `web_routers/tools.py`, `web_routers/transfer.py`, `web_routers/ui_preferences.py`, `web_routers/update_wait.py`, `web_routers/uploads.py`, `web_routers/webapp.py`, `web_routers/webapp_access.py`, `web_routers/webapp_relay_proxy.py`, `web_server.py`, `web_server_app.py`, `web_server_boundary.py`, `web_server_chat.py`, `web_server_config.py`, `web_server_cron.py`, `web_server_dashboard.py`, `web_server_display_relay.py`, `web_server_file_response.py`, `web_server_file_tickets.py`, `web_server_files.py`, `web_server_gateway.py`, `web_server_generation_exit.py`, `web_server_idle_exit.py`, `web_server_idle_loop.py`, `web_server_idle_proof.py`, `web_server_keepalive.py`, `web_server_lifecycle.py`, `web_server_mcp.py`, `web_server_memory.py`, `web_server_messaging.py`, `web_server_oauth.py`, `web_server_owner_exit.py`, `web_server_plugin_profiles.py`, `web_server_plugin_remount.py`, `web_server_port_holder.py`, `web_server_profiles.py`, `web_server_remote_media.py`, `web_server_session_relay.py`, `web_server_session_relay_prompts.py`, `web_server_session_token.py`, `web_server_sessions.py`, `web_server_skew_exit.py`, `web_server_static_assets.py`, `web_server_surface.py`, `web_session_sockets.py`, `web_upload_limit.py`, `web_whatsapp_session.py`, `win_pty_bridge.py` | 51048 | web server, its routes and helpers | out of area: web server |
| `backend_retirement.py`, `bundled_app.py`, `dashboard_auth/__init__.py`, `dashboard_auth/audit.py`, `dashboard_auth/base.py`, `dashboard_auth/body_limit.py`, `dashboard_auth/completed_callbacks.py`, `dashboard_auth/cookies.py`, `dashboard_auth/listener_client.py`, `dashboard_auth/login_page.py`, `dashboard_auth/middleware.py`, `dashboard_auth/native_flow.py`, `dashboard_auth/native_http.py`, `dashboard_auth/peer_pass.py`, `dashboard_auth/plugin_activation.py`, `dashboard_auth/prefix.py`, `dashboard_auth/public_paths.py`, `dashboard_auth/refresh_singleflight.py`, `dashboard_auth/registry.py`, `dashboard_auth/request_utils.py`, `dashboard_auth/routes.py`, `dashboard_auth/single_owner.py`, `dashboard_auth/token_auth.py`, `dashboard_auth/ws_tickets.py`, `dashboard_password.py`, `dashboard_procs.py`, `dashboard_register.py`, `desktop_build_lock.py`, `desktop_build_reuse.py`, `desktop_console.py`, `desktop_parked_update.py`, `desktop_plugin_halves.py`, `desktop_plugin_install.py`, `desktop_release_holders.py`, `desktop_update_verify.py`, `gui_uninstall.py`, `isolated_scope.py`, `linux_desktop_entry.py`, `macos_signing.py`, `macos_tcc_anchor.py`, `main_dashboard.py`, `main_desktop.py`, `main_desktop_apparmor.py`, `main_desktop_tcc.py`, `main_web_build.py`, `serve_cutover.py`, `webapp.py`, `webapp_access.py`, `webapp_launcher.py`, `webapp_page_policy.py`, `webapp_previews.py`, `webapp_relay_target.py`, `webapp_sign_in.py`, `windows_ssh_runtime.py` | 16975 | dashboard, webapp and desktop hosting | out of area: web/dashboard/desktop |
| `observability/__init__.py`, `observability/relay_shared_metrics.py`, `observability/shared_metrics/__init__.py`, `observability/shared_metrics/delivery.py`, `observability/shared_metrics/install_origin.py`, `observability/shared_metrics/route.py`, `observability/shared_metrics/store.py`, `observability/shared_metrics/tasks.py`, `observability/shared_metrics_busy.py`, `observability/shared_metrics_catalog.py`, `observability/shared_metrics_config_off_default.py`, `observability/shared_metrics_connectors.py`, `observability/shared_metrics_consent.py`, `observability/shared_metrics_contract.py`, `observability/shared_metrics_desktop.py`, `observability/shared_metrics_desktop_contract.py`, `observability/shared_metrics_desktop_frames.py`, `observability/shared_metrics_disabled.py`, `observability/shared_metrics_drift.py`, `observability/shared_metrics_efficiency.py`, `observability/shared_metrics_engagement.py`, `observability/shared_metrics_events.py`, `observability/shared_metrics_experiments.py`, `observability/shared_metrics_fields.py`, `observability/shared_metrics_gateway.py`, `observability/shared_metrics_group_chats.py`, `observability/shared_metrics_harness.py`, `observability/shared_metrics_install.py`, `observability/shared_metrics_install_run.py`, `observability/shared_metrics_loop.py`, `observability/shared_metrics_model.py`, `observability/shared_metrics_prepared_compaction.py`, `observability/shared_metrics_process.py`, `observability/shared_metrics_send_config.py`, `observability/shared_metrics_sender.py`, `observability/shared_metrics_setup.py`, `observability/shared_metrics_signals.py`, `observability/shared_metrics_snapshot.py`, `observability/shared_metrics_startup.py`, `observability/shared_metrics_subscriber.py`, `observability/shared_metrics_update.py` | 13473 | shared metrics and relay | out of area: observability |
| `local_runtime/__init__.py`, `local_runtime/binaries.py`, `local_runtime/bootstrap.py`, `local_runtime/capabilities.py`, `local_runtime/catalog.py`, `local_runtime/context_policy.py`, `local_runtime/detect.py`, `local_runtime/devices.py`, `local_runtime/endpoint.py`, `local_runtime/estimator.py`, `local_runtime/gguf.py`, `local_runtime/growth.py`, `local_runtime/hardware.py`, `local_runtime/hf_browse.py`, `local_runtime/load_progress.py`, `local_runtime/presets.py`, `local_runtime/processes.py`, `local_runtime/recovery.py`, `local_runtime/sideload.py`, `local_runtime/supervisor.py` | 5508 | managed llama.cpp runtime | out of area: local_runtime |
| `_early_recovery.py`, `_early_recovery_zip.py`, `_install_repair.py`, `_launchers.py`, `_old_updater.py`, `_scan_venv_blockers.py`, `_subprocess_compat.py`, `_update_takeover.py`, `boot_bootstrap.py`, `build_info.py`, `container_boot.py`, `git_pack_tidy.py`, `github_api.py`, `gitlock.py`, `image_provenance.py`, `main_container.py`, `main_dep_hints.py`, `main_install_repair.py`, `managed_uv.py`, `npm_engine.py`, `old_updater_deps.py`, `old_updater_main.py`, `post_update.py`, `psutil_android.py`, `release_channels.py`, `runtime_paths.py`, `runtime_state.py`, `source_build.py`, `source_check.py`, `source_completion.py`, `source_releases.py`, `source_stamp.py`, `stale_modules.py`, `update_abort_recovery.py`, `update_backend_notice.py`, `update_cancel_gate.py`, `update_channel.py`, `update_cmd.py`, `update_cmd_check.py`, `update_cmd_commit.py`, `update_cmd_common.py`, `update_cmd_config.py`, `update_cmd_drain_report.py`, `update_cmd_fleet.py`, `update_cmd_fleet_checkout.py`, `update_cmd_fleet_gatewayless.py`, `update_cmd_fleet_unit_budget.py`, `update_cmd_fleet_verify.py`, `update_cmd_force_stop.py`, `update_cmd_git.py`, `update_cmd_maint.py`, `update_cmd_pause_gate.py`, `update_cmd_posix_pause.py`, `update_cmd_stale_survivors.py`, `update_cmd_stash.py`, `update_cmd_validation.py`, `update_cmd_windows.py`, `update_cmd_zip.py`, `update_completion.py`, `update_contract.py`, `update_custody.py`, `update_downgrade_guard.py`, `update_finish.py`, `update_fleet_scope.py`, `update_handoff.py`, `update_host_obligation.py`, `update_inventory.py`, `update_launch_files.py`, `update_listener_switch.py`, `update_lock.py`, `update_owning_install.py`, `update_pause_record.py`, `update_proxy_env.py`, `update_receipt.py`, `update_restart_recovery.py`, `update_serve_obligations.py`, `update_serve_resume.py`, `update_stage.py`, `update_state_compat.py`, `update_windows_acl.py`, `venv_sync.py`, `windows_appinstaller_update.py`, `windows_package_update_gateways.py`, `windows_store_update.py` | 41234 | self-update, install repair, packaging | out of area: update / packaging (pm) |
| `gateway.py`, `gateway_bundled_env.py`, `gateway_client.py`, `gateway_command_errors.py`, `gateway_connections.py`, `gateway_connections_normalize.py`, `gateway_connections_oauth.py`, `gateway_connections_probe.py`, `gateway_connections_reach.py`, `gateway_connections_ssh.py`, `gateway_connections_ssh_nomux.py`, `gateway_connections_ssh_programs.py`, `gateway_connections_ssh_remote.py`, `gateway_connections_ssh_transport.py`, `gateway_connections_watch.py`, `gateway_enroll.py`, `gateway_host_record.py`, `gateway_launchd.py`, `gateway_launchd_runtime.py`, `gateway_launcher_viability.py`, `gateway_ld_library_path.py`, `gateway_lifecycle_guards.py`, `gateway_lock_repair.py`, `gateway_migrate.py`, `gateway_migrate_backends.py`, `gateway_migrate_backends_apply.py`, `gateway_migrate_backends_browser.py`, `gateway_migrate_backends_detach.py`, `gateway_migrate_backends_host.py`, `gateway_migrate_backends_lock.py`, `gateway_migrate_backends_plan.py`, `gateway_migrate_backends_timeouts.py`, `gateway_migrate_backends_windows.py`, `gateway_migrate_guards.py`, `gateway_multiplex_mode.py`, `gateway_multiplex_s6.py`, `gateway_multiplex_served.py`, `gateway_owner_restart.py`, `gateway_platform_live.py`, `gateway_profile_lifecycle.py`, `gateway_restart_env.py`, `gateway_restart_watcher.py`, `gateway_runtime.py`, `gateway_runtime_attach.py`, `gateway_runtime_cli.py`, `gateway_runtime_discovery.py`, `gateway_runtime_multiplex.py`, `gateway_runtime_progress.py`, `gateway_runtime_replace.py`, `gateway_runtime_service.py`, `gateway_runtime_service_identity.py`, `gateway_runtime_start.py`, `gateway_runtime_tickets.py`, `gateway_service_owner.py`, `gateway_service_writes.py`, `gateway_setup_service.py`, `gateway_start_refusal.py`, `gateway_status_notes.py`, `gateway_supervised_restart.py`, `gateway_systemd_unit_text.py`, `gateway_windows.py`, `gateway_windows_legacy.py`, `gateway_windows_startup.py`, `gateway_windows_store.py`, `gateway_windows_unelevated.py`, `process_identity.py`, `service_manager.py`, `shared_session_attach.py` | 32328 | gateway service management, runtime discovery and saved connections (CLI consumes gateway_runtime/gateway_client, see Interfaces) | out of area: gateway service management / server |
| `backend_migration_marker.py`, `bundle_migration/__init__.py`, `bundle_migration/__main__.py`, `bundle_migration/_paths.py`, `bundle_migration/cleanup.py`, `bundle_migration/cli.py`, `bundle_migration/git_safety.py`, `bundle_migration/inspect.py`, `bundle_migration/launchers.py`, `bundle_migration/live_cli.py`, `bundle_migration/models.py`, `bundle_migration/pending_state.py`, `bundle_migration/profile_wrappers.py`, `bundle_migration/service_handoff.py`, `bundle_migration/services.py`, `bundle_migration/shim_repair.py`, `bundle_migration/state_compat.py`, `config_migrations.py`, `config_migrations_browser.py`, `left_core_migration/__init__.py`, `left_core_migration/feature_use.py`, `left_core_migration/hints.py`, `left_core_migration/homes.py`, `left_core_migration/locks.py`, `left_core_migration/migrate.py`, `left_core_migration/notices.py`, `left_core_migration/platform_use.py`, `left_core_migration/provider_use.py`, `left_core_migration/rows.py`, `memory_provider_migration.py`, `migrate.py`, `profile_identity.py`, `session_reset_retirement.py`, `xai_retirement.py` | 11807 | migrations | out of area: migrations |
| `agent_plugins.py`, `catalog_platform_listing.py`, `catalog_platforms.py`, `default_plugins.py`, `default_plugins_ensure.py`, `lifecycle.py`, `middleware.py`, `plugin_capabilities.py`, `plugin_cards.py`, `plugin_catalog.py`, `plugin_catalog_presence.py`, `plugin_catalog_store.py`, `plugin_choices.py`, `plugin_command_dispatch.py`, `plugin_compat.py`, `plugin_deps_rebuild.py`, `plugin_dev.py`, `plugin_events.py`, `plugin_host.py`, `plugin_host_child.py`, `plugin_host_http_auth.py`, `plugin_host_profiles.py`, `plugin_host_wire.py`, `plugin_identity.py`, `plugin_install_phase.py`, `plugin_isolation.py`, `plugin_isolation_audit.py`, `plugin_media.py`, `plugin_messages.py`, `plugin_oauth.py`, `plugin_packs.py`, `plugin_provider_requests.py`, `plugin_rpc.py`, `plugin_sdk/__init__.py`, `plugin_sdk/activation.py`, `plugin_sdk/adapters.py`, `plugin_sdk/admission.py`, `plugin_sdk/backends.py`, `plugin_sdk/cli.py`, `plugin_sdk/cli_aliases.py`, `plugin_sdk/cli_input.py`, `plugin_sdk/cron.py`, `plugin_sdk/dashboard.py`, `plugin_sdk/delivery.py`, `plugin_sdk/facts.py`, `plugin_sdk/http.py`, `plugin_sdk/llm.py`, `plugin_sdk/manifest.py`, `plugin_sdk/model.py`, `plugin_sdk/model_host.py`, `plugin_sdk/model_publish.py`, `plugin_sdk/platform.py`, `plugin_sdk/platform_entry.py`, `plugin_sdk/policy.py`, `plugin_sdk/runtime.py`, `plugin_sdk/services.py`, `plugin_sdk/sessions.py`, `plugin_sdk/surface.py`, `plugin_sdk/tasks.py`, `plugin_session.py`, `plugin_validate.py`, `plugin_validate_core_override.py`, `plugin_validate_desktop.py`, `plugin_validate_locales.py`, `plugin_validate_private_imports.py`, `plugins.py`, `plugins_activation.py`, `plugins_activation_live.py`, `plugins_admission.py`, `plugins_auto_update.py`, `plugins_aux_tasks.py`, `plugins_cadence.py`, `plugins_capability_ctx.py`, `plugins_cmd.py`, `plugins_cmd_capabilities.py`, `plugins_cmd_catalog.py`, `plugins_cmd_git.py`, `plugins_cmd_inspect.py`, `plugins_cmd_install.py`, `plugins_cmd_listing.py`, `plugins_cmd_remove.py`, `plugins_cmd_toggle.py`, `plugins_cmd_update.py`, `plugins_cmd_update_all.py`, `plugins_content.py`, `plugins_context.py`, `plugins_discovery.py`, `plugins_dispatch.py`, `plugins_idle_tasks.py`, `plugins_injection.py`, `plugins_install_scan.py`, `plugins_install_scan_context.py`, `plugins_ledger.py`, `plugins_load_guard.py`, `plugins_loader.py`, `plugins_manifest.py`, `plugins_overrides.py`, `plugins_provenance.py`, `plugins_registrars.py`, `plugins_revision.py`, `plugins_session_env.py`, `plugins_settings/__init__.py`, `plugins_settings/cli.py`, `plugins_settings/fields.py`, `plugins_state.py`, `plugins_transaction.py`, `plugins_updates.py`, `skill_catalog/__init__.py`, `skill_catalog/http.py`, `skill_catalog/identity.py`, `skill_catalog/installed.py`, `skill_catalog/provenance.py`, `skill_catalog/provider.py`, `skill_catalog/registry.py`, `skill_catalog/service.py`, `skill_catalog/validation.py` | 42146 | plugin system and catalog | out of area: mapped in extensions.md |
| `kanban.py`, `kanban_boards.py`, `kanban_constants.py`, `kanban_db.py`, `kanban_db_boards.py`, `kanban_db_connect.py`, `kanban_db_context.py`, `kanban_db_default_assignee.py`, `kanban_db_dispatch.py`, `kanban_db_graph.py`, `kanban_db_notify.py`, `kanban_db_project_link.py`, `kanban_db_respawn_guard.py`, `kanban_db_schedule.py`, `kanban_db_workspace.py`, `kanban_decompose.py`, `kanban_diagnostics.py`, `kanban_notify_thread.py`, `kanban_ops.py`, `kanban_output.py`, `kanban_owner_recovery.py`, `kanban_parser.py`, `kanban_pr_acceptance.py`, `kanban_pr_acceptance_store.py`, `kanban_resume_guard.py`, `kanban_specify.py`, `kanban_swarm.py`, `kanban_transfer.py`, `kanban_triage/__init__.py`, `kanban_triage/hold.py`, `kanban_triage/promote.py`, `kanban_triage/retry.py`, `kanban_worker_client.py`, `kanban_worker_env.py`, `kanban_worker_log.py`, `kanban_worker_preflight.py`, `kanban_workflow.py` | 18222 | Kanban board CLI, SQLite store, dispatcher | out of area: mapped in state.md (tables, dispatcher and the CLI verbs); this map only lists the command surface |
| `experiments.py` | 163 | feature-test flags, only used by metrics | out of area: observability |
| `main_tui_launch.py` | 613 | launches the Ink TUI bundle | out of area: tui (launcher argv/env is replaced by the native TUI) |
| `platform_actions.py` | 223 | plugin platform action facade | out of area: mapped in extensions.md |

Overlaps the orchestrator must settle: `server-ops.md` also lists the `gateway_chat*`, `gateway_agent.py` and other classic-CLI gateway client files and hands them to this area; `llm.md` also covers the provider half of the auth, model, fallback, secrets and billing files; `state.md` also covers checkpoints, goal-loop state and parts of the session registry; `extensions.md` also covers the skills hub engine, memory/plugin setup and curator; `config.py` is also cited by gateway and tools-core. This map owns their terminal-facing behaviour.

Totals for `hermes_cli/` (1117 Python files): 190887 lines in area (includes files whose protocol half is owned by llm.md), 234034 lines out of area or dropped.

## 3. Behaviour checklist

### 3.S Slash command registry (name, args, aliases, surface, busy policy)
Checks here cover registry metadata only. Slash command behavior is tracked separately in §3.D.

- [x] CLI-001 `/start` — "Acknowledge platform start pings without a reply" [Session, gateway only, busy=dispatch, busy_handler=start] (hermes_cli/commands.py:94) — gateway test `a mid-turn Telegram start ping stays silent and unconsumed steering becomes the next turn once`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-002 `/new` `[name]` — "Start a new session (fresh session ID + history)" [Session, all surfaces, busy=interrupt_then_dispatch, busy_handler=new, aliases /reset] (hermes_cli/commands.py:96)
- [x] CLI-003 `/topic` `[off|help|session-id]` — "Enable or inspect Telegram DM topic sessions" [Session, gateway only, busy=reject] (hermes_cli/commands.py:99) — tests `with topics on, each topic is a conversation of its own, and the chat outside them starts no turn and says so at most once in 30 seconds`, `a topic takes back an earlier conversation of the same person, and none that is somebody else's or in another topic`
- [x] CLI-004 `/clear` — "Clear screen and start a new session" [Session, CLI only, busy=reject] (hermes_cli/commands.py:101) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/new, /clear and /redraw begin on a clean page, and what the command line asked for is over`
- [x] CLI-005 `/redraw` — "Force a full UI repaint (recovers from terminal drift)" [Session, CLI only, busy=reject] (hermes_cli/commands.py:103) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/new, /clear and /redraw begin on a clean page, and what the command line asked for is over`
- [x] CLI-006 `/history` — "Show conversation history" [Session, CLI only, busy=reject] (hermes_cli/commands.py:105) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-007 `/save` `<json|md|html> [filename] [redact]` — "Export the current conversation (bare /save shows usage)" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:107) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/save, /title, /undo, /retry and the switches answer in the chat`
- [x] CLI-008 `/retry` — "Retry the last message (resend to agent)" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:109) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-009 `/prompt` `[initial text]` — "Compose your next prompt in $EDITOR (markdown), then send it" [Session, CLI only, busy=reject, aliases /compose] (hermes_cli/commands.py:110) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/prompt writes the next message in the user's editor`
- [x] CLI-010 `/undo` `[N]` — "Back up N user turns and re-prompt (default 1)" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:112) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-011 `/rewind` `[N | fork N]` — "Rewind to an earlier prompt to edit & resend it, or fork from there (Esc Esc)" [Session, CLI only, busy=reject] (hermes_cli/commands.py:114) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/rewind takes an earlier prompt back to the input line, and sending it cuts the conversation there` and `the transcript is walked with the arrows, f forks and Escape leaves`
- [x] CLI-012 `/title` `[name]` — "Set a title for the current session" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:116) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-013 `/handoff` `<platform>` — "Hand off this session to a messaging platform (Telegram, Discord, etc.)" [Session, CLI only, busy=reject] (hermes_cli/commands.py:117) — test `/handoff gives the conversation to a chat and leaves once it has arrived`
- [x] CLI-014 `/branch` `[--here] [name]` — "Branch the current session (new thread on Discord/Telegram/Slack/Matrix; --here stays here)" [Session, all surfaces, busy=reject, aliases /fork] (hermes_cli/commands.py:119) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/branch copies the conversation and goes on in the copy`
- [x] CLI-015 `/worktree` `[new [--anyway] [name]|list|prune [--dry-run]]` — "Show, list, create, or prune isolated git worktrees" [Session, CLI only, busy=reject, subcommands new list prune] (hermes_cli/commands.py:121) — tests `/worktree new moves the conversation into a tree of its own` (with --anyway) and, for prune, `audit protects an edit below an old root and a live working directory`
- [x] CLI-016 `/compress` `[here [N] | focus topic | --preview|--dry-run]` — "Compress conversation context (add 'here [N]' to keep recent N turns; --preview shows what would happen)" [Session, all surfaces, busy=reject, aliases /compact] (hermes_cli/commands.py:124) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-017 `/rollback` `[number] [--all]` — "List or restore filesystem checkpoints (restores keep your hand-edits; --all overrides)" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:126) — test `/rollback lists, compares and restores the checkpoints of the conversation`
- [x] CLI-018 `/backup` `[snapshot [list|create [label]|restore <id>|prune [N]] | export [profile] [-o out.tar.gz] | import <archive.tar.gz> [--name <name>]]` — "State snapshots and shareable profile archives (snapshot, export, import)" [Session, CLI only, busy=reject, subcommands snapshot export import] (hermes_cli/commands.py:128) — tests `a chat lists, makes and prunes snapshots, and import puts one back`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; a chat keeps the state open, so `restore` names the command that puts the snapshot back outside of it
- [x] CLI-019 `/stop` — "Interrupt the running turn and stop this session's background subagents and processes" [Session, all surfaces, busy=interrupt_then_dispatch, busy_handler=stop] (hermes_cli/commands.py:133) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/agents counts what runs and /stop ends it, during a turn the turn first`
- [x] CLI-020 `/discard` — "Drop a turn lost when Hermes restarted so this chat's queue runs again" [Session, all surfaces, busy=dispatch] (hermes_cli/commands.py:136) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/discard gives up a turn that was lost, and says how many are left`
- [x] CLI-021 `/pause` `[reason | off]` — "Pause new work globally (emergency stop); '/pause off' resumes" [Session, all surfaces, busy=dispatch] (hermes_cli/commands.py:138) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-022 `/approve` `[N|all] [session|always]` — "Approve a pending dangerous command" [Session, gateway only, busy=dispatch] (hermes_cli/commands.py:140) — gateway tests `approve and deny understand their arguments, and what they cannot read answers nothing`, `a mixed group cannot transfer approval or slash rights to a different participant`; the fields: `the table of chat commands is the one that was compared with the original` (picking several requests and `jobs`: GWY-214, open)
- [x] CLI-023 `/deny` `[all] [reason]` — "Deny a pending dangerous command (optionally with a reason)" [Session, gateway only, busy=dispatch] (hermes_cli/commands.py:142) — gateway test `approve and deny understand their arguments, and what they cannot read answers nothing`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-024 `/bg` `<prompt>` — "Run a prompt in a separate background session" [Session, all surfaces, busy=dispatch] (hermes_cli/commands.py:144) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `work beside the conversation: /bg and /btw start it, and its result comes in while the prompt waits`
- [x] CLI-025 `/btw` `<question>` — "Ask a side question about the current conversation without interrupting it" [Session, all surfaces, busy=dispatch] (hermes_cli/commands.py:146) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `work beside the conversation: /bg and /btw start it, and its result comes in while the prompt waits`
- [x] CLI-026 `/agents` `[--all]` — "Show active agents and running tasks" [Session, all surfaces, busy=dispatch, aliases /tasks] (hermes_cli/commands.py:148) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/agents counts what runs and /stop ends it, during a turn the turn first`
- [x] CLI-027 `/journey` `[list|delete <id>|edit <id>]` — "Open the learning journey timeline" [Session, CLI only, busy=reject, aliases /learning, /memory-graph, subcommands list delete edit] (hermes_cli/commands.py:150) — tests in `packages/cli/journey_tests.blood`, `/save, /title, /undo, /retry and the switches answer in the chat`
- [x] CLI-028 `/queue` `[<prompt>|list|edit N <prompt>|rm N|move A B|clear]` — "Queue a prompt for the next turn, or list/edit/rm/move/clear queued prompts" [Session, all surfaces, busy=dispatch, busy_handler=queue, aliases /q, subcommands list edit rm move clear add] (hermes_cli/commands.py:153) (nothing runs while the prompt waits, so a prompt runs at once and the list is empty; editing a waiting list is open) — test `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`, `messages for later are listed, changed and taken back`
- [x] CLI-029 `/steer` `<prompt>` — "Inject a message after the next tool call without interrupting" [Session, all surfaces, busy=dispatch, busy_handler=steer, aliases /s] (hermes_cli/commands.py:157) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-030 `/goal` `[text | -- <text> | draft <text> | show | add <criterion> | remove <N|all> | subgoals | gate add <cmd> | pause | resume [N] | continue [N] | clear | status | wait <pid> | unwait]` — "Set a standing goal Hermes works on across turns until achieved" [Session, all surfaces, busy=dispatch, busy_handler=goal] (hermes_cli/commands.py:159) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/goal and /loop work in the chat, and a gate must pass before the goal is reached`
- [x] CLI-031 `/refine` `[focus instructions]` — "Review this conversation now and save lessons to memory/skills" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:163) — test `the other slash commands answer a typed line with upstream's words`; the review itself: `a completed turn queues one review …`
- [x] CLI-032 `/review` `[review instructions]` — "Spawn an independent subagent to review the work just discussed (PR, code, docs)" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:165) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-033 `/loop` `[interval] <prompt> [--times N] [--forever] [--later] [--until <condition>] | status | pause | resume | stop` — "Re-run a prompt on a recurring interval in this session" [Session, all surfaces, busy=dispatch, busy_handler=loop] (hermes_cli/commands.py:167)
- [x] CLI-034 `/plan` `[task]` — "Write a markdown implementation plan to .hermes/plans/ without executing anything" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:171) — test `the chat's own /diff, /plan and /init`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-035 `/moa` `<prompt>` — "Run one prompt through the default Mixture of Agents preset, then restore your model" [Session, all surfaces, busy=reject, busy_handler=moa] (hermes_cli/commands.py:173) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-036 `/status` — "Show session, model, token, and context info" [Session, all surfaces, busy=dispatch] (hermes_cli/commands.py:175) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-037 `/context` `[all]` — "Show detailed context window view with usage gauge, category breakdown, compression stats, and throughput" [Session, all surfaces, busy=dispatch, aliases /ctx, subcommands all] (hermes_cli/commands.py:177) — test `the context table counts each part once and never hides a small one`
- [x] CLI-038 `/whoami` — "Show your slash command access (admin / user)" [Info, all surfaces, busy=reject] (hermes_cli/commands.py:179) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-039 `/profile` — "Show active profile name and home directory" [Info, all surfaces, busy=dispatch, execute=profile] (hermes_cli/commands.py:180) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-040 `/sethome` — "Set this chat as the home channel" [Session, gateway only, busy=reject] (hermes_cli/commands.py:182) — gateway test `sethome preserves real Slack threads across reload and clears synthetic anchors in config and env`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-041 `/resume` `[name|id|number | all | full | search <query>]` — "Browse previous sessions or resume one" [Session, all surfaces, busy=reject] (hermes_cli/commands.py:184) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/resume shows the last conversations and takes a number, an id or a title`; `all`, `full` and `search` belong to messaging chats: packages/gateway/inbound_tests.blood
- [x] CLI-042 `/config` — "Show current configuration" [Configuration, CLI only, busy=reject] (hermes_cli/commands.py:188) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-043 `/model` `[model|reset] [--provider name] [--reasoning level] [--global|--session] [--refresh] | --runtime [auto|codex_app_server]` — "Switch model (session-scoped; --global to persist)" [Configuration, all surfaces, busy=reject, busy_handler=model] (hermes_cli/commands.py:190) Evidence in ‘the runtime of OpenAI models is shown, set back, and switched on only where Codex works’ and ‘switching Codex on gives it the servers and tools of this profile, and a second time mends them’.
- [x] CLI-044 `/personality` `[name]` — "Set a predefined personality" [Configuration, all surfaces, busy=reject] (hermes_cli/commands.py:194) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-045 `/statusbar` `f'[battery [on|off|status] | indicator [{'|'.join(INDICATOR_STYLES)}]]'` — "Toggle the context/model status bar" [Configuration, CLI only, busy=reject, aliases /sb, subcommands battery indicator] (hermes_cli/commands.py:196) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/busy, /statusbar and /skin change the chat and keep the choice`
- [x] CLI-046 `/timestamps` `[on|off|status]` — "Toggle [HH:MM] timestamps on messages and /history" [Configuration, CLI only, busy=reject, aliases /ts, subcommands on off status] (hermes_cli/commands.py:200) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-047 `/diff` `[staged|all|session] [--stat] [path...]` — "Show git changes in the working directory" [Info, all surfaces, busy=reject, subcommands staged all session] (hermes_cli/commands.py:203) (the bare form is tested; `staged`, `session`, `--stat` and paths are not) — tests in `app/checkpoint_tests.blood` for `session`, `--stat` and paths
- [x] CLI-048 `/verbose` `[off|new|all|verbose]` — "Cycle tool progress display: off -> new -> all -> verbose" [Configuration, CLI only, busy=dispatch, subcommands off new all verbose focus, shown on gateway only if config `display.tool_progress_command` truthy] (hermes_cli/commands.py:206)
- [x] CLI-049 `/footer` `[on|off|status]` — "Toggle gateway runtime-metadata footer on final replies" [Configuration, all surfaces, busy=dispatch, subcommands on off status] (hermes_cli/commands.py:211) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-050 `/mute` `[duration]` — "Silence this chat (no replies) until you send /mute again" [Session, gateway only, busy=dispatch] (hermes_cli/commands.py:214) — gateway test `mute uses arrival intervals per chat and profile while slash commands still work`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-051 `/yolo` — "Toggle YOLO mode (skip all dangerous command approvals)" [Configuration, all surfaces, busy=dispatch] (hermes_cli/commands.py:217) (`session_slash_tests.blood`: on, off, first message, locked by --yolo)
- [x] CLI-052 `/approvals` `[manual|smart|off|preapproved]` — "Show or set the persistent dangerous-command approval mode" [Configuration, all surfaces, busy=reject, subcommands manual smart off preapproved] (hermes_cli/commands.py:219) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/approvals is the profile's before the first message, and the conversation's own after it`
- [x] CLI-053 `/reasoning` `[level|show|hide|full|clamp] [--global]` — "Manage reasoning effort and display" [Configuration, all surfaces, busy=reject, subcommands none minimal low medium high xhigh max ultra show hide on off full clamp --global] (hermes_cli/commands.py:222) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-054 `/fast` `[normal|fast|auto|cold|ultrafast|status] [--global]` — "Fast mode — OpenAI Priority Processing / Anthropic Fast Mode (normal/fast/auto/cold/ultrafast)" [Configuration, all surfaces, busy=reject, subcommands normal fast auto cold ultrafast ultra status on off --global] (hermes_cli/commands.py:225) (terminal chat: status, normal, unsupported models; fast, auto, cold and ultrafast answer "not ported yet": no request carries `service_tier` or `speed` yet, that is `packages/llm`) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-055 `/skin` `[name]` — "Show or change the display skin/theme" [Configuration, CLI only, busy=reject] (hermes_cli/commands.py:229) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/busy, /statusbar and /skin change the chat and keep the choice`
- [x] CLI-056 `/voice` `[on|off|tts|status]` — "Toggle voice mode" [Configuration, all surfaces, busy=reject, subcommands on off tts status] (hermes_cli/commands.py:231) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-057 `/wake` `[on|off|status]` — "Toggle the 'Hey Hermes' wake word listener" [Configuration, CLI only, busy=reject, subcommands on off status] (hermes_cli/commands.py:234) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-058 `/busy` `[queue|steer|interrupt|status]` — "Control how messages behave while Hermes is working" [Configuration, all surfaces, busy=dispatch, subcommands queue steer interrupt status] (hermes_cli/commands.py:236) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/busy, /statusbar and /skin change the chat and keep the choice`
- [x] CLI-059 `/autoprune` `[on|off|later|status]` — "Turn automatic pruning of old sessions on or off" [Configuration, all surfaces, busy=dispatch, execute=autoprune, subcommands on off later status] (hermes_cli/commands.py:240) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/save, /title, /undo, /retry and the switches answer in the chat`
- [x] CLI-060 `/tools` `[list|disable|enable] [name...]` — "Manage tools: /tools [list|disable|enable] [name...]" [Tools & Skills, CLI only, busy=reject] (hermes_cli/commands.py:245) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/tools enable writes the setting and begins anew, /platforms and /browser tell how things stand`
- [x] CLI-061 `/mcp` — "Manage MCP servers and tools interactively" [Tools & Skills, CLI only, busy=reject] (hermes_cli/commands.py:248) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-062 `/toolsets` — "List available toolsets" [Tools & Skills, CLI only, busy=reject] (hermes_cli/commands.py:250) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-063 `/skills` — "Search, install, inspect, or manage skills" [Tools & Skills, CLI only, busy=reject, subcommands search browse inspect install audit pending approve reject diff approval, shown on gateway only if config `skills.write_approval` truthy] (hermes_cli/commands.py:252) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-064 `/memory` `[pending|approve|reject|approval] [id|on|off]` — "Review pending memory writes / toggle the approval gate" [Tools & Skills, all surfaces, busy=reject, subcommands pending approve reject approval] (hermes_cli/commands.py:264) (`pending`, `approval`, unknown ids and usage are tested; approving a real write from the chat is not) — tests `the other slash commands answer a typed line with upstream's words`, `chat commands before the first message, and the switches`
- [x] CLI-065 `/bundles` — "List skill bundles (aliases /<name> for multiple skills)" [Tools & Skills, all surfaces, busy=reject, execute=bundles] (hermes_cli/commands.py:268) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-066 `/pet` `[toggle|list|scale <n>|hatch <description>|<slug>]` — "Toggle or adopt a petdex mascot (/pet, /pet list, /pet <slug>)" [Tools & Skills, CLI only, busy=reject, subcommands toggle list scale off hatch] (hermes_cli/commands.py:270) — `app/curator_lines_tests` and `app/chat_answers_tests`, the lines for `/pet`
- [x] CLI-067 `/learn` `<what to learn from>` — "Learn a reusable skill from anything you describe (dirs, URLs, this chat, notes)" [Tools & Skills, all surfaces, busy=reject] (hermes_cli/commands.py:273) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`; gateway: `plan learn and installed bundles become prompts only for the granted profile`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-068 `/init` `[notes]` — "Generate or update AGENTS.md project instructions from a repo scan" [Tools & Skills, all surfaces, busy=reject] (hermes_cli/commands.py:275) — test `the chat's own /diff, /plan and /init`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-069 `/cron` `[subcommand]` — "Manage scheduled tasks" [Tools & Skills, CLI only, busy=reject, subcommands list add create edit pause resume run remove] (hermes_cli/commands.py:277) — hermes.cli cron_chat_tests "/cron shows its card, keeps what is quoted together…" and the program driven in a terminal (the bare form, list, add, unknown)
- [x] CLI-070 `/suggestions` `[accept|dismiss N | catalog]` — "Review suggested automations (accept/dismiss)" [Tools & Skills, all surfaces, busy=reject, aliases /suggest, subcommands accept dismiss catalog clear] (hermes_cli/commands.py:281) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`, texts recorded from the original; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-071 `/blueprint` `[name] [slot=value ...]` — "Set up an automation from a blueprint template" [Tools & Skills, all surfaces, busy=reject, aliases /bp] (hermes_cli/commands.py:287) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`, texts recorded from the original; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-072 `/curator` `[subcommand]` — "Background skill maintenance (status, run, pin, archive, list-archived)" [Tools & Skills, all surfaces, busy=reject, subcommands status run pause resume pin unpin restore list-archived] (hermes_cli/commands.py:289) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-073 `/kanban` `[subcommand]` — "Multi-profile collaboration board (tasks, links, comments)" [Tools & Skills, all surfaces, busy=dispatch, subcommands init boards create list ls show assign reclaim reassign diagnostics diag link unlink claim comment complete edit block unblock archive tail dispatch stats notify-subscribe notify-list notify-unsubscribe log runs heartbeat assignees context specify gc] (hermes_cli/commands.py:293) — tests `chat and CLI share commands and deny host operations before opening a file`, `every recorded command answers on both streams …`
- [x] CLI-074 `/reload` `[mcp|skills]` — "Reload .env (terminal), MCP servers (mcp) or the skills list (skills)" [Tools & Skills, all surfaces, busy=reject, subcommands mcp skills] (hermes_cli/commands.py:302) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/reload reads the keys, the MCP servers after a question, or the skills`
- [x] CLI-075 `/browser` `[connect|disconnect|status]` — "Connect browser tools to your live Chromium-family browser via CDP" [Tools & Skills, CLI only, busy=reject, subcommands connect disconnect status] (hermes_cli/commands.py:304) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/tools enable writes the setting and begins anew, /platforms and /browser tell how things stand`
- [x] CLI-076 `/plugins` `[update|auto-update [on|off]]` — "List installed plugins and their status" [Tools & Skills, CLI only, busy=reject, subcommands update auto-update] (hermes_cli/commands.py:307) — app tests `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model` (bare), `dispatch slash skills submit the body and plugin commands return directly`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-077 `/help` `[<page>|skills|<filter>]` — "Show available commands (/help skills lists skill commands, /help <text> filters)" [Info, all surfaces, busy=dispatch, execute=gateway_help] (hermes_cli/commands.py:312) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/help has its parts, a filter and the skills`
- [x] CLI-078 `/palette` — "Open the fuzzy command palette (also Ctrl+P)" [Info, CLI only, busy=dispatch] (hermes_cli/commands.py:315) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/save, /title, /undo, /retry and the switches answer in the chat`
- [x] CLI-079 `/restart` — "Gracefully restart the gateway after draining active runs" [Session, gateway only, busy=dispatch] (hermes_cli/commands.py:317) — gateway test `restart waits for running work, says so now and then, and answers the chat from the next process`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-080 `/usage` `[reset [--force]]` — "Show token usage and rate limits; `reset` redeems a banked Codex limit reset" [Info, all surfaces, busy=reject] (hermes_cli/commands.py:319) (usage is tested; `/usage reset` is not ported yet) — tests `chat commands about a conversation`, `a banked reset is spent only when a window is used up or --force is given, and frees that credential alone`
- [ ] CLI-081 `/login` — "Sign in with a Nous account (keeps your connectors)" [Info, all surfaces, busy=dispatch] (hermes_cli/commands.py:321) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: needs Nous Research's own OAuth client (D12) -->
- [ ] CLI-082 `/billing` `[topup|upgrade]` — "Your Nous balance and plan; `topup` adds credits, `upgrade` changes your plan" [Info, all surfaces, busy=reject, subcommands topup upgrade] (hermes_cli/commands.py:323) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11) -->
- [x] CLI-083 `/insights` `[days]` — "Show usage insights and analytics" [Info, all surfaces, busy=reject] (hermes_cli/commands.py:325) — tests `the other slash commands answer a typed line with upstream's words`, `dispatch insights filters sources …`
- [x] CLI-084 `/platforms` `[list|pause <name>|resume <name>]` — "Show messaging platform status; pause or resume a failing platform's reconnects" [Info, all surfaces, busy=reject, subcommands list pause resume] (hermes_cli/commands.py:327) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/tools enable writes the setting and begins anew, /platforms and /browser tell how things stand`
- [x] CLI-085 `/copy` `[number]` — "Copy the last assistant response to clipboard" [Info, CLI only, busy=reject] (hermes_cli/commands.py:330) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-086 `/paste` — "Attach clipboard image from your clipboard" [Info, CLI only, busy=reject] (hermes_cli/commands.py:332) — packages/cli/pictures_tests.blood "/image, a dropped path and a pasted picture wait for the next message"
- [x] CLI-087 `/image` `<path>` — "Attach a local image file for your next prompt" [Info, CLI only, busy=reject] (hermes_cli/commands.py:334) — packages/cli/pictures_tests.blood, same test: usage, missing file, wrong kind, question after the path
- [x] CLI-088 `/update` — "Update Hermes Agent to the latest version" [Info, all surfaces, busy=dispatch] (hermes_cli/commands.py:336) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/update asks, and the program updates itself when the chat has ended`
- [x] CLI-089 `/version` — "Show Hermes Agent version" [Info, all surfaces, busy=dispatch, execute=version, aliases /v] (hermes_cli/commands.py:338) — tests `chat commands about a conversation`, `chat commands before the first message, and the switches`, `the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save`; the fields: `the table of chat commands is the one that was compared with the original`
- [x] CLI-090 `/debug` `[upload|nous upload|local]` — "Debug report (versions, config keys, error counts; no log text): shows the privacy notice; /debug upload shares links" [Info, all surfaces, busy=reject] (hermes_cli/commands.py:340) — test `/debug sends a report only when nothing else was typed, and shows it with local`; `nous upload` says that the Nous storage takes reports of the original only
- [x] CLI-091 `/quit` `[--delete]` — "Exit the CLI (use --delete to also remove session history)" [Exit, CLI only, busy=reject, aliases /exit] (hermes_cli/commands.py:345) — registry: test `the table of chat commands is the one that was compared with the original`; typed: `/quit leaves, and --delete takes the conversation along`
- [x] CLI-092 Retired slash name `/set-home` runs nothing and answers that it was replaced by `/sethome`; the name stays reserved (hermes_cli/commands.py:400) — test `every retired name says what it is now`
- [x] CLI-093 Retired slash name `/platform` runs nothing and answers that it was replaced by `/platforms`; the name stays reserved (hermes_cli/commands.py:401) — test `every retired name says what it is now`
- [x] CLI-094 Retired slash name `/gateway` runs nothing and answers that it was replaced by `/platforms`; the name stays reserved (hermes_cli/commands.py:402) — test `every retired name says what it is now`
- [x] CLI-095 Retired slash name `/snapshot` runs nothing and answers that it was replaced by `/backup snapshot`; the name stays reserved (hermes_cli/commands.py:403) — test `every retired name says what it is now`
- [x] CLI-096 Retired slash name `/snap` runs nothing and answers that it was replaced by `/backup snapshot`; the name stays reserved (hermes_cli/commands.py:404) — test `every retired name says what it is now`
- [x] CLI-097 Retired slash name `/export` runs nothing and answers that it was replaced by `/backup export`; the name stays reserved (hermes_cli/commands.py:405) — test `every retired name says what it is now`
- [x] CLI-098 Retired slash name `/import` runs nothing and answers that it was replaced by `/backup import`; the name stays reserved (hermes_cli/commands.py:406) — test `every retired name says what it is now`
- [x] CLI-099 Retired slash name `/sessions` runs nothing and answers that it was replaced by `/resume`; the name stays reserved (hermes_cli/commands.py:407) — test `every retired name says what it is now`
- [x] CLI-100 Retired slash name `/session` runs nothing and answers that it was replaced by `/resume`; the name stays reserved (hermes_cli/commands.py:408) — test `every retired name says what it is now`
- [x] CLI-101 Retired slash name `/switch` runs nothing and answers that it was replaced by `/resume`; the name stays reserved (hermes_cli/commands.py:409) — test `every retired name says what it is now`
- [x] CLI-102 Retired slash name `/reload-mcp` runs nothing and answers that it was replaced by `/reload mcp`; the name stays reserved (hermes_cli/commands.py:410)
- [x] CLI-103 Retired slash name `/reload-skills` runs nothing and answers that it was replaced by `/reload skills`; the name stays reserved (hermes_cli/commands.py:411) — test `every retired name says what it is now`
- [x] CLI-104 Retired slash name `/focus` runs nothing and answers that it was replaced by `/verbose focus`; the name stays reserved (hermes_cli/commands.py:412) — test `every retired name says what it is now`
- [x] CLI-105 Retired slash name `/battery` runs nothing and answers that it was replaced by `/statusbar battery`; the name stays reserved (hermes_cli/commands.py:413) — test `every retired name says what it is now`
- [x] CLI-106 Retired slash name `/indicator` runs nothing and answers that it was replaced by `/statusbar indicator`; the name stays reserved (hermes_cli/commands.py:414) — test `every retired name says what it is now`
- [x] CLI-107 Retired slash name `/egress` runs nothing and answers that it was replaced by `/status`; the name stays reserved (hermes_cli/commands.py:415) — test `every retired name says what it is now`
- [x] CLI-108 Retired slash name `/codex-runtime` runs nothing and answers that it was replaced by `/model --runtime`; the name stays reserved (hermes_cli/commands.py:416) — test `every retired name says what it is now`
- [x] CLI-109 Retired slash name `/hatch` runs nothing and answers that it was replaced by `/pet hatch`; the name stays reserved (hermes_cli/commands.py:417) — test `every retired name says what it is now`
- [x] CLI-110 Retired slash name `/generate-pet` runs nothing and answers that it was replaced by `/pet hatch`; the name stays reserved (hermes_cli/commands.py:418) — test `every retired name says what it is now`
- [x] CLI-111 Retired slash name `/subgoal` runs nothing and answers that it was replaced by `/goal add`; the name stays reserved (hermes_cli/commands.py:419) — test `every retired name says what it is now`
- [x] CLI-112 Retired slash name `/commands` runs nothing and answers that it was replaced by `/help`; the name stays reserved (hermes_cli/commands.py:420) — test `every retired name says what it is now`
- [x] CLI-113 Retired slash name `/topup` runs nothing and answers that it was replaced by `/billing topup`; the name stays reserved (hermes_cli/commands.py:421) — test `every retired name says what it is now`
- [x] CLI-114 Retired slash name `/subscription` runs nothing and answers that it was replaced by `/billing upgrade`; the name stays reserved (hermes_cli/commands.py:422) — test `every retired name says what it is now`
- [x] CLI-115 Retired slash name `/upgrade` runs nothing and answers that it was replaced by `/billing upgrade`; the name stays reserved (hermes_cli/commands.py:423) — test `every retired name says what it is now`
- [x] CLI-116 Retired slash name `/heartbeat` runs nothing and answers that it was replaced by `/loop … --later --forever`; the name stays reserved (hermes_cli/commands.py:424) — test `every retired name says what it is now`
- [x] CLI-117 Retired slash name `/hb` runs nothing and answers that it was replaced by `/loop … --later --forever`; the name stays reserved (hermes_cli/commands.py:425) — test `every retired name says what it is now`
- [x] CLI-118 Retired slash name `/proactive` runs nothing and answers that it was replaced by `/loop`; the name stays reserved (hermes_cli/commands.py:426) — test `every retired name says what it is now`

### 3.C Commands, subcommands and flags (hermes --help order)

- [x] CLI-119 Top-level options: `--version`/`-V` (bool), `-z`/`--oneshot` PROMPT, `--usage-file` PATH, `--cpu-profile` PATH, `-m`/`--model`, `--provider`, `--reasoning` LEVEL, `-t`/`--toolsets`, `--resume`/`-r` SESSION, `--no-restore-cwd` (bool), `--in` DIR, `--continue`/`-c` SESSION_NAME (nargs '?'), `--worktree`/`-w` (bool), `--accept-hooks` (bool), `--skills`/`-s` (repeatable), `--yolo` (bool), `--pass-session-id` (bool), `--checkpoints` (bool), `--ignore-user-config` (bool), `--ignore-rules` (bool), `--safe-mode` (bool), `--tui` (bool), `--native`/`--tui-native` (bool), `--cli` (bool), `--dev` (bool) (hermes_cli/_parser.py:150) — tests in `packages/cli/launch_tests.blood` and `launch_route.blood`; the same flags were given to both programs, texts and exit codes agree
- [x] CLI-120 `hermes chat` — "Interactive chat with the agent": `-q`/`--query`, `--query-file` PATH, `--oneshot` (bool), `--image`, `-m`/`--model`, `-t`/`--toolsets`, `--reasoning` LEVEL, `-s`/`--skills` (repeatable), `--provider`, `--base-url` URL, `--api-key` KEY, `-v`/`--verbose` (bool), `-Q`/`--quiet` (bool), `--format` (choices ['text', 'stream-json']; default 'text'), `--resume`/`-r` SESSION_ID, `--no-restore-cwd` (bool), `--in` DIR, `--continue`/`-c` SESSION_NAME (nargs '?'), `--create-if-missing` (bool), `--worktree`/`-w` (bool), `--accept-hooks` (bool), `--checkpoints` (bool), `--max-turns` N (type int), `--run-budget` SECONDS (type float), `--yolo` (bool), `--pass-session-id` (bool), `--ignore-user-config` (bool), `--ignore-rules` (bool), `--safe-mode` (bool), `--source`, `--tui` (bool), `--native`/`--tui-native` (bool), `--cli` (bool), `--dev` (bool) (hermes_cli/_parser.py:238) — tests in `packages/cli/launch_tests.blood` and `launch_route.blood`; the same flags were given to both programs, texts and exit codes agree
- [x] CLI-121 `hermes model` — "Select default model and provider": `--refresh` (bool), `--portal-url`, `--inference-url`, `--client-id`, `--scope`, `--no-browser` (bool), `--timeout` (type float; default 15.0), `--ca-bundle`, `--insecure` (bool) (hermes_cli/subcommands/model.py:10) — `packages/cli/model_switch_tests` "model filter and reasoning picker use a cached catalog until refresh", `packages/cli/model_login_tests`; the flags of the portal sign-in are D12 and refused
- [x] CLI-122 `hermes moa` — "Configure Mixture of Agents provider/model slots" (hermes_cli/subcommands/moa.py:14) — test `moa lists, changes and deletes presets without losing other settings`
- [x] CLI-123 `hermes moa list` (aliases ls) — "Show current MoA model slots" (hermes_cli/subcommands/moa.py:18) — test `moa lists, changes and deletes presets without losing other settings`
- [x] CLI-124 `hermes moa configure` (aliases config) — "Interactively pick MoA models": `name` (nargs '?') (hermes_cli/subcommands/moa.py:19) (changing a preset is tested, the interactive pick is not) — same test
- [x] CLI-125 `hermes moa delete` (aliases rm) — "Delete a MoA preset": `name` (hermes_cli/subcommands/moa.py:21) — test `moa lists, changes and deletes presets without losing other settings`
- [x] CLI-126 `hermes fallback` — "Manage fallback providers (tried when the primary model fails)" (hermes_cli/subcommands/fallback.py:16) — test `fallback lists, checks, removes and clears exactly the entries a switch would use`
- [x] CLI-127 `hermes fallback list` (aliases ls) — "Show the current fallback chain (default when no subcommand)" (hermes_cli/subcommands/fallback.py:23) — test `fallback lists, checks, removes and clears exactly the entries a switch would use`
- [x] CLI-128 `hermes fallback add` — "Pick a provider + model (same picker as `hermes model`) and append to the chain" (hermes_cli/subcommands/fallback.py:25) (refusals and what is written are tested (`fallback lists, checks, removes and clears exactly the entries a switch would use`), the picker itself is not) — same test
- [x] CLI-129 `hermes fallback remove` (aliases rm) — "Pick an entry to delete from the chain" (hermes_cli/subcommands/fallback.py:28) — test `fallback lists, checks, removes and clears exactly the entries a switch would use`
- [x] CLI-130 `hermes fallback clear` — "Remove all fallback entries" (hermes_cli/subcommands/fallback.py:30) — test `fallback lists, checks, removes and clears exactly the entries a switch would use`
- [x] CLI-131 `hermes fallback check` — "Check each fallback entry is usable, without starting an agent session (exit 1 if not)": `--live` (bool), `--json` (bool) (hermes_cli/subcommands/fallback.py:31) (the check and `--json` are tested (`fallback lists, checks, removes and clears exactly the entries a switch would use`); `--live` says "not ported yet") — `fallback lists, checks, removes and clears exactly the entries a switch would use`, `a live check sends each entry one request and says why an answer does not count`
- [x] CLI-132 `hermes worktree` — "Audit and reclaim accumulated git worktrees and merged branches" (hermes_cli/subcommands/worktree.py:8) — side by side with the original on 2026-12-31: outside a repository the same text and exit code; inside one it is `worktree list`
- [x] CLI-133 `hermes worktree list` (aliases ls, audit) — "Classify every tree: age, size, verdict, reason (default action)": `--repo`, `--json` (bool), `--older-than` DAYS (type float) (hermes_cli/subcommands/worktree.py:17)
- [x] CLI-134 `hermes worktree prune` — "Remove safe trees and delete fully-merged local branches": `--repo`, `--json` (bool), `--older-than` DAYS (type float), `--dry-run` (bool), `--trees-only` (bool), `--branches-only` (bool), `--emergency` (bool) (hermes_cli/subcommands/worktree.py:27) — trees and branches are taken at once, archived first where no branch holds the work; a subagent's checkout is locked while it runs; tests `an emergency prune deletes only what can be installed again, of idle trees, and never through a link`, `a repository inside a dependency folder keeps the folder and its tree, and an old tree is still old after it lost its own`, `a clean merged tree is reclaimable at once, work that is on no branch is kept`
- [x] CLI-135 `hermes worktree restore` — "Recreate an archived worktree (tracked, staged and untracked files)": `name`, `--path`, `--repo` (hermes_cli/subcommands/worktree.py:49)
- [x] CLI-136 `hermes browser` — "Real-profile browsing helpers (close a browser locking its profile)" (hermes_cli/subcommands/browser.py:11) — the bare group prints the original's help, side by side on 2026-12-31; its subcommands are rows of their own
- [x] CLI-137 `hermes browser close-profile` — "Close the browser locking your real profile (asks nothing — run only with the user's explicit OK; loses unsaved tabs)": `--browser` (hermes_cli/subcommands/browser.py:19) — hermes.browser test `close-profile ends the browser its lock names and no other, and never process 0`: the process is the one in the lock file of the profile, with a file of the folder open, never one with a matching name; where the system does not say (macOS, Windows) it tells the user to quit the browser. Nothing asks before it, so a command below a turn of Hermes is refused: `no command of a turn gets the sign-ins or closes the browser, however it cleans its own environment`
- [x] CLI-138 `hermes browser profiles` — "List the browsers and profiles real-profile browsing can use" (hermes_cli/subcommands/browser.py:26) — hermes.browser test `the list of profiles says which one is used and why none is`
- [x] CLI-139 `hermes browser export-signins` — "(hidden)": `--json` (bool) (hermes_cli/subcommands/browser.py:57) — hermes.browser tests `the exported sign-ins leave out what another browser cannot hold` and `no command of a turn gets the sign-ins or closes the browser, however it cleans its own environment`; with a real Chromium in `the person's own Chromium runs on a copy…`. Refused without `--json`, at a terminal, and for every command below a turn of Hermes
- [x] CLI-140 `hermes secrets` — "Manage external secret sources (Bitwarden, 1Password)" (hermes_cli/subcommands/secrets.py:8) — tests of `packages/cli/secret_sources_tests.blood`
- [x] CLI-141 `hermes secrets onepassword setup` — "Verify the op CLI, set account / token env var, and enable": `--account`, `--token-env`, `--token`, `--binary-path` (hermes_cli/onepassword_secrets_cli.py:63) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-142 `hermes secrets onepassword status` — "Show config + op binary + references" (hermes_cli/onepassword_secrets_cli.py:69) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-143 `hermes secrets onepassword token` — "Rotate the service-account token: validate and store it in .env": `--token`, `--no-verify` (bool) (hermes_cli/onepassword_secrets_cli.py:70) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-144 `hermes secrets onepassword set` — "Map an env var to an op:// reference": `env_var`, `reference` (hermes_cli/onepassword_secrets_cli.py:74) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-145 `hermes secrets onepassword remove` — "Remove an env-var → reference mapping": `env_var` (hermes_cli/onepassword_secrets_cli.py:78) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-146 `hermes secrets onepassword sync` — "Resolve references now and report what changed": `--apply` (bool) (hermes_cli/onepassword_secrets_cli.py:81) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-147 `hermes secrets onepassword disable` — "Turn off the 1Password integration" (hermes_cli/onepassword_secrets_cli.py:84) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-148 `hermes secrets bitwarden setup` — "Set up Bitwarden Secrets Manager": `--project-id`, `--access-token`, `--server-url` (hermes_cli/secrets_cli.py:68) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-149 `hermes secrets bitwarden status` — "Show Bitwarden config and binary" (hermes_cli/secrets_cli.py:78) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-150 `hermes secrets bitwarden token` — "Rotate the access token": `--access-token`, `--no-verify` (bool) (hermes_cli/secrets_cli.py:79) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-151 `hermes secrets bitwarden sync` — "Fetch secrets now and report what changed": `--apply` (bool) (hermes_cli/secrets_cli.py:83) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-152 `hermes secrets bitwarden disable` — "Turn off the Bitwarden integration" (hermes_cli/secrets_cli.py:86) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-153 `hermes secrets bitwarden install` — "Install the bws binary": `--force` (bool) (hermes_cli/secrets_cli.py:87) — test `the program of Bitwarden is installed only when it is the pinned one`; no download from the real address was made
- [x] CLI-154 `hermes secrets bitwarden` — "Bitwarden Secrets Manager" (hermes_cli/secrets_cli.py:65) — test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`
- [x] CLI-155 `hermes secrets onepassword` — "1Password" (hermes_cli/onepassword_secrets_cli.py:60) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on`
- [x] CLI-156 `hermes egress` — "Manage the iron-proxy egress credential-injection firewall" (hermes_cli/subcommands/egress.py:10) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-157 `hermes egress install` — "Install the PM-pinned iron-proxy binary": `--force` (bool) (hermes_cli/proxy_cli.py:30) — test `the egress proxy is installed only when its release vouches for it`; no download from the real address was made
- [x] CLI-158 `hermes egress setup` — "Interactive wizard: install + CA + mint tokens + write config": `--tunnel-port` (type int), `--from-bitwarden` (bool), `--no-bitwarden` (bool), `--rotate-tokens` (bool), `--restart`/`--no-restart` (default ask) (hermes_cli/proxy_cli.py:33) — test `new tokens replace the old ones everywhere, and a running proxy starts again with them` and `with Bitwarden as the source only its keys count, unless the owner allows the others`
- [x] CLI-159 `hermes egress start` — "Start the managed iron-proxy" (hermes_cli/proxy_cli.py:54) — test `a proxy that does not come up is ended, and its last lines are shown without keys`
- [x] CLI-160 `hermes egress stop` — "Stop the managed iron-proxy" (hermes_cli/proxy_cli.py:55) — test `only the proxy this home started is ever signalled`
- [x] CLI-161 `hermes egress restart` — "Restart the managed iron-proxy (stop if running, then start)" (hermes_cli/proxy_cli.py:56) — test `new tokens replace the old ones everywhere, and a running proxy starts again with them`
- [x] CLI-162 `hermes egress reload` — "Hot-reload the running daemon's ruleset from proxy.yaml" (hermes_cli/proxy_cli.py:57) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-163 `hermes egress status` — "Show proxy state and mappings": `--show-tokens` (bool) (hermes_cli/proxy_cli.py:59) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-164 `hermes egress disable` — "Turn off the proxy integration" (hermes_cli/proxy_cli.py:64) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-165 `hermes egress config` — "Print the generated proxy.yaml path" (hermes_cli/proxy_cli.py:65) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-166 `hermes migrate` — "Move over from another agent, or migrate retired models and deprecated settings" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/migrate.py:26) — same output as the original, side by side on 2026-12-31
- [x] CLI-167 `hermes migrate xai` — "Migrate xAI models scheduled for retirement on May 15, 2026": `--apply` (bool), `--no-backup` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/migrate.py:33) — same output as the original for a config without retired models, side by side on 2026-12-31; what it changes is tested in `hermes.migrate`
- [ ] CLI-168 `hermes migrate relay` — "Convert legacy HERMES_NEMO_RELAY_ATIF_*/ATOF_* exporter vars into relay-plugins.toml": `--all-profiles` (bool), `--no-validate` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/migrate.py:47) <!-- void: NeMo Relay is not in the port (D11); a profile without its variables gets the original's answer -->
- [x] CLI-169 `hermes codex-runtime` — "Manage the optional codex app-server runtime (migrate MCP config)" (hermes_cli/subcommands/codex_runtime.py:33) — the bare group prints the original's help, side by side on 2026-12-31; `migrate` is a row of its own
- [x] CLI-170 `hermes codex-runtime migrate` — "Regenerate the hermes-managed block in codex's config.toml": `--dry-run` (bool), `--json` (bool) (hermes_cli/subcommands/codex_runtime.py:40) Evidence in ‘switching Codex on gives it the servers and tools of this profile, and a second time mends them’ and ‘asking what would happen writes nothing, and a file Codex could not read is not made’.
- [x] CLI-171 `hermes gateway run` — "Run gateway in foreground (recommended for WSL and Docker)": `-v`/`--verbose` (count; default 0), `-q`/`--quiet` (bool), `--listen` HOST:PORT, `--replace` (bool), `--force` (bool), `--no-supervise` (bool), `--external-supervisor` (bool), `--idle-exit` (bool; hidden), `--sessions-only` (bool; hidden), `--accept-hooks` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:63) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood); `--listen` is refused by name (OPS-508); what a running gateway warns of goes through the log with its level (gateway.log, agent.log, errors.log) and from there to stderr, so `-q` hides it and the redaction rules apply; only the answer to a typed command and a refusal before the start stay plain on stderr
- [x] CLI-172 `hermes gateway` — "Messaging gateway management": `--accept-hooks` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:131) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-173 `hermes gateway ensure` — "Ensure a local runtime without installing or replacing a service": `--json` (bool), `--no-replace` (bool), `--timeout` (default '60') [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:140) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-174 `hermes gateway attach` — "Attach a local client: the gateway's WebSocket URL and a single-use session ticket": `--json` (bool), `--start` (bool), `--recover` (bool), `--timeout` (default '60') [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:152) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-175 `hermes gateway service-status` — "Report the login gateway service as one JSON line (read-only)": `--json` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:171)
- [x] CLI-176 `hermes gateway tickets` — "Mint single-use HTTP and WebSocket tickets for a client that reaches the gateway over SSH": `--json` (bool), `--probe` (bool), `--serve` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:179) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-177 `hermes gateway start` — "Start the installed systemd/launchd background service": `--all` (bool), `--force` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:200)
- [x] CLI-178 `hermes gateway stop` — "Stop gateway service": `--all` (bool), `-y`/`--yes`/`--interrupt` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:208)
- [ ] CLI-179 `hermes gateway relaunch-decision` — "(internal) the Windows login item asks whether to launch the gateway": `script`, `generation`, `phase` [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:214) <!-- void: only the login item of Windows asks this -->
- [x] CLI-180 `hermes gateway restart` — "Restart gateway service": `--listener-only` (bool), `--all` (bool), `--force` (bool), `-y`/`--yes`/`--interrupt` (bool), `--when-idle` (bool), `--detach` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:221) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-181 `hermes gateway status` — "Show gateway status": `--deep` (bool), `-l`/`--full` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:237)
- [x] CLI-182 `hermes gateway install` — "Install gateway as a systemd/launchd background service": `--force` (bool), `--system` (bool), `--run-as-user`, `--start-now` (bool), `--no-start-now` (bool-off), `--start-on-login` (bool), `--no-start-on-login` (bool-off), `--if-missing` (bool), `--force-unit-path` (bool), `--elevated-handoff` (bool; hidden), `--decline` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:245) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood)
- [x] CLI-183 `hermes gateway uninstall` — "Uninstall gateway service": `--decline` (bool), `--keep-running` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:269) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-184 `hermes gateway list` — "List all profiles and their gateway status" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:279) — same output as upstream, compared in the real program: `gateway list`
- [x] CLI-185 `hermes gateway setup` — "Configure messaging platforms" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:281) — same tests
- [x] CLI-186 `hermes gateway migrate-legacy` — "Remove legacy hermes.service units from pre-rename installs": `--dry-run` (bool), `-y`/`--yes` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:283)
- [x] CLI-187 `hermes gateway migrate` — "Consolidate profile gateways or preview a backend migration": `--multiplex` (bool; hidden), `--dry-run` (bool), `-y`/`--yes` (bool), `--backends` (bool), `--json` (bool; hidden), `--apply` (bool), `--restore` (bool), `--status` (bool), `--force-interrupt` (bool; hidden), `--expect` TOKEN (hidden), `--detach` (bool; hidden), `--detached-run` (bool; hidden), `--detached-ack` (hidden) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:293) — test `CLI-171 to CLI-187 every word of hermes gateway is understood, and under the name its handler asks for` (packages/ops/gateway_flags_tests.blood); the move of a backend itself is OPS-547
- [ ] CLI-188 `hermes gateway enroll` — "Enroll this gateway with a relay connector (writes relay auth creds to .env)": `--token`, `--connector-url`, `--gateway-id`, `--wake-url` [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gateway.py:319) <!-- void: the relay connector is a service of Nous Research (D11) -->
- [x] CLI-189 `hermes proxy` — "Local OpenAI-compatible proxy to OAuth providers" (hermes_cli/subcommands/gateway.py:348) — test `the proxy says who is logged in, wants a login, a free port and a key only its owner can read`
- [x] CLI-190 `hermes proxy start` — "Run the proxy in the foreground": `--provider` (default 'nous'), `--host`, `--port` (type int) (hermes_cli/subcommands/gateway.py:356) — test `the proxy says who is logged in, wants a login, a free port and a key only its owner can read`
- [x] CLI-191 `hermes proxy status` — "Show which proxy upstreams are ready" (hermes_cli/subcommands/gateway.py:363) — test `the proxy says who is logged in, wants a login, a free port and a key only its owner can read`
- [x] CLI-192 `hermes proxy providers` — "List available proxy upstream providers" (hermes_cli/subcommands/gateway.py:364) — test `the proxy says who is logged in, wants a login, a free port and a key only its owner can read`
- [x] CLI-193 `hermes lsp status` — "Show LSP service status": `--json` (bool) (agent/lsp/cli.py:16) — same output as the original on the same steps, run side by side on 2027-01-01 (`--json`: the same data)
- [x] CLI-194 `hermes lsp list` — "List supported language servers": `--installed-only` (bool) (agent/lsp/cli.py:19) — same output as upstream, compared in the real program: `lsp status`, `lsp list`; test `lsp status and list print upstream's table`
- [x] CLI-195 `hermes lsp install` — "Install a server binary": `server` (agent/lsp/cli.py:22) — test `lsp install runs the one pinned installer and links what it made`
- [x] CLI-196 `hermes lsp install-all` — "Install every server with a known auto-install recipe": `--include-manual` (bool) (agent/lsp/cli.py:24) — tests `lsp install runs the one pinned installer and links what it made` (packages/lsp) and `CLI-195 CLI-196 …` (app/features_lsp.blood): the program now runs the installer of the package, whose scripts see no key
- [x] CLI-197 `hermes lsp restart` — "Tear down running LSP clients (next edit re-spawns)" (agent/lsp/cli.py:27) — same output as the original, run side by side
- [x] CLI-198 `hermes lsp which` — "Print binary path for a server": `server` (agent/lsp/cli.py:28) — same output as upstream, compared in the real program: `lsp which pyright`
- [x] CLI-199 `hermes setup` — "Interactive setup wizard": `section` (choices ['model', 'tts', 'terminal', 'gateway', 'tools', 'telemetry', 'agent']; nargs '?'), `--non-interactive` (bool), `--reset` (bool), `--reconfigure` (bool), `--quick` (bool), `--portal` (bool) (hermes_cli/subcommands/setup.py:10) — `packages/cli/setup_tests` "the three ways of a first setup, and the full wizard of an install that is there" (`--reconfigure`), `setup_quick.blood` "quick setup asks for the picked keys only, …", `cli_tests` "setup handles agent limits, refuses telemetry and managed homes, and resets with a copy"; `--portal` is D12
- [x] CLI-200 `hermes whatsapp` — "Set up WhatsApp integration": `--passkey-browser` EXECUTABLE (hermes_cli/subcommands/whatsapp.py:10) — hermes.platforms.whatsapp test `pairing hands the browser for a passkey to the bridge, and only when one is named`; the bridge runs on the user's terminal, because it asks there whether the codes match
- [x] CLI-201 `hermes whatsapp-cloud` — "Set up WhatsApp Business Cloud API integration" (hermes_cli/subcommands/whatsapp.py:20) — same file
- [x] CLI-202 `hermes slack` — "Slack integration helpers (manifest generation, etc.)" (hermes_cli/subcommands/slack.py:10) — test `the Slack manifest names the commands and is written on request`
- [x] CLI-203 `hermes slack manifest` — "Print or write a Slack app manifest with the most-used gateway commands registered as native slashes (/btw, /stop, /model, ...)": `--write` PATH (nargs '?'), `--name`, `--description`, `--long-description` TEXT, `--long-description-file` PATH, `--slashes-only` (bool), `--no-assistant` (bool), `--agent-view` (bool) (hermes_cli/subcommands/slack.py:14) — test `the Slack manifest names the commands and is written on request`
- [x] CLI-204 `hermes send` — "Send a message to a configured platform (scripts, cron jobs, CI). Exit 0 ok, 1 delivery error, 2 usage error": `-t`/`--to` TARGET, `message` (nargs ?), `-f`/`--file` PATH, `-s`/`--subject` LINE, `--mention` PHONE_OR_JID (repeatable), `-l`/`--list` (bool), `-q`/`--quiet` (bool), `--json` (bool) (hermes_cli/send_cmd.py:275) (tests `send checks its target and body before anything leaves`, `send reports in words, in JSON or not at all`; `--mention` and IRC are not ported yet) — `packages/cli/send_tests`, `app/send_tests`; IRC without a running gateway says it is not ported yet (packages/platforms)
- [x] CLI-205 `hermes login`: `--provider`, `--portal-url`, `--inference-url`, `--client-id`, `--scope`, `--no-browser` (bool), `--timeout` (type float; default 15.0), `--ca-bundle`, `--insecure` (bool) (hermes_cli/subcommands/login.py:19) — same output as the original (the command was removed there too), side by side on 2026-12-31
- [x] CLI-206 `hermes logout` — "Clear authentication for an inference provider": `--provider` (choices ['nous', 'openai-codex', 'xai-oauth']) (hermes_cli/subcommands/logout.py:10) — same output as upstream, compared in the real program: `logout`; test `logout clears only the selected account and resets its selected route`
- [x] CLI-207 `hermes auth` — "Manage pooled provider credentials" (hermes_cli/subcommands/auth.py:10) — same output as the original, side by side on 2026-12-31; its subcommands are rows of their own
- [x] CLI-208 `hermes auth add` — "Add a pooled credential": `provider`, `--type` (choices ['oauth', 'api-key', 'api_key']), `--label`, `--priority` (type int), `--api-key`, `--portal-url`, `--inference-url`, `--client-id`, `--scope`, `--no-browser` (bool), `--browser` (bool), `--force-consent` (bool), `--timeout` (type float), `--insecure` (bool), `--ca-bundle` (hermes_cli/subcommands/auth.py:12)
- [x] CLI-209 `hermes auth list` — "List pooled credentials": `provider` (nargs '?') (hermes_cli/subcommands/auth.py:42)
- [x] CLI-210 `hermes auth remove` — "Remove a pooled credential by index, id, or label": `provider`, `target` (hermes_cli/subcommands/auth.py:44)
- [x] CLI-211 `hermes auth reset` — "Clear exhaustion status for a provider's credentials (all, or one target)": `provider`, `target` (nargs '?') (hermes_cli/subcommands/auth.py:48) — same output as upstream, compared in the real program: `auth reset`, `auth status`
- [x] CLI-212 `hermes auth priority` — "Move a pooled credential to a priority (0 = tried first under fill_first)": `provider`, `target`, `priority` (type int) (hermes_cli/subcommands/auth.py:54)
- [x] CLI-213 `hermes auth refresh` — "Refresh a pooled OAuth credential's tokens and clear its cooldown": `provider`, `target` (nargs '?') (hermes_cli/subcommands/auth.py:59) — test `auth refresh renews one login by its label and says what is dead`
- [x] CLI-214 `hermes auth status` — "Show auth status for a provider": `provider` (hermes_cli/subcommands/auth.py:65) — same output as upstream, compared in the real program: `auth reset`, `auth status`
- [x] CLI-215 `hermes auth logout` — "Log out a provider and clear stored auth state": `provider`, `--sub` (hermes_cli/subcommands/auth.py:67) — test `logout clears only the selected account and resets its selected route`
- [x] CLI-216 `hermes auth disconnect` — "Revoke provider account access and clear local credentials": `provider`, `--sub` (hermes_cli/subcommands/auth.py:71) — same output as the original on the same steps, run side by side on 2027-01-01
- [ ] CLI-217 `hermes auth upgrade` — "Sign in with a Nous account, keeping your connectors": `--no-browser` (bool), `--timeout` (type float) (hermes_cli/subcommands/auth.py:75) <!-- void: signs in with a Nous account (D12) -->
- [x] CLI-218 `hermes status` — "Show status of all components": `--full`/`--all` (bool), `--deep` (bool) (hermes_cli/subcommands/status.py:10) — test `command lines print what upstream prints and end with its codes` and `manual gateway status requires the locked live process, matching home, command and start time`
- [x] CLI-219 `hermes pause` — "Emergency stop: pause cron/kanban dispatch and new gateway turns": `--reason` (hermes_cli/subcommands/pause.py:46) — test `pause writes the stop file with its reason, resume removes it, and both say when nothing changed`
- [x] CLI-220 `hermes resume` — "Lift the emergency stop set by `hermes pause`" (hermes_cli/subcommands/pause.py:57) — test `pause writes the stop file with its reason, resume removes it, and both say when nothing changed`
- [x] CLI-221 `hermes cron` — "Cron job management": `--accept-hooks` (bool) (hermes_cli/subcommands/cron.py:45) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-222 `hermes cron list` — "List scheduled jobs": `--all` (bool) (hermes_cli/subcommands/cron.py:49) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-223 `hermes cron create` (aliases add) — "Create a scheduled job": `schedule`, `prompt` (nargs '?'), `--name`, `--deliver`, `--failure-deliver`, `--repeat` (type int), `--skill` (repeatable), `--script`, `--no-agent` (bool), `--monitor-script`, `--monitor-url`, `--workdir`, `--model`, `--pin` (bool), `--provider`, `--reasoning-effort`, `--interpreter`, `--timezone`, `--grace-minutes`, `--jitter-seconds`, `--continuity` (const), `--paused` (bool), `--paused-reason` (hermes_cli/subcommands/cron.py:52) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-224 `hermes cron edit` — "Edit an existing scheduled job": `job_id`, `--schedule`, `--prompt`, `--name`, `--deliver`, `--failure-deliver`, `--repeat` (type int), `--skill` (repeatable), `--add-skill` (repeatable), `--remove-skill` (repeatable), `--clear-skills` (bool), `--script`, `--no-agent` (const), `--agent` (const), `--continuity` (const), `--no-continuity` (const), `--monitor-script`, `--monitor-url`, `--workdir`, `--model`, `--pin` (bool), `--unpin` (bool-off), `--provider`, `--reasoning-effort`, `--interpreter`, `--timezone`, `--grace-minutes`, `--jitter-seconds` (hermes_cli/subcommands/cron.py:138) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-225 `hermes cron pause` — "Pause a scheduled job": `job_id` (hermes_cli/subcommands/cron.py:209) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-226 `hermes cron resume` — "Resume a paused job": `job_id`, `--at`, `--run-now` (bool) (hermes_cli/subcommands/cron.py:212) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-227 `hermes cron run` — "Request a real run now, including delivery": `job_id`, `--accept-hooks` (bool) (hermes_cli/subcommands/cron.py:217) — `packages/cron/report_tests` "STA-330 cron run runs the job now and says how it went", wired in `app/features_cron.blood`; compared with upstream (STA-330)
- [x] CLI-228 `hermes cron cancel` — "Stop a job's live run (its schedule is untouched)": `job_id`, `--reason` (hermes_cli/subcommands/cron.py:221) — test `cron runs, incidents and notepad show what is recorded`
- [x] CLI-229 `hermes cron remove` (aliases rm, delete) — "Remove a scheduled job": `job_id` (hermes_cli/subcommands/cron.py:227) — test `cron create, list, edit, pause, resume, run and remove say what upstream says`
- [x] CLI-230 `hermes cron status` — "Check if cron scheduler is running" (hermes_cli/subcommands/cron.py:232) — test `cron list, status and doctor name a job nobody fires, a failed run and a missing script`
- [x] CLI-231 `hermes cron runs` (aliases history) — "Show durable execution attempts": `job_id` (nargs '?'), `--limit` (type int; default 20) (hermes_cli/subcommands/cron.py:234) — test `cron runs, incidents and notepad show what is recorded`
- [x] CLI-232 `hermes cron incidents` — "List or acknowledge durable cron failure incidents": `--state` (choices ['detected', 'alerted', 'resolved', 'closed']), `incident_action` (choices ['list', 'ack']; nargs '?'; default 'list'), `incident_id` (nargs '?') (hermes_cli/subcommands/cron.py:240) — test `cron runs, incidents and notepad show what is recorded`
- [x] CLI-233 `hermes cron notepad` — "Read/write a job's durable notepad (persistent KV across runs)": `job_id`, `notepad_action` (choices ['get', 'set', 'delete', 'list']; nargs '?'; default 'list'), `key` (nargs '?'), `value` (nargs '?') (hermes_cli/subcommands/cron.py:250) — test `cron runs, incidents and notepad show what is recorded`
- [x] CLI-234 `hermes cron doctor` — "Check scheduled jobs for common health issues" (hermes_cli/subcommands/cron.py:259) — test `cron list, status and doctor name a job nobody fires, a failed run and a missing script`
- [x] CLI-235 `hermes cron tick` — "Run due jobs once and exit": `--accept-hooks` (bool) (hermes_cli/subcommands/cron.py:261) — `packages/cron/ops_tests` "STA-302 headless tick refuses agent jobs without a gateway while running script jobs", wired in `app/features_cron.blood`; compared with upstream (STA-302)
- [x] CLI-236 `hermes webhook` — "Manage dynamic webhook subscriptions" (hermes_cli/subcommands/webhook.py:10)
- [x] CLI-237 `hermes webhook subscribe` (aliases add) — "Create a webhook subscription": `name`, `--prompt` (default ''), `--events` (default ''), `--description` (default ''), `--skills` (default ''), `--deliver` (default 'log'), `--deliver-chat-id` (default ''), `--secret` (default ''), `--signature` (choices ['generic', 'github', 'gitlab', 'linear']), `--route-profile` PROFILE, `--deliver-only` (bool), `--mirror-to-session` (bool), `--script` (default ''), `--cron-job` (default ''), `--batch-window` SECONDS (type float), `--batch-max` EVENTS (type int) (hermes_cli/subcommands/webhook.py:16)
- [x] CLI-238 `hermes webhook list` (aliases ls) — "List all dynamic subscriptions" (hermes_cli/subcommands/webhook.py:71)
- [x] CLI-239 `hermes webhook remove` (aliases rm) — "Remove a subscription": `name` (hermes_cli/subcommands/webhook.py:73)
- [x] CLI-240 `hermes webhook test` — "Send a test POST to a webhook route": `name`, `--payload` (default '') (hermes_cli/subcommands/webhook.py:76)
- [x] CLI-241 `hermes peer` — "Bot-to-bot DMs across machines (peer Hermes gateways)" (hermes_cli/subcommands/peer.py:493) — test `peer add, list, and remove validate names and urls and store keys in .env`
- [x] CLI-242 `hermes peer add` (aliases set) — "Register (or update) a peer gateway": `name`, `--url` (required), `--key` (default ''), `--note` (default '') (hermes_cli/subcommands/peer.py:516) — test `peer add, list, and remove validate names and urls and store keys in .env`
- [x] CLI-243 `hermes peer list` (aliases ls) — "List registered peers" (hermes_cli/subcommands/peer.py:522) — test `peer add, list, and remove validate names and urls and store keys in .env`
- [x] CLI-244 `hermes peer remove` (aliases rm) — "Remove a peer": `name` (hermes_cli/subcommands/peer.py:524) — test `peer add, list, and remove validate names and urls and store keys in .env`
- [ ] CLI-245 `hermes portal` — "Set up Nous Portal (login, model pick, Tool Gateway); see also `portal info`" (hermes_cli/portal_cli.py:178) <!-- void: Nous Portal sign-in needs their own OAuth client (D12); the command says what to use instead -->
- [x] CLI-246 `hermes kanban init` — "Create kanban.db if missing (idempotent)" (hermes_cli/kanban_parser.py:149) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-247 `hermes kanban boards` — "Manage kanban boards (one board per project / workstream)" (hermes_cli/kanban_parser.py:150) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-248 `hermes kanban create` — "Create a new task": `title`, `--body`, `--body-file`, `--assignee`, `--parent` (repeatable), `--workspace`, `--branch`, `--project`, `--tenant`, `--priority` (type int; default 0), `--triage` (bool), `--idempotency-key`, `--max-runtime`, `--created-by` (default 'user'), `--skill` (repeatable), `--max-retries` (type int), `--model`, `--provider`, `--completion-contract`, `--goal` (bool), `--goal-max-turns` (type int), `--initial-status` (choices sorted(VALID_INITIAL_STATUSES); default 'running'), `--json` (bool) (hermes_cli/kanban_parser.py:158) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-249 `hermes kanban swarm` — "Create a Kanban Swarm v1 graph (parallel workers → verifier → synthesizer)": `goal`, `--worker` (repeatable), `--verifier` (required), `--synthesizer` (required), `--tenant`, `--priority` (type int; default 0), `--created-by`, `--idempotency-key`, `--json` (bool) (hermes_cli/kanban_parser.py:220) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-250 `hermes kanban list` (aliases ls) — "List tasks": `--mine` (bool), `--assignee`, `--status` (choices sorted(VALID_STATUSES)), `--tenant`, `--session`, `--archived` (bool), `--json` (bool), `--sort` (choices sorted(VALID_SORT_ORDERS.keys())), `--workflow-template-id`, `--step-key` (hermes_cli/kanban_parser.py:232) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-251 `hermes kanban show` — "Show a task with comments + events": `task_id`, `--json` (bool), `--state-type` (choices status|outcome), `--state-name` (hermes_cli/kanban_parser.py:247) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-252 `hermes kanban assign` — "Assign or reassign a task": `task_id`, `profile` (hermes_cli/kanban_parser.py:249) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-253 `hermes kanban set-model` — "Set or clear a task's model/provider override (takes effect on the next dispatch)": `task_id`, `model` (nargs '?'), `--provider` (hermes_cli/kanban_parser.py:251) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-254 `hermes kanban reclaim` — "Release an active worker claim on a running task": `task_id`, `--reason` (hermes_cli/kanban_parser.py:258) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-255 `hermes kanban reassign` — "Reassign a task to a different profile, optionally reclaiming first": `task_id`, `profile`, `--reclaim` (bool), `--reason` (hermes_cli/kanban_parser.py:259) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-256 `hermes kanban diagnostics` (aliases diag) — "List active diagnostics on the current board": `--severity` (choices ['warning', 'error', 'critical']), `--task`, `--json` (bool) (hermes_cli/kanban_parser.py:266) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-257 `hermes kanban link` — "Add a parent->child dependency": `parent_id`, `child_id` (hermes_cli/kanban_parser.py:272) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-258 `hermes kanban unlink` — "Remove a parent->child dependency": `parent_id`, `child_id` (hermes_cli/kanban_parser.py:273) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-259 `hermes kanban claim` — "Atomically claim a ready task (prints resolved workspace path)": `task_id`, `--ttl` (type int; default DEFAULT_CLAIM_TTL_SECONDS) (hermes_cli/kanban_parser.py:274) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-260 `hermes kanban comment` — "Append a comment": `task_id`, `text` (nargs '+'), `--author`, `--max-len` (type int) (hermes_cli/kanban_parser.py:278) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-261 `hermes kanban attach` — "Attach a local file to a task": `task_id`, `path`, `--content-type`, `--name`, `--author` (hermes_cli/kanban_parser.py:284) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-262 `hermes kanban attachments` — "List a task's attachments": `task_id`, `--json` (bool) (hermes_cli/kanban_parser.py:291) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-263 `hermes kanban attach-rm` — "Delete an attachment by id": `attachment_id` (type int) (hermes_cli/kanban_parser.py:292) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-264 `hermes kanban complete` — "Mark one or more tasks done": `task_ids` (nargs '+'), `--result`, `--summary`, `--metadata`, `--force` (bool) (hermes_cli/kanban_parser.py:293) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-265 `hermes kanban edit` — "Edit task fields or recovery fields on an already-completed task": `task_id`, `--title`, `--body`, `--priority` (type int), `--result`, `--summary`, `--metadata` (hermes_cli/kanban_parser.py:305) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-266 `hermes kanban block` — "Mark one or more tasks blocked": `task_id`, `reason` (nargs '*'), `--ids` (nargs +; extra task ids), `--kind` (choices sorted(VALID_BLOCK_KINDS)) (hermes_cli/kanban_parser.py:313) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-267 `hermes kanban schedule` — "Park one or more tasks in Scheduled (waiting on time, not human input)": `task_id`, `reason` (nargs '*'), `--until`, `--ids` (nargs +; extra task ids) (hermes_cli/kanban_parser.py:324) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-268 `hermes kanban unblock` — "Return blocked/scheduled tasks to ready, or todo while parents remain open": `--reason`, `task_ids` (nargs '+') (hermes_cli/kanban_parser.py:332) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-269 `hermes kanban request-review` — "Move a task to 'review' (implementation done, awaiting review) — NOT a block": `task_id`, `--summary`, `--reviewer`, `--metadata`, `--force` (bool) (hermes_cli/kanban_parser.py:336) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-270 `hermes kanban request-changes` — "Reviewer verdict: return the active review run to its implementer": `task_id`, `reason` (nargs '+') (hermes_cli/kanban_parser.py:345) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word), the routing back: test `CLI edits pending cards, routes review changes, and clears model overrides`
- [x] CLI-271 `hermes kanban reopen-review` — "Send one or more review tasks back for changes (review -> ready/todo)": `task_ids` (nargs '+'), `--reason` (hermes_cli/kanban_parser.py:347) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-272 `hermes kanban promote` — "Manually move one or more todo/blocked tasks to ready (recovery path)": `task_id`, `reason` (nargs '*'), `--ids` (nargs +; extra task ids), `--dry-run` (bool), `--json` (bool) (hermes_cli/kanban_parser.py:351) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-273 `hermes kanban archive` — "Archive one or more tasks": `task_ids` (nargs '*'), `--rm` (nargs '+') (hermes_cli/kanban_parser.py:358) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-274 `hermes kanban tail` — "Follow a task's event stream": `task_id`, `--interval` (type float; default 1.0) (hermes_cli/kanban_parser.py:363) — an unknown card: same output as the original on the same steps, run side by side on 2027-01-01; the stream: test `named boards use distinct queues, CLI claim, comment, complete, tail and rotate logs`
- [x] CLI-275 `hermes kanban dispatch` — "One dispatcher pass: reclaim stale, promote ready, spawn workers": `--dry-run` (bool), `--max` (type int), `--failure-limit` (type int; default DEFAULT_FAILURE_LIMIT), `--json` (bool) (hermes_cli/kanban_parser.py:364) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-276 `hermes kanban daemon` — "DEPRECATED — dispatcher now runs in the gateway. Use `hermes gateway start`.": `--interval` (type float; default 60.0), `--max` (type int), `--failure-limit` (type int; default DEFAULT_FAILURE_LIMIT), `--pidfile`, `--verbose`/`-v` (bool), `--force` (bool) (hermes_cli/kanban_parser.py:372) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word); exit 2 through the program: app/features_kanban.blood
- [x] CLI-277 `hermes kanban watch` — "Live-stream task_events to the terminal (Ctrl+C to exit)": `--assignee`, `--tenant`, `--kinds`, `--interval` (type float; default 0.5) (hermes_cli/kanban_parser.py:382) — test `watching shows what happens from now on, for one kind, one worker or one tenant`
- [x] CLI-278 `hermes kanban stats` — "Per-status + per-assignee counts + oldest-ready age": `--json` (bool) (hermes_cli/kanban_parser.py:389) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-279 `hermes kanban notify-subscribe` — "Subscribe a gateway source to a task's terminal events (used by /kanban subscribe in the gateway adapter)": `task_id`, `--platform` (required), `--chat-id` (required), `--thread-id`, `--user-id`, `--user-id-alt`, `--chat-type` (choices ('dm', 'group', 'channel', 'thread')), `--parent-chat-id`, `--guild-id`, `--notifier-profile`, `--delivery-mode` (choices NOTIFY_DELIVERY_MODES) (hermes_cli/kanban_parser.py:390) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-280 `hermes kanban notify-list` — "List notification subscriptions (optionally for a single task)": `task_id` (nargs '?'), `--json` (bool) (hermes_cli/kanban_parser.py:414) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-281 `hermes kanban notify-unsubscribe` — "Remove a gateway subscription from a task": `task_id`, `--platform` (required), `--chat-id` (required), `--thread-id` (hermes_cli/kanban_parser.py:416) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-282 `hermes kanban log` — "Print the worker log for a task (from <kanban-root>/kanban/logs/)": `task_id`, `--tail` (type int) (hermes_cli/kanban_parser.py:417) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-283 `hermes kanban runs` — "Show attempt history for a task (one row per run: profile, outcome, elapsed, summary)": `task_id`, `--json` (bool), `--state-type` (choices status|outcome), `--state-name` (hermes_cli/kanban_parser.py:419) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-284 `hermes kanban heartbeat` — "Emit a heartbeat event for a running task (worker liveness signal)": `task_id`, `--note` (hermes_cli/kanban_parser.py:421) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-285 `hermes kanban assignees` — "List known profiles + per-profile task counts (union of ~/.hermes/profiles/ and current assignees on the board)": `--json` (bool) (hermes_cli/kanban_parser.py:425) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-286 `hermes kanban context` — "Print the full context a worker sees for a task (title + body + parent results + comments).": `task_id` (hermes_cli/kanban_parser.py:427) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-287 `hermes kanban specify` — "Flesh out a triage-column task into a concrete spec (title + body) and promote it to todo. Uses the auxiliary LLM configured under auxiliary.triage_specifier.": `task_id` (nargs ?), `--all` (bool), `--tenant`, `--author`, `--json` (bool) (hermes_cli/kanban_parser.py:429) — no card and an unknown card: same output as the original on the same steps, run side by side on 2027-01-01; the model's part: packages/kanban/triage_tests.blood
- [x] CLI-288 `hermes kanban decompose` — "Decompose a triage-column task into a graph of child tasks routed to specialist profiles by description. Falls back to specify-style single-task promotion when the task doesn't benefit from fan-out. U": `task_id` (nargs ?), `--all` (bool), `--tenant`, `--author`, `--json` (bool) (hermes_cli/kanban_parser.py:433) — an unknown card: same output as the original on the same steps, run side by side on 2027-01-01; the model's part: packages/kanban/triage_tests.blood
- [x] CLI-289 `hermes kanban gc` — "Garbage-collect archived-task workspaces, old events, and old logs": `--event-retention-days` (type _nonnegative_int; default 30), `--log-retention-days` (type _nonnegative_int; default 30) (hermes_cli/kanban_parser.py:438) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word); wrong days: test `a name that means more than its command is kept, and days are refused before anything is swept`
- [x] CLI-290 `hermes kanban repair` — "Check kanban.db integrity and auto-repair index-only corruption": `--json` (bool) (hermes_cli/kanban_parser.py:444) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-291 `hermes kanban boards list` (aliases ls) — "List all boards with task counts": `--json` (bool), `--all` (bool) (hermes_cli/kanban_parser.py:96) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-292 `hermes kanban boards create` (aliases new) — "Create a new board": `slug`, `--name`, `--description`, `--icon`, `--color`, `--switch` (bool), `--default-workdir` (hermes_cli/kanban_parser.py:100) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-293 `hermes kanban boards rm` (aliases remove, delete) — "Archive (default) or delete a board": `slug`, `--delete` (bool) (hermes_cli/kanban_parser.py:109) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word); `delete`: app/features_kanban.blood
- [x] CLI-294 `hermes kanban boards switch` (aliases use) — "Set the active board for subsequent CLI calls": `slug` (hermes_cli/kanban_parser.py:115) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-295 `hermes kanban boards show` (aliases current) — "Print the currently-active board slug" (hermes_cli/kanban_parser.py:116) — test `every recorded command answers on both streams and ends as the original did` (181 answers of the original on the same board, word for word)
- [x] CLI-296 `hermes kanban boards rename` — "Change a board's human-readable display name (slug is immutable)": `slug`, `name` (hermes_cli/kanban_parser.py:117) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-297 `hermes kanban boards set-default-workdir` — "Set the default workspace path for tasks on a board": `slug`, `path` (nargs '?') (hermes_cli/kanban_parser.py:119) — same output as the original on the same steps, run side by side on 2027-01-01; without a path it clears the directory, as the help of the original says and its command does not
- [x] CLI-298 `hermes kanban boards export` — "Export a board to a portable .tar.gz archive": `slug` (nargs '?'), `-o`/`--output`, `--no-attachments` (bool), `--include-logs` (bool), `--json` (bool) (hermes_cli/kanban_parser.py:123) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-299 `hermes kanban boards import` — "Import a board archive as a new board": `archive`, `--as`, `--switch` (bool), `--json` (bool) (hermes_cli/kanban_parser.py:135) — same output as the original on the same steps, run side by side on 2027-01-01
- [x] CLI-300 `hermes kanban` — "Multi-profile collaboration board (tasks, links, comments)": `--board` <slug> (hermes_cli/kanban_parser.py:461) — prints its usage, test `a bare command group prints its help and keeps upstream's exit code`
- [x] CLI-301 `hermes project` — "Manage projects (named, multi-folder workspaces)" (hermes_cli/projects_cmd.py:14) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-302 `hermes project create` — "Create a new project": `name`, `folders` (nargs '*'), `--slug`, `--primary` PATH, `--board` SLUG, `--use` (bool) (hermes_cli/projects_cmd.py:25) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-303 `hermes project list` (aliases ls) — "List projects": `--all` (bool) (hermes_cli/projects_cmd.py:34) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-304 `hermes project use` — "Set the active project": `project` (nargs '?') (hermes_cli/projects_cmd.py:50) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-305 `hermes project show` — "project show": `project` (hermes_cli/projects_cmd.py:42) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-306 `hermes project add-folder` — "project add-folder": `project`, `path`, `--label`, `--primary` (bool) (hermes_cli/projects_cmd.py:43) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-307 `hermes project remove-folder` — "project remove-folder": `project`, `path` (hermes_cli/projects_cmd.py:47) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-308 `hermes project rename` — "project rename": `project`, `name` (hermes_cli/projects_cmd.py:48) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-309 `hermes project set-primary` — "project set-primary": `project`, `path` (hermes_cli/projects_cmd.py:49) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-310 `hermes project archive` — "project archive": `project` (hermes_cli/projects_cmd.py:52) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-311 `hermes project restore` — "project restore": `project` (hermes_cli/projects_cmd.py:53) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-312 `hermes project bind-board` — "project bind-board": `project`, `board` (nargs ?) (hermes_cli/projects_cmd.py:54) — same output as the original on the same steps, run side by side on 2026-12-31; test `project commands keep one store per host and one active project per profile`
- [x] CLI-313 `hermes hooks` — "Inspect and manage shell-script hooks" (hermes_cli/subcommands/hooks.py:10) — test `hooks list and doctor show consent, name what changed and run only approved scripts; revoke takes consent back`, wording compared with the original
- [x] CLI-314 `hermes hooks list` (aliases ls) — "List configured hooks with matcher, timeout, and consent status" (hermes_cli/subcommands/hooks.py:17) — test `hooks list and doctor show consent, name what changed and run only approved scripts; revoke takes consent back`, wording compared with the original
- [x] CLI-315 `hermes hooks test` — "Fire every hook matching <event> against a synthetic payload": `event`, `--for-tool`, `--payload-file` (hermes_cli/subcommands/hooks.py:21)
- [x] CLI-316 `hermes hooks revoke` (aliases remove, rm) — "Remove a command's allowlist entries (a running gateway drops it within about 30 seconds)": `command` (hermes_cli/subcommands/hooks.py:34) — test `hooks list and doctor show consent, name what changed and run only approved scripts; revoke takes consent back`, wording compared with the original
- [x] CLI-317 `hermes hooks doctor` — "Check each configured hook: exec bit, allowlist, script changed since approval, JSON validity, and synthetic run timing" (hermes_cli/subcommands/hooks.py:40) — test `hooks list and doctor show consent, name what changed and run only approved scripts; revoke takes consent back`, wording compared with the original
- [x] CLI-318 `hermes doctor` — "Check configuration and dependencies": `--fix` (bool), `--live` (bool), `--ack` ADVISORY_ID (hermes_cli/subcommands/doctor.py:10)
- [x] CLI-319 `hermes verify` — "Detect a project's run recipe and smoke-test it": `path` (nargs '?'), `--detect-only` (bool), `--save` (bool), `--skip-start` (bool), `--phase` (repeatable; choices ['bootstrap', 'build', 'test', 'start']), `--port` (type int), `--timeout` (type float; default DEFAULT_PHASE_TIMEOUT), `--ready-timeout` (type float; default DEFAULT_READY_TIMEOUT), `--json` (bool) (hermes_cli/subcommands/verify.py:21) — tests `hermes verify finds the recipe, runs it, says what happened and leaves the evidence`, `the steps run in order in the project's folder, and the first failure ends them`, `the project is started, asked until it answers, and ended`
- [x] CLI-320 `hermes security` — "Supply-chain audit (OSV.dev) for venv, plugins, and MCP servers" (hermes_cli/subcommands/security.py:12) — tests `only exact pins of plugins and servers are asked about`, `the audit names holes and its exit code follows the limit`
- [x] CLI-321 `hermes security audit` — "Run a one-shot supply-chain audit": `--json` (bool), `--fail-on` (choices ['low', 'moderate', 'high', 'critical']; default 'critical'), `--skip-venv` (bool), `--skip-plugins` (bool), `--skip-mcp` (bool) (hermes_cli/subcommands/security.py:21) — tests `only exact pins of plugins and servers are asked about`, `the audit names holes and its exit code follows the limit`
- [x] CLI-322 `hermes approvals` — "Approval-prompt tools (mine history into allowlist proposals)" (hermes_cli/subcommands/approvals.py:13)
- [x] CLI-323 `hermes approvals suggest` — "Propose command_allowlist entries from past approvals": `--apply` N[,M...], `--json` (bool), `--days` (type int; default 90), `--min-count` (type int; default 2), `--limit` (type int; default 20), `--db` (hermes_cli/subcommands/approvals.py:22) — packages/ops/suggest.blood tests (the cases of tests/hermes_cli/test_approvals_suggest.py)
- [x] CLI-324 `hermes approvals test` — "Dry-run the approval verdict for a command (never executes it)": `--env-type` (default 'local'), `--json` (bool), `--tool` NAME, `--args` JSON, `command_words` command (nargs REMAINDER) (hermes_cli/subcommands/approvals.py:46) — same output as upstream, compared in the real program: `approvals test "rm -rf /tmp/x"`, `approvals test "ls"`; test `approvals test reads the user's rules, names every form it tried and gives the exit code`
- [x] CLI-325 `hermes dump` — "Dump setup summary for support/debugging": `--show-keys` (bool) (hermes_cli/subcommands/dump.py:10)
- [x] CLI-326 `hermes debug` — "Debug tools — upload logs and system info for support" (hermes_cli/subcommands/debug.py:11) — tests `the local report shows the logs without keys and sends nothing`, `pastes are deleted on request and once their time is over`
- [x] CLI-327 `hermes debug share` — "Upload an allowlisted debug summary to a public paste (full logs: --nous)": `--lines` (type int; default 200), `--expire` (type int; default 1), `--local` (bool), `-y`/`--yes` (bool), `--no-redact` (bool), `--nous` (bool) (hermes_cli/subcommands/debug.py:30) (`--local`, a failed upload and deletion are tested, `--nous` is not) — `packages/ops/debug_tests`; `--nous` uploads to a service of Nous Research (D11) and says so
- [x] CLI-328 `hermes debug delete` — "Delete a paste uploaded by 'hermes debug share'": `urls` (nargs '*'; default []) (hermes_cli/subcommands/debug.py:61) — tests `the local report shows the logs without keys and sends nothing`, `pastes are deleted on request and once their time is over`
- [x] CLI-329 `hermes backup` — "Back up Hermes home directory to a zip file": `-o`/`--output`, `-q`/`--quick` (bool), `-l`/`--label`, `-k`/`--keep` N (type _non_negative_keep; default 3), `--routines-paused` (bool) (hermes_cli/subcommands/backup.py:18) (all but the restore line and the limit of 20 snapshots of `--quick`) — tests `backup and restore preserve secrets, retain the original and pause routines on request`, `older backups beyond the kept number go, other files stay; paused routines only in the archive`, `a chat lists, makes and prunes snapshots, and import puts one back`
- [x] CLI-330 `hermes checkpoints` — "Inspect / prune / clear ~/.hermes/checkpoints/" (hermes_cli/subcommands/checkpoints.py:8) — run in the real program: bare `checkpoints` prints the status
- [x] CLI-331 `hermes checkpoints status` — "Show total size, project count, and per-project breakdown": `--limit` (type int; default 20) (hermes_cli/checkpoints.py:194) — same output as the original, run side by side
- [x] CLI-332 `hermes checkpoints list` — "Alias for 'status'": `--limit` (type int; default 20) (hermes_cli/checkpoints.py:198) — same output as the original, run side by side
- [x] CLI-333 `hermes checkpoints prune` — "Delete orphan/stale checkpoints and GC the store": `--retention-days` (type int; default 7), `--max-size-mb` (type int; default 500), `--keep-orphans` (bool), `-f`/`--force` (bool) (hermes_cli/checkpoints.py:202) — tests `status cap and pruning preserve absent workspaces` and the ones of `packages/checkpoint/store_tests.blood`
- [x] CLI-334 `hermes checkpoints clear` — "Delete the entire checkpoint base (all /rollback history)": `-f`/`--force` (bool) (hermes_cli/checkpoints.py:215) — `--force`: same output as the original, run side by side
- [x] CLI-335 `hermes checkpoints clear-legacy` — "Delete only the legacy-<ts>/ archives from v1 migration": `-f`/`--force` (bool) (hermes_cli/checkpoints.py:216) — `--force`: same output as the original, run side by side
- [x] CLI-336 `hermes import` — "Restore a Hermes backup from a zip file": `zipfile`, `--force`/`-f` (bool), `--keep-host` (bool), `--messaging-off` (bool), `--routines-paused` (bool) (hermes_cli/subcommands/import_cmd.py:10) — test `backup and restore preserve secrets, retain the original and pause routines on request` (`--messaging-off` belongs to the move into the Nous cloud, D11, and says so)
- [ ] CLI-337 `hermes cloud` — "Copy this computer's agents into a Hermes Cloud machine" (hermes_cli/subcommands/cloud.py:14) <!-- void: managed cloud onboarding needs a Nous account and their own OAuth client (D11, D12); the command says so -->
- [ ] CLI-338 `hermes cloud list` — "List your Hermes Cloud agents" (hermes_cli/subcommands/cloud.py:20) <!-- void: managed cloud onboarding needs a Nous account and their own OAuth client (D11, D12); the command says so -->
- [ ] CLI-339 `hermes cloud transfer` — "Copy this computer's agents into a cloud machine, beside the agents already there": `--agent` NAME_OR_ID, `--new` NAME (nargs '?'), `--only` NAME[=NEWNAME] (repeatable), `--replace` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/cloud.py:22) <!-- void: managed cloud onboarding needs a Nous account and their own OAuth client (D11, D12); the command says so -->
- [ ] CLI-340 `hermes cloud undo` — "Undo a transfer to a cloud agent": `--agent` NAME_OR_ID (required), `--transfer` ID, `--archive`, `--yes`/`-y` (bool) (hermes_cli/subcommands/cloud.py:42) <!-- void: managed cloud onboarding needs a Nous account and their own OAuth client (D11, D12); the command says so -->
- [x] CLI-341 `hermes config` — "View and edit configuration" (hermes_cli/subcommands/config.py:12) — same output as the original but for the install path, run side by side
- [x] CLI-342 `hermes config show` — "Show current configuration" (hermes_cli/subcommands/config.py:17) — same output as the original but for the install path, run side by side
- [x] CLI-343 `hermes config edit` — "Open config file in editor" (hermes_cli/subcommands/config.py:18) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-344 `hermes config get` — "Print a resolved configuration value": `key` (nargs '?'), `--json` (bool), `--raw` (bool) (hermes_cli/subcommands/config.py:20)
- [x] CLI-345 `hermes config set` — "Set a configuration value": `key` (nargs '?'), `value` (nargs '?'), `--force` (bool) (hermes_cli/subcommands/config.py:27) — same output as upstream, compared in the real program: `config set` with a wrong type, an unknown key and `--force`
- [x] CLI-346 `hermes config unset` — "Remove a configuration value": `key` (nargs '?') (hermes_cli/subcommands/config.py:36)
- [x] CLI-347 `hermes config path` — "Print config file path" (hermes_cli/subcommands/config.py:39)
- [x] CLI-348 `hermes config env-path` — "Print .env file path" (hermes_cli/subcommands/config.py:40)
- [x] CLI-349 `hermes config check` — "Check for missing/outdated config" (hermes_cli/subcommands/config.py:41) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-350 `hermes config migrate` — "Update config with new options" (hermes_cli/subcommands/config.py:42)
- [x] CLI-351 `hermes skin` — "List, switch, and tweak skins" (hermes_cli/subcommands/skin.py:10) — same output as upstream, compared in the real program: `skin`
- [x] CLI-352 `hermes skin list` — "List available skins" (hermes_cli/subcommands/skin.py:15)
- [x] CLI-353 `hermes skin use` — "Switch the active skin": `name` (hermes_cli/subcommands/skin.py:17) — same choice and config as the original, run side by side; the answer says that chats started from now on show the skin, because a running one is not repainted
- [x] CLI-354 `hermes skin set` — "Set one color of the active skin (e.g. `skin set ui_tool '#00FFFF'`)": `key`, `value`, `--skin` (hermes_cli/subcommands/skin.py:21) — test `skin set copies a built-in skin once and refuses what is no colour`
- [x] CLI-355 `hermes console` — "Open the safe Hermes command console" (hermes_cli/subcommands/console.py:10) — hermes.server "hermes console runs its chosen commands"
- [x] CLI-356 `hermes pairing` — "Manage DM pairing codes for user authorization" (hermes_cli/subcommands/pairing.py:10) — same output as upstream, compared in the real program: `pairing`, `list`, `approve`, `revoke`, `clear-pending`; test `pairing lists, approves by request id, revokes and clears`
- [x] CLI-357 `hermes pairing list` — "Show pending + approved users" (hermes_cli/subcommands/pairing.py:15) — same output as upstream, compared in the real program: `pairing`, `list`, `approve`, `revoke`, `clear-pending`; test `pairing lists, approves by request id, revokes and clears`
- [x] CLI-358 `hermes pairing approve` — "Approve a pairing request": `platform`, `code` request-id|code (hermes_cli/subcommands/pairing.py:17) — same output as upstream, compared in the real program: `pairing`, `list`, `approve`, `revoke`, `clear-pending`; test `pairing lists, approves by request id, revokes and clears`
- [x] CLI-359 `hermes pairing revoke` — "Revoke user access": `platform`, `user_id` (hermes_cli/subcommands/pairing.py:24) — same output as upstream, compared in the real program: `pairing`, `list`, `approve`, `revoke`, `clear-pending`; test `pairing lists, approves by request id, revokes and clears`
- [x] CLI-360 `hermes pairing clear-pending` — "Clear all pending codes" (hermes_cli/subcommands/pairing.py:28) — same output as upstream, compared in the real program: `pairing`, `list`, `approve`, `revoke`, `clear-pending`; test `pairing lists, approves by request id, revokes and clears`
- [x] CLI-361 `hermes skills` — "Search, install, configure, and manage skills" (hermes_cli/subcommands/skills.py:23) — prints its usage, test `a bare command group prints its help and keeps upstream's exit code`
- [x] CLI-362 `hermes skills trust` — "Trust a project so its repo-local skills (./.hermes/skills, ./.agents/skills) load": `path` (nargs '?') (hermes_cli/subcommands/skills.py:30)
- [x] CLI-363 `hermes skills untrust` — "Revoke project-skill trust for a repo": `path` (nargs '?') (hermes_cli/subcommands/skills.py:35)
- [x] CLI-364 `hermes skills browse` — "Browse all available skills (paginated)": `--page` (type int; default 1), `--size` (type int; default 20), `--source` (choices _SOURCE_CHOICES; default 'all') (hermes_cli/subcommands/skills.py:40) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-365 `hermes skills search` — "Search skill registries": `query`, `--source` (choices _SOURCE_CHOICES; default 'all'), `--limit` (type int; default 25), `--json` (bool) (hermes_cli/subcommands/skills.py:49) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-366 `hermes skills install` — "Install a skill": `identifier`, `--category` (default ''), `--name` (default ''), `--force` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/skills.py:57)
- [x] CLI-367 `hermes skills inspect` — "Preview a skill without installing": `identifier` (hermes_cli/subcommands/skills.py:70)
- [x] CLI-368 `hermes skills list` — "List installed skills": `--source` (choices ['all', 'hub', 'builtin', 'local']; default 'all'), `--enabled-only` (bool) (hermes_cli/subcommands/skills.py:74) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-369 `hermes skills check` — "Check installed hub skills for updates": `name` (nargs '?') (hermes_cli/subcommands/skills.py:80)
- [x] CLI-370 `hermes skills update` — "Update installed hub skills": `name` (nargs '?'), `--force` (bool) (hermes_cli/subcommands/skills.py:84)
- [x] CLI-371 `hermes skills audit` — "Re-scan installed hub skills": `name` (nargs '?'), `--deep` (bool) (hermes_cli/subcommands/skills.py:90)
- [x] CLI-372 `hermes skills uninstall` — "Remove a hub-installed skill": `name`, `--yes`/`-y` (bool) (hermes_cli/subcommands/skills.py:94)
- [x] CLI-373 `hermes skills reset` — "Reset a bundled skill — clears 'user-modified' tracking so updates work again": `name`, `--restore` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/skills.py:99)
- [x] CLI-374 `hermes skills list-modified` — "List bundled skills you've edited (which `hermes update` keeps)": `--json` (bool) (hermes_cli/subcommands/skills.py:109)
- [x] CLI-375 `hermes skills diff` — "Show how your copy of a bundled skill differs from the stock version": `name` (hermes_cli/subcommands/skills.py:117)
- [x] CLI-376 `hermes skills opt-out` — "Stop bundled skills from being seeded into this profile": `--remove` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/skills.py:124)
- [x] CLI-377 `hermes skills opt-in` — "Re-enable bundled-skill seeding (undo opt-out)": `--sync` (bool) (hermes_cli/subcommands/skills.py:134)
- [x] CLI-378 `hermes skills repair-official` — "Backfill or restore official optional skills from repo source": `name`, `--restore` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/skills.py:141) (only the refusal without a name was compared with upstream) — `packages/skills/repair.blood` "repair official backfills identical copies …"
- [x] CLI-379 `hermes skills publish` — "Publish a skill to a registry": `skill_path`, `--to` (choices ['github', 'clawhub']; default 'github'), `--repo` (default '') (hermes_cli/subcommands/skills.py:153) — `packages/skills/publish.blood` "published skills are scanned before a GitHub fork branch files and pull request"
- [x] CLI-380 `hermes skills snapshot` — "Export/import skill configurations" (hermes_cli/subcommands/skills.py:160) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-381 `hermes skills snapshot export` — "Export installed skills to a file": `output` (hermes_cli/subcommands/skills.py:163)
- [x] CLI-382 `hermes skills snapshot import` — "Import and install skills from a file": `input`, `--force` (bool) (hermes_cli/subcommands/skills.py:165)
- [x] CLI-383 `hermes skills tap` — "Manage skill sources" (hermes_cli/subcommands/skills.py:170) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-384 `hermes skills tap list` — "List configured taps" (hermes_cli/subcommands/skills.py:172)
- [x] CLI-385 `hermes skills tap add` — "Add a GitHub repo as skill source": `repo` (hermes_cli/subcommands/skills.py:173)
- [x] CLI-386 `hermes skills tap remove` — "Remove a tap": `name` (hermes_cli/subcommands/skills.py:175)
- [x] CLI-387 `hermes skills config` — "Interactive skill configuration — enable/disable individual skills" (hermes_cli/subcommands/skills.py:179) — same output as upstream, compared in the real program: `skills repair-official`, `skills config`
- [x] CLI-388 `hermes bundles` (hermes_cli/subcommands/bundles.py:1) — same output as upstream, compared in the real program: `bundles`, `create`, `show`, `reload`, `delete`; test `dispatch bundles and chat share the active profile and reload files`
- [x] CLI-389 `hermes bundles list` — "List installed skill bundles" (hermes_cli/subcommands/bundles.py:16) — empty and with a bundle: same output as the original, run side by side
- [x] CLI-390 `hermes bundles show` — "Show one bundle's contents": `name` (hermes_cli/subcommands/bundles.py:18) — same output as upstream, compared in the real program: `bundles`, `create`, `show`, `reload`, `delete`; test `dispatch bundles and chat share the active profile and reload files`
- [x] CLI-391 `hermes bundles create` — "Create a new skill bundle": `name`, `--skill`/`-s` (repeatable; default []), `--description`/`-d` (default ''), `--instruction`/`-i` (default ''), `--force`/`-f` (bool) (hermes_cli/subcommands/bundles.py:21) — same output as upstream, compared in the real program: `bundles`, `create`, `show`, `reload`, `delete`; test `dispatch bundles and chat share the active profile and reload files`
- [x] CLI-392 `hermes bundles delete` — "Delete a skill bundle": `name` (hermes_cli/subcommands/bundles.py:41) — same output as upstream, compared in the real program: `bundles`, `create`, `show`, `reload`, `delete`; test `dispatch bundles and chat share the active profile and reload files`
- [x] CLI-393 `hermes bundles reload` — "Re-scan the bundles directory and report changes" (hermes_cli/subcommands/bundles.py:44) — same output as upstream, compared in the real program: `bundles`, `create`, `show`, `reload`, `delete`; test `dispatch bundles and chat share the active profile and reload files`
- [x] CLI-394 `hermes machines` — "Add, list, and test saved machines (shared with Desktop and Webapp)" (hermes_cli/subcommands/machines.py:8) — test `machines are added, shown, allowed, denied and removed`
- [x] CLI-395 `hermes machines list` (aliases ls) — "List saved machines": `--json` (bool) (hermes_cli/machines_cmd.py:320) — test `machines are added, shown, allowed, denied and removed`
- [x] CLI-396 `hermes machines add` — "Add an SSH machine to the shared registry": `label`, `target`, `--description` (default ''), `--key` (default ''), `--port` (type int), `--hermes-path` (default ''), `--remote-profile` (default ''), `--no-agent` (bool), `--no-test` (bool), `--json` (bool) (hermes_cli/machines_cmd.py:323) — tests `an ssh address is read as a url or as ssh takes it, and what is none is refused`, `machines are added, shown, allowed, denied and removed`
- [x] CLI-397 `hermes machines remove` (aliases rm) — "Remove a saved machine": `name`, `--json` (bool) (hermes_cli/machines_cmd.py:335) — test `machines are added, shown, allowed, denied and removed`
- [x] CLI-398 `hermes machines describe` — "Tell the agent what a saved SSH machine is for": `name`, `text`, `--json` (bool) (hermes_cli/machines_cmd.py:339) — tests `machines are added, shown, allowed, denied and removed`, `a look over ssh tells the hardware, and it belongs to that address only`
- [x] CLI-399 `hermes machines test` (aliases check) — "Test SSH reachability and refresh the hardware facts the agent sees": `name` (nargs '?'), `--json` (bool) (hermes_cli/machines_cmd.py:344) — tests `a look over ssh tells the hardware, and it belongs to that address only`, `the reason ssh gives is sorted, a changed key first`
- [x] CLI-400 `hermes machines allow` — "Allow the agent to run tools on a saved SSH machine": `name`, `--json` (bool) (hermes_cli/machines_cmd.py:348) — test `machines are added, shown, allowed, denied and removed`
- [x] CLI-401 `hermes machines deny` — "Disable agent tool access on a saved SSH machine": `name`, `--json` (bool) (hermes_cli/machines_cmd.py:352) — test `machines are added, shown, allowed, denied and removed`
- [x] CLI-402 `hermes plugins` — "Manage and validate plugins" (hermes_cli/subcommands/plugins.py:12) — the subcommands below (CLI-403 to CLI-419) are each proven
- [x] CLI-403 `hermes plugins install` — "Install a plugin from the curated catalog, a Git URL, or owner/repo": `identifier`, `--force`/`-f` (bool), `--ref` COMMIT_SHA, `--allow-removed` (bool), `--no-deps` (bool), `--yes-deps` (bool), `--enable` (bool), `--no-enable` (bool) (hermes_cli/subcommands/plugins.py:18)
- [x] CLI-404 `hermes plugins search` — "Search the curated Hermes plugin catalog": `term` (nargs '?'; default ''), `--json` (bool) (hermes_cli/subcommands/plugins.py:50) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-405 `hermes plugins browse` — "List every curated plugin catalog entry" (hermes_cli/subcommands/plugins.py:57) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-406 `hermes plugins manifest` — "Update capability lists from a trusted local SDK package (imports Python code)": `path`, `--check` (bool) (hermes_cli/subcommands/plugins.py:59)
- [x] CLI-407 `hermes plugins validate` — "Validate a plugin directory for catalog admission (CI gate)": `path`, `--install-deps` (bool), `--catalog-entry` ENTRY_YAML, `--require-sdk` (bool), `--json` (bool) (hermes_cli/subcommands/plugins.py:64)
- [x] CLI-408 `hermes plugins update` — "Update an installed plugin, or with no name every plugin that has an update": `name` (nargs '?'), `--yes`/`-y` (bool), `--force`/`-f` (bool) (hermes_cli/subcommands/plugins.py:79)
- [x] CLI-409 `hermes plugins auto-update` (aliases autoupdate) — "Show or set unattended plugin updates (plugins.auto_apply)": `state` (choices ['on', 'off']; nargs '?') (hermes_cli/subcommands/plugins.py:91)
- [x] CLI-410 `hermes plugins adopt` — "Adopt a self-cloned plugin dir into provenance tracking": `name` (hermes_cli/subcommands/plugins.py:101)
- [x] CLI-411 `hermes plugins trust-update-url` — "Confirm a changed plugin update_url into the saved tag": `name` (hermes_cli/subcommands/plugins.py:112)
- [x] CLI-412 `hermes plugins check-updates` (aliases check) — "Check whether installed plugins have updates (read-only)": `--json` (bool) (hermes_cli/subcommands/plugins.py:124)
- [x] CLI-413 `hermes plugins remove` (aliases rm, uninstall) — "Remove an installed plugin": `name`, `--force`/`-f` (bool) (hermes_cli/subcommands/plugins.py:142)
- [x] CLI-414 `hermes plugins list` (aliases ls) — "List installed plugins": `--enabled` (bool), `--user` (bool), `--no-bundled` (bool), `--plain` (bool), `--json` (bool) (hermes_cli/subcommands/plugins.py:148)
- [x] CLI-415 `hermes plugins enable` — "Enable a disabled plugin": `name`, `--allow-tool-override` (bool), `--no-allow-tool-override` (bool) (hermes_cli/subcommands/plugins.py:160)
- [x] CLI-416 `hermes plugins disable` — "Disable a plugin without removing it": `name`, `--force`/`-f` (bool) (hermes_cli/subcommands/plugins.py:171)
- [x] CLI-417 `hermes plugins capabilities` — "Show declared vs granted capabilities per plugin": `name` (nargs '?') (hermes_cli/subcommands/plugins.py:177)
- [x] CLI-418 `hermes plugins idle-tasks` — "List plugin idle tasks (ctx.register_idle_task) or pause/resume one": `name` (nargs '?'), `--pause` TASK, `--resume` TASK (hermes_cli/subcommands/plugins.py:186)
- [x] CLI-419 `hermes plugins doctor` — "Validate a plugin with the real runtime contracts": `target` (nargs '?'; default '.'), `--ci` (bool) (hermes_cli/subcommands/plugins.py:194) — `packages/plugins/commands_tests` "doctor probes executable and manifest check detects drift before writing"
- [x] CLI-420 `hermes plugins pack` — "Declarative, shareable plugin sets (hermes-pack.yaml)" (hermes_cli/subcommands/plugins.py:202) — test `command lines print what upstream prints and end with its codes` and `a pack is shown before anything is fetched, one that fails stops no other, and what the user set stays`
- [x] CLI-421 `hermes plugins pack install` — "Review and install a pack from a file path or https URL": `source`, `--force`/`-f` (bool) (hermes_cli/subcommands/plugins.py:210) — test `command lines print what upstream prints and end with its codes` and `a pack is shown before anything is fetched, one that fails stops no other, and what the user set stays`
- [x] CLI-422 `hermes plugins pack export` — "Emit a pack YAML for the current install on stdout": `--enabled-only` (bool), `--name` (default 'my-hermes-pack') (hermes_cli/subcommands/plugins.py:216) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-423 `hermes plugins pack show` — "Dry-run: parse and display a pack without installing": `source` (hermes_cli/subcommands/plugins.py:224) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-424 `hermes plugins show` (aliases info) — "Show details for a single plugin (including emits/listens)": `name` (hermes_cli/subcommands/plugins.py:228)
- [x] CLI-425 `hermes plugins config` (aliases configure, settings) — "View and edit a plugin's settings": `name` (hermes_cli/subcommands/plugins.py:232)
- [x] CLI-426 `hermes curator` — "Background skill maintenance (curator) — status, run, pause, pin" (hermes_cli/subcommands/curator.py:10) — prints its usage, test `a bare command group prints its help and keeps upstream's exit code`
- [x] CLI-427 `hermes curator status` — "Show curator status and skill stats" (hermes_cli/curator.py:671) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-428 `hermes curator usage` — "Show usage telemetry for ALL skills (built-in, hub, agent, plugin) with provenance": `--sort` (choices ('activity', 'recent', 'name'); default 'activity'), `--provenance` (choices ('agent', 'bundled', 'hub', 'external', 'plugin')), `--json` (hermes_cli/curator.py:672) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-429 `hermes curator run` — "Trigger a curator review now": `--sync`/`--synchronous`, `--background`, `--dry-run`, `--consolidate` (hermes_cli/curator.py:681)
- [x] CLI-430 `hermes curator pause` — "Pause the curator until resumed" (hermes_cli/curator.py:694) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-431 `hermes curator resume` — "Resume a paused curator" (hermes_cli/curator.py:695) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-432 `hermes curator pin` — "Pin a skill so the curator never auto-transitions it": `skill` (hermes_cli/curator.py:696)
- [x] CLI-433 `hermes curator unpin` — "Unpin a skill": `skill` (hermes_cli/curator.py:697) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-434 `hermes curator lock` — "Lock a skill so the agent cannot change it (skill_manage, write_file, patch and terminal refuse; it stays readable and auto-loadable; your own edits are unaffected)": `skill` (hermes_cli/curator.py:698)
- [x] CLI-435 `hermes curator unlock` — "Lift a content lock": `skill` (hermes_cli/curator.py:700) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-436 `hermes curator list-unmanaged` — "List curation-eligible skills with no provenance marker" (hermes_cli/curator.py:701) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-437 `hermes curator adopt` — "Hand unmanaged skills to the curator (provenance is a user declaration)": `skill` (nargs '*'), `--all-unmanaged`, `--dry-run`, `--yes` (hermes_cli/curator.py:703) — test `curator adopts, prunes, archives, restores and purges the user's skills`
- [x] CLI-438 `hermes curator restore` — "Restore an archived skill": `skill` (hermes_cli/curator.py:712)
- [x] CLI-439 `hermes curator list-archived` — "List archived skills" (hermes_cli/curator.py:713) — same output as upstream, compared in the real program: `curator status`, `pause`, `resume`, `unpin`, `unlock`, `list-unmanaged`, `list-archived`
- [x] CLI-440 `hermes curator archive` — "Manually archive a skill (move to .archive/, excluded from prompt)": `skill` (hermes_cli/curator.py:714) — same output as upstream, compared in the real program: `curator archive`, `prune --dry-run`, `purge`; test `curator adopts, prunes, archives, restores and purges the user's skills`
- [x] CLI-441 `hermes curator prune` — "Bulk-archive curator-managed skills idle for >= N days (default: curator.archive_after_days)": `--days` (type int), `-y`/`--yes` (bool), `--dry-run` (hermes_cli/curator.py:716) — same output as upstream, compared in the real program: `curator archive`, `prune --dry-run`, `purge`; test `curator adopts, prunes, archives, restores and purges the user's skills`
- [x] CLI-442 `hermes curator backup` — "Take a manual tar.gz snapshot of ~/.hermes/skills/ (curator also does this automatically before every real run)": `--reason` (hermes_cli/curator.py:724) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-443 `hermes curator rollback` — "Restore ~/.hermes/skills/ from a curator snapshot, or a single mutation by ledger entry id (see `hermes curator ledger`)": `entry_id` (nargs '?'), `--list`, `--id`, `-y`/`--yes` (hermes_cli/curator.py:731) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-444 `hermes curator ledger` — "List the per-mutation skill audit ledger (all actors: curator/agent/user)": `--skill`, `--limit` (type int; default 20), `--compact` (hermes_cli/curator.py:743) — tests `compacting the ledger keeps what a rollback needs and drops the rest` (packages/skills), app/curator_lines_tests.blood
- [x] CLI-445 `hermes curator purge` — "Delete archived skills older than curator.archive_ttl_days (explicit only — never automatic; recorded in the ledger)": `--days` (type int), `--dry-run`, `-y`/`--yes` (bool) (hermes_cli/curator.py:750) — same output as upstream, compared in the real program: `curator archive`, `prune --dry-run`, `purge`; test `curator adopts, prunes, archives, restores and purges the user's skills`
- [x] CLI-446 `hermes pets` — "Browse, install, and select petdex animated pets" (hermes_cli/subcommands/pets.py:10) — the bare group prints the original's help, side by side on 2026-12-31; its subcommands are rows of their own
- [x] CLI-447 `hermes pets list` — "Browse the petdex gallery": `query` (nargs '?'), `--installed` (bool), `--limit` (type int; default 40) (hermes_cli/pets.py:387) — test `command lines print what upstream prints and end with its codes` and `install from a cached gallery and control a pet across surfaces`
- [x] CLI-448 `hermes pets install` — "Install a pet from the gallery": `slug`, `--force` (bool), `--select` (bool) (hermes_cli/pets.py:392) — test `command lines print what upstream prints and end with its codes` and `install from a cached gallery and control a pet across surfaces`
- [x] CLI-449 `hermes pets select` — "Set the active pet (writes display.pet.*)": `slug` (nargs '?') (hermes_cli/pets.py:397) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-450 `hermes pets show` — "Animate the active pet in the terminal": `slug` (nargs '?'), `--state`, `--cycle` (bool), `--once` (bool), `--mode`, `--scale` (type float; default 0) (hermes_cli/pets.py:400) — test `command lines print what upstream prints and end with its codes` and `install from a cached gallery and control a pet across surfaces`
- [x] CLI-451 `hermes pets off` — "Disable the pet display" (hermes_cli/pets.py:408) — same output as upstream, compared in the real program: `pets off`, `pets doctor`
- [x] CLI-452 `hermes pets scale` — "Resize the pet everywhere (display.pet.scale)": `factor` (hermes_cli/pets.py:409) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-453 `hermes pets remove` — "Delete an installed pet": `slug` (hermes_cli/pets.py:412) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-454 `hermes pets doctor` — "Check pet setup + terminal graphics support" (hermes_cli/pets.py:415) — same output as upstream, compared in the real program: `pets off`, `pets doctor`
- [x] CLI-455 `hermes clipboard` — "Read this machine's clipboard (device-local)" (hermes_cli/subcommands/clipboard.py:16) — packages/cli/pictures_tests.blood "hermes clipboard image writes the picture or says why not"
- [x] CLI-456 `hermes clipboard image` — "Write the clipboard image to a file as PNG": `--out` PATH (required), `--json` (bool) (hermes_cli/subcommands/clipboard.py:21) — packages/cli/pictures_tests.blood, same test: exit codes 0, 1, 3, 4 and --json
- [x] CLI-457 `hermes journey` (aliases learning, memory-graph) — "Timeline of learned skills + memories over time": `--reveal` 0..1 (type float; default 1.0), `--play` (bool), `--fps` (type int; default 12), `--width` (type int), `--height` (type int), `--no-color` (bool), `--force-color` (bool; hidden), `--json` (bool) (hermes_cli/subcommands/journey.py:10) (list, delete and edit are tested; `--play` and the drawing options are not) — test `journey --play draws the timeline filling up, each picture over the last`
- [x] CLI-458 `hermes journey list` — "List node ids (for delete/edit).": `--no-color` (bool), `--force-color` (bool; hidden) (hermes_cli/journey.py:361) — tests `journey lists learned skills and notes, and leaves out what came along or was never used`, `journey delete removes one note by its text and archives a skill unless it is pinned`, `journey edit saves what the editor leaves behind`
- [x] CLI-459 `hermes journey delete` — "Delete a learned skill (archived) or memory by node id.": `node`, `-y`/`--yes` (bool) (hermes_cli/journey.py:366) — tests `journey lists learned skills and notes, and leaves out what came along or was never used`, `journey delete removes one note by its text and archives a skill unless it is pinned`, `journey edit saves what the editor leaves behind`
- [x] CLI-460 `hermes journey edit` — "Edit a learned skill or memory by node id in $EDITOR.": `node` (hermes_cli/journey.py:371) — tests `journey lists learned skills and notes, and leaves out what came along or was never used`, `journey delete removes one note by its text and archives a skill unless it is pinned`, `journey edit saves what the editor leaves behind`
- [x] CLI-461 `hermes memory` — "Configure external memory provider" (hermes_cli/subcommands/memory.py:12) — same output as upstream, compared in the real program: `memory`, `memory off`, `memory reset --yes`, `--target user`, `--target both`
- [x] CLI-462 `hermes memory setup` — "Interactive provider selection and configuration": `provider` (nargs '?') (hermes_cli/subcommands/memory.py:20) — `app/features_memory_tests` "memory setup asks what the chosen provider wants to know …"
- [x] CLI-463 `hermes memory status` — "Show current memory provider config" (hermes_cli/subcommands/memory.py:25)
- [x] CLI-464 `hermes memory off` — "Disable external provider (built-in only)" (hermes_cli/subcommands/memory.py:26) — same output as upstream, compared in the real program: `memory`, `memory off`, `memory reset --yes`, `--target user`, `--target both`
- [x] CLI-465 `hermes memory reset` — "Erase all built-in memory (MEMORY.md and USER.md)": `--yes`/`-y` (bool), `--target` (choices ['all', 'memory', 'user']; default 'all') (hermes_cli/subcommands/memory.py:27) — same output as upstream, compared in the real program: `memory`, `memory off`, `memory reset --yes`, `--target user`, `--target both`
- [x] CLI-466 `hermes tools` — "Configure which tools are enabled per platform": `--summary` (bool) (hermes_cli/subcommands/tools.py:10) — tests `tools list, enable and disable …` (tools_tests.blood) and `CLI-1956 the menu of the tools asks about every MCP server …` (mcp_probe_tests.blood)
- [x] CLI-467 `hermes tools list` — "Show all tools and their enabled/disabled status": `--platform` (default 'cli') (hermes_cli/subcommands/tools.py:21) — test `tools list, enable and disable say and save what upstream does`
- [x] CLI-468 `hermes tools disable` — "Disable toolsets or MCP tools": `names` NAME (nargs '+'), `--platform` (default 'cli') (hermes_cli/subcommands/tools.py:25) — test `tools list, enable and disable say and save what upstream does`
- [x] CLI-469 `hermes tools enable` — "Enable toolsets or MCP tools": `names` NAME (nargs '+'), `--platform` (default 'cli') (hermes_cli/subcommands/tools.py:32)
- [x] CLI-470 `hermes tools post-setup` — "Run a provider's post-setup install hook (npm/pip/binary)": `post_setup_key` KEY (hermes_cli/subcommands/tools.py:38) — tests `post-setup says what a provider has, names the command that is missing and fails only where something must be installed` and `tools list, enable and disable say and save what upstream does`; what runs in a Python package (ddgs, piper, kittentts) is refused by name, and no browser is downloaded
- [x] CLI-471 `hermes computer-use` — "Manage the Computer Use (cua-driver) backend (macOS/Windows/Linux)" (hermes_cli/subcommands/computer_use.py:127) — the bare group prints the original's help, side by side on 2026-12-31; its subcommands are rows of their own
- [x] CLI-472 `hermes computer-use install` — "Install or repair the cua-driver binary (macOS/Windows/Linux)": `--upgrade` (bool) (hermes_cli/subcommands/computer_use.py:144) — tests `install brings the driver whose hash fits, no other one, and leaves one chosen by hand alone`, `the pinned driver is the one the local models' list names, for every system` (app/computer_use_tests.blood); the real driver was not fetched
- [x] CLI-473 `hermes computer-use status` — "Check the selected cua-driver and its runtime contract" (hermes_cli/subcommands/computer_use.py:149) — tests `status names the driver, what is wrong with it and a daemon that is dead` (packages/browser), `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)
- [x] CLI-474 `hermes computer-use doctor` — "Run cua-driver `health_report` and surface the check matrix": `--include` CHECK (repeatable; default []), `--skip` CHECK (repeatable; default []), `--json` (bool) (hermes_cli/subcommands/computer_use.py:150) — tests `doctor shows the driver's own report, as text and as JSON, and passes the chosen checks on`, `an old driver that refuses the report is asked its single questions` (packages/browser), `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)
- [x] CLI-475 `hermes computer-use permissions` — "Check or grant macOS Accessibility + Screen Recording (macOS)" (hermes_cli/subcommands/computer_use.py:169) — same output as the original on Linux, run side by side
- [ ] CLI-476 `hermes computer-use permissions status` — "Report Accessibility + Screen Recording grant state (read-only)": `--json` (bool) (hermes_cli/subcommands/computer_use.py:177) — open: on Linux and Windows it answers as the original does (tests `status names the driver, what is wrong with it and a daemon that is dead` beside it, `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)); the state of the grants can only be asked on macOS, where nothing was run
- [ ] CLI-477 `hermes computer-use permissions grant` — "Request the grants (opens the dialog attributed to CuaDriver)" (hermes_cli/subcommands/computer_use.py:180) — open: off macOS it says so and ends with 64 (test `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)); the dialog itself was not seen, which takes a Mac
- [x] CLI-478 `hermes computer-use screen` — "Bot Desktop: the headless screen this profile's computer_use drives (Linux)" (hermes_cli/subcommands/computer_use_screen.py:106) — test `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)
- [x] CLI-479 `hermes computer-use screen status` — "Show whether this profile's screen is installed/running and who holds control": `--json` (bool) (hermes_cli/subcommands/computer_use_screen.py:115) — tests `status, start and stop say what the original says, and a person's hold stands until --force` (packages/screen), `the words a person types reach the driver and the profile's screen` (app/computer_use_tests.blood)
- [x] CLI-480 `hermes computer-use screen start` — "Start this profile's screen" (hermes_cli/subcommands/computer_use_screen.py:117) — tests `a screen starts once, tells its variables, and stop ends all of it and nothing else`, `status, start and stop say what the original says, and a person's hold stands until --force`, `a start is refused with the reason: placement, packages, memory` (packages/screen)
- [x] CLI-481 `hermes computer-use screen stop` — "Stop this profile's screen (hands control back to the agent first)": `--force` (bool) (hermes_cli/subcommands/computer_use_screen.py:118) — tests `status, start and stop say what the original says, and a person's hold stands until --force`, `a screen starts once, tells its variables, and stop ends all of it and nothing else`, `a number in launcher.pid that means another program now is neither running nor ended`, `no signal goes to number 0 or 1, to this program, to those above it or to a number given away again` (packages/screen)
- [x] CLI-482 `hermes computer-use screen install` — "Install TigerVNC + Xfce core via the host package manager": `-y`/`--yes` (bool) (hermes_cli/subcommands/computer_use_screen.py:120) — tests `install shows its command, asks at a terminal, and -y asks nobody`, `sudo is only used where it needs no word from this program, one install runs at a time, and a late one is given up` (packages/screen). Without a terminal and without `-y` it installs nothing; the original goes ahead there
- [x] CLI-483 `hermes mcp` — "Manage MCP server connections" (hermes_cli/subcommands/mcp.py:11) — same output as upstream, compared in the real program: `mcp`; test `MCP commands use the configured server switches and omit secret environment`
- [x] CLI-484 `hermes mcp add` — "Add an MCP server": `name`, `target` (nargs '*'; default []), `--url`, `--command`, `--args` (nargs REMAINDER; default []), `--auth` (choices ['oauth', 'header']), `--preset`, `--env` (nargs '*'; default []) (hermes_cli/subcommands/mcp.py:21) — tests in `packages/cli/mcp_add_tests.blood` (the checklist, OAuth, and "mcp add --auth header asks for the key unseen, keeps it in .env ...")
- [x] CLI-485 `hermes mcp remove` (aliases rm) — "Remove an MCP server": `name` (hermes_cli/subcommands/mcp.py:32)
- [x] CLI-486 `hermes mcp list` (aliases ls) — "List configured MCP servers": `--json` (bool) (hermes_cli/subcommands/mcp.py:35)
- [x] CLI-487 `hermes mcp get` — "Show details for an MCP server": `name`, `--json` (bool), `--probe` (bool) (hermes_cli/subcommands/mcp.py:38) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-488 `hermes mcp test` — "Probe an MCP server connection (alias for `get --probe`)": `name` (hermes_cli/subcommands/mcp.py:43) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-489 `hermes mcp configure` (aliases config) — "Toggle tool selection": `name` (hermes_cli/subcommands/mcp.py:46) — test `the tools of a server are switched in the list the user already has`
- [x] CLI-490 `hermes mcp login` (aliases reauth) — "Authenticate an OAuth MCP server": `name` (nargs '?'), `--all` (bool), `--flow` (choices ['browser', 'device']) (hermes_cli/subcommands/mcp.py:49) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-491 `hermes mcp logout` — "Clear stored OAuth tokens without removing config": `name` (nargs '?'), `--all` (bool) (hermes_cli/subcommands/mcp.py:59) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-492 `hermes mcp enable` — "Enable a configured or plugin MCP server": `name` (hermes_cli/subcommands/mcp.py:63) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-493 `hermes mcp disable` — "Disable a configured or plugin MCP server": `name` (hermes_cli/subcommands/mcp.py:66)
- [ ] CLI-494 `hermes connectors` — "Manage hosted app connectors and their accounts" (hermes_cli/subcommands/connectors.py:27) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-495 `hermes connectors list` (aliases ls) — "Show every connector and whether it is connected" (hermes_cli/subcommands/connectors.py:33) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-496 `hermes connectors accounts` — "Show connected accounts": `app` (nargs '?'), `--all` (bool) (hermes_cli/subcommands/connectors.py:35) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-497 `hermes connectors connect` — "Connect an app account in your browser": `app`, `--alias`, `--reconnect` (bool), `--force` (bool) (hermes_cli/subcommands/connectors.py:39) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-498 `hermes connectors rename` — "Rename an account": `app`, `name`, `--to` (required) (hermes_cli/subcommands/connectors.py:47) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-499 `hermes connectors disconnect` — "Remove an account": `app`, `--alias`, `--yes`/`-y` (bool) (hermes_cli/subcommands/connectors.py:52) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-500 `hermes connectors call` — "Run one read-only app call and print its result as JSON": `connector`, `tool`, `--args` JSON (type _json_object; default {}) (hermes_cli/subcommands/connectors.py:62) <!-- void: hosted app connectors run on a Nous account (D11, D12) -->
- [ ] CLI-501 `hermes connector-transfer` — "Process a Desktop file transfer from standard input" (hermes_cli/subcommands/connectors.py:72) <!-- void: the file transfer of the hosted connectors, called by the original's desktop app (D11) -->
- [x] CLI-502 `hermes sessions rename` — "Set or change a session's title": `session_id`, `title` (nargs '+') (hermes_cli/subcommands/sessions.py:35)
- [x] CLI-503 `hermes sessions refresh-prompts` — "Make continuing sessions rebuild their system prompt on their next turn": `--session` SESSION_ID, `--json` (bool) (hermes_cli/subcommands/sessions.py:46) (ported; tested only by hand against upstream with an empty store) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-504 `hermes sessions browse` — "Interactive session picker — browse, search, and resume sessions": `--source`, `--limit` (type int; default 500), `--all` (bool) (hermes_cli/subcommands/sessions.py:62) — `packages/cli/session_browse.blood` "sessions browse searches, asks before it deletes, and opens the chosen one"
- [x] CLI-505 `hermes sessions` — "Manage session history (list, rename, export, prune, delete)" (hermes_cli/subcommands/sessions.py:71)
- [x] CLI-506 `hermes sessions list` — "List recent sessions": `--source`, `--all` (bool), `--limit` (type int; default 20), `--workspace` NEEDLE (hermes_cli/subcommands/sessions.py:77)
- [x] CLI-507 `hermes sessions export` — "Export sessions to JSONL, Markdown, or QMD": `output` OUTPUT (nargs '?'), `--format` (choices ['jsonl', 'md', 'qmd', 'html', 'trace']; default 'jsonl'), `--upload` (bool), `--public` (bool), `--no-redact` (bool), `--only` (choices ['user-prompts']), `--session-id`, `--redact` (bool), `--lineage` (choices ['single', 'logical']; default 'single'), `--delete-after-verified` (bool), `--force` (bool), `--older-than`, `--newer-than`, `--before`, `--after`, `--source`, `--title`, `--end-reason`, `--cwd`, `--min-messages`, `--max-messages`, `--model`, `--provider`, `--user`, `--chat-id`, `--chat-type`, `--branch`, `--min-tokens`, `--max-tokens`, `--min-cost`/`--max-cost` (rejected with an error), `--min-tool-calls`, `--max-tool-calls`, `--dry-run` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/sessions.py:123) — `packages/cli/session_export_tests`, `session_trace.blood`, `trace_push_tests` "AGT-327 a conversation goes into the user's own private dataset, with its secrets hidden"
- [x] CLI-508 `hermes sessions delete` — "Delete a specific session": `session_id`, `--yes`/`-y` (bool) (hermes_cli/subcommands/sessions.py:156) — same output as upstream, compared in the real program: `sessions delete nosuch --yes`; test `session removal distinguishes EOF and a decline, warns on pinned sessions and respects a live lease`
- [x] CLI-509 `hermes sessions prune` — "Delete old sessions (filterable by time window, source, title, ...)": `--include-archived` (bool), `--include-pinned` (bool), `--never-active` (bool), `--force` (bool), `--older-than`, `--newer-than`, `--before`, `--after`, `--source`, `--title`, `--end-reason`, `--cwd`, `--min-messages`, `--max-messages`, `--model`, `--provider`, `--user`, `--chat-id`, `--chat-type`, `--branch`, `--min-tokens`, `--max-tokens`, `--min-cost`/`--max-cost` (rejected with an error), `--min-tool-calls`, `--max-tool-calls`, `--dry-run` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/sessions.py:160)
- [x] CLI-510 `hermes sessions archive` — "Bulk-archive (soft-hide) sessions matching filters — no deletion": `--include-open` (bool), `--older-than`, `--newer-than`, `--before`, `--after`, `--source`, `--title`, `--end-reason`, `--cwd`, `--min-messages`, `--max-messages`, `--model`, `--provider`, `--user`, `--chat-id`, `--chat-type`, `--branch`, `--min-tokens`, `--max-tokens`, `--min-cost`/`--max-cost` (rejected with an error), `--min-tool-calls`, `--max-tool-calls`, `--dry-run` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/sessions.py:178) — test `command lines print what upstream prints and end with its codes`, and in `app/features_filters.blood`: `what a filter spares is said, and no answer or a no changes nothing`
- [x] CLI-511 `hermes sessions optimize` — "Reclaim disk space: merge FTS5 segments + VACUUM (no data change)": `--force` (bool) (hermes_cli/subcommands/sessions.py:184) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-512 `hermes sessions clean-markers` — "Permanently clear stale tool-call marker content left by sessions from before #78148": `--dry-run` (bool), `--no-backup` (bool) (hermes_cli/subcommands/sessions.py:189) (ported; same output as upstream for a store without markers) — same output as the original for a store without markers, side by side on 2026-12-31; clearing: test `prompts are rebuilt on request and stray tool-call markers are cleared once`
- [x] CLI-513 `hermes sessions optimize-storage` — "Migrate the search index to the compact v23 layout (reclaims disk on large DBs)": `--no-vacuum` (bool), `--yes`/`-y` (bool), `--force` (bool) (hermes_cli/subcommands/sessions.py:204) (ported; same output as upstream for a store that is already compact) — this store only ever has the compact layout; `--yes` and `--no-vacuum` give upstream's output for such a store (both programs compared)
- [x] CLI-514 `hermes sessions repair` — "Repair a malformed state.db schema so hidden sessions reappear": `--check-only` (bool), `--no-backup` (bool) (hermes_cli/subcommands/sessions.py:221)
- [x] CLI-515 `hermes sessions set-journal-mode` — "Convert state.db between journal_mode=WAL and DELETE offline (every holder stopped)": `mode` (choices ['delete', 'wal']), `--db` PATH, `--force` (bool) (hermes_cli/subcommands/sessions.py:231) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-516 `hermes sessions repair-routing` — "Re-stamp gateway sessions that lost their routing identity": `--apply` (bool), `--max-gap-seconds` (type float) (hermes_cli/subcommands/sessions.py:246) — test `repair-routing gives a lost chat back only where one predecessor is beyond doubt`
- [x] CLI-517 `hermes sessions repair-profiles` — "Settle session/routing state that landed under the wrong profile": `--apply` (bool), `--json` (bool), `--yes`/`-y` (bool), `--legacy-main` (choices ['report', 'rekey', 'move']; default 'report') (hermes_cli/subcommands/sessions.py:262) — tests `sessions filed under the wrong profile are named, then settled on --apply, …` (packages/ops/profile_repair_tests.blood) and those of packages/store
- [x] CLI-518 `hermes sessions repair-prompts` — "Report or clear stored system prompts degraded to a reduced-toolset build": `--apply` (bool), `--json` (bool), `session_id` (nargs '?') (hermes_cli/subcommands/sessions.py:282) — tests in `packages/cli/session_upkeep_tests.blood`
- [x] CLI-519 `hermes sessions recover` — "Rebuild canonical session data into a separate clean database": `--source` (type Path; required), `--output` (type Path), `--inspect-only` (bool), `--work-dir` (type Path), `--chunk-size` (type int; default 1000), `--allow-partial` (bool), `--report` (type Path) (hermes_cli/subcommands/sessions.py:296) — test `a damaged stretch of messages is left out and told, every other message is saved, the source stays as it was` and `sessions recover is reached through the program`; the way through the `sqlite3` program is STA-221
- [x] CLI-520 `hermes sessions stats` — "Show session store statistics" (hermes_cli/subcommands/sessions.py:320)
- [x] CLI-521 `hermes sessions pin` — "Pin session(s) — durable keep flag, exempt from auto-archive": `session_ids` (nargs '+') (hermes_cli/subcommands/sessions.py:323)
- [x] CLI-522 `hermes sessions unpin` — "Remove the pin (durable keep flag) from session(s)": `session_ids` (nargs '+') (hermes_cli/subcommands/sessions.py:332) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-523 `hermes sessions pinned` — "List pinned sessions": `--json` (bool) (hermes_cli/subcommands/sessions.py:337)
- [x] CLI-524 `hermes sessions retitle-skills` — "Re-title sessions whose auto-title came from a /skill's own text": `--apply` (bool), `--limit` (type int; default 200) (hermes_cli/subcommands/sessions.py:340) — test in `app/side_commands_tests.blood`
- [x] CLI-525 `hermes sessions import` — "Import a Claude Code or Codex CLI session into Hermes": `--from` (choices ['claude', 'codex']), `path` (nargs '?') (hermes_cli/subcommands/sessions.py:353) — tests `sessions import --from stores the conversation as one of this terminal` and `the logs are found where the programs keep them, or where their own variables say`. Without `--from`, a file whose path names neither program is read as an export of this one
- [x] CLI-526 `hermes sessions discard` — "Acknowledge turns lost in a gateway crash (unknown admissions) so the session runs again": `session`, `--admission` ID (repeatable), `--yes`/`-y` (bool) (hermes_cli/sessions_discard.py:68) — test `a turn that a crash lost is given up only when it is asked for, and what waits behind it runs next`. It works on the store and takes the lock of the home for it, or uses the epoch of the program that holds it
- [x] CLI-527 `hermes sessions adopt` — "Bring this profile's pre-gateway chats under its gateway (run on the host)": `--dry-run` (bool) (hermes_cli/sessions_adopt.py:148) — test `sessions adopt has nothing to bring over, and --cpu-profile says why it is not here`; chats of this program belong to the gateway from the start (D15)
- [x] CLI-528 `hermes insights` — "Show usage insights and analytics": `--days` (type int; default 30), `--source` (hermes_cli/subcommands/insights.py:10) — test `command lines print what upstream prints and end with its codes`
- [x] CLI-529 `hermes usage` — "Show account rate-limit windows (the /usage block) without starting a session": `--provider`, `--json` (bool) (hermes_cli/subcommands/usage.py:77) — tests `hermes usage shows the limits of an account, as text and as one stable document`, `an account that cannot be asked ends with one line that says why` and `limits with a date say when they start over, and plans are written out`
- [x] CLI-530 `hermes monitoring` — "Inspect gateway monitoring (health & diagnostics export)" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/monitoring.py:10) — test `monitoring says what is set and whether anything is sent`
- [x] CLI-531 `hermes monitoring status` — "Show monitoring settings, export state, and redaction posture" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/monitoring.py:19) — test `monitoring says what is set and whether anything is sent`
- [x] CLI-532 `hermes vault` — "Manage the local encrypted autofill vault (add/list/rm credentials)" (hermes_cli/subcommands/vault.py:8) — test `vault add asks for every field, and no value comes back on the screen`
- [x] CLI-533 `hermes vault add` — "Save a login, card or address ahead of time (optional: the agent asks you on the page when it needs one)": `--kind` (choices ['login', 'payment', 'address']) (hermes_cli/vault.py:253) — test `vault add asks for every field, and no value comes back on the screen`
- [x] CLI-534 `hermes vault list` — "List vault items (metadata only, never values)" (hermes_cli/vault.py:263) — test `vault add asks for every field, and no value comes back on the screen`
- [x] CLI-535 `hermes vault rm` — "Remove a vault item by handle": `handle` (hermes_cli/vault.py:266) — test `vault add asks for every field, and no value comes back on the screen`
- [x] CLI-536 `hermes vault sources` — "Show detected password managers (1Password, Bitwarden); they are on automatically": `--disable` NAME, `--enable` NAME (hermes_cli/vault.py:270) — test `vault sources names the password managers that are there, and one can be turned off and on`
- [x] CLI-537 `hermes vault key` — "Show where the local vault key is stored (vault.key file or OS keychain)" (hermes_cli/vault.py:276) — test `vault key says where the key is and never moves one it cannot check`
- [ ] CLI-538 `hermes vault key migrate` — "Move the vault key to the OS keychain or back to vault.key (verified before the old copy is removed)": `--to` (choices ['keychain', 'file']; required) (hermes_cli/vault.py:279) — (open: only `--to file`; the keychain needs `secret-tool` or `security` as a program beside every read of the vault, and the vault is used by packages that hold no processes. The command says so; test `vault key says where the key is and never moves one it cannot check`)
- [x] CLI-539 `hermes update` — "Update Hermes Agent to the latest version": `--gateway` (bool), `--check` (bool), `--plan` (bool), `--list-venv-holders` (bool), `--check-state-compat` (bool), `--no-backup` (bool), `--backup` (bool), `--yes`/`-y` (bool), `--keep-stash` (bool), `--branch` NAME, `--switch-branch` (bool), `--force` (bool), `--force-venv` (bool), `--set-channel` CHANNEL (type validate_name), `--install-id` (bool), `--channel` CHANNEL (type validate_name), `--no-gateway-restart` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/update.py:11) — tests `every option of `hermes update` is read, a name where it wants one, and no other word`, `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`, `a new program that cannot read the saved state of a profile does not take the place of the old one`, `an update that cannot work changes nothing and says how to do it by hand` (packages/ops); what the options of a checkout answer: D20 and D24
- [x] CLI-540 `hermes uninstall` — "Uninstall Hermes Agent": `--full` (bool), `--gui` (bool), `--data` (bool), `--migrate-from-source` PATH, `--keep-checkout` (bool), `--force-stop` (bool), `--json` (bool), `--inspect-source-migration` (bool; hidden), `--running-app-path` (hidden), `--bundle-version` (hidden), `--bundle-commit` (hidden), `--bundle-commit-date` (type int; hidden), `--no-reregister-service` (bool; hidden), `--gui-summary` (bool), `--yes`/`-y` (bool), `--dry-run` (bool), `--desktop-userdata` (hidden) (hermes_cli/subcommands/uninstall.py:13) — tests in `packages/ops/uninstall_gui.blood` and the uninstall tests of hermes.ops
- [x] CLI-541 `hermes acp` — "Run Hermes Agent as an ACP (Agent Client Protocol) server": `--accept-hooks` (bool), `--version` (bool), `--check` (bool), `--setup` (bool), `--setup-browser` (bool), `--yes`/`-y` (bool) (hermes_cli/subcommands/acp.py:12) — test `the flags print or name the next step without serving` (packages/acp)
- [x] CLI-542 `hermes profile` — "Manage profiles — multiple isolated Hermes instances" (hermes_cli/subcommands/profile.py:10)
- [x] CLI-543 `hermes profile list` — "List all profiles" (hermes_cli/subcommands/profile.py:14)
- [x] CLI-544 `hermes profile use` — "Set sticky default profile": `profile_name` (hermes_cli/subcommands/profile.py:15)
- [x] CLI-545 `hermes profile create` — "Create a new profile": `profile_name`, `--clone` (bool), `--clone-all` (bool), `--clone-from` SOURCE, `--clone-channels` (bool), `--sync-imports` (bool), `--no-alias` (bool), `--isolated-auth` (bool), `--no-credentials` (bool), `--no-skills` (bool), `--description` (hermes_cli/subcommands/profile.py:18) (takes over model, keys and skills: test `a new profile starts with the model, the keys and the skills of the one it is made from`; logins are shared with the default profile or copied with `--isolated-auth`; test `a copy of a profile gets none of its bots, whatever the channel, and no login that renews itself`) — `packages/ops/profile_tests`, with the plugins and the memory service's settings of its source in a `--clone` ("a new profile comes with a receipt when it is asked for, and a refusal says of what kind it is"), and "a copy goes on with the imports of its source only when asked …"
- [x] CLI-546 `hermes profile delete` — "Delete a profile": `profile_name`, `-y`/`--yes` (bool) (hermes_cli/subcommands/profile.py:64)
- [x] CLI-547 `hermes profile describe` — "Read or set a profile's description (used by the kanban orchestrator)": `profile_name` (nargs '?'), `--text`, `--auto` (bool), `--overwrite` (bool), `--all` (bool) (hermes_cli/subcommands/profile.py:68) (reading and `--text`: same output as the original on the same steps, run side by side on 2026-12-31; open: `--auto` needs the model) — test in `app/side_commands_tests.blood`
- [x] CLI-548 `hermes profile show` — "Show profile details": `profile_name` (hermes_cli/subcommands/profile.py:88) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-549 `hermes profile alias` — "Manage wrapper scripts": `profile_name`, `--remove` (bool), `--name` NAME (hermes_cli/subcommands/profile.py:91) — same output as the original on the same steps, run side by side on 2026-12-31
- [x] CLI-550 `hermes profile rename` — "Rename a profile ('default': sets a display name; id unchanged)": `old_name`, `new_name` (hermes_cli/subcommands/profile.py:98) — test `a new profile starts with the model, the keys and the skills of the one it is made from`
- [x] CLI-551 `hermes profile purge-identity` — "Retry a deleted profile's session/routing identity purge": `profile_name` (hermes_cli/subcommands/profile.py:105) — test `a gateway that runs lets go of a profile before it moves, and learns what came of it`
- [x] CLI-552 `hermes profile migrate-identity` — "Retry a renamed profile's session/routing identity migration": `old_name`, `new_name` (hermes_cli/subcommands/profile.py:115) — test `a gateway that runs lets go of a profile before it moves, and learns what came of it`
- [x] CLI-553 `hermes profile export` — "Export a profile to archive": `profile_name`, `-o`/`--output` (hermes_cli/subcommands/profile.py:127) — test `portable export masks tokens and secret envelopes without dropping ordinary prose`
- [x] CLI-554 `hermes profile import` — "Import a profile from archive": `archive`, `--name` NAME (hermes_cli/subcommands/profile.py:134)
- [x] CLI-555 `hermes profile install` — "Install a profile distribution from a git URL or local directory": `source`, `--name` NAME, `--alias` (bool), `--force` (bool), `-y`/`--yes` (bool) (hermes_cli/subcommands/profile.py:141)
- [x] CLI-556 `hermes profile update` — "Re-pull a distribution and apply updates (user data preserved)": `profile_name`, `--force-config` (bool), `-y`/`--yes` (bool) (hermes_cli/subcommands/profile.py:159)
- [x] CLI-557 `hermes profile info` — "Show a profile's distribution manifest (version, requirements, source)": `profile_name` (hermes_cli/subcommands/profile.py:172)
- [x] CLI-558 `hermes completion` — "Print shell completion script (bash, zsh, or fish)": `shell` (choices ['bash', 'zsh', 'fish']; nargs '?'; default 'bash') (hermes_cli/subcommands/completion.py:10) — bash, zsh, fish and an unknown shell: same output as the original, run side by side
- [x] CLI-559 `hermes dashboard` — "Start the web UI dashboard (deprecated)": `--no-open` (bool), `--external-supervisor` (bool; hidden), `--tui` (bool; hidden) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/dashboard.py:108) — every flag was run: `--no-open`, `--external-supervisor`, `--port`, `--status`, `--stop`, `--port 0 --isolated`, and `--host` beyond this machine is refused with 78; `--tui` means nothing here, by the test "the full-screen interface gets the launch options and nothing of an outer one" (app/main.blood)
- [ ] CLI-560 `hermes dashboard register` — "Register a self-hosted dashboard with Nous Portal (writes the OAuth client ID to .env)": `--name`, `--redirect-uri`, `--portal-url` [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/dashboard.py:139) <!-- void: registers at Nous Portal with their own OAuth client (D12); `password` is the way to sign in here -->
- [x] CLI-561 `hermes dashboard password` — "Set or change the dashboard username and password (also the gateway Webapp's sign-in)": `--username`, `--password-stdin` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/dashboard.py:161) — tests `a password is kept as a hash with a signing secret, and its first line is all of it` and `without a usable password nothing is written`
- [x] CLI-562 `hermes serve` — "Start the Hermes backend server (headless; powers the desktop app and remote backends)" [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/dashboard.py:128) — run for real on 2027-01-01: the ready lines, `/api/status`, `--port 0 --isolated`, `--status`, `--stop`
- [x] CLI-563 `hermes webapp` — "Open the Hermes Desktop workspace in a browser": `--host`, `--port` (type int), `--no-open` (bool), `--force-build` (bool), `--skip-build` (bool), `--build-only` (bool), `--status` (bool), `--sign-out` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/webapp.py:27) — run for real on 2027-01-01: `--host`, `--port`, `--no-open`, `--status`; `--build-only`, `--force-build` and `--sign-out` in test `the command keeps the place, asks the running one, and signs everybody out` (packages/server/webapp_tests.blood)
- [ ] CLI-564 `hermes webapp register` — "Register the gateway Webapp with Nous Portal for OAuth sign-in": `--lan` (bool), `--public-url` URL, `--redirect-uri` URI, `--name`, `--portal-url` URL [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/webapp.py:55) <!-- void: registers at Nous Portal with their own OAuth client (D12); `password` is the way to sign in here -->
- [x] CLI-565 `hermes webapp password` — "Set or change the Webapp username and password": `--username`, `--password-stdin` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/webapp.py:100) — tests `a password is kept as a hash with a signing secret, and its first line is all of it` and `without a usable password nothing is written`
- [x] CLI-566 `hermes desktop` (aliases gui) — "Build and launch the native desktop app": `--source` (bool), `--build-only` (bool), `--fake-boot` (bool), `--ignore-existing` (bool), `--hermes-root`, `--cwd`, `--skip-build` (bool), `--local` (bool), `--force-build` (bool), `--setup-tcc-identity` (bool), `--identity` (default 'Hermes Local Signing'), `--install-apparmor-profile` (bool), `--close-preview` (bool) [handler behaviour owned by another area; parser only] (hermes_cli/subcommands/gui.py:10) (the window is a program of its own, `hermes-desktop`, beside this one or on the PATH; there is nothing to build or to sign, and the switches for that say so; test "CLI-566 …" in `packages/cli/desktop_command.blood`)
- [x] CLI-567 `hermes logs` — "View and filter Hermes log files": `log_name` (nargs '?'; default 'agent'), `-n`/`--lines` (type int; default 50), `-f`/`--follow` (bool), `--level` LEVEL, `--session` ID, `--since` TIME, `--component` NAME (hermes_cli/subcommands/logs.py:11) — test `logs -f prints whole lines as they come, and goes on in the file that replaces the old one`
- [x] CLI-568 `hermes prompt-size` — "Show a byte breakdown of the system prompt + tool schemas": `--platform` (default 'cli'), `--json` (bool) (hermes_cli/subcommands/prompt_size.py:12) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model` (run with both flags)

### 3.K config.yaml keys (DEFAULT_CONFIG): key = default

Each row proves the default for its key, not that the setting has an effect. The test `upstream defaults and optional environment variables match the loaded configuration` in `packages/config/upstream_tests.blood` compares both the raw defaults and an empty home against the pinned upstream fixture.

- [x] CLI-569 `model` = `''` (hermes_cli/config_defaults.py:25)
- [x] CLI-570 `providers` = `{}` (hermes_cli/config_defaults.py:26)
- [x] CLI-571 `fallback_providers` = `[]` (hermes_cli/config_defaults.py:27)
- [x] CLI-572 `fallback.min_switch_reset_seconds` = 0 (float >= 0) (hermes_cli/config_schema.py:351)
- [x] CLI-573 `fallback.on_usage_window` = False (bool) (hermes_cli/config_schema.py:351)
- [x] CLI-574 `credential_pool_strategies` = `{}` (hermes_cli/config_defaults.py:32)
- [x] CLI-575 `toolsets` = `['hermes-cli']` (hermes_cli/config_defaults.py:33)
- [x] CLI-576 `database.journal_mode` = 'wal' (wal|delete) (hermes_cli/config_schema.py:372)
- [x] CLI-577 `database.wal_autocheckpoint` = None (int or null) (hermes_cli/config_schema.py:372)
- [x] CLI-578 `database.journal_size_limit` = None (int or null) (hermes_cli/config_schema.py:372)
- [x] CLI-579 `runtime.nofile_soft_limit` = 4096 (strict int >= 0; false/null/invalid = none) (hermes_cli/config_schema.py:402)
- [x] CLI-580 `runtime.malloc_arena_max` = 4 (strict int >= 0; false/null/invalid = none) (hermes_cli/config_schema.py:402) — acts on `hermes gateway run`, which starts itself once more with the limit (packages/gateway/heaps.blood, tests in heaps_tests.blood); upstream also limits `serve` and `dashboard`
- [x] CLI-581 `runtime.disk_reserve_mb` = 16 (strict int >= 0; false/null/invalid = none) (hermes_cli/config_schema.py:402)
- [x] CLI-582 `max_concurrent_sessions` = `None` (hermes_cli/config_defaults.py:40)
- [x] CLI-583 `max_live_sessions` = `16` (hermes_cli/config_defaults.py:44)
- [x] CLI-584 `session.terminal_continue` = True (hermes_cli/config_schema.py:444)
- [x] CLI-585 `session_search.allow_cross_profile` = `True` (hermes_cli/config_defaults.py:48)
- [x] CLI-586 `attachments.storage` = 'hermes-home' (hermes-home|workspace) (hermes_cli/config_schema.py:457)
- [x] CLI-587 `agent.max_turns` = `None` (hermes_cli/config_defaults.py:60)
- [x] CLI-588 `agent.budget_warning_ratio` = `None` (hermes_cli/config_defaults.py:63)
- [x] CLI-589 `agent.run_budget_seconds` = `None` (hermes_cli/config_defaults.py:67)
- [x] CLI-590 `agent.gateway_timeout` = `1800` (hermes_cli/config_defaults.py:70)
- [x] CLI-591 `agent.gateway_turn_lease_timeout` = `5` (hermes_cli/config_defaults.py:74)
- [x] CLI-592 `agent.agent_cache.max_size` = `128` (hermes_cli/config_defaults.py:78)
- [x] CLI-593 `agent.agent_cache.idle_ttl_secs` = `3600` (hermes_cli/config_defaults.py:79)
- [x] CLI-594 `agent.agent_cache.memory_high_mb` = `'auto'` (hermes_cli/config_defaults.py:83)
- [x] CLI-595 `agent.agent_cache.max_evictions_per_pass` = `16` (hermes_cli/config_defaults.py:86)
- [x] CLI-596 `agent.agent_cache.protect_recent` = `8` (hermes_cli/config_defaults.py:87)
- [x] CLI-597 `agent.restart_drain_timeout` = `0` (hermes_cli/config_defaults.py:93)
- [x] CLI-598 `agent.cron_drain_timeout` = `30` (hermes_cli/config_defaults.py:99)
- [x] CLI-599 `agent.restart_after_turn_timeout` = `1800` (hermes_cli/config_defaults.py:105)
- [x] CLI-600 `agent.build_wait_timeout` = `600` (hermes_cli/config_defaults.py:110)
- [x] CLI-601 `agent.api_max_retries` = `3` (hermes_cli/config_defaults.py:113)
- [x] CLI-602 `agent.codex_request_compression` = `True` (hermes_cli/config_defaults.py:114)
- [x] CLI-603 `agent.codex_websocket` = `True` (hermes_cli/config_defaults.py:115)
- [x] CLI-604 `agent.auto_recovery_cycles` = `5` (hermes_cli/config_defaults.py:119)
- [x] CLI-605 `agent.offline_wait_minutes` = `360` (hermes_cli/config_defaults.py:120)
- [x] CLI-606 `agent.stream_drain_timeout` = `2.0` (hermes_cli/config_defaults.py:125)
- [x] CLI-607 `agent.empty_response_guard.enabled` = `True` (hermes_cli/config_defaults.py:131)
- [x] CLI-608 `agent.service_tier` = `''` (hermes_cli/config_defaults.py:135)
- [x] CLI-609 `agent.fast_auto_seconds` = `60` (hermes_cli/config_defaults.py:136)
- [x] CLI-610 `agent.text_verbosity` = `''` (hermes_cli/config_defaults.py:138)
- [x] CLI-611 `agent.daybreak` = `False` (hermes_cli/config_defaults.py:139)
- [x] CLI-612 `agent.tool_use_enforcement` = `'auto'` (hermes_cli/config_defaults.py:142)
- [x] CLI-613 `agent.execution_guidance` = `'auto'` (hermes_cli/config_defaults.py:144)
- [x] CLI-614 `agent.intent_ack_continuation` = `'auto'` (hermes_cli/config_defaults.py:150)
- [x] CLI-615 `agent.stall_guards` = `True` (hermes_cli/config_defaults.py:155)
- [x] CLI-616 `agent.task_completion_guidance` = `True` (hermes_cli/config_defaults.py:158)
- [x] CLI-617 `agent.parallel_tool_call_guidance` = `True` (hermes_cli/config_defaults.py:162)
- [x] CLI-618 `agent.environment_probe` = `True` (hermes_cli/config_defaults.py:166)
- [x] CLI-619 `agent.bot_mode_protocol` = `True` (hermes_cli/config_defaults.py:168)
- [x] CLI-620 `agent.environment_hint` = `''` (hermes_cli/config_defaults.py:172)
- [x] CLI-621 `agent.coding_context` = `'auto'` (hermes_cli/config_defaults.py:179)
- [x] CLI-622 `agent.coding_instructions` = `''` (hermes_cli/config_defaults.py:183)
- [x] CLI-623 `agent.verify_guidance` = `True` (hermes_cli/config_defaults.py:187)
- [x] CLI-624 `agent.max_verify_nudges` = `3` (hermes_cli/config_defaults.py:189)
- [x] CLI-625 `agent.verify_on_stop` = `False` (hermes_cli/config_defaults.py:195)
- [x] CLI-626 `agent.gateway_timeout_warning` = `900` (hermes_cli/config_defaults.py:197)
- [x] CLI-627 `agent.clarify_timeout` = `90` (hermes_cli/config_defaults.py:204)
- [x] CLI-628 `agent.gateway_notify_interval` = `180` (hermes_cli/config_defaults.py:207)
- [x] CLI-629 `agent.session_stall_timeout` = `300` (hermes_cli/config_defaults.py:214)
- [x] CLI-630 `agent.sanitizer_heal_escalation_threshold` = `3` (hermes_cli/config_defaults.py:220)
- [x] CLI-631 `agent.reconnect_attention_after` = `7200` (hermes_cli/config_defaults.py:224)
- [x] CLI-632 `agent.gateway_auto_continue_freshness` = `3600` (hermes_cli/config_defaults.py:229)
- [x] CLI-633 `agent.gateway_startup_restore_drain_timeout` = `30` (hermes_cli/config_defaults.py:235)
- [x] CLI-634 `agent.gateway_startup_warmup_timeout` = `20` (hermes_cli/config_defaults.py:240)
- [x] CLI-635 `agent.local_stream_stale_timeout` = `900` (hermes_cli/config_defaults.py:244)
- [x] CLI-636 `agent.stream_max_lifetime` = `0` (hermes_cli/config_defaults.py:245)
- [x] CLI-637 `agent.image_input_mode` = `'auto'` (hermes_cli/config_defaults.py:251)
- [x] CLI-638 `agent.audio_input_mode` = `'auto'` (hermes_cli/config_defaults.py:251)
- [x] CLI-639 `agent.video_input_mode` = `'auto'` (hermes_cli/config_defaults.py:251)
- [x] CLI-640 `agent.disabled_toolsets` = `[]` (hermes_cli/config_defaults.py:252)
- [x] CLI-641 `agent.reasoning_overrides` = `{}` (hermes_cli/config_defaults.py:255)
- [x] CLI-642 `agent.reasoning_echo` = `False` (hermes_cli/config_defaults.py:261)
- [x] CLI-643 `agent.turn_liveness.timeout_s` = `600.0` (hermes_cli/config_defaults.py:267)
- [x] CLI-644 `agent.turn_liveness.poll_s` = `15.0` (hermes_cli/config_defaults.py:267)
- [x] CLI-645 `terminal.backend` = `'local'` (hermes_cli/config_defaults.py:270)
- [x] CLI-646 `terminal.modal_mode` = `'auto'` (hermes_cli/config_defaults.py:271)
- [x] CLI-647 `terminal.degraded_mode` = `'warn'` (hermes_cli/config_defaults.py:275)
- [x] CLI-648 `terminal.cwd` = `'.'` (hermes_cli/config_defaults.py:276)
- [x] CLI-649 `terminal.temp_dir` = `''` (hermes_cli/config_defaults.py:281)
- [x] CLI-650 `terminal.font_family` = `''` (hermes_cli/config_defaults.py:285)
- [x] CLI-651 `terminal.timeout` = `180` (hermes_cli/config_defaults.py:286)
- [x] CLI-652 `terminal.daemon_term_grace_seconds` = `2.0` (hermes_cli/config_defaults.py:289)
- [x] CLI-653 `terminal.oneshot_completion_wait_seconds` = `600.0` (hermes_cli/config_defaults.py:295)
- [x] CLI-654 `terminal.process_wait_auto_notify` = `True` (hermes_cli/config_defaults.py:296)
- [x] CLI-655 `terminal.env_passthrough` = `[]` (hermes_cli/config_defaults.py:298)
- [x] CLI-656 `terminal.client_env_passthrough` = `[]` (hermes_cli/config_defaults.py:299)
- [x] CLI-657 `terminal.sync_back_max_bytes` = `2 * 1024 * 1024 * 1024` (hermes_cli/config_defaults.py:302)
- [x] CLI-658 `terminal.home_mode` = `'auto'` (hermes_cli/config_defaults.py:306)
- [x] CLI-659 `terminal.shell_init_files` = `[]` (hermes_cli/config_defaults.py:312)
- [x] CLI-660 `terminal.auto_source_bashrc` = `True` (hermes_cli/config_defaults.py:318)
- [x] CLI-661 `terminal.docker_image` = `'nousresearch/hermes-sandbox:desktop'` (hermes_cli/config_defaults.py:322)
- [x] CLI-662 `terminal.docker_forward_env` = `[]` (hermes_cli/config_defaults.py:323)
- [x] CLI-663 `terminal.docker_env` = `{}` (hermes_cli/config_defaults.py:327)
- [x] CLI-664 `terminal.modal_image` = `'nousresearch/hermes-sandbox:desktop'` (hermes_cli/config_defaults.py:328)
- [x] CLI-665 `terminal.daytona_image` = `'nousresearch/hermes-sandbox:desktop'` (hermes_cli/config_defaults.py:329)
- [x] CLI-666 `terminal.vercel_image` = `'vercel/sandbox/universal:latest'` (hermes_cli/config_defaults.py:330)
- [x] CLI-667 `terminal.vercel_runtime` = `''` (hermes_cli/config_defaults.py:331)
- [x] CLI-668 `terminal.container_cpu` = `1` (hermes_cli/config_defaults.py:333)
- [x] CLI-669 `terminal.container_memory` = `5120` (hermes_cli/config_defaults.py:334)
- [x] CLI-670 `terminal.container_disk` = `51200` (hermes_cli/config_defaults.py:335)
- [x] CLI-671 `terminal.container_persistent` = `True` (hermes_cli/config_defaults.py:336)
- [x] CLI-672 `terminal.docker_volumes` = `[]` (hermes_cli/config_defaults.py:340)
- [x] CLI-673 `terminal.docker_mount_cwd_to_workspace` = `False` (hermes_cli/config_defaults.py:341)
- [x] CLI-674 `terminal.docker_network` = `True` (hermes_cli/config_defaults.py:342)
- [x] CLI-675 `terminal.docker_extra_args` = `[]` (hermes_cli/config_defaults.py:343)
- [x] CLI-676 `terminal.docker_shm_size` = `'1g'` (hermes_cli/config_defaults.py:347)
- [x] CLI-677 `terminal.docker_run_as_host_user` = `False` (hermes_cli/config_defaults.py:352)
- [x] CLI-678 `terminal.docker_snap_compat` = `False` (hermes_cli/config_defaults.py:356)
- [x] CLI-679 `terminal.docker_shared_container_key` = `''` (hermes_cli/config_defaults.py:358)
- [x] CLI-680 `terminal.persistent_shell` = `True` (hermes_cli/config_defaults.py:361)
- [x] CLI-681 `terminal.ssh_sync_files` = `True` (hermes_cli/config_defaults.py:362)
- [x] CLI-682 `terminal.ssh_passthrough_env` = `True` (hermes_cli/config_defaults.py:363)
- [x] CLI-683 `web.backend` = `''` (hermes_cli/config_defaults.py:366)
- [x] CLI-684 `web.search_backend` = `''` (hermes_cli/config_defaults.py:367)
- [x] CLI-685 `web.extract_backend` = `''` (hermes_cli/config_defaults.py:368)
- [x] CLI-686 `web.extract_char_limit` = `15000` (hermes_cli/config_defaults.py:370)
- [x] CLI-687 `web.keyless_fallback` = `True` (hermes_cli/config_defaults.py:374)
- [x] CLI-688 `web.keyless_rescue` = `True` (hermes_cli/config_defaults.py:378)
- [x] CLI-689 `web.provider_tier` = `{}` (hermes_cli/config_defaults.py:384)
- [x] CLI-690 `web.cache_enabled` = `True` (hermes_cli/config_defaults.py:388)
- [x] CLI-691 `web.cache_ttl_minutes` = `20` (hermes_cli/config_defaults.py:389)
- [x] CLI-692 `web.cache_exempt_hosts` = `[]` (hermes_cli/config_defaults.py:393)
- [x] CLI-693 `browser.inactivity_timeout` = `120` (hermes_cli/config_defaults.py:402)
- [x] CLI-694 `browser.command_timeout` = `30` (hermes_cli/config_defaults.py:405)
- [x] CLI-695 `browser.headed` = `False` (hermes_cli/config_defaults.py:407)
- [x] CLI-696 `browser.allow_private_urls` = `False` (hermes_cli/config_defaults.py:408)
- [x] CLI-697 `browser.engine` = `'auto'` (hermes_cli/config_defaults.py:412)
- [x] CLI-698 `browser.executable_path` = `''` (hermes_cli/config_defaults.py:415)
- [x] CLI-699 `browser.chromium_sandbox` = `'auto'` (hermes_cli/config_defaults.py:416)
- [x] CLI-700 `browser.user_data_dir` = `''` (hermes_cli/config_defaults.py:418)
- [x] CLI-701 `browser.chromium_args` = `[]` (hermes_cli/config_defaults.py:419)
- [x] CLI-702 `browser.auto_local_for_private_urls` = `True` (hermes_cli/config_defaults.py:421)
- [x] CLI-703 `browser.cdp_url` = `''` (hermes_cli/config_defaults.py:422)
- [x] CLI-704 `browser.use_real_profile` = `False` (hermes_cli/config_defaults.py:431)
- [x] CLI-705 `browser.real_profile_autoclose` = `False` (hermes_cli/config_defaults.py:436)
- [x] CLI-706 `browser.real_profile_browser` = `''` (hermes_cli/config_defaults.py:440)
- [x] CLI-707 `browser.real_profile_pin` = `''` (hermes_cli/config_defaults.py:441)
- [x] CLI-708 `browser.dialog_policy` = `'must_respond'` (hermes_cli/config_defaults.py:445)
- [x] CLI-709 `browser.dialog_timeout_s` = `300` (hermes_cli/config_defaults.py:446)
- [x] CLI-710 `browser.camofox` = `{}` (hermes_cli/config_defaults.py:449)
- [x] CLI-711 `worktree_min_free_gb` = `2` (hermes_cli/config_defaults.py:451)
- [x] CLI-712 `worktrees.archive_dirty` = `True` (hermes_cli/config_defaults.py:457)
- [x] CLI-713 `worktrees.archive_max_file_mb` = `50` (hermes_cli/config_defaults.py:459)
- [x] CLI-714 `worktrees.archive_retention_days` = `30` (hermes_cli/config_defaults.py:461)
- [x] CLI-715 `worktrees.max_total_gb` = `0` (hermes_cli/config_defaults.py:464)
- [x] CLI-716 `worktrees.install_state_retention_days` = `14` (hermes_cli/config_defaults.py:465)
- [x] CLI-717 `checkpoints.enabled` = `False` (hermes_cli/config_defaults.py:471)
- [x] CLI-718 `checkpoints.max_snapshots` = `20` (hermes_cli/config_defaults.py:473)
- [x] CLI-719 `checkpoints.max_total_size_mb` = `500` (hermes_cli/config_defaults.py:476)
- [x] CLI-720 `checkpoints.max_file_size_mb` = `10` (hermes_cli/config_defaults.py:478)
- [x] CLI-721 `checkpoints.auto_prune` = `True` (hermes_cli/config_defaults.py:486)
- [x] CLI-722 `checkpoints.retention_days` = `7` (hermes_cli/config_defaults.py:487)
- [x] CLI-723 `checkpoints.min_interval_hours` = `24` (hermes_cli/config_defaults.py:488)
- [x] CLI-724 `context_file_max_chars` = `None` (hermes_cli/config_defaults.py:493)
- [x] CLI-725 `context_file_read_timeout` = `5.0` (hermes_cli/config_defaults.py:496)
- [x] CLI-726 `file_read_max_chars` = `100000` (hermes_cli/config_defaults.py:499)
- [x] CLI-727 `mcp_discovery_timeout` = `1.5` (hermes_cli/config_defaults.py:505)
- [x] CLI-728 `mcp_single_query_discovery_timeout` = `15.0` (hermes_cli/config_defaults.py:510)
- [x] CLI-729 `mcp.auto_reload_on_config_change` = `True` (hermes_cli/config_defaults.py:516)
- [x] CLI-730 `mcp.discovery_concurrency` = `4` (hermes_cli/config_defaults.py:521)
- [x] CLI-731 `tool_output.max_bytes` = `50000` (hermes_cli/config_defaults.py:526)
- [x] CLI-732 `tool_output.max_lines` = `2000` (hermes_cli/config_defaults.py:526)
- [x] CLI-733 `tool_output.max_line_length` = `2000` (hermes_cli/config_defaults.py:526)
- [x] CLI-734 `tool_loop_guardrails.warnings_enabled` = `True` (hermes_cli/config_defaults.py:530)
- [x] CLI-735 `tool_loop_guardrails.hard_stop_enabled` = `False` (hermes_cli/config_defaults.py:531)
- [x] CLI-736 `tool_loop_guardrails.non_interactive_hard_stop_enabled` = `True` (hermes_cli/config_defaults.py:534)
- [x] CLI-737 `tool_loop_guardrails.warn_after.exact_failure` = `2` (hermes_cli/config_defaults.py:535)
- [x] CLI-738 `tool_loop_guardrails.warn_after.same_tool_failure` = `3` (hermes_cli/config_defaults.py:535)
- [x] CLI-739 `tool_loop_guardrails.warn_after.idempotent_no_progress` = `2` (hermes_cli/config_defaults.py:535)
- [x] CLI-740 `tool_loop_guardrails.hard_stop_after.exact_failure` = `5` (hermes_cli/config_defaults.py:537)
- [x] CLI-741 `tool_loop_guardrails.hard_stop_after.same_tool_failure` = `8` (hermes_cli/config_defaults.py:537)
- [x] CLI-742 `tool_loop_guardrails.hard_stop_after.idempotent_no_progress` = `5` (hermes_cli/config_defaults.py:537)
- [x] CLI-743 `tool_loop_guardrails.loop_caps.max_web_searches` = `50` (hermes_cli/config_defaults.py:543)
- [x] CLI-744 `tool_loop_guardrails.loop_caps.max_subagents` = `50` (hermes_cli/config_defaults.py:544)
- [x] CLI-745 `compression.enabled` = `True` (hermes_cli/config_defaults.py:549)
- [x] CLI-746 `compression.checkpoint_required` = `False` (hermes_cli/config_defaults.py:552)
- [x] CLI-747 `compression.progress_notices` = `False` (hermes_cli/config_defaults.py:556)
- [x] CLI-748 `compression.threshold` = `0.5` (hermes_cli/config_defaults.py:560)
- [x] CLI-749 `compression.threshold_tokens` = `None` (hermes_cli/config_defaults.py:564)
- [x] CLI-750 `compression.target_ratio` = `0.2` (hermes_cli/config_defaults.py:566)
- [x] CLI-751 `compression.tail_mode` = `'lean'` (hermes_cli/config_defaults.py:571)
- [x] CLI-752 `compression.protect_last_n` = `20` (hermes_cli/config_defaults.py:574)
- [x] CLI-753 `compression.min_tail_user_messages` = `1` (hermes_cli/config_defaults.py:577)
- [x] CLI-754 `compression.max_attempts` = `3` (hermes_cli/config_defaults.py:580)
- [x] CLI-755 `compression.proactive_prune_tokens` = `0` (hermes_cli/config_defaults.py:586)
- [x] CLI-756 `compression.proactive_prune_min_result_chars` = `8000` (hermes_cli/config_defaults.py:589)
- [x] CLI-757 `compression.proactive_prune_min_reclaim_tokens` = `4096` (hermes_cli/config_defaults.py:592)
- [x] CLI-758 `compression.hygiene_hard_message_limit` = `5000` (hermes_cli/config_defaults.py:594)
- [x] CLI-759 `compression.hygiene_timeout_seconds` = `30` (hermes_cli/config_defaults.py:597)
- [x] CLI-760 `compression.hygiene_total_ceiling_seconds` = `600` (hermes_cli/config_defaults.py:600)
- [x] CLI-761 `compression.hygiene_failure_cooldown_seconds` = `300` (hermes_cli/config_defaults.py:601)
- [x] CLI-762 `compression.hygiene_max_turn_hold_seconds` = `10` (hermes_cli/config_defaults.py:606)
- [x] CLI-763 `compression.context_timeout_seconds` = `120` (hermes_cli/config_defaults.py:612)
- [x] CLI-764 `compression.context_total_ceiling_seconds` = `600` (hermes_cli/config_defaults.py:617)
- [x] CLI-765 `compression.context_hard_ceiling_seconds` = `0` (hermes_cli/config_defaults.py:617)
- [x] CLI-766 `compression.protect_first_n` = `3` (hermes_cli/config_defaults.py:620)
- [x] CLI-767 `compression.abort_on_summary_failure` = `False` (hermes_cli/config_defaults.py:624)
- [x] CLI-768 `compression.codex_gpt55_autoraise` = `True` (hermes_cli/config_defaults.py:629)
- [x] CLI-769 `compression.codex_gpt55_autoraise_notice` = `True` (hermes_cli/config_defaults.py:631)
- [x] CLI-770 `compression.codex_app_server_auto` = `'native'` (hermes_cli/config_defaults.py:635)
- [x] CLI-771 `compression.codex_responses_native` = `'auto'` (hermes_cli/config_defaults.py:638)
- [x] CLI-772 `compression.codex_responses_compact_threshold` = `None` (hermes_cli/config_defaults.py:641)
- [x] CLI-773 `compression.model_thresholds` = `{}` (hermes_cli/config_defaults.py:647)
- [x] CLI-774 `compression.idle_compact_after_seconds` = `0` (hermes_cli/config_defaults.py:651)
- [x] CLI-775 `compression.prepare_ahead` = `True` (hermes_cli/config_defaults.py:653)
- [x] CLI-776 `prompt_caching.cache_ttl` = `'auto'` (hermes_cli/config_defaults.py:659)
- [x] CLI-777 `prompt_caching.route_ttl_ceilings` = `{}` (hermes_cli/config_defaults.py:659)
- [x] CLI-778 `openrouter.response_cache` = `True` (hermes_cli/config_defaults.py:666)
- [x] CLI-779 `openrouter.response_cache_ttl` = `300` (hermes_cli/config_defaults.py:666)
- [x] CLI-780 `openrouter.min_coding_score` = `0.65` (hermes_cli/config_defaults.py:666)
- [x] CLI-781 `bedrock.region` = `''` (hermes_cli/config_defaults.py:668)
- [x] CLI-782 `bedrock.discovery.enabled` = `True` (hermes_cli/config_defaults.py:670)
- [x] CLI-783 `bedrock.discovery.provider_filter` = `[]` (hermes_cli/config_defaults.py:671)
- [x] CLI-784 `bedrock.discovery.refresh_interval` = `3600` (hermes_cli/config_defaults.py:672)
- [x] CLI-785 `bedrock.guardrail.guardrail_identifier` = `''` (hermes_cli/config_defaults.py:677)
- [x] CLI-786 `bedrock.guardrail.guardrail_version` = `''` (hermes_cli/config_defaults.py:678)
- [x] CLI-787 `bedrock.guardrail.stream_processing_mode` = `'async'` (hermes_cli/config_defaults.py:679)
- [x] CLI-788 `bedrock.guardrail.trace` = `'disabled'` (hermes_cli/config_defaults.py:680)
- [x] CLI-789 `auxiliary.transient_retries` = `2` (hermes_cli/config_defaults.py:699)
- [x] CLI-790 `auxiliary.free_only` = `False` (hermes_cli/config_defaults.py:703)
- [x] CLI-791 `auxiliary.openrouter_model` = `''` (hermes_cli/config_defaults.py:707)
- [x] CLI-792 `auxiliary.stream_only_base_urls` = `[]` (hermes_cli/config_defaults.py:711)
- [x] CLI-793 `auxiliary.vision.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=120, extra_body={}, reasoning_effort='', download_timeout=30 (hermes_cli/config_defaults.py:716)
- [x] CLI-794 `auxiliary.compression.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=120, extra_body={}, reasoning_effort='', no_progress_timeout=None (hermes_cli/config_defaults.py:721)
- [x] CLI-795 `auxiliary.approval.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=30, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:722)
- [x] CLI-796 `auxiliary.review.provider` = `'auto'` (hermes_cli/config_defaults.py:726)
- [x] CLI-797 `auxiliary.review.model` = `''` (hermes_cli/config_defaults.py:726)
- [x] CLI-798 `auxiliary.review.base_url` = `''` (hermes_cli/config_defaults.py:726)
- [x] CLI-799 `auxiliary.review.api_key` = `''` (hermes_cli/config_defaults.py:726)
- [x] CLI-800 `auxiliary.review.api_mode` = `''` (hermes_cli/config_defaults.py:726)
- [x] CLI-801 `auxiliary.mcp.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=30, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:727)
- [x] CLI-802 `auxiliary.title_generation.enabled` = `True` (hermes_cli/config_defaults.py:730)
- [x] CLI-803 `auxiliary.title_generation.model_upgrade_enabled` = `True` (hermes_cli/config_defaults.py:731)
- [x] CLI-804 `auxiliary.title_generation.provider` = `'auto'` (hermes_cli/config_defaults.py:733)
- [x] CLI-805 `auxiliary.title_generation.model` = `''` (hermes_cli/config_defaults.py:734)
- [x] CLI-806 `auxiliary.title_generation.prefer_fast_model` = `False` (hermes_cli/config_defaults.py:735)
- [x] CLI-807 `auxiliary.title_generation.base_url` = `''` (hermes_cli/config_defaults.py:736)
- [x] CLI-808 `auxiliary.title_generation.api_key` = `''` (hermes_cli/config_defaults.py:737)
- [x] CLI-809 `auxiliary.title_generation.timeout` = `30` (hermes_cli/config_defaults.py:738)
- [x] CLI-810 `auxiliary.title_generation.extra_body` = `{}` (hermes_cli/config_defaults.py:739)
- [x] CLI-811 `auxiliary.title_generation.reasoning_effort` = `''` (hermes_cli/config_defaults.py:740)
- [x] CLI-812 `auxiliary.title_generation.language` = `''` (hermes_cli/config_defaults.py:741)
- [x] CLI-813 `auxiliary.memory_query_rewrite.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=8, extra_body={} (hermes_cli/config_defaults.py:743)
- [x] CLI-814 `auxiliary.tts_audio_tags.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=30, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:744)
- [x] CLI-815 `auxiliary.voice_chat.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=120, extra_body={} (plus the extra keys listed after it) (hermes_cli/config_defaults.py:745)
- [x] CLI-816 `auxiliary.voice_chat.reasoning_effort` = `'none'` (hermes_cli/config_defaults.py:745)
- [x] CLI-817 `auxiliary.triage_specifier.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=120, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:747)
- [x] CLI-818 `auxiliary.kanban_decomposer.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=180, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:748)
- [x] CLI-819 `auxiliary.profile_describer.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=60, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:749)
- [x] CLI-820 `auxiliary.goal_judge.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=60, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:750)
- [x] CLI-821 `auxiliary.group_router.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=20, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:751)
- [x] CLI-822 `auxiliary.curator.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=600, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:754)
- [x] CLI-823 `auxiliary.monitor.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=60, extra_body={}, reasoning_effort='' (hermes_cli/config_defaults.py:755)
- [x] CLI-824 `auxiliary.background_review.enabled` = `True` (hermes_cli/config_defaults.py:766)
- [x] CLI-825 `auxiliary.background_review.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=120, extra_body={}, reasoning_effort='' (plus the extra keys listed after it) (hermes_cli/config_defaults.py:766)
- [x] CLI-826 `auxiliary.moa_reference.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=900, extra_body={} (hermes_cli/config_defaults.py:769)
- [x] CLI-827 `auxiliary.moa_aggregator.{provider,model,base_url,api_key,timeout,extra_body,...}`: provider='auto', model='', base_url='', api_key='', timeout=900, extra_body={} (hermes_cli/config_defaults.py:770)
- [x] CLI-828 `display.compact` = `False` (hermes_cli/config_defaults.py:774)
- [x] CLI-829 `display.personality` = `''` (hermes_cli/config_defaults.py:775)
- [x] CLI-830 `display.resume_display` = `'full'` (hermes_cli/config_defaults.py:776)
- [x] CLI-831 `display.resume_exchanges` = `10` (hermes_cli/config_defaults.py:778)
- [x] CLI-832 `display.resume_max_user_chars` = `300` (hermes_cli/config_defaults.py:779)
- [x] CLI-833 `display.resume_max_assistant_chars` = `200` (hermes_cli/config_defaults.py:780)
- [x] CLI-834 `display.resume_max_assistant_lines` = `3` (hermes_cli/config_defaults.py:781)
- [x] CLI-835 `display.resume_skip_tool_only` = `True` (hermes_cli/config_defaults.py:784)
- [x] CLI-836 `display.busy_input_mode` = `'interrupt'` (hermes_cli/config_defaults.py:785)
- [x] CLI-837 `display.busy_steer_ack_enabled` = `True` (hermes_cli/config_defaults.py:788)
- [x] CLI-838 `display.cli_multiline_shortcuts` = `True` (hermes_cli/config_defaults.py:792)
- [x] CLI-839 `display.interface` = `'cli'` (hermes_cli/config_defaults.py:795)
- [x] CLI-840 `display.cli_layout` = `'modern'` (hermes_cli/config_defaults.py:795)
- [x] CLI-841 `display.answer_wrap` = `'word'` (hermes_cli/config_defaults.py:795)
- [x] CLI-842 `display.tui_native` = `False` (hermes_cli/config_defaults.py:798)
- [x] CLI-843 `display.tui_auto_resume_recent` = `False` (hermes_cli/config_defaults.py:801)
- [x] CLI-844 `display.resume_last_session` = `True` (hermes_cli/config_defaults.py:803)
- [x] CLI-845 `display.tui_agents_nudge` = `True` (hermes_cli/config_defaults.py:805)
- [x] CLI-846 `display.bell_on_complete` = `False` (hermes_cli/config_defaults.py:806)
- [x] CLI-847 `display.prompt_suggestions` = `True` (hermes_cli/config_defaults.py:806)
- [x] CLI-848 `display.bell_on_prompt` = `False` (hermes_cli/config_defaults.py:807)
- [x] CLI-849 `display.program_status` = `True` (hermes_cli/config_defaults.py:808)
- [x] CLI-850 `display.program_resume` = `True` (hermes_cli/config_defaults.py:808)
- [x] CLI-851 `display.show_reasoning` = `True` (hermes_cli/config_defaults.py:810)
- [x] CLI-852 `display.reasoning_full` = `False` (hermes_cli/config_defaults.py:813)
- [x] CLI-853 `display.memory_notifications` = `'on'` (hermes_cli/config_defaults.py:817)
- [x] CLI-854 `display.background_process_notifications` = `'concise'` (hermes_cli/config_defaults.py:821)
- [x] CLI-855 `display.streaming` = `False` (hermes_cli/config_defaults.py:822)
- [x] CLI-856 `display.timestamps` = `False` (hermes_cli/config_defaults.py:823)
- [x] CLI-857 `display.timestamp_format` = `'%H:%M'` (hermes_cli/config_defaults.py:824)
- [x] CLI-858 `display.final_response_markdown` = `'strip'` (hermes_cli/config_defaults.py:825)
- [x] CLI-859 `display.persistent_output` = `True` (hermes_cli/config_defaults.py:828)
- [x] CLI-860 `display.persistent_output_max_lines` = `200` (hermes_cli/config_defaults.py:829)
- [x] CLI-861 `display.cli_rebuild_scrollback_on_redraw` = `False` (hermes_cli/config_defaults.py:832)
- [x] CLI-862 `display.persist_prompts` = `True` (hermes_cli/config_defaults.py:833)
- [x] CLI-863 `display.inline_diffs` = `True` (hermes_cli/config_defaults.py:834)
- [x] CLI-864 `display.inline_images` = `'auto'` (hermes_cli/config_defaults.py:835)
- [x] CLI-865 `display.credits_notices` = `True` (hermes_cli/config_defaults.py:838)
- [x] CLI-866 `display.turn_completion_explainer` = `True` (hermes_cli/config_defaults.py:842)
- [x] CLI-867 `display.battery` = `False` (hermes_cli/config_defaults.py:843)
- [x] CLI-868 `display.focus_view` = `False` (hermes_cli/config_defaults.py:847)
- [x] CLI-869 `display.focus_saved_tool_progress` = `'all'` (hermes_cli/config_defaults.py:848)
- [x] CLI-870 `display.skin` = `'default'` (hermes_cli/config_defaults.py:849)
- [x] CLI-871 `display.language` = `'en'` (hermes_cli/config_defaults.py:852)
- [x] CLI-872 `display.tui_status_indicator` = `'kaomoji'` (hermes_cli/config_defaults.py:854)
- [x] CLI-873 `display.cli_refresh_interval` = `1.0` (hermes_cli/config_defaults.py:859)
- [x] CLI-874 `display.vim_mode` = `False` (hermes_cli/config_defaults.py:862)
- [x] CLI-875 `display.user_message_preview.first_lines` = `2` (hermes_cli/config_defaults.py:864)
- [x] CLI-876 `display.user_message_preview.last_lines` = `2` (hermes_cli/config_defaults.py:865)
- [x] CLI-877 `display.interim_assistant_messages` = `True` (hermes_cli/config_defaults.py:869)
- [x] CLI-878 `display.suppress_warning_notifications` = `False` (hermes_cli/config_defaults.py:872)
- [x] CLI-879 `display.show_commentary` = `True` (hermes_cli/config_defaults.py:875)
- [x] CLI-880 `display.tool_progress_command` = `False` (hermes_cli/config_defaults.py:876)
- [x] CLI-881 `display.tool_preview_length` = `0` (hermes_cli/config_defaults.py:879)
- [x] CLI-882 `display.friendly_tool_labels` = `True` (hermes_cli/config_defaults.py:882)
- [x] CLI-883 `display.turn_summary` = `True` (hermes_cli/config_defaults.py:885)
- [x] CLI-884 `display.spinner_token_flow` = `True` (hermes_cli/config_defaults.py:887)
- [x] CLI-885 `display.tool_progress_grouping` = `'accumulate'` (hermes_cli/config_defaults.py:891)
- [x] CLI-886 `display.status_phrases` = `{}` (hermes_cli/config_defaults.py:896)
- [x] CLI-887 `display.reasoning_style` = `'code'` (hermes_cli/config_defaults.py:900)
- [x] CLI-888 `display.ephemeral_system_ttl` = `0` (hermes_cli/config_defaults.py:904)
- [x] CLI-889 `display.platforms.telegram.streaming` = `True` (hermes_cli/config_defaults.py:910)
- [x] CLI-890 `display.platforms.discord.streaming` = `False` (hermes_cli/config_defaults.py:911)
- [x] CLI-891 `display.platforms.slack.streaming` = `False` (hermes_cli/config_defaults.py:912)
- [x] CLI-892 `display.runtime_footer.enabled` = `False` (hermes_cli/config_defaults.py:917)
- [x] CLI-893 `display.runtime_footer.fields` = `['model', 'context_pct', 'cwd']` (hermes_cli/config_defaults.py:920)
- [x] CLI-894 `display.status_bar.fields` = `[]` (hermes_cli/config_defaults.py:930)
- [x] CLI-895 `display.pet.enabled` = `False` (hermes_cli/config_defaults.py:935)
- [x] CLI-896 `display.pet.slug` = `''` (hermes_cli/config_defaults.py:936)
- [x] CLI-897 `display.pet.render_mode` = `'auto'` (hermes_cli/config_defaults.py:939)
- [x] CLI-898 `display.pet.scale` = `0.33` (hermes_cli/config_defaults.py:942)
- [x] CLI-899 `display.pet.unicode_cols` = `0` (hermes_cli/config_defaults.py:943)
- [x] CLI-900 `webapp.enabled` = `False` (hermes_cli/config_defaults.py:946)
- [x] CLI-901 `webapp.host` = `'127.0.0.1'` (hermes_cli/config_defaults.py:946)
- [x] CLI-902 `webapp.port` = `9120` (hermes_cli/config_defaults.py:946)
- [x] CLI-903 `webapp.public_url` = `''` (hermes_cli/config_defaults.py:946)
- [x] CLI-904 `webapp.isolate_listener` = `False` (hermes_cli/config_defaults.py:946)
- [x] CLI-905 `dashboard.theme` = `'default'` (hermes_cli/config_defaults.py:949)
- [x] CLI-906 `dashboard.turn_isolation` = `False` (hermes_cli/config_defaults.py:952)
- [x] CLI-907 `dashboard.compute_host_heartbeat_secs` = `15` (hermes_cli/config_defaults.py:953)
- [x] CLI-908 `dashboard.compute_host_respawn_max` = `3` (hermes_cli/config_defaults.py:954)
- [x] CLI-909 `dashboard.show_token_analytics` = `False` (hermes_cli/config_defaults.py:959)
- [x] CLI-910 `dashboard.trusted_proxies` = `[]` (hermes_cli/config_defaults.py:962)
- [x] CLI-911 `dashboard.hsts` = `False` (hermes_cli/config_defaults.py:963)
- [x] CLI-912 `dashboard.ws_ping_interval` = `20.0` (hermes_cli/config_defaults.py:966)
- [x] CLI-913 `dashboard.ws_ping_timeout` = `20.0` (hermes_cli/config_defaults.py:966)
- [x] CLI-914 `dashboard.replay_coalesce_deltas` = `True` (hermes_cli/config_defaults.py:967)
- [x] CLI-915 `dashboard.ws_orphan_reap_grace_s` = `20.0` (hermes_cli/config_defaults.py:970)
- [x] CLI-916 `dashboard.ws_orphan_activity_stale_s` = `600.0` (hermes_cli/config_defaults.py:974)
- [x] CLI-917 `dashboard.startup_orphan_sweep` = `True` (hermes_cli/config_defaults.py:982)
- [x] CLI-918 `dashboard.oauth.client_id` = `''` (hermes_cli/config_defaults.py:987)
- [x] CLI-919 `dashboard.oauth.portal_url` = `''` (hermes_cli/config_defaults.py:988)
- [x] CLI-920 `dashboard.basic_auth.username` = `''` (hermes_cli/config_defaults.py:997)
- [x] CLI-921 `dashboard.basic_auth.password_hash` = `''` (hermes_cli/config_defaults.py:998)
- [x] CLI-922 `dashboard.basic_auth.password` = `''` (hermes_cli/config_defaults.py:999)
- [x] CLI-923 `dashboard.basic_auth.secret` = `''` (hermes_cli/config_defaults.py:1000)
- [x] CLI-924 `dashboard.basic_auth.session_ttl_seconds` = `0` (hermes_cli/config_defaults.py:1001)
- [x] CLI-925 `dashboard.session_token_auth.enabled` = `True` (hermes_cli/config_defaults.py:1003)
- [x] CLI-926 `dashboard.drain_auth.scope` = `'drain'` (hermes_cli/config_defaults.py:1006)
- [x] CLI-927 `dashboard.drain_auth.min_secret_chars` = `43` (hermes_cli/config_defaults.py:1006)
- [x] CLI-928 `dashboard.public_url` = `''` (hermes_cli/config_defaults.py:1013)
- [x] CLI-929 `privacy.redact_pii` = `False` (hermes_cli/config_defaults.py:1018)
- [x] CLI-930 `privacy.private_account_usage` = `False` (hermes_cli/config_defaults.py:1018)
- [x] CLI-931 `tts.provider` = `'edge'` (hermes_cli/config_defaults.py:1026)
- [x] CLI-932 `tts.keep_warm_seconds` = `60` (hermes_cli/config_defaults.py:1030)
- [x] CLI-933 `tts.streaming.min_len` = `20` (hermes_cli/config_defaults.py:1034)
- [x] CLI-934 `tts.edge.voice` = `'en-US-AriaNeural'` (hermes_cli/config_defaults.py:1038)
- [x] CLI-935 `tts.elevenlabs.voice_id` = `'pNInz6obpgDQGcFmaJgB'` (hermes_cli/config_defaults.py:1041)
- [x] CLI-936 `tts.elevenlabs.model_id` = `'eleven_multilingual_v2'` (hermes_cli/config_defaults.py:1042)
- [x] CLI-937 `tts.openai.model` = `'gpt-4o-mini-tts'` (hermes_cli/config_defaults.py:1045)
- [x] CLI-938 `tts.openai.voice` = `''` (hermes_cli/config_defaults.py:1048)
- [x] CLI-939 `tts.openai.instructions` = `'Speak warmly and conversationally, at a natural, relaxed pace.'` (hermes_cli/config_defaults.py:1049)
- [x] CLI-940 `tts.openai.consent_attestation` = `''` (hermes_cli/config_defaults.py:1051)
- [x] CLI-941 `tts.openai.pcm_sample_rate` = `24000` (hermes_cli/config_defaults.py:1054)
- [x] CLI-942 `tts.gemini.model` = `'gemini-3.8-flash-tts'` (hermes_cli/config_defaults.py:1057)
- [x] CLI-943 `tts.gemini.voice` = `'Kore'` (hermes_cli/config_defaults.py:1058)
- [x] CLI-944 `tts.gemini.audio_tags` = `False` (hermes_cli/config_defaults.py:1059)
- [x] CLI-945 `tts.gemini.persona_prompt_file` = `''` (hermes_cli/config_defaults.py:1061)
- [x] CLI-946 `tts.gemini.style` = `''` (hermes_cli/config_defaults.py:1062)
- [x] CLI-947 `tts.xai.voice_id` = `'eve'` (hermes_cli/config_defaults.py:1065)
- [x] CLI-948 `tts.xai.language` = `'en'` (hermes_cli/config_defaults.py:1066)
- [x] CLI-949 `tts.xai.speed` = `1.0` (hermes_cli/config_defaults.py:1067)
- [x] CLI-950 `tts.xai.auto_speech_tags` = `False` (hermes_cli/config_defaults.py:1068)
- [x] CLI-951 `tts.xai.optimize_streaming_latency` = `0` (hermes_cli/config_defaults.py:1069)
- [x] CLI-952 `tts.xai.sample_rate` = `24000` (hermes_cli/config_defaults.py:1070)
- [x] CLI-953 `tts.xai.bit_rate` = `128000` (hermes_cli/config_defaults.py:1071)
- [x] CLI-954 `tts.mistral.model` = `'voxtral-mini-tts-2603'` (hermes_cli/config_defaults.py:1074)
- [x] CLI-955 `tts.mistral.voice_id` = `'c69964a6-ab8b-4f8a-9465-ec0925096ec8'` (hermes_cli/config_defaults.py:1075)
- [x] CLI-956 `tts.minimax.model` = `'speech-02-hd'` (hermes_cli/config_defaults.py:1077)
- [x] CLI-957 `tts.minimax.voice_id` = `'English_expressive_narrator'` (hermes_cli/config_defaults.py:1077)
- [x] CLI-958 `tts.kittentts.model` = `'KittenML/kitten-tts-nano-0.8-int8'` (hermes_cli/config_defaults.py:1079)
- [x] CLI-959 `tts.kittentts.voice` = `'Jasper'` (hermes_cli/config_defaults.py:1080)
- [x] CLI-960 `tts.neutts.ref_audio` = `''` (hermes_cli/config_defaults.py:1083)
- [x] CLI-961 `tts.neutts.ref_text` = `''` (hermes_cli/config_defaults.py:1084)
- [x] CLI-962 `tts.neutts.model` = `'neuphonic/neutts-air-q4-gguf'` (hermes_cli/config_defaults.py:1085)
- [x] CLI-963 `tts.neutts.device` = `'cpu'` (hermes_cli/config_defaults.py:1086)
- [x] CLI-964 `tts.piper.voice` = `'en_US-lessac-medium'` (hermes_cli/config_defaults.py:1093)
- [x] CLI-965 `tts.deepinfra.model` = `''` (hermes_cli/config_defaults.py:1096)
- [x] CLI-966 `tts.deepinfra.voice` = `'default'` (hermes_cli/config_defaults.py:1097)
- [x] CLI-967 `stt.enabled` = `True` (hermes_cli/config_defaults.py:1103)
- [x] CLI-968 `stt.echo_transcripts` = `True` (hermes_cli/config_defaults.py:1105)
- [x] CLI-969 `stt.language` = `'en'` (hermes_cli/config_defaults.py:1109)
- [x] CLI-970 `stt.streaming` = `False` (hermes_cli/config_defaults.py:1110)
- [x] CLI-971 `stt.cloud_trim_silence` = `True` (hermes_cli/config_defaults.py:1112)
- [x] CLI-972 `stt.cloud_trim_threshold_db` = `-40` (hermes_cli/config_defaults.py:1113)
- [x] CLI-973 `stt.cloud_trim_keep_ms` = `300` (hermes_cli/config_defaults.py:1114)
- [x] CLI-974 `stt.local.model` = `'tinyasr'` (hermes_cli/config_defaults.py:1116)
- [x] CLI-975 `stt.local.language` = `''` (hermes_cli/config_defaults.py:1117)
- [x] CLI-976 `stt.local.initial_prompt` = `''` (hermes_cli/config_defaults.py:1118)
- [x] CLI-977 `stt.local.vad` = `True` (hermes_cli/config_defaults.py:1122)
- [x] CLI-978 `stt.local.vad_min_silence_ms` = `500` (hermes_cli/config_defaults.py:1123)
- [x] CLI-979 `stt.local.no_speech_prob_threshold` = `0.6` (hermes_cli/config_defaults.py:1124)
- [x] CLI-980 `stt.local.logprob_threshold` = `-1.0` (hermes_cli/config_defaults.py:1125)
- [x] CLI-981 `stt.local.unload_after_idle_seconds` = `0` (hermes_cli/config_defaults.py:1126)
- [x] CLI-982 `stt.groq.model` = `'whisper-large-v3-turbo'` (hermes_cli/config_defaults.py:1129)
- [x] CLI-983 `stt.groq.language` = `''` (hermes_cli/config_defaults.py:1130)
- [x] CLI-984 `stt.openai.model` = `'whisper-1'` (hermes_cli/config_defaults.py:1134)
- [x] CLI-985 `stt.openai.streaming_model` = `'gpt-live-transcribe'` (hermes_cli/config_defaults.py:1135)
- [x] CLI-986 `stt.openai.language` = `''` (hermes_cli/config_defaults.py:1136)
- [x] CLI-987 `stt.openai.timeout` = `60` (hermes_cli/config_defaults.py:1137)
- [x] CLI-988 `stt.openai.max_retries` = `1` (hermes_cli/config_defaults.py:1138)
- [x] CLI-989 `stt.mistral.model` = `'voxtral-mini-latest'` (hermes_cli/config_defaults.py:1141)
- [x] CLI-990 `stt.mistral.language` = `''` (hermes_cli/config_defaults.py:1142)
- [x] CLI-991 `stt.xai.model` = `''` (hermes_cli/config_defaults.py:1145)
- [x] CLI-992 `stt.xai.language` = `''` (hermes_cli/config_defaults.py:1146)
- [x] CLI-993 `stt.elevenlabs.model_id` = `'scribe_v2'` (hermes_cli/config_defaults.py:1149)
- [x] CLI-994 `stt.elevenlabs.language_code` = `''` (hermes_cli/config_defaults.py:1150)
- [x] CLI-995 `stt.elevenlabs.tag_audio_events` = `False` (hermes_cli/config_defaults.py:1151)
- [x] CLI-996 `stt.elevenlabs.diarize` = `False` (hermes_cli/config_defaults.py:1152)
- [x] CLI-997 `stt.deepinfra.model` = `''` (hermes_cli/config_defaults.py:1155)
- [x] CLI-998 `stt.gemini.model` = `'gemini-transcribe-1'` (hermes_cli/config_defaults.py:1157)
- [x] CLI-999 `stt.gemini.language` = `''` (hermes_cli/config_defaults.py:1157)
- [x] CLI-1000 `stt.gemini.mode` = `'verbatim'` (hermes_cli/config_defaults.py:1157)
- [x] CLI-1001 `voice.voice_chat_mode` = `'auto'` (hermes_cli/config_defaults_voice.py:21)
- [x] CLI-1002 `voice.greeting` = `True` (hermes_cli/config_defaults_voice.py:23)
- [x] CLI-1003 `voice.gpt_live.auth` = `'auto'` (hermes_cli/config_defaults_voice.py:32)
- [x] CLI-1004 `voice.gpt_live.model` = `''` (hermes_cli/config_defaults_voice.py:35)
- [x] CLI-1005 `voice.gpt_live.voice` = `'cedar'` (hermes_cli/config_defaults_voice.py:36)
- [x] CLI-1006 `voice.gpt_live.instructions` = `''` (hermes_cli/config_defaults_voice.py:38)
- [x] CLI-1007 `voice.grok_live.auth` = `'auto'` (hermes_cli/config_defaults_voice.py:44)
- [x] CLI-1008 `voice.grok_live.model` = `'grok-voice-latest'` (hermes_cli/config_defaults_voice.py:45)
- [x] CLI-1009 `voice.grok_live.voice` = `'ara'` (hermes_cli/config_defaults_voice.py:46)
- [x] CLI-1010 `voice.grok_live.instructions` = `''` (hermes_cli/config_defaults_voice.py:48)
- [x] CLI-1011 `voice.grok_live.full_duplex` = `False` (hermes_cli/config_defaults_voice.py:55)
- [x] CLI-1012 `voice.grok_live.idle_pause_seconds` = `120` (hermes_cli/config_defaults_voice.py:58)
- [x] CLI-1013 `voice.grok_live.discord` = `False` (hermes_cli/config_defaults_voice.py:61)
- [x] CLI-1014 `voice.grok_live.require_wake_name` = `'auto'` (hermes_cli/config_defaults_voice.py:65)
- [x] CLI-1015 `voice.grok_live.wake_names` = `[]` (hermes_cli/config_defaults_voice.py:66)
- [x] CLI-1016 `voice.grok_live.discord_text_mirror` = `False` (hermes_cli/config_defaults_voice.py:69)
- [x] CLI-1017 `voice.gemini_live.model` = `'gemini-3.8-live'` (hermes_cli/config_defaults_voice.py:72)
- [x] CLI-1018 `voice.gemini_live.voice` = `'Kore'` (hermes_cli/config_defaults_voice.py:73)
- [x] CLI-1019 `voice.gemini_live.instructions` = `''` (hermes_cli/config_defaults_voice.py:75)
- [x] CLI-1020 `voice.gemini_live.google_search` = `False` (hermes_cli/config_defaults_voice.py:77)
- [x] CLI-1021 `voice.gemini_live.turn_detection` = `'balanced'` (hermes_cli/config_defaults_voice.py:78)
- [x] CLI-1022 `voice.elevenlabs_live.model` = `'eleven_realtime_v1_mini'` (hermes_cli/config_defaults_voice.py:82)
- [x] CLI-1023 `voice.elevenlabs_live.voice` = `'brian'` (hermes_cli/config_defaults_voice.py:83)
- [x] CLI-1024 `voice.elevenlabs_live.instructions` = `''` (hermes_cli/config_defaults_voice.py:85)
- [x] CLI-1025 `voice.record_key` = `'ctrl+b'` (hermes_cli/config_defaults_voice.py:88)
- [x] CLI-1026 `voice.submit_mode` = `'direct'` (hermes_cli/config_defaults_voice.py:89)
- [x] CLI-1027 `voice.max_recording_seconds` = `120` (hermes_cli/config_defaults_voice.py:90)
- [x] CLI-1028 `voice.input_device` = `None` (hermes_cli/config_defaults_voice.py:93)
- [x] CLI-1029 `voice.output_device` = `None` (hermes_cli/config_defaults_voice.py:94)
- [x] CLI-1030 `voice.auto_tts` = `False` (hermes_cli/config_defaults_voice.py:95)
- [x] CLI-1031 `voice.auto_tts_mode` = `'all'` (hermes_cli/config_defaults_voice.py:96)
- [x] CLI-1032 `voice.client_direct` = `True` (hermes_cli/config_defaults_voice.py:99)
- [x] CLI-1033 `voice.concise_responses` = `True` (hermes_cli/config_defaults_voice.py:101)
- [x] CLI-1034 `voice.instructions` = `''` (hermes_cli/config_defaults_voice.py:104)
- [x] CLI-1035 `voice.beep_enabled` = `True` (hermes_cli/config_defaults_voice.py:105)
- [x] CLI-1036 `voice.beep_volume` = `0.3` (hermes_cli/config_defaults_voice.py:106)
- [x] CLI-1037 `voice.thinking_sound` = `True` (hermes_cli/config_defaults_voice.py:107)
- [x] CLI-1038 `voice.silence_threshold` = `200` (hermes_cli/config_defaults_voice.py:108)
- [x] CLI-1039 `voice.silence_duration` = `3.0` (hermes_cli/config_defaults_voice.py:109)
- [x] CLI-1040 `voice.barge_in` = `True` (hermes_cli/config_defaults_voice.py:110)
- [x] CLI-1041 `voice.barge_in_grace_seconds` = `0.5` (hermes_cli/config_defaults_voice.py:112)
- [x] CLI-1042 `voice.barge_in_threshold_multiplier` = `3.0` (hermes_cli/config_defaults_voice.py:114)
- [x] CLI-1043 `voice.streaming_stt` = `'auto'` (hermes_cli/config_defaults_voice.py:119)
- [x] CLI-1044 `voice.endpoint_ms` = `600` (hermes_cli/config_defaults_voice.py:123)
- [x] CLI-1045 `voice.endpoint_max_ms` = `1400` (hermes_cli/config_defaults_voice.py:124)
- [x] CLI-1046 `voice.stop_phrases` = `['stop']` (hermes_cli/config_defaults_voice.py:127)
- [x] CLI-1047 `vision.embed_target_bytes` = `256 * 1024` (hermes_cli/config_defaults.py:1165)
- [x] CLI-1048 `vision.max_calls_per_image` = `None` (hermes_cli/config_defaults.py:1169)
- [x] CLI-1049 `vision.replay_recent_images` = `3` (hermes_cli/config_defaults.py:1170)
- [x] CLI-1050 `wake_word.enabled` = `False` (hermes_cli/config_defaults.py:1175)
- [x] CLI-1051 `wake_word.surface` = `'auto'` (hermes_cli/config_defaults.py:1176)
- [x] CLI-1052 `wake_word.input_device` = `None` (hermes_cli/config_defaults.py:1177)
- [x] CLI-1053 `wake_word.capture` = `'auto'` (hermes_cli/config_defaults.py:1178)
- [x] CLI-1054 `wake_word.provider` = `'auto'` (hermes_cli/config_defaults.py:1181)
- [x] CLI-1055 `wake_word.phrase` = `'hey hermes'` (hermes_cli/config_defaults.py:1184)
- [x] CLI-1056 `wake_word.sensitivity` = `0.6` (hermes_cli/config_defaults.py:1185)
- [x] CLI-1057 `wake_word.confirmation_frames` = `3` (hermes_cli/config_defaults.py:1188)
- [x] CLI-1058 `wake_word.start_new_session` = `True` (hermes_cli/config_defaults.py:1189)
- [x] CLI-1059 `wake_word.profile_routing` = `True` (hermes_cli/config_defaults.py:1191)
- [x] CLI-1060 `wake_word.openwakeword.model` = `'hey_hermes'` (hermes_cli/config_defaults.py:1195)
- [x] CLI-1061 `wake_word.sherpa.model_dir` = `''` (hermes_cli/config_defaults.py:1199)
- [x] CLI-1062 `wake_word.porcupine.keyword` = `'jarvis'` (hermes_cli/config_defaults.py:1203)
- [x] CLI-1063 `human_delay.mode` = `'off'` (hermes_cli/config_defaults.py:1207)
- [x] CLI-1064 `human_delay.min_ms` = `800` (hermes_cli/config_defaults.py:1207)
- [x] CLI-1065 `human_delay.max_ms` = `2500` (hermes_cli/config_defaults.py:1207)
- [x] CLI-1066 `context.engine` = `'compressor'` (hermes_cli/config_defaults.py:1213)
- [x] CLI-1067 `context.memory_trim.enabled` = `True` (hermes_cli/config_defaults.py:1216) — the gateway gives freed memory back once in the cooldown (tests in packages/gateway/heaps_tests.blood)
- [x] CLI-1068 `context.memory_trim.cooldown_seconds` = `60.0` (hermes_cli/config_defaults.py:1217)
- [x] CLI-1069 `context.memory_trim.log_every_n` = `1` (hermes_cli/config_defaults.py:1218)
- [x] CLI-1070 `context.memory_trim.info_log_min_delta_mb` = `0.0` (hermes_cli/config_defaults.py:1220)
- [x] CLI-1071 `memory.memory_enabled` = `True` (hermes_cli/config_defaults.py:1224)
- [x] CLI-1072 `memory.user_profile_enabled` = `True` (hermes_cli/config_defaults.py:1225)
- [x] CLI-1073 `memory.prefetch_spill_enabled` = `False` (hermes_cli/config_defaults.py:1226)
- [x] CLI-1074 `memory.write_approval` = `False` (hermes_cli/config_defaults.py:1230)
- [x] CLI-1075 `memory.memory_char_limit` = `2200` (hermes_cli/config_defaults.py:1231)
- [x] CLI-1076 `memory.user_char_limit` = `1375` (hermes_cli/config_defaults.py:1232)
- [x] CLI-1077 `memory.nudge_interval` = `10` (hermes_cli/config_defaults.py:1234)
- [x] CLI-1078 `memory.provider` = `''` (hermes_cli/config_defaults.py:1237)
- [x] CLI-1079 `delegation.backend` = `'default'` (hermes_cli/config_defaults.py:1241)
- [x] CLI-1080 `delegation.backends` = `{}` (hermes_cli/config_defaults.py:1242)
- [x] CLI-1081 `delegation.model` = `''` (hermes_cli/config_defaults.py:1243)
- [x] CLI-1082 `delegation.provider` = `''` (hermes_cli/config_defaults.py:1244)
- [x] CLI-1083 `delegation.fallback_providers` = `None` (hermes_cli/config_defaults.py:1249)
- [x] CLI-1084 `delegation.base_url` = `''` (hermes_cli/config_defaults.py:1250)
- [x] CLI-1085 `delegation.api_key` = `''` (hermes_cli/config_defaults.py:1251)
- [x] CLI-1086 `delegation.api_mode` = `''` (hermes_cli/config_defaults.py:1255)
- [x] CLI-1087 `delegation.request_overrides` = `{}` (hermes_cli/config_defaults.py:1260)
- [x] CLI-1088 `delegation.compression_threshold_tokens` = `0` (hermes_cli/config_defaults.py:1268)
- [x] CLI-1089 `delegation.inherit_mcp_toolsets` = `True` (hermes_cli/config_defaults.py:1270)
- [x] CLI-1090 `delegation.max_iterations` = `None` (hermes_cli/config_defaults.py:1272)
- [x] CLI-1091 `delegation.max_summary_chars` = `24000` (hermes_cli/config_defaults.py:1277)
- [x] CLI-1092 `delegation.child_timeout_seconds` = `0` (hermes_cli/config_defaults.py:1281)
- [x] CLI-1093 `delegation.reasoning_effort` = `''` (hermes_cli/config_defaults.py:1283)
- [x] CLI-1094 `delegation.max_concurrent_children` = `10` (hermes_cli/config_defaults.py:1285)
- [x] CLI-1095 `delegation.prefix_stagger_seconds` = `0` (hermes_cli/config_defaults.py:1286)
- [x] CLI-1096 `delegation.independent_completions` = `False` (hermes_cli/config_defaults.py:1288)
- [x] CLI-1097 `delegation.gateway_mode` = `'auto'` (hermes_cli/config_defaults.py:1289)
- [x] CLI-1098 `delegation.max_spawn_depth` = `1` (hermes_cli/config_defaults.py:1291)
- [x] CLI-1099 `delegation.orchestrator_enabled` = `True` (hermes_cli/config_defaults.py:1292)
- [x] CLI-1100 `delegation.oneshot_max_children` = `2` (hermes_cli/config_defaults.py:1295)
- [x] CLI-1101 `delegation.subagent_auto_approve` = `False` (hermes_cli/config_defaults.py:1299)
- [x] CLI-1102 `delegation.surface_child_process_notifications` = `False` (hermes_cli/config_defaults.py:1303)
- [x] CLI-1103 `delegation.resumable_ttl_hours` = `48` (hermes_cli/config_defaults.py:1304)
- [x] CLI-1104 `delegation.max_resumable` = `32` (hermes_cli/config_defaults.py:1304)
- [x] CLI-1105 `delegation.auto_resume` = `False` (hermes_cli/config_defaults.py:1304)
- [x] CLI-1106 `delegation.auto_resume_deadline_minutes` = `360` (hermes_cli/config_defaults.py:1304)
- [x] CLI-1107 `prefill_messages_file` = `''` (hermes_cli/config_defaults.py:1308)
- [x] CLI-1108 `goals.max_turns` = `250` (hermes_cli/config_defaults.py:1315)
- [x] CLI-1109 `loops.min_interval_seconds` = `30` (hermes_cli/config_defaults.py:1321)
- [x] CLI-1110 `loops.max_ticks` = `100` (hermes_cli/config_defaults.py:1322)
- [x] CLI-1111 `loops.self_paced_floor_seconds` = `60` (hermes_cli/config_defaults.py:1323)
- [x] CLI-1112 `loops.self_paced_ceiling_seconds` = `900` (hermes_cli/config_defaults.py:1324)
- [x] CLI-1113 `moa.default_preset` = `'default'` (hermes_cli/config_defaults.py:1330)
- [x] CLI-1114 `moa.active_preset` = `''` (hermes_cli/config_defaults.py:1331)
- [x] CLI-1115 `moa.save_traces` = `False` (hermes_cli/config_defaults.py:1334)
- [x] CLI-1116 `moa.trace_dir` = `''` (hermes_cli/config_defaults.py:1335)
- [x] CLI-1117 `moa.privacy_filter` = `''` (hermes_cli/config_defaults.py:1343)
- [x] CLI-1118 `moa.presets.default.reference_models` = `[{'provider': 'openai-codex', 'model': 'gpt-6.1-sol'}, {'provider': 'openrouter', 'model': 'deepseek/deepseek-v4-pro'}]` (hermes_cli/config_defaults.py:1346)
- [x] CLI-1119 `moa.presets.default.aggregator.provider` = `'openrouter'` (hermes_cli/config_defaults.py:1350)
- [x] CLI-1120 `moa.presets.default.aggregator.model` = `'anthropic/claude-opus-4.8'` (hermes_cli/config_defaults.py:1350)
- [x] CLI-1121 `moa.presets.default.enabled` = `True` (hermes_cli/config_defaults.py:1352)
- [x] CLI-1122 `skills.external_dirs` = `[]` (hermes_cli/config_defaults.py:1359)
- [x] CLI-1123 `skills.index_desc_limit` = `60` (hermes_cli/config_defaults.py:1360)
- [x] CLI-1124 `skills.create_dir` = `''` (hermes_cli/config_defaults.py:1363)
- [x] CLI-1125 `skills.project_discovery` = `True` (hermes_cli/config_defaults.py:1366)
- [x] CLI-1126 `skills.trusted_project_dirs` = `[]` (hermes_cli/config_defaults.py:1368)
- [x] CLI-1127 `skills.auto_load` = `[]` (hermes_cli/config_defaults.py:1372)
- [x] CLI-1128 `skills.template_vars` = `True` (hermes_cli/config_defaults.py:1374)
- [x] CLI-1129 `skills.inline_shell` = `False` (hermes_cli/config_defaults.py:1377)
- [x] CLI-1130 `skills.inline_shell_timeout` = `10` (hermes_cli/config_defaults.py:1378)
- [x] CLI-1131 `skills.guard_agent_created` = `False` (hermes_cli/config_defaults.py:1382)
- [x] CLI-1132 `skills.tier1_advisory` = `True` (hermes_cli/config_defaults.py:1387)
- [x] CLI-1133 `skills.write_approval` = `False` (hermes_cli/config_defaults.py:1391)
- [x] CLI-1134 `skills.ledger` = `True` (hermes_cli/config_defaults.py:1396)
- [x] CLI-1135 `skills.ledger_max_bytes` = `5 * 1024 * 1024` (hermes_cli/config_defaults.py:1400)
- [x] CLI-1136 `curator.enabled` = `True` (hermes_cli/config_defaults.py:1408)
- [x] CLI-1137 `curator.interval_hours` = `24 * 7` (hermes_cli/config_defaults.py:1409)
- [x] CLI-1138 `curator.min_idle_hours` = `2` (hermes_cli/config_defaults.py:1410)
- [x] CLI-1139 `curator.stale_after_days` = `14` (hermes_cli/config_defaults.py:1411)
- [x] CLI-1140 `curator.archive_after_days` = `30` (hermes_cli/config_defaults.py:1412)
- [x] CLI-1141 `curator.consolidate` = `False` (hermes_cli/config_defaults.py:1415)
- [x] CLI-1142 `curator.prune_builtins` = `False` (hermes_cli/config_defaults.py:1420)
- [x] CLI-1143 `curator.archive_ttl_days` = `0` (hermes_cli/config_defaults.py:1423)
- [x] CLI-1144 `curator.backup.enabled` = `True` (hermes_cli/config_defaults.py:1428)
- [x] CLI-1145 `curator.backup.keep` = `2` (hermes_cli/config_defaults.py:1429)
- [x] CLI-1146 `timezone` = `''` (hermes_cli/config_defaults.py:1433)
- [x] CLI-1147 `slack.require_mention` = `True` (hermes_cli/config_defaults.py:1436)
- [x] CLI-1148 `slack.free_response_channels` = `''` (hermes_cli/config_defaults.py:1437)
- [x] CLI-1149 `slack.allowed_channels` = `''` (hermes_cli/config_defaults.py:1438)
- [x] CLI-1150 `slack.require_mention_channels` = `''` (hermes_cli/config_defaults.py:1439)
- [x] CLI-1151 `slack.ignore_other_user_mentions` = `False` (hermes_cli/config_defaults.py:1442)
- [x] CLI-1152 `slack.thread_require_mention` = `False` (hermes_cli/config_defaults.py:1443)
- [x] CLI-1153 `slack.channel_prompts` = `{}` (hermes_cli/config_defaults.py:1444)
- [x] CLI-1154 `discord.require_mention` = `True` (hermes_cli/config_defaults.py:1448)
- [x] CLI-1155 `discord.free_response_channels` = `''` (hermes_cli/config_defaults.py:1449)
- [x] CLI-1156 `discord.allowed_channels` = `''` (hermes_cli/config_defaults.py:1450)
- [x] CLI-1157 `discord.auto_thread` = `True` (hermes_cli/config_defaults.py:1451)
- [x] CLI-1158 `discord.free_response_auto_thread` = `False` (hermes_cli/config_defaults.py:1454)
- [x] CLI-1159 `discord.thread_require_mention` = `False` (hermes_cli/config_defaults.py:1455)
- [x] CLI-1160 `discord.bots_require_inline_mention` = `True` (hermes_cli/config_defaults.py:1458)
- [x] CLI-1161 `discord.history_backfill` = `True` (hermes_cli/config_defaults.py:1461)
- [x] CLI-1162 `discord.history_backfill_limit` = `50` (hermes_cli/config_defaults.py:1462)
- [x] CLI-1163 `discord.missed_message_backfill.enabled` = `False` (hermes_cli/config_defaults.py:1465)
- [x] CLI-1164 `discord.missed_message_backfill.channels` = `''` (hermes_cli/config_defaults.py:1466)
- [x] CLI-1165 `discord.missed_message_backfill.window_seconds` = `21600` (hermes_cli/config_defaults.py:1467)
- [x] CLI-1166 `discord.missed_message_backfill.limit` = `100` (hermes_cli/config_defaults.py:1468)
- [x] CLI-1167 `discord.missed_message_backfill.max_dispatches` = `10` (hermes_cli/config_defaults.py:1469)
- [x] CLI-1168 `discord.missed_message_backfill.max_attempts` = `3` (hermes_cli/config_defaults.py:1470)
- [x] CLI-1169 `discord.reactions` = `True` (hermes_cli/config_defaults.py:1472)
- [x] CLI-1170 `discord.websocket_liveness_interval_seconds` = `15` (hermes_cli/config_defaults.py:1475)
- [x] CLI-1171 `discord.websocket_liveness_failure_threshold` = `2` (hermes_cli/config_defaults.py:1476)
- [x] CLI-1172 `discord.websocket_heartbeat_ack_max_age_seconds` = `60` (hermes_cli/config_defaults.py:1477)
- [x] CLI-1173 `discord.websocket_max_latency_seconds` = `30` (hermes_cli/config_defaults.py:1478)
- [x] CLI-1174 `discord.websocket_event_max_silence_seconds` = `14400` (hermes_cli/config_defaults.py:1481)
- [x] CLI-1175 `discord.channel_prompts` = `{}` (hermes_cli/config_defaults.py:1483)
- [x] CLI-1176 `discord.dm_role_auth_guild` = `''` (hermes_cli/config_defaults.py:1487)
- [x] CLI-1177 `discord.server_actions` = `''` (hermes_cli/config_defaults.py:1492)
- [x] CLI-1178 `discord.allow_any_attachment` = `False` (hermes_cli/config_defaults.py:1495)
- [x] CLI-1179 `discord.max_attachment_bytes` = `33554432` (hermes_cli/config_defaults.py:1498)
- [x] CLI-1180 `discord.allow_all_mentions_in_direct_sends` = `False` (hermes_cli/config_defaults.py:1499)
- [x] CLI-1181 `discord.approval_mentions` = `False` (hermes_cli/config_defaults.py:1502)
- [x] CLI-1182 `discord.voice_channel_inactivity_timeout_seconds` = `300` (hermes_cli/config_defaults.py:1504)
- [x] CLI-1183 `discord.voice_playback_timeout_seconds` = `120` (hermes_cli/config_defaults.py:1507)
- [x] CLI-1184 `discord.voice_fx.enabled` = `False` (hermes_cli/config_defaults.py:1511)
- [x] CLI-1185 `discord.voice_fx.ambient_enabled` = `True` (hermes_cli/config_defaults.py:1512)
- [x] CLI-1186 `discord.voice_fx.ambient_path` = `''` (hermes_cli/config_defaults.py:1513)
- [x] CLI-1187 `discord.voice_fx.ambient_gain` = `0.18` (hermes_cli/config_defaults.py:1514)
- [x] CLI-1188 `discord.voice_fx.duck_gain` = `0.06` (hermes_cli/config_defaults.py:1515)
- [x] CLI-1189 `discord.voice_fx.speech_gain` = `1.0` (hermes_cli/config_defaults.py:1516)
- [x] CLI-1190 `discord.voice_fx.ack_enabled` = `True` (hermes_cli/config_defaults.py:1517)
- [x] CLI-1191 `discord.voice_fx.ack_phrases` = `['Let me look into that.', 'One moment.', 'Checking on that now.', 'Give me a sec.', 'On it.']` (hermes_cli/config_defaults.py:1518)
- [x] CLI-1192 `whatsapp` = `{}` (hermes_cli/config_defaults.py:1528)
- [x] CLI-1193 `telegram.reactions` = `False` (hermes_cli/config_defaults.py:1533)
- [x] CLI-1194 `telegram.channel_prompts` = `{}` (hermes_cli/config_defaults.py:1535)
- [x] CLI-1195 `telegram.allowed_chats` = `''` (hermes_cli/config_defaults.py:1536)
- [x] CLI-1196 `telegram.extra.rich_messages` = `False` (hermes_cli/config_defaults.py:1540)
- [x] CLI-1197 `telegram.extra.rich_drafts` = `False` (hermes_cli/config_defaults.py:1542)
- [x] CLI-1198 `telegram.extra.plain_drafts` = `False` (hermes_cli/config_defaults.py:1542)
- [x] CLI-1199 `telegram.extra.allow_cjk_rich_messages` = `False` (hermes_cli/config_defaults.py:1545)
- [x] CLI-1200 `telegram.extra.dm_topic_auto_transfer` = `False` (hermes_cli/config_defaults.py:1546)
- [x] CLI-1201 `mattermost.require_mention` = `True` (hermes_cli/config_defaults.py:1551)
- [x] CLI-1202 `mattermost.free_response_channels` = `''` (hermes_cli/config_defaults.py:1552)
- [x] CLI-1203 `mattermost.allowed_channels` = `''` (hermes_cli/config_defaults.py:1553)
- [x] CLI-1204 `mattermost.channel_prompts` = `{}` (hermes_cli/config_defaults.py:1554)
- [x] CLI-1205 `matrix.require_mention` = `True` (hermes_cli/config_defaults.py:1558)
- [x] CLI-1206 `matrix.free_response_rooms` = `''` (hermes_cli/config_defaults.py:1559)
- [x] CLI-1207 `matrix.allowed_rooms` = `''` (hermes_cli/config_defaults.py:1560)
- [x] CLI-1208 `approvals.mode` = `'smart'` (hermes_cli/config_defaults.py:1582)
- [x] CLI-1209 `approvals.timeout` = `300` (hermes_cli/config_defaults.py:1583)
- [x] CLI-1210 `approvals.discord_prompt_timeout` = `300` (hermes_cli/config_defaults.py:1584)
- [x] CLI-1211 `approvals.cron_mode` = `'deny'` (hermes_cli/config_defaults.py:1585)
- [x] CLI-1212 `approvals.single_query_mode` = `'deny'` (hermes_cli/config_defaults.py:1586)
- [x] CLI-1213 `approvals.unattended_mode` = `'deny'` (hermes_cli/config_defaults.py:1587)
- [x] CLI-1214 `approvals.smart_policy` = `''` (hermes_cli/config_defaults.py:1589)
- [x] CLI-1215 `approvals.denial_breaker_threshold` = `3` (hermes_cli/config_defaults.py:1591)
- [x] CLI-1216 `approvals.deny` = `[]` (hermes_cli/config_defaults.py:1595)
- [x] CLI-1217 `approvals.tools` = `{}` (hermes_cli/config_defaults.py:1595)
- [x] CLI-1218 `approvals.approvers` = `['*']` (hermes_cli/config_defaults.py:1597)
- [x] CLI-1219 `approvals.approvers_only` = `False` (hermes_cli/config_defaults.py:1598)
- [x] CLI-1220 `approvals.shared_chat_always` = `True` (hermes_cli/config_defaults.py:1599)
- [x] CLI-1221 `approvals.ask_in_local_turns.execute_code` = `False` (hermes_cli/config_defaults.py:1600)
- [x] CLI-1222 `approvals.ask_in_local_turns.browser_exec` = `False` (hermes_cli/config_defaults.py:1600)
- [x] CLI-1223 `approvals.mcp_reload_confirm` = `True` (hermes_cli/config_defaults.py:1602)
- [x] CLI-1224 `approvals.destructive_slash_confirm` = `True` (hermes_cli/config_defaults.py:1604)
- [x] CLI-1225 `command_allowlist` = `[]` (hermes_cli/config_defaults.py:1607)
- [x] CLI-1226 `quick_commands` = `{}` (hermes_cli/config_defaults.py:1609)
- [x] CLI-1227 `platform_hints` = `{}` (hermes_cli/config_defaults.py:1614)
- [x] CLI-1228 `plugins.clone_timeout_seconds` = `300` (hermes_cli/config_defaults.py:1619)
- [x] CLI-1229 `plugins.hook_callback_timeout` = `30` (hermes_cli/config_defaults.py:1622)
- [x] CLI-1230 `plugins.load_timeout_seconds` = `10` (hermes_cli/config_defaults.py:1625)
- [x] CLI-1231 `plugins.auto_update_check_hours` = `24` (hermes_cli/config_defaults.py:1628)
- [x] CLI-1232 `plugins.auto_apply` = `True` (hermes_cli/config_defaults.py:1631)
- [x] CLI-1233 `plugins.system_prompt_sections_max_chars` = `0` (hermes_cli/config_defaults.py:1633)
- [x] CLI-1234 `plugins.isolation` = `'in_process'` (hermes_cli/config_defaults.py:1639)
- [x] CLI-1235 `plugins.host.launcher` = `[]` (hermes_cli/config_defaults.py:1642)
- [x] CLI-1236 `plugins.mcp_tools` = `{}` (hermes_cli/config_defaults.py:1644)
- [x] CLI-1237 `hooks` = `{}` (hermes_cli/config_defaults.py:1650)
- [x] CLI-1238 `hooks_auto_accept` = `False` (hermes_cli/config_defaults.py:1654)
- [x] CLI-1239 `personalities` = `{}` (hermes_cli/config_defaults.py:1657)
- [x] CLI-1240 `auth.adopt_external_logins` = `True` (hermes_cli/config_defaults.py:1663)
- [x] CLI-1241 `auth.inherit_default_logins` = `True` (hermes_cli/config_defaults.py:1665)
- [x] CLI-1242 `auth.codex_login_flow` = `'device_code'` (hermes_cli/config_defaults.py:1671)
- [x] CLI-1243 `security.allow_private_urls` = `False` (hermes_cli/config_defaults.py:1674)
- [x] CLI-1244 `security.fake_ip_ranges` = `[]` (hermes_cli/config_defaults.py:1678)
- [x] CLI-1245 `security.redact_secrets` = `True` (hermes_cli/config_defaults.py:1679)
- [x] CLI-1246 `security.redact_phone_numbers` = `True` (hermes_cli/config_defaults.py:1680)
- [x] CLI-1247 `security.allow_data_training_tiers_noninteractive` = `False` (hermes_cli/config_defaults.py:1682)
- [x] CLI-1248 `security.approval.transport` = `'builtin'` (hermes_cli/config_defaults.py:1687)
- [x] CLI-1249 `security.approval.transport_fallback` = `'deny'` (hermes_cli/config_defaults.py:1687)
- [x] CLI-1250 `security.protected_instruction_files` = `True` (hermes_cli/config_defaults.py:1691)
- [x] CLI-1251 `security.protected_instruction_extra_patterns` = `[]` (hermes_cli/config_defaults.py:1692)
- [x] CLI-1252 `security.website_blocklist.enabled` = `False` (hermes_cli/config_defaults.py:1693)
- [x] CLI-1253 `security.website_blocklist.domains` = `[]` (hermes_cli/config_defaults.py:1693)
- [x] CLI-1254 `security.website_blocklist.shared_files` = `[]` (hermes_cli/config_defaults.py:1693)
- [x] CLI-1255 `security.acked_advisories` = `[]` (hermes_cli/config_defaults.py:1697)
- [x] CLI-1256 `security.allow_lazy_installs` = `True` (hermes_cli/config_defaults.py:1700)
- [x] CLI-1257 `security.require_https_downloads` = `False` (hermes_cli/config_defaults.py:1701)
- [x] CLI-1258 `cron.catch_up_missed` = `True` (hermes_cli/config_defaults.py:1705)
- [x] CLI-1259 `cron.allow_agent_scheduling` = `False` (hermes_cli/config_defaults.py:1708)
- [x] CLI-1260 `cron.proactive` = `True` (hermes_cli/config_defaults.py:1710)
- [x] CLI-1261 `cron.preflight` = `True` (hermes_cli/config_defaults.py:1715)
- [x] CLI-1262 `cron.model` = `''` (hermes_cli/config_defaults.py:1719)
- [x] CLI-1263 `cron.model_provider` = `''` (hermes_cli/config_defaults.py:1722)
- [x] CLI-1264 `cron.provider` = `''` (hermes_cli/config_defaults.py:1727)
- [x] CLI-1265 `cron.chronos.portal_url` = `'https://portal.nousresearch.com'` (hermes_cli/config_defaults.py:1733)
- [x] CLI-1266 `cron.chronos.callback_url` = `''` (hermes_cli/config_defaults.py:1736)
- [x] CLI-1267 `cron.chronos.expected_audience` = `''` (hermes_cli/config_defaults.py:1737)
- [x] CLI-1268 `cron.chronos.nas_jwks_url` = `''` (hermes_cli/config_defaults.py:1740)
- [x] CLI-1269 `cron.wrap_response` = `True` (hermes_cli/config_defaults.py:1744)
- [x] CLI-1270 `cron.delivery.notify` = `True` (hermes_cli/config_defaults.py:1749)
- [x] CLI-1271 `cron.mirror_delivery` = `False` (hermes_cli/config_defaults.py:1758)
- [x] CLI-1272 `cron.max_parallel_jobs` = `None` (hermes_cli/config_defaults.py:1761)
- [x] CLI-1273 `cron.output_retention` = `50` (hermes_cli/config_defaults.py:1764)
- [x] CLI-1274 `cron.script_timeout_seconds` = `3600` (hermes_cli/config_defaults.py:1767)
- [x] CLI-1275 `cron.session_db_timeout_seconds` = `10` (hermes_cli/config_defaults.py:1771)
- [x] CLI-1276 `cron.media_send_timeout_seconds` = `300` (hermes_cli/config_defaults.py:1775)
- [x] CLI-1277 `cron.require_restart_safe_scope` = `False` (hermes_cli/config_defaults.py:1779)
- [x] CLI-1278 `cron.failure_repeat_alert_hours` = `6` (hermes_cli/config_defaults.py:1785)
- [x] CLI-1279 `kanban.auto_subscribe_on_create` = `True` (hermes_cli/config_defaults.py:1794)
- [x] CLI-1280 `kanban.notify_in_gateway` = `True` (hermes_cli/config_defaults.py:1797)
- [x] CLI-1281 `kanban.dispatch_in_gateway` = `True` (hermes_cli/config_defaults.py:1800)
- [x] CLI-1282 `kanban.review_dispatch` = `True` (hermes_cli/config_defaults.py:1803)
- [x] CLI-1283 `kanban.dispatch_interval_seconds` = `60` (hermes_cli/config_defaults.py:1805)
- [x] CLI-1284 `kanban.failure_limit` = `2` (hermes_cli/config_defaults.py:1808)
- [x] CLI-1285 `kanban.worker_log_rotate_bytes` = `2 * 1024 * 1024` (hermes_cli/config_defaults.py:1811)
- [x] CLI-1286 `kanban.worker_log_backup_count` = `1` (hermes_cli/config_defaults.py:1812)
- [x] CLI-1287 `kanban.orchestrator_profile` = `''` (hermes_cli/config_defaults.py:1815)
- [x] CLI-1288 `kanban.default_assignee` = `''` (hermes_cli/config_defaults.py:1818)
- [x] CLI-1289 `kanban.max_in_progress` = `None` (hermes_cli/config_defaults.py:1829)
- [x] CLI-1290 `kanban.max_in_progress_per_profile` = `None` (hermes_cli/config_defaults.py:1836)
- [x] CLI-1291 `kanban.dispatch_profiles` = `None` (hermes_cli/config_defaults.py:1842)
- [x] CLI-1292 `kanban.auto_decompose` = `True` (hermes_cli/config_defaults.py:1845)
- [x] CLI-1293 `kanban.auto_decompose_per_tick` = `3` (hermes_cli/config_defaults.py:1848)
- [x] CLI-1294 `kanban.dispatch_stale_timeout_seconds` = `14400` (hermes_cli/config_defaults.py:1851)
- [x] CLI-1295 `kanban.reconcile_orphans` = `True` (hermes_cli/config_defaults.py:1855)
- [x] CLI-1296 `kanban.done_sub_retention_days` = `30` (hermes_cli/config_defaults.py:1859)
- [x] CLI-1297 `bot_mode.envelope_ttl_seconds` = `900` (hermes_cli/config_defaults.py:1867)
- [x] CLI-1298 `bot_mode.turn_wait_seconds` = `120` (hermes_cli/config_defaults.py:1871)
- [x] CLI-1299 `code_execution.mode` = `'project'` (hermes_cli/config_defaults.py:1878)
- [x] CLI-1300 `code_execution.kernel_idle_timeout` = `1800` (hermes_cli/config_defaults.py:1887)
- [x] CLI-1301 `code_execution.max_session_kernels` = `4` (hermes_cli/config_defaults.py:1888)
- [x] CLI-1302 `tools.tool_search.enabled` = `'auto'` (hermes_cli/config_defaults.py:1903)
- [x] CLI-1303 `tools.tool_search.threshold_pct` = `5` (hermes_cli/config_defaults.py:1906)
- [x] CLI-1304 `tools.tool_search.search_default_limit` = `5` (hermes_cli/config_defaults.py:1908)
- [x] CLI-1305 `tools.tool_search.max_search_limit` = `25` (hermes_cli/config_defaults.py:1910)
- [x] CLI-1306 `tools.tool_search.listing` = `'auto'` (hermes_cli/config_defaults.py:1915)
- [x] CLI-1307 `tools.tool_search.listing_max_tokens` = `4000` (hermes_cli/config_defaults.py:1918)
- [x] CLI-1308 `tools.tool_search.defer` = `['computer_use', 'session_search', 'image_generate', 'todo_list', 'process_manage', 'cronjob_manage', 'browser_vault', 'text_to_speech', 'drive_preview', 'gui_tour', 'desktop_preview', 'annotate_preview', 'manage_catalog', 'show_tip', 'desktop_project', 'close_terminal', 'set_theme', 'read_terminal', 'read_window_below', 'focus_pane']` (hermes_cli/config_defaults.py:1922)
- [x] CLI-1309 `tools.connectors.enabled` = `True` (hermes_cli/config_defaults.py:1934)
- [x] CLI-1310 `logging.level` = `'INFO'` (hermes_cli/config_defaults.py:1937)
- [x] CLI-1311 `logging.max_size_mb` = `5` (hermes_cli/config_defaults.py:1938)
- [x] CLI-1312 `logging.backup_count` = `3` (hermes_cli/config_defaults.py:1939)
- [x] CLI-1313 `model_catalog.enabled` = `True` (hermes_cli/config_defaults.py:1945)
- [x] CLI-1314 `model_catalog.url` = `'https://hermes-assets.nousresearch.com/api/model-catalog.json'` (hermes_cli/config_defaults.py:1946)
- [x] CLI-1315 `model_catalog.ttl_minutes` = `20` (hermes_cli/config_defaults.py:1950)
- [x] CLI-1316 `model_catalog.providers` = `{}` (hermes_cli/config_defaults.py:1953)
- [x] CLI-1317 `model_overrides` = `{}` (hermes_cli/config_defaults.py:1968)
- [x] CLI-1318 `models_dev.url` = `''` (hermes_cli/config_defaults.py:1973)
- [x] CLI-1319 `network.force_ipv4` = `False` (hermes_cli/config_defaults.py:1979)
- [x] CLI-1320 `monitoring.install_id` = `''` (hermes_cli/config_defaults.py:1988)
- [x] CLI-1321 `monitoring.gateway_health_export.enabled` = `False` (hermes_cli/config_defaults.py:1990)
- [x] CLI-1322 `monitoring.gateway_health_export.metrics_enabled` = `True` (hermes_cli/config_defaults.py:1991)
- [x] CLI-1323 `monitoring.gateway_health_export.diagnostic_events_enabled` = `True` (hermes_cli/config_defaults.py:1992)
- [x] CLI-1324 `monitoring.gateway_health_export.warning_error_events_enabled` = `True` (hermes_cli/config_defaults.py:1993)
- [x] CLI-1325 `monitoring.gateway_health_export.export_interval_seconds` = `60` (hermes_cli/config_defaults.py:1994)
- [x] CLI-1326 `monitoring.gateway_health_export.logs_export_interval_seconds` = `5` (hermes_cli/config_defaults.py:1995)
- [x] CLI-1327 `monitoring.gateway_health_export.resource_attributes.service.name` = `'hermes-gateway'` (hermes_cli/config_defaults.py:1997)
- [x] CLI-1328 `monitoring.gateway_health_export.resource_attributes.deployment.environment.name` = `'production'` (hermes_cli/config_defaults.py:1997)
- [x] CLI-1329 `monitoring.export.otlp.enabled` = `False` (hermes_cli/config_defaults.py:2002)
- [x] CLI-1330 `monitoring.export.otlp.endpoint` = `''` (hermes_cli/config_defaults.py:2002)
- [x] CLI-1331 `monitoring.export.otlp.headers_env` = `{}` (hermes_cli/config_defaults.py:2002)
- [x] CLI-1332 `hosted_rooms.discussion.max_rounds` = `3` (hermes_cli/config_defaults.py:2009)
- [x] CLI-1333 `hosted_rooms.discussion.max_messages` = `10` (hermes_cli/config_defaults.py:2010)
- [x] CLI-1334 `gateway.unmanaged_idle_exit_seconds` = `600` (hermes_cli/config_defaults.py:2014)
- [x] CLI-1335 `gateway.api_port` = `0` (hermes_cli/config_defaults.py:2015)
- [x] CLI-1336 `gateway.signal_interrupt_grace_timeout` = `1` (hermes_cli/config_defaults.py:2017)
- [x] CLI-1337 `gateway.service_install_choice` = `None` (hermes_cli/config_defaults.py:2018)
- [x] CLI-1338 `gateway.delivery_ledger` = `True` (hermes_cli/config_defaults.py:2022)
- [x] CLI-1339 `gateway.platform_connect_timeout` = `30` (hermes_cli/config_defaults.py:2029)
- [x] CLI-1340 `gateway.loop_watchdog` = `True` (hermes_cli/config_defaults.py:2034)
- [x] CLI-1341 `gateway.loop_watchdog_probe_interval_s` = `30.0` (hermes_cli/config_defaults.py:2039)
- [x] CLI-1342 `gateway.loop_watchdog_probe_timeout_s` = `10.0` (hermes_cli/config_defaults.py:2040)
- [x] CLI-1343 `gateway.loop_watchdog_max_strikes` = `3` (hermes_cli/config_defaults.py:2041)
- [x] CLI-1344 `gateway.sessiondb_loop_guard` = `'off'` (hermes_cli/config_defaults.py:2043)
- [x] CLI-1345 `gateway.allow_all_users` = `False` (hermes_cli/config_defaults.py:2045)
- [x] CLI-1346 `gateway.bot_loop_guard.enabled` = `True` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1347 `gateway.bot_loop_guard.max_events` = `20` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1348 `gateway.bot_loop_guard.window_seconds` = `300` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1349 `gateway.bot_loop_guard.cooldown_seconds` = `600` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1350 `gateway.bot_loop_guard.max_hops` = `4` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1351 `gateway.bot_loop_guard.bot_replies_expect_reply` = `False` (hermes_cli/config_defaults.py:2047)
- [x] CLI-1352 `gateway.startup_watchdog` = `True` (hermes_cli/config_defaults.py:2052)
- [x] CLI-1353 `gateway.startup_watchdog_timeout_seconds` = `300` (hermes_cli/config_defaults.py:2053)
- [x] CLI-1354 `gateway.write_sessions_json` = `True` (hermes_cli/config_defaults.py:2057)
- [x] CLI-1355 `gateway.multiplex_profiles` = `True` (hermes_cli/config_defaults.py:2082)
- [x] CLI-1356 `gateway.auto_multiplex_migration` = `True` (hermes_cli/config_defaults.py:2089)
- [x] CLI-1357 `gateway.profile_routes` = `[]` (hermes_cli/config_defaults.py:2093)
- [x] CLI-1358 `gateway.scale_to_zero.idle_timeout_minutes` = `2` (hermes_cli/config_defaults.py:2099)
- [x] CLI-1359 `gateway.restart_loop_guard.max_restarts` = `3` (hermes_cli/config_defaults.py:2105)
- [x] CLI-1360 `gateway.restart_loop_guard.window_seconds` = `60` (hermes_cli/config_defaults.py:2105)
- [x] CLI-1361 `gateway.restart_loop_guard.max_gap_seconds` = `300` (hermes_cli/config_defaults.py:2105)
- [x] CLI-1362 `gateway.respawn_storm.max_starts` = `5` (hermes_cli/config_defaults.py:2110)
- [x] CLI-1363 `gateway.respawn_storm.window_seconds` = `120` (hermes_cli/config_defaults.py:2110)
- [x] CLI-1364 `gateway.message_timestamps.enabled` = `False` (hermes_cli/config_defaults.py:2114)
- [x] CLI-1365 `gateway.max_inbound_media_bytes` = `134217728` (hermes_cli/config_defaults.py:2119)
- [x] CLI-1366 `gateway.trust_env` = `True` (hermes_cli/config_defaults.py:2125)
- [x] CLI-1367 `gateway.strict` = `False` (hermes_cli/config_defaults.py:2131)
- [x] CLI-1368 `gateway.media_delivery_allow_dirs` = `[]` (hermes_cli/config_defaults.py:2136)
- [x] CLI-1369 `gateway.trust_recent_files` = `True` (hermes_cli/config_defaults.py:2141)
- [x] CLI-1370 `gateway.trust_recent_files_seconds` = `600` (hermes_cli/config_defaults.py:2144)
- [x] CLI-1371 `gateway.api_server.max_concurrent_runs` = `10` (hermes_cli/config_defaults.py:2149)
- [x] CLI-1372 `gateway.api_server.history_tool_output_max_chars` = `0` (hermes_cli/config_defaults.py:2155)
- [x] CLI-1373 `streaming.enabled` = `False` (hermes_cli/config_defaults.py:2161)
- [x] CLI-1374 `streaming.transport` = `'auto'` (hermes_cli/config_defaults.py:2165)
- [x] CLI-1375 `streaming.edit_interval` = `0.8` (hermes_cli/config_defaults.py:2167)
- [x] CLI-1376 `streaming.buffer_threshold` = `24` (hermes_cli/config_defaults.py:2169)
- [x] CLI-1377 `streaming.cursor` = `' ▉'` (hermes_cli/config_defaults.py:2170)
- [x] CLI-1378 `streaming.fresh_final_after_seconds` = `0.0` (hermes_cli/config_defaults.py:2173)
- [x] CLI-1379 `sessions.auto_prune` = `False` (hermes_cli/config_defaults.py:2185)
- [x] CLI-1380 `sessions.retention_days` = `90` (hermes_cli/config_defaults.py:2187)
- [x] CLI-1381 `sessions.auto_archive` = `False` (hermes_cli/config_defaults.py:2190)
- [x] CLI-1382 `sessions.auto_archive_days` = `3` (hermes_cli/config_defaults.py:2192)
- [x] CLI-1383 `sessions.show_subagents` = `False` (hermes_cli/config_defaults.py:2195)
- [x] CLI-1384 `sessions.vacuum_after_prune` = `True` (hermes_cli/config_defaults.py:2198)
- [x] CLI-1385 `sessions.min_vacuum_interval_days` = `30` (hermes_cli/config_defaults.py:2200)
- [x] CLI-1386 `sessions.min_interval_hours` = `24` (hermes_cli/config_defaults.py:2203)
- [x] CLI-1387 `sessions.fts_optimize_notice` = `'advise'` (hermes_cli/config_defaults.py:2210)
- [x] CLI-1388 `sessions.search_slow_ms` = `1000` (hermes_cli/config_defaults.py:2214)
- [x] CLI-1389 `sessions.max_resume_messages` = `20000` (hermes_cli/config_defaults.py:2218)
- [x] CLI-1390 `sessions.max_export_messages` = `20000` (hermes_cli/config_defaults.py:2221)
- [x] CLI-1391 `sessions.orphan_end_grace_s` = `300.0` (hermes_cli/config_defaults.py:2224)
- [x] CLI-1392 `onboarding.seen` = `{}` (hermes_cli/config_defaults.py:2227)
- [x] CLI-1393 `onboarding.profile_build` = `'ask'` (hermes_cli/config_defaults.py:2228)
- [x] CLI-1394 `onboarding.run` = `None` (hermes_cli/config_defaults.py:2230)
- [x] CLI-1395 `onboarding.step` = `None` (hermes_cli/config_defaults.py:2231)
- [x] CLI-1396 `telemetry.shared_metrics.enabled` = `False` (hermes_cli/config_defaults.py:2238)
- [x] CLI-1397 `telemetry.shared_metrics.send` = `False` (hermes_cli/config_defaults.py:2241)
- [x] CLI-1398 `telemetry.shared_metrics.endpoint` = `'https://telemetry.nousresearch.com/v1/telemetry'` (hermes_cli/config_defaults.py:2244)
- [x] CLI-1399 `doctor.live_probe_timeout` = `10` (hermes_cli/config_defaults.py:2250)
- [x] CLI-1400 `updates.check` = `True` (hermes_cli/config_defaults.py:2255)
- [x] CLI-1401 `updates.pre_update_backup` = `'quick'` (hermes_cli/config_defaults.py:2265)
- [x] CLI-1402 `updates.backup_keep` = `5` (hermes_cli/config_defaults.py:2268)
- [x] CLI-1403 `updates.non_interactive_local_changes` = `'stash'` (hermes_cli/config_defaults.py:2273)
- [x] CLI-1404 `updates.auto_switch_parked_branch` = `True` (hermes_cli/config_defaults.py:2278)
- [x] CLI-1405 `updates.parked_branch_strategy` = `'switch'` (hermes_cli/config_defaults.py:2283)
- [x] CLI-1406 `updates.refresh_cua_driver` = `True` (hermes_cli/config_defaults.py:2286)
- [x] CLI-1407 `lsp.enabled` = `False` (hermes_cli/config_defaults.py:2292)
- [x] CLI-1408 `lsp.wait_mode` = `'document'` (hermes_cli/config_defaults.py:2295)
- [x] CLI-1409 `lsp.wait_timeout` = `5.0` (hermes_cli/config_defaults.py:2296)
- [x] CLI-1410 `lsp.warmup_timeout` = `0.0` (hermes_cli/config_defaults.py:2300)
- [x] CLI-1411 `lsp.broken_retry_seconds` = `0.0` (hermes_cli/config_defaults.py:2304)
- [x] CLI-1412 `lsp.exclude_roots` = `[]` (hermes_cli/config_defaults.py:2309)
- [x] CLI-1413 `lsp.trusted_workspaces` = `[]` (hermes_cli/config_defaults.py:2317)
- [x] CLI-1414 `lsp.install_strategy` = `'manual'` (hermes_cli/config_defaults.py:2320)
- [x] CLI-1415 `lsp.package_manager` = `'npm'` (hermes_cli/config_defaults.py:2325)
- [x] CLI-1416 `lsp.idle_timeout` = `600.0` (hermes_cli/config_defaults.py:2329)
- [x] CLI-1417 `lsp.servers` = `{}` (hermes_cli/config_defaults.py:2336)
- [x] CLI-1418 `x_search.provider` = `None` (hermes_cli/config_defaults.py:2341)
- [x] CLI-1419 `x_search.model` = `'grok-4.5'` (hermes_cli/config_defaults.py:2342)
- [x] CLI-1420 `x_search.reasoning_effort` = `None` (hermes_cli/config_defaults.py:2343)
- [x] CLI-1421 `x_search.timeout_seconds` = `180` (hermes_cli/config_defaults.py:2344)
- [x] CLI-1422 `x_search.retries` = `2` (hermes_cli/config_defaults.py:2345)
- [x] CLI-1423 `vault.key_storage` = `'file'` (hermes_cli/config_defaults.py:2354)
- [x] CLI-1424 `vault.onepassword.enabled` = `True` (hermes_cli/config_defaults.py:2356)
- [x] CLI-1425 `vault.onepassword.account` = `''` (hermes_cli/config_defaults.py:2357)
- [x] CLI-1426 `vault.onepassword.binary_path` = `''` (hermes_cli/config_defaults.py:2358)
- [x] CLI-1427 `vault.onepassword.service_account_token_env` = `'OP_SERVICE_ACCOUNT_TOKEN'` (hermes_cli/config_defaults.py:2360)
- [x] CLI-1428 `vault.bitwarden.enabled` = `True` (hermes_cli/config_defaults.py:2363)
- [x] CLI-1429 `vault.bitwarden.binary_path` = `''` (hermes_cli/config_defaults.py:2364)
- [x] CLI-1430 `secrets.bitwarden.enabled` = `False` (hermes_cli/config_defaults.py:2372)
- [x] CLI-1431 `secrets.bitwarden.access_token_env` = `'BWS_ACCESS_TOKEN'` (hermes_cli/config_defaults.py:2375)
- [x] CLI-1432 `secrets.bitwarden.project_id` = `''` (hermes_cli/config_defaults.py:2376)
- [x] CLI-1433 `secrets.bitwarden.cache_ttl_seconds` = `300` (hermes_cli/config_defaults.py:2379)
- [x] CLI-1434 `secrets.bitwarden.encrypted_cache.enabled` = `False` (hermes_cli/config_defaults.py:2382)
- [x] CLI-1435 `secrets.bitwarden.encrypted_cache.max_stale_seconds` = `0` (hermes_cli/config_defaults.py:2382)
- [x] CLI-1436 `secrets.bitwarden.override_existing` = `True` (hermes_cli/config_defaults.py:2385)
- [x] CLI-1437 `secrets.bitwarden.auto_install` = `True` (hermes_cli/config_defaults.py:2387)
- [x] CLI-1438 `secrets.bitwarden.server_url` = `''` (hermes_cli/config_defaults.py:2390)
- [x] CLI-1439 `secrets.onepassword.enabled` = `False` (hermes_cli/config_defaults.py:2393)
- [x] CLI-1440 `secrets.onepassword.env` = `{}` (hermes_cli/config_defaults.py:2394)
- [x] CLI-1441 `secrets.onepassword.account` = `''` (hermes_cli/config_defaults.py:2396)
- [x] CLI-1442 `secrets.onepassword.service_account_token_env` = `'OP_SERVICE_ACCOUNT_TOKEN'` (hermes_cli/config_defaults.py:2399)
- [x] CLI-1443 `secrets.onepassword.binary_path` = `''` (hermes_cli/config_defaults.py:2401)
- [x] CLI-1444 `secrets.onepassword.cache_ttl_seconds` = `300` (hermes_cli/config_defaults.py:2403)
- [x] CLI-1445 `secrets.onepassword.override_existing` = `True` (hermes_cli/config_defaults.py:2405)
- [x] CLI-1446 `paste_collapse_threshold` = `50` (hermes_cli/config_defaults.py:2412)
- [x] CLI-1447 `paste_collapse_threshold_fallback` = `50` (hermes_cli/config_defaults.py:2413)
- [x] CLI-1448 `paste_collapse_char_threshold` = `10000` (hermes_cli/config_defaults.py:2414)
- [x] CLI-1449 `bot_desktop.geometry` = `'1440x900'` (hermes_cli/config_defaults.py:2419)
- [x] CLI-1450 `bot_desktop.auto_start` = `False` (hermes_cli/config_defaults.py:2423)
- [x] CLI-1451 `bot_desktop.min_free_memory_mb` = `1536` (hermes_cli/config_defaults.py:2429)
- [x] CLI-1452 `bot_desktop.idle_stop_minutes` = `30` (hermes_cli/config_defaults.py:2433)
- [x] CLI-1453 `bot_desktop.placement` = `'auto'` (hermes_cli/config_defaults.py:2443)
- [x] CLI-1454 `computer_use.cua_telemetry` = `False` (hermes_cli/config_defaults.py:2448)
- [x] CLI-1455 `computer_use.autostart` = `False` (hermes_cli/config_defaults.py:2454)
- [x] CLI-1456 `computer_use.native_wayland` = `False` (hermes_cli/config_defaults.py:2455)
- [x] CLI-1457 `computer_use.max_image_dimension` = `1456` (hermes_cli/config_defaults.py:2458)
- [x] CLI-1458 `computer_use.capture_after_mode` = `'som'` (hermes_cli/config_defaults.py:2461)
- [x] CLI-1459 `computer_use.ax_max_elements` = `200` (hermes_cli/config_defaults.py:2472)
- [x] CLI-1460 `computer_use.no_overlay` = `None` (hermes_cli/config_defaults.py:2479)
- [x] CLI-1461 `computer_use.permission_mode` = `'standard'` (hermes_cli/config_defaults.py:2483)
- [x] CLI-1462 `computer_use.capability_manifest` = `''` (hermes_cli/config_defaults.py:2486)
- [x] CLI-1463 `computer_use.allow_unsigned_driver` = `False` (hermes_cli/config_defaults.py:2490)
- [x] CLI-1464 `proxy.enabled` = `False` (hermes_cli/config_defaults.py:2497)
- [x] CLI-1465 `proxy.tunnel_port` = `9090` (hermes_cli/config_defaults.py:2499)
- [x] CLI-1466 `proxy.auto_install` = `True` (hermes_cli/config_defaults.py:2501)
- [x] CLI-1467 `proxy.credential_source` = `'env'` (hermes_cli/config_defaults.py:2504)
- [x] CLI-1468 `proxy.enforce_on_docker` = `True` (hermes_cli/config_defaults.py:2507)
- [x] CLI-1469 `proxy.allow_env_fallback` = `False` (hermes_cli/config_defaults.py:2511)
- [x] CLI-1470 `proxy.upstream_deny_cidrs` = `None` (hermes_cli/config_defaults.py:2514)
- [x] CLI-1471 `proxy.extra_allowed_hosts` = `[]` (hermes_cli/config_defaults.py:2517)
- [x] CLI-1472 `desktop.font_family` = `''` (hermes_cli/config_defaults.py:2523)
- [x] CLI-1473 `desktop.repo_scan_enabled` = `True` (hermes_cli/config_defaults.py:2527)
- [x] CLI-1474 `desktop.repo_scan_roots` = `[]` (hermes_cli/config_defaults.py:2528)
- [x] CLI-1475 `desktop.repo_scan_exclude_paths` = `[]` (hermes_cli/config_defaults.py:2529)
- [x] CLI-1476 `desktop.electron_flags` = `[]` (hermes_cli/config_defaults.py:2532)
- [x] CLI-1477 `desktop.renderer_max_old_space_mb` = `0` (hermes_cli/config_defaults.py:2536)
- [x] CLI-1478 `desktop.ozone_platform_hint` = `'auto'` (hermes_cli/config_defaults.py:2542)
- [x] CLI-1479 `desktop.disable_gpu` = `'auto'` (hermes_cli/config_defaults.py:2546)
- [x] CLI-1480 `desktop.password_store` = `'auto'` (hermes_cli/config_defaults.py:2551)
- [x] CLI-1481 `desktop.renderer_accessibility` = `True` (hermes_cli/config_defaults.py:2555)
- [x] CLI-1482 `desktop.manage_launcher_entry` = `True` (hermes_cli/config_defaults.py:2558)
- [x] CLI-1483 `desktop.macos_signing_identity` = `''` (hermes_cli/config_defaults.py:2562)
- [x] CLI-1484 `desktop.ssh_path` = `''` (hermes_cli/config_defaults.py:2567)
- [x] CLI-1485 `desktop.auto_continue.enabled` = `True` (hermes_cli/config_defaults.py:2571)
- [x] CLI-1486 `desktop.auto_continue.freshness_minutes` = `15` (hermes_cli/config_defaults.py:2573)
- [x] CLI-1487 `desktop.auto_continue.max_attempts` = `2` (hermes_cli/config_defaults.py:2574)
- [x] CLI-1488 `nous.keepalive_interval_seconds` = `900` (hermes_cli/config_defaults.py:2582)
- [x] CLI-1489 `nous.anthropic_wire` = `'chat'` (hermes_cli/config_defaults.py:2591)
- [x] CLI-1490 `nous.guest` = `True` (hermes_cli/config_defaults.py:2596)
- [x] CLI-1491 `vertex.project_id` = `''` (hermes_cli/config_defaults.py:2603)
- [x] CLI-1492 `vertex.region` = `'global'` (hermes_cli/config_defaults.py:2606)
- [x] CLI-1493 `local_runtime.enabled` = `False` (hermes_cli/config_defaults.py:2612)
- [x] CLI-1494 `local_runtime.backend` = `'auto'` (hermes_cli/config_defaults.py:2616)
- [x] CLI-1495 `local_runtime.models_max` = `4` (hermes_cli/config_defaults.py:2617)
- [x] CLI-1496 `local_runtime.port` = `0` (hermes_cli/config_defaults.py:2618)
- [x] CLI-1497 `local_runtime.detect_ports` = `[]` (hermes_cli/config_defaults.py:2620)
- [x] CLI-1498 `_config_version` = `67` (hermes_cli/config_defaults.py:2622)

### 3.E Optional environment variables (OPTIONAL_ENV_VARS): category, secret flag, hidden-from-checklist flag, description

The same test compares the full variable metadata returned by `core_env_vars()` against `packages/config/testdata/upstream-defaults.json`.

- [x] CLI-1499 `NOUS_BASE_URL` [provider, advanced] Nous Portal base URL override (hermes_cli/config_defaults.py:2634)
- [x] CLI-1500 `HERMES_ANON_API_SECRET` [provider, secret, advanced] Shared secret for the Nous free-tier sign-up endpoints while they are in their gated integration phase (not needed once the gate is removed) (hermes_cli/config_defaults.py:2635)
- [x] CLI-1501 `OPENROUTER_API_KEY` [provider, secret, advanced] OpenRouter API key (for vision, web scraping helpers, and MoA) <https://openrouter.ai/keys> (unlocks vision_analyze) (hermes_cli/config_defaults.py:2640)
- [x] CLI-1502 `GOOGLE_API_KEY` [provider, secret, advanced] Google AI Studio API key (also recognized as GEMINI_API_KEY) <https://aistudio.google.com/app/apikey> (hermes_cli/config_defaults.py:2643)
- [x] CLI-1503 `GEMINI_API_KEY` [provider, secret, advanced] Google AI Studio API key (alias for GOOGLE_API_KEY) <https://aistudio.google.com/app/apikey> (hermes_cli/config_defaults.py:2645)
- [x] CLI-1504 `GEMINI_BASE_URL` [provider, advanced] Google AI Studio base URL override (hermes_cli/config_defaults.py:2647)
- [x] CLI-1505 `VERTEX_CREDENTIALS_PATH` [provider, advanced] Path to a Google Cloud service account JSON for Vertex AI (Gemini). Vertex uses OAuth2, not a static API key — this points at the credentials Hermes mints short-lived tokens from. Falls back to GOOGLE_APPLICATION_CREDENTIALS, then to ADC (gcloud auth application-default login). Set project/region under vertex: in config.yaml. <https://cloud.google.com/iam/docs/keys-create-delete> (hermes_cli/config_defaults.py:2648)
- [x] CLI-1506 `XAI_API_KEY` [provider, secret, advanced] xAI API key <https://console.x.ai/> (hermes_cli/config_defaults.py:2656)
- [x] CLI-1507 `XAI_BASE_URL` [provider, advanced] xAI base URL override (hermes_cli/config_defaults.py:2657)
- [x] CLI-1508 `NVIDIA_API_KEY` [provider, secret, advanced] NVIDIA NIM API key (build.nvidia.com or local NIM endpoint) <https://build.nvidia.com/> (hermes_cli/config_defaults.py:2658)
- [x] CLI-1509 `NVIDIA_BASE_URL` [provider, advanced] NVIDIA NIM base URL override (e.g. http://localhost:8000/v1 for local NIM) (hermes_cli/config_defaults.py:2660)
- [x] CLI-1510 `LM_API_KEY` [provider, secret, advanced] LM Studio bearer token for auth-enabled local servers (hermes_cli/config_defaults.py:2663)
- [x] CLI-1511 `LM_BASE_URL` [provider, advanced] LM Studio base URL override (hermes_cli/config_defaults.py:2665)
- [x] CLI-1512 `GLM_API_KEY` [provider, secret, advanced] Z.AI / GLM API key (also recognized as ZAI_API_KEY / Z_AI_API_KEY) <https://z.ai/> (hermes_cli/config_defaults.py:2666)
- [x] CLI-1513 `ZAI_API_KEY` [provider, secret, advanced] Z.AI API key (alias for GLM_API_KEY) <https://z.ai/> (hermes_cli/config_defaults.py:2668)
- [x] CLI-1514 `Z_AI_API_KEY` [provider, secret, advanced] Z.AI API key (alias for GLM_API_KEY) <https://z.ai/> (hermes_cli/config_defaults.py:2669)
- [x] CLI-1515 `GLM_BASE_URL` [provider, advanced] Z.AI / GLM base URL override (hermes_cli/config_defaults.py:2670)
- [x] CLI-1516 `KIMI_API_KEY` [provider, secret, advanced] Kimi / Moonshot API key <https://platform.moonshot.cn/> (hermes_cli/config_defaults.py:2671)
- [x] CLI-1517 `KIMI_BASE_URL` [provider, advanced] Kimi / Moonshot base URL override (hermes_cli/config_defaults.py:2673)
- [x] CLI-1518 `KIMI_CN_API_KEY` [provider, secret, advanced] Kimi / Moonshot China API key <https://platform.moonshot.cn/> (hermes_cli/config_defaults.py:2674)
- [x] CLI-1519 `STEPFUN_API_KEY` [provider, secret, advanced] StepFun Step Plan API key <https://platform.stepfun.com/> (hermes_cli/config_defaults.py:2676)
- [x] CLI-1520 `STEPFUN_BASE_URL` [provider, advanced] StepFun Step Plan base URL override (hermes_cli/config_defaults.py:2678)
- [x] CLI-1521 `ARCEEAI_API_KEY` [provider, secret, advanced] Arcee AI API key <https://chat.arcee.ai/> (hermes_cli/config_defaults.py:2679)
- [x] CLI-1522 `ARCEE_BASE_URL` [provider, advanced] Arcee AI base URL override (hermes_cli/config_defaults.py:2680)
- [x] CLI-1523 `GMI_API_KEY` [provider, secret, advanced] GMI Cloud API key <https://www.gmicloud.ai/> (hermes_cli/config_defaults.py:2681)
- [x] CLI-1524 `GMI_BASE_URL` [provider, advanced] GMI Cloud base URL override (hermes_cli/config_defaults.py:2682)
- [x] CLI-1525 `ACTUAL_API_KEY` [provider, secret, advanced] Actual Computer inference key (ac_...) <https://actual.inc/user/keys> (hermes_cli/config_defaults.py:2683)
- [x] CLI-1526 `FIREWORKS_API_KEY` [provider, secret, advanced] Fireworks AI API key <https://app.fireworks.ai/settings/users/api-keys> (hermes_cli/config_defaults.py:2685)
- [x] CLI-1527 `MINIMAX_API_KEY` [provider, secret, advanced] MiniMax API key (international) <https://www.minimax.io/> (hermes_cli/config_defaults.py:2687)
- [x] CLI-1528 `MINIMAX_BASE_URL` [provider, advanced] MiniMax base URL override (hermes_cli/config_defaults.py:2689)
- [x] CLI-1529 `MINIMAX_CN_API_KEY` [provider, secret, advanced] MiniMax API key (China endpoint) <https://www.minimaxi.com/> (hermes_cli/config_defaults.py:2690)
- [x] CLI-1530 `MINIMAX_CN_BASE_URL` [provider, advanced] MiniMax (China) base URL override (hermes_cli/config_defaults.py:2692)
- [x] CLI-1531 `DEEPSEEK_API_KEY` [provider, secret] DeepSeek API key for direct DeepSeek access <https://platform.deepseek.com/api_keys> (hermes_cli/config_defaults.py:2693)
- [x] CLI-1532 `DEEPSEEK_BASE_URL` [provider] Custom DeepSeek API base URL (advanced) (hermes_cli/config_defaults.py:2695)
- [x] CLI-1533 `DASHSCOPE_API_KEY` [provider, secret] Alibaba Cloud DashScope API key (Qwen + multi-provider models) <https://modelstudio.console.alibabacloud.com/> (hermes_cli/config_defaults.py:2697)
- [x] CLI-1534 `DASHSCOPE_BASE_URL` [provider, advanced] Custom DashScope base URL (default: coding-intl OpenAI-compat endpoint) (hermes_cli/config_defaults.py:2699)
- [x] CLI-1535 `HERMES_QWEN_BASE_URL` [provider, advanced] Qwen Portal base URL override (default: https://portal.qwen.ai/v1) (hermes_cli/config_defaults.py:2702)
- [x] CLI-1536 `OPENCODE_ZEN_API_KEY` [provider, secret, advanced] OpenCode Zen API key (pay-as-you-go access to curated models) <https://opencode.ai/auth> (hermes_cli/config_defaults.py:2705)
- [x] CLI-1537 `COMMANDCODE_API_KEY` [provider, secret, advanced] CommandCode API key (GOAT/Pro/Max/Provider plans — 30+ models via one key) <https://commandcode.ai/studio/> (hermes_cli/config_defaults.py:2707)
- [x] CLI-1538 `OPENCODE_ZEN_BASE_URL` [provider, advanced] OpenCode Zen base URL override (hermes_cli/config_defaults.py:2710)
- [x] CLI-1539 `OPENCODE_GO_API_KEY` [provider, secret, advanced] OpenCode Go API key ($10/month subscription for open models) <https://opencode.ai/auth> (hermes_cli/config_defaults.py:2711)
- [x] CLI-1540 `OPENCODE_GO_BASE_URL` [provider, advanced] OpenCode Go base URL override (hermes_cli/config_defaults.py:2713)
- [x] CLI-1541 `HF_TOKEN` [provider, secret] Hugging Face token for Inference Providers (20+ open models via router.huggingface.co) <https://huggingface.co/settings/tokens> (hermes_cli/config_defaults.py:2714)
- [x] CLI-1542 `HF_BASE_URL` [provider, advanced] Hugging Face Inference Providers base URL override (hermes_cli/config_defaults.py:2717)
- [x] CLI-1543 `OLLAMA_API_KEY` [provider, secret, advanced] Ollama Cloud API key (ollama.com — cloud-hosted open models) <https://ollama.com/settings> (hermes_cli/config_defaults.py:2718)
- [x] CLI-1544 `OLLAMA_BASE_URL` [provider, advanced] Ollama Cloud base URL override (default: https://ollama.com/v1) (hermes_cli/config_defaults.py:2720)
- [x] CLI-1545 `XIAOMI_API_KEY` [provider, secret] Xiaomi MiMo API key for MiMo models (mimo-v2.5-pro, mimo-v2.5, mimo-v2-pro, mimo-v2-omni, mimo-v2-flash) <https://platform.xiaomimimo.com> (hermes_cli/config_defaults.py:2722)
- [x] CLI-1546 `XIAOMI_BASE_URL` [provider, advanced] Xiaomi MiMo base URL override (default: https://api.xiaomimimo.com/v1) (hermes_cli/config_defaults.py:2726)
- [x] CLI-1547 `UPSTAGE_API_KEY` [provider, secret] Upstage API key for Solar LLM models <https://console.upstage.ai/api-keys> (hermes_cli/config_defaults.py:2729)
- [x] CLI-1548 `UPSTAGE_BASE_URL` [provider, advanced] Upstage base URL override (default: https://api.upstage.ai/v1) (hermes_cli/config_defaults.py:2731)
- [x] CLI-1549 `AWS_REGION` [provider, advanced] AWS region for Bedrock API calls (e.g. us-east-1, eu-central-1) <https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-regions.html> (hermes_cli/config_defaults.py:2733)
- [x] CLI-1550 `AWS_PROFILE` [provider, advanced] AWS named profile for Bedrock authentication (from ~/.aws/credentials) (hermes_cli/config_defaults.py:2736)
- [x] CLI-1551 `AZURE_FOUNDRY_API_KEY` [provider, secret] Azure Foundry API key for custom Azure endpoints <https://ai.azure.com/> (hermes_cli/config_defaults.py:2738)
- [x] CLI-1552 `AZURE_FOUNDRY_BASE_URL` [provider, advanced] Azure Foundry base URL (set via 'hermes model' for endpoint-specific config) (hermes_cli/config_defaults.py:2740)
- [x] CLI-1553 `EXA_API_KEY` [tool, secret] Exa API key for AI-native web search and contents <https://exa.ai/> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2744)
- [x] CLI-1554 `PARALLEL_API_KEY` [tool, secret] Parallel API key for AI-native web search and extract <https://parallel.ai/> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2746)
- [x] CLI-1555 `FIRECRAWL_API_KEY` [tool, secret] Firecrawl API key for web search and scraping <https://firecrawl.dev/> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2748)
- [x] CLI-1556 `FIRECRAWL_API_URL` [tool, advanced] Firecrawl API URL for self-hosted instances (optional) (hermes_cli/config_defaults.py:2750)
- [x] CLI-1557 `FIRECRAWL_GATEWAY_URL` [tool, advanced] Exact Firecrawl tool-gateway origin override for Nous Subscribers only (optional) (hermes_cli/config_defaults.py:2752)
- [x] CLI-1558 `TOOL_GATEWAY_URL` [tool, advanced] Exact shared tool-gateway origin for on-origin vendors and media uploads (optional) (hermes_cli/config_defaults.py:2756)
- [x] CLI-1559 `CONNECTOR_GATEWAY_URL` [tool, advanced] Exact connector-gateway origin for the connectors API (optional) (hermes_cli/config_defaults.py:2760)
- [x] CLI-1560 `TOOL_GATEWAY_DOMAIN` [tool, advanced] Shared tool-gateway domain suffix for Nous Subscribers only, used to derive vendor hosts, e.g. nousresearch.com -> firecrawl-gateway.nousresearch.com (hermes_cli/config_defaults.py:2764)
- [x] CLI-1561 `TOOL_GATEWAY_SCHEME` [tool, advanced] Shared tool-gateway URL scheme for Nous Subscribers only, used to derive vendor hosts (`https` by default, set `http` for local gateway testing) (hermes_cli/config_defaults.py:2768)
- [x] CLI-1562 `TOOL_GATEWAY_USER_TOKEN` [tool, secret, advanced] Explicit Nous Subscriber access token for tool-gateway requests (optional; otherwise read from the Hermes auth store) (hermes_cli/config_defaults.py:2772)
- [x] CLI-1563 `TAVILY_API_KEY` [tool, secret] Tavily API key for AI-native web search and extract (optional — keyless works when Tavily is selected) <https://app.tavily.com/home> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2775)
- [x] CLI-1564 `PERPLEXITY_API_KEY` [tool, secret] Perplexity API key for the Search API web backend (ranked results + query-relevant page snippets) <https://www.perplexity.ai/account/api> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2779)
- [x] CLI-1565 `KEENABLE_API_KEY` [tool, secret] Keenable API key for fast independent-index web search and page fetch (optional — keyless free tier works without it) <https://keenable.ai> (unlocks web_search, web_extract) (hermes_cli/config_defaults.py:2783)
- [x] CLI-1566 `SEARXNG_URL` [tool] URL of your SearXNG instance for free self-hosted web search <https://searxng.github.io/searxng/> (unlocks web_search) (hermes_cli/config_defaults.py:2787)
- [x] CLI-1567 `BRAVE_SEARCH_API_KEY` [tool, secret] Brave Search API subscription token (free tier: 2,000 queries/mo) <https://brave.com/search/api/> (unlocks web_search) (hermes_cli/config_defaults.py:2790)
- [x] CLI-1568 `BROWSERBASE_API_KEY` [tool, secret] Browserbase API key for cloud browser (optional — local browser works without this) <https://browserbase.com/> (unlocks browser_exec) (hermes_cli/config_defaults.py:2793)
- [x] CLI-1569 `BROWSERBASE_PROJECT_ID` [tool] Browserbase project ID (optional — only needed for cloud browser) <https://browserbase.com/> (unlocks browser_exec) (hermes_cli/config_defaults.py:2797)
- [x] CLI-1570 `BROWSER_USE_API_KEY` [tool, secret] Browser Use API key for cloud browser (optional — local browser works without this) <https://browser-use.com/> (unlocks browser_exec) (hermes_cli/config_defaults.py:2801)
- [x] CLI-1571 `FIRECRAWL_BROWSER_TTL` [tool] Firecrawl browser session TTL in seconds (optional, default 300) (unlocks browser_exec) (hermes_cli/config_defaults.py:2805)
- [x] CLI-1572 `FAL_KEY` [tool, secret] FAL API key for image and video generation <https://fal.ai/> (unlocks image_generate, video_generate) (hermes_cli/config_defaults.py:2809)
- [x] CLI-1573 `KREA_API_KEY` [tool, secret] Krea API key for Krea 3 and Krea 2 image generation <https://www.krea.ai/settings/api-tokens> (unlocks image_generate) (hermes_cli/config_defaults.py:2811)
- [x] CLI-1574 `VOICE_TOOLS_OPENAI_KEY` [tool, secret] OpenAI API key for voice transcription (Whisper) and OpenAI TTS <https://platform.openai.com/api-keys> (unlocks voice_transcription, openai_tts) (hermes_cli/config_defaults.py:2813)
- [x] CLI-1575 `ELEVENLABS_API_KEY` [tool, secret] ElevenLabs API key for premium text-to-speech voices and Scribe transcription <https://elevenlabs.io/> (unlocks elevenlabs_tts, voice_transcription) (hermes_cli/config_defaults.py:2817)
- [x] CLI-1576 `MISTRAL_API_KEY` [tool, secret] Mistral API key for Voxtral TTS and transcription (STT) <https://console.mistral.ai/> (hermes_cli/config_defaults.py:2821)
- [x] CLI-1577 `PORCUPINE_ACCESS_KEY` [tool, secret] Picovoice access key for the Porcupine 'Hey Hermes' wake word engine (optional; openWakeWord is the free default) <https://console.picovoice.ai/> (hermes_cli/config_defaults.py:2823)
- [x] CLI-1578 `GITHUB_TOKEN` [tool, secret] GitHub token for Skills Hub (higher API rate limits, skill publish) <https://github.com/settings/tokens> (hermes_cli/config_defaults.py:2827)
- [x] CLI-1579 `NOTION_API_KEY` [skill, secret, advanced] Notion integration token (used by the Teams meeting pipeline's Notion sink) <https://www.notion.so/my-integrations> (hermes_cli/config_defaults.py:2832)
- [x] CLI-1580 `LINEAR_API_KEY` [skill, secret, advanced] Linear personal API key (used by the `linear` skill) <https://linear.app/settings/account/security> (hermes_cli/config_defaults.py:2834)
- [x] CLI-1581 `TENOR_API_KEY` [skill, secret, advanced] Tenor API key for GIF search (used by the `gif-search` skill) <https://developers.google.com/tenor/guides/quickstart> (hermes_cli/config_defaults.py:2836)
- [x] CLI-1582 `HONCHO_API_KEY` [tool, secret] Honcho API key for AI-native persistent memory <https://app.honcho.dev> (unlocks honcho_context) (hermes_cli/config_defaults.py:2839)
- [x] CLI-1583 `HONCHO_BASE_URL` [tool] Base URL for self-hosted Honcho instances (no API key needed) (hermes_cli/config_defaults.py:2841)
- [x] CLI-1584 `HINDSIGHT_API_KEY` [tool, secret] Hindsight API key for graph-aware persistent memory <https://hindsight.vectorize.io> (unlocks hindsight_recall) (hermes_cli/config_defaults.py:2844)
- [x] CLI-1585 `HINDSIGHT_API_URL` [tool, advanced] Base URL for the Hindsight API (default: https://api.hindsight.vectorize.io) (hermes_cli/config_defaults.py:2846)
- [x] CLI-1586 `SUPERMEMORY_API_KEY` [tool, secret] Supermemory API key for conversation-scoped persistent memory <https://supermemory.ai> (unlocks supermemory_search) (hermes_cli/config_defaults.py:2850)
- [x] CLI-1587 `MEM0_API_KEY` [tool, secret] Mem0 Platform API key for semantic persistent memory <https://app.mem0.ai> (unlocks mem0_search) (hermes_cli/config_defaults.py:2853)
- [x] CLI-1588 `OPENVIKING_API_KEY` [tool, secret] OpenViking API key (leave blank for local dev mode) (unlocks viking_search) (hermes_cli/config_defaults.py:2856)
- [x] CLI-1589 `OPENVIKING_ENDPOINT` [tool, advanced] OpenViking server URL (default: http://127.0.0.1:1933) (hermes_cli/config_defaults.py:2858)
- [x] CLI-1590 `TELEGRAM_BOT_TOKEN` [messaging, secret] Complete Telegram bot token created by @BotFather (numeric bot ID followed by a colon and secret) <https://t.me/BotFather> (hermes_cli/config_defaults.py:2861)
- [x] CLI-1591 `TELEGRAM_ALLOWED_USERS` [messaging] Optional comma-separated numeric Telegram user IDs allowed immediately; leave blank to approve new users through DM pairing <https://t.me/userinfobot> (hermes_cli/config_defaults.py:2864)
- [x] CLI-1592 `TELEGRAM_PROXY` [messaging] Proxy URL for Telegram connections (overrides HTTPS_PROXY). Supports http://, https://, socks5:// (hermes_cli/config_defaults.py:2868)
- [x] CLI-1593 `DISCORD_BOT_TOKEN` [messaging, secret] Discord bot token from Developer Portal <https://discord.com/developers/applications> (hermes_cli/config_defaults.py:2871)
- [x] CLI-1594 `DISCORD_ALLOWED_USERS` [messaging] Comma-separated Discord user IDs allowed to use the bot (hermes_cli/config_defaults.py:2873)
- [x] CLI-1595 `DISCORD_REPLY_TO_MODE` [messaging] Discord reply threading mode: 'off' (no reply references), 'first' (reply on first message only, default), 'all' (reply on every chunk) (hermes_cli/config_defaults.py:2875)
- [x] CLI-1596 `SLACK_BOT_TOKEN` [messaging, secret] Slack bot token (xoxb-). Get from OAuth & Permissions after installing your app. Required scopes: chat:write, app_mentions:read, channels:history, groups:history, im:history, im:read, im:write, mpim:history, mpim:read, users:read, files:read, files:write <https://api.slack.com/apps> (hermes_cli/config_defaults.py:2879)
- [x] CLI-1597 `SLACK_APP_TOKEN` [messaging, secret] Slack app-level token (xapp-) for Socket Mode. Get from Basic Information → App-Level Tokens. Also ensure Event Subscriptions include: message.im, message.channels, message.groups, message.mpim, app_mention <https://api.slack.com/apps> (hermes_cli/config_defaults.py:2886)
- [x] CLI-1598 `SLACK_ALLOWED_USERS` [messaging] Comma-separated Slack member IDs allowed to use Hermes, e.g. U01ABC2DEF3. Without this, Slack may connect but deny messages by default. <https://api.slack.com/apps> (hermes_cli/config_defaults.py:2893)
- [x] CLI-1599 `MATTERMOST_URL` [messaging] Mattermost server URL (e.g. https://mm.example.com) <https://mattermost.com/deploy/> (hermes_cli/config_defaults.py:2899)
- [x] CLI-1600 `MATTERMOST_TOKEN` [messaging, secret] Mattermost bot token or personal access token (hermes_cli/config_defaults.py:2901)
- [x] CLI-1601 `MATTERMOST_ALLOWED_USERS` [messaging] Comma-separated Mattermost user IDs allowed to use the bot (hermes_cli/config_defaults.py:2903)
- [x] CLI-1602 `MATTERMOST_REQUIRE_MENTION` [messaging] Require @mention in Mattermost channels (default: true). Set to false to respond to all messages. (hermes_cli/config_defaults.py:2905)
- [x] CLI-1603 `MATTERMOST_FREE_RESPONSE_CHANNELS` [messaging] Comma-separated Mattermost channel IDs where bot responds without @mention (hermes_cli/config_defaults.py:2908)
- [x] CLI-1604 `MATRIX_HOMESERVER` [messaging] Matrix homeserver URL (e.g. https://matrix.example.org) <https://matrix.org/ecosystem/servers/> (hermes_cli/config_defaults.py:2911)
- [x] CLI-1605 `MATRIX_ACCESS_TOKEN` [messaging, secret] Matrix access token (preferred over password login) (hermes_cli/config_defaults.py:2913)
- [x] CLI-1606 `MATRIX_USER_ID` [messaging] Matrix user ID (e.g. @hermes:example.org) (hermes_cli/config_defaults.py:2915)
- [x] CLI-1607 `MATRIX_ALLOWED_USERS` [messaging] Comma-separated Matrix user IDs allowed to use the bot (@user:server format) (hermes_cli/config_defaults.py:2917)
- [x] CLI-1608 `MATRIX_REQUIRE_MENTION` [messaging, advanced] Require @mention in Matrix rooms (default: true). Set to false to respond to all messages. (hermes_cli/config_defaults.py:2920)
- [x] CLI-1609 `MATRIX_FREE_RESPONSE_ROOMS` [messaging, advanced] Comma-separated Matrix room IDs where bot responds without @mention (hermes_cli/config_defaults.py:2923)
- [x] CLI-1610 `MATRIX_AUTO_THREAD` [messaging, advanced] Auto-create threads for messages in Matrix rooms (default: true) (hermes_cli/config_defaults.py:2926)
- [x] CLI-1611 `MATRIX_DM_AUTO_THREAD` [messaging, advanced] Auto-create threads for DM messages in Matrix (default: false) (hermes_cli/config_defaults.py:2928)
- [x] CLI-1612 `MATRIX_DEVICE_ID` [messaging, advanced] Stable Matrix device ID for E2EE persistence across restarts (e.g. HERMES_BOT) (hermes_cli/config_defaults.py:2930)
- [x] CLI-1613 `MATRIX_RECOVERY_KEY` [messaging, secret, advanced] Matrix recovery key for cross-signing verification after device key rotation (from Element: Settings → Security → Recovery Key) (hermes_cli/config_defaults.py:2933)
- [x] CLI-1614 `BLUEBUBBLES_SERVER_URL` [messaging] BlueBubbles server URL for iMessage integration (e.g. http://192.168.1.10:1234) <https://bluebubbles.app/> (hermes_cli/config_defaults.py:2937)
- [x] CLI-1615 `BLUEBUBBLES_PASSWORD` [messaging, secret] BlueBubbles server password (from BlueBubbles Server → Settings → API) (hermes_cli/config_defaults.py:2940)
- [x] CLI-1616 `BLUEBUBBLES_ALLOWED_USERS` [messaging] Comma-separated iMessage addresses (email or phone) allowed to use the bot (hermes_cli/config_defaults.py:2943)
- [x] CLI-1617 `BLUEBUBBLES_ALLOW_ALL_USERS` [messaging] Allow all BlueBubbles users without allowlist (hermes_cli/config_defaults.py:2946)
- [x] CLI-1618 `IRC_SERVER` [messaging] IRC server hostname (e.g. irc.libera.chat) (hermes_cli/config_defaults.py:2948)
- [x] CLI-1619 `IRC_CHANNEL` [messaging] IRC channel to join (e.g. #hermes) (hermes_cli/config_defaults.py:2949)
- [x] CLI-1620 `IRC_NICKNAME` [messaging] Bot nickname on IRC (default: hermes-bot) (hermes_cli/config_defaults.py:2950)
- [x] CLI-1621 `IRC_SERVER_PASSWORD` [messaging, secret, advanced] IRC server password (if required) (hermes_cli/config_defaults.py:2951)
- [x] CLI-1622 `IRC_NICKSERV_PASSWORD` [messaging, secret, advanced] NickServ password for nick identification (hermes_cli/config_defaults.py:2953)
- [x] CLI-1623 `GATEWAY_ALLOW_ALL_USERS` [messaging, advanced] Allow all users to interact with messaging bots (true/false). Default: false. (hermes_cli/config_defaults.py:2955)
- [x] CLI-1624 `API_SERVER_ENABLED` [messaging, advanced] Enable the OpenAI-compatible API server (true/false). Allows frontends like Open WebUI, LobeChat, etc. to connect. (hermes_cli/config_defaults.py:2958)
- [x] CLI-1625 `API_SERVER_KEY` [messaging, secret, advanced] Bearer token for API server authentication. Required whenever the API server is enabled; server refuses to start without it. (hermes_cli/config_defaults.py:2961)
- [x] CLI-1626 `API_SERVER_PORT` [messaging, advanced] Port for the API server (default: 8642). (hermes_cli/config_defaults.py:2965)
- [x] CLI-1627 `API_SERVER_HOST` [messaging, advanced] Host/bind address for the API server (default: 127.0.0.1). API_SERVER_KEY is still required even on loopback binds. (hermes_cli/config_defaults.py:2967)
- [x] CLI-1628 `API_SERVER_MODEL_NAME` [messaging, advanced] Model name advertised on /v1/models. Defaults to the profile name (or 'hermes-agent' for the default profile). Useful for multi-user setups with OpenWebUI. (hermes_cli/config_defaults.py:2970)
- [x] CLI-1629 `GATEWAY_PROXY_URL` [messaging, advanced] URL of a remote Hermes API server to forward messages to (proxy mode). When set, the gateway handles platform I/O only — all agent work is delegated to the remote server. Use for Docker E2EE containers that relay to a host agent. Also configurable via gateway.proxy_url in config.yaml. (hermes_cli/config_defaults.py:2974)
- [x] CLI-1630 `GATEWAY_PROXY_KEY` [messaging, secret, advanced] Bearer token for authenticating with the remote Hermes API server (proxy mode). Must match the API_SERVER_KEY on the remote host. (hermes_cli/config_defaults.py:2980)
- [x] CLI-1631 `WEBHOOK_ENABLED` [messaging] Enable the webhook platform adapter for receiving events from GitHub, GitLab, etc. (hermes_cli/config_defaults.py:2984)
- [x] CLI-1632 `WEBHOOK_PORT` [messaging] Port for the webhook HTTP server (default: 8644). (hermes_cli/config_defaults.py:2987)
- [x] CLI-1633 `WEBHOOK_SECRET` [messaging, secret] Global HMAC secret for webhook signature validation (overridable per route in config.yaml). (hermes_cli/config_defaults.py:2988)
- [x] CLI-1634 `SUDO_PASSWORD` [setting, secret] Sudo password for terminal commands requiring root access; set to an explicit empty string to try empty without prompting (hermes_cli/config_defaults.py:2992)
- [x] CLI-1635 `HERMES_PROXY_TOKEN` [setting, secret, advanced] Pins the token `hermes proxy` clients must send as their API key (unset: the proxy_token file's, else a minted one) (hermes_cli/config_defaults.py:2995)
- [x] CLI-1636 `HERMES_PREFILL_MESSAGES_FILE` [setting] Path to JSON file with ephemeral prefill messages for few-shot priming (hermes_cli/config_defaults.py:2999)
- [x] CLI-1637 `HERMES_EPHEMERAL_SYSTEM_PROMPT` [setting] Ephemeral system prompt injected at API-call time (never persisted to sessions) (hermes_cli/config_defaults.py:3002)

### 3.A Startup, top-level flags, profiles, session selection

- [x] CLI-1638 An unknown subcommand prints "hermes: 'X' is not a `hermes` command." plus, when it applies, a plugin-install or moved-command hint or "Did you mean: a, b?" (closest 3, similarity cutoff 0.6), then "Run `hermes --help` to see all commands."; exit code 2 (hermes_cli/_parser.py:360-386) — same output as upstream, compared in the real program: `nosuch`, `sesions list`, `skils`
- [x] CLI-1639 `hermes --help` lists subcommands in the fixed registry order; plugin CLI commands attach directly after `plugins`; `chat` and `help` count as built-ins (hermes_cli/subcommands/_registry.py:1) — `packages/cli/parse.blood` "help preserves root command order and epilogue"
- [x] CLI-1640 The help epilogue shows the example invocations verbatim (hermes_cli/_parser.py:95-147)
- [x] CLI-1641 Only an allow-list of flags is inherited when the CLI relaunches itself (`--tui`, `--dev`, profile and friends) (hermes_cli/_parser.py:17; hermes_cli/relaunch.py:1) — same test: the flags of the list do not reach the chat
- [x] CLI-1642 `-p`/`--profile` is accepted anywhere on the command line; scanning stops at `--` and at `mcp add --args` (hermes_cli/_parser.py:444-484)
- [x] CLI-1643 A profile value is stripped and case-folded and must match the profile id pattern; an invalid value before the subcommand prints "Error: ..." and "Run `hermes profile list` to see your profiles.", exit 2 (hermes_cli/_parser.py:444-484) — same output and exit code as the original for `-p 'Bad!'`, `-p 'two words'`, `-p ' WORK2 '` and an unknown name, side by side on 2026-12-31
- [x] CLI-1644 Profile resolution order: `-p` flag; else a `HERMES_HOME` that already points inside `profiles/<name>` is trusted; else the sticky `<root>/active_profile` file (ignored when gateway-supervised, desktop-SSH or s6) (hermes_cli/main.py:369-446) — `app/startup.blood` "-p names the profile, then a home inside profiles, then the saved one …"
- [x] CLI-1645 A sticky profile that no longer exists prints "Saved profile 'X' no longer exists. Switch back with: hermes profile use default", exit 1; recovery commands instead warn "Warning: saved profile 'X' no longer exists; running this recovery command in the default profile." (hermes_cli/main.py:369-446; hermes_cli/main_profile_recovery.py:1) — test `a saved profile that is gone stops every command but the ways out`
- [x] CLI-1646 With no provider configured, chat prints "It looks like Hermes isn't configured yet -- no API keys or providers found.", "  Run:  hermes setup", asks "Run setup now? [Y/n] "; declining prints "You can run 'hermes setup' at any time to configure." and exits 1 (hermes_cli/main.py:1356-1389) — test `a chat without a provider says how to set one up and starts no session`; same output as the original without a terminal, side by side on 2026-12-31
- [x] CLI-1647 A startup `--model` override that needs consent asks "Use this model for this invocation? [y/N] "; "no" prints "Model override cancelled."; a non-interactive run refuses unless `security.allow_data_training_tiers_noninteractive` allows it (hermes_cli/main.py:957-1038) — packages/cli/model_guard.blood tests; refusal text compared with bin/old, identical
- [x] CLI-1648 `-c`/`--continue` without a name picks this terminal's breadcrumb session, then the most recent one for the git root or cwd, then the global most recent (hermes_cli/main.py:1041-1292; hermes_cli/terminal_breadcrumbs.py:1) — packages/cli/crumbs.blood test (this terminal first, then this repository)
- [x] CLI-1649 `-c <name>` with no match prints "No session found matching 'X'." and "Use 'hermes sessions list' to see available sessions, or pass --create-if-missing to start a new session with that title.", exit 1 (hermes_cli/main.py:1041-1292) — same output and exit code as the original, side by side on 2026-12-31
- [x] CLI-1650 Continuing when there is no session prints "No previous CLI session to continue. Start a new one with `hermes`, or list sessions with `hermes sessions list`."; `--create-if-missing` without a name prints "--create-if-missing requires a session name: `-c <name> --create-if-missing`" (hermes_cli/main.py:1041-1292) — same output and exit code as the original, side by side on 2026-12-31
- [x] CLI-1651 Unquoted multi-word names after `-c`/`-r` are joined into one session name (hermes_cli/main.py:2097)
- [x] CLI-1652 Resume restores the session's recorded directory ("↪ restored workspace dir: X"); a vanished one prints "⚠ session's recorded dir is gone (...); staying in ..."; `--no-restore-cwd` keeps the current directory and `--in DIR` overrides it (hermes_cli/main.py:1041-1292; hermes_cli/main_resume_args.py:1) — test `a resumed conversation goes back to its folder, and says so`
- [x] CLI-1653 `--safe-mode` sets `HERMES_SAFE_MODE`, `HERMES_IGNORE_USER_CONFIG` and `HERMES_IGNORE_RULES` (hermes_cli/main.py:2599) — test `safe mode and finite launches are explicit and preserve zero limits`
- [x] CLI-1654 An unreadable user config in a non-interactive run exits 2 (hermes_cli/main.py:2613) — same refusal and exit code as the original for a broken config.yaml, side by side on 2026-12-31
- [x] CLI-1655 `--yolo` sets `HERMES_YOLO_MODE` before tool discovery, so approval mode is frozen for the process (hermes_cli/main.py:2516) — `packages/cli/run_rows_tests` "what the command line asks of a run reaches the conversation that is opened"
- [ ] CLI-1656 `--cpu-profile PATH` profiles the whole process and writes the file at exit (hermes_cli/cpu_profile.py:1) <!-- void: a file of Python's own profiler; the flag is refused with the reason -->
- [x] CLI-1657 `-t/--toolsets`, `-s/--skills` (repeatable), `--max-turns`, `--run-budget`, `--checkpoints`, `--pass-session-id`, `--source` (default `cli`), `--accept-hooks`, `--ignore-rules` reach the session as launch options (hermes_cli/_parser.py:228-336; hermes_cli/main.py:1393-1496) — same test
- [x] CLI-1658 A handler's integer return value becomes the process exit code (hermes_cli/main.py:3021-3135)
- [x] CLI-1659 `--tui` (and `--native`/`--tui-native`) selects the Ink TUI launcher, `--cli` forces the classic REPL (hermes_cli/_parser.py:150-225; hermes_cli/main_tui_launch.py:1) — `app/main.blood` "a terminal can bring the interface back …", "the full-screen interface gets the launch options …"
- [x] CLI-1660 `--list-tools` / `--list-toolsets` print the catalog listing and exit (cli.py:1729; hermes_cli/gateway_chat_listing.py:1) (upstream does not reach this from the program: its parser refuses `--list-tools` and `--list-toolsets` as unrecognized arguments, compared with `hermes chat --list-tools`) — the original does not reach it from the program: its parser refuses both flags as unrecognized arguments, and so does the port, compared with `hermes chat --list-tools`
- [x] CLI-1661 `-w/--worktree` runs the session in a fresh isolated git worktree; on exit of an interactive session the user chooses keep, archive or discard (hermes_cli/worktree_exit.py:1; hermes_cli/worktree_ops.py:1) — test `leaving a chat with work in its worktree asks once: keep, archive or throw away`
- [ ] CLI-1662 Every chat turn of `hermes`/`hermes chat` executes in the gateway: the CLI is a JSON-RPC client that finds or starts the profile's gateway runtime (hermes_cli/gateway_chat.py:1; hermes_cli/gateway_connection.py:1) <!-- void: D15: the chat runs the session host itself, there is no gateway process between -->
- [ ] CLI-1663 A resume the gateway refuses prints "Error: ..." and exits 2; detaching from accepted work prints "Detached; accepted work continues at the gateway." and exits 130; "Session: <id>" goes to stderr (hermes_cli/gateway_chat.py:1; hermes_cli/gateway_chat_startup.py:1) — (open: the exit with 2 and "Session: <id>" on stderr are there; "Detached; accepted work continues at the gateway." is never true here, as the run is in this process (D15))

### 3.O One-shot, piped and machine-readable runs

- [x] CLI-1664 `-z PROMPT` runs one turn and prints only the answer; exit 0 complete, 1 no text, 2 failed or partial, 130 interrupted (hermes_cli/oneshot.py:97-113)
- [x] CLI-1665 `--usage-file PATH` writes a JSON report with the usage keys plus `failed`, `service_tier`, `auxiliary_usage`, `failure` (hermes_cli/oneshot.py:125-145) (written; `turn_exit_reason` is null because the turn's answer does not carry it to the command line yet, and side-task usage is missing) — tests `finite runs obey stdout stderr exit and usage contracts`, `the report names the jobs beside the turn, without what earlier runs of the conversation spent`
- [x] CLI-1666 `-q` on a terminal seeds an interactive session with the literal query as its first turn; off a terminal it runs once and exits (hermes_cli/cli_single_query.py:1) — seen in a real terminal at 80x24 and 120x40: `-q` opens the chat with the question and goes on, off a terminal it answers once without a colour
- [x] CLI-1667 `-q` exit codes: 0 complete, 130 interrupted, 1 failed, partial or never ran; kanban worker runs use their own codes (hermes_cli/cli_single_query.py:1; hermes_cli/turn_exit.py:1) — `packages/cli/chat.blood` "partial turns are never success even when they produced text", "a board worker's exit tells a full provider from a broken key …"
- [x] CLI-1668 `-Q` (quiet) prints only the response and writes "\nsession_id: X" to stderr; `HERMES_SINGLE_QUERY_SESSION=1` is set (hermes_cli/cli_single_query.py:1; hermes_cli/quiet_single_query.py:1) — `packages/cli/run_rows_tests` "a quiet run prints the answer alone, and a question comes from one place only"; HERMES_SINGLE_QUERY_SESSION is read by nothing here
- [x] CLI-1669 `--query-file PATH` supplies the query without passing it through a shell; mutually exclusive with `-q` (hermes_cli/main_query_file.py:1) — same test
- [ ] CLI-1670 A `/steer` handed back unplaced in a one-shot run is still delivered (hermes_cli/single_query_steer.py:1) — (open: the chat of a terminal sends a steer that came too late as its next message (`busy.blood`); nothing in this port can steer a single run from outside)
- [x] CLI-1671 `--format stream-json` requires `-q` ("Error: --format stream-json requires -q/--query.") and refuses `--tui`; exit 2 (hermes_cli/stream_json.py:1)
- [x] CLI-1672 stream-json emits one JSON object per line, each with `timestamp` in ms: `system/init{model,session_id}`, `text{text}`, `tool_use{name,tool_call_id?,input?}`, `tool_result{name,tool_call_id?,output,duration_ms,is_error}`, `result{session_id,exit_code,text,tokens{input,output,total,cache_read,cache_write},duration_ms,error?,replay_gap?}` (hermes_cli/stream_json.py:1-111)
- [x] CLI-1673 stream-json tool output is capped at 5000 characters followed by "..." (hermes_cli/stream_json.py:1-111)
- [x] CLI-1674 SIGTERM/SIGHUP during a turn become an exception so cleanup and session persistence still run (hermes_cli/termination_guard.py:1; hermes_cli/cli_shutdown.py:1) — seen in a real terminal at 80x24 and 120x40: after SIGTERM and SIGHUP in the middle of an answer the message is saved and the terminal is as before

### 3.D Slash command dispatch

- [x] CLI-1675 Names match without the slash, case-insensitively, with `_` equal to `-` (hermes_cli/commands.py:436)
- [x] CLI-1676 Unregistered names resolve in this order: `quick_commands` from config, plugin commands, skill bundles, skills, then a unique-prefix expansion of built-ins where the shortest unique match wins; otherwise an ambiguous or unknown-command message says nothing was sent (cli.py:1222-1405; hermes_cli/cli_unknown_command.py:1) — test `the beginning of a name runs the shortest command it fits …`; the order is `slash_commands` and its test in `app/features_tests.blood`
- [x] CLI-1677 `quick_commands` entries are `type: exec` (shell command, 30 s timeout, output redacted) or `type: alias` (target command) with their own error messages (cli.py:1222-1405) — tests `an exec quick command runs without credentials, and its output comes back masked`, `a shortcut of the user leads to a command of the chat, and one that leads to itself ends`
- [x] CLI-1678 Up to 5 skills can be stacked in one `/skill-a /skill-b message` line (cli.py:1222-1405) — tests `slash stacked and bundle win` (skills) and the loading line in `the beginning of a name …`
- [x] CLI-1679 `busy_policy` decides what a command does mid-turn: `dispatch` runs now, `interrupt_then_dispatch` stops the turn first, `reject` (default) refuses (hermes_cli/commands.py:99) — test `only commands about the running turn are carried out during it`
- [x] CLI-1680 Commands with a config gate appear on the gateway only when the named config key is truthy (hermes_cli/commands.py:99) — test `gateway gates do not change CLI visibility`
- [x] CLI-1681 Command descriptions and category names are localised from `slash.<name>.description` and `slash.category.<slug>` (hermes_cli/commands.py:99) — test `localized registry uses overlay before bundle with English fallback`
- [x] CLI-1682 A destructive slash command shows a confirm prompt first when the matching `approvals.*` setting asks for it (hermes_cli/cli_modal_mixin.py:1) — tests `undo asks first, unless told not to`, `destructive new reset and undo wait for the requester button or typed approve always and cancel`
- [x] CLI-1683 `!<command>` runs a shell command from the composer without involving the model (hermes_cli/bang_shell.py:1) — test `bang lines print usage or local output and signed exit status without submitting a turn`; same output as the original for `-q '!echo hi'`

### 3.R REPL composer, keys, busy input, modals

- [x] CLI-1684 Enter submits; with multiline shortcuts a trailing backslash continues the line (hermes_cli/cli_tui_mixin.py:1821-1985)
- [x] CLI-1685 Alt+Enter inserts a newline; Ctrl+J does too when `display.cli_multiline_shortcuts` is on (hermes_cli/cli_tui_mixin.py:1821-1985) — tests `inline paste consumes control keys as data …` and `arrows walk the lines of a draft …`
- [x] CLI-1686 Enter arriving inside a fast input burst counts as a pasted newline or a scripted submit, not a keypress submit (hermes_cli/cli_enter_burst.py:1) — test `a paste without marks stays one draft, a line written at once is sent`
- [x] CLI-1687 Keys typed between launching and the prompt taking the terminal are kept and replayed into the composer (hermes_cli/cli_typeahead.py:1) — `packages/cli/typed_early.blood` "what was typed before the prompt is there …"; not yet tried in a real terminal — `packages/cli/typed_early.blood` "what was typed before the prompt is there …"; seen in a real terminal: a finished line is sent, half a line waits in the input
- [x] CLI-1688 Up/Down walk prompt history; it persists in `$HERMES_HOME/.hermes_history` with mode 0600 and lines carrying credentials are not written (hermes_cli/prompt_history.py:1) — tests `editor recalls history …` (Up and Down), `history skips credential prompts …` (0600, credentials)
- [x] CLI-1689 Ctrl+L redraws the screen (hermes_cli/cli_tui_mixin.py:1821-1985) — test `editor recalls history …`; the screen is cleared and the prompt drawn again, earlier output is not repeated
- [x] CLI-1690 Ctrl+C, in order: cancel voice, cancel a foreground UI, clear an overlay, clear the draft, interrupt the agent; a second press within 2 s force-exits; idle with an empty draft exits (hermes_cli/cli_tui_mixin.py:884-914) — run in a terminal of 80x24: one press closes a question, clears a draft, interrupts the turn ("press Ctrl+C again to force exit"), a second one leaves with the resume lines; idle and empty it exits
- [x] CLI-1691 Ctrl+Q does the interrupt/quit action (hermes_cli/cli_tui_mixin.py:916-926) — test `inline paste consumes control keys as data …` for the prompt; during a turn it interrupts without the count of two
- [x] CLI-1692 Ctrl+D deletes a character; on an empty composer it exits, or detaches from a running turn (hermes_cli/cli_tui_mixin.py:1078) — run in a terminal of 80x24: a character is deleted, an empty composer exits, and out of a running turn it leaves with the resume lines
- [ ] CLI-1693 Ctrl+Z suspends the process (not on Windows or when session leader) (hermes_cli/cli_tui_mixin.py:1060) (open: the port sends no signal to its own process group (rule of this repository); Ctrl+Z does nothing)
- [x] CLI-1694 Esc Esc clears the draft and attached images (hermes_cli/cli_tui_mixin.py:1008) — test `two slow taps on Escape throw a draft away, and Up brings it back`; pictures cannot be attached here yet
- [ ] CLI-1695 Esc cancels secret, sudo, connection and slash-confirm prompts (hermes_cli/cli_tui_mixin.py:1821-1985) — (open: secret, sudo password and the confirmation of a slash command are cancelled with Esc, run in a terminal; `hermes.core.Ask` has no card for a connection yet)
- [x] CLI-1696 Esc Esc on an idle empty composer opens backtrack: pick an earlier prompt to edit and resend or fork from, with a transcript pager (hermes_cli/cli_backtrack.py:348-391; hermes_cli/cli_backtrack_browse.py:1) — tests `/rewind takes an earlier prompt back to the input line, and sending it cuts the conversation there`, `the transcript is walked with the arrows, f forks and Escape leaves`
- [x] CLI-1697 Ctrl+B (configurable `voice.record_key`) starts and stops voice recording (hermes_cli/cli_tui_mixin.py:1821-1985) — `app/voice.blood` "the record key is the byte a terminal sends for it", `packages/voice/desk_tests`
- [x] CLI-1698 Bracketed paste larger than `paste_collapse_threshold` (5 lines) or `paste_collapse_char_threshold` (2000 chars) collapses to a placeholder that expands on submit (hermes_cli/cli_tui_mixin.py:1821-1985; hermes_cli/cli_terminal_input.py:1) — test `inline paste consumes control keys as data …`; upstream's limits are 50 lines and 10000 characters today, and so are the port's
- [x] CLI-1699 A dragged or pasted file path is recognised and attached (hermes_cli/cli_terminal_input.py:1) — packages/cli/pictures_tests.blood, same test: a picture is attached, another file is named in the message
- [x] CLI-1700 Leaked terminal control sequences are stripped from submitted text (hermes_cli/input_sanitize.py:1) — test `paste leaks are removed at boundaries …`
- [x] CLI-1701 Ctrl+V / Alt+V attach an image from the clipboard (hermes_cli/cli_tui_mixin.py:1821-1985; hermes_cli/clipboard.py:1) — packages/cli/pictures_tests.blood, same test: keys, an empty paste, Ctrl+C lets go
- [x] CLI-1702 Ctrl+T or F6 opens the subagent monitor; Ctrl+R or F7 folds the live-work dock (hermes_cli/cli_tui_mixin.py:1821-1985; hermes_cli/cli_subagent_monitor.py:1) — `packages/cli/live_work_tests` "the open list chooses, reads, guides and stops …" and "the work beside the chat is listed above the prompt …" — `packages/cli/live_work_tests` "the open list chooses, reads, guides and stops …" and "the work beside the chat is listed above the prompt …"; both keys of each seen in a real terminal beside upstream
- [x] CLI-1703 Ctrl+G / Alt+G edit the draft in `$EDITOR` (hermes_cli/cli_tui_mixin.py:1821-1985) — tests `a draft given to the editor comes back …` and `arrows walk the lines …` (both keys)
- [x] CLI-1704 Ctrl+S stashes the draft; the stash panel uses up/down, Enter restores, `d` deletes one, `D` deletes all, Esc closes (hermes_cli/prompt_stash.py:1; hermes_cli/cli_tui_mixin.py:1821-1985) — test `Ctrl S restores one draft directly …`; `d` and `D` both delete the marked draft, as in upstream's `prompt_stash.py`
- [x] CLI-1705 Tab completes or accepts the suggestion; Right accepts the ghost suggestion (hermes_cli/cli_tui_mixin.py:1821-1985) — test `editor recalls history and accepts Unicode, multiline and slash completion`
- [x] CLI-1706 Ctrl+P opens the command palette (same as `/palette`) (hermes_cli/cli_modal_mixin.py:1) — typed: `/save, /title, /undo, /retry and the switches answer in the chat`, `composer restores a stash, clears drafts and opens the palette`
- [x] CLI-1707 While a turn runs, Enter follows the busy mode: `queue`, `steer` or `interrupt` (redirect), with the preview cut at 80 characters and a one-time hint about `/busy` (hermes_cli/cli_tui_mixin.py:1400-1470) — run in a terminal of 80x24 in all three modes: "Redirected current turn", "Steered", queued behind the turn, the preview cut at 80 characters, the tip about `/busy` once
- [x] CLI-1708 Slash commands that must not wait run at once instead of being queued as prompts (hermes_cli/cli_tui/inline_commands.py:1) — test `only commands about the running turn are carried out during it`
- [x] CLI-1709 Queued prompts survive in a durable FIFO owned by the gateway; `/queue` lists, edits, removes, moves and clears them, and anything that is not a valid verb form is queued as text (hermes_cli/cli_loops_mixin.py:614; hermes_cli/gateway_queue.py:1) — `packages/cli/queue.blood`, tests "a queue verb counts only when what follows fits it", "messages for later are listed, changed and taken back"; the server's side in `packages/rpc/host_tests.blood`
- [x] CLI-1710 A next-prompt suggestion appears as ghost text in the empty composer; otherwise a rotating placeholder from the locale catalog shows (hermes_cli/prompt_suggestion.py:1; hermes_cli/tips.py:40-78) — `packages/cli/editor.blood` "the guess for the next message stands in the empty line …", placeholder in `footer.blood` "inline composer fits the terminal …"
- [x] CLI-1711 Dangerous-command approval panel offers once / session / always / deny; spend approvals offer only once or deny; command, schedule and schedule-edit kinds have their own copy (hermes_cli/cli_approval_kinds.py:1-222) — tests `a job and a paid video are asked about in their own words`, `of the jobs on a card a yes means all, a no none, and a digit drops or keeps one`, and `approvals, clarifications and secrets reach the turn that asked` (packages/rpc)
- [x] CLI-1712 The approval panel is driven by up/down and number keys (hermes_cli/cli_approval_panel.py:1)
- [x] CLI-1713 A clarify question offers choices plus free text, with multiselect (space), batched questions (tab/shift-tab), number keys and a countdown (hermes_cli/cli_modal_mixin.py:1; hermes_cli/cli_tui_mixin.py:1821-1985) — tests `a form is answered in any order, with several picks, words of one's own and a question left out`, `the chat answers each question of a form and says so when the user leaves it` and `the choices of the open question stay in sight on a small terminal`
- [x] CLI-1714 Sudo password and secret-capture prompts are masked and can be cancelled (hermes_cli/cli_modal_mixin.py:1; hermes_cli/secret_prompt.py:1; hermes_cli/callbacks.py:1) — test `console answers approval and clarification without echoing secrets`
- [x] CLI-1715 Text modal prompts time out after 120 s by default (hermes_cli/cli_modal_mixin.py:1) — `packages/cli/chat_lines_tests` "a question of the chat that nobody answers is over, and nothing is thrown away"
- [x] CLI-1716 The terminal bell and OSC 9 / OSC 777 / OSC 99 desktop notifications fire when configured (hermes_cli/terminal_notify.py:1) — test `the bell rings only when asked for, and the notice passes tmux and Warp`; upstream sends OSC 9 and OSC 777, no OSC 99
- [x] CLI-1717 OSC 7577 program-resume reports are emitted so a terminal can relaunch the same session (hermes_cli/program_resume.py:1) — `packages/cli/way_back.blood` "the terminal learns how to bring a chat back, and forgets it when the user leaves" — `packages/cli/way_back.blood` "the terminal learns how to bring a chat back, and forgets it when the user leaves"; in a real terminal the command of the record brought the chat back
- [x] CLI-1718 Resizing repaints without leaving duplicated chrome in scrollback, and broken terminal input modes are healed (hermes_cli/cli_terminal_mixin.py:1; hermes_cli/cli_footer_split.py:1) — run in a terminal: 80, 40, 100 and 60 columns, idle with a draft and during a turn, one prompt and one status row stay; tests `a leaked mouse report resets the terminal, and that is said once` and `reports of the mouse and the cursor leave the text, other brackets stay`
- [x] CLI-1719 Extra key sequences (for example Shift+Enter under enhanced keyboard protocols) are recognised (hermes_cli/pt_input_extras.py:1) — test `keys of the enhanced keyboard protocols mean what the plain ones do, with a lock on too`; F13 to F24, which nothing uses, are read and dropped

### 3.V Transcript, status bar, dock

- [x] CLI-1720 Reasoning tags are stripped from answers; reasoning is shown in its own preview when `/reasoning show` (hermes_cli/cli_render.py:1; hermes_cli/cli_stream_mixin.py:1) — `packages/llm/wire/think_tests.blood` takes the tags out of every answer; "a turn is thoughts, rows and framed answers, each block apart from the next" in `packages/cli/turn_view_tests.blood`
- [x] CLI-1721 Skin colours are remapped on light-background terminals (hermes_cli/cli_render.py:1) — `packages/cli/auth_skin_tests` "on a light ground the colours made for a dark one are exchanged …"; the ground is read from the settings and COLORFGBG, the terminal itself is not asked — `packages/cli/skin.blood` "on a light ground the colours made for a dark one are exchanged …" and `packages/cli/typed_early.blood` "CLI-1721 the terminal says whether its ground is light …"
- [x] CLI-1722 Only the current turn's worker may paint the reply stream; output from an abandoned turn is dropped (hermes_cli/cli_stream_output.py:1; hermes_cli/cli_abandoned_turn.py:1) — `packages/rpc/host_tests` "a running turn takes a steer and stops on interrupt, for its own generation only"; D15: one host, one running turn per conversation, and what another turn sends is not taken
- [x] CLI-1723 `display.tool_progress` / `/verbose` levels off, new, all, verbose control tool lines; focus view shows only the prompt and the answer and restores the previous level when turned off (hermes_cli/focus_view.py:1; hermes_cli/cli_info_mixin.py:662) — `packages/cli/turn_view_tests.blood`, tests "focus view hides the rows and counts them, off hides them without a word, new skips repeats" and "focus view keeps the level of the rows for the time after, and is remembered"
- [x] CLI-1724 Live MCP progress shows on the spinner line as "<tool label> · 42% · message" only while exactly one call of that tool runs (hermes_cli/cli_stream_mixin.py:956) — test "CLI-1724 …" in `packages/cli/turn_view_tests.blood`
- [x] CLI-1725 A modern layout (config-selected) draws a glyph-grammar transcript with chrome anchored at the bottom (hermes_cli/cli_modern_layout.py:1) — `packages/cli/turn_view.blood`: `display.cli_layout` modern (default) or classic; texts of the test taken from the original's screen
- [x] CLI-1726 Attached and tool-produced images render inline in scrollback on capable terminals (hermes_cli/cli_inline_images.py:1) — `packages/cli/inline_pictures.blood` "a picture a tool looked at or made stands in the scrollback …"; half blocks only — `packages/cli/inline_pictures_tests.blood` "a picture a tool looked at or made stands in the scrollback …", `picture_kinds_tests` "AGT-408 …" for kitty and iTerm2; half blocks seen in a real terminal
- [x] CLI-1727 Chat-turn failures show plain-language copy in the response panel (hermes_cli/cli_chat_error_copy.py:1) — `packages/agent/failures_tests`, six tests of the copy by cause; the panel prints the answer's text as it comes
- [x] CLI-1728 Status bar fields are chosen by `display.status_bar.fields`: model, context_detail, context_pct, cache_hit, cache_state, latency, tps, compressions, bg_tasks, bg_processes, bg_subagents, goal, git_branch (opt-in), duration, prompt_elapsed, idle_since, focus, yolo, stash, battery, title, total_tokens (opt-in) (hermes_cli/cli_status_bar_mixin.py:1068-1090) — `packages/cli/turn_view_tests` "the bar names the pace of the model, its cache and the work beside the chat"; `prompt_cache_warm_until` is not sent by the host yet, so that field stays empty
- [x] CLI-1729 Context percentage colour: 95+ critical, above 80 bad, 50+ warn, else good; cache hit: 70+ good, 40+ warn, else bad (hermes_cli/cli_status_bar_mixin.py:227) — test `the status bar has three widths, colours by fill, and shows only the chosen fields`
- [x] CLI-1730 The status bar has three width tiers: under 52 columns, under 76, wide (hermes_cli/cli_status_bar_mixin.py:1) — test `the status bar has three widths, colours by fill, and shows only the chosen fields`
- [x] CLI-1731 Status bar glyphs ☤ ◎ ◷ ↑ 🗜️ ▶ ⚙ ⛓ ⎇ Σ; a goal shows as "⊙ goal 3/20" (hermes_cli/cli_status_bar_mixin.py:1) — same test
- [x] CLI-1732 `/statusbar battery [on|off|status]` persists `display.battery` and can show a live reading (hermes_cli/cli_status_bar_mixin.py:181) — test `the branch comes from the files of git, the battery from those of the kernel`; Linux only
- [x] CLI-1733 The live-work dock lists subagents, background processes, the active goal, loops and queued prompts (hermes_cli/cli_process_dock.py:1; hermes_cli/cli_session_dock.py:1) — `packages/cli/live_work_tests` "a goal and a loop stand above the other work …" — `packages/cli/live_work_tests` "a goal and a loop stand above the other work …"; seen in a real terminal beside upstream
- [x] CLI-1734 Background-process completions are delivered to their owning session as queued notification turns (hermes_cli/cli_process_notifications.py:1; hermes_cli/gateway_tools_notify.py:1) — `packages/rpc/host_tests` "a report starts a turn of its own, waits for the running one …", `packages/terminal/process_tests` "exits and matches are announced once"
- [x] CLI-1735 Startup prints one notice line per toolset switched off for unmet requirements (hermes_cli/tool_availability_notices.py:1) — packages/cli/notices.blood "a chat names what is off and the command that helps", "a terminal backend without what it needs says what is missing"; `hermes doctor` gives the same reason
- [ ] CLI-1736 After an interrupted or replayed connection (`session.replay_gap`) the CLI re-attaches and never splices a reply across the gap (hermes_cli/gateway_replay_gap.py:1) <!-- void: D15: no connection that could be lost lies between chat and host -->

### 3.W Setup wizard

- [x] CLI-1737 `hermes setup [model|tts|terminal|gateway|tools|telemetry|agent]` runs one section; an unknown one lists the available sections (hermes_cli/setup.py:603-640)
- [x] CLI-1738 Without a TTY or with `--non-interactive`, setup prints "☤ Hermes Setup — Non-interactive mode", the three `hermes config set model.*` commands and the `OPENROUTER_API_KEY`/`OPENAI_API_KEY` hint, and changes nothing (hermes_cli/setup.py:87-101)
- [x] CLI-1739 On a managed install the wizard is refused (hermes_cli/setup.py:684-693)
- [x] CLI-1740 The config is backed up (tag `pre-setup`) before anything changes; `--reset` writes the defaults and names the backup (hermes_cli/setup.py:694-703)
- [x] CLI-1741 `--portal` runs only the one-shot Nous Portal setup (hermes_cli/setup.py:710-713; hermes_cli/setup_quick.py:57)
- [x] CLI-1742 An existing install gets the full wizard showing current values (Enter keeps); `--quick` asks only missing items; `--reconfigure` is a no-op alias (hermes_cli/setup.py:720-745) — test `the three ways of a first setup, and the full wizard of an install that is there` and `quick setup asks for the picked keys only, and the summary names what still lacks`
- [x] CLI-1743 A first run offers to import from another agent ("Coming from another agent?"), with a checklist when several sources are found (hermes_cli/setup_agent_import.py:62-100) — tests in `packages/migrate/agents_tests.blood` and `import_tests.blood`, `CLI-1743 CLI-1745 …` in `packages/cli/setup_import.blood`; Claude Code, Codex and Cursor are read, the other agents are named with the reason
- [x] CLI-1744 A first run then asks "How do you want to power Hermes?" (imported model, detected key, Nous Portal, free tier, own key or subscription, Full setup, Blank Slate) (hermes_cli/setup_quick.py:159-200; hermes_cli/setup.py:677-681,746-769) — test `the three ways of a first setup, and the full wizard of an install that is there`. The rows of Nous Portal and its free tier are left out (D11)
- [x] CLI-1745 Full setup runs Model & Provider, Terminal Backend, Messaging Platforms, Tools; after an import each configured section offers to skip (hermes_cli/setup.py:639-674; hermes_cli/setup_migration.py:1) — test `CLI-1743 CLI-1745 …` in `packages/cli/setup_import.blood`
- [x] CLI-1746 Ctrl+C or cancel prints "Setup cancelled. Remaining sections were not changed."; menus support going back a step (hermes_cli/setup.py:127-260,614-621) — `packages/cli/setup_tests` and `cli_tests`: Ctrl+C says that nothing changed, the arrow to the left goes a step back
- [x] CLI-1747 The model section reuses the `hermes model` flow and reloads config afterwards (hermes_cli/setup.py:378-410) — test `the three ways of a first setup, and the full wizard of an install that is there`
- [x] CLI-1748 The agent section asks max iterations ("no limit" default), tool progress mode (off|new|all|verbose|log) and compression threshold 0.5-0.95 (hermes_cli/setup.py:449-503)
- [x] CLI-1749 Blank Slate disables everything but file and terminal tools, asks provider and terminal backend, then offers a walkthrough for skills, tools and messaging (hermes_cli/setup_quick.py:268-443) — test `the three ways of a first setup, and the full wizard of an install that is there`. What stays on keeps its tools: the list of what is off is the one of the original
- [ ] CLI-1750 The terminal section offers local, docker, modal, daytona, vercel, ssh, plugin backends and "Keep current"; ssh offers a connection test; docker offers the egress firewall (hermes_cli/setup_terminal.py:123-324) — (open: local, docker, ssh, Daytona and Vercel are asked for; docker offers the egress firewall (test `hermes setup …` in `setup_tests.blood`). Modal and the places of plugins are missing in the terminal tool itself (TLC-327, TLC-343))
- [ ] CLI-1751 The TTS section offers edge, elevenlabs, openai, xai, minimax, mistral, gemini, neutts, kittentts, the Nous managed option and "Keep current", with API-key prompts and local installs (hermes_cli/setup_tts.py:105-297) — (open: edge, ElevenLabs, OpenAI, xAI, MiniMax, Mistral and Gemini are tested in `setup_speech.blood`; NeuTTS and KittenTTS run their model in a Python package (`packages/web/tts.blood` says so), the managed speech is D11)
- [x] CLI-1752 The gateway section configures platforms (Telegram with token validation, allowlist and home channel; webhooks with port 8644 and HMAC secret), warns about missing home channels and offers to restart the gateway (hermes_cli/setup_platforms.py:19-335) — `app/gateway_setup.blood` "a messenger without a place for the results of jobs is named" and the tests beside it
- [x] CLI-1753 The telemetry section asks "Send shared metrics to Nous?" and writes both consent keys at once (hermes_cli/setup.py:533-575)
- [x] CLI-1754 The wizard ends with a tool availability summary (vision, web, browser, image, video, TTS, STT, Modal, skills hub, terminal) and next commands (hermes_cli/setup_summary.py:95-269) — packages/cli/setup_quick.blood "quick setup asks for the picked keys only, and the summary names what still lacks" (Modal is left out: no commands run there)
- [x] CLI-1755 `hermes whatsapp`, `hermes whatsapp-cloud` run their pairing/credential wizards (hermes_cli/main_platform_setup.py:1) — `app/whatsapp_setup.blood` "hermes whatsapp keeps each answer and enables the chat only after a pairing"
- [x] CLI-1756 `hermes slack manifest` prints or writes the Slack app manifest JSON (hermes_cli/slack_cli.py:1) — `app/features_slack_manifest` "the Slack manifest names the commands and is written on request"

### 3.M Model and provider picker, auth commands

- [x] CLI-1757 `hermes model` shows the provider picker, then per-provider flows (credentials, live or curated model list, endpoint), and saves `model.*` in config (hermes_cli/main_provider_setup.py:1; hermes_cli/model_setup_flows.py:1) — test `CLI-1757 hermes model signs in where a login is missing, and asks everything about an endpoint of one's own` (model_login_tests.blood), picker_flows_tests, cloud_models_tests; the credentials of Entra are tried with the first message
- [x] CLI-1758 Dedicated flows exist for Azure Foundry, AWS Bedrock, custom OpenAI-compatible endpoints and local models (hermes_cli/model_setup_flows_azure.py:1; hermes_cli/model_setup_flows_bedrock.py:1; hermes_cli/model_setup_flows_custom.py:1; hermes_cli/model_setup_flows_local.py:1) — `packages/cli/cloud_models_tests` "hermes model finds the language of an Azure endpoint and its models, or asks", "hermes model asks Bedrock for a region and the kind of login"
- [x] CLI-1759 Choosing a provider clears a stale `OPENAI_BASE_URL` from `.env` and says so (hermes_cli/main_provider_setup.py:36-49)
- [x] CLI-1760 The picker has an auxiliary-model menu: every built-in and plugin task plus delegation, showing current routing and effort (hermes_cli/main_provider_setup.py:69-195,240-320) (tests "CLI-1760 …" in `packages/cli/model_aux.blood` and "a side task of a plugin has its defaults under what the user set, and follows another task only as far as the user allows" in `packages/plugins/side_tasks_tests`)
- [x] CLI-1761 Per task: auto, a configured provider and model, or a custom endpoint, plus reasoning effort where the task takes one; "reset all to auto" reports how many changed (hermes_cli/main_provider_setup.py:203-395) — test `the menu of side tasks saves a provider or an endpoint, resets all, and a main effort is kept in config`
- [x] CLI-1762 A custom aux endpoint's key is stored in `.env` with a reference in config (hermes_cli/main_provider_setup.py:155-176) — test `the menu of side tasks saves a provider or an endpoint, resets all, and a main effort is kept in config`
- [x] CLI-1763 Menus are arrow-key lists with a numbered fallback that says "Please enter 1-N" / "Please enter a number" (hermes_cli/curses_ui.py:1; hermes_cli/main_provider_setup.py:397-410) — `packages/cli/picker.blood` "a terminal that cannot draw gets lists with numbers"
- [x] CLI-1764 `/model` flags: `--provider X`, `--reasoning LEVEL`, `--global`, `--session`, `--refresh`, `--once` (hermes_cli/model_switch.py:478-509)
- [x] CLI-1765 Persistence: `--once`/`--session` never persist, `--global` always, first-ever choice persists, otherwise only with `model.persist_switch_by_default: true` (default false) (hermes_cli/model_switch.py:515-525)
- [x] CLI-1766 "/model --once cannot be combined with --global"; `--once` needs a target; "/model --reasoning takes none, minimal, low, medium, high, xhigh, max, ultra or persistent." (hermes_cli/model_switch.py:555-615)
- [x] CLI-1767 `/model` with no argument opens an in-REPL picker with type-to-filter, subsequence match and reasoning-level step (hermes_cli/cli_model_switch_mixin.py:728,860-890,966)
- [x] CLI-1768 Expensive or data-training models ask for confirmation before switching (hermes_cli/model_cost_guard.py:1; hermes_cli/model_data_policy_guard.py:1; hermes_cli/cli_model_switch_mixin.py:742-778) — packages/cli/model_guard.blood tests: cost, data policy, large conversation; asked at start, `/model`, `hermes model`, setup; the session host asks too and gets its word back only after a yes (packages/cli/model_switch_tests.blood "a typed /model that the host asks about changes nothing without a yes")
- [x] CLI-1769 Switching warns when the new model's context will force compression on the next message (hermes_cli/context_switch_guard.py:1) — packages/cli/model_guard.blood test "a smaller window that the conversation no longer fits is told"
- [x] CLI-1770 A failed switch restores the previous runtime snapshot; the choice is persisted to the session so resume restores it (hermes_cli/cli_model_switch_mixin.py:39,604-660,795-860) — `packages/cli/model_switch_tests` "a switch that fails halfway puts the model back that was there …"
- [x] CLI-1771 `/model reset` returns to the configured default route (hermes_cli/cli_model_switch_mixin.py:329,1058)
- [x] CLI-1772 `/model --runtime [auto|codex_app_server]` and `hermes codex-runtime migrate` switch the OpenAI runtime and rewrite the managed block in `~/.codex/config.toml` (exit 1 on errors) (hermes_cli/codex_runtime_switch.py:1; hermes_cli/codex_runtime_plugin_migration.py:1) Evidence in ‘the runtime of OpenAI models is shown, set back, and switched on only where Codex works’ and ‘switching Codex on gives it the servers and tools of this profile, and a second time mends them’.
- [x] CLI-1773 `hermes moa list|configure|delete` manages Mixture-of-Agents presets; `/moa <prompt>` runs one (hermes_cli/moa_cmd.py:1; hermes_cli/cli_model_switch_mixin.py:1200) — `packages/cli/picker_flows_tests` "the picker of hermes model chooses the main model, a fallback and the models of a preset"
- [x] CLI-1774 `hermes fallback list|add|remove|clear|check` manages the fallback chain; `check` reports each entry's readiness without calling a model (hermes_cli/fallback_cmd.py:1; hermes_cli/fallback_check.py:1) (all but `check --live` and the picker of `add` is tested (`fallback lists, checks, removes and clears exactly the entries a switch would use`)) — same test
- [x] CLI-1775 `hermes auth` with no action shows the credential pool status and an interactive menu (add, remove, reset, set strategy) (hermes_cli/auth_commands.py:983-1098)
- [x] CLI-1776 `hermes auth add <provider>`: OAuth-capable providers are anthropic, nous, openai-codex, xai-oauth, qwen-oauth, minimax-oauth, openrouter; all but openrouter default to OAuth (hermes_cli/auth_commands.py:35-38,485-555) — `packages/cli/oauth.blood` tests (Codex, OpenRouter, xAI), `packages/llm/credential_minimax_tests`; Nous and Anthropic are D12, and the original has retired Qwen's sign-in too
- [x] CLI-1777 Adding with no key prints "No API key provided."; an unimplemented type says "`hermes auth add X` is not implemented for auth type T yet." (hermes_cli/auth_commands.py:463-535)
- [x] CLI-1778 Adding the same Codex account twice warns (hermes_cli/auth_commands.py:556) — `packages/cli/sign_in.blood` "a second Codex login of one account is named, another member or account is not"
- [x] CLI-1779 `hermes auth list` prints "<provider> (N credentials):" rows with id, label, type, source, exhaustion state and model cooldowns with time left (hermes_cli/auth_commands.py:208-280,625-687)
- [x] CLI-1780 `hermes auth remove|reset|refresh|priority` act by index, id or label and print "Removed X credential #N (label)", "Reset status on N X credentials", "Refreshed X credential #N (label); status: ok" (hermes_cli/auth_commands.py:575-812) — test `auth list shows keys of the environment, and remove clears and suppresses their source`, `auth refresh renews one login by its label and says what is dead`
- [x] CLI-1781 A requested priority that differs from the effective one is reported; priority only orders some strategies (hermes_cli/auth_commands.py:575-606)
- [x] CLI-1782 Pool strategies are fill_first, round_robin, random, least_used (hermes_cli/auth_commands.py:1065-1097)
- [x] CLI-1783 `hermes auth status <provider>` prints "X: logged in" with details and grant expiry, or "X: logged out (reason)"; no provider errors with an example (hermes_cli/auth_commands.py:819-863) — `packages/llm/credential_login_tests` "auth status and list match the CLI for stored, absent, environment and signed-out rows"; only Nous grants carry an end date (D12)
- [x] CLI-1784 `hermes auth status` covers Bedrock (auth source, region, identity) and Azure Entra ID (endpoint, scope, token result) (hermes_cli/auth_commands.py:924-980) — tests "CLI-1784 …" in `packages/llm/wire/cloud_status.blood`
- [x] CLI-1785 `hermes auth logout|disconnect|upgrade` clear or disconnect accounts; a refused disconnect says "Nothing was disconnected." (hermes_cli/auth_commands.py:864-923,1100) (`logout` works and `disconnect` refuses as upstream does without a plugin that offers it; `upgrade` is missing) — `packages/cli/pool_tests` "logout clears only the selected account and resets its selected route"; `upgrade` is D12
- [x] CLI-1786 A profile without its own login shows it inherits the default profile's and how to give it its own (hermes_cli/auth_commands.py:618-624; hermes_cli/login_inheritance.py:1) — `packages/cli/auth_skin_tests` "auth list and status of a profile say which login is the default profile's"
- [x] CLI-1787 `hermes login` / `hermes logout` and `/login` sign in and out of Nous or Codex; `/login` waits without blocking the composer (hermes_cli/cli_commands_mixin.py:1313; hermes_cli/subcommands/login.py:1; hermes_cli/subcommands/logout.py:1) — `packages/cli/oauth.blood` and `pool_tests` (Codex); Nous and with it `/login` are D12 and say so
- [x] CLI-1788 Sign-in failures use plain-language copy with a retry command (hermes_cli/auth_error_copy.py:1) — `packages/cli/sign_in.blood` "a sign-in that failed says what happened and which command tries again"

### 3.T Skins, tips, banner, language

- [x] CLI-1789 Built-in skins: default, ares, mono, slate, daylight, warm-lightmode, poseidon, sisyphus, charizard (hermes_cli/skin_engine.py:63)
- [x] CLI-1790 A skin has name, description, colors, light_colors, dark_colors, spinner, branding, tool_prefix (default "┊"), tool_emojis, banner_logo, banner_hero, customCSS (cap 32768 chars) (hermes_cli/skin_engine.py:15-41,382-408) — same file "a skin of the user brings its signs, words and menu, and a broken section is named and left out"; the cap of customCSS in `packages/rpc/skins.blood`
- [x] CLI-1791 User skins are `$HERMES_HOME/skins/<name>.yaml` (must contain `name`); they override a built-in of the same name when loaded but are not listed twice (hermes_cli/skin_engine.py:365-431)
- [x] CLI-1792 colors, spinner and branding inherit from the default skin; light_colors and dark_colors do not; an invalid section type is ignored with a warning (hermes_cli/skin_engine.py:382-408) — same test
- [x] CLI-1793 An unknown skin name warns and uses default; `display.skin` selects the skin (hermes_cli/skin_engine.py:424-481) — test `all nine skins load and user branding inherits defaults`
- [x] CLI-1794 `hermes skin list` marks the active skin with `*` and shows source and description; `hermes skin use` persists `display.skin` (hermes_cli/skin_cmd.py:40-92) — test `skin set copies a built-in skin once and refuses what is no colour`
- [x] CLI-1795 `hermes skin set <key> <#rrggbb>` edits one colour; a built-in is first forked to `<name>-custom`; a bad value prints "✗ 'X' is not a #rrggbb hex color", exit 1; running surfaces repaint within about a second (hermes_cli/skin_cmd.py:44-80) (colours, the copy and the refusal are tested (`skin set copies a built-in skin once and refuses what is no colour`); a running chat does not repaint, it needs a new start) — `packages/cli/auth_skin_tests` "skin set copies a built-in skin once and refuses what is no colour"; the repaint: `packages/rpc/watch_tests` "a new skin and a new pet are told with all a client needs to show them", `packages/tui/events_tests` "a skin is put on, …"
- [x] CLI-1796 `/skin [name]` lists or switches the skin (hermes_cli/cli_commands_mixin.py:1543) — test `/busy, /statusbar and /skin change the chat and keep the choice`
- [x] CLI-1797 Skins also drive prompt symbol, welcome, goodbye, response label, help header and completion menu colours (hermes_cli/skin_engine.py:44-60,482-563) — same test, and `packages/cli/turn_view_tests`
- [x] CLI-1798 Startup shows a random tip from the `tips.*` catalog keys in the active language (hermes_cli/tips.py:1-78) — tests `no tip names a Python script or a feature this port does not have`, `localized registry uses overlay before bundle with English fallback`
- [x] CLI-1799 The welcome banner shows logo and hero art, model, context length, cwd, session id, tools by toolset, MCP server status and skills by category (hermes_cli/banner.py:607-776; hermes_cli/cli_info_mixin.py:143-200) — test `welcome fits narrow, normal and wide terminals and uses the actual inventory`
- [x] CLI-1800 The banner title is "Hermes Agent vX (date)" with upstream/local commit or channel suffix (hermes_cli/banner.py:208-255) — `packages/cli/welcome.blood` "welcome fits narrow, normal and wide terminals and uses the actual inventory"; a program without a checkout has no commit to name after the date
- [x] CLI-1801 The update check runs in the background and prints "⚠ N commits behind — run <cmd> to update" without delaying startup (hermes_cli/banner.py:282-379) — `app/update_lines_tests` "a chat begins at once and tells of the newer release …", `packages/ops/update_tests` "a newer release is told once a day's question found it …"; the port counts releases, not commits
- [x] CLI-1802 `/personality [name]` lists or sets a personality overlay; `$HERMES_HOME/SOUL.md` is seeded from a template on first run (hermes_cli/personality.py:1; hermes_cli/default_soul.py:1) — `packages/prompt/build_tests` "personality command lists sets and clears a session overlay", `context_tests` "SOUL seeds once and only warns on a user file"
- [x] CLI-1803 Language resolution: explicit argument, then `HERMES_LANGUAGE`, then `display.language`, then `en` (agent/i18n.py:236-248) Tested by `an explicit language wins, a broken placeholder stays as written, and the clients get their layers` (packages/i18n).
- [x] CLI-1804 Bundled languages: en zh zh-hant ja de es fr tr uk af ko it ga pt ru hu ar, with name aliases such as zh-CN, jp, pt-BR (agent/i18n.py:41-92) Tested by the same test and `a program without the folder has every catalog, the same as the files` (packages/i18n).
- [x] CLI-1805 Catalog layers, top first: plugin language packs, `$HERMES_HOME/locales/<lang>.yaml`, bundled `locales/<lang>.yaml`, the same chain for `en`, then the bare key (agent/i18n.py:1-13) — tests `profile overlay plugin and English fallback preserve priority`, `localized registry uses overlay before bundle with English fallback`
- [x] CLI-1806 Locale files are nested YAML flattened to dotted keys with `{name}` placeholders; a bad format call shows the unformatted string (agent/i18n.py:250-278; agent/i18n_layers.py:60-90) Tested by `an explicit language wins, a broken placeholder stays as written, and the clients get their layers` (packages/i18n).
- [x] CLI-1807 `HERMES_BUNDLED_LOCALES` overrides the bundled catalog directory (agent/i18n.py:95-103)
- [ ] CLI-1808 All CLI output strings come from the `cli.*` namespace (1628 keys) of `locales/en.yaml`, shown verbatim (locales/en.yaml:1) — (open: of 1,628 keys 640 are shown by their key. The chat, its queue, questions and approvals, undo, recap, status, settings, reasoning, compression, pictures, worktrees and the last lines speak `display.language` (test "CLI-1808 …" in `packages/cli/spoken.blood`), and a German profile was run in the chat and in the full screen at 60 and 90 columns. The errors of a turn come from `cli.error.*`, and what the commands answer is looked up by its English line (`packages/cli/catalog_words.blood`). Left: lines that the catalog words otherwise than this program, which stay English; the rest has no such text here, mostly billing and subscription (D11, D12), parts of commands, tui and the model picker)
- [x] CLI-1809 Slash names, categories and tips come from `slash.*` and `tips.*` keys (locales/en.yaml:1) — test `localized registry uses overlay before bundle with English fallback`

### 3.P Completion

- [x] CLI-1810 Typing `/` completes built-in commands, skill bundles (▣), skills (⚡) and plugin commands (🔌), filtered to commands available here (hermes_cli/commands_completion.py:424-468) — `packages/cli/host_tests` "profile commands resolve, complete, appear in help and disappear on reload"
- [x] CLI-1811 Arguments complete for subcommands, skins, personalities, tools, handoff platforms and stacked skill names (hermes_cli/commands_completion.py:97-180,440-450) — `packages/cli/menu_arguments.blood` "skins, personalities, toolsets and platforms complete behind their command"
- [x] CLI-1812 `@` completes `@diff`, `@staged`, `@file:`, `@folder:`, `@git:`, `@url:` and fuzzy project files (file list capped at 5000, 20 shown) (hermes_cli/commands_completion.py:229-422) — same file and `packages/cli/host_tests`
- [x] CLI-1813 A path-like word completes filesystem paths, 30 entries (hermes_cli/commands_completion.py:181-227) — `packages/cli/editor.blood` "history skips credential prompts and path completion preserves tilde"; the 30 entries are asserted
- [x] CLI-1814 Ghost text suggests the shortest matching command name, then subcommands, then history (hermes_cli/commands_completion.py:485-531) — same test: the shortest name, then what follows it, then an earlier line
- [x] CLI-1815 `hermes completion bash|zsh|fish` prints a script generated from the live parser, completing subcommands, flags and profile names after `-p` (hermes_cli/completion.py:10-249) — the three scripts are byte for byte those of the original (run side by side); test `shell completions match canonical commands, visible flags and profile arguments` holds them to the parser

### 3.F config.yaml handling and the `config` command

- [x] CLI-1816 The effective config is DEFAULT_CONFIG, deep-merged with `$HERMES_HOME/config.yaml`, then the managed overlay, with `${VAR}` and `${env:VAR}` expansion (hermes_cli/config.py:1724; hermes_cli/config_effective.py:1; hermes_cli/config_env_refs.py:1)
- [x] CLI-1817 Merging recurses into mappings, so overriding one leaf keeps sibling defaults, and an empty section (`terminal:` with no value) is ignored (hermes_cli/config.py:1305-1320)
- [x] CLI-1818 Saving never writes a value equal to its default unless the key was already in the raw file; default-only subtrees are removed (hermes_cli/config.py:1433-1454,2028-2074)
- [x] CLI-1819 An unparseable config.yaml keeps the last known good settings (or defaults) and says which, with "Open it with `hermes config edit`, fix <line/column>, then run `hermes config check`." (hermes_cli/config_read_errors.py:33-70)
- [x] CLI-1820 A write is refused when the existing file cannot be read or parsed, so it is never overwritten with an empty read (hermes_cli/config_read_errors.py:236-290; hermes_cli/config_strict_read.py:1)
- [x] CLI-1821 Config backups go to `$HERMES_HOME/backups/config/config.yaml.<reason>.<YYYYMMDD-HHMMSS>`, newest 5 per reason, identical copies skipped (hermes_cli/config_backups.py:1-75)
- [x] CLI-1822 `_config_version` is 67; an older stamp is migrated on load paths that migrate (migration steps are out of area) (hermes_cli/config_defaults.py:2622; hermes_cli/config_version_stamp.py:1)
- [x] CLI-1823 Invalid typed-section values warn "X should be <kind>, got <type> (<raw>); using default ..." or "X must be one of (...)"; boolean words true/yes/on/false/no/off/0/1 are accepted (hermes_cli/config_schema.py:1-350) — `packages/config/issues_tests` "faulty settings get upstream's messages", printed by `packages/cli/auth_skin_tests` "a chat start names mistakes in config.yaml …"
- [x] CLI-1824 `agent.max_turns` accepts numbers, numeric strings and "unlimited" spellings; null, 0 or negative mean unlimited; garbage falls back to the default (hermes_cli/config.py:1495-1520)
- [x] CLI-1825 The home directory skeleton (cron, sessions, logs, memories, logs/curator, ...) is created with owner-only permissions; a managed install requires it to exist (hermes_cli/config.py:556; hermes_cli/config_home.py:58-80)
- [x] CLI-1826 Managed (IT-pushed) config and env values are immutable: writes to a managed key are refused (hermes_cli/managed_scope.py:1; hermes_cli/config.py:226)
- [x] CLI-1827 `hermes config` / `config show` prints ◆ sections (model, display, terminal, compression, aux overrides, skill settings, API keys) with secrets masked (hermes_cli/config_show.py:14-220)
- [x] CLI-1828 `hermes config edit` opens config.yaml in the editor (hermes_cli/config.py:2489-2516)
- [x] CLI-1829 `hermes config get <key> [--json] [--raw]` prints the resolved value; secrets are masked unless `--raw` or `security.redact_secrets: false` (hermes_cli/config.py:2978-3026)
- [x] CLI-1830 `config get` of a missing key prints "Config key not set: <key>" and may add "Did you mean: <key>" on stderr (hermes_cli/config.py:2978-3026)
- [x] CLI-1831 `config set|get|unset` with missing arguments prints the "Usage: hermes config ..." line with examples (hermes_cli/config.py:3112-3155)
- [x] CLI-1832 `config set` sends secret-shaped names, terminal SSH settings and bare UPPER_SNAKE names to `.env`, everything else to config.yaml, and prints "✓ Set <key> = <masked value> in <file>" (hermes_cli/config.py:840-865,2855-2935; hermes_cli/config_env_routing.py:1-60)
- [x] CLI-1833 Dotted keys may escape a literal dot as `\.` (hermes_cli/config.py:2573)
- [x] CLI-1834 An unknown top-level key is written with a notice; a key under a wrong prefix (`gateway.discord.x` where `discord.x` is known) is refused unless `--force`; other unknown sub-keys get a did-you-mean notice (hermes_cli/config.py:2580-2660,2855-2935)
- [x] CLI-1835 Values are coerced to bool, null, int, float, list or mapping unless the default is a string; a list/mapping literal that is not valid YAML prints "✗ Value for 'k' looks like a list/mapping but is not valid YAML/JSON (...) — nothing was written." (hermes_cli/config.py:2660-2681)
- [x] CLI-1836 A value of the wrong container shape for a list or mapping key is refused; `agent.disabled_toolsets` and `skills.disabled` accept a bare name as one item (hermes_cli/config.py:2683-2760)
- [x] CLI-1837 Replacing a whole mapping section with a scalar needs `--force`; bare `model` is the model-id shorthand (hermes_cli/config_section_guard.py:1; hermes_cli/config.py:2855)
- [x] CLI-1838 `api_base` is saved as `model.base_url` with a note (hermes_cli/config.py:2960-2975; hermes_cli/config_model_section.py:1)
- [x] CLI-1839 `config set terminal.*` also updates the matching `TERMINAL_*` variable in `.env` (hermes_cli/config.py:2920; hermes_cli/terminal_env.py:1)
- [x] CLI-1840 `config set` of a platform or gateway key is applied to a running gateway at once (hermes_cli/config.py:3135; hermes_cli/gateway_platform_live.py:1) — `packages/ops/live_tests`; the question goes to the gateway that serves the profile (`reconcile-platforms`, `packages/gateway/control_fleet_tests`)
- [x] CLI-1841 Changing provider or base URL clears credentials that belonged to the previous route (hermes_cli/config_route_guard.py:1-140)
- [x] CLI-1842 Credentials written to config are stored in `.env` and referenced from config.yaml (hermes_cli/config_secret_refs.py:1)
- [x] CLI-1843 `config unset` removes only user-set values: "✓ Unset <key> from <file>", or "Config key not set: <key>" (hermes_cli/config.py:3029-3065)
- [x] CLI-1844 `config path` and `config env-path` print the two file paths (hermes_cli/config.py:3244-3255)
- [x] CLI-1845 `config check` prints version status, Required and Optional env vars (✓ / ✗ missing / ○ with unlocked tools), the count of new options and "Saved configuration" warnings (hermes_cli/config.py:3200-3242)
- [x] CLI-1846 `config migrate` reports missing items, prompts for new keys, prints "✓ Configuration is up to date!" or "✓ Configuration updated!", exit 1 if a step fails (hermes_cli/config.py:3160-3198)
- [x] CLI-1847 An unknown config subcommand prints the usage block, exit 1; a refused write prints "Error: ..." exit 1 (hermes_cli/config.py:3256-3282) — test `unknown commands suggest close spellings or the moved command`; a refused write: test `config set` in packages/cli
- [x] CLI-1848 Deprecated `MESSAGING_CWD` / `TERMINAL_CWD` in `.env` warn that `terminal.cwd` is canonical (hermes_cli/config.py:1093-1116) — run in the real program: `gateway run` with `MESSAGING_CWD` in `.env` prints upstream's notice
- [x] CLI-1849 Structural mistakes in config.yaml are reported as issues by check, doctor and startup (hermes_cli/config.py:1030-1090; hermes_cli/config_issues.py:1) — run in the real program: `gateway run` with a `custom_providers` entry without `base_url` names the mistake; chat start and doctor by the test `a chat start names mistakes in config.yaml and says nothing about a sound one` and the doctor tests
- [x] CLI-1850 `custom_providers` entries are validated against their known fields (hermes_cli/config.py:949-1028; hermes_cli/config_providers.py:1) — `packages/llm/provider_config_tests` "profile matrix normalizes legacy names, preserves declared keys and scopes affinity to the provider"
- [x] CLI-1851 Root keys accepted without a default: custom_providers, fallback_model, mcp_servers, image_gen, video_gen, plugins, platform_toolsets, known_plugin_toolsets, known_builtin_toolsets, tool_gateway_declined_tools, group_sessions_per_user, thread_sessions_per_user, group_sessions, stt_echo_transcripts, reset_triggers, always_log_local, filter_silence_narration, multiplex_profiles, profile_routes, platforms, require_mention, unauthorized_dm_behavior, signal, allow_all_users, timeouts (hermes_cli/config.py:927-944)
- [x] CLI-1852 `cli-config.yaml.example` documents every section with commented examples (cli-config.yaml.example:1) — test `CLI-1852 every setting in the example is one Hermes reads, and an install can start from the file` (packages/cli/config_example_tests.blood); without the shared metrics (D11)

### 3.N .env files and process environment

- [x] CLI-1853 Load order: `$HERMES_HOME/.env` overriding the process env (and clearing known keys absent from it), `.op.env` (no override, only without `OP_SERVICE_ACCOUNT_TOKEN`), project `.env` (override only when there is no user `.env`), config backend, external secret sources, managed `.env` last, then `terminal.*` from config re-applied (hermes_cli/env_loader.py:1095-1260)
- [x] CLI-1854 Before loading, the user and project `.env` are sanitized (hermes_cli/env_loader.py:1095; hermes_cli/config.py:2130-2145)
- [x] CLI-1855 Decoding: UTF-16 with BOM is rewritten to UTF-8, a UTF-8 BOM is stripped, latin-1 is the fallback, NULs are removed, UTF-32 is left alone with a warning (hermes_cli/env_loader.py:1)
- [x] CLI-1856 Values of `*_API_KEY`, `*_TOKEN`, `*_SECRET`, `*_KEY` are reduced to ASCII (hermes_cli/env_loader.py:1)
- [x] CLI-1857 `export KEY=v`, `KEY = v`, quotes, `${VAR}` and `${VAR:-default}` are supported; a bare `KEY` line has no value (hermes_cli/dotenv_parser.py:1-167)
- [x] CLI-1858 Launch-only keys in a `.env` are ignored with "<file>: ignoring launch-only key <K> — only the launch environment may set it" (hermes_cli/env_loader.py:1)
- [x] CLI-1859 Writes are locked, atomic (temp, fsync, rename) and keep the file mode on container mounts, else 0600; a save replaces every spelling of the key instead of appending (hermes_cli/config.py:2250-2364)
- [x] CLI-1860 Values with whitespace, quotes, `#` or shell-special characters are quoted (hermes_cli/config.py:2211-2218)
- [x] CLI-1861 Writing is refused for names on the denylist (PATH, PYTHONPATH, EDITOR, HERMES_HOME, HERMES_YOLO_MODE, prefixes LD_, DYLD_, GIT_CONFIG_, ...): "Environment variable 'K' is on the writer denylist..." (hermes_cli/config.py:92-176)
- [x] CLI-1862 Credential values are checked before being written (placeholder, truncated or wrong-kind values) (hermes_cli/config_credential_values.py:1)
- [x] CLI-1863 Numbered siblings (`OPENAI_API_KEY_2`, `_3`, ...) are credential pool members (hermes_cli/config_env_routing.py:30-40) — `packages/llm/credential_tests` "numbered keys join the pool of each provider that reads keys from the environment"
- [x] CLI-1864 Provider profiles contribute their own `*_API_KEY` / `*_BASE_URL` entries to the optional env table, and core entries win (hermes_cli/config_provider_env.py:26-60)
- [x] CLI-1865 Missing provider keys in the active profile are reported before any request is made (hermes_cli/runtime_provider_missing_key.py:1) — `packages/llm/provider_config_tests` "profile matrix distinguishes a CLI destination from automatic key selection"
- [x] CLI-1866 `/reload` re-reads `.env`; `/reload mcp` and `/reload skills` reload those (hermes_cli/cli_reload_command.py:1; hermes_cli/config.py:2402-2418) — `packages/cli/chat_lines_tests` "/reload reads the keys, the MCP servers after a question, or the skills"
- [x] CLI-1867 `hermes secrets bitwarden|onepassword` sources resolve keys at load time; `sync` is a dry run unless `--apply` (hermes_cli/secrets_cli.py:65; hermes_cli/onepassword_secrets_cli.py:60) — test `1Password is set up, mapped, read and switched off, and no value is shown or handed on` and test `Bitwarden is set up, checked, read and switched off, and its token goes only to a safe address`

### 3.H Sessions, export, resume

- [x] CLI-1868 `hermes sessions list` defaults to 20 rows, adds a probe row to detect truncation and then says to use a bigger `--limit`; "No sessions found." when empty (hermes_cli/sessions_cmd.py:361-415) — test `CLI imports, renames, lists and exports a stored conversation`
- [x] CLI-1869 The list columns depend on whether any row has a title or workspace (Title, Preview, Workspace, Last Active, Src, ID); changed platform shows as "created→current" (hermes_cli/sessions_cmd.py:385-414)
- [x] CLI-1870 `--workspace NEEDLE` matches a path substring or the exact repo basename (hermes_cli/sessions_cmd.py:370-376)
- [x] CLI-1871 `sessions export` writes jsonl (default), md, qmd, html or trace; `--only user-prompts` allows jsonl or md only (hermes_cli/sessions_cmd.py:417-560) — `packages/cli/session_export_tests` "session exports validate paths before reads and enforce message limits", `app/command_lines_tests` for jsonl and md
- [x] CLI-1872 jsonl requires an output path ("-" for stdout); html requires a file path (hermes_cli/sessions_cmd.py:524-534)
- [x] CLI-1873 md/qmd exports carry YAML front matter, headings per message, a verification block with a SHA256 of the body, a `manifest.jsonl` entry and refuse to overwrite without force (hermes_cli/session_export_md.py:87-239)
- [x] CLI-1874 html export is one self-contained file, with a sidebar when it holds several sessions (hermes_cli/session_export_html.py:790-807)
- [x] CLI-1875 `--redact` (default on unless `--no-redact`) removes secrets from exported data (hermes_cli/session_export_md.py:170; hermes_cli/sessions_cmd.py:430-436)
- [x] CLI-1876 `sessions.max_export_messages` refuses an oversized export ("Error: ..."); 0 disables (hermes_cli/sessions_cmd.py:446-465)
- [x] CLI-1877 `--dry-run` on export needs a filter: "--dry-run requires at least one filter." (hermes_cli/sessions_cmd.py:487-491)
- [x] CLI-1878 `--format trace` exports a trace bundle, optionally uploaded (`--upload`, `--public`) (hermes_cli/sessions_cmd.py:552-610) — tests `AGT-327 …` (packages/cli/trace_push_tests.blood)
- [x] CLI-1879 `sessions delete` asks "Delete session 'ID' and all its messages? [y/N] " and notes a pinned one (hermes_cli/sessions_cmd.py:717-733)
- [x] CLI-1880 Delete is refused for a lost turn (points to `hermes sessions discard`), a busy session or an active write guard (hermes_cli/sessions_cmd.py:734-752) — `packages/cli/session_actions_tests` "session removal distinguishes EOF and a decline, warns on pinned sessions and respects a live lease"; the live lease is the write guard
- [x] CLI-1881 Bare `prune` means older than 90 days; any filter removes that default (hermes_cli/sessions_cmd.py:844-848)
- [x] CLI-1882 Bare `archive` is refused: "Refusing to archive every ended session: pass at least one filter ..." (hermes_cli/sessions_cmd.py:854-857)
- [x] CLI-1883 prune/archive act only on ended sessions (note printed for open matches; `--include-open` for archive only), skip pinned and, for prune, archived ones unless asked (hermes_cli/sessions_cmd.py:859-885) — test `what a filter spares is said, and no answer or a no changes nothing`
- [x] CLI-1884 prune/archive show the first 15 matches with the activity span and ask "[y/N]"; `--dry-run` shows all and changes nothing (hermes_cli/sessions_cmd.py:886-910)
- [x] CLI-1885 With the gateway running, prune is applied by the owner process (hermes_cli/sessions_cmd.py:912-919; hermes_cli/sessions_owner.py:1-38) — (open: a prune while the gateway runs is refused with "not ported yet": the control line of the gateway has no verb for it) — tests `the gateway deletes the sessions a prune picked, and keeps what is open, at work or still has a later part` (packages/gateway), `sessions go through the gateway a few at a time, and what it does not delete is counted or told` (packages/ops), `a prune beside a running gateway is carried out by the gateway, never behind its back` (app/owner_prune_tests.blood). The way is the control socket, as the gateway has no session socket yet
- [x] CLI-1886 prune deletes compression lineages only as a unit; archive flips a lineage through its tip (hermes_cli/sessions_cmd.py:860-872) — test `a compressed conversation is deleted and archived as a whole, and chats nobody used can go`
- [x] CLI-1887 `--never-active` prunes keyed rows never used and older than 30 days (hermes_cli/sessions_cmd.py:752-814) — test `a compressed conversation is deleted and archived as a whole, and chats nobody used can go`
- [x] CLI-1888 `sessions browse` is an arrow-key picker with live search that resumes the choice (hermes_cli/sessions_cmd_browse.py:1-281)
- [x] CLI-1889 `sessions optimize`, `optimize-storage`, `clean-markers`, `repair`, `recover`, `set-journal-mode`, `repair-routing`, `repair-profiles`, `repair-prompts`, `refresh-prompts`, `retitle-skills`, `stats`, `pin`, `unpin`, `pinned`, `adopt`, `discard` are maintenance verbs over the state store (hermes_cli/sessions_cmd.py:1052-1563) — `app/command_lines_tests` "command lines print what upstream prints and end with its codes", `packages/cli/session_upkeep_tests`, `session_routing_tests`, `session_actions_tests`
- [x] CLI-1890 `sessions import --from claude|codex [path]` imports a foreign transcript (picker of 25 when no path) (hermes_cli/foreign_sessions.py:131-338) — packages/cli/foreign_sessions.blood with tests; `--resume @claude` and `--resume @codex` choose, import and go on
- [x] CLI-1891 A per-session writer lease stops two processes writing one session; refusals name the holder and its age, and `max_concurrent_sessions` limits live ones (hermes_cli/active_sessions.py:35-200) — tests `CLI-1891 …` in `packages/seats` and `packages/cli/seat_tests.blood`: a chat another process has open is refused with its holder and its age, and the user stays where they are; `max_concurrent_sessions` counts chats of a terminal too. The full screen and the desktop take their seat when the rpc host calls `hermes.seats` in `prompt.submit`
- [x] CLI-1892 `/new` starts a fresh session id with cleared agent state; `/clear` also clears the screen (hermes_cli/cli_session_mixin.py:586; hermes_cli/cli_loops_mixin.py:190,288) — test `/new, /clear and /redraw begin on a clean page, and what the command line asked for is over`
- [x] CLI-1893 `/history` shows the conversation with roles and optional timestamps (hermes_cli/cli_session_mixin.py:447) — `packages/cli/session_slash_tests` "the history shows who said what, and when only where the time is known and wanted"
- [x] CLI-1894 `/resume` lists recent sessions or switches by number, id or title; `all`, `full`, `search <query>` widen it (hermes_cli/cli_commands_mixin.py:648; hermes_cli/session_listing.py:52-135) — `packages/cli/chat_lines_tests` "/resume shows the last conversations and takes a number, an id or a title"
- [x] CLI-1895 `/branch [name]` forks the full history into a new session (hermes_cli/cli_commands_mixin.py:752) — test `/branch copies the conversation and goes on in the copy`
- [x] CLI-1896 `/retry` drops the last exchange and resends; "nothing to retry" case handled (hermes_cli/cli_session_mixin.py:812) — packages/cli/session_slash_tests.blood "chat commands about a conversation" (resend) and "chat commands before the first message, and the switches" (nothing to retry)
- [x] CLI-1897 `/undo [N]` rewinds N user turns, soft-deletes rows, prefills the composer and names files those turns changed (hermes_cli/cli_session_mixin.py:858; hermes_cli/cli_undo_hint.py:1) — test `undo takes the turns the user wrote and puts the oldest of them back into the composer`
- [x] CLI-1898 `/save json|md|html [filename] [redact]` writes `hermes_session_<id>.<fmt>`; bare `/save` shows usage (hermes_cli/cli_session_mixin.py:166,726; hermes_cli/session_export.py:344-376) — typed: `/save, /title, /undo, /retry and the switches answer in the chat` (all three formats, a name, `redact`); like the original, the terminal names a file without a name `sessions/saved/hermes_conversation_<time>.<fmt>`, the gateway `hermes_session_<id>.<fmt>`
- [x] CLI-1899 `/title`, `/compress [here [N]|focus|--preview|--dry-run]`, `/context [all]`, `/usage`, `/insights [--days N] [--source S]` report or change the session (hermes_cli/cli_session_mixin.py:1010; hermes_cli/cli_info_mixin.py:773,838,948) — tests `chat commands about a conversation`, `the finer forms of the chat commands …`, `the context table counts each part once and never hides a small one`, `dispatch insights filters sources …`
- [x] CLI-1900 `/handoff <platform>` marks the session for a gateway platform, waits, and exits the CLI only on success (hermes_cli/cli_commands_handoff.py:41-193) — test `/handoff gives the conversation to a chat and leaves once it has arrived`
- [x] CLI-1901 `/rollback [diff] N [file|--all]` lists, diffs or restores checkpoints and undoes the last turn (hermes_cli/cli_commands_mixin.py:404) — test `/rollback lists, compares and restores the checkpoints of the conversation`
- [x] CLI-1902 `/diff [working|staged|all|session] [--stat] [path]` shows git changes (hermes_cli/cli_commands_mixin.py:489; hermes_cli/working_diff.py:1) — tests in `app/checkpoint_tests.blood` for `session`, `--stat` and paths

### 3.I Profiles

- [x] CLI-1903 Profiles live in `<root>/profiles/<id>/`; `default` is the root home itself; the sticky choice is `<root>/active_profile` (hermes_cli/profiles.py:291-308,441)
- [x] CLI-1904 Names: lowercase letters, numbers, '-' or '_', starting with a letter or number, up to 64 chars; input is lowercased; the error suggests a valid name and the create command (hermes_cli/profiles.py:348-396)
- [x] CLI-1905 Reserved names: hermes, default, test, tmp, root, sudo (`default` is accepted as the root alias); aliases are validated against path traversal (hermes_cli/profiles.py:279,398-423)
- [x] CLI-1906 A new profile gets memories, sessions, skills, skins, logs, plans, workspace, cron, home, plus a `.env` with a three-line header and a SOUL.md (hermes_cli/profiles.py:47,110-114)
- [x] CLI-1907 `--clone` copies config.yaml, .env, SOUL.md, memories/MEMORY.md, memories/USER.md and the revoked-skills list; channel tokens and allowlists are left out unless asked (hermes_cli/profiles.py:50-53; hermes_cli/profile_channels.py:1; hermes_cli/profile_cmd.py:168-190)
- [x] CLI-1908 `--clone-all` excludes runtime files, history (state.db, sessions, backups, snapshots, checkpoints, cron) and, from the default profile, installed runtimes and other profiles (hermes_cli/profiles.py:56-105)
- [x] CLI-1909 `--no-skills` writes `.no-bundled-skills` and skips skill seeding (hermes_cli/profiles.py:107; hermes_cli/profile_cmd.py:246-252)
- [x] CLI-1910 Each profile gets a wrapper `~/.local/bin/<name>` running `hermes -p <name> "$@"`; a PATH warning follows when the directory is not on PATH (hermes_cli/profiles.py:558-584; hermes_cli/profile_cmd.py:255-264)
- [x] CLI-1911 `profile create` prints what was cloned and "Next steps:" with setup, chat and gateway commands (hermes_cli/profile_cmd.py:203-280)
- [x] CLI-1912 `hermes profile` shows active profile, path, model, gateway state, skill count and alias (hermes_cli/profile_cmd.py:86-105) — test `the profiles stand in a table, with their alias, what is half deleted, and who shares a bot`
- [x] CLI-1913 `profile list` prints a Profile / Model / Gateway / Alias / Distribution table, marking the active one and unfinished deletes "delete incomplete"; it warns about shared credentials (hermes_cli/profile_cmd.py:107-157) — test `the profiles stand in a table, with their alias, what is half deleted, and who shares a bot`
- [x] CLI-1914 `profile use` prints "Switched to: X" (hermes_cli/profile_cmd.py:158-166)
- [x] CLI-1915 `profile delete`/`rename` wait out the live owner, remove services, wrappers and rekey durable identity (hermes_cli/profiles_remove.py:1; hermes_cli/profiles_service_cleanup.py:1; hermes_cli/profile_identity.py:1) — `packages/ops/profile_identity_tests` "a gateway that runs lets go of a profile before it moves, and learns what came of it" and "without a gateway the chats and routes of a profile are settled in the databases", `profile_tests` "a renamed profile keeps the checkpoints of the projects inside it"
- [x] CLI-1916 `profile export` writes a `.tar.gz` without credentials, databases, logs and caches (the default profile uses an allow-list); `import` creates a new profile from it (hermes_cli/profiles.py:231-276; hermes_cli/profiles_export_scrub.py:1; hermes_cli/archive_safe.py:1) — tests `portable export masks tokens and secret envelopes without dropping ordinary prose` and the one before it in `packages/ops/profile_tests.blood` (allow-list, import into a new profile). Everything under `env` and `headers` in config.yaml is masked, which is more than the original does
- [x] CLI-1917 `profile install|update|info` handle git-distributed profile packages with a manifest (name, version, author, required Hermes, env vars) and only overwrite distribution-owned files (hermes_cli/profile_distribution.py:1; hermes_cli/profile_cmd.py:39-85)
- [x] CLI-1918 `profile describe` sets or auto-generates a description with the `profile_describer` auxiliary model (hermes_cli/profile_describer.py:1) — test in `app/side_commands_tests.blood`
- [x] CLI-1919 With a running gateway, create goes through its `profiles.create` RPC (hermes_cli/profile_provision_gateway.py:1) (With `HERMES_TUI_GATEWAY_URL` naming a gateway elsewhere, `hermes profile create` asks its `profiles.create` once and tells its receipt or its refusal, with what to do next; a local home keeps the local way. Tests "CLI-1919 …" in packages/ops/receipt_told_tests.blood; run of 2027-01-02 between two homes with a gateway in one of them: created there and not here, cloned, a name taken, a name and a source that are none, nobody there, an address that is none (12 of 12); a token that is refused was not part of it)
- [x] CLI-1920 `/profile` shows the active profile name and home (hermes_cli/cli_commands_session_tools.py:313) — `packages/cli/chat_lines_tests` "/save, /title, /undo, /retry and the switches answer in the chat"

### 3.J Backup, import, snapshots, uninstall

- [x] CLI-1921 `hermes backup [-o path]` writes `~/hermes-backup-YYYY-MM-DD-HHMMSS.zip` (deflate 6); a directory or non-.zip output is completed; an unwritable path prints "Error: cannot write backup to X: ..." exit 1 (hermes_cli/backup.py:440-462) — test `backup and restore preserve secrets, retain the original and pause routines on request`
- [x] CLI-1922 Backups exclude code, caches, venvs, node_modules, backups, snapshots, checkpoints, browser profiles, SQLite sidecars, pid and lock files (hermes_cli/backup.py:92-165)
- [ ] CLI-1923 SQLite files are snapshotted with the backup API and integrity-checked; memory-provider files outside the home go under `_external/` (hermes_cli/backup.py:189,375-395; hermes_cli/backup_integrity.py:1) — (open: databases are copied and checked (`packages/ops/backup_tests`); a memory provider cannot name its files outside of the home, as its host protocol has no call for it)
- [x] CLI-1924 Publication is atomic and owner-only, and only one backup runs at a time (hermes_cli/backup_atomic.py:1; hermes_cli/backup.py:201-238)
- [x] CLI-1925 Progress prints "Scanning ...", "Backing up N files ...", then "Backup complete|incomplete" with sizes, skipped directories and "Restore with: hermes import X" (hermes_cli/backup.py:508-585) — test `backup and restore preserve secrets, retain the original and pause routines on request`; `live backup reads committed WAL data without stopping the gateway` for an incomplete one
- [x] CLI-1926 `--quick` snapshots state.db, config.yaml, .env, auth.json, cron, gateway, project, memory, kanban and pairing stores into `state-snapshots/`, keeping 20 (hermes_cli/backup.py:996-1020) — test `a chat lists, makes and prunes snapshots, and import puts one back`
- [x] CLI-1927 `hermes import <zip>` validates the archive, warns when the target is already configured and asks "Continue? [y/N]" unless `--force` (hermes_cli/backup.py:643-700)
- [x] CLI-1928 Import checks integrity first, never overwrites gateway_state.json, gateway.pid, cron.pid, gateway.lock, processes.json, restores secret files with mode 0600 and rejects path escapes (hermes_cli/backup.py:167-188,810-962)
- [x] CLI-1929 Import pauses the restored routines when asked to (`--routines-paused`) and says so (hermes_cli/backup.py:576-585; hermes_cli/import_record.py:1)
- [ ] CLI-1930 `import --keep-host` keeps the host's own settings, with an undo snapshot (hermes_cli/backup_keep_host/policy.py:1; hermes_cli/backup_keep_host/undo.py:1) <!-- void: upstream's full merge is for an agent that its managed cloud set up (D11: signed in to Nous, Nous routing, the portal's OAuth gate); here `--keep-host` leaves the host's `.env`, `config.yaml`, `auth.json` and the active profile alone (packages/ops/backup_tests) -->
- [x] CLI-1931 `/backup snapshot [list|create|restore|prune]`, `/backup export`, `/backup import` do the same from the REPL (hermes_cli/cli_backup_command.py:1; hermes_cli/cli_commands_mixin.py:558-650) — tests in `packages/ops/backup_tests.blood` (`backup chat`)
- [x] CLI-1932 `hermes uninstall` asks "1) Keep data 2) Full uninstall 3) Cancel", stops services and removes launchers and PATH entries; `--yes` skips prompts and `--full` wipes data; a full uninstall from the default profile also offers to remove named profiles (hermes_cli/uninstall.py:857-960) — `packages/ops/uninstall_tests.blood`, four tests. The program is one file, so there are no launchers or PATH entries of its own; an installed service goes through the tested `gateway uninstall`. Deviation: this program is a guest in `~/.hermes`. Where the original lives too (`hermes-agent/`, `installs/` or a `state.db`; ours is `state.blood.db`) the warning and `--dry-run` name what it loses, `--full --yes` and `--data --yes` refuse with 1 and remove nothing, and "keep data" leaves its service and its running gateway alone
- [x] CLI-1933 `hermes checkpoints` status/list/prune/clear manage the checkpoint store (hermes_cli/checkpoints.py:190-220) — the same words as upstream for status, list, prune and clear, compared on 1 January 2027; tests in `packages/checkpoint/store_tests.blood`

### 3.G Chat runs through the gateway (the same files are listed in server-ops.md §2; agree one owner)

- [ ] CLI-1934 The classic CLI (interactive, `-q`, `-Q`) never builds an agent in-process: `HermesCLI` drives a gateway-backed agent facade and turns go out as `prompt.submit` with no local fallback (hermes_cli/main.py:1398-1401; hermes_cli/gateway_agent.py:1; hermes_cli/gateway_client.py:413-458) <!-- void: D15: the chat runs the session host itself, there is no gateway process between -->
- [ ] CLI-1935 stream-json output, `--safe-mode`, `--ignore-user-config` and `-z/--oneshot` use the thin transport view (`GatewayChatView`), not `HermesCLI` (hermes_cli/main.py:1398-1401, 2660-2666; hermes_cli/gateway_chat.py:186-200) <!-- void: D15: one view for every kind of run -->
- [x] CLI-1936 A run is finite when `-z`, `--oneshot`, `-Q`, stream-json, or `-q` with stdin or stdout not a TTY; finite runs connect `sessions_only` so starting the gateway wakes no bot or cron ticker (hermes_cli/gateway_chat.py:193-197) — `packages/cli/chat.blood` "safe mode and finite launches are explicit and preserve zero limits"; D15: the host is in the process, no gateway is woken
- [x] CLI-1937 Unsupported flags on the transport path fail with "Unsupported gateway CLI options: <flags>. No local fallback or policy changes were made." plus a per-flag "use <x>" line (hermes_cli/gateway_chat.py:115-125) — test `flags a bare run cannot keep are named, each with the way that works`
- [x] CLI-1938 `--create-if-missing` without `-c <name>` is one of the unsupported options (hermes_cli/gateway_chat.py:117-118) — test `flags a bare run cannot keep are named, each with the way that works`
- [x] CLI-1939 `--safe-mode`/`--ignore-user-config` on a new session without `--model` fails: "... read no profile default: pass --model explicitly." with an example (hermes_cli/gateway_chat.py:129-133) — test `flags a bare run cannot keep are named, each with the way that works`
- [x] CLI-1940 Bare `-c` and `--resume latest` pick the latest session (this terminal's breadcrumb first for `-c`); the word `latest` beats a session titled "latest" (hermes_cli/gateway_chat.py:106-112, 165-185) — test `-c and --resume latest go on with the last conversation of this folder, a name finds its own`
- [x] CLI-1941 `--resume X` / `-c NAME` tries exact id, then title (latest lineage); miss: "No session found matching 'X'. Use 'hermes sessions list' to see available sessions, or pass -c <name> --create-if-missing ..." (hermes_cli/gateway_chat.py:216-229) — tests `a conversation is opened by its id or title, and made only when that was asked for`, `-c and --resume latest go on …`
- [x] CLI-1942 Resume keeps the session's frozen launch policy: repeating the same creation flags is fine, a different value is refused naming each flag and the slash command that changes it (`/model`, `/reasoning`, `/yolo`), prefixed `Error:` and exit 2 (hermes_cli/gateway_chat.py:272-304, 327-352) — test `resume checks explicit policy including model aliases and zero budget`
- [x] CLI-1943 `session.create` sends source `oneshot` for finite runs (when the gateway offers it) else `cli`; explicit `--source` wins; unknown source or creation parameter is an error (hermes_cli/gateway_chat.py:231-259) — test `a run says where it comes from, and a source nobody knows is refused`
- [x] CLI-1944 The caller's cwd (or `--in`) is sent as the session cwd; a gateway lacking `cwd` errors with `--in` and otherwise warns that it uses its own directory (hermes_cli/gateway_chat.py:136-150, 248-253) — same test; D15: the host is in the process, there is no gateway that could lack `cwd`
- [x] CLI-1945 Start prints `Session: <stored id>` on stderr (not for `-z`); interactive launches write a per-terminal breadcrumb (hermes_cli/gateway_chat.py:264-267) — test `each terminal remembers its own conversation …`
- [x] CLI-1946 Finite runs print the reply on stdout, then `session_id: <id>` on stderr (not for `-z`) (hermes_cli/gateway_chat_view.py:647-658, 750-762) — test `finite runs obey stdout stderr exit and usage contracts`
- [ ] CLI-1947 A finite run that needs an approval or answer detaches without cancelling: "Input required; detached without cancelling. Resume this session interactively.", exit 3 (hermes_cli/gateway_chat_view.py:607-631) <!-- void: the chat runs without a second process (D15): once a finite run ends nobody is left to wait for the answer, so the approval is refused and the run goes on -->
- [x] CLI-1948 A finite run on a session with an unresolved unknown turn refuses before submitting and names `hermes sessions discard <id> --yes` and `/discard` (hermes_cli/gateway_chat_view.py:688-695) — test `a single question to a conversation with a lost turn is not sent`
- [x] CLI-1949 Exit codes: `-z` 0/2/130 (1 = completed without reply text, with a stderr line); `chat -q/-Q` 0/1/130 (hermes_cli/gateway_chat_view.py:663-673, 727-736; hermes_cli/oneshot.py; hermes_cli/turn_exit.py) — tests `finite runs obey stdout stderr exit and usage contracts`, `partial turns are never success …`
- [ ] CLI-1950 A lost event stream re-attaches with `session.resume`, never splices a reply across the gap, and recovers each own turn from `prompt.receipt` (hermes_cli/gateway_chat_view.py:228-283; hermes_cli/gateway_replay_gap.py:1) <!-- void: D15: no connection that could be lost lies between chat and host -->
- [ ] CLI-1951 View controls answered by the client: `/stop` (session.interrupt), `/approve|/answer <prompt_id> ...`, `/discard`, `/branch`, `/model`, `/compress`, `/yolo [on|off]`, `/help`, `/quit|/exit|/detach` (hermes_cli/gateway_chat_view.py:458-521) <!-- void: D15: the program holds the session host itself, there is no chat as a client of a gateway; the same commands are answered by `chat_lines.blood` -->
- [ ] CLI-1952 Every other registry command goes to the gateway as `slash.exec`; a `skill`/`send` reply is submitted as a prompt after its notice; refusals print "/name is not available on the shared gateway yet. Parity table: <url>" or "Unknown command: /name (use /help)" (hermes_cli/gateway_chat_commands.py:38-40, 182-214) <!-- void: D15: as CLI-1951; commands nobody answers say "Unknown command …" -->
- [ ] CLI-1953 Thin view input: toolbar `☤ <model> │ <session id>`, Ctrl+C prints "Use /stop to interrupt execution, /quit to detach.", Ctrl+D deletes forward and quits only on an empty line (hermes_cli/gateway_chat_view.py:764-804) <!-- void: D15: one view for every kind of run -->

### 3.AA `hermes tools` / `/tools`

- [x] CLI-1954 `hermes tools --summary` prints "☤ Tool Summary" per platform with "(n/total)" and "✓ <label>" or "(none enabled)" (hermes_cli/tools_config.py:704-717, 809-832) — test `tools list, enable and disable say and save what upstream does`
- [x] CLI-1955 First run shows one checklist per enabled platform with default-off toolsets unchecked, reports Nous-subscription defaults and "✓ Saved <platform> tool configuration" (hermes_cli/tools_config.py:740-762) — `packages/cli/setup_tests`, `tool_services.blood`; no Nous subscription (D11)
- [x] CLI-1956 Returning run is a menu: one row per platform, "Configure all platforms (global)" when more than one, "Reconfigure an existing tool's provider or API key", the shared-metrics row, "Configure MCP server tools" when servers exist, "Done" (hermes_cli/tools_config.py:809-872) — test `CLI-1956 the menu of the tools asks about every MCP server …` (packages/cli/mcp_probe_tests.blood); the row of the shared metrics is void (D11)
- [x] CLI-1957 Each change prints "+ <label>" / "- <label>" lines or "No changes", and ends "Tool configuration saved to ~/.hermes/config.yaml" + "Changes take effect on next 'hermes' or gateway restart." (hermes_cli/tools_config.py:676-683, 767-872) — test `tools list, enable and disable say and save what upstream does`
- [x] CLI-1958 Newly enabled toolsets that need a key or provider run their setup prompt right away (hermes_cli/tools_config.py:684-697) — `packages/cli/tool_services.blood` "a tool that needs a service asks for it and its key, a skipped one stays as it is"
- [x] CLI-1959 `hermes tools enable|disable <names> [--platform p]`: errors "Unknown platform 'X'. Valid: ...", "Unknown toolset 'X'", "Toolset 'X' is not available on platform 'P' (only: ...)", "MCP server 'X' not found in config" (hermes_cli/tools_config_mcp.py:175-208, 268-330) — test `tools list, enable and disable say and save what upstream does`
- [x] CLI-1960 `server:tool` names toggle single MCP tools; MCP include/exclude entries are exact names or fnmatch globs (hermes_cli/tools_config_mcp.py:15-35, 188-208) — tests `tools list, enable and disable say and save what upstream does`, and for the globs those of `hermes.mcp`
- [x] CLI-1961 `hermes tools list` prints enabled/disabled state per toolset and per MCP server for a platform (hermes_cli/tools_config_mcp.py:209-250) — test `tools keep an empty selection and saved servers, and switching on beats agent.disabled_toolsets`
- [x] CLI-1962 `/tools` with no argument lists tools; `/tools disable|enable` saves config and starts a fresh session (hermes_cli/cli_commands_session_tools.py:270) — test `/tools enable writes the setting and begins anew, /platforms and /browser tell how things stand`
- [x] CLI-1963 `hermes tools post-setup <provider>` runs the provider's post-setup hook (hermes_cli/tools_config_post_setup.py:1) — test `post-setup says what a provider has, names the command that is missing and fails only where something must be installed` (app/post_setup_tests.blood)

### 3.L `hermes skills` / `/skills`

- [x] CLI-1964 Disabled skills are the global list plus the per-platform list; a bare scalar counts as a one-item list (hermes_cli/skills_config.py:12-56) — Test `disabled global and platform scalars combine without disabling essential skills`.
- [x] CLI-1965 `hermes skills config` toggles skills individually or by category, per platform (hermes_cli/skills_config.py:71-140) — Test `skills config toggles a whole category and individual skills only for the selected platform`.
- [x] CLI-1966 `search` defaults to limit 25 over all sources, on the command line and in `/skills search`; `browse` pages 20 per page; a source that cannot be searched is refused with a reason (hermes_cli/subcommands/skills.py:53, hermes_cli/skills_hub.py:418-464, 534-555, 1874; the 10 in `do_search` is a function default that no caller uses) — test "loopback search browse inspect install update audit and remove through host commands"; `skills search` and a wrong `--source` were run in both programs, text and exit code agree
- [x] CLI-1967 `inspect` previews metadata and SKILL.md without installing (hermes_cli/skills_hub.py:585-629) — Test `overrides seed bundled skills and inspect official skills without activation`.
- [x] CLI-1968 `install` quarantines and scans first; unverified skills with high-risk findings are refused even with `--force`; other blocks say "Re-run with --force to install anyway." (hermes_cli/skills_hub.py:650-676, 842-879) — Test `quarantine scan install lock and uninstall containment`.
- [x] CLI-1969 Install asks "Confirm [y/N]:" and shows the upstream source; URL skills with no usable name prompt for a name and category (hermes_cli/skills_hub.py:105-112, 382-417, 885-901) — Test `URL install asks for missing name category and confirmation after scan`.
- [x] CLI-1970 Installing over an unmanaged directory fails "Error: Hub does not manage the skill at 'X'. Move it first or use --force"; reinstall needs `--force` (hermes_cli/skills_hub.py:1012-1039) — Test `quarantine scan install lock and uninstall containment`.
- [x] CLI-1971 `list` shows installed skills with source and trust and flags revoked ones; `check` reports available updates (hermes_cli/skills_hub.py:1186-1278) — Test `revoked hub loads show the listing date reason and corrective action`.
- [x] CLI-1972 `update` skips locally edited skills unless `--force` and says how to overwrite (hermes_cli/skills_hub.py:1279-1355) — Test `overrides seed bundled skills and inspect official skills without activation`.
- [x] CLI-1973 `audit`, `uninstall`, `reset`, `list-modified [--json]`, `diff`, `opt-out`, `opt-in`, `repair-official` behave as separate verbs over hub state (hermes_cli/skills_hub.py:1356-1565) — Test `repair official backfills identical copies and saves edited or relocated skills only on restore`.
- [x] CLI-1974 `tap list|add|remove` manages extra GitHub sources; `publish` opens a GitHub submission; `snapshot export|import` writes and replays the installed set (hermes_cli/skills_hub.py:1566-1800) — Test `published skills are scanned before a GitHub fork branch files and pull request`.
- [x] CLI-1975 In the REPL `/skills install|uninstall|reset` skip the y/N prompt; `--now` invalidates the skill cache immediately; bare usage lines are printed for missing arguments (hermes_cli/skills_hub.py:1899-1999) — Test `overrides seed bundled skills and inspect official skills without activation`.
- [x] CLI-1976 `/skills` and `/memory` share `pending`, `approve`, `reject`, `diff`, `approval` for the write-approval queue (hermes_cli/cli_commands_mixin.py:1100-1150; hermes_cli/write_approval_commands.py:1) — test `the other slash commands answer a typed line with upstream's words`

### 3.AB `/goal`, `/subgoal`, `/loop`, `/heartbeat`

- [x] CLI-1977 `/goal` or `/goal status` shows state; `show` the contract; `pause`; `resume|continue|unpause`; `clear|stop|done|cancel`; `unwait`; a bare control verb followed by extra text is ignored with a note to use `/goal -- <text>` (hermes_cli/goal_command.py:55-106, 200-206, 272-323) — test `goal words steer the goal, and only text or -- replaces it`
- [x] CLI-1978 `/goal <text>` or `/goal -- <text>` sets a goal and prints "⊙ Goal set (N-turn budget): X", noting the replaced goal's text (hermes_cli/goal_command.py:227-264)
- [x] CLI-1979 `/goal draft <objective>` drafts a completion contract with the auxiliary model and falls back to a free-form goal when unavailable (hermes_cli/goal_command.py:227-264; hermes_cli/goals/manager.py:1134-1167)
- [x] CLI-1980 Contract fields `outcome, verification, constraints, boundaries, stop_when` can be written inline (hermes_cli/goals/manager.py:259, 306-330)
- [x] CLI-1981 `/goal continue N` accepts 1-1000 turns (hermes_cli/goal_command.py:76-90)
- [x] CLI-1982 `/goal wait <pid> [reason]` parks the loop until the process exits; `unwait` clears it; max barrier wait 30 min (hermes_cli/goal_command.py:98-120; hermes_cli/goals/manager.py:60, 1600-1693) — test `waiting for a process takes only a running one, and never id 0`
- [x] CLI-1983 `/goal gate [list | add [--freeze <path>] <command> | remove|rm <N> | clear]`: a gate command must pass before the goal can complete; `add` needs authorization (hermes_cli/goal_command.py:121-147, 207-226) — test `a gate needs permission, feeds its output back and gives up after its retries`
- [x] CLI-1984 Gate run: timeout 300 s, 3 retries, output tail 3000 chars; `--freeze` hashes up to 10,000 files and a change to them fails the gate (hermes_cli/goals/manager.py:56-57, 390-630)
- [x] CLI-1985 `/subgoal` (and `/goal add`) `<criterion>` adds, `remove <N>` and `clear` edit the list, with "✓ Added/Removed subgoal N" messages (hermes_cli/goal_command.py:148-199)
- [x] CLI-1986 After each turn a judge decides continue/done/wait: timeout 30 s, 4096 max tokens; judge failure fails open (continue), 3 consecutive parse failures or 5 transport failures pause; the turn budget is the backstop (hermes_cli/goals/manager.py:38-51, 958-1046, 1829-1940) — tests `the judge ends, parks, blocks or continues a goal and splits it only in the goal's own words`, `a goal pauses when its turns are used up or its judge does not work`
- [x] CLI-1987 Goal state persists per session in the session store and migrates when compression or branching changes the session id (hermes_cli/goals/manager.py:631-838) — test `goal and loop survive the store in upstream's fields, follow a compression and never overwrite a newer word`
- [x] CLI-1988 `/loop <interval?> <prompt> [--times N] [--until <condition>]`: interval tokens `30s|5m|2h|1h30m` (a bare number is not an interval) (hermes_cli/loops.py:43, 75-141)
- [x] CLI-1989 Minimum interval 30 s (`loops.min_interval_seconds`, never below 5); default max 100 ticks (`loops.max_ticks`, 0 = unlimited) (hermes_cli/loops.py:28-30, 154-179)
- [x] CLI-1990 Without an interval the loop is self-paced: 60 s floor, doubling to a 15 min ceiling while replies stay unchanged (hermes_cli/loops.py:180-192, 583-647)
- [x] CLI-1991 Wakeups are injected as "[/loop wakeup #N ...]\nRecurring task: ..." (plus "Stop condition: ..." with `--until`); a `LOOP_COMPLETE` line of its own ends the loop (hermes_cli/loops.py:37-72, 345-355)
- [x] CLI-1992 A running goal blocks loop ticks; `/loop` status, pause, resume, stop manage it (hermes_cli/loops.py:648-800)
- [x] CLI-1993 `/heartbeat` minimum interval 60 s, polled every 5 s, with status, pause, resume, clear (hermes_cli/heartbeat.py:30-70, 169-270) — the original retired `/heartbeat` into `/loop … --later --forever`; packages/cli/session_slash_tests.blood "every retired name says what it is now", packages/goals/loops_tests.blood for `--later` and `--forever`

### 3.Y `hermes cloud`

- [ ] CLI-1994 `hermes cloud list` shows the team's Cloud agents (hermes_cli/cloud_agents/cli.py:202-213) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-1995 `transfer` copies this Hermes to a new or existing agent; agents are matched by id, then case-insensitive name: "No cloud agent is named X..." / "Several cloud agents are named X; pass its id instead" (hermes_cli/cloud_agents/cli.py:55-80, 159-181) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-1996 New agent name is at most 64 chars and defaults to the first hostname label (hermes_cli/cloud_agents/cli.py:92-118) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-1997 Price is stated before confirming ("It is included in your plan." / "It costs $X a day while running."); non-TTY needs `--yes` ("Pass --yes to confirm when not running in a terminal.") (hermes_cli/cloud_agents/cli.py:82-104) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-1998 `--replace` moves the whole Hermes with an explicit warning; `--only` picks agents to copy and excludes `--replace`; declining prints "Nothing was changed." and exits 1 (hermes_cli/cloud_agents/cli.py:120-181) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-1999 Blocked states: waitlist message, minimum team credit message, and a sign-in hint naming `hermes auth add nous` with the Cloud-machines permission (hermes_cli/cloud_agents/cli.py:105-158) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-2000 Transfer = back up the whole home, upload in 8 MB chunks with "Copied NN.N%", then restore remotely as `hermes import --keep-host --messaging-off --routines-paused`; it resumes at the server's offset (hermes_cli/cloud_agents/transfer.py:226-369) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-2001 The success report names messaging switched off, routines paused, a down gateway, and "To undo: hermes cloud undo --agent ID --archive A"; `undo` restores that archive (hermes_cli/cloud_agents/cli.py:145-201; hermes_cli/cloud_agents/transfer.py:391) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->
- [ ] CLI-2002 The machine pass uses scope `cloud_agents:manage` and is re-minted once on 401; agent creation sends one Idempotency-Key (hermes_cli/cloud_agents/transfer.py:68-141, 184-201) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: managed cloud needs a Nous account and their own OAuth client (D11, D12); `hermes cloud` says so -->

### 3.X `/billing`, `/subscription`, `/topup`, `hermes portal`

- [ ] CLI-2003 `/billing` and `/billing topup` show balance, org, usage bars, auto-reload line, keep-going line and card line; `/billing upgrade` shows the plan view and deep-links the portal `/manage-subscription`; other args print usage (hermes_cli/cli_billing_mixin.py:673-774) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2004 Charge actions need a billing admin and the org switch; otherwise a portal link is shown (hermes_cli/cli_billing_mixin.py:694-715) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2005 Non-interactive sessions never prompt, and card details are never typed in the terminal (hermes_cli/cli_billing_mixin.py:782-809) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2006 Buy flow: amount, confirm, submit with an Idempotency-Key, then poll; still pending after 5 minutes is reported as a timeout, never as success (hermes_cli/cli_billing_mixin.py:810-935) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2007 Auto-reload set and disable, and "keep going on credits" on/off, each ask explicit agreement (hermes_cli/cli_billing_mixin.py:1014-1150) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2008 `insufficient_scope` starts a `billing:manage` step-up sign-in and tells a non-admin to ask for "Allow Remote Spending" (hermes_cli/cli_billing_mixin.py:199-223, 975-1013) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2009 Subscription changes preview first, then schedule or upgrade; an ambiguous upgrade result tells the user to re-check and never retries blindly (hermes_cli/cli_billing_mixin.py:294-672) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2010 Money is carried as decimal strings; portal base `https://portal.nousresearch.com`, request timeout 15 s (hermes_cli/nous_billing.py:135-145, 277-345) (needs Nous Research's own OAuth client, which a port may not carry; stays closed until a user can bring a client of their own) <!-- void: the balance and plans of a Nous account (D11, D12) -->
- [ ] CLI-2011 `hermes portal` is the human entry point for Nous Portal status and sign-up (hermes_cli/portal_cli.py:1) <!-- void: Nous Portal sign-in needs their own OAuth client (D12); the command says what to use instead -->

### 3.Z Slash command handlers

- [x] CLI-2012 `/help` shows commands by category; `/help skills` lists skill commands; `/help <query>` filters (hermes_cli/cli_info_mixin.py:313) — typed: `/help has its parts, a filter and the skills`
- [x] CLI-2013 `/tools` lists tools by toolset and `/toolsets` lists toolsets; `/platforms` and `/whoami` report platform and identity status (hermes_cli/cli_info_mixin.py:446, 487, 492, 622) — tests `/tools enable writes the setting and begins anew …`, `chat commands about a conversation`, `the finer forms of the chat commands …`
- [x] CLI-2014 `/verbose` cycles the tool progress display mode (hermes_cli/cli_info_mixin.py:649-662)
- [x] CLI-2015 `/usage` shows account and session usage; `/usage reset [--force]` redeems a Codex rate-limit reset credit (hermes_cli/cli_info_mixin.py:699-772) — tests `chat commands about a conversation`, `the reset is asked for once and every answer of the server has a sentence`
- [x] CLI-2016 `/context` draws a 5×20 glyph grid of context use; `all` adds per-skill and per-toolset rows (hermes_cli/cli_info_mixin.py:773) — test `the context table counts each part once and never hides a small one`
- [x] CLI-2017 `/insights` renders usage analytics for a period (hermes_cli/cli_info_mixin.py:948) — tests `the other slash commands answer a typed line with upstream's words`, `dispatch insights filters sources …`
- [x] CLI-2018 `/reload-mcp` asks once/always/cancel before reloading (it breaks the prompt cache) (hermes_cli/cli_info_mixin.py:1085) — typed: `/reload reads the keys, the MCP servers after a question, or the skills`
- [x] CLI-2019 `/reload-skills` rescans and queues a note for the next turn, keeping the prompt cache (hermes_cli/cli_info_mixin.py:1166) — same test for the chat of a terminal; `packages/gateway/commands_tests` "a skills reload says what changed since the last one, to the chat and once to the model"
- [x] CLI-2020 `/exit`, `/quit` leave; `--delete` also deletes the session (hermes_cli/cli_loops_mixin.py:167) — typed: `/quit leaves, and --delete takes the conversation along`
- [x] CLI-2021 `/yolo` toggles approval bypass for this session only and does not change `HERMES_YOLO_MODE` (hermes_cli/cli_session_mixin.py:978) — packages/cli/session_slash_tests.blood "/yolo switches the conversation, waits for the first one, and cannot undo --yolo"
- [x] CLI-2022 `/rollback` lists checkpoints and restores (hermes_cli/cli_commands_mixin.py:404) — test `/rollback lists, compares and restores the checkpoints of the conversation`
- [x] CLI-2023 `/diff` shows working-tree changes; `/snapshot` manages state snapshots (hermes_cli/cli_commands_mixin.py:489, 558) — tests in `app/checkpoint_tests.blood`; `/snapshot` is `/backup snapshot` now, tests `backup and restore …` and `every retired name says what it is now`
- [x] CLI-2024 `/export`, `/import`, `/resume`, `/branch` act on sessions from inside the REPL (hermes_cli/cli_commands_mixin.py:611, 624, 648, 752) — tests `/resume shows the last conversations and takes a number, an id or a title`, `/branch copies the conversation …`, `every retired name says what it is now`
- [x] CLI-2025 `/worktree new` moves the session into a new tree; prune never deletes tracked changes (hermes_cli/cli_commands_mixin.py:818) — typed: `/worktree new moves the conversation into a tree of its own`, `work in a worktree stays, whether it was saved in Git or not`
- [x] CLI-2026 `/personality` switches the persona (hermes_cli/cli_commands_mixin.py:909) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-2027 `/pet` writes `display.pet.*`; `/hatch` generates a new pet (hermes_cli/cli_commands_mixin.py:954, 989) — the same for `/pet`; `app/pet_artist_tests` "a pet hatches from a line in a terminal and is taken on"
- [x] CLI-2028 `/cron` manages scheduled jobs, which run on the gateway (hermes_cli/cli_commands_mixin.py:1039) — hermes.cli cron_chat_tests; `run` in this chat goes through `hermes cron run`, in a chat of the session host the job goes to whoever ticks for the profile (`/cron run in a chat of the session host hands the job to who ticks …`), and without one it says how to start it
- [x] CLI-2029 `/suggestions` lists and accepts suggestions; `/blueprint` with no args lists the catalog, with a name seeds the agent, with `name slot=v` fills it (hermes_cli/cli_commands_mixin.py:1046, 1057) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model`
- [x] CLI-2030 `/curator`, `/kanban`, `/skills`, `/memory`, `/bundles` forward to the same code as their subcommands (hermes_cli/cli_commands_mixin.py:1075-1137, 1408) (`/curator` and `/bundles` typed: see CLI-072, CLI-065; `/kanban` and `/memory` still miss a typed comparison with their subcommands) — `app/slash_texts_tests`, `app/curator_lines_tests`, `app/command_lines_tests`: the commands typed in a chat and on the command line answer from the same functions
- [x] CLI-2031 `/learn` has the live agent author a skill (hermes_cli/cli_commands_mixin.py:1153) (the notice and the prompt that is sent are tested, see CLI-067) — run of the real program with a model that calls `skill_manage`: the prompt arrives, the skill stands in the home word for word
- [x] CLI-2032 `/plan` asks for a plan saved under `.hermes/plans/` without executing it (hermes_cli/cli_commands_mixin.py:1161) — app/features_talk.blood "the chat's own /diff, /plan and /init"
- [x] CLI-2033 `/init` asks the agent to generate or update a project AGENTS.md (hermes_cli/cli_commands_mixin.py:1168; hermes_cli/init_command.py:1) — app/features_talk.blood "the chat's own /diff, /plan and /init"
- [x] CLI-2034 `/bg <prompt>` runs in a separate session in the background and prints the result (hermes_cli/cli_commands_mixin.py:1178) — typed: `work beside the conversation: /bg and /btw start it, and its result comes in while the prompt waits`, in packages/cli/chat_lines_tests.blood
- [ ] CLI-2035 `/login` signs in from the REPL (hermes_cli/cli_commands_mixin.py:1313) <!-- void: D12: signing in with a Nous account; `/login` says what to do instead -->
- [x] CLI-2036 `/btw <question>` is a one-shot auxiliary call that leaves history untouched (hermes_cli/cli_commands_mixin.py:1356) — typed: `work beside the conversation: /bg and /btw start it, and its result comes in while the prompt waits`
- [x] CLI-2037 `/browser` attaches the browser tool to a local Chromium CDP port (IPv4 loopback first, then IPv6) (hermes_cli/cli_commands_mixin.py:1431; hermes_cli/browser_connect.py:1) — `packages/browser/manage.blood` "connect without a running browser starts one and says what to do when none stays", `debug.blood` asks 127.0.0.1 and then [::1]; typed: `packages/cli/chat_lines_tests` "/tools enable writes the setting …, /platforms and /browser tell how things stand"
- [x] CLI-2038 `/refine` forks a memory/skill review; `/review` spawns a reviewer subagent whose report re-enters as a delegation completion (hermes_cli/cli_commands_mixin.py:1459, 1480) — `app/gateway_reviews.blood` and `app/turns_tests` "a background review reads ordinary files and none of the protected ones"; `/review`: `packages/agent/reviewer_tests` "a reviewer works in the background on the last ten messages and reports to the conversation"
- [x] CLI-2039 `/prompt` composes the next message in `$EDITOR` (hermes_cli/cli_commands_mixin.py:1601) — typed: `/prompt writes the next message in the user's editor`
- [x] CLI-2040 `/focus` toggles the focus view (hermes_cli/cli_commands_mixin.py:1616; hermes_cli/focus_view.py:1) — the original retired `/focus` into `/verbose focus`; packages/cli/turn_view_tests.blood "focus view keeps the level of the rows for the time after, and is remembered"
- [x] CLI-2041 `/approvals [manual|smart|off|preapproved]`: usage line, managed installs refuse, `preapproved` is per chat and never written to the profile (hermes_cli/approval_mode.py:22-125) — typed: `/approvals is the profile's before the first message, and the conversation's own after it`
- [x] CLI-2042 `/footer` toggles `display.runtime_footer.enabled`; `/timestamps` toggles `display.timestamps` ([HH:MM]) (hermes_cli/cli_commands_mixin.py:1726, 1737) — typed: `/save, /title, /undo, /retry and the switches answer in the chat`
- [x] CLI-2043 `/reasoning` and `/fast` apply to the session unless `--global` (`agent.service_tier` for fast); reasoning show/hide is always saved (hermes_cli/cli_commands_mixin.py:1750, 1842) — packages/cli/session_slash_tests.blood "the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save", "/fast names the lane of the model and refuses what no request carries yet"
- [x] CLI-2044 `/busy` sets what Enter does while a turn runs; `/indicator kaomoji|emoji|unicode|ascii` writes `display.tui_status_indicator` (hermes_cli/cli_commands_mixin.py:1815, 1828) — typed: `/busy, /statusbar and /skin change the chat and keep the choice`
- [x] CLI-2045 `/update` confirms, exits and relaunches `hermes update`; `/debug` uploads a debug report (hermes_cli/cli_commands_mixin.py:1873, 1878) — tests `/update asks, and the program updates itself when the chat has ended` (packages/cli), `only the full-screen interface asks for an update, which starts without its options` (app/main.blood); `/debug`: the tests of packages/ops/debug_tests.blood
- [x] CLI-2046 `/voice` controls voice mode; `/wake` writes `wake_word.enabled` (hermes_cli/cli_commands_mixin.py:1900, 1910) — test `the other slash commands answer a typed line with upstream's words`
- [x] CLI-2047 `/stop` stops the running turn, then background processes and delegations (hermes_cli/cli_commands_session_tools.py:124) — typed: `/agents counts what runs and /stop ends it, during a turn the turn first`
- [x] CLI-2048 `/pause` writes the emergency-stop sentinel (hermes_cli/cli_commands_session_tools.py:142) — packages/cli/emergency.blood "pause writes the stop file with its reason, resume removes it, and both say when nothing changed"
- [x] CLI-2049 `/agents` shows running agents and tasks; `/journey` the learning timeline (hermes_cli/cli_commands_session_tools.py:148, 173) — tests `/agents counts what runs and /stop ends it, during a turn the turn first`, `journey lists learned skills and notes …`
- [x] CLI-2050 `/paste` attaches a clipboard image, `/copy` copies a reply, `/image <path>` attaches a file (hermes_cli/cli_commands_session_tools.py:196-269) — packages/cli/pictures_tests.blood (`/paste`, `/image`), packages/cli/session_slash_tests.blood "the finer forms of the chat commands: preview, copy, footer, reasoning, queue, save" (`/copy`)
- [x] CLI-2051 `/sessions autoprune` and `/profile` report or change pruning and show the active profile (hermes_cli/cli_commands_session_tools.py:308, 313) — typed: `/save, /title, /undo, /retry and the switches answer in the chat` (the original's command is `/autoprune`; there is no `/sessions autoprune`)
- [x] CLI-2052 `!<command>` runs a shell command in the session cwd with no model turn and nothing added to history; 120 s timeout; dangerous commands still need approval; bare `!` prints the usage hint; CLI only (hermes_cli/bang_shell.py:16-130) — (test: hermes.rpc "a dangerous command typed in a terminal waits for a yes, a longer yes lasts, and nothing lifts the floor", "a command of the user runs in the folder of their session, behind the gate"; hermes.cli "a dangerous typed command asks the one at the keyboard, and what nothing allows does not run")

### 3.U Other subcommands (verbs and flags are in 3.C; storage behaviour of cron and kanban is in state.md)

- [x] CLI-2053 `hermes mcp add` probes the server, offers a tool checklist and saves nothing when cancelled or no tools are picked (hermes_cli/mcp_config.py:980-1013, 1048-1145) — tests in `packages/cli/mcp_add_tests.blood`
- [x] CLI-2054 MCP add and test redact credential headers and configured secrets from probe output and errors (hermes_cli/mcp_config.py:42-229) — tests in `packages/cli/mcp_add_tests.blood` and `mcp_probe_tests.blood`
- [x] CLI-2055 Server entries matching the security blocklist are refused at save time and again at spawn time (hermes_cli/mcp_security.py:1) — tests in `packages/cli/mcp_add_tests.blood`
- [x] CLI-2056 `hermes mcp login|reauth [--all]` runs OAuth, verifying that a token was actually obtained; servers that are not OAuth are refused with a reason (hermes_cli/mcp_config.py:1507-1671) — `packages/mcp/oauth_tests` "mcp login signs in with a code or a pasted redirect, …", "a failed mcp login keeps the earlier sign-in …", "mcp login refuses what is not an OAuth server"
- [x] CLI-2057 `hermes mcp configure` requires an interactive terminal; `/mcp` opens list → server actions → tool checklist with `/` search (hermes_cli/mcp_config.py:1703-1776; hermes_cli/mcp_picker.py:1) — tests in `packages/cli/mcp_picker_tests.blood`
- [ ] CLI-2058 `hermes connectors` lists, connects, renames, removes hosted accounts, toggles apps per profile and runs one read-only call (hermes_cli/connectors_cmd.py:1) <!-- void: D11, D12: hosted accounts belong to a service of Nous Research; `hermes connectors` says so (`packages/cli/chat.blood` "a command that only works with an account of the makers says so") -->
- [x] CLI-2059 `hermes cron list|create|edit` warns when the scheduler is not ready for the profile (hermes_cli/cron.py:86-99) — test `cron list, status and doctor name a job nobody fires, a failed run and a missing script`
- [x] CLI-2060 `hermes cron status` diagnoses unwritable store, missing/stale/stalled ticker, stale gateway code, and overdue runs, with hints (hermes_cli/cron.py:452-714) (everything but "stale gateway code", which this port has no mark for) — test `CLI-2060 …` (packages/cli/cron_tests.blood): a gateway whose program file was replaced is named
- [x] CLI-2061 `hermes cron doctor` reports per-job script, workdir, timezone, delivery and overdue problems or "✓ Cron doctor found no issues" (hermes_cli/cron.py:715-864) — test `cron list, status and doctor name a job nobody fires, a failed run and a missing script`
- [x] CLI-2062 `hermes cron runs|incidents|incidents ack <id>|notepad <job_id>` show attempts, failure incidents and per-job notes (hermes_cli/cron.py:384-451, 1031-1076) — test `cron runs, incidents and notepad show what is recorded`
- [x] CLI-2063 `hermes webhook subscribe|list|remove|test|pending|flush` edits `webhook_subscriptions.json` (mode 0600, under a lock file) and prints a setup hint when the webhook platform is off (hermes_cli/webhook.py:22-180)
- [x] CLI-2064 Subscribe validates name, delivery target, profile and cron job; `--batch-window`/`--batch-max` (1-200) require `--cron-job` (hermes_cli/webhook.py:225-375)
- [x] CLI-2065 `webhook remove` cannot remove static routes from config.yaml; `test` sends a signed sample request (hermes_cli/webhook.py:415-521)
- [x] CLI-2066 `hermes hooks list|test|revoke|doctor` manages shell hooks: unapproved ones do not run, output masks credential-named fields, `doctor` checks existence, exec bit, allowlist and change since approval (hermes_cli/hooks.py:19-420) — test `hooks list and doctor show consent, name what changed and run only approved scripts; revoke takes consent back`, wording compared with the original
- [x] CLI-2067 `hermes pairing list|approve <platform> <code>|revoke|clear-pending` manages DM pairing codes; expired or unknown codes say so (hermes_cli/pairing.py:3-105) — tests `pairing lists, approves by request id, revokes and clears`, `pairing forwards a normalized code and distinguishes expiration from a store failure`
- [x] CLI-2068 `hermes memory setup [provider]|status|off` configures a memory provider from its schema, writes secrets to `.env` and reports installed/turned off/missing states (hermes_cli/memory_setup.py:227-545) — test `memory setup asks what the chosen provider wants to know, keeps keys in .env, and giving up saves nothing`
- [x] CLI-2069 `hermes bundles list|show|create|delete|reload` manages skill bundles (hermes_cli/bundles.py:28-150) — `app/features_tests` "dispatch bundles and chat share the active profile and reload files"
- [x] CLI-2070 `hermes curator status|run|pause|resume|pin|unpin|lock|unlock|list-unmanaged|adopt|restore|archive|prune|backup|ledger|purge|rollback|list-archived|usage` controls the background skill curator (hermes_cli/curator.py:104-665) — tests `curator adopts, prunes, archives, restores and purges the user's skills`, the one of `app/ledger_compact.blood`, `a typed command line answers …` in `app/command_lines_tests.blood`
- [x] CLI-2071 `hermes kanban ...` and `/kanban` cover board and task verbs; `boards` actions work before `kanban init` and ignore `--board` (hermes_cli/kanban.py:1; hermes_cli/kanban_boards.py:1) — tests `every recorded command answers on both streams and ends as the original did`, `named boards use distinct queues …`
- [x] CLI-2072 `hermes project ...` manages per-profile projects in a small additive SQLite store (hermes_cli/projects_cmd.py:1; hermes_cli/projects_db.py:1) — `app/features_projects` "project commands keep one store per host and one active project per profile"
- [x] CLI-2073 `hermes worktree list [--json] [--older-than D] | prune [--dry-run] [--trees-only|--branches-only|--emergency] | restore <name> [--path]`; with `--json` only JSON goes to stdout (hermes_cli/worktree_cmd.py:1) — tests `worktree list shows size, verdict and totals, and keeps JSON alone on the output`, `worktree archive restores staged and untracked work and never touches kanban`, `a clean merged tree is reclaimable at once, work that is on no branch is kept`
- [x] CLI-2074 `-w` creates an isolated worktree; creation is refused below `worktree_min_free_gb` plus twice the checkout size (fails open if unreadable) (hermes_cli/worktree_space.py:1) — test `a worktree needs room: refused without a terminal, else make room, go on anyway or cancel`
- [x] CLI-2075 Exiting an interactive `-w` session with dirty or unpushed work asks keep/archive/discard once, never in `-q`, `-z`, cron or gateway runs (hermes_cli/worktree_exit.py:1) — test `leaving a chat with work in its worktree asks once: keep, archive or throw away`
- [x] CLI-2076 Pruning stale worktrees archives dirty or unpushed trees to `refs/hermes/archive/<tree>` first and keeps the tree if archiving fails; kanban `t_<hex>` trees are never touched (hermes_cli/worktree_sweep.py:1) — tests `worktree archive restores …`, `audit protects an edit below an old root and a live working directory`, `archive excludes ignored files and preserves earlier refs on retry`
- [x] CLI-2077 `hermes proxy` serves an OpenAI-compatible forwarder that attaches credentials without reading bodies, adding only a missing final `[DONE]` (hermes_cli/proxy/server.py:1) — tests in `packages/llm/provider_proxy_tests.blood` and `provider_proxy_stream_tests.blood`, `the proxy says who is logged in, wants a login, a free port and a key only its owner can read`
- [x] CLI-2078 `hermes egress ...` manages the iron-proxy outbound firewall (hermes_cli/proxy_cli.py:1) — test `from set-up to stop: the key reaches the proxy and nothing else`
- [x] CLI-2079 `hermes peer` adds remote bots (`bot_peers`, key env `HERMES_PEER_<NAME>_KEY`, name `^[a-z0-9][a-z0-9_-]{0,63}$`) and messages their "Bot Chat" over `/v1/runs`, timeout 600 s, exit 0/1/2 (hermes_cli/subcommands/peer.py:1) — `packages/cli/peer_tests.blood`
- [x] CLI-2080 `hermes pause [reason]` writes `$HERMES_HOME/ESTOP`; `resume` removes it; both say so when already in that state (hermes_cli/subcommands/pause.py:1) — test `pause writes the stop file with its reason, resume removes it, and both say when nothing changed`
- [x] CLI-2081 `hermes usage [--json]` reports account limits (provider, source, title, plan, fetched_at, windows, details, unavailable_reason); unavailable goes to stderr, exit 1 (hermes_cli/subcommands/usage.py:1) — tests `hermes usage shows the limits of an account, as text and as one stable document`, `an account that cannot be asked ends with one line that says why`
- [x] CLI-2082 `hermes send` delivers a message to a messaging target from a script, exit 0/1/2 (hermes_cli/send_cmd.py:1) (tests `send checks its target and body before anything leaves`, `send reports in words, in JSON or not at all`; `--mention` and IRC are not ported yet) — same tests
- [ ] CLI-2083 `hermes vault add|list|rm|key` manages the encrypted autofill vault; passwords are read hidden, never from argv and never printed; `key migrate --to keychain|file` moves the key (hermes_cli/vault.py:1) — (open: the keychain; add, list, rm, key and the sealed file, which the original reads and writes too, are tested in `packages/vault/vault_tests.blood` and `packages/cli/vault_tests.blood`)
- [x] CLI-2084 `hermes machines` adds and removes saved machines in `<root>/gateway-connections.json`, shared with desktop and webapp (hermes_cli/machines_cmd.py:1) — tests of `packages/ops/machines_tests.blood`
- [x] CLI-2085 `hermes journey` renders what was learned on a timeline; `hermes pets` manages pet art (hermes_cli/journey.py:1; hermes_cli/pets.py:1) (journey: list, delete, edit are tested; the pictures of `pets` in the terminal are not) — journey: tests in packages/cli; pets: test `CLI-2085 a pet in the terminal is drawn over itself …` (app/pet_show.blood)
- [x] CLI-2086 `hermes console` accepts a fixed set of hermes commands without shell syntax ("... is not available in Hermes Console."), asks confirmation for mutating ones and refuses `logs -f` (hermes_cli/console_engine.py:377-890) — hermes.server "hermes console runs its chosen commands", console_tests
- [x] CLI-2087 Clipboard image read uses wl-paste, xclip, osascript/pngpaste or PowerShell and reports which tool is missing (hermes_cli/clipboard.py:25-438) — tests `hermes clipboard image writes the picture or says why not`, `the clipboard's picture comes from the first program that has one`
- [x] CLI-2088 Clipboard text write is remote-shell aware (hermes_cli/clipboard.py:112-156) — test "CLI-2088 over SSH the clipboard is the one of the terminal, not of the machine" in `packages/tui/clipboard_tests.blood`
- [x] CLI-2089 `hermes approvals test -- <cmd>` dry-runs the real verdict without executing or prompting; exit 0 allow, 1 usage, 2 ask, 3 deny (hermes_cli/approvals_test.py:20-23, 62-250) — test `approvals test reads the user's rules, names every form it tried and gives the exit code`
- [x] CLI-2090 `hermes approvals suggest` proposes allowlist entries mined from approved commands in history (hermes_cli/approvals_suggest.py:1) — tests `only a person's own yes counts, once per call and never across conversations`, `nothing but the plain container commands is offered …`

### 3.Q Diagnostics: doctor, status, logs, debug, dump

- [x] CLI-2091 `hermes doctor` runs its checks in this order: security advisories, MCP security, Python environment, certificates, packages, env file, config file, config drift, retired models, session reset, auth, dashboard sign-in, directories, state.db, cron store, checkpoints, gateway supervision, web surface, command installation, external tools, terminal backend, node/browser, npm audit, API connectivity, tool availability, skills hub, memory provider, plugin checks, profiles (hermes_cli/doctor.py:95-117) — test `CLI-2091 …` in `packages/ops/checks.blood`. Left out, because this program has none of it: Python environment, packages and NeMo; npm audit; "Web Surface & Sessions", whose surface is part of the program and cannot be missing
- [x] CLI-2092 `doctor --fix` auto-repairs what it can; the summary counts fixed and remaining issues, or "All checks passed! 🎉"; exit 1 when issues remain (hermes_cli/doctor.py:150-203)
- [x] CLI-2093 `doctor --ack <id>` acknowledges a security advisory without running checks; an unknown id exits 2 (hermes_cli/doctor.py:123-147)
- [x] CLI-2094 `doctor --live` adds bounded read-only real calls to tool backends (hermes_cli/doctor_live.py:197-238) — test `CLI-2094 doctor --live asks MCP servers and the browser …` (packages/ops/doctor_tests.blood)
- [x] CLI-2095 Doctor never refreshes OAuth tokens and never installs anything (hermes_cli/doctor.py:60-70,192-196)
- [x] CLI-2096 Connectivity probes for every configured provider run in parallel and print in submission order (hermes_cli/doctor.py:80-93; hermes_cli/doctor_connectivity.py:494) — `packages/ops/doctor_tests` "doctor runs metadata probes in order and leaves custom endpoints alone"
- [x] CLI-2097 `hermes status` prints sections for environment, API keys (redacted), auth, terminal, platforms, gateway, jobs and sessions; `--all`/`--deep` widen it (hermes_cli/status.py:1; hermes_cli/status_auth.py:1; hermes_cli/subcommands/status.py:1) — `packages/ops/doctor_tests` "status names the model, the providers with a key, the platforms and the jobs" and "status --deep reads from the kernel's table …"
- [x] CLI-2098 `/status` shows one shared field set (session, model, provider, tokens, time) (hermes_cli/status_report.py:1; hermes_cli/cli_session_mixin.py:336) — `packages/cli/session_slash_tests`, the lines for `/status`
- [x] CLI-2099 `hermes logs [name]` reads agent, errors, gateway, gui, desktop, update, handoff, mcp logs under `$HERMES_HOME/logs` (update and handoff in the root home) (hermes_cli/logs.py:36-80) — `packages/config/log_tests` (agent, errors, gateway, gui), `packages/ops/doctor_tests` "profile logs retain continuations …", `app/command_lines_tests` for `logs`; the MCP servers' own output goes to `mcp-stderr.log`
- [x] CLI-2100 Default 50 lines; `-f` follows; `--level`, `--session`, `--component`, `--since 1h|30m|2d` filter; unstamped continuation lines follow their record (hermes_cli/logs.py:84-200) (the default of 50, the filters, `--since` and continuation lines are tested (`profile logs retain continuations and read the update log from the root`); `-f` is not) — test `logs -f prints whole lines as they come, and goes on in the file that replaces the old one`
- [x] CLI-2101 "Unknown log: 'X'. Available: ..." and "Log file not found: <path>" exit 1 (hermes_cli/logs.py:174-190)
- [x] CLI-2102 `hermes logs list` lists log files with sizes (hermes_cli/logs.py:200)
- [x] CLI-2103 `hermes dump` prints a plain-text support summary; API keys show only "set"/"not set" (redacted values with `--show-keys`) and it flags keys present in the shell but not in `.env` (hermes_cli/dump.py:271-325)
- [x] CLI-2104 `hermes debug share` collects a redacted report (512,000 bytes per log), asks for consent, uploads to a public paste (paste.rs, fallback dpaste) and schedules deletion after 6 h; `--no-redact` warns; `--nous` uploads privately; `debug delete` accepts paste.rs URLs only (hermes_cli/debug.py:25-32, 150-240, 552-732) — `packages/ops/debug_tests`: the local report, the yes, the upload, the second service and the six hours; `--nous` is not part of this port and says so (D11)
- [x] CLI-2105 `hermes debug share --local` only prints the report (hermes_cli/debug.py:571-656) — test `the local report shows the logs without keys and sends nothing`
- [x] CLI-2106 `/debug [upload|nous upload|local]` does the same from the REPL (hermes_cli/cli_commands_mixin.py:1873) — test `/debug sends a report only when nothing else was typed, and shows it with local`; `nous upload` says that the Nous storage takes reports of the original only
- [x] CLI-2107 `hermes security audit` checks installed packages and MCP components against OSV.dev (batch 1000, timeout 20 s) (hermes_cli/security_audit.py:22-26, 244-320) — tests `only exact pins of plugins and servers are asked about`, `the audit names holes and its exit code follows the limit`
- [x] CLI-2108 Startup warns (never blocks) about risky security posture and unacknowledged advisories (hermes_cli/security_audit_startup.py:1; hermes_cli/security_advisories.py:1) — `packages/ops/posture.blood` "a start as root, with passwords over ssh, without a volume or with an open API is told …"; advisories are checked by `hermes doctor`, this program holds no Python packages that one could name
- [x] CLI-2109 `hermes prompt-size` computes the system prompt and tool schema size offline with dummy credentials (hermes_cli/prompt_size.py:48-240) — app test `suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model` (run with no provider there); `the prompt size is told as a table, and what costs most stands first`
- [x] CLI-2110 `hermes verify` detects a project's run recipe and smoke-tests it (hermes_cli/verify_cmd.py:1) — tests `hermes verify finds the recipe, runs it, says what happened and leaves the evidence`, `the steps run in order in the project's folder, and the first failure ends them`, `the project is started, asked until it answers, and ended`
- [x] CLI-2111 A full disk releases the emergency reserve file and says so (hermes_cli/disk_full.py:1) — `app/disk_space.blood` "a full disk gives the reserve back and the command says so …"
- [x] CLI-2112 Low disk prompts once about `sessions.auto_prune`; `/autoprune on|off|later|status` records the answer (hermes_cli/prune_advisor.py:1; hermes_cli/cli_commands_session_tools.py:308) — test `who never decided about old conversations is asked while the disk is low, once a week at most`; typed: `/save, /title, /undo, /retry and the switches answer in the chat`

## 4. Wire and file formats

`$HERMES_HOME` is `~/.hermes`, or `~/.hermes/profiles/<name>` for a named profile.

**stream-json** (`chat -q … --format stream-json`, one JSON object per stdout line; hermes_cli/stream_json.py:1-111):
- `{"type":"system","subtype":"init","model","session_id"}` is written before credentials or agent setup, so a failed start still yields init + result (stream_json.py:40-52)
- `{"type":"text","text"}`; whitespace deltas are kept, concatenation reproduces the answer (stream_json.py:59-62)
- `{"type":"tool_use","name","tool_call_id"?,"input"?}`; `{"type":"tool_result","name","tool_call_id"?,"output","duration_ms","is_error"}`, output cut at 5000 chars + `...` (stream_json.py:15, 64-85)
- `{"type":"result","session_id","exit_code","text","tokens":{"input","output","total","cache_read","cache_write"},"duration_ms","error"?,"replay_gap"?…}`, written once (stream_json.py:87-110)
- requires `-q`; refused with `--tui` (exit 2) (stream_json.py:18-30)

**`--usage-file`** (indent 2, written even on failure, write errors swallowed): `estimated_cost_usd, cost_status, cost_source, input_tokens, output_tokens, cache_read_tokens, cache_write_tokens, reasoning_tokens, total_tokens, api_calls, model, provider, session_id, completed, partial, interrupted, turn_exit_reason, failed, service_tier`, plus `auxiliary`/`total_including_auxiliary` and `failure` when present (hermes_cli/oneshot.py:27-31, 125-148)

**config.yaml**: keys and defaults are in 3.K. Only values the user set are written; defaults are not materialised (hermes_cli/config.py:2028-2045). Annotated sample: `cli-config.yaml.example`.

**.env**: `KEY=value`, `export KEY=value` and `KEY = value` are all read and rewritten; values with whitespace, `#` or quotes are double-quoted with `\\` and `\"` escapes, or single-quoted when the literal quotes must survive; file mode 0600 (hermes_cli/config.py:488-500, 2205-2235; hermes_cli/dotenv_parser.py:1)

**Markdown/QMD session export** (hermes_cli/session_export_md.py):
- YAML front matter `session_id, title, source, created_at, updated_at, ended_at, model, provider, cwd, archived, message_count, tool_call_count, lineage_session_ids?, format, exported_at, exporter` where exporter = `hermes sessions export (md/qmd) v1` (:20, 90-106)
- body: `# title`, ``Session ID: `…` ``, messages, verification block ending ``- SHA256 of exported body: `<hex>` ``; the hash is taken with that value replaced by `pending` (:110-165)
- file name `<session file stem>-<slug up to 60>.<fmt>`; `manifest.jsonl` entries `{session_id, lineage_session_ids, path, format, message_count, sha256, exported_at}` (:146, 215-240)
- `/save` writes `hermes_session_<id>.<fmt>` (hermes_cli/session_export.py:376); JSONL export is one session per line (session_export.py:1)

**Backup zip**: `hermes-backup-YYYY-MM-DD-HHMMSS.zip` of the home tree; external memory-provider files under `_external/<home-relative>`, paths outside the user home skipped; unfinished output is `*.incomplete.zip`; quick snapshots under `state-snapshots/` (hermes_cli/backup.py:75, 189, 440-482, 1052). Cloud transfer uploads this same zip and restores it with `import`.

**Profiles**: `active_profile` (one name) in the root home; wrapper script `#!/bin/sh\nexec <hermes> -p <profile> "$@"`; marker `.no-bundled-skills`; export is `.tar.gz` (hermes_cli/profiles.py:107, 304-305, 576, 1913-1930; hermes_cli/profile_transfer.py:1; hermes_cli/profile_distribution.py:1)

**User overlays read by other areas**: `skins/<name>.yaml` (user wins over built-in by name; hermes_cli/skin_engine.py:365-432), `locales/<lang>.yaml` (nested YAML flattened to dotted keys; lookup order plugin pack > user overlay > bundled > English; language = explicit > `HERMES_LANGUAGE` > `display.language`; agent/i18n.py:1-20, 154-190, 228-262), `SOUL.md`, `ESTOP` (presence pauses dispatch; hermes_cli/subcommands/pause.py:1), `.hermes_history`, `gateway-connections.json` (shared with desktop/webapp; hermes_cli/machines_cmd.py:1), `webhook_subscriptions.json` (mode 0600; hermes_cli/webhook.py:22-24)

**Command catalog**: the registry record (name, description, category, aliases, args hint, subcommands, cli_only, gateway_only, config gate, busy policy/handler, executor key, argument mode, desktop surface) is consumed by gateway, TUI, desktop, Telegram and Slack menus (hermes_cli/commands.py:44-90, 369-640)

**Billing HTTP** (client side; portal base `https://portal.nousresearch.com`, bearer token): `GET /api/billing/state`, `PATCH /api/billing/auto-top-up`, `PATCH /api/billing/keep-going-on-credits`, `POST /api/billing/charge` `{amountUsd}` + `Idempotency-Key`, `GET /api/billing/charge/{id}`, `GET /api/billing/subscription`, `POST /api/billing/subscription/preview` `{subscriptionTypeId}`, `PUT|DELETE /api/billing/subscription/pending-change`, `POST /api/billing/subscription/upgrade` (hermes_cli/nous_billing.py:346-440)

**Gateway JSON-RPC methods this area calls**: `runtime.describe, client.capabilities, session.{create,resume,detach,info,interrupt,mutate,save,export,stats,account_usage,context_breakdown,automation}, prompt.{submit,cancel,receipt,replace_queued,resolve_unknown}, approval.respond, clarify.respond, connection.respond, config.set, slash.exec, command.observe, rollback.{list,diff,restore,session_diff}, process.{list,kill,stop}, subagent.{list,tail,steer,interrupt}, reload.{mcp,env}, skills.reload, tools.show, plugins.list, mcp.servers.test, connectors.connect, browser.manage, image.attach_bytes, media.attach_bytes, handoff.{request,state,fail}, provider.auth.status` (collected from hermes_cli/gateway_*.py, cli_*.py, cli.py). Their shapes belong to the gateway area.

## 5. Interfaces

**This area calls**
| area | what | names |
|---|---|---|
| gateway | every chat turn and session mutation | the JSON-RPC list in §4 through `connect_gateway()` / `client.rpc(method, **params)` (hermes_cli/gateway_client.py:413-458; hermes_cli/gateway_chat.py:186-285) |
| state | sessions, export/import, checkpoints, goals/loops state, cron, kanban | session store facade (hermes_cli/gateway_session_store.py:1), `load_goal/save_goal/clear_goal` (hermes_cli/goals/manager.py:752-807), `load_loop/save_loop` (hermes_cli/loops.py:256-280) |
| llm | provider resolution, credentials, model catalog, auxiliary calls | runtime provider and auth modules (see llm.md); goal judge and `/btw` use an auxiliary model |
| agent-core | agent-facing prompts (`/plan /init /learn /refine /review`), `prompt-size`, context breakdown | hermes_cli/cli_commands_mixin.py:1153-1180, 1459-1500; hermes_cli/prompt_size.py:48-200 |
| tools | toolset list, approval classifier, MCP manager, browser, bang-shell runner | hermes_cli/tools_config.py:92-130; hermes_cli/approvals_test.py:62; hermes_cli/cli_info_mixin.py:1085; hermes_cli/bang_shell.py:100 |
| extensions | plugin CLI commands and slash commands, skills hub engine, memory provider setup, skins/locales from packs | hermes_cli/memory_setup.py:134-230; hermes_cli/skills_hub.py:942 |
| server-ops | `update`, `gateway …`, `dashboard`, `webapp`, `doctor` service checks | subcommand parsers only are here |

**Others call here** (port these signatures first; most areas depend on them)
- config: `load_config()`, `load_config_readonly()`, `read_raw_config()`, `require_readable_config_before_write(path?)`, `save_config(config, strip_defaults=True, preserve_keys?, merge_existing=False, edit_base?)`, `set_config_value(key, value, force=False)`, `get_config_value(key, as_json=False, raw=False)`, `is_managed()` (hermes_cli/config.py:232, 1616-1730, 2028, 2855, 2978)
- env: `get_env_value(key)`, `save_env_value(key, value, env_path?)`, `remove_env_value(key, only_if_stored=False)` (hermes_cli/config.py:2307-2440); `load_hermes_dotenv` (hermes_cli/env_loader.py:1)
- commands: `COMMAND_REGISTRY`, `resolve_command(name) -> CommandDef?`, `should_bypass_active_session(name)`, `gateway_help_lines(allowed?)`, platform menu builders (hermes_cli/commands.py:92, 441, 572, 633; hermes_cli/commands_platforms.py:1)
- shared command logic used by gateway and TUI: `dispatch_goal_command` (goal_command.py:279), `dispatch_loop_command` (loops.py:741), `run_approval_mode_command` (approval_mode.py:75), `handle_suggestions_command`, blueprint and write-approval handlers, `kanban.run_slash`
- skins: `load_skin(name)`, `get_active_skin()`, `set_active_skin(name)`, `list_skins()`, prompt symbol/help header/goodbye getters (hermes_cli/skin_engine.py:411-500)
- i18n: `t(key, lang=None, **kwargs)`, `get_language()`, `surface_catalog(lang, surface)` (agent/i18n.py:188, 237, 244)
- profiles: `resolve_profile_env(name)`, `get_profile_dir(name)`, `list_profiles()`, `create_profile(…)`, `delete_profile(name, yes)`, `get/set_active_profile`, `normalize_profile_name`, `validate_profile_name` (hermes_cli/profiles.py:370-450, 996, 1330, 1676, 1913-1930, 2297)
- TUI/desktop: `tui_gateway/slash_worker.py:180` builds a `HermesCLI` to run slash commands, so CLI command output is also their output

## 6. Outside dependencies

| dependency | used for | replacement |
|---|---|---|
| argparse (stdlib) | command tree, help, errors | `cli` in std (`cli.Command`); it has typo suggestions and bash/zsh/fish completion scripts (blood `std/cli/parse.blood:155`, `std/cli/error.blood:2`). Check that hermes's completion output and error texts can be matched |
| difflib | "did you mean" for commands and config keys | `fuzzy` |
| prompt_toolkit (92 imports, hermes_cli/banner.py:50) | REPL input, layout, key bindings, patch_stdout | `tui` + `terminal` (inline mode, split scrollback, multiline `TextInputState`). GAP: command history with file persistence, completion menu and ghost suggestions; write them as a small line-editor package on `TextInputState` |
| rich (53, hermes_cli/_secrets_common.py:18) | panels, tables, markup, spinners | `tui` kit, `md`, `syntax`, `ansi`. GAP: a print-to-scrollback table/panel helper for non-full-screen output |
| curses (12, hermes_cli/curses_ui.py:144) | radio lists and checklists | `tui` widgets; one picker module |
| wcwidth | display width | `tui`/`terminal` width handling |
| httpx, requests, urllib | portal, auth, debug paste, OSV, hub | `http` + `http.tls` (unaudited TLS: a risk for billing and auth) |
| websockets | gateway client | `http` WebSockets, `jsonrpc` |
| aiohttp, fastapi, uvicorn | `hermes proxy` server | `http` server |
| dotenv | .env parsing | `config`, or port `dotenv_parser.py` exactly if quoting differs |
| hermes_yaml | config, skins, locales, front matter | `yaml` (early, 1.2.2). GAP: upstream reads YAML 1.1 booleans and round-trips comments (state.md owns this) |
| sqlite3 | session/project/kanban reads, backup snapshot | `bsqlite` / `sql.sqlite` (state.md owns gaps) |
| zipfile, tarfile, zlib, lzma | backup, import, profile export | `zip`, `tar`, `std.compress`, `xz` |
| hashlib, hmac, secrets | export hashes, webhook signatures, PKCE | `std` hashing and `crypto`/`crypto.awslc` (unaudited). UNKNOWN: whether scrypt is available for any at-rest format here |
| cryptography | self-signed certificate for the OAuth loopback listener (hermes_cli/auth_loopback_tls.py:15-18) | GAP: certificate generation on top of `crypto.awslc`. UNKNOWN: what encrypts the autofill vault (not read; `vault.py` imports no crypto library itself) |
| jwt | cloud pass decoding | `jwt` |
| mcp (SDK) | `hermes mcp test/login` | `mcp.client`, `mcp.oauth` (tools area owns the client) |
| psutil | process checks, gateway liveness | `std` process facilities. GAP: enumerate processes and read start time; a small FFI-free `/proc` reader on Linux, macOS UNKNOWN |
| fcntl, msvcrt | file locks | state.md / base layer lock primitive |
| termios, tty, ctypes, winreg | raw terminal, Windows registry, browser discovery | `terminal`; Windows registry lookup is a GAP (needed for browser discovery and env persistence) |
| webbrowser | open sign-in and billing pages | spawn `xdg-open`/`open`/`start` through `std` process |
| PIL | clipboard BMP to PNG | `image` |
| clipboard tools (wl-paste, xclip, osascript, PowerShell) | paste image, copy text | same external programs via `std` process |
| qrcode | Telegram/WhatsApp onboarding | GAP: QR encoder (small, pure) |
| tiktoken | tool token estimate in `hermes tools` | GAP: use the agent-core estimator |
| boto3, botocore, daytona | Bedrock checks, Daytona doctor | llm/tools owners; `http` + SigV4 |
| openai, pydantic | error types, validation | plain Blood types |
| defusedxml | parse a Windows scheduled-task XML in computer-use setup (hermes_cli/tools_config_cua.py:175) | `xml` |
| setproctitle, fire | process title, legacy `python cli.py` | drop |
| git (subprocess) | worktrees, banner status | external `git`; `git` package is read-only and early |

## 7. Oracles

Paths are under `tests/`. Best first. These were located by name, not read or run.

1. `hermes_cli/test_commands.py`, `test_commands_execute.py`: registry, aliases, busy policy, platform menus
2. `agent/test_i18n.py`, `test_i18n_layers.py`, `test_i18n_languages.py`: lookup order, fallbacks
3. `hermes_cli/test_set_config_value.py` and the 67 `test_config*.py` files; `test_dotenv_parser.py`, 7 `test_env_loader*.py`
4. `hermes_cli/test_stream_json.py`; `agent/test_oneshot*.py`: output protocol and exit codes
5. `hermes_cli/test_gateway_chat*.py` (18 files): attach, resume refusals, replay gap, blocking controls
6. `hermes_cli/test_session_export*.py` (5 files): export formats and hash
7. `hermes_cli/backup/`, `backup_keep_host/` (13 files), `test_backup*.py`: import safety and restore rules
8. `hermes_cli/test_profile*.py` (64 files): clone, export, delete, alias behaviour
9. `hermes_cli/test_goal*.py` (9), `test_loops*.py`: judge, gates, ticks
10. `hermes_cli/test_skin*.py`, `test_completion*.py`, `test_banner*.py`, `test_tips_catalog.py`, `test_bang_shell_mode.py`
11. `hermes_cli/test_cli_*.py` (114), `test_curses*.py`, `test_setup*.py` (20), `test_doctor*.py` (28), `test_webhook*.py`, `test_cloud*.py`
12. `_fixtures/fake_llm.py`, `_fixtures/model_peer.py`, `fixtures/gateway_client_openapi.json`: fake servers and the gateway client contract

`compat/` covers the updater from old releases and is not an oracle for this area. `tests/AGENTS.md` describes the fixtures.

## 8. Slices

Estimates are Blood product lines without tests, at roughly 0.5–0.65 of the upstream lines in area. They are judgement, not measurement. Paths are proposals: only `packages/{core,llm,agent}` exist today. Config, `.env` and profiles overlap `state.md` S1 (home, profiles) and S2 (YAML, logging): agree the owner before C1.

| # | slice | owned Blood paths | checklist | needs | est. lines |
|---|---|---|---|---|---:|
| C1 | config and .env: defaults, layering, validation, `config` verbs, secret-source commands | `packages/config/` | CLI-569..CLI-1498, CLI-1499..CLI-1637, CLI-1816..CLI-1867 | state S1-S2 (home, YAML) | 8000 |
| C2 | command tree (all subcommand parsing and help), slash registry and dispatch, startup, `-p`, quick commands, shell completion | `packages/cli/command/` | CLI-001..CLI-118, CLI-119..CLI-568 (parsing only), CLI-1638..CLI-1663, CLI-1675..CLI-1683, CLI-1810..CLI-1815 | C1 | 7000 |
| C3 | i18n, skins, banner, tips, SOUL, personalities, locale data files | `packages/cli/{i18n,skin}/`, `data/locales/` | CLI-1789..CLI-1809 | C1 | 2500 |
| C4 | line editor: history, completion menu, ghost text, key bindings, clipboard, pickers | `packages/cli/{editor,pick}/` | CLI-1684..CLI-1719, CLI-2087..CLI-2088 | C2, C3 | 6000 |
| C5 | transcript rendering, streaming, status bar, docks, notifications, approval/clarify/secret modals, `approvals` verbs | `packages/cli/view/` | CLI-1720..CLI-1736, CLI-2089..CLI-2090 | C3, C4 | 5500 |
| C6 | gateway client, interactive chat, finite runs, stream-json, usage file, `!` shell, voice hooks | `packages/cli/chat/` | CLI-1934..CLI-1953, CLI-1664..CLI-1674 | gateway RPC, C2, C5 | 8000 |
| C7 | in-REPL slash handlers | `packages/cli/slash/` | CLI-2012..CLI-2052 | C6 and the feature slice each handler calls | 5500 |
| C8 | profiles | `packages/cli/profile/` | CLI-1903..CLI-1920 | C1 | 4500 |
| C9 | backup, import, snapshots, uninstall | `packages/cli/backup/` | CLI-1921..CLI-1933 | C1, state store | 5000 |
| C10 | `sessions` verbs, export formats, foreign imports, checkpoints | `packages/cli/sessions/` | CLI-1868..CLI-1902 | state store, C2 | 4000 |
| C11 | setup wizard, `tools` configuration, `skills` commands | `packages/cli/{setup,tools,skills}/` | CLI-1737..CLI-1756, CLI-1954..CLI-1976 | C1, C4 pickers, extensions hub | 5500 |
| C12 | model picker and auth commands, terminal side only | `packages/cli/model/` | CLI-1757..CLI-1788 | llm provider layer, C4 | 4500 |
| C13 | doctor, status, logs, dump, debug share, security audit, prompt-size | `packages/cli/diag/` | CLI-2091..CLI-2112 | C1, C2 | 5000 |
| C14 | worktrees | `packages/cli/worktree/` | CLI-2073..CLI-2076 | C2 | 2800 |
| C15 | `mcp` and `connectors` commands | `packages/cli/mcp/` | CLI-2053..CLI-2058 | tools MCP client, C4 | 2200 |
| C16 | cron, webhook, hooks, pairing, memory, bundles, curator, send, pause, usage, peer, project, vault, machines, console | `packages/cli/admin/` | CLI-2059..CLI-2072, CLI-2079..CLI-2086 | state cron, C2 | 4500 |
| C17 | `/goal`, `/loop`, `/heartbeat` managers | `packages/cli/goals/` | CLI-1977..CLI-1993 | state store, llm aux call, gateway | 2500 |
| C18 | cloud transfer, billing, portal, `proxy`, `egress`, browser attach | `packages/cli/cloud/` | CLI-1994..CLI-2011, CLI-2077..CLI-2078 | C9 (backup), llm auth, `http.tls` | 4000 |

Total about 87,000 lines. Start order: C1 → C2 → C3 → C4/C5 → C6; C8-C18 can run in parallel once C2 lands.

## 9. Traps

- `hermes chat` has two front ends: `HermesCLI` with a gateway-backed agent (interactive, `-q`, `-Q`) and the thin transport view (stream-json, safe mode, ignore-user-config, `-z`). Neither runs an agent in-process and neither falls back to one (hermes_cli/main.py:1398-1401). Port one view over the gateway, but keep both sets of exit and output contracts.
- `-p/--profile` is applied at import time, before any other module reads `HERMES_HOME` (hermes_cli/main.py:369-447). A configured `HERMES_HOME` spelling is kept even when it is a symlink (hermes_cli/profiles.py:2297-2306).
- `--yolo` must be set before the approval module loads because the mode is frozen there; setting it later does nothing (hermes_cli/main.py:2519, 3110). `/yolo` is a separate per-session switch.
- `save_config` deliberately does not write schema defaults; writing them would freeze old defaults into user files (hermes_cli/config.py:2028-2045).
- Never rewrite a config.yaml that does not parse (`require_readable_config_before_write`, hermes_cli/config.py:1647).
- Commands that would change the system prompt or tool schema avoid doing it mid-session: `/reload-skills` queues a note, approval mode does not rebuild the agent, `/tools disable` starts a new session. This protects the provider prompt cache (hermes_cli/approval_mode.py:1; hermes_cli/cli_info_mixin.py:1166).
- Busy policy is per command: most run while a turn is active (`dispatch`), `/new` and `/stop` interrupt first, the default is `reject` (hermes_cli/commands.py:58-64, 96-135).
- Resume refuses a changed creation flag instead of applying it; the identical flag again is accepted, so scripts can rerun one command line. `--max-turns 0` is a real value, not "unset" (hermes_cli/gateway_chat.py:304-352).
- `-c NAME` is ignored when `--resume` is given; `latest` is a keyword even if a session has that title (hermes_cli/gateway_chat.py:100-112).
- A finite run on a session with an unknown turn refuses before submitting, so nothing is left queued for a later resume (hermes_cli/gateway_chat_view.py:688-695). A lost turn is never replayed.
- `-z` prints only the reply: no session line on stderr (hermes_cli/gateway_chat.py:264; hermes_cli/gateway_chat_view.py:647-653).
- After a replay gap the reply is never spliced across the hole (hermes_cli/gateway_chat_view.py:254-283, 385-400).
- Ctrl+D is bound on purpose so that a user quit differs from lost input, which keeps the resume record (hermes_cli/gateway_chat_view.py:779-804).
- Upstream prompts are fail-closed or fail-open on purpose: the goal judge fails open (the turn budget is the backstop), MCP security and the skills scan fail closed, the worktree space gate fails open, worktree pruning fails toward keeping (hermes_cli/goals/manager.py:958-1046; hermes_cli/mcp_security.py:1; hermes_cli/worktree_space.py:1; hermes_cli/worktree_ops.py:1).
- Unverified skills with high-risk findings are refused even with `--force` (hermes_cli/skills_hub.py:661-676).
- Billing never retries an ambiguous upgrade or reports a pending charge as success (hermes_cli/cli_billing_mixin.py:664-672, 889-935).
- `kanban boards` verbs ignore `--board` and work before `kanban init` (hermes_cli/kanban_boards.py:1).
- Upstream ships a `.env` writer that must recognise exactly the shapes its reader parses; otherwise saves duplicate keys and removals resurrect (hermes_cli/config.py:2218-2235).
