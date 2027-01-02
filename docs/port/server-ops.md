# server-ops (OPS)

> Status: complete (sections 1-9). Upstream paths are relative to the pinned checkout (commit 932ca7f).

## 1. Purpose

The long-running and operational side of Hermes: the dashboard/Webapp HTTP and WebSocket server with its sign-in gate,
gateway service install and lifecycle (systemd, launchd, Windows, s6), self-update, migrations, the managed llama.cpp
runtime, shared metrics, the plugin SDK host, containers, and the batch/trajectory tools.

## 2. Files

"lines" is the physical line count. "port" = behaviour is re-implemented in Blood (modules may be merged freely).
`hermes_cli/subcommands/*` parsers other than the six listed belong to the CLI area.

### 2.1 Web server core (`hermes_cli/web_server*`, `web_models.py`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/web_server.py` | 1750 | Hermes Agent — Web UI server: FastAPI app assembly, auth/host middleware, `start_server` | port |
| `hermes_cli/web_server_app.py` | 276 | HTTP lifespan composition; standalone backend services remain opt-in owners | port |
| `hermes_cli/web_server_boundary.py` | 409 | Listener boundary primitives shared by the dashboard app and the gateway's session listener: Host validation, the auth-gate decisi | port |
| `hermes_cli/web_server_chat.py` | 708 | Chat/terminal WebSocket plumbing: PTY bridge selection and registry, WS client/origin/auth gates, chat argv resolution, gateway/si | port |
| `hermes_cli/web_server_config.py` | 1086 | Dashboard config schema and model-assignment logic: CONFIG_SCHEMA construction, dynamic provider options, web<->config normalisati | port |
| `hermes_cli/web_server_cron.py` | 683 | Dashboard cron helpers: per-profile scheduler I/O, job validation/normalisation, cron fire and gateway forwarding | port |
| `hermes_cli/web_server_dashboard.py` | 1544 | Dashboard UI assets: SPA mount, theme normalisation/bootstrap CSS, dashboard-plugin discovery and the plugins-hub merge | port: static mount, themes, plugin discovery/asset routes; SPA index injection |
| `hermes_cli/web_server_display_relay.py` | 332 | Standalone `hermes serve` / `hermes dashboard`: the Bot Desktop viewer socket piped to the gateway | port |
| `hermes_cli/web_server_file_response.py` | 75 | Range responses over a descriptor opened under the file ticket's profile lease | port |
| `hermes_cli/web_server_file_tickets.py` | 178 | Path-bound tickets for browser file URLs (`/api/fs/download`, `/api/files/stream`) | port |
| `hermes_cli/web_server_files.py` | 684 | Managed-files policy for the dashboard file browser: root resolution, path containment, entry metadata | port |
| `hermes_cli/web_server_gateway.py` | 838 | Gateway/process helpers for the dashboard: per-profile gateway topology (+cache), action subprocess spawning, gateway restart plum | port |
| `hermes_cli/web_server_generation_exit.py` | 116 | Supervised dashboard retirement once it pins a superseded dependency generation | drop: retires a process pinning a superseded Python venv generation (packaging glue) |
| `hermes_cli/web_server_idle_exit.py` | 170 | Idle-exit for Desktop-owned `hermes serve --isolated` backends reached over SSH (#101626) | port |
| `hermes_cli/web_server_idle_loop.py` | 64 | A uvicorn `Server` whose idle loop wakes once a second instead of ten times (#174046) | drop: uvicorn idle-loop tuning |
| `hermes_cli/web_server_idle_proof.py` | 58 | Diagnostic work snapshot for a Desktop-pooled `hermes serve` child | port |
| `hermes_cli/web_server_keepalive.py` | 385 | WebSocket keepalive for the serve/dashboard and gateway listeners (#165247, #88617) | port |
| `hermes_cli/web_server_lifecycle.py` | 728 | Serve-process lifecycle: parent death watchdog, port-conflict preflight, READY announcement, browser open, trusted proxies | port |
| `hermes_cli/web_server_mcp.py` | 132 | MCP dashboard helpers: create-payload normalisation, env redaction/summary, dashboard-driven MCP OAuth worker | port |
| `hermes_cli/web_server_memory.py` | 441 | Memory-provider dashboard helpers: manifest/schema loading, setup-env and dependency probes, configured-status discovery | port |
| `hermes_cli/web_server_messaging.py` | 331 | Messaging-platform catalog and onboarding helpers: platform overrides/env discovery, WhatsApp and Telegram onboarding state | port |
| `hermes_cli/web_server_oauth.py` | 578 | Dashboard OAuth/login-status helpers: provider catalog, per-provider device pollers, Anthropic/Claude-Code status probes, and the | port |
| `hermes_cli/web_server_owner_exit.py` | 57 | Supersession retirement for Desktop-owned `hermes serve --isolated` backends reached over SSH | port |
| `hermes_cli/web_server_plugin_profiles.py` | 320 | Dashboard plugins of a secondary served profile (PLG-3, #134889) | merge into plugin host (per-profile plugin routes) |
| `hermes_cli/web_server_plugin_remount.py` | 181 | Remount a dashboard plugin's backend API after the plugin was updated, without a restart | drop: re-imports Python plugin modules; merge the observable "new routes after update" behaviour into plugin host |
| `hermes_cli/web_server_port_holder.py` | 231 | Who holds the address a `hermes dashboard` / `hermes serve` was asked to bind, when it is this home's own gateway | port |
| `hermes_cli/web_server_profiles.py` | 445 | Profile-scoped helpers: profile discovery fallback, profile dir/MCP-server writes, the profile/config scope context managers, skil | port |
| `hermes_cli/web_server_remote_media.py` | 82 | Inline audio/video from a profile's SSH workspace for `/api/files/stream` | port |
| `hermes_cli/web_server_session_relay.py` | 712 | Standalone `hermes serve` / `hermes dashboard`: each client `/api/ws` socket piped to the gateway | port |
| `hermes_cli/web_server_session_relay_prompts.py` | 179 | Approval and clarify prompts for an older client on a relayed `/api/ws` socket | port |
| `hermes_cli/web_server_session_token.py` | 38 | The dashboard session token: where its value comes from | port |
| `hermes_cli/web_server_sessions.py` | 650 | Read-only session browsing, latest-descendant lookup and owner maintenance | port |
| `hermes_cli/web_server_skew_exit.py` | 108 | Code-skew retirement for Desktop-owned `hermes serve --isolated` backends reached over SSH | drop: Python code-skew retirement; a compiled Blood binary cannot hot-skew. Keep only if `binary replaced on disk` detection is wanted (UNKNOWN) |
| `hermes_cli/web_server_static_assets.py` | 116 | Static asset lookups the SPA catch-all must not answer with `index.html` | port |
| `hermes_cli/web_server_surface.py` | 104 | What each launch surface of the one web-server stack may do | port |
| `hermes_cli/web_models.py` | 703 | Pydantic request/response models for the Hermes dashboard web server | merge into the route modules as typed request records |

### 2.2 HTTP/WebSocket routers (`hermes_cli/web_routers/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/web_routers/__init__.py` | 6 | Extracted APIRouter modules for the dashboard web server | drop: package glue |
| `hermes_cli/web_routers/_common.py` | 310 | Shared plumbing for the extracted dashboard routers — thin wrappers over the late-binding seam in :mod:`hermes_cli.web_deps` (web_ | merge into server core (Python late-binding seam) |
| `hermes_cli/web_routers/actions.py` | 959 | Gateway restart/drain, Hermes update and background-action status dashboard routes | port |
| `hermes_cli/web_routers/analytics.py` | 346 | Raw-YAML config and token/cost analytics dashboard routes | port |
| `hermes_cli/web_routers/audio.py` | 863 | Audio dashboard routes: transcription upload + live transcribe-stream, voice config, ElevenLabs voices, TTS speak/lease and the sp | port |
| `hermes_cli/web_routers/backend_migration.py` | 695 | Dashboard routes for `hermes gateway migrate --backends`: move this home from the old backend (`hermes dashboard` / `hermes serve` | port |
| `hermes_cli/web_routers/chat_image_decode.py` | 140 | Validate chat uploads (data URL or streamed file); images come out as a type `prompt.submit` admits | merge into files router |
| `hermes_cli/web_routers/chat_workspaces.py` | 81 | Chat workspace picker: which host directories a NEW dashboard chat can start in | port |
| `hermes_cli/web_routers/chat_ws.py` | 804 | Chat-tab WebSocket routes: /api/console, /api/pty, the /api/ws gateway sidecar and /api/pub + /api/events broadcast | port |
| `hermes_cli/web_routers/chat_ws_errors.py` | 48 | User-facing copy for dashboard chat (`/api/pty`) start failures | merge into chat_ws |
| `hermes_cli/web_routers/cloud.py` | 81 | Hermes Cloud machines: `/api/cloud/machines` and `/api/cloud/agents*` | port |
| `hermes_cli/web_routers/config_env.py` | 1500 | Config, env var and provider custom-endpoint dashboard routes | port |
| `hermes_cli/web_routers/cron.py` | 1107 | Cron dashboard routes | port |
| `hermes_cli/web_routers/dashboard_ui.py` | 456 | Dashboard theme/font and dashboard-plugin (discovery, hub, install/enable, asset serving) routes | port |
| `hermes_cli/web_routers/delegation.py` | 268 | Delegation routing routes: which `delegation.backend` runs subagents, and each plugin backend's routes under `delegation.backends | port |
| `hermes_cli/web_routers/desktop_plugins.py` | 160 | The Webapp's door to this host's desktop plugins (`<root>/desktop-plugins/<name>/plugin.js`) | port |
| `hermes_cli/web_routers/display.py` | 276 | `/api/display/ws` — raw RFB over WebSocket for the Bot Desktop viewer | port |
| `hermes_cli/web_routers/files.py` | 1997 | Managed-files, chat image upload, /api/media and /api/fs dashboard routes | port |
| `hermes_cli/web_routers/gateway_connections.py` | 117 | `/api/gateway-connections`: the Webapp's door to this machine's saved gateways list | port |
| `hermes_cli/web_routers/gateway_connections_reach.py` | 149 | OAuth sign-in and SSH reach for the Webapp's saved gateway connections | port |
| `hermes_cli/web_routers/git.py` | 299 | Git dashboard routes — the remote half of the desktop coding rail + review pane | port |
| `hermes_cli/web_routers/import_ops.py` | 125 | The cloud agent's authority over its imports, for the routes that start one or ask about one | merge into ops router |
| `hermes_cli/web_routers/library_items.py` | 91 | The Library's per-chat item cache over HTTP (`hermes_cli.library_items_cache`) | port |
| `hermes_cli/web_routers/linear.py` | 50 | Linear routes — live issue previews for Linear links in chat | port |
| `hermes_cli/web_routers/local_models.py` | 1265 | Local-models dashboard routes — the desktop's window into the managed llama.cpp runtime | port |
| `hermes_cli/web_routers/mcp.py` | 478 | MCP dashboard routes | port |
| `hermes_cli/web_routers/memory_pending.py` | 208 | Pending memory writes: the desktop review list and its approve/discard actions | port |
| `hermes_cli/web_routers/memory_providers.py` | 605 | Memory-provider setup dashboard routes (schema, existing values, external dependency install) | port |
| `hermes_cli/web_routers/messaging.py` | 1409 | Messaging dashboard routes: WhatsApp/Telegram onboarding and per-platform enable/config/test | port |
| `hermes_cli/web_routers/messaging_relay.py` | 63 | Team Gateway account linking for the Channels surfaces (dashboard and Desktop) | port |
| `hermes_cli/web_routers/models.py` | 487 | Model assignment dashboard routes: model info/options/recommended default, auxiliary + MoA slots, /api/model/set | port |
| `hermes_cli/web_routers/oauth.py` | 1086 | OAuth provider dashboard routes: catalog/status, disconnect, and in-browser device-code login flows | port |
| `hermes_cli/web_routers/oauth_cli_login.py` | 394 | In-app sign-in for external-process (agent CLI) providers: Hermes runs the CLI's own login for the user | port |
| `hermes_cli/web_routers/oauth_pkce.py` | 328 | PKCE browser sign-in coordination for the dashboard OAuth router | port |
| `hermes_cli/web_routers/ops.py` | 941 | Pairing, webhooks, gateway lifecycle, credential pool, memory provider and operations (doctor/backup/import/hooks/checkpoints) das | port |
| `hermes_cli/web_routers/peer.py` | 371 | Cloud peer access: `/api/peer/...` carries another Hermes agent's API calls to this agent's gateway api_server on loopback, so `he | port |
| `hermes_cli/web_routers/peer_files.py` | 68 | `/api/peer/files/<path>`: files in the profile's workspace, served by this process, not forwarded | port |
| `hermes_cli/web_routers/profiles.py` | 1617 | Profiles dashboard routes | port |
| `hermes_cli/web_routers/report_export.py` | 177 | Export a previewed Markdown report to Markdown, Word and PDF | port |
| `hermes_cli/web_routers/room_link.py` | 114 | RoomLink over a saved machine: `/api/room-link/...` carries another machine's group-chat calls to this machine's gateway | port |
| `hermes_cli/web_routers/save_gate.py` | 54 | Keeps a dashboard read from returning a save that is only partly written | merge into config router |
| `hermes_cli/web_routers/sessions.py` | 1479 | Session dashboard routes | port |
| `hermes_cli/web_routers/shared_metrics.py` | 48 | `/api/shared-metrics/consent`: the dashboard's first-run shared-metrics offer | port |
| `hermes_cli/web_routers/skills.py` | 672 | Skills dashboard routes | port |
| `hermes_cli/web_routers/status.py` | 1059 | Status dashboard routes: health, /api/status, system stats, curator, learning graph, portal and diagnostics actions | port |
| `hermes_cli/web_routers/status_public.py` | 23 | What an unverified `/api/status` caller may see of gateway diagnostics (#90700) | merge into status router |
| `hermes_cli/web_routers/tools.py` | 832 | Toolset / terminal-backend dashboard routes | port |
| `hermes_cli/web_routers/transfer.py` | 376 | Hermes Cloud transfer: carry a backup from one dashboard to another over JSON, then restore it, or add a computer's agents (profil | port |
| `hermes_cli/web_routers/ui_preferences.py` | 47 | `/api/ui-preferences`: the Webapp's door to this machine's UI preferences store (#145213) | port |
| `hermes_cli/web_routers/update_wait.py` | 622 | Structured drain/wait helpers for dashboard-initiated `hermes update` runs | port |
| `hermes_cli/web_routers/uploads.py` | 55 | Authenticated browser-to-host attachment staging for Hermes Webapp | port |
| `hermes_cli/web_routers/webapp.py` | 590 | Webapp-only routes: the host terminal (loopback or authenticated binds), the one-use ticket each browser socket dial mints (`/api/ | port |
| `hermes_cli/web_routers/webapp_access.py` | 260 | Web Access routes: Desktop's Web Access pane turns the gateway-served Webapp on and off here | port |
| `hermes_cli/web_routers/webapp_relay_proxy.py` | 584 | The Webapp's forwarding proxy: `/api/relay/<connection id>/<path>` carries a signed-in browser's REST calls and sockets to a gatew | port |

### 2.3 Adjacent web modules the routes depend on (not named in the brief; listed so none is orphaned)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/web_asset_mime_types.py` | 45 | MIME types for served web assets, normalised in the serving layer | port |
| `hermes_cli/web_build_limits.py` | 140 | Web UI build resource caps (issue #63338) | drop: caps pnpm/vite build memory; the port ships no JS build |
| `hermes_cli/web_deps.py` | 111 | Late-binding dependency seam for extracted dashboard routers | drop: Python import seam |
| `hermes_cli/web_fs_rename.py` | 329 | Server-backed local filesystem rename for POST /api/fs/rename | port |
| `hermes_cli/web_git.py` | 1046 | Backend git operations for the desktop coding rail + review pane | port |
| `hermes_cli/web_host_terminal.py` | 178 | Host-terminal policy and process setup for the browser-hosted Desktop UI | port |
| `hermes_cli/web_host_terminal_sessions.py` | 590 | Process-lifetime host shells, owned by Webapp identity and profile home | port |
| `hermes_cli/web_host_terminal_ssh.py` | 101 | Webapp SSH terminals use the saved connection's SSH shell, not remote `serve` HTTP | port |
| `hermes_cli/web_read_coalescing.py` | 65 | Coalesce concurrent synchronous HTTP reads before threadpool admission | port |
| `hermes_cli/web_upload_limit.py` | 164 | Bound chat upload request bodies before FastAPI parses, spools or buffers them | port |
| `hermes_cli/web_whatsapp_session.py` | 57 | Preserve WhatsApp authentication state before dashboard re-pairing | port |
| `hermes_cli/webapp.py` | 150 | Build and launch plumbing for the browser-hosted Desktop workspace | port |
| `hermes_cli/webapp_access.py` | 938 | Remote access to the gateway-served Webapp, for Desktop's Web Access pane | port |
| `hermes_cli/webapp_launcher.py` | 695 | `hermes webapp`: open the browser-hosted Desktop that the gateway serves | port, minus the pnpm bundle build (see §3.4) |
| `hermes_cli/webapp_page_policy.py` | 66 | CSP for the browser-hosted Desktop, independently of its preview documents, and the framing rule of every other page this server r | port |
| `hermes_cli/webapp_previews.py` | 138 | Credential-free preview assets: private HTML crosses only a parent/frame message | port |
| `hermes_cli/webapp_relay_target.py` | 180 | The Webapp proxy's async view of :mod:`hermes_cli.gateway_connections_reach` | port |
| `hermes_cli/webapp_sign_in.py` | 291 | Behind the sign-in gate, a Webapp login lasts only while the browser credential it is bound to does | port |
| `hermes_cli/web_session_sockets.py` | 357 | Browser sockets the dashboard session token opens, and how they end when it is replaced | port |
| `hermes_cli/browser_credential.py` | 77 | The browser credential, and how every grant made under it ends when it is replaced | port |
| `hermes_cli/inline_http_middleware.py` | 110 | `(request, call_next)` HTTP middleware that runs the app in the request's own task | drop: Starlette performance shim |
| `hermes_cli/main_dashboard.py` | 1342 | Dashboard/serve support: managed-service restart (systemd/respawn), status/listening probes, SSH session token file, named-profile | port |
| `hermes_cli/dashboard_password.py` | 449 | `hermes dashboard password`: set or change the dashboard's username and password | port |
| `hermes_cli/dashboard_procs.py` | 1108 | Dashboard process-hygiene helpers — extracted from `hermes_cli/main.py` | port |
| `hermes_cli/dashboard_register.py` | 234 | `hermes dashboard register` — register a self-hosted dashboard OAuth client | port |
| `hermes_cli/url_utils.py` | 18 | Small helpers for composing URLs from configured network hosts | port |

### 2.4 Dashboard auth (`hermes_cli/dashboard_auth/`, bundled providers in `plugins/dashboard_auth/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/dashboard_auth/__init__.py` | 34 | Dashboard authentication provider framework | port |
| `hermes_cli/dashboard_auth/audit.py` | 118 | Audit log for dashboard-auth events: `$HERMES_HOME/logs/dashboard-auth.log`, one JSON object per line | port |
| `hermes_cli/dashboard_auth/base.py` | 217 | Abstract base + dataclasses + exceptions for dashboard auth providers | port |
| `hermes_cli/dashboard_auth/body_limit.py` | 66 | Bound public auth bodies before FastAPI assembles JSON for validation | port |
| `hermes_cli/dashboard_auth/completed_callbacks.py` | 61 | OAuth callbacks that already signed someone in, remembered briefly | port |
| `hermes_cli/dashboard_auth/cookies.py` | 258 | Cookie helpers for dashboard auth | port |
| `hermes_cli/dashboard_auth/listener_client.py` | 49 | The Nous Portal client the listener this process serves signs in with instead of the configured one | port; never embed a Nous client id (read from config/env) |
| `hermes_cli/dashboard_auth/login_page.py` | 623 | Server-rendered /login page (no React, no SPA bundle, no injected token) | port |
| `hermes_cli/dashboard_auth/middleware.py` | 435 | Auth-gate middleware for the dashboard | port |
| `hermes_cli/dashboard_auth/native_flow.py` | 169 | Gateway-brokered RFC 8252 (OAuth 2.0 for Native Apps) authorization store | port |
| `hermes_cli/dashboard_auth/native_http.py` | 317 | Same-user private bootstrap at the existing HTTP authentication boundary | port |
| `hermes_cli/dashboard_auth/peer_pass.py` | 82 | Bearer check for `/api/peer/...`: only a pass minted for this agent opens it | port |
| `hermes_cli/dashboard_auth/plugin_activation.py` | 20 | The backend process credential authorizes only the cross-process activation POST | port |
| `hermes_cli/dashboard_auth/prefix.py` | 137 | X-Forwarded-Prefix and public-URL resolution for reverse-proxied deploys | port |
| `hermes_cli/dashboard_auth/public_paths.py` | 27 | Shared allowlist of `/api/*` paths that bypass dashboard auth | port |
| `hermes_cli/dashboard_auth/refresh_singleflight.py` | 138 | Single-flight + short replay cache for rotating refresh tokens (both refresh paths) | port |
| `hermes_cli/dashboard_auth/registry.py` | 165 | Module-level registry for DashboardAuthProvider instances | port |
| `hermes_cli/dashboard_auth/request_utils.py` | 197 | Request-level helpers shared by the auth routes and both middlewares | port |
| `hermes_cli/dashboard_auth/routes.py` | 849 | HTTP routes for the dashboard-auth OAuth round trip | port |
| `hermes_cli/dashboard_auth/single_owner.py` | 27 | Hermes has one owner: every account a dashboard sign-in admits acts as that owner | port |
| `hermes_cli/dashboard_auth/token_auth.py` | 94 | Route-agnostic non-interactive (bearer-token) auth seam for the dashboard | port |
| `hermes_cli/dashboard_auth/ws_tickets.py` | 102 | WS-upgrade auth credentials for gated mode | port |
| `plugins/dashboard_auth/_shared.py` | 417 | Helpers shared by the bundled dashboard-auth providers | port |
| `plugins/dashboard_auth/basic/__init__.py` | 451 | BasicAuthProvider — username/password dashboard auth (no OAuth IDP) | port |
| `plugins/dashboard_auth/drain/__init__.py` | 157 | DrainSecretProvider — shared-bearer-secret auth for the drain-control endpoint | port |
| `plugins/dashboard_auth/nous/__init__.py` | 254 | NousDashboardAuthProvider — Nous Portal OAuth (authorization-code + PKCE) | port |
| `plugins/dashboard_auth/self_hosted/__init__.py` | 333 | SelfHostedOIDCProvider — generic self-hosted OpenID Connect dashboard auth | port |
| `plugins/dashboard_auth/session_token/__init__.py` | 156 | SessionTokenProvider — the deployment session token as a first-class credential | port |
| `plugins/dashboard_auth/basic/plugin.yaml` | 7 |  | merge into provider registration |
| `plugins/dashboard_auth/drain/plugin.yaml` | 7 |  | merge into provider registration |
| `plugins/dashboard_auth/nous/plugin.yaml` | 7 |  | merge into provider registration |
| `plugins/dashboard_auth/self_hosted/plugin.yaml` | 8 |  | merge into provider registration |
| `plugins/dashboard_auth/session_token/plugin.yaml` | 7 |  | merge into provider registration |

### 2.5 Observability (`hermes_cli/observability/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/observability/__init__.py` | 25 | First-party Hermes observability integrations | drop: package glue |
| `hermes_cli/observability/relay_shared_metrics.py` | 1837 | Direct NeMo Relay integration for Hermes shared client metrics | port |
| `hermes_cli/observability/shared_metrics/__init__.py` | 20 | Shared metrics: store owns SQLite/export, route classifies model attempts, delivery bounds deferred writes, tasks reconciles crash | port |
| `hermes_cli/observability/shared_metrics/delivery.py` | 78 | Local delivery health for shared metrics: did this install's counts reach the service? | port |
| `hermes_cli/observability/shared_metrics/install_origin.py` | 34 | Who asked for an extension install: the closed `origin` on `hermes.extension.install.count` | port |
| `hermes_cli/observability/shared_metrics/route.py` | 138 | Model route attribution for shared metrics: route class, provider kind and per-attempt rows | port |
| `hermes_cli/observability/shared_metrics/store.py` | 957 | Durable aggregation and local export for Hermes shared metrics | port |
| `hermes_cli/observability/shared_metrics/tasks.py` | 280 | hermes.task_reconciliation.count: task runs a dead process left open | port |
| `hermes_cli/observability/shared_metrics_busy.py` | 302 | Is the agent making people wait? Busy-chat arrivals and the day's peak of chats running at once | port |
| `hermes_cli/observability/shared_metrics_catalog.py` | 339 | Public-name catalogs for shared metrics: the only non-enum names a package may carry | port |
| `hermes_cli/observability/shared_metrics_config_off_default.py` | 123 | `hermes.config.off_default`: the shipped setting paths a profile's config.yaml changed from default | port |
| `hermes_cli/observability/shared_metrics_connectors.py` | 124 | Connector work in the shared metrics: the search-to-execute chain and the batch and search rows | port |
| `hermes_cli/observability/shared_metrics_consent.py` | 199 | The one shared-metrics consent answer, and the terminal's first-run offer | port |
| `hermes_cli/observability/shared_metrics_contract.py` | 1999 | Bounded product contract for the first Hermes shared-metrics slice | port |
| `hermes_cli/observability/shared_metrics_desktop.py` | 385 | Shared-metrics facts the Desktop app reports about itself: area use, friction, first-run steps, dislike signals, and one daily rep | port the ingest contract only if the Desktop app is kept; otherwise drop |
| `hermes_cli/observability/shared_metrics_desktop_contract.py` | 125 | Closed desktop action ids shared by collection and export validation | port the ingest contract only if the Desktop app is kept; otherwise drop |
| `hermes_cli/observability/shared_metrics_desktop_frames.py` | 51 | `hermes.desktop.long_frames.sum`: how often the Desktop window stutters, per UTC day | port the ingest contract only if the Desktop app is kept; otherwise drop |
| `hermes_cli/observability/shared_metrics_disabled.py` | 307 | hermes.feature_disabled.count: a user turns off something Hermes ships on, or removes something shipped | port |
| `hermes_cli/observability/shared_metrics_drift.py` | 63 | Rows an earlier build or catalog stored whose values the current contract no longer lists | port |
| `hermes_cli/observability/shared_metrics_efficiency.py` | 397 | Efficiency shared metrics: what one user turn costs, what users throw away, and where Hermes spends tokens it did not have to (spi | port |
| `hermes_cli/observability/shared_metrics_engagement.py` | 335 | Daily engagement rollup, per-conversation session tally and turns-before-switch | port |
| `hermes_cli/observability/shared_metrics_events.py` | 173 | Call-site API for process-level shared-metrics facts | port |
| `hermes_cli/observability/shared_metrics_experiments.py` | 34 | Feature tests in the shared metrics: which half of a test this install is in, and the routine offer's outcomes | port |
| `hermes_cli/observability/shared_metrics_fields.py` | 312 | Bounded field builders for the decision-data shared metrics | port |
| `hermes_cli/observability/shared_metrics_gateway.py` | 484 | Call-site API for messaging-gateway and cron shared metrics | port |
| `hermes_cli/observability/shared_metrics_group_chats.py` | 60 | Group chat counts for the daily install snapshot (`hermes.install.snapshot`) | port |
| `hermes_cli/observability/shared_metrics_harness.py` | 472 | Agent-harness accuracy shared metrics: file-edit matching, loop guards, recovery after a tool error, terminal command outcomes and | port |
| `hermes_cli/observability/shared_metrics_install.py` | 237 | Install-snapshot fields for version lag, release channel and coarse hardware | port |
| `hermes_cli/observability/shared_metrics_install_run.py` | 200 | hermes.install.run: fresh installs through scripts/install.sh and scripts/install.ps1 | port |
| `hermes_cli/observability/shared_metrics_loop.py` | 388 | Learning-loop, delegation and execution-backend shared metrics | port |
| `hermes_cli/observability/shared_metrics_model.py` | 225 | Per-model quality, friction and context-pressure shared metrics | port |
| `hermes_cli/observability/shared_metrics_prepared_compaction.py` | 89 | Prepared compaction (`compression.prepare_ahead`): adoption and every way a prepared pass is wasted | port |
| `hermes_cli/observability/shared_metrics_process.py` | 314 | hermes.process.exit: how Hermes processes (and watchdog-killed turns) end | port |
| `hermes_cli/observability/shared_metrics_send_config.py` | 89 | Configuration for shared-metrics transmission | port |
| `hermes_cli/observability/shared_metrics_sender.py` | 636 | Transmit exported shared-metrics packages to the Nous telemetry service | port; OFF by default, endpoint and consent rules unchanged (see Traps) |
| `hermes_cli/observability/shared_metrics_setup.py` | 464 | hermes.provider_setup.count: where connecting a model provider starts, succeeds, fails or is walked away from | port |
| `hermes_cli/observability/shared_metrics_signals.py` | 149 | v5 signals: which disabled built-in tools models reach for, and when an install first adopts a feature | port |
| `hermes_cli/observability/shared_metrics_snapshot.py` | 179 | Collect the once-a-day install configuration snapshot for shared metrics | port |
| `hermes_cli/observability/shared_metrics_startup.py` | 152 | Startup / attach latency: one bucketed row per process start and surface | port |
| `hermes_cli/observability/shared_metrics_subscriber.py` | 238 | Relay subscriber for the persisted Hermes shared-metrics slice | port |
| `hermes_cli/observability/shared_metrics_update.py` | 460 | Shared-metrics facts for `hermes update` runs and Desktop self-updates | port |
| `hermes_cli/observability/schemas/hermes.shared_metrics.v1.schema.json` | 338 |  | drop: schemas of releases the port never had (keep v4 as oracle) |
| `hermes_cli/observability/schemas/hermes.shared_metrics.v2.schema.json` | 705 |  | drop: schemas of releases the port never had (keep v4 as oracle) |
| `hermes_cli/observability/schemas/hermes.shared_metrics.v3.schema.json` | 4632 |  | drop: schemas of releases the port never had (keep v4 as oracle) |
| `hermes_cli/observability/schemas/hermes.shared_metrics.v4.schema.json` | 6950 |  | port |

### 2.6 Managed local runtime (`hermes_cli/local_runtime/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/local_runtime/__init__.py` | 43 | Managed llama.cpp runtime | drop: package glue |
| `hermes_cli/local_runtime/binaries.py` | 295 | Hardware selection for PM-owned llama.cpp binaries; mutable runtime state stays separate | port |
| `hermes_cli/local_runtime/bootstrap.py` | 542 | Bootstrap for the managed runtime: config -> installed binaries -> running supervised server | port |
| `hermes_cli/local_runtime/capabilities.py` | 111 | Capability answers for models served by the managed runtime | port |
| `hermes_cli/local_runtime/catalog.json` | 348 |  | port as data file, byte-identical |
| `hermes_cli/local_runtime/catalog.py` | 461 | Curated starter catalog for the managed local runtime | port |
| `hermes_cli/local_runtime/context_policy.py` | 348 | Context policy — the window ladder for managed local models | port |
| `hermes_cli/local_runtime/detect.py` | 68 | Detection of running llama-server instances | port |
| `hermes_cli/local_runtime/devices.py` | 88 | Ask the installed llama.cpp build which accelerators it sees, in a disposable process | port |
| `hermes_cli/local_runtime/endpoint.py` | 157 | Endpoint resolution for llamacpp-alias requests (provider integration) | port |
| `hermes_cli/local_runtime/estimator.py` | 254 | Per-layer context-memory estimator + physics check | port |
| `hermes_cli/local_runtime/gguf.py` | 372 | GGUF metadata + tensor-table reader (stdlib only) | port |
| `hermes_cli/local_runtime/growth.py` | 148 | In-session context growth for the managed llama.cpp runtime | port |
| `hermes_cli/local_runtime/hardware.py` | 600 | Live hardware budget probe | port |
| `hermes_cli/local_runtime/hf_browse.py` | 141 | Browse Hugging Face for GGUF models the user can run | port |
| `hermes_cli/local_runtime/load_progress.py` | 156 | Live model-load progress from the managed llama-server router | port |
| `hermes_cli/local_runtime/presets.py` | 468 | Per-model preset generation (--models-preset INI) — the router-side carrier for context-policy launch decisions | port |
| `hermes_cli/local_runtime/processes.py` | 158 | Contain each managed router tree without adopting the owner process | port |
| `hermes_cli/local_runtime/recovery.py` | 197 | Conservative recovery of the one router recorded by this managed runtime | port |
| `hermes_cli/local_runtime/sideload.py` | 336 | Companion files for GGUFs the catalog has never heard of: the vision projector (mmproj) and the MTP head a model drafts from | port |
| `hermes_cli/local_runtime/supervisor.py` | 565 | Supervision of one llama-server in router mode | port |

### 2.7 Gateway CLI and service management (`hermes_cli/gateway*.py`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/gateway.py` | 5474 | Gateway subcommand for hermes CLI | port |
| `hermes_cli/gateway_agent.py` | 1936 | The AIAgent surface main's HermesCLI uses, backed by the shared gateway session (CALLMAP §3.2-3.3) | merge into classic-CLI area (gateway-backed agent facade); coordinate with the CLI owner |
| `hermes_cli/gateway_automation.py` | 296 | The classic CLI's /goal (incl. /goal add), /loop and /heartbeat managers, backed by the gateway session | merge into classic-CLI area |
| `hermes_cli/gateway_bundled_env.py` | 104 | Bundled-resource env pointers baked into generated gateway service units | drop: env pointers of the Python bundle |
| `hermes_cli/gateway_chat.py` | 433 | Normal classic/one-shot launch through the canonical gateway, never AIAgent | merge into classic-CLI area (chat view over gateway RPC) |
| `hermes_cli/gateway_chat_commands.py` | 239 | Classic CLI slash commands on the shared gateway, beyond the view's own controls | merge into classic-CLI area (chat view over gateway RPC) |
| `hermes_cli/gateway_chat_listing.py` | 54 | `--list-tools` / `--list-toolsets` on the gateway path: a catalog listing needs no session | merge into classic-CLI area (chat view over gateway RPC) |
| `hermes_cli/gateway_chat_startup.py` | 49 | Frontend startup checks shared by classic chat and top-level one-shot | merge into classic-CLI area (chat view over gateway RPC) |
| `hermes_cli/gateway_chat_view.py` | 820 | Classic terminal presentation of authority events and fenced controls | merge into classic-CLI area (chat view over gateway RPC) |
| `hermes_cli/gateway_cli_commands.py` | 91 | Classic CLI commands whose state lives in the gateway session, answered there | merge into classic-CLI area |
| `hermes_cli/gateway_client.py` | 458 | Transport-only RPC client | merge into gateway RPC client (shared) |
| `hermes_cli/gateway_command_errors.py` | 51 | User-facing copy for `hermes gateway start/stop/restart` failures on systemd hosts | merge into gateway CLI |
| `hermes_cli/gateway_connection.py` | 697 | One gateway connection per classic-CLI process (CALLMAP §3.1, §4) | merge into classic-CLI area |
| `hermes_cli/gateway_connections.py` | 532 | The machine's saved gateway connections: ONE list that native Desktop and every browser on this machine's Webapp read and write | port |
| `hermes_cli/gateway_connections_normalize.py` | 605 | Pure normalizers for the machine's saved-gateways registry: the Python twin of `apps/desktop/electron/connection-registry.ts` (`no | port |
| `hermes_cli/gateway_connections_oauth.py` | 413 | Server-side RFC 8252 sign-in to an oauth-mode saved gateway, and its token upkeep | port |
| `hermes_cli/gateway_connections_probe.py` | 79 | The Webapp's Test button for a saved gateway: the reachability probe Desktop's `hermes:connections:test` runs, from the serving ga | port |
| `hermes_cli/gateway_connections_reach.py` | 205 | Where the relay proxy dials a saved gateway connection, and with which credentials | port |
| `hermes_cli/gateway_connections_ssh.py` | 315 | Gateway SSH connections: a ControlMaster tunnel to a remote `hermes serve` | port |
| `hermes_cli/gateway_connections_ssh_nomux.py` | 90 | Gateway SSH connections where OpenSSH has no ControlMaster (Windows) | port |
| `hermes_cli/gateway_connections_ssh_programs.py` | 172 | The update-marker gate program that runs ON an SSH remote | port |
| `hermes_cli/gateway_connections_ssh_remote.py` | 911 | Remote `hermes serve` lifecycle over an SSH ControlMaster (Linux/macOS remotes) | port |
| `hermes_cli/gateway_connections_ssh_transport.py` | 521 | OpenSSH ControlMaster transport for gateway SSH connections | port |
| `hermes_cli/gateway_connections_watch.py` | 112 | The Webapp listener follows saved-gateway edits made by another writer (native Desktop) | port |
| `hermes_cli/gateway_enroll.py` | 258 | `hermes gateway enroll` — enroll a self-hosted gateway with a relay connector | port |
| `hermes_cli/gateway_host_record.py` | 32 | Host-gateway cleanup after a confirmed stop: the rendezvous record and the memoized probe | port |
| `hermes_cli/gateway_launchd.py` | 1101 | Gateway launchd (macOS LaunchAgent) backend: plist generation/refresh, bootstrap, start/stop/restart/status | port |
| `hermes_cli/gateway_launchd_runtime.py` | 128 | macOS: start an unmanaged gateway as a one-off launchd job so it keeps Local Network access | port |
| `hermes_cli/gateway_launcher_viability.py` | 99 | Whether a gateway service definition's launcher can start, checked before the definition is written | port |
| `hermes_cli/gateway_ld_library_path.py` | 33 | `LD_LIBRARY_PATH` components that are safe to persist into a gateway service unit | drop: protects PM-built Python/Node libraries |
| `hermes_cli/gateway_lifecycle_guards.py` | 146 | Refusals that keep `hermes gateway` lifecycle verbs off gateways they must not take down | port |
| `hermes_cli/gateway_lock_repair.py` | 66 | Whether endpoint discovery may narrow a same-owner `gateway.lock` to 0600: one decision per discovery request, taken for the home | port |
| `hermes_cli/gateway_migrate.py` | 1394 | `hermes gateway migrate --multiplex`: converge a per-profile-gateway install onto the ONE host gateway, with a table-driven prefli | port |
| `hermes_cli/gateway_migrate_backends.py` | 460 | `hermes gateway migrate --backends`: a report, changing no service, of the serve/dashboard background services on this machine and | port |
| `hermes_cli/gateway_migrate_backends_apply.py` | 1998 | `hermes gateway migrate --backends --apply / --restore / --status`: move this home from the old `hermes dashboard` / `hermes serve | port |
| `hermes_cli/gateway_migrate_backends_browser.py` | 138 | Browser access and Nous sign-in for a backend move | port |
| `hermes_cli/gateway_migrate_backends_detach.py` | 129 | `--detach` for `hermes gateway migrate --backends --apply / --restore`, and the record a refused detached run leaves for `--status | port |
| `hermes_cli/gateway_migrate_backends_host.py` | 1543 | Host operations for `hermes gateway migrate --backends --apply/--restore` | port |
| `hermes_cli/gateway_migrate_backends_lock.py` | 156 | One backend migration at a time per home: the run lock of `hermes gateway migrate --backends` | port |
| `hermes_cli/gateway_migrate_backends_plan.py` | 1558 | Plan + preflight for `hermes gateway migrate --backends`: which old backend would move, to which address, what would be copied, an | port |
| `hermes_cli/gateway_migrate_backends_timeouts.py` | 19 | Shared timeout budgets for `hermes gateway migrate --backends` | port |
| `hermes_cli/gateway_migrate_backends_windows.py` | 1192 | Windows facts and changes for `hermes gateway migrate --backends`: find the old backend, name what starts it, move it to the gatew | port |
| `hermes_cli/gateway_migrate_guards.py` | 200 | Boundaries the AUTOMATIC multiplex migration (`hermes update`) must not cross, and the opt-out | port |
| `hermes_cli/gateway_multiplex_mode.py` | 396 | Boot-time verdict for `gateway.multiplex_profiles` (the default is on, and there is no opt-out) | port |
| `hermes_cli/gateway_multiplex_s6.py` | 151 | s6 leg of the one-gateway-per-host convergence, shared by container boot and in-process migration | merge into container boot |
| `hermes_cli/gateway_multiplex_served.py` | 126 | Which profiles does the LIVE default multiplexer serve? One answer for every CLI/dashboard surface | port |
| `hermes_cli/gateway_mutations.py` | 144 | Prepared native controls retain their identity across ambiguous RPC replies | port |
| `hermes_cli/gateway_owner_restart.py` | 179 | A profile owner that is restarting: which refusals mean "ask the successor", and the wait for it | port |
| `hermes_cli/gateway_platform_live.py` | 147 | Tell the running gateway that a profile's platform configuration changed, so it starts, restarts or stops that profile's adapters | port |
| `hermes_cli/gateway_plugin_commands.py` | 472 | Plugin slash commands of the classic CLI on the shared gateway (`slash.exec`) | merge into classic-CLI area |
| `hermes_cli/gateway_profile_lifecycle.py` | 386 | Named-profile lifecycle inside the host gateway, never a service-manager action | port |
| `hermes_cli/gateway_queue.py` | 235 | The classic CLI's `/queue` over the gateway's durable FIFO (refs #134889, N5) | merge into classic-CLI area |
| `hermes_cli/gateway_replay_gap.py` | 32 | After `session.replay_gap`: re-attach, settle once, never splice the reply across the hole | merge into classic-CLI area |
| `hermes_cli/gateway_restart_env.py` | 163 | Environment for the detached gateway-restart watcher (`hermes_cli.gateway._spawn_gateway_restart_watcher`) | port |
| `hermes_cli/gateway_restart_watcher.py` | 135 | Source of the detached gateway-restart watcher (`hermes_cli.gateway._spawn_gateway_restart_watcher`) | port |
| `hermes_cli/gateway_rollback.py` | 82 | `/rollback` on the shared gateway session (`rollback.list` / `rollback.diff` / `rollback.restore`) | merge into classic-CLI area |
| `hermes_cli/gateway_runtime.py` | 714 | Validated, credential-free gateway endpoint discovery for local clients | port |
| `hermes_cli/gateway_runtime_attach.py` | 136 | One client attach: find (or start) the profile's owner, then mint its single-use session ticket | port |
| `hermes_cli/gateway_runtime_cli.py` | 195 | Machine-readable ensure/attach boundary | port |
| `hermes_cli/gateway_runtime_discovery.py` | 294 | Bounded local-control discovery without diagnostic fallback or mutation (the one exception: an upgraded same-owner `gateway.lock` | port |
| `hermes_cli/gateway_runtime_multiplex.py` | 63 | Which daemon a named-profile client must start when nothing serves its home | port |
| `hermes_cli/gateway_runtime_progress.py` | 93 | Adaptive startup deadline for `ensure_gateway_runtime`: a cold start that keeps burning CPU is slow, not hung | port |
| `hermes_cli/gateway_runtime_replace.py` | 170 | Replace a gateway left running by an older Hermes on this install's own home | port |
| `hermes_cli/gateway_runtime_service.py` | 369 | Non-installing service-manager operations for an explicit canonical profile | port |
| `hermes_cli/gateway_runtime_service_identity.py` | 567 | Read-only binding checks; unknown supervisor syntax is not profile absence | port |
| `hermes_cli/gateway_runtime_start.py` | 288 | One detached-process primitive; callers must first prove owner/service absence | port |
| `hermes_cli/gateway_runtime_tickets.py` | 200 | `hermes gateway tickets`: tickets for a client that reaches the gateway over SSH | port |
| `hermes_cli/gateway_service_owner.py` | 422 | Who may write a gateway service definition (systemd unit, launchd plist) | port |
| `hermes_cli/gateway_service_writes.py` | 262 | Writes a root `--system` command skips in another account's service home, the notes it prints instead, and the checks around publi | port |
| `hermes_cli/gateway_session_store.py` | 796 | `HermesCLI._session_db` backed by the shared gateway session (CALLMAP §3.5) | merge into classic-CLI area |
| `hermes_cli/gateway_setting_commands.py` | 91 | Per-session setting commands of the classic CLI on the shared gateway (`slash.exec`) | merge into classic-CLI area |
| `hermes_cli/gateway_setup_service.py` | 492 | Gateway service setup orchestration; runtime startup is separate | port |
| `hermes_cli/gateway_setup_wizard.py` | 627 | Gateway platform setup wizard (hermes gateway setup): platform registry/status table, per-platform setup prompts, service offer | port |
| `hermes_cli/gateway_side.py` | 54 | `/bg` and `/btw` on the shared gateway session (`prompt.background` / `prompt.btw`) | merge into classic-CLI area |
| `hermes_cli/gateway_start_refusal.py` | 52 | A gateway's own reason for refusing to start, left for the client that asked for the start | port |
| `hermes_cli/gateway_status_notes.py` | 75 | Gateway diagnostic labels and notes beside the running/not-running verdict | port |
| `hermes_cli/gateway_supervised_restart.py` | 214 | `hermes gateway restart` for a gateway whose supervisor Hermes did not install | port |
| `hermes_cli/gateway_systemd_unit_text.py` | 288 | Text of the gateway's systemd unit, and the `[Service]` keys that text can hold | port |
| `hermes_cli/gateway_tools.py` | 336 | The background-process registry main's classic CLI reads, served by the gateway session | merge into classic-CLI area |
| `hermes_cli/gateway_tools_notify.py` | 338 | Background-process notification turns the gateway admits for this CLI's session (W11) | merge into classic-CLI area |
| `hermes_cli/gateway_windows.py` | 1994 | Windows gateway service backend (Scheduled Task + Startup-folder fallback) | port |
| `hermes_cli/gateway_windows_legacy.py` | 95 | Pre-suffix Windows gateway launchers: the objects the current per-profile names cannot reach | drop: launchers from releases the port never had |
| `hermes_cli/gateway_windows_startup.py` | 361 | The Windows Startup-folder login item: the small `.vbs` in the user's Startup folder that runs `<home>\gateway-service\<task>.vbs` | port |
| `hermes_cli/gateway_windows_store.py` | 253 | The gateway's sign-in launcher on a Microsoft Store (MSIX) install | port |
| `hermes_cli/gateway_windows_unelevated.py` | 256 | Hand a detached Windows gateway that started elevated to the desktop's normal token (#159572) | port |
| `hermes_cli/service_manager.py` | 791 | Abstract service manager interface + systemd/launchd/Windows/s6 backends | port |
| `hermes_cli/subcommands/gateway.py` | 366 | `hermes gateway` and `hermes proxy` subcommand parsers | merge into CLI parser |
| `hermes_cli/subcommands/dashboard.py` | 175 | `hermes dashboard` / `hermes serve` subcommand parsers | merge into CLI parser |
| `hermes_cli/subcommands/update.py` | 126 | `hermes update` subcommand parser | merge into CLI parser |
| `hermes_cli/subcommands/migrate.py` | 91 | `hermes migrate` subcommand parser | merge into CLI parser |
| `hermes_cli/subcommands/webapp.py` | 121 | `hermes webapp`: open the Desktop workspace in a browser, served by the gateway | merge into CLI parser |
| `hermes_cli/subcommands/monitoring.py` | 21 | `hermes monitoring` subcommand parser (gateway health/diagnostics export control) | merge into CLI parser |

### 2.8 Update pipeline (`hermes_cli/update*`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/update_abort_recovery.py` | 287 | Fresh-process recovery after the update's in-process restart phase aborts | port (merge into one update pipeline) |
| `hermes_cli/update_backend_notice.py` | 193 | The paragraph `hermes update` prints when this home still runs an old `hermes dashboard` / `hermes serve` backend beside (or inste | drop: notice about the deprecated dashboard/serve backends |
| `hermes_cli/update_cancel_gate.py` | 328 | Atomic commit-vs-force-vs-cancel handshake between `hermes update` and dashboard controls | port (merge into one update pipeline) |
| `hermes_cli/update_channel.py` | 617 | Per-install update-channel records | port (merge into one update pipeline) |
| `hermes_cli/update_cmd.py` | 2000 | Hermes update pipeline: dispatchers (`_cmd_update_impl`/`_cmd_update_check`) + git plumbing | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_check.py` | 339 | Steps of `hermes update --check`: debris cleanup, channel target, scoped fetch, verdict | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_commit.py` | 749 | The single commit point of a source `hermes update`: everything the tree move needs armed first | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_common.py` | 38 | Shared leaf helpers for the `hermes update` modules (no Hermes imports; no cycle) | merge into update pipeline |
| `hermes_cli/update_cmd_config.py` | 307 | Post-`hermes update` config-schema migration for the active profile and every sibling | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_drain_report.py` | 210 | Name what a draining gateway is waiting on while `hermes update` blocks on it | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_fleet.py` | 1991 | Gateway fleet restart + post-update verification for `hermes update` | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_fleet_checkout.py` | 49 | Checkout ancestry for the update-restart obligation (`update_cmd_fleet` sibling) | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_fleet_gatewayless.py` | 49 | Gateway-less host evidence for the update-restart obligation (`update_cmd_fleet` sibling) | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_fleet_unit_budget.py` | 149 | systemd unit timing budgets for the update's gateway restarts (`update_cmd_fleet` sibling) | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_fleet_verify.py` | 561 | Post-restart fleet verification for `hermes update` (`update_cmd_fleet` sibling) | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_force_stop.py` | 250 | `hermes update --force`: stop every gateway this update owns at once, without a drain | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_git.py` | 1194 | Git plumbing for `hermes update`: fork/upstream sync, trampoline-git detection, lockfile/EOL churn cleanup, orphan rescue refs, pa | drop: git-checkout plumbing (see note in §3.6) |
| `hermes_cli/update_cmd_maint.py` | 1376 | Post-update maintenance for `hermes update`: pre-update backup snapshot, state-db verify/restore, curator/FTS notices, FHS path gu | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_pause_gate.py` | 75 | The paused gateways' tree gate for the update's checkout-writing steps (Windows pause, #132338) | port only with Windows support |
| `hermes_cli/update_cmd_posix_pause.py` | 1568 | Pre-swap gateway pause for `hermes update` on Linux and macOS | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_stale_survivors.py` | 165 | Post-update escalation for gateways the fleet matrix proved stale | port (merge into one update pipeline) |
| `hermes_cli/update_cmd_stash.py` | 869 | Autostash handling for `hermes update`: stash before the pull, restore/park/discard afterwards, warn about orphans | drop: autostash for git-checkout installs (see note in §3.6) |
| `hermes_cli/update_cmd_validation.py` | 88 | Source import-integrity checks for update and stash restoration | drop: Python import-integrity check |
| `hermes_cli/update_cmd_windows.py` | 1951 | Windows gateway lifecycle for `hermes update`: pause/resume/cold-start the service, sweep venv holders, reap orphaned backends | port only with Windows support (pause/resume gateway around binary swap) |
| `hermes_cli/update_cmd_zip.py` | 683 | ZIP-download fallback for `hermes update` (Windows with broken git): two-phase stage/commit swap, dirty-tree guard | drop: ZIP fallback for broken git on Windows checkouts |
| `hermes_cli/update_completion.py` | 637 | Fresh-checkout source update completion and its stdlib-only parent transport | drop: fresh-checkout/fresh-interpreter handoff; a binary swap re-execs itself instead |
| `hermes_cli/update_contract.py` | 179 | Image-managed install refusal contract | port (merge into one update pipeline) |
| `hermes_cli/update_custody.py` | 848 | Checkout custody for the updater's children (R2): the ONE spawn policy for every git (and the Node build) an update starts | drop: spawn policy for git/Node children of a checkout update |
| `hermes_cli/update_downgrade_guard.py` | 190 | Refuse an update whose target predates the gateway runtime while a state.db already depends on it | port (merge into one update pipeline) |
| `hermes_cli/update_finish.py` | 201 | Post-checkout completion shared by current and historical update callers | merge into update pipeline (post-swap steps) |
| `hermes_cli/update_fleet_scope.py` | 312 | Home scoping for `hermes update`'s fleet restart (#93349) | port (merge into one update pipeline) |
| `hermes_cli/update_handoff.py` | 153 | Frozen compat surface for releases that finish `hermes update` via the post-swap hand-off | drop: compat surface for older releases |
| `hermes_cli/update_host_obligation.py` | 482 | Host-scoped update→restart obligation for `hermes update` | port (merge into one update pipeline) |
| `hermes_cli/update_inventory.py` | 649 | Runtime inventory + update plan for the fleet-update pipeline | port (merge into one update pipeline) |
| `hermes_cli/update_launch_files.py` | 121 | Rewrite the launch files Hermes owns before `hermes update` starts any gateway | drop: repairs Python launcher shims |
| `hermes_cli/update_listener_switch.py` | 857 | Compatible isolated Linux Webapp listener switch and pre-move check (HACORE-893 D7a) | drop: one-time isolated-Webapp listener switch for existing Python installs |
| `hermes_cli/update_lock.py` | 1771 | Cross-process mutual exclusion for in-flight Hermes updates | port (merge into one update pipeline) |
| `hermes_cli/update_owning_install.py` | 77 | Send `hermes update` back to the install whose interpreter it is running on | drop: multiple Python interpreters problem |
| `hermes_cli/update_pause_record.py` | 1149 | Durable record of the gateways and services `hermes update` paused on Windows | port only with Windows support |
| `hermes_cli/update_proxy_env.py` | 80 | Undo the system proxy the Desktop handed to an update's children | merge into update pipeline |
| `hermes_cli/update_receipt.py` | 1558 | Structured update receipts + post-update fleet version verification | port (merge into one update pipeline) |
| `hermes_cli/update_restart_recovery.py` | 505 | Restart supervised gateway profiles from a clean Python generation | port (merge into one update pipeline) |
| `hermes_cli/update_serve_obligations.py` | 160 | Durable serve/dashboard restart reminders (manual serves, and unit-owned ones the update could not restart), independent of gatewa | port (merge into one update pipeline) |
| `hermes_cli/update_serve_resume.py` | 59 | Fresh-process adapter for manual backends paused by historical updaters | drop: compat adapter for historical updaters |
| `hermes_cli/update_stage.py` | 139 | Stage updates to a desktop hand-off UI, if one is watching | port (merge into one update pipeline) |
| `hermes_cli/update_state_compat.py` | 715 | Read-only saved-state compatibility preflight for `hermes update` (HACORE-893 D7a) | port as "refuse a downgrade/incompatible state" preflight |
| `hermes_cli/update_windows_acl.py` | 191 | `hermes update`'s owed `windows_home_acl` step: after an elevated update, give the same user back access to the home tree that run | port only with Windows support |

### 2.9 Migrations

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/config_migrations.py` | 1616 | Table-driven config migration registry | port: config.yaml files written by upstream must load (see §3.7) |
| `hermes_cli/config_migrations_browser.py` | 231 | Config step 51 -> 52 (registered in `hermes_cli.config_migrations.MIGRATIONS`): agent-browser and the built-in browser_* tools lef | port: config.yaml files written by upstream must load (see §3.7) |
| `hermes_cli/migrate.py` | 116 | CLI handlers for `hermes migrate ...` | port |
| `hermes_cli/bundle_migration/__init__.py` | 70 | Bundle-safe migration off managed source installs | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/__main__.py` | 53 | CLI entrypoint: `python -m hermes_cli.bundle_migration inspect\|migrate ...` | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/_paths.py` | 168 | Shared path, profile, and source-reference helpers for bundle migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/cleanup.py` | 1075 | Scoped bundle-safe cleanup for migrating an existing source install to a bundled Desktop app | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/cli.py` | 200 | CLI preview, interactive confirmation, and argument dispatch for bundle migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/git_safety.py` | 776 | Git cleanliness, remote identity, SemVer comparison, and downgrade-risk checks | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/inspect.py` | 274 | Read-only assembly of managed source-install inspection for bundled Desktop migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/launchers.py` | 922 | Launcher/shim, active-gateway, GUI-leftover, and checkout discovery for bundle migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/live_cli.py` | 156 | Live processes of a source install at the first bundled launch (#125437 facet V) | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/models.py` | 190 | Frozen data models for bundled-desktop source-install inspection and migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/pending_state.py` | 163 | Per-HERMES_HOME migration locking and durable pending-service retry state | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/profile_wrappers.py` | 252 | Repoint generated named-profile CLI wrappers off a source checkout during an accepted switch | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/service_handoff.py` | 578 | OS service stop/remove, gateway PID stop, and bundled service re-registration helpers | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/services.py` | 898 | Platform service discovery (systemd, launchd, Windows Task Scheduler / Startup) | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/shim_repair.py` | 283 | Targeted retry for stale source CLI launchers left behind by an accepted bundle migration | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/bundle_migration/state_compat.py` | 49 | Saved-state compatibility (D7b) refusal helpers for bundle migration (HACORE-893) | drop: moves a Python source install to the bundled Desktop app; a release the port never had |
| `hermes_cli/left_core_migration/__init__.py` | 137 | Move a home onto the catalog plugin of a feature that left core | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/feature_use.py` | 118 | Predicates for features that left core other than platforms and providers: bundled plugins (Spotify, Langfuse, Google Meet, the Te | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/hints.py` | 216 | What the rest of Hermes says about a feature that left core: install hints for a platform, provider, terminal backend, host, moved | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/homes.py` | 229 | Read-only reads of one home: its config.yaml (managed overlay applied), merged `platforms.<name>` blocks, `.env` values, `auth.jso | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/locks.py` | 52 | How long agent and gateway start wait for the machine installer lock, and :func:`installs_held` for read-only diagnostics that mus | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/migrate.py` | 819 | Installing a row's catalog plugin: per-home migration (`hermes update`: :func:`migrate_home`, :func:`migrate_all_homes`), the once | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/notices.py` | 91 | Outcome notices no terminal showed: kept in the home and delivered once, to the next turn someone sees (:func:`claim_kept_notices` | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/platform_use.py` | 258 | Gateway-platform predicates ("does this home use the platform"), :func:`platform_in_use` that builds them from a row's credentials | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/provider_use.py` | 212 | Inference-provider predicates: the routes a home configures (main model, fallback chain, auxiliary slots, delegation, MoA, cron) a | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/left_core_migration/rows.py` | 385 | The table: :class:`LeftCoreFeature` (one feature that left core: its catalog plugin, its "this home uses it" predicate, what it re | drop: moves homes off features that left Python core. UNKNOWN whether the port must import an existing upstream home; if yes, port |
| `hermes_cli/memory_provider_migration.py` | 570 | Move a user from a memory provider that left core onto its catalog plugin | drop: same reason as left_core_migration (same UNKNOWN) |
| `hermes_cli/codex_runtime_plugin_migration.py` | 577 | Migrate Hermes MCP server config and Codex's installed curated plugins into ~/.codex/config.toml | port |
| `hermes_cli/relay_plugin_migrate.py` | 252 | Migrate legacy `HERMES_NEMO_RELAY_ATIF_*` / `ATOF_*` exporter vars into a Relay `plugins.toml` | port: backs `hermes migrate relay`; low priority (drop if no upstream-home import, see §3.7) |
| `hermes_cli/setup_migration.py` | 124 | Post-import section-skip logic: after `hermes setup` imported another agent's settings, each section that is already configured sh | port |
| `hermes_cli/backend_migration_marker.py` | 40 | The marker a backend migration leaves in the home, read by `hermes update` | merge into gateway migrate --backends |

### 2.10 Plugin SDK host (`hermes_cli/plugin_sdk/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `hermes_cli/plugin_sdk/__init__.py` | 39 | Host side of `hermes_sdk`: how Hermes loads, serves and checks packages that export a `Plugin` | drop: package glue |
| `hermes_cli/plugin_sdk/activation.py` | 551 | Adapt one plugin activation to the native registrars | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/adapters.py` | 212 | What every `Services` adapter shares, and adapters for host facades implemented outside this package | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/admission.py` | 232 | Inspect SDK declarations without importing a plugin, including on unsupported hosts | merge into plugin host (static manifest inspection) |
| `hermes_cli/plugin_sdk/backends.py` | 455 | Backend selection and a plugin's own backend settings: the host facade and its SDK binding | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/cli.py` | 262 | SDK CLI actions: the local argparse tree under `hermes <name>` and the interruptible run | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/cli_aliases.py` | 62 | Who owns `hermes <name>` when a plugin command's alias spells a name something else uses | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/cli_input.py` | 238 | The caller's standard input and browser, for a plugin CLI action in either plugin host | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/cron.py` | 331 | `Services.cron`: its host side, served as the `ctx.cron` facade, and its SDK adapter | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/dashboard.py` | 317 | The `Services` behind a plugin's dashboard routes, bound to the profile a request acts for | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/delivery.py` | 276 | Delivery rules shared by synchronous, asynchronous and held plugin hooks | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/facts.py` | 422 | Model facts, account limits and call prices for SDK plugins, read in the plugin's profile | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/http.py` | 276 | Requests Hermes sends for one plugin: profile network policy, no redirects, credentials kept in Hermes | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/llm.py` | 170 | `Services.llm`: text, image and structured calls through the plugin's host LLM facade | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/manifest.py` | 105 | Author-owned SDK manifest export and read-only comparison | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/model.py` | 180 | Project model requests and responses, and apply validated edits on the sending side | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/model_host.py` | 137 | Host facts for model-provider packages: manifest, declared secrets, owner settings and child environment | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/model_publish.py` | 116 | Publish the profiles a model-provider package declares into its caller's registry | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/platform.py` | 251 | Bind SDK transports, buttons and API routes to the gateway's registrars | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/platform_entry.py` | 174 | Turn an SDK platform declaration into the fields of the gateway's `PlatformEntry` | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/policy.py` | 679 | Host policy for one plugin: `HostPolicy` answers in the owning process, the adapters read it from either | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/runtime.py` | 179 | Select native or SDK entry points for activation, inspection and provider discovery | drop: chooses between native and SDK Python entry points |
| `hermes_cli/plugin_sdk/services.py` | 103 | Compose one plugin's `Services` from the host facades on its context | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/sessions.py` | 667 | `Services.sessions` and `SessionService` chat I/O: the `ctx.sessions` host facade and its SDK adapters | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/surface.py` | 154 | Project host-owned prompts and approval requests before invoking plugin callbacks | port the service contract; the loading mechanism is Python-specific (GAP, §6) |
| `hermes_cli/plugin_sdk/tasks.py` | 63 | Background work owned by one activation | port the service contract; the loading mechanism is Python-specific (GAP, §6) |

### 2.11 Package manager (`pm/`): Python packaging, one row

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `pm/` | 23654 (71 files) | hermes pm: lock / install / repair / env / doctor / gc / bundle | drop: builds Python venv generations with uv and pins Node/uv/Python downloads. A compiled Blood binary needs none of it. Exception: the verified tool download (ffmpeg, ripgrep, llama.cpp, Node for MCP) is kept as a small "tool store" slice (OPS lines under §3 tool store) |

### 2.12 Batch and trajectory tools

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `batch_runner.py` | 1031 | Batch Agent Runner — run the agent over a JSONL prompt dataset in parallel | port |
| `trajectory_compressor.py` | 917 | Trajectory Compressor — post-process agent trajectories into a token budget | port |

### 2.13 Containers, Nix, setup scripts

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `Dockerfile` | 586 | container image / compose | port behaviour into a new Dockerfile for the Blood binary (no shell in product tree: entrypoint logic moves into the binary) |
| `docker-compose.yml` | 76 | container image / compose | port behaviour into a new Dockerfile for the Blood binary (no shell in product tree: entrypoint logic moves into the binary) |
| `docker-compose.windows.yml` | 38 | container image / compose | port behaviour into a new Dockerfile for the Blood binary (no shell in product tree: entrypoint logic moves into the binary) |
| `docker/` | 1867 (26 files) | s6-overlay container boot | port behaviour of `stage2-hook.sh`, `main-wrapper.sh`, s6 services, `hermes-exec-shim.sh` as binary subcommands; drop `build_agent.py`, `tini-shim.sh`, smoke script, `sandbox-desktop*` (computer-use owner) |
| `nix/` | 11986 (26 files) | flake modules, NixOS and home-manager modules | drop: Nix packaging of the Python/Node tree (repo packaging). NixOS module option names are not a runtime contract |
| `flake.nix` | 53 (1 files) | Nix flake | drop: with nix/ |
| `flake.lock` | 141 (1 files) | Nix flake | drop: with nix/ |
| `setup-hermes.sh` | 329 (1 files) | setup script | drop: developer checkout bootstrap (venv + symlink) |
| `setup-hermes.ps1` | 156 (1 files) | setup script | drop: same, Windows |
| `setup.py` | 99 (1 files) | setuptools shim | drop: Python packaging |
| `hermes` | 11 (1 files) | entry script | drop: Python launcher stub |
| `hermes_bootstrap.py` | 857 (1 files) | pre-import bootstrap | merge: only the user-visible bits (UTF-8 stdio on Windows, launch environment) belong to the CLI owner; the rest is Python import repair |
| `justfile` | 274 (1 files) | just recipes | drop: repo developer commands |

### 2.14 `scripts/`: product vs repo-only

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `scripts/install.sh` | 1516 (1 files) | end-user installer (curl \| bash) | port: product. Replace with "download release binary + PATH"; shell cannot live in the product tree, so ship it from release tooling (flag to orchestrator) |
| `scripts/install.ps1` | 1892 (1 files) | end-user Windows installer | port: product, same note |
| `scripts/install.cmd` | 28 (1 files) | CMD wrapper for install.ps1 | port: product, same note |
| `scripts/whatsapp-bridge/` | 7594 (31 files) | Node Baileys bridge spawned by the WhatsApp adapter | product, owned by the messaging-platform area; `GAP` (no Blood WhatsApp client) |
| `scripts/discord-voice-doctor.py` | 399 (1 files) | user diagnostic for Discord voice | merge into the Discord adapter owner's doctor |
| `scripts/docker_config_migrate.py` | 120 (1 files) | boot-time config migration in the container | merge into container boot (see §3.9) |
| `scripts/docker_rebootstrap_nous_session.py` | 334 (1 files) | boot-time Nous session re-seed | merge into container boot |
| `scripts/hermes-gateway` | 12 (1 files) | historical entry for `hermes gateway` | drop: compat shim |
| `scripts/desktop-update/` | 6482 (13 files) | Desktop self-update helper scripts | UNKNOWN: belongs to the Desktop app area; drop unless Desktop is ported |
| `scripts/desktop-update.ps1` | 16 (1 files) | compat forwarder | drop: compat shim |
| `scripts/build_model_catalog.py` | 129 (1 files) | publishes the hosted model catalog | drop: repo publishing job (the catalog consumer is product, other area) |
| `scripts/build_skills_index.py` | 216 (1 files) | publishes the skills index | drop: repo publishing job |
| `scripts/kill_modal.sh` | 34 (1 files) | dev cleanup | drop: repo-only |
| `scripts/build/` | 3480 (27 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/bundles/` | 5956 (21 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/ci/` | 25853 (138 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/code_health/` | 4797 (24 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/desktop_rig/` | 6353 (50 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/move/` | 4602 (10 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/observability/` | 151 (2 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/releases/` | 17188 (48 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/run_tests/` | 530 (6 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/sandbox/` | 620 (1 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/termux/` | 3475 (25 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/tests/` | 769 (4 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/update-test/` | 1653 (5 files) | repo tooling | drop: repo CI / release / developer tooling |
| `scripts/{_activation.py, _activation.sh, aa_quality_sync.py, add_contributor.py, audit-old-updater-imports.py, audit_pr_attribution.py, blindfold_lint.py, boundary_lint.py, boundary_lint_baseline.json, build-bundle.ps1, build-bundle.sh, bundle-store-msixbundle.mjs, capture-cage-terminal.sh, check, check-case-collisions.py, check-windows-footguns.py, check_bash_shebangs.py, check_config_yaml_readers.py, check_config_yaml_writers.py, check_desktop_design_tokens.py, check_detached_spawns.py, check_dotenv_readers.py, check_no_tmp_literals.py, check_packaged_imports.py, check_plugin_sdk_usage.py, check_profile_create_entry.py, check_profile_scope_patterns.py, check_subprocess_stdin.py, check_tool_discovery.py, contributor_audit.py, desktop_design_tokens_baseline.json, dev-minimal-sandbox.sh, dev-sandbox.sh, dump_desktop_slash_registry.py, dump_slash_exec_verdicts.py, e2e_shared_metrics_staging.py, gen-bootstrap-pins.py, gen_former_config_defaults.py, gen_gateway_command_parity.py, gen_gateway_contracts.py, gen_plugin_api_docs.py, gen_serve_handler_ledger.py, gen_settings_reference.py, generate-icons.mjs, generate_conformance_vectors.py, generate_gateway_wire.py, generate_icons.py, hermes-python, hook-just, install_root_lint.py, install_root_lint_baseline.json, iso-certify.py, keystroke_diagnostic.py, launch_capture_probe.sh, lint_diff.py, msix-shared.mjs, pre_push.py, probe_active_session_exclusivity.py, profile-tui.py, release-content-types.json, release.py, relock.sh, render-builds-table.py, room_link_check.py, run-in-hermes-env, run-lefthook, run_tests.sh, run_tests_fork_child.py, run_tests_launch.py, run_tests_parallel.py, run_tests_pooled.py, run_tests_slice_weights.json, scan_plugin_payloads.py, smoke-payload.sh, smoke_nemo_relay_shared_metrics.py, stage-msixbundle.mjs, tool_store_pins.py, validate_plugin_catalog.py, verify-bootstrap-version-stamp.py, vitest-worker-slots.d.mts, vitest-worker-slots.mjs, windows-build-deps.ps1, windows_e2e_harness.ps1, worker_slots.py, write_install_stamp.py}` | 26367 (85 files) | lint guards, test runner, release, code generators, developer diagnostics | drop: repo-only (no user-facing behaviour). The code generators (`gen_gateway_contracts.py`, `gen_settings_reference.py`) are useful oracles for other areas |

### 2.15 Evals, web, website, docs, installer app

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| `evals/` | 42380 (363 files) | developer evals | drop: repo-only benchmarks and live probes (not shipped). `evals/dashboard_auth`, `evals/update_pipeline`, `evals/shared_gateway`, `evals/webhook_auth` are read-only oracles |
| `web/` | 72961 (306 files) | dashboard front end | drop: deprecated React dashboard SPA (`hermes dashboard` prints a deprecation notice, hermes_cli/subcommands/dashboard.py:21-23). The server routes stay; `apps/desktop` Webapp bundle is the successor UI and belongs to the Desktop area |
| `website/` | 341 (1 files) | static/api | drop: only static API data for the public site |
| `apps/docs/` | 290292 (962 files) | docs site | drop: documentation site (Next.js). Re-write user docs for the port separately |
| `apps/bootstrap-installer/` | 10285 (53 files) | Hermes-Setup GUI installer | drop: Tauri (Rust + React) GUI installer that drives install.sh/ps1. Keep its update-marker contract (`marker.rs`) as an oracle for OPS update-lock lines |

## 3. Behaviour checklist

### 3.1 HTTP and WebSocket routes

Auth column (rules in §3.2): `PUB` = no credential. `S` = dashboard credential (loopback: session token; gated: cookie session or bearer).
`S*` = `S` and the handler re-checks it (`_require_token`). `SESSION` = gated cookie/bearer session only. `PUB+JWT` = no dashboard
credential, the handler verifies its own JWT. `PEER` = peer pass only. `WS` = WebSocket upgrade rules (§3.3). `surface:x` = the
route answers 404 `Not Found` on surfaces whose policy has `x` off. Errors list only those raised in the handler itself.
Request "query" includes `profile?` wherever the route is profile-scoped (§3.4). `…` in a shape = spread of a further object; read the handler.

#### `hermes_cli/web_routers/actions.py`

- [x] OPS-001 `POST /api/gateway/restart` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/actions.py:178)
- [x] OPS-002 `GET /api/gateway/migrate/plan` [S] → {default_home, profiles[{profile,home,pid,service,services,run_as_user,uid,runtime_home}], standalone_by_config, multiplex_flag_on, live_served, already_multiplexed, interrupted, blockers, notices, eligible, command} (hermes_cli/web_routers/actions.py:187) — tests `the plan of a move to one gateway comes from the program, and is no answer where that cannot tell`, `the plan for a window has every gateway and says whether the move may go on`; a real run asked the program for it with two profiles
- [x] OPS-003 `POST /api/gateway/migrate` [S] → {ok, pid, name} (hermes_cli/web_routers/actions.py:195) — test `a gateway with work is not stopped by accident`
- [x] OPS-004 `POST /api/gateway/drain` [S] · body {action="drain"|"undrain", suppress_notification?:bool} → {ok, action, was_draining} or {ok, action, requested_at, draining, suppress_notification} · errors 400 "Unknown drain action {}; expected 'drain' or 'cancel'" (hermes_cli/web_routers/actions.py:211)
- [x] OPS-005 `GET /api/hermes/update/active-work` [S] → {active_work, count} (hermes_cli/web_routers/actions.py:262)
- [x] OPS-006 `POST /api/hermes/update` [S] · body {force?:true, escalate?:true, action_id?:str} → {ok, pid, name, error, message, update_command} or {ok, pid, name, already_running, forced, action_id} or {ok, pid, name, action_id, forced} · errors 409 "No running update to force-stop."; 409 "Update action is no longer current."; 409 "Update is no longer waiting for active work." (hermes_cli/web_routers/actions.py:312) · port: the program is one release file; an update stops and restarts the gateways instead of waiting for work, so nothing can be escalated
- [x] OPS-007 `POST /api/hermes/update/cancel` [S] · body {action_id?:str} → {ok, cancelled, pending_exit} · errors 409 "No running update to cancel."; 409 "Update action is no longer current."; 409 "Update has already begun modifying files and can no longer be cancelled safely."; 409 "Update has already committed and can no longer be cancelled safely."; 500 "Could not persist cancel request: {}" (hermes_cli/web_routers/actions.py:404) — test `the page stops an update that has not touched anything, and it ends by itself`
- [x] OPS-008 `GET /api/hermes/update/check` [S] · query force=False, profile? → {install_method, current_version, behind, update_available, can_apply, channel_selectable, update_command, message} or {install_method, current_version, behind, update_available, can_apply, channel_selectable, update_command, message, channel, branch, commits} (hermes_cli/web_routers/actions.py:596) · port: `install_method` is `binary`; a newer release answers `behind: -1`, commits are not counted
- [x] OPS-009 `POST /api/hermes/update/channel` [S] · query profile? · body {channel:"stable"|"canary"|"main"} → {install_method, current_version, behind, update_available, can_apply, channel_selectable, update_command, message} or {install_method, current_version, behind, update_available, can_apply, channel_selectable, update_command, message, channel, branch, commits} · errors 400 "Update channel must be stable, canary, or main."; 409; 403 "Update channel is managed and cannot be changed."; 409 "Cannot change the update channel while an update is running."; 503 "Configuration storage is currently unavailable." (hermes_cli/web_routers/actions.py:612) · port: a release has no channels: a valid name answers 409 as upstream does for installs without git
- [x] OPS-010 `GET /api/actions/{name}/status` [S] · query lines=200, action_id?, profile? → {…, …, action_id, interrupted} or {name, …, …, pid} or {name, running, exit_code, pid, lines, action_id, waiting_for_idle, can_cancel, cancelling, cancelled, wait_remaining_s, active_work, receipt} · errors 404 "Unknown action: {}" (hermes_cli/web_routers/actions.py:763)
- [x] OPS-011 `GET /api/hermes/update/receipt` [S] → {receipt, summary} · errors 404 "No update receipt found (no `hermes update` run recorded)." (hermes_cli/web_routers/actions.py:948)

#### `hermes_cli/web_routers/analytics.py`

- [x] OPS-012 `GET /api/config/raw` [S] · query profile? → {yaml, path} · errors 409 "This config backend has no raw config file" (hermes_cli/web_routers/analytics.py:37)
- [x] OPS-013 `PUT /api/config/raw` [S] · query profile? · body {yaml_text:str, profile:?str=None} → {ok} · errors 400 "YAML must be a mapping"; 400 "Invalid YAML: {}" (hermes_cli/web_routers/analytics.py:62)
- [x] OPS-014 `GET /api/analytics/usage` [S] · query days=30, profile? → {daily, by_model, by_task, totals, period_days, skills, tools} (hermes_cli/web_routers/analytics.py:123)
- [x] OPS-015 `GET /api/analytics/models` [S] · query days=30, profile? → {models, totals, period_days} (hermes_cli/web_routers/analytics.py:340)

#### `hermes_cli/web_routers/audio.py`

- [x] OPS-016 `POST /api/audio/transcribe` [S] · query profile? · body {data_url:str, mime_type:?str=None} → {ok, transcript, provider} · errors 400 "Invalid audio payload"; 400 "Audio payload must be base64 encoded"; 400 "Payload must be an audio recording"; 400 "Audio recording is empty"; 413 "Audio recording is too large"; 400; 400 "Audio payload is not valid base64" (hermes_cli/web_routers/audio.py:92)
- [x] OPS-017 `GET /api/audio/voice-config` [S] · query profile? → {ok, stt, tts} or {ok, …} (hermes_cli/web_routers/audio.py:155)
- [x] OPS-018 `GET /api/audio/voice-live/status` [S] · query profile? → {ok, …} (hermes_cli/web_routers/audio.py:186)
- [x] OPS-019 `POST /api/audio/voice-live/session` [S] · query profile? · body {engine:str='gpt-live', sdp:str='', history:?list[Any=None, model:?str=None, voice:?str=None, resume_handle:str='', no_search:bool=False} → {ok, …} · errors 503; 400; 502 (hermes_cli/web_routers/audio.py:197)
- [x] OPS-020 `POST /api/audio/voice-live/release` [S] · query profile? · body {engine:str='gpt-live', release_id:str=''} → {ok, …} · errors 400 (hermes_cli/web_routers/audio.py:233) · port: without the Nous credit route there is no session to close at the vendor
- [x] OPS-021 `GET /api/audio/voice-live/gemini/models` [S] · query include_all=False, profile? → {ok, available, models, default} · errors 502 (hermes_cli/web_routers/audio.py:246)
- [x] OPS-022 `GET /api/audio/elevenlabs/voices` [S] · query profile? → {available, voices} or {available, voices, error} · errors 502 "Could not load ElevenLabs voices" (hermes_cli/web_routers/audio.py:280)
- [x] OPS-023 `POST /api/audio/speak` [S] · query profile? · body {text:str} → {ok, data_url, mime_type, provider} · errors 400 "Text is required"; 400; 500 "Audio file missing"; 500 "Invalid TTS response"; 500 "Could not read audio: {}" (hermes_cli/web_routers/audio.py:355)
- [x] OPS-024 `POST /api/audio/tts-lease` [S] · query profile? · body {lease:str, active:bool=True} → {ok, lease, active, …} · errors 400 "lease is required" (hermes_cli/web_routers/audio.py:412) · port: no engine stays loaded, so a lease warms nothing: `warmed` is false and `action` says `noop`, or `error` for a provider that is not ported
- [x] OPS-025 `POST /api/audio/stt-lease` [S] · query profile? · body {lease:str, active:bool=True} → {ok, lease, active, …} · errors 400 "lease is required" (hermes_cli/web_routers/audio.py:549)
- [x] OPS-026 `WEBSOCKET /api/audio/transcribe-stream` [WS] (hermes_cli/web_routers/audio.py:584) — test `somebody speaks and listens over a socket of his own, with the profile he names`
- [x] OPS-027 `WEBSOCKET /api/audio/speak-stream` [WS] (hermes_cli/web_routers/audio.py:680) — test `somebody speaks and listens over a socket of his own, with the profile he names`

#### `hermes_cli/web_routers/backend_migration.py`

- [x] OPS-028 `GET /api/gateway/migrate/backends/plan` [S] · query address?, keep_webapp_address=False, force_interrupt=False, profile? → {ok, error, message} or […] (hermes_cli/web_routers/backend_migration.py:589) — also of a profile; the plan is made afresh at every request instead of kept for 300 s, and holds no command line, no sign-in word and no name from an address. Tests `a page shows the plan without the command of the old backend, and the move it starts is the one that was shown`, `what a page is told holds no secret of the sign-in and no name in an address`, `the pages of the move answer what they may, and start the command for the profile that was asked for`
- [x] OPS-029 `POST /api/gateway/migrate/backends/apply` [S] · query profile? · body {address:?str=None, keep_webapp_address:bool=False, force_interrupt:bool=False, expect:?str=None} → {ok, error, message} or […] (hermes_cli/web_routers/backend_migration.py:609) — the server starts `gateway migrate --backends --apply --detach` and waits up to 90 s for its word; an unknown field is 422; tests of OPS-028 and `what the started command printed says whether the move runs`
- [x] OPS-030 `POST /api/gateway/migrate/backends/restore` [S] · query profile? → {ok, error, message} or […] (hermes_cli/web_routers/backend_migration.py:659) — tests of OPS-028; only a move that is done goes back from a page, one that was cut off needs a terminal, since its way back may restart the server of the page
- [x] OPS-031 `GET /api/gateway/migrate/backends/status` [S] · query profile? → {ok, error, message} or […] (hermes_cli/web_routers/backend_migration.py:687) — tests of OPS-028

#### `hermes_cli/web_routers/chat_workspaces.py`

- [x] OPS-032 `GET /api/chat/workspaces` [S] · query profile?, scan=False → {projects, repos, default_cwd, home, scan_enabled} (hermes_cli/web_routers/chat_workspaces.py:77) — tests `the projects and sessions of each profile reach the page from the program that has them` (the real session package behind the page), `the places a new chat can start in are those of the profile that is named`

#### `hermes_cli/web_routers/chat_ws.py`

- [x] OPS-033 `WEBSOCKET /api/console` [WS] (hermes_cli/web_routers/chat_ws.py:243) — tests `the console of the page runs the chosen commands, asks before it changes something and never a shell`, `a console line is one of upstream's commands or is refused with its words`, `what a command says is cut at fifty thousand letters, and one that takes too long is named`, `a terminal and a console open only for the own page with the key, and a program that is not there says so`
- [x] OPS-034 `WEBSOCKET /api/pty` [WS] (hermes_cli/web_routers/chat_ws.py:494) — tests `a terminal of the page runs the chat, takes what is typed and the size of the window, and ends with its socket`, `a terminal and a console open only for the own page with the key, and a program that is not there says so`
- [x] OPS-035 `WEBSOCKET /api/ws` [WS] (hermes_cli/web_routers/chat_ws.py:670)
- [x] OPS-036 `WEBSOCKET /api/pub` [WS] (hermes_cli/web_routers/chat_ws.py:773) — tests `what is told to a channel goes to all who listen to it, in order and to nobody else`, `a channel has a plain name, and who does not read is let go`
- [x] OPS-037 `WEBSOCKET /api/events` [WS] (hermes_cli/web_routers/chat_ws.py:785) — tests `what is told to a channel goes to all who listen to it, in order and to nobody else`, `a channel has a plain name, and who does not read is let go`

#### `hermes_cli/web_routers/cloud.py`

- [ ] OPS-038 `GET /api/cloud/machines` [S] → {portalBaseUrl, accounts, canDisconnect, self:{machineId}} (hermes_cli/cloud_agents/machines.py:293) (hermes_cli/web_routers/cloud.py:38) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->
- [ ] OPS-039 `POST /api/cloud/machines/refresh` [S] · body {accountId:?str (min_length=1, max_length=512)} → {portalBaseUrl, accounts, canDisconnect, self:{machineId}} (hermes_cli/cloud_agents/machines.py:293) (hermes_cli/web_routers/cloud.py:45) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->
- [ ] OPS-040 `GET /api/cloud/agents` [S] · query org?, account? → {agents[{id, name, status, dashboardUrl, dashboardGatewayState, isSleeping, health}], org, account} or {needsOrgSelection:true, orgs} (hermes_cli/web_routers/cloud.py:52) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->
- [ ] OPS-041 `POST /api/cloud/agents/{agent_id}/start` [S] · query account? → portal status code with {agent: {id, name, status, dashboardUrl, dashboardGatewayState, isSleeping, health, lastError, statusChangedAt}} (hermes_cli/web_routers/cloud.py:57) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->
- [ ] OPS-042 `POST /api/cloud/agents/{agent_id}/connect` [S] · query account? → {portalBaseUrl, accounts, canDisconnect, self} (hermes_cli/web_routers/cloud.py:65) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->
- [ ] OPS-043 `POST /api/cloud/agents/{agent_id}/token` [S] · query account? · body {rejectedToken:?str (max_length=16384)} → {access_token, expires_in, scope, token_type:"Bearer"} with Cache-Control: no-store (hermes_cli/web_routers/cloud.py:72) <!-- void: it belongs to the hosting service of Nous Research and needs an account there (decision D11); the address answers that it is not there -->

#### `hermes_cli/web_routers/config_env.py`

- [x] OPS-044 `GET /api/config` [S] · query profile?, include_defaults=True → the config mapping (keys starting `_` removed), normalised for the web editor (hermes_cli/web_routers/config_env.py:90)
- [x] OPS-045 `GET /api/config/issues` [S] · query profile? → {issues} · errors 503 (hermes_cli/web_routers/config_env.py:109)
- [x] OPS-046 `GET /api/config/defaults` [PUB] → DEFAULT_CONFIG mapping (hermes_cli/web_routers/config_env.py:130)
- [x] OPS-047 `GET /api/config/schema` [PUB] · query profile? → {fields, category_order, locked_keys} (hermes_cli/web_routers/config_env.py:135)
- [x] OPS-048 `GET /api/egress/status` [S] · query profile? → {text} (hermes_cli/web_routers/config_env.py:152) <!-- hermes.dashboard · the state of the egress proxy is told without a token -->
- [x] OPS-049 `PUT /api/config` [S] · query profile?, preserve_language=False · body {config:dict, profile:?str=None, unset:list[list[str]]=[]} → {ok} (hermes_cli/web_routers/config_env.py:213)
- [x] OPS-050 `GET /api/env` [S] · query profile? → map ENV_NAME → {is_set, redacted_value, description, url, category, is_password, tools, advanced, channel_managed, provider, provider_label, provider_profiles, provider_primary, custom} (hermes_cli/web_routers/config_env.py:362)
- [x] OPS-051 `PUT /api/env` [S] · query profile? · body {key:str, value:str, profile:?str=None, api_key:str='', provider_setup:bool=False} → {ok, key, config_updates} · errors 400 (hermes_cli/web_routers/config_env.py:430)
- [x] OPS-052 `GET /api/providers/custom-endpoints` [S] · query profile? → {endpoints, current} (hermes_cli/web_routers/config_env.py:981)
- [x] OPS-053 `POST /api/providers/custom-endpoints` [S] · query profile? · body {id:str='', name:str, base_url:str, model:str, api_key:?str=None, api_mode:?Literal['', 'chat_completions', 'codex_responses', 'anthropic_messages'=None, context_length:?int=None, discover_models:bool=True, make_default:bool=False, models:?list[str=None, model_details:?list[CustomEndpointModelDetail=None} → {endpoints, current} or {ok, id} (hermes_cli/web_routers/config_env.py:994) · port: 501 while `custom_providers` (the old list form) is in use; `make_default` does not ask the server for its models
- [x] OPS-054 `POST /api/providers/custom-endpoints/{endpoint_id}/activate` [S] · query profile? → {ok, provider, model} · errors 400 "custom endpoint is incomplete"; 404 "custom endpoint not found" (hermes_cli/web_routers/config_env.py:1029) · port: 501 while `custom_providers` is in use
- [x] OPS-055 `DELETE /api/providers/custom-endpoints/{endpoint_id}` [S] · query profile? → {endpoints, current} or {ok} · errors 404 "custom endpoint not found" (hermes_cli/web_routers/config_env.py:1084) · port: 501 while `custom_providers` is in use
- [x] OPS-056 `POST /api/providers/custom-endpoints/validate` [S] · query profile? · body {id:str='', name:str, base_url:str, model:str, api_key:?str=None, api_mode:?Literal['', 'chat_completions', 'codex_responses', 'anthropic_messages'=None, context_length:?int=None, discover_models:bool=True, make_default:bool=False, models:?list[str=None, model_details:?list[CustomEndpointModelDetail=None} → {ok, reachable, message, models} or {ok, reachable, message, models, model_details, resolved_base_url} or {ok, reachable, message, models, model_details, transport_checked, resolved_base_url} (hermes_cli/web_routers/config_env.py:1176)
- [x] OPS-057 `POST /api/providers/validate` [S*] · body {key:str, value:str, profile:?str=None, api_key:str='', provider_setup:bool=False} → {ok, reachable, message} or {ok, reachable, message, models} or {ok, reachable, message, models, model_details, resolved_base_url} (hermes_cli/web_routers/config_env.py:1388)
- [x] OPS-058 `DELETE /api/env` [S] · query profile? · body {key:str, profile:?str=None} → {ok, key, removed, pool_pruned, providers, config_scrubbed, found} · errors 404 "{} not found in .env" (hermes_cli/web_routers/config_env.py:1457)
- [x] OPS-059 `POST /api/env/reveal` [S*] · query profile? · body {key:str, profile:?str=None} → {key, value} · errors 429 "Too many reveal requests. Try again shortly."; 404 "{} not found in .env" (hermes_cli/web_routers/config_env.py:1477)

#### `hermes_cli/web_routers/cron.py`

- [x] OPS-060 `GET /api/cron/jobs` [S] · query profile='all', include_errors=False → […] or {…, profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler} or {id, name, prompt, skills, skill, model, provider, base_url, script, no_agent, monitor_script, monitor_url, monitor_state, context_from, schedule, schedule_display, repeat, enabled, state, paused_at, paused_reason, created_at, next_run_at, last_run_at, last_status, last_error, last_delivery_error, last_delivery_unverified, last_failure, failure_streak, deliver, origin, enabled_toolsets, workdir} or {jobs, errors} (hermes_cli/web_routers/cron.py:825)
- [x] OPS-061 `GET /api/cron/jobs/{job_id}` [S] · query profile? → cron job record (stored job + profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler; cron/jobs.py:1871; hermes_cli/web_server_cron.py:217) (hermes_cli/web_routers/cron.py:832)
- [x] OPS-062 `GET /api/cron/jobs/{job_id}/runs` [S] · query profile?, limit=20 → {runs, limit} (hermes_cli/web_routers/cron.py:837)
- [x] OPS-063 `POST /api/cron/jobs` [S] · query profile? · body {paused:bool=False, paused_reason:?str=None, prompt:str='', schedule:str, name:str='', deliver:str='local', repeat:?int | str=None, skills:?list[str=None, model:?str=None, provider:?str=None, base_url:?str=None, script:?str=None, context_from:?Any=None, enabled_toolsets:?list[str=None, workdir:?str=None, no_agent:bool=False, timezone:?str=None, grace_minutes:?int | str=None, catch_up:?bool=None, wrap_response:?bool=None} → […] or {…, profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler} (hermes_cli/web_routers/cron.py:842)
- [x] OPS-064 `GET /api/cron/jobs/paused/{draft_id}` [S] · query profile → {install_id, profile} (hermes_cli/web_routers/cron.py:859)
- [x] OPS-065 `POST /api/cron/jobs/paused/{draft_id}` [S] · query profile, expected_profile?, expected_install? · body {paused:bool=False, paused_reason:?str=None, prompt:str='', schedule:str, name:str='', deliver:str='local', repeat:?int | str=None, skills:?list[str=None, model:?str=None, provider:?str=None, base_url:?str=None, script:?str=None, context_from:?Any=None, enabled_toolsets:?list[str=None, workdir:?str=None, no_agent:bool=False, timezone:?str=None, grace_minutes:?int | str=None, catch_up:?bool=None, wrap_response:?bool=None} → […] or {…, profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler} · errors 400 "Paused creation requires a profile and paused=true."; 409 "The target machine or profile has changed." (hermes_cli/web_routers/cron.py:865)
- [x] OPS-066 `GET /api/cron/delivery-targets` [S] · query profile? → {targets} (hermes_cli/web_routers/cron.py:880)
- [x] OPS-067 `PUT /api/cron/jobs/{job_id}` [S] · query profile?, exact_profile=False · body {updates:dict} → cron job record (stored job + profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler; cron/jobs.py:1871; hermes_cli/web_server_cron.py:217) (hermes_cli/web_routers/cron.py:906)
- [x] OPS-068 `POST /api/cron/jobs/{job_id}/pause` [S] · query profile?, exact_profile=False → cron job record (stored job + profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler; cron/jobs.py:1871; hermes_cli/web_server_cron.py:217) (hermes_cli/web_routers/cron.py:912)
- [x] OPS-069 `POST /api/cron/jobs/{job_id}/resume` [S] · query profile?, exact_profile=False → cron job record (stored job + profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler; cron/jobs.py:1871; hermes_cli/web_server_cron.py:217) (hermes_cli/web_routers/cron.py:917)
- [x] OPS-070 `POST /api/cron/jobs/{job_id}/trigger` [S] · query profile?, exact_profile=False → […] or {…, profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler} or {id, name, prompt, skills, skill, model, provider, base_url, script, no_agent, monitor_script, monitor_url, monitor_state, context_from, schedule, schedule_display, repeat, enabled, state, paused_at, paused_reason, created_at, next_run_at, last_run_at, last_status, last_error, last_delivery_error, last_delivery_unverified, last_failure, failure_streak, deliver, origin, enabled_toolsets, workdir} or {…, enabled, state} (hermes_cli/web_routers/cron.py:922) · where a gateway ticks the job becomes due there, without one the page starts `hermes cron run` for it and answers once the run has begun; tests `running a cron job by hand says so when nothing would run it`, `without a gateway the page runs a job itself, and a run that never began says why`
- [x] OPS-071 `POST /api/cron/jobs/{job_id}/cancel` [S] · query profile?, exact_profile=False → {…, job_id} (hermes_cli/web_routers/cron.py:929)
- [x] OPS-072 `DELETE /api/cron/jobs/{job_id}` [S] · query profile?, undo_session?, exact_profile=False → {ok} (hermes_cli/web_routers/cron.py:934)
- [ ] OPS-073 `POST /api/cron/fire` [PUB+JWT] · body {job_id, fire_at?:str} → {error} or {status, job_id} or {status, detail, job_id, profile} or {error, job_id, profile} (hermes_cli/web_routers/cron.py:940) (open: the gateway has no control verb `cron-fire`, and the sender of these calls is the hosted scheduler)
- [x] OPS-074 `GET /api/cron/blueprints` [S] · query profile? → {blueprints} · errors 500 (hermes_cli/web_routers/cron.py:1058)
- [x] OPS-075 `POST /api/cron/blueprints/instantiate` [S] · query profile='default' · body {blueprint:str, values:obj={}} → the created cron job record (stored job + profile, profile_name, hermes_home, is_default_profile, scheduler_heartbeat_age_s, external_scheduler; cron/jobs.py:1871; hermes_cli/web_server_cron.py:217) · errors 404 "Unknown blueprint: {}"; 400; 422 (hermes_cli/web_routers/cron.py:1077)

#### `hermes_cli/web_routers/dashboard_ui.py`

- [x] OPS-076 `GET /api/dashboard/themes` [PUB] · query profile? → {themes, active} (hermes_cli/web_routers/dashboard_ui.py:55)
- [x] OPS-077 `PUT /api/dashboard/theme` [S] · query profile? · body {name:str} → {ok, theme} (hermes_cli/web_routers/dashboard_ui.py:75)
- [x] OPS-078 `GET /api/dashboard/font` [S] · query profile? → {font} (hermes_cli/web_routers/dashboard_ui.py:94)
- [x] OPS-079 `PUT /api/dashboard/font` [S] · query profile? · body {font:str} → {ok, font} (hermes_cli/web_routers/dashboard_ui.py:104)
- [x] OPS-080 `GET /api/dashboard/plugins` [PUB] · query profile? → […] (hermes_cli/web_routers/dashboard_ui.py:113)
- [x] OPS-081 `GET /api/dashboard/plugins/rescan` [S] · query profile? → {ok, count} (hermes_cli/web_routers/dashboard_ui.py:127)
- [x] OPS-082 `GET /api/dashboard/plugins/hub` [S*] · query profile? → {plugins, orphan_dashboard_plugins, providers} · errors 500 "Failed to build plugins hub." (hermes_cli/web_routers/dashboard_ui.py:134)
- [x] OPS-083 `GET /api/dashboard/plugins/catalog` [S*] → {entries, removed, generated_at} · errors 500 "Failed to build plugins catalog." (hermes_cli/web_routers/dashboard_ui.py:163)
- [x] OPS-084 `POST /api/dashboard/agent-plugins/install` [S*] · body {identifier:str, force:bool=False, enable:bool=True, catalog_name:?str=None, ref:?str=None, inspected_sha:?str=None, capability_consent:?_PluginCapabilityConsentBody=None} → {ok, plugin_name, warnings, python_dependencies, missing_env, enabled, known_issues, gateway_reloaded, activation, restart_required} or {ok:false, error, source_moved} · errors 400 "Provide an identifier or a catalog_name." (hermes_cli/web_routers/dashboard_ui.py:204)
- [x] OPS-085 `POST /api/dashboard/agent-plugins/update-all` [S*] → {results, skipped, current} (hermes_cli/web_routers/dashboard_ui.py:239)
- [x] OPS-086 `GET /api/dashboard/plugins/auto-update` [S*] → {auto_apply, check_hours} (hermes_cli/web_routers/dashboard_ui.py:256)
- [x] OPS-087 `PUT /api/dashboard/plugins/auto-update` [S*] · body {enabled:bool} → {auto_apply, check_hours} · errors 400 (hermes_cli/web_routers/dashboard_ui.py:263)
- [x] OPS-088 `POST /api/dashboard/agent-plugins/{name:path}/enable` [S] → {ok, name, unchanged, restart_required} or {ok:false, error} (hermes_cli/web_routers/dashboard_ui.py:274)
- [x] OPS-089 `POST /api/dashboard/agent-plugins/{name:path}/disable` [S] · query force=False → {ok, name, unchanged, restart_required} or {ok:false, error} (hermes_cli/web_routers/dashboard_ui.py:281)
- [x] OPS-090 `POST /api/dashboard/agent-plugins/{name:path}/update` [S] → plugin action result {ok, …} or {ok:false, error}; `consent_required` / `scan_blocked` are returned for the client to decide (hermes_cli/web_routers/dashboard_ui.py:289)
- [x] OPS-091 `DELETE /api/dashboard/agent-plugins/{name:path}` [S] · query force=False → plugin action result {ok, …} or {ok:false, error} (hermes_cli/web_routers/dashboard_ui.py:306)
- [x] OPS-092 `POST /api/dashboard/agent-plugins/activate` [S*] → {ok, error} or {ok, activation} · errors 400 "Not a Hermes profile home."; 400 "Home is not served by this backend." (hermes_cli/web_routers/dashboard_ui.py:313)
- [x] OPS-093 `PUT /api/dashboard/plugin-providers` [S*] · query profile? · body {memory_provider:?str=None, context_engine:?str=None} → {ok} (hermes_cli/web_routers/dashboard_ui.py:345)
- [x] OPS-094 `POST /api/dashboard/plugins/{name:path}/visibility` [S*] · query profile? · body {hidden:bool} → {ok, name, hidden} (hermes_cli/web_routers/dashboard_ui.py:374)
- [x] OPS-095 `GET /dashboard-plugins/@{profile}/{plugin_name}/{file_path:path}` [PUB] → file bytes (hermes_cli/web_routers/dashboard_ui.py:413) — test `a plugin's page files need no sign-in and come from the profile the address names`
- [x] OPS-096 `GET /dashboard-plugins/{plugin_name}/{file_path:path}` [PUB] · query profile? → file bytes · errors 404 "Plugin not found"; 403 "Path traversal blocked"; 404 "File not found" (hermes_cli/web_routers/dashboard_ui.py:420) — test `files of a plugin's page are served for a plugin that is on, and nothing beside them`

#### `hermes_cli/web_routers/delegation.py`

- [x] OPS-097 `GET /api/delegation/routing` [S] · query profile? → {configured, blocked_reason, backends, profiles} (hermes_cli/web_routers/delegation.py:87)
- [x] OPS-098 `PUT /api/delegation/backend` [S] · query profile? · body {backend:str, profile:?str=None} → {ok, backend} · errors 409 (hermes_cli/web_routers/delegation.py:114)
- [x] OPS-099 `PUT /api/delegation/backends/model_map` [S] · query profile? · body {options:list[obj], default:?str=None, profile:?str=None} → {ok} (hermes_cli/web_routers/delegation.py:221)
- [x] OPS-100 `PUT /api/delegation/backends/profile_routes` [S] · query profile? · body {profiles:list[obj], default:?str=None, profile:?str=None} → {ok} (hermes_cli/web_routers/delegation.py:243)

#### `hermes_cli/web_routers/desktop_plugins.py`

- [x] OPS-101 `GET /api/desktop-plugins/root` [S, surface:desktop_plugins] → {root} (hermes_cli/web_routers/desktop_plugins.py:118)
- [x] OPS-102 `POST /api/desktop-plugins/reconcile` [S, surface:desktop_plugins] → {touched, refused} (hermes_cli/web_routers/desktop_plugins.py:123)
- [x] OPS-103 `POST /api/desktop-plugins/adopt` [S, surface:desktop_plugins] · body {name:str, profile:str} → {published, refused} · errors 404; 422 (hermes_cli/web_routers/desktop_plugins.py:136)
- [x] OPS-104 `GET /api/desktop-plugins/list` [S, surface:desktop_plugins] · query path → {entries} (hermes_cli/web_routers/desktop_plugins.py:150)
- [x] OPS-105 `GET /api/desktop-plugins/read` [S, surface:desktop_plugins] · query path → raw body (hermes_cli/web_routers/desktop_plugins.py:155)

#### `hermes_cli/web_routers/display.py`

- [x] OPS-106 `WEBSOCKET /api/display/ws` [WS] (hermes_cli/web_routers/display.py:77) (packages/server/screen_view.blood: `a sign-in leads to a ticket and the ticket to the picture, once and for nobody else`)

#### `hermes_cli/web_routers/files.py`

- [x] OPS-107 `GET /api/media` [S] · query path → {data_url} · errors 415 "Unsupported media type"; 403 "Path outside media roots"; 404 "File not found"; 413 "File too large"; 400 "Invalid path" (hermes_cli/web_routers/files.py:611)
- [x] OPS-108 `GET /api/media/proxy` [S*] · query url → {data_url} · errors 400 "A remote image URL is required"; 403 "Image host not allowed"; 415 "Unsupported media type"; 502 "Image fetch failed: {}" (hermes_cli/web_routers/files.py:701) · port: a private address is refused when connecting too — tests `a picture is fetched from the hosts of generators only, and every redirect is looked at`, `a name that leads into this network is not asked for a picture`
- [x] OPS-109 `GET /api/files` [S] · query path? → {path, parent, entries, …} · errors 404 "Path not found"; 400 "Path is not a directory" (hermes_cli/web_routers/files.py:836)
- [x] OPS-110 `GET /api/files/read` [S] · query path, profile? → {name, path, size, mime_type, data_url, …} (hermes_cli/web_routers/files.py:899)
- [x] OPS-111 `POST /api/files/ticket` [S, surface:browser_files] · body {route:Literal['download', 'stream'], path:str, profile:?str=None, session_id:?str=None} → {ticket} · errors 404 "File ticket profile is unavailable" (hermes_cli/web_routers/files.py:1021)
- [x] OPS-112 `GET /api/files/download` [S] · query path, profile?, session_id? → file bytes (hermes_cli/web_routers/files.py:1072)
- [x] OPS-113 `GET /api/files/stream` [S] · query path, profile?, session_id? → file bytes (hermes_cli/web_routers/files.py:1102)
- [x] OPS-114 `HEAD /api/files/stream` [S] · query path, profile?, session_id? → file bytes (hermes_cli/web_routers/files.py:1102)
- [x] OPS-115 `POST /api/files/upload` [S] · body {path:str, data_url:str, overwrite:bool=True} → {ok, entry, path, …} (hermes_cli/web_routers/files.py:1153)
- [x] OPS-116 `POST /api/files/upload-stream` [S] · multipart {file, path, overwrite} → {ok, entry, path, …} (hermes_cli/web_routers/files.py:1212) — test `a file sent in one piece to the file page stays in its folder`
- [x] OPS-117 `POST /api/files/mkdir` [S] · body {path:str} → {ok, entry, path, …} · errors 409 "A file already exists at that path" (hermes_cli/web_routers/files.py:1233)
- [x] OPS-118 `DELETE /api/files` [S] · body {path:str, recursive:bool=False} → {ok, path, …} · errors 400 "Cannot delete the managed files root"; 400 "Cannot delete the filesystem root"; 404 "Path not found"; status_code "Could not delete path: {}" (hermes_cli/web_routers/files.py:1244)
- [x] OPS-119 `GET /api/fs/list` [S] · query path, profile? → {entries} or {entries, error} (hermes_cli/web_routers/files.py:1302)
- [x] OPS-120 `GET /api/fs/read-text` [S] · query path, profile?, session_id?, full=False, full_html=False → {binary, byteSize, exactWrites, language, mimeType, path, text, truncated} · errors 413 "File too large" (hermes_cli/web_routers/files.py:1328)
- [x] OPS-121 `POST /api/fs/write-text` [S] · query profile? · body {path:str, content:str, session_id:?str=None, exact:bool=False} → {ok, path, byteSize} · errors 403 "Access to sensitive files is not allowed"; 413 "Content too large"; 400 "Path points to a directory"; 400 "Only regular files can be written"; 400 "Parent directory does not exist"; 403 "File is not writable"; 400 (hermes_cli/web_routers/files.py:1414)
- [x] OPS-122 `POST /api/fs/rename` [S*] · query profile? · body {path:str, name:str} → {code, detail} or {ok, path} (hermes_cli/web_routers/files.py:1514)
- [x] OPS-123 `GET /api/fs/read-data-url` [S] · query path, profile?, session_id? → {dataUrl} or raw body · errors 413 "File too large" (hermes_cli/web_routers/files.py:1640)
- [x] OPS-124 `GET /api/fs/stat` [S] · query path, profile?, session_id? → {path, size, stamp} or {mtimeMs, path, size, stamp} (hermes_cli/web_routers/files.py:1798)
- [x] OPS-125 `GET /api/fs/download` [S] · query path, profile?, session_id? → raw body or stream or file bytes (hermes_cli/web_routers/files.py:1945)
- [x] OPS-126 `HEAD /api/fs/download` [S] · query path, profile?, session_id? → raw body or stream or file bytes (hermes_cli/web_routers/files.py:1945) — test `a file is sent to who may read it, and a ticket opens that file only`
- [x] OPS-127 `GET /api/fs/git-root` [S] · query path, profile? → {root} (hermes_cli/web_routers/files.py:1970)
- [x] OPS-128 `GET /api/fs/default-cwd` [S] · query profile? → {cwd, branch} (hermes_cli/web_routers/files.py:1987)

#### `hermes_cli/web_routers/gateway_connections.py`

- [x] OPS-129 `GET /api/gateway-connections` [S, surface:gateway_connections] → {version, primary, launchMode, lastUsed, secureTokenStorage, connections, quarantined} (hermes_cli/web_routers/gateway_connections.py:45) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-130 `POST /api/gateway-connections` [S, surface:gateway_connections] · body = saved-connection object (id? updates) → {ok, …, registry} (hermes_cli/web_routers/gateway_connections.py:63) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-131 `DELETE /api/gateway-connections/{connection_id}` [S, surface:gateway_connections] → {ok, …, registry} (hermes_cli/web_routers/gateway_connections.py:75) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-132 `POST /api/gateway-connections/launch-mode` [S, surface:gateway_connections] · body {mode} → {ok, …, registry} (hermes_cli/web_routers/gateway_connections.py:91) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-133 `POST /api/gateway-connections/last-used` [S, surface:gateway_connections] · body {id} → {ok, …, registry} (hermes_cli/web_routers/gateway_connections.py:96) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-134 `POST /api/gateway-connections/{connection_id}/primary` [S, surface:gateway_connections] → {ok, …, registry} (hermes_cli/web_routers/gateway_connections.py:101) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`
- [x] OPS-135 `POST /api/gateway-connections/{connection_id}/test` [S, surface:gateway_connections] → {ok, baseUrl, version} (hermes_cli/web_routers/gateway_connections.py:106) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`

#### `hermes_cli/web_routers/gateway_connections_reach.py`

- [x] OPS-136 `GET /api/gateway-connections/{connection_id}/oauth` [S, surface:gateway_connections] → {ok, …} (hermes_cli/web_routers/gateway_connections_reach.py:73) — test `a page signs in to a saved gateway with that gateway's own password, and the browser never sees a token`
- [x] OPS-137 `POST /api/gateway-connections/{connection_id}/oauth/start` [S, surface:gateway_connections] · body {provider?} → {ok, …} · errors 503 "This gateway's listener has not bound a port yet." (hermes_cli/web_routers/gateway_connections_reach.py:78) — test `a page signs in to a saved gateway with that gateway's own password, and the browser never sees a token`
- [x] OPS-138 `POST /api/gateway-connections/{connection_id}/oauth/complete` [S, surface:gateway_connections] · body {url} → {ok, …} (hermes_cli/web_routers/gateway_connections_reach.py:91) — test `a page signs in to a saved gateway with that gateway's own password, and the browser never sees a token`
- [x] OPS-139 `DELETE /api/gateway-connections/{connection_id}/oauth` [S, surface:gateway_connections] → {ok} (hermes_cli/web_routers/gateway_connections_reach.py:99) — test `a page signs in to a saved gateway with that gateway's own password, and the browser never sees a token`
- [x] OPS-140 `GET /webapp/gateway-connections/oauth/callback` [PUB, surface:gateway_connections] · query code='', state='', error='', error_description='' → HTML (hermes_cli/web_routers/gateway_connections_reach.py:105) — test `a page signs in to a saved gateway with that gateway's own password, and the browser never sees a token`
- [x] OPS-141 `GET /api/gateway-connections/{connection_id}/ssh` [S, surface:gateway_connections] → {ok, connected, …tunnel} (hermes_cli/web_routers/gateway_connections_reach.py:138) — tests `a page sees the tunnel of a gateway behind SSH, and why it does not open`, `a gateway behind SSH gets a server of its own, is used again with its token, and leaves nothing behind`
- [x] OPS-142 `POST /api/gateway-connections/{connection_id}/ssh` [S, surface:gateway_connections] → {ok, connected, …tunnel} (hermes_cli/web_routers/gateway_connections_reach.py:143) — tests `a page sees the tunnel of a gateway behind SSH, and why it does not open`, `a gateway behind SSH gets a server of its own, is used again with its token, and leaves nothing behind`
- [x] OPS-143 `DELETE /api/gateway-connections/{connection_id}/ssh` [S, surface:gateway_connections] → {ok, disconnected} (hermes_cli/web_routers/gateway_connections_reach.py:148) — tests `a page sees the tunnel of a gateway behind SSH, and why it does not open`, `a gateway behind SSH gets a server of its own, is used again with its token, and leaves nothing behind`

#### `hermes_cli/web_routers/git.py`

- [x] OPS-144 `GET /api/git/status` [S] · query path → {branch, defaultBranch, detached, ahead, behind, …, changed, added, removed, files} (hermes_cli/web_routers/git.py:66)
- [x] OPS-145 `GET /api/git/gh-auth` [S] · query refresh=False → {available, authenticated} (cached; ?refresh=true re-probes) (hermes_cli/web_routers/git.py:103) · port: asks `gh` each time, no cache
- [x] OPS-146 `GET /api/git/github-pr` [S] · query owner='', repo='', number='', profile? → {owner, repo, number, title, state, draft, merged, headRef, baseRef, author, bodyExcerpt, url, isPrivate, additions, deletions, changedFiles, updatedAt, …} · errors exc.status (hermes_cli/web_routers/git.py:148)
- [x] OPS-147 `GET /api/git/worktrees` [S] · query path → {worktrees} (hermes_cli/web_routers/git.py:170)
- [x] OPS-148 `GET /api/git/branches` [S] · query path → {branches} (hermes_cli/web_routers/git.py:175)
- [x] OPS-149 `GET /api/git/base-branches` [S] · query path → {branches} (hermes_cli/web_routers/git.py:180)
- [x] OPS-150 `GET /api/git/review/list` [S] · query path, scope='uncommitted', base? → {files, base} (hermes_cli/web_routers/git.py:185)
- [x] OPS-151 `GET /api/git/review/diff` [S] · query path, file, scope='uncommitted', base?, staged=False → {diff} (hermes_cli/web_routers/git.py:210)
- [x] OPS-152 `GET /api/git/file-diff` [S] · query path, file → {diff} (hermes_cli/web_routers/git.py:220)
- [x] OPS-153 `GET /api/git/review/commit-context` [S] · query path → {diff, recent} (hermes_cli/web_routers/git.py:227)
- [x] OPS-154 `GET /api/git/review/rev-parse` [S] · query path, ref? → {sha} (hermes_cli/web_routers/git.py:235)
- [x] OPS-155 `GET /api/git/review/ship-info` [S] · query path → {ghReady, pr} (hermes_cli/web_routers/git.py:240)
- [x] OPS-156 `POST /api/git/review/pr-list` [S] · body {path:str, branches:list[str]=[], numbers:list[int]=[]} → {ghReady, prs} (hermes_cli/web_routers/git.py:245)
- [x] OPS-157 `POST /api/git/review/stage` [S] · body {path:str, file:?str=None} → {ok} (hermes_cli/web_routers/git.py:250)
- [x] OPS-158 `POST /api/git/review/unstage` [S] · body {path:str, file:?str=None} → {ok} (hermes_cli/web_routers/git.py:255)
- [x] OPS-159 `POST /api/git/review/revert` [S] · body {path:str, file:?str=None} → {ok} (hermes_cli/web_routers/git.py:260)
- [x] OPS-160 `POST /api/git/review/commit` [S] · body {path:str, message:str, push:bool=False} → {ok} (hermes_cli/web_routers/git.py:265)
- [x] OPS-161 `POST /api/git/review/push` [S] · body {path:str} → {ok} (hermes_cli/web_routers/git.py:270)
- [x] OPS-162 `POST /api/git/review/create-pr` [S] · body {path:str} → {url} (hermes_cli/web_routers/git.py:275)
- [x] OPS-163 `POST /api/git/worktree/add` [S] · body {path:str, name:?str=None, branch:?str=None, base:?str=None, existingBranch:?str=None, ignoreDiskSpace:bool=False} → {path, branch, repoRoot} (hermes_cli/web_routers/git.py:280)
- [x] OPS-164 `POST /api/git/worktree/remove` [S] · body {path:str, worktreePath:str, force:bool=False} → {removed} (hermes_cli/web_routers/git.py:291)
- [x] OPS-165 `POST /api/git/branch/switch` [S] · body {path:str, branch:str} → {branch} (hermes_cli/web_routers/git.py:298)

#### `hermes_cli/web_routers/library_items.py`

- [x] OPS-166 `GET /api/sessions/{session_id}/library-items` [S] · query version, profile? → {status, result, consumes_prepared} or {status, result} or {job} or {session_id, admission_id} (hermes_cli/web_routers/library_items.py:65) — test `what a client found in a chat is kept until the chat changes, and goes with the chat`
- [x] OPS-167 `PUT /api/sessions/{session_id}/library-items` [S] · query profile? · body {version:int (ge=1), revision:str (min_length=1, max_length=128), items:list[LibraryItem] (max_length=MAX_ITEMS), indexed_count:?int (ge=0), last_row_id:?int (ge=0), profile:?str=None} → {status, result, consumes_prepared} or {status, result} or {job} or {session_id, admission_id} · errors 409 "The chat changed since it was read" (hermes_cli/web_routers/library_items.py:76) — test `what a client found in a chat is kept until the chat changes, and goes with the chat`

#### `hermes_cli/web_routers/linear.py`

- [x] OPS-168 `GET /api/linear/issue` [S] · query workspace='', identifier='', profile? → {workspace, identifier, title, stateName, stateType, stateColor, priority, priorityLabel, assignee, teamKey, teamName, projectName, labels, bodyExcerpt, url, updatedAt} · errors exc.status (hermes_cli/web_routers/linear.py:34) · port: with the profile's `LINEAR_API_KEY`; the hosted Linear connector is not asked

#### `hermes_cli/web_routers/local_models.py`

- [x] OPS-169 `GET /api/local-models/status` [S] · query profile? → {enabled, tag, configured_tag, update_available, runtime_installed, runtime_backend, server_running, server_base_url, active_model_id, loaded_models, loading, placement, models, models_dir} (hermes_cli/web_routers/local_models.py:583) — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `what cannot be done is refused with the words the page shows`
- [x] OPS-170 `GET /api/local-models/hardware` [S] · query profile? → {uma, vram_total_bytes, vram_usable_bytes, ram_total_bytes, ram_available_bytes, vram_label, gpu_name, gpu_util_percent, vram_used_bytes} (hermes_cli/web_routers/local_models.py:640) — test `the list prices every model for this machine, and Hugging Face is asked once for the same question`
- [x] OPS-171 `GET /api/local-models/catalog` [S] · query profile? → {models} (hermes_cli/web_routers/local_models.py:723) — test `the list prices every model for this machine, and Hugging Face is asked once for the same question`
- [x] OPS-172 `POST /api/local-models/runtime/install` [S] · query profile? · body {backend:?str=None} → {job_id, backend, tag} (hermes_cli/web_routers/local_models.py:812) — tests `one press leads from nothing to a default model, and a model found on Hugging Face brings its projector along`, `what cannot be done is refused with the words the page shows`
- [x] OPS-173 `POST /api/local-models/download` [S] · query profile? · body {model_id:str} → {job_id, already_downloaded, model_id} or {job_id, model_id} (hermes_cli/web_routers/local_models.py:877) — tests `a download pauses when asked, goes on as the same job and is not made twice`, `one press leads from nothing to a default model, and a model found on Hugging Face brings its projector along`, `what cannot be done is refused with the words the page shows`
- [x] OPS-174 `POST /api/local-models/download/pause` [S] · body {job_id:str} → {ok, paused} · errors 404 "unknown download job" (hermes_cli/web_routers/local_models.py:895) — tests `a download pauses when asked, goes on as the same job and is not made twice`, `what cannot be done is refused with the words the page shows`
- [x] OPS-175 `POST /api/local-models/download/resume` [S] · body {job_id:str} → {ok, resumed} · errors 404 "unknown download job" (hermes_cli/web_routers/local_models.py:908) — tests `a download pauses when asked, goes on as the same job and is not made twice`, `what cannot be done is refused with the words the page shows`
- [x] OPS-176 `DELETE /api/local-models/models/{model_id}` [S] → {ok} · errors 404 "model not found" (hermes_cli/web_routers/local_models.py:917) — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `what cannot be done is refused with the words the page shows`
- [x] OPS-177 `POST /api/local-models/quickstart` [S] · query profile? · body {model_id:str | None=None} → {job_id, model_id, display_name, needs_runtime, needs_download, download_bytes} · errors 409 "Setup is already running" (hermes_cli/web_routers/local_models.py:975) — tests `one press leads from nothing to a default model, and a model found on Hugging Face brings its projector along`, `what cannot be done is refused with the words the page shows`
- [x] OPS-178 `POST /api/local-models/server` [S] · query profile? · body {action:str} → {ok, action} · errors 400 "action must be 'stop' or 'start'"; 409; 502 (hermes_cli/web_routers/local_models.py:1052) — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `what cannot be done is refused with the words the page shows`
- [x] OPS-179 `POST /api/local-models/eject` [S] · body {model_id:str} → {ok} · errors 409 "local server is not running" (hermes_cli/web_routers/local_models.py:1078) — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `what cannot be done is refused with the words the page shows`
- [x] OPS-180 `POST /api/local-models/activate` [S] · query profile? · body {model_id:str} → {job_id} (hermes_cli/web_routers/local_models.py:1096) — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `what cannot be done is refused with the words the page shows`
- [x] OPS-181 `GET /api/local-models/jobs` [S] → {jobs} (hermes_cli/web_routers/local_models.py:1134) — tests `what cannot be done is refused with the words the page shows`, `a job tells how far it is, pauses while bytes move, and goes on`
- [x] OPS-182 `GET /api/local-models/jobs/{job_id}` [S] → {pause_requested, can_pause, can_resume, percent} · errors 404 "job not found" (hermes_cli/web_routers/local_models.py:1144) — tests `what cannot be done is refused with the words the page shows`, `a job tells how far it is, pauses while bytes move, and goes on`
- [x] OPS-183 `GET /api/local-models/search` [S] · query q, limit=20 → {hits} (hermes_cli/web_routers/local_models.py:1154) — test `the list prices every model for this machine, and Hugging Face is asked once for the same question`
- [x] OPS-184 `GET /api/local-models/search/files` [S] · query repo → {files} (hermes_cli/web_routers/local_models.py:1163) — test `one press leads from nothing to a default model, and a model found on Hugging Face brings its projector along`
- [x] OPS-185 `POST /api/local-models/download-browsed` [S] · query profile? · body {repo:str, paths:list[str]} → {job_id, already_downloaded, model_id} or {job_id, model_id} · errors 422 "no .gguf files given" (hermes_cli/web_routers/local_models.py:1172) — tests `one press leads from nothing to a default model, and a model found on Hugging Face brings its projector along`, `what cannot be done is refused with the words the page shows`
- [x] OPS-186 `POST /api/local-models/sideload` [S] · query profile? · body {path:str} → {ok, model_id, already_present} or {ok, model_id, companions} · errors 422 "Pick a .gguf model file"; 422 "Could not add {}: the dashboard's file limits allow only a symbolic link to it, and creati" (hermes_cli/web_routers/local_models.py:1230) — tests `what cannot be done is refused with the words the page shows`, `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`

#### `hermes_cli/web_routers/mcp.py`

- [x] OPS-187 `GET /api/mcp/servers` [S] · query profile? → {servers} (hermes_cli/web_routers/mcp.py:83)
- [x] OPS-188 `POST /api/mcp/servers` [S] · query profile? · body {name:str, url:?str=None, command:?str=None, args:list[str]=[], env:dict[str, str]={}, auth:?str=None, bearer_token:?SecretStr=None, profile:?str=None} → {name, transport, url, command, args, env, auth, enabled, tools, source, plugin, description} · errors 400; 400 "Server '{}' rejected: suspicious command/args configuration"; 409 "Server '{}' is provided by plugin '{}' and cannot be modified"; 409 "Server '{}' already exists" (hermes_cli/web_routers/mcp.py:101)
- [x] OPS-189 `PUT /api/mcp/servers` [S] · query profile? · body {servers:dict[str, obj]={}, profile:?str=None} → {ok} · errors 400 (hermes_cli/web_routers/mcp.py:157)
- [x] OPS-190 `DELETE /api/mcp/servers/{name:path}` [S] · query profile? → {ok} · errors 404 "Server '{}' not found"; 409 "Server '{}' is provided by plugin '{}' and cannot be modified" (hermes_cli/web_routers/mcp.py:181)
- [x] OPS-191 `POST /api/mcp/servers/{name:path}/test` [S] · query profile?, refresh=False → {ok, error, tools} or {ok, tools, prompts, resources} · errors 404 "Server '{}' not found" (hermes_cli/web_routers/mcp.py:203)
- [x] OPS-192 `POST /api/mcp/servers/{name:path}/auth` [S*] · query profile? → OAuth flow snapshot {flow_id, server_name, status, authorization_url, error, discovery_error?} (tools/mcp/auth/flows.py:185); waits ≤30 s for the URL · errors 400 "stdio servers authenticate via env keys, not OAuth"; 400 "This server uses header/API-key auth, not OAuth"; 429 "Too many MCP OAuth flows are already in progress"; 409 "MCP OAuth for '{}' is already in progress"; 404 "Server '{}' not found"; 400 (hermes_cli/web_routers/mcp.py:239) — test `a page signs in to an MCP server through the browser, once, and only the sign-in it started`
- [x] OPS-193 `GET /api/mcp/servers/{name:path}/auth` [S*] · query profile? → {stored} (hermes_cli/web_routers/mcp.py:307)
- [x] OPS-194 `POST /api/mcp/servers/{name:path}/sign-out` [S*] · query profile? → {ok} (hermes_cli/web_routers/mcp.py:316)
- [x] OPS-195 `GET /api/mcp/oauth/flows/{flow_id}` [S*] · query profile? → {tools} · errors 404 "OAuth flow not found or expired" (hermes_cli/web_routers/mcp.py:339) — test `a page signs in to an MCP server through the browser, once, and only the sign-in it started`
- [x] OPS-196 `DELETE /api/mcp/oauth/flows/{flow_id}` [S*] · query profile? → {ok, status} (hermes_cli/web_routers/mcp.py:351) — test `a page signs in to an MCP server through the browser, once, and only the sign-in it started`
- [x] OPS-197 `GET /api/mcp/oauth/callback/{server_name:path}` [PUB] · query code?, state?, error?, iss? → HTML (hermes_cli/web_routers/mcp.py:365) · port: D21; GET only; every link that does not fit gets the same page (upstream: 409 for a used one); Figma signs in with `hermes mcp login` — tests `a page signs in to an MCP server through the browser, once, and only the sign-in it started`, `the address anyone may come back to tells nothing, repeats nothing and takes only the server that was asked`, `a secret word fits once, for its server, within five minutes`, `a browser comes back from a sign-in to an MCP server without a credential, and gets a page that says nothing`
- [x] OPS-198 `PUT /api/mcp/servers/{name:path}/enabled` [S] · query profile? · body {enabled:bool, profile:?str=None} → {ok, name, enabled} · errors 404; 409; 400 (hermes_cli/web_routers/mcp.py:427)
- [x] OPS-199 `PUT /api/mcp/servers/{name:path}/tools` [S] · query profile? · body {include:?list[str=None, exclude:?list[str=None, profile:?str=None} → {ok, name, tools} · errors 404; 409; 400 (hermes_cli/web_routers/mcp.py:447)
- [x] OPS-200 `GET /api/mcp/catalog` [S] → {entries, diagnostics} (hermes_cli/web_routers/mcp.py:467)
- [x] OPS-201 `POST /api/mcp/catalog/install` [S] → always 410 "The MCP catalog was removed. Add the server with `hermes mcp add <name> --url <url> [--auth oauth]` or POST /api/mcp/servers." · errors 410 "The MCP catalog was removed. Add the server with `hermes mcp add <name> --url <url> [--aut" (hermes_cli/web_routers/mcp.py:473)

#### `hermes_cli/web_routers/memory_pending.py`

- [x] OPS-202 `GET /api/memory/pending` [S] · query profile? → {write_approval, items} (hermes_cli/web_routers/memory_pending.py:131)
- [x] OPS-203 `POST /api/memory/pending/{pending_id}/approve` [S] · query profile? · body {ids:?list[str=None} → {ok, applied, failed, warnings, remaining} (hermes_cli/web_routers/memory_pending.py:151)
- [x] OPS-204 `POST /api/memory/pending/{pending_id}/discard` [S] · query profile? · body {ids:?list[str=None} → {ok, discarded, failed, remaining} (hermes_cli/web_routers/memory_pending.py:187)

#### `hermes_cli/web_routers/memory_providers.py`

- [x] OPS-205 `GET /api/memory/providers/{name}/config` [S] · query surface?, profile? → {name, label, docs_url, fields} or {name, label, fields, setup} (hermes_cli/web_routers/memory_providers.py:524) (test `the memory page lists providers from their manifests, fills the form of one, and chooses it only when it can work`; `surface=declared` is always empty: the plugin protocol has no second panel)
- [x] OPS-206 `POST /api/memory/providers/{name}/setup` [S] · query profile? · body {values:obj={}} → {ok, provider, results, status} (hermes_cli/web_routers/memory_providers.py:545) (test `setup runs the steps a manifest names, and a provider that keeps nothing itself has its values in config.yaml`; Python packages are named and not installed, a plugin brings its own Python)
- [x] OPS-207 `PUT /api/memory/providers/{name}/config` [S] · query surface?, profile? · body {values:obj={}} → {ok} or {ok, active} · errors 503 (hermes_cli/web_routers/memory_providers.py:570) (test `the memory page lists providers from their manifests, fills the form of one, and chooses it only when it can work`)

#### `hermes_cli/web_routers/messaging.py`

- [x] OPS-208 `POST /api/messaging/whatsapp/onboarding/start` [S] · query profile? · body {mode:?str='bot', allowed_users:?str='', profile:?str=None, reset_session:bool=False} → {pairing_id, …} · errors 409 "Another WhatsApp QR setup is still active. Cancel it or wait for it to stop before re-pair" (hermes_cli/web_routers/messaging.py:711) — tests `a WhatsApp account is linked by scanning a code and the setup is saved`, `an account that is linked already is shown, and its keys are put aside before a new one is linked`, `a bridge that fails, is missing or needs its libraries first says what is wrong`
- [x] OPS-209 `GET /api/messaging/whatsapp/onboarding/{pairing_id}` [S] → {pairing_id, …} · errors 410 (hermes_cli/web_routers/messaging.py:762) · port: a setup that ran out of time ends at the next question, or with the server — tests `a WhatsApp account is linked by scanning a code and the setup is saved`, `a bridge that fails, is missing or needs its libraries first says what is wrong`, `a setup nobody finished in ten minutes ends with its bridge`
- [x] OPS-210 `POST /api/messaging/whatsapp/onboarding/{pairing_id}/apply` [S] · query profile? · body {mode:?str=None, allowed_users:?str=None, profile:?str=None} → {ok, platform, needs_restart, …} · errors 409 "WhatsApp setup is not connected yet." (hermes_cli/web_routers/messaging.py:771) — test `a WhatsApp account is linked by scanning a code and the setup is saved`
- [x] OPS-211 `DELETE /api/messaging/whatsapp/onboarding/{pairing_id}` [S] → {ok} (hermes_cli/web_routers/messaging.py:828) — test `an account that is linked already is shown, and its keys are put aside before a new one is linked`
- [x] OPS-212 `POST /api/messaging/telegram/onboarding/start` [S] · body {bot_name:?str=None} → {pairing_id, suggested_username, deep_link, qr_payload, expires_at} · errors 502 (hermes_cli/web_routers/messaging.py:893)
- [x] OPS-213 `GET /api/messaging/telegram/onboarding/{pairing_id}` [S] → {status, bot_username, owner_user_id, expires_at} or {status, expires_at} · errors 502 "Telegram setup service returned an unknown status."; 410; 502; 404 (hermes_cli/web_routers/messaging.py:916)
- [x] OPS-214 `POST /api/messaging/telegram/onboarding/{pairing_id}/apply` [S] · query profile? · body {allowed_user_ids:list[str], profile:?str=None} → {ok, platform, bot_username, needs_restart, …} · errors 400 "Allowed Telegram user IDs must be numeric."; 400 "Add at least one allowed Telegram user ID."; 409 "Telegram setup is not ready yet." (hermes_cli/web_routers/messaging.py:955)
- [x] OPS-215 `DELETE /api/messaging/telegram/onboarding/{pairing_id}` [S] → {ok} (hermes_cli/web_routers/messaging.py:999)
- [x] OPS-216 `GET /api/messaging/platforms` [S] · query profile? → {signature, env_path, gateway_start_command, platforms, available} (hermes_cli/web_routers/messaging.py:1009)
- [x] OPS-217 `GET /api/messaging/platforms/signature` [S] · query profile? → {signature} (hermes_cli/web_routers/messaging.py:1035)
- [x] OPS-218 `POST /api/messaging/catalog/{name}/install` [S] · query profile? · body {profile:?str=None} → {ok, error, install_command} or {ok, plugin_name, platforms, warnings, already_installed} or {ok, plugin_name, platforms, warnings} (hermes_cli/web_routers/messaging.py:1048) — test `a channel of the catalog is installed, switched on and not installed twice`
- [x] OPS-219 `PUT /api/messaging/platforms/{platform_id}` [S] · query profile? · body {enabled:?bool=None, env:dict[str, str]={}, clear_env:list[str]=[], profile:?str=None} → {ok, platform, hot_served, live} · errors 409; 400 "{} is not configurable for {}"; 400 (hermes_cli/web_routers/messaging.py:1103)
- [x] OPS-220 `POST /api/messaging/platforms/{platform_id}/test` [S] · query profile? → {ok, state, message} or {ok, state, message, auth_posture} (hermes_cli/web_routers/messaging.py:1369)

#### `hermes_cli/web_routers/messaging_relay.py`

- [x] OPS-221 `GET /api/messaging/relay` [S] → gateway control-socket `relay-link` answer (503 {code:"gateway_not_answering", message} when silent; hermes_cli/web_routers/messaging_relay.py:20) (hermes_cli/web_routers/messaging_relay.py:45) · port: the gateway of this port does not know the question yet and is asked for two seconds, not fifteen — test `linking an account to the bot of a Team Gateway is asked of the running gateway`
- [x] OPS-222 `POST /api/messaging/relay/{platform}/link` [S] → gateway control-socket `relay-link` answer (503 {code:"gateway_not_answering", message} when silent; hermes_cli/web_routers/messaging_relay.py:20) (hermes_cli/web_routers/messaging_relay.py:51) · port: as OPS-221 — test `linking an account to the bot of a Team Gateway is asked of the running gateway`
- [x] OPS-223 `GET /api/messaging/relay/link/{code}` [S] → gateway control-socket `relay-link` answer (503 {code:"gateway_not_answering", message} when silent; hermes_cli/web_routers/messaging_relay.py:20) (hermes_cli/web_routers/messaging_relay.py:57) · port: as OPS-221 — test `linking an account to the bot of a Team Gateway is asked of the running gateway`
- [x] OPS-224 `DELETE /api/messaging/relay/{platform}/accounts/{platform_user_id}` [S] → gateway control-socket `relay-link` answer (503 {code:"gateway_not_answering", message} when silent; hermes_cli/web_routers/messaging_relay.py:20) (hermes_cli/web_routers/messaging_relay.py:62) · port: as OPS-221 — test `linking an account to the bot of a Team Gateway is asked of the running gateway`

#### `hermes_cli/web_routers/models.py`

- [x] OPS-225 `GET /api/model/info` [PUB] · query profile? → {provider} or {model, provider, auto_context_length, config_context_length, effective_context_length, capabilities} (hermes_cli/web_routers/models.py:127)
- [x] OPS-226 `GET /api/model/options` [S] · query profile?, refresh=False, include_unconfigured=False, explicit_only=False, picker_usage=False, removed_provider? → {providers, provider_removed} or {providers} or {providers, model, provider} or {serving_fallback} · errors 503 "Restart required: {}" (hermes_cli/web_routers/models.py:184)
- [x] OPS-227 `GET /api/model/recommended-default` [S] · query provider='', profile? → {provider, model, free_tier} (hermes_cli/web_routers/models.py:229)
- [x] OPS-228 `GET /api/model/auxiliary` [S] · query profile? → {tasks, main} (hermes_cli/web_routers/models.py:272)
- [x] OPS-229 `GET /api/model/moa` [S] · query profile? → {default_preset, active_preset, presets, …, privacy_filter} (hermes_cli/web_routers/models.py:326)
- [x] OPS-230 `PUT /api/model/moa` [S] · query profile? · body {default_preset:str='default', active_preset:str='', presets:dict[str, MoaPresetPayload]={}, reference_models:list[MoaModelSlot]=[], aggregator:MoaModelSlot=MoaModelSlot(), reference_temperature:?float=None, aggregator_temperature:?float=None, fanout:?str=None, enabled:bool=True, profile:?str=None, reference_timeout:?float=None, degraded_reference_policy:Literal['loud', 'silent']='loud'} → {ok, …} · errors 422 (hermes_cli/web_routers/models.py:357)
- [x] OPS-231 `POST /api/model/set` [S] · query profile? · body {scope:str, provider:str, model:str, task:str='', reasoning_effort:?str=None, base_url:str='', api_key:str='', confirm_expensive_model:bool=False, profile:?str=None} → {ok, scope, provider, model, confirm_required, confirm_message} or {ok, scope, provider, model, base_url, gateway_tools, stale_aux} or {ok, scope, reset} or {ok, scope, tasks, provider, model, reasoning_effort} · errors 400 "scope must be 'main' or 'auxiliary'"; 503 "Restart required: {}" (hermes_cli/web_routers/models.py:431)

#### `hermes_cli/web_routers/oauth.py`

- [x] OPS-232 `GET /api/providers/oauth` [S] · query profile? → {providers} (hermes_cli/web_routers/oauth.py:712) · port: without the card of the Google plan, which this port cannot use
- [x] OPS-233 `DELETE /api/providers/oauth/{provider_id}` [S*] · query profile?, mode?, sub? → {ok, provider, mode, revoked, revoke_error, connections_url, removed_subs} or {ok, provider} · errors 400 "Unknown provider: {}. Available: {}" (hermes_cli/web_routers/oauth.py:784)
- [ ] OPS-234 `POST /api/providers/oauth/{provider_id}/start` [S*] · query profile? · body {account:?str=None} → {session_id, flow, user_code, verification_url, expires_in, poll_interval} · errors 400 "Unknown provider {}"; 400 "Unsupported flow"; 400 "{} uses an external CLI; run `{}` manually"; 500 (hermes_cli/web_routers/oauth.py:858) · port: works for nous, openai-codex and xai-oauth with the client the user registered (`auth.<provider>.client_id`); minimax-oauth and the sign-ins of other command line programs are missing — open: nous, openai-codex, xai-oauth and minimax-oauth start with the client the user registered (`auth.<provider>.client_id`, packages/dashboard/sign_in_tests.blood); the sign-ins of other command line programs are missing
- [x] OPS-235 `POST /api/providers/oauth/{provider_id}/submit` [S*] · query profile? · body {session_id:str, code:str} → PKCE submit outcome (session status; same vocabulary as poll; hermes_cli/web_routers/oauth_pkce.py:230) · errors 400 "submit not supported for {}"; 400 "OAuth session mismatch"; 404 "Session not found or expired"; 400 "Provider mismatch for session"; 400 "OAuth session profile mismatch" (hermes_cli/web_routers/oauth.py:920) · port: no provider of this port asks for a code to be typed back, since the one of upstream that does, the Google plan, must not be used by others; so every provider is refused here — test `ways to sign in that no provider of this port has are refused in upstream's words`
- [x] OPS-236 `GET /api/providers/oauth/{provider_id}/poll/{session_id}` [S] · query profile?, wait=0 → {…, session_id, status, error_message, expires_at, reason, account_email, model, handoff, handoff_status, retryable, retry_after} · errors 404 "Session not found or expired"; 400 "Provider mismatch for session"; 400 "OAuth session profile mismatch" (hermes_cli/web_routers/oauth.py:966)
- [x] OPS-237 `GET /api/providers/oauth/nous/handoff` [S*] · query profile?, since?, wait=0 → {state, account_email, connectors_kind, moved_toolkits, dropped_toolkits, probably_moved, error, retry_after, updated_at} or {state:"idle"}; long-polls until updated_at != since (hermes_cli/web_routers/oauth.py:1012) · port: always idle: signing in to Nous moves no tool accounts here — test `ways to sign in that no provider of this port has are refused in upstream's words`
- [x] OPS-238 `DELETE /api/providers/oauth/sessions/{session_id}` [S*] · query profile? → {ok, message} or {ok, session_id} · errors 400 "OAuth session profile mismatch" (hermes_cli/web_routers/oauth.py:1031)
- [x] OPS-239 `GET /api/providers/oauth/{provider_id}/accounts` [S] · query profile? → {provider, accounts} · errors 400 "{} has no sign-in Hermes can run" (hermes_cli/web_routers/oauth.py:1060) · port: the providers of this port have one account each, so none lists any — test `ways to sign in that no provider of this port has are refused in upstream's words`
- [x] OPS-240 `DELETE /api/providers/oauth/{provider_id}/accounts/{entry_id}` [S*] · query profile? → {ok, provider} · errors 400 "{} has no sign-in Hermes can run"; 404 "No such account" (hermes_cli/web_routers/oauth.py:1073) · port: as OPS-239 — test `ways to sign in that no provider of this port has are refused in upstream's words`

#### `hermes_cli/web_routers/ops.py`

- [x] OPS-241 `GET /api/pairing` [S] · query profile? → {pending, approved} (hermes_cli/web_routers/ops.py:90)
- [x] OPS-242 `POST /api/pairing/approve` [S] · body {platform:str, code:str='', request_id:str='', profile:?str=None} → {ok, user} · errors 404 "Pairing request or code not found or expired for platform '{}'."; 400 "platform and request_id or code are required"; 429 "Platform '{}' is locked out after too many failed approvals."; 409 (hermes_cli/web_routers/ops.py:108)
- [x] OPS-243 `POST /api/pairing/revoke` [S] · body {platform:str, user_id:str, profile:?str=None} → {ok} · errors 404 "User {} not found in approved list for {}."; 400 "platform and user_id are required" (hermes_cli/web_routers/ops.py:140)
- [x] OPS-244 `POST /api/pairing/clear-pending` [S] · query profile? → {ok, cleared} (hermes_cli/web_routers/ops.py:151)
- [x] OPS-245 `GET /api/webhooks` [S] · query profile? → {enabled, base_url, subscriptions} (hermes_cli/web_routers/ops.py:179)
- [x] OPS-246 `POST /api/webhooks/enable` [S] · query profile? → {ok, platform, enabled, needs_restart, …} (hermes_cli/web_routers/ops.py:197)
- [x] OPS-247 `POST /api/webhooks` [S] · query profile? · body {name:str, description:?str=None, events:list[str]=[], prompt:?str=None, script:?str=None, skills:list[str]=[], deliver:str='log', deliver_only:bool=False, deliver_chat_id:?str=None, secret:?str=None, signature:?Literal['generic', 'github', 'gitlab', 'linear'=None} → {name, description, events, deliver, deliver_only, prompt, script, skills, created_at, url, signature, secret_set, enabled} or {secret} · errors 400 "Webhook platform is not enabled. Enable it from the Webhooks page first."; 400 "Invalid name. Use lowercase alphanumeric with hyphens/underscores."; 400 "Direct delivery requires a real target (telegram, discord, …), not 'log'."; 409 (hermes_cli/web_routers/ops.py:228)
- [x] OPS-248 `DELETE /api/webhooks/{name}` [S] · query profile? → {ok} (hermes_cli/web_routers/ops.py:293)
- [x] OPS-249 `PUT /api/webhooks/{name}/enabled` [S] · query profile? · body {enabled:bool} → {ok, name, enabled} (hermes_cli/web_routers/ops.py:309)
- [x] OPS-250 `POST /api/gateway/start` [S] · query profile? → {ok, pid, name} · errors 409 (hermes_cli/web_routers/ops.py:331)
- [x] OPS-251 `POST /api/gateway/stop` [S] · query profile?, interrupt=False → {ok, pid, name} · errors 409 (hermes_cli/web_routers/ops.py:344)
- [x] OPS-252 `GET /api/credentials/pool` [S] · query profile? → {providers} (hermes_cli/web_routers/ops.py:386) · port: keys set as variables come after the stored ones, in the order the port tries them
- [x] OPS-253 `POST /api/credentials/pool` [S] · query profile? · body {provider:str, api_key:str, label:?str=None} → {ok, provider, count} · errors 400 "provider and api_key are required"; 400 (hermes_cli/web_routers/ops.py:415)
- [x] OPS-254 `DELETE /api/credentials/pool/{provider}/{index}` [S] · query profile? → {ok, provider, count, cleaned, hints} · errors 404 "No pool entry at that index"; 400 (hermes_cli/web_routers/ops.py:477) · port: 501 for a row that another program's sign-in put there
- [x] OPS-255 `GET /api/memory` [S] · query profile? → {active, providers, builtin_files, pending_count} (hermes_cli/web_routers/ops.py:537) · port: 501 when a plugin lies in `plugins/memory`
- [x] OPS-256 `PUT /api/memory/provider` [S] · query profile? · body {provider:str} → {ok, active} (hermes_cli/web_routers/ops.py:556) · port: 501 when a plugin lies in `plugins/memory`
- [x] OPS-257 `POST /api/memory/reset` [S] · query profile? · body {target:str='all'} → {ok, deleted} · errors 400 "target must be all, memory, or user"; 500 "Could not delete {}: {}" (hermes_cli/web_routers/ops.py:579)
- [x] OPS-258 `POST /api/ops/doctor` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/ops.py:607)
- [x] OPS-259 `POST /api/ops/security-audit` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/ops.py:613)
- [x] OPS-260 `POST /api/ops/backup` [S] · query profile? · body {output:?str=None, routines_paused:bool=False} → {ok, pid, name} or {archive} · errors 500 "Could not create backup directory: {}" (hermes_cli/web_routers/ops.py:637)
- [x] OPS-261 `GET /api/ops/backup/download` [S] · query archive, profile? → file bytes (hermes_cli/web_routers/ops.py:673)
- [x] OPS-262 `POST /api/ops/import` [S] · query profile? · body {archive:str, force:bool=False, keep_host:bool=False, request_key:?str=None} → {ok, pid, name, action_id} · errors 400 "archive path is required"; 404 "Archive not found: {}" (hermes_cli/web_routers/ops.py:702)
- [x] OPS-263 `POST /api/ops/import-upload` [S] · query profile? · multipart {file, request_key?, force?} → {ok, pid, name, action_id} or {…, archive, uploaded_bytes} · errors 422 "Missing archive file"; 422 "request_key must be text" (hermes_cli/web_routers/ops.py:724) — test `a backup from the person's own machine is checked, kept among the backups and restored once`
- [x] OPS-264 `GET /api/ops/hooks` [S] · query profile? → {hooks, valid_events} (hermes_cli/web_routers/ops.py:769)
- [x] OPS-265 `POST /api/ops/hooks` [S] · query profile? · body {event:str, command:str, matcher:?str=None, timeout:?int=None, approve:bool=True} → {ok, event, command, approved} · errors 400 "Unknown event '{}'. Valid: {}" (hermes_cli/web_routers/ops.py:818)
- [x] OPS-266 `DELETE /api/ops/hooks` [S] · query profile? · body {event:str, command:str} → {ok} · errors 404 "No matching hook found" (hermes_cli/web_routers/ops.py:870)
- [x] OPS-267 `GET /api/ops/checkpoints` [S] · query profile? → {sessions, total_bytes} (hermes_cli/web_routers/ops.py:906)
- [x] OPS-268 `POST /api/ops/checkpoints/prune` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/ops.py:936) — test `a backup from the person's own machine is checked, kept among the backups and restored once`

#### `hermes_cli/web_routers/peer.py`

- [x] OPS-269 `GET|POST|PUT|PATCH|DELETE /api/peer/{path:path}` [PEER] → {error, detail} or stream · errors 401 "A peer pass for this agent is required." (hermes_cli/web_routers/peer.py:285) — tests `a pass of another agent opens what it allows and nothing else, and nothing else opens that route`, `without a provider of passes that route is not there, and each thing that is out of reach has its own answer`, `a pass for files reaches the workspace of a profile and nothing beside it`, `a turn that is streamed comes to the other agent while it is spoken`

#### `hermes_cli/web_routers/profiles.py`

- [x] OPS-270 `GET /api/profiles/sessions` [S] · query limit=20, offset=0, min_messages=0, archived='exclude', order='recent', profile='all', source?, sources?, exclude_sources?, full=False, search?, active_before?, max_messages?, exclude_pinned=False → {sessions, total, profile_totals, limit, offset, errors, storage, …} · errors 400 "archived must be one of: exclude, only, include"; 400 "order must be one of: created, recent" (hermes_cli/web_routers/profiles.py:818)
- [x] OPS-271 `GET /api/profiles/sessions/sidebar` [S] · query recents_profile='all', recents_limit=20, recents_exclude?, cron_limit=50, messaging_limit=100, messaging_exclude? → {recents, cron, messaging, errors, storage} or {recents, cron, messaging, errors, storage, profiles_failed} (hermes_cli/web_routers/profiles.py:995)
- [x] OPS-272 `GET /api/profiles/projects/tree` [S] · query preview_limit=3, session_limit=2000, profile? → {projects, active_id, scoped_session_ids, errors} (hermes_cli/web_routers/profiles.py:1125) — tests `the projects and sessions of each profile reach the page from the program that has them` (the real session package behind the page), `one folder in two profiles is one project, and each conversation says whose it is`
- [x] OPS-273 `POST /api/profiles/sessions/pull-requests` [S] · query profile? · body {ids:list[str]=[]} → {pull_requests, scanned} (hermes_cli/web_routers/profiles.py:1165) — test `the pull request a chat opened is found in what its tools printed, in every profile`
- [x] OPS-274 `GET /api/profiles` [S] → {profiles, unfinished_deletes} (hermes_cli/web_routers/profiles.py:1226)
- [x] OPS-275 `POST /api/profiles` [S] · body {name:str, soul:?str=None, clone_from:?str=None, clone_from_default:bool=False, clone_all:bool=False, clone_channels:bool=False, no_skills:bool=False, description:?str=None, provider:?str=None, model:?str=None, mcp_servers:list[MCPServerCreate]=[], keep_skills:list[str]=[], mirror_credentials:bool=True, share_auth:bool=True, hub_skills:list[str]=[]} → {ok, name, path, model_set, model_error, mcp_written, skills_disabled, hub_installs, soul_set, warnings} (hermes_cli/web_routers/profiles.py:1231) · tests `a new profile gets its MCP servers, only the chosen skills, and installs from the hub`, `a profile made over RPC says what it got, and goes without when the caller declines` (the default plugins are EXT-143; a picked model is written without asking the catalog, so `model_error` stays empty)
- [x] OPS-276 `GET /api/profiles/active` [S] → {active, current} (hermes_cli/web_routers/profiles.py:1278)
- [x] OPS-277 `POST /api/profiles/active` [S] · body {name:str} → {ok, active} (hermes_cli/web_routers/profiles.py:1299)
- [x] OPS-278 `GET /api/profiles/{name}/setup-command` [S] → {command} (hermes_cli/web_routers/profiles.py:1310)
- [x] OPS-279 `POST /api/profiles/{name}/open-terminal` [S] → {ok, command} · errors 400 "No supported terminal emulator found" (hermes_cli/web_routers/profiles.py:1331) — test `a profile's setup opens in the first terminal program this machine has`
- [x] OPS-280 `PATCH /api/profiles/{name}` [S] · body {new_name:str} → {ok, name, display_name, path} or {ok, name, path} (hermes_cli/web_routers/profiles.py:1354)
- [x] OPS-281 `DELETE /api/profiles/{name}` [S] → {ok, path, identity_settled, settlement_pending, retry_command} or {ok, path} (hermes_cli/web_routers/profiles.py:1373)
- [x] OPS-282 `GET /api/profiles/{name}/soul` [S] → {content, exists} (hermes_cli/web_routers/profiles.py:1394)
- [x] OPS-283 `PUT /api/profiles/{name}/soul` [S] · body {content:str} → {ok} · errors 500 "Could not write SOUL.md: {}" (hermes_cli/web_routers/profiles.py:1409)
- [x] OPS-284 `PUT /api/profiles/{name}/description` [S] · body {description:str=''} → {ok, description, description_auto} (hermes_cli/web_routers/profiles.py:1431)
- [x] OPS-285 `PUT /api/profiles/{name}/model` [S] · body {provider:str, model:str} → {ok, provider, model} · errors 400 "provider and model are required" (hermes_cli/web_routers/profiles.py:1445)
- [x] OPS-286 `POST /api/profiles/{name}/describe-auto` [S] · body {overwrite:bool=False} → {ok, reason, description, description_auto} (hermes_cli/web_routers/profiles.py:1461) (test `a model says what a profile is for, and no text of it is no failed request`; the text itself: app/kanban_api_tests.blood)
- [x] OPS-287 `POST /api/profiles/{name}/export` [S] · body {extra_files:dict[str, str]={}, output:str=''} → {ok, archive} · errors 400; 500 "Could not create export directory: {}" (hermes_cli/web_routers/profiles.py:1535)
- [x] OPS-288 `POST /api/profiles/{name}/export/download` [S] · body {extra_files:dict[str, str]={}, output:str=''} → file bytes (hermes_cli/web_routers/profiles.py:1553)
- [x] OPS-289 `POST /api/profiles/import` [S] · body {archive:str, name:?str=None} → {ok, name, path, desktop, left_out} · errors 400 "archive path is required" (hermes_cli/web_routers/profiles.py:1572) · port: archives up to 10 MB
- [x] OPS-290 `GET /api/profiles/{name}/desktop-overlay` [S] → {exists, desktop} (hermes_cli/web_routers/profiles.py:1603)

#### `hermes_cli/web_routers/report_export.py`

- [x] OPS-291 `GET /api/fs/export-report/preflight` [S] · query path, profile?, session_id? → {formats} (hermes_cli/web_routers/report_export.py:109) · Markdown with its pictures; Word and PDF answer `documents_env_missing`, as upstream does where the Python packages of the office skill are not set up; tests in `report_export_tests.blood`
- [x] OPS-292 `POST /api/fs/export-report` [S] · query profile? · body {path:str, content:str, formats:list[str]=['md', 'docx', 'pdf'], session_id:?str=None} → {…, formats} · errors 413 "Content too large"; 409; 400 "Parent directory does not exist"; 422 (hermes_cli/web_routers/report_export.py:136) · Markdown with its pictures; Word and PDF answer `documents_env_missing`, as upstream does where the Python packages of the office skill are not set up; tests in `report_export_tests.blood`

#### `hermes_cli/web_routers/room_link.py`

- [x] OPS-293 `GET|POST|PUT|PATCH|DELETE /api/room-link/{path:path}` [S] → {error} or raw body (hermes_cli/web_routers/room_link.py:85) (test: hermes.server "a room elsewhere reaches a lent bot only signed in, with its grant and on the routes of a room")

#### `hermes_cli/web_routers/sessions.py`

- [x] OPS-294 `GET /api/sessions` [S] · query limit=20, offset=0, min_messages=0, archived='exclude', order='created', source?, sources?, exclude_sources?, cwd_prefix?, full=False, profile? → raw body · errors 400 "archived must be one of: exclude, only, include"; 400 "order must be one of: created, recent"; 503; 500 "Internal server error"; 503 if transient else 500 (hermes_cli/web_routers/sessions.py:379)
- [x] OPS-295 `GET /api/sessions/search` [S] · query q='', limit=20, profile?, source?, sources?, exclude_sources? → {results} (hermes_cli/web_routers/sessions.py:492)
- [x] OPS-296 `POST /api/sessions/bulk-delete` [S] · body {ids:list[str], profile:?str=None} → {ok, deleted, skipped_active} · errors 400 "ids must contain at most 500 entries" (hermes_cli/web_routers/sessions.py:695)
- [x] OPS-297 `POST /api/sessions/import` [S] → {ok, …} · errors 400 "Invalid session import payload" (hermes_cli/web_routers/sessions.py:734)
- [x] OPS-298 `GET /api/sessions/empty/count` [S] · query profile? → {count} (hermes_cli/web_routers/sessions.py:753)
- [x] OPS-299 `DELETE /api/sessions/empty` [S] · query profile? → {ok, deleted} (hermes_cli/web_routers/sessions.py:761)
- [x] OPS-300 `GET /api/sessions/stats` [S] · query profile? → {status, result, consumes_prepared} or {status, result} or {job} or {session_id, admission_id} (hermes_cli/web_routers/sessions.py:787)
- [x] OPS-301 `GET /api/sessions/{session_id}` [S] · query profile? → {continuation_kind, is_active, profile, is_default_profile, is_running, scheduler_owned} or {show_subagents, git_repo_root} or raw body · errors 404 (hermes_cli/web_routers/sessions.py:811)
- [x] OPS-302 `GET /api/sessions/{session_id}/mutation-snapshot` [S] · query profile? → {session_id, exists, runtime_revision, runtime_generation, project_id} (hermes_cli/web_routers/sessions.py:873)
- [x] OPS-303 `GET /api/sessions/{session_id}/latest-descendant` [S] · query profile? → {requested_session_id, session_id, path, changed} · errors 404 (hermes_cli/web_routers/sessions.py:894)
- [x] OPS-304 `GET /api/sessions/{session_id}/messages` [S] · query profile?, limit?, offset=0, order?, include_compacted=False, inline_images=True, tool_preview_chars?, before_cursor?, omit_tool_outputs=False → {session_id, profile, messages, pagination, capabilities} or raw body · errors 400 "order must be one of: oldest, latest"; 404; 400 (hermes_cli/web_routers/sessions.py:1125)
- [x] OPS-305 `GET /api/sessions/{session_id}/timeline` [S] · query profile?, limit=500, after_row_id=0 → {status, result, consumes_prepared} or {status, result} or {job} or {session_id, admission_id} (hermes_cli/web_routers/sessions.py:1219)
- [x] OPS-306 `GET /api/sessions/{session_id}/messages/around` [S] · query row_id, profile?, limit=120, tool_preview_chars? → {status, result, consumes_prepared} or {status, result} or {job} or {session_id, admission_id} · errors 404 "Prompt not found" (hermes_cli/web_routers/sessions.py:1244)
- [x] OPS-307 `GET /api/sessions/{session_id}/messages/{message_id}` [S] · query profile?, inline_images=True → {session_id, profile, message} · errors 404 "Message not found" (hermes_cli/web_routers/sessions.py:1271)
- [x] OPS-308 `DELETE /api/sessions/{session_id}` [S] · query profile?, request_id?, expected_revision?, expected_generation?, keep_pinned=False → {ok, already_absent} or {ok, …} (hermes_cli/web_routers/sessions.py:1308)
- [x] OPS-309 `POST /api/sessions/owner-backfill` [S] · body {profile:?str=None} → {ok, stamped, profile} (hermes_cli/web_routers/sessions.py:1362)
- [x] OPS-310 `PATCH /api/sessions/{session_id}` [S] · body {request_id:?str=None, expected_revision:?int (ge=0), expected_generation:?int (ge=0), title:?str=None, archived:?bool=None, hidden:?bool=None, pinned:?bool=None, unread:?bool=None, project_membership:?ProjectMembershipEdit=None, profile:?str=None} → {ok, …} · errors 400 "invalid_params" (hermes_cli/web_routers/sessions.py:1398)
- [x] OPS-311 `GET /api/sessions/{session_id}/export` [S] · query profile? → stream · errors 404 (hermes_cli/web_routers/sessions.py:1417)
- [x] OPS-312 `POST /api/sessions/prune` [S] · body {older_than_days:?float=90, source:?str=None, profile:?str=None, started_before:?float=None, started_after:?float=None, title_like:?str=None, end_reason:?str=None, cwd_prefix:?str=None, min_messages:?int=None, max_messages:?int=None, model_like:?str=None, provider:?str=None, user_id:?str=None, chat_id:?str=None, chat_type:?str=None, branch_like:?str=None, min_tokens:?int=None, max_tokens:?int=None, min_tool_calls:?int=None, max_tool_calls:?int=None, include_archived:bool=False, dry_run:bool=False} → {ok, removed, matched, skipped_open, oldest_last_active, newest_last_active, oldest_started_at, newest_started_at, sessions} or {ok, removed, skipped_open} (hermes_cli/web_routers/sessions.py:1458) · port: the extra rules of a "destructive" profile are not applied

#### `hermes_cli/web_routers/shared_metrics.py`

- [x] OPS-313 `GET /api/shared-metrics/consent` [S] · query profile? → {…, managed} (hermes_cli/web_routers/shared_metrics.py:35)
- [x] OPS-314 `PUT /api/shared-metrics/consent` [S] · query profile? · body {enabled:bool, send:bool=False} → {…, managed} (hermes_cli/web_routers/shared_metrics.py:40)

#### `hermes_cli/web_routers/skills.py`

- [x] OPS-315 `POST /api/skills/hub/install` [S] · query profile? · body {identifier:str, profile:?str=None} → {ok, pid, name} (hermes_cli/web_routers/skills.py:100)
- [x] OPS-316 `POST /api/skills/hub/uninstall` [S] · query profile? · body {name:str, profile:?str=None} → {ok, pid, name} (hermes_cli/web_routers/skills.py:110)
- [x] OPS-317 `POST /api/skills/hub/update` [S] · query profile? · body {profile:?str=None} → {ok, pid, name} (hermes_cli/web_routers/skills.py:120)
- [x] OPS-318 `GET /api/skills/hub/updates` [S] · query profile? → {updates} (hermes_cli/web_routers/skills.py:142)
- [x] OPS-319 `GET /api/skills/hub/official` [S] · query profile? → {skills} (hermes_cli/web_routers/skills.py:148)
- [x] OPS-320 `GET /api/skills/hub/sources` [S] · query profile? → {sources, index_available, featured, installed} (hermes_cli/web_routers/skills.py:172)
- [x] OPS-321 `GET /api/skills/hub/search` [S] · query q='', source='all', limit=20, profile? → {results, source_counts, timed_out, installed} · errors 400 (hermes_cli/web_routers/skills.py:213)
- [x] OPS-322 `GET /api/skills/hub/preview` [S] · query identifier='', profile? → {name, description, source, identifier, trust_level, repo, tags, skill_md, files} (hermes_cli/web_routers/skills.py:277)
- [x] OPS-323 `GET /api/skills/hub/scan` [S] · query identifier='', profile? → {name, identifier, source, trust_level, verdict, summary, policy:"allow"|"ask"|"block", policy_reason, findings[{severity,category,file,line,description}], severity_counts, tier1} (hermes_cli/web_routers/skills.py:315)
- [x] OPS-324 `GET /api/skills` [S] · query profile? → [{name, description, category, path, locked, enabled, usage, provenance, revoked?}] (hermes_cli/web_routers/skills.py:392)
- [x] OPS-325 `PUT /api/skills/lock` [S] · query profile? · body {name:str, locked:bool, profile:?str=None, path:?str=None} → {ok, name, locked} · errors 404 "Skill '{}' not found."; 500 "Could not {} '{}': skills/.usage.json is damaged or not writable." (hermes_cli/web_routers/skills.py:559)
- [x] OPS-326 `PUT /api/skills/toggle` [S] · query profile? · body {name:str, enabled:bool, profile:?str=None, path:?str=None} → {ok, name, enabled} · errors 404 "Skill '{}' not found."; 409 (hermes_cli/web_routers/skills.py:581)
- [x] OPS-327 `GET /api/skills/content` [S] · query name, profile?, path? → {name, content, path} · errors 404 "Skill '{}' not found."; 404 "Skill '{}' has no SKILL.md."; 500 (hermes_cli/web_routers/skills.py:613)
- [x] OPS-328 `POST /api/skills` [S] · query profile? · body {name:str, content:str, category:?str=None, profile:?str=None} → {success, message, path, skill_md, _change, …, hint} · errors 400 (hermes_cli/web_routers/skills.py:633)
- [x] OPS-329 `PUT /api/skills/content` [S] · query profile? · body {name:str, content:str, profile:?str=None, path:?str=None} → edit result {success, …}; 404/400 on failure · errors status; 404 "Skill '{}' not found." (hermes_cli/web_routers/skills.py:651)

#### `hermes_cli/web_routers/status.py`

- [x] OPS-330 `GET /api/ssh/ownership` [S*] → {ok, sshOwnerNonce, protocolVersion, runtimeIntact} · errors 404 "SSH ownership is not active" (hermes_cli/web_routers/status.py:151) — test `an app that came through SSH finds out which of its starts a server is, and whether its program was replaced`
- [x] OPS-331 `GET /api/health` [PUB] → {ok, version, displayVersion, commit, auth_required} (hermes_cli/web_routers/status.py:161)
- [x] OPS-332 `GET /api/host/identity` [S*] → {ok, protocolVersion, pid, role, servesSpa} (hermes_cli/web_routers/status.py:175)
- [x] OPS-333 `GET /api/health/idle` [S*] → {ok, idle, reason} or {ok, …} (hermes_cli/web_routers/status.py:204)
- [x] OPS-334 `POST /api/health/retirement` [S*] · body {action:"prepare"|"commit"|"cancel", token:str} → {ok, idle, reason} · errors 400 "action must be prepare, commit, or cancel"; 400 "token required"; 400 "JSON body required" (hermes_cli/web_routers/status.py:214) — tests `an app asks its server to end: nothing new begins meanwhile, and it can change its mind until it said yes`, `a word to end is given once and only to an idle server, runs out, and after yes nothing is let in again`
- [x] OPS-335 `GET /api/status` [PUB] · query profile? → {version, release_date, import_keep_host, import_operations, profile_import, config_version, latest_config_version, can_update_hermes, gateway_running, gateway_state, gateway_platforms, gateway_exit_reason, gateway_updated_at, gateway_heartbeat_stale_s, gateway_shared_with, active_agents, gateway_busy, gateway_drainable, restart_drain_timeout, active_sessions, …, nous_session_valid, install_id, config_unset, config_file_tooling, real_browser_profile, real_browser_profile_blocker, fs_rename, fs_rename_pending, session_relay, components, overall, profiles, parked_profiles, isolated_profile, gateway_mode, multiplex_standalone_reason, webapp_state, webapp_url} (hermes_cli/web_routers/status.py:587)
- [x] OPS-336 `GET /api/system/stats` [S] → {…, arch, hostname, python_version, python_impl, hermes_version, cpu_count, memory, psutil, load_avg} (hermes_cli/web_routers/status.py:760)
- [x] OPS-337 `GET /api/curator` [S] · query profile? → {enabled, paused, interval_hours, last_run_at, …} · errors 500 "Curator unavailable: {}" (hermes_cli/web_routers/status.py:820)
- [x] OPS-338 `PUT /api/curator/paused` [S] · query profile? · body {paused:bool} → {ok, paused} (hermes_cli/web_routers/status.py:840)
- [x] OPS-339 `POST /api/curator/run` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/status.py:859)
- [x] OPS-340 `GET /api/learning/graph` [S] · query profile? → {nodes, edges, clusters, memory, stats} · errors 500 "Failed to build learning graph" (hermes_cli/web_routers/status.py:868)
- [x] OPS-341 `GET /api/learning/node` [S] · query id, profile? → {ok, message} (hermes_cli/web_routers/status.py:895)
- [x] OPS-342 `DELETE /api/learning/node` [S] · query profile? · body {id:str, profile:?str=None} → {ok, message} (hermes_cli/web_routers/status.py:902)
- [x] OPS-343 `PUT /api/learning/node` [S] · query profile? · body {id:str, content:str, profile:?str=None} → {ok, message} (hermes_cli/web_routers/status.py:913)
- [ ] OPS-344 `GET /api/portal` [S] · query profile? → {logged_in, portal_url, inference_url, provider, free_tier, account_tier, subscription_url, features} (hermes_cli/web_routers/status.py:924) <!-- void: it shows the account and the subscription at Nous Research, whose billing pages are not part of this port (decision D11) -->
- [x] OPS-345 `POST /api/ops/prompt-size` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/status.py:974)
- [x] OPS-346 `POST /api/ops/dump` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/status.py:979)
- [x] OPS-347 `POST /api/ops/config-migrate` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/status.py:984)
- [x] OPS-348 `POST /api/ops/debug-share` [S] · query profile? · body {nous_consent:bool=False, lines:int=200} → {ok, destination, view_url, upload_id, expires_at, redacted} · errors 400 "Debug share sends full logs privately to the Nous team and requires explicit consent (nous"; 502 "Upload failed: {}" (hermes_cli/web_routers/status.py:989) — works like `hermes debug share`, not like the original: without `yes: true` it only gives back the redacted public summary and its `report_id`, the sha256 of the text, and keeps the text for ten minutes, readable for the user alone. `{"yes":true,"report_id":…}` uploads exactly the kept text to the public paste service and forgets it; a yes without an id, with an unknown one or one that is too old is a 409 that sends nothing and brings a fresh preview. The whole logs never leave, and `nous_consent` alone is a 400, as there is no storage of Nous here. Tests `OPS-348 the page sees what a debug report would make public, and only its yes uploads that` (packages/dashboard/debug_share_tests.blood), `OPS-348 a shown report is kept for its reader alone, can be taken once, and only the newest few stay` (packages/ops/debug_web_tests.blood)
- [x] OPS-349 `GET /api/logs` [S] · query file='agent', lines=100, level?, component?, search?, profile? → {file, lines} · errors 400 "Unknown log file: {}"; 400 "Unknown component: {}. Available: {}" (hermes_cli/web_routers/status.py:1020)

#### `hermes_cli/web_routers/tools.py`

- [x] OPS-350 `GET /api/tools/toolsets` [S] · query profile? → [{name, label, description, platform, platform_label, enabled, available, configured, tools}] (hermes_cli/web_routers/tools.py:250) — plugins: tests `the toolsets of plugins stand on the tools page and are switched there`, `the plugins of another profile are asked with that profile's keys alone, and not again at once`
- [x] OPS-351 `PUT /api/tools/toolsets/{name}` [S] · query profile? · body {enabled:bool, profile:?str=None} → {ok, name, platform, enabled, post_setup_started} (hermes_cli/web_routers/tools.py:300)
- [x] OPS-352 `GET /api/tools/toolsets/{name}/config` [S] · query profile? → {name, has_category, providers, active_provider, stt_auto_provider, selection_keys, active_search_backend, active_extract_backend, search_via_nous, extract_via_nous} (hermes_cli/web_routers/tools.py:369) · port: whether a Nous subscription covers a service is not asked: such rows say "needs_auth"
- [x] OPS-353 `GET /api/tools/toolsets/{name}/models` [S] · query provider?, profile? → {name, has_models, models, current, default} or {name, has_models, provider, plugin, models, current, default} (hermes_cli/web_routers/tools.py:480)
- [x] OPS-354 `PUT /api/tools/toolsets/{name}/model` [S] · query profile? · body {model:str, provider:?str=None, profile:?str=None} → {ok, name, model, plugin} (hermes_cli/web_routers/tools.py:534)
- [x] OPS-355 `PUT /api/tools/toolsets/{name}/provider` [S] · query profile? · body {provider:str, capability:?str=None, profile:?str=None} → {ok, name, provider, written, capability, needs_nous_auth, feature} (hermes_cli/web_routers/tools.py:573)
- [x] OPS-356 `PUT /api/tools/toolsets/{name}/env` [S] · query profile? · body {env:dict[str, str], profile:?str=None} → {ok, name, saved, skipped, is_set} (hermes_cli/web_routers/tools.py:674)
- [x] OPS-357 `POST /api/tools/toolsets/{name}/post-setup` [S] · query profile? · body {key:str, profile:?str=None} → {ok, pid, name} or {key} (hermes_cli/web_routers/tools.py:721) — it starts `hermes tools post-setup KEY` (CLI-470) for the profile; test `the diagnosis, curator and skill buttons run the commands of the same name`
- [x] OPS-358 `GET /api/tools/terminal/backends` [S] · query profile? → {active, backends} (hermes_cli/web_routers/tools.py:745)
- [x] OPS-359 `PUT /api/tools/terminal/backend` [S] · query profile? · body {backend:str, profile:?str=None} → {ok, backend} (hermes_cli/web_routers/tools.py:773)
- [x] OPS-360 `GET /api/tools/browser/real-profile` [S] · query profile? → {supported, platform, detected_default, detected_unsupported_channel, resolved_browser, resolved_profile, pinned_browser, pinned_profile, error, browsers} (hermes_cli/web_routers/tools.py:798) — also names a profile that cannot be read, and says why nothing could be used; a browser that runs on a copy right now is not asked. Test `a picker hears which browsers and profiles there are, which one is used next, and why none is`
- [x] OPS-361 `GET /api/tools/computer-use/status` [S] · query profile? → {platform, platform_supported, installed, version, ready, can_grant, checks, source, error} (hermes_cli/web_routers/tools.py:814) — tests `terminal backend selection persists and permission grants are macOS only` (packages/dashboard), `readiness is the driver's own health where a machine has no switches` (packages/browser)
- [ ] OPS-362 `POST /api/tools/computer-use/permissions/grant` [S] · query profile? → {ok, pid, name} (hermes_cli/web_routers/tools.py:823) — open: off macOS it answers 400 as the original does (test `terminal backend selection persists and permission grants are macOS only`); on a Mac it says "not ported yet"

#### `hermes_cli/web_routers/transfer.py`

- [x] OPS-363 `GET /api/ops/backup/chunk` [S] · query archive, offset=0, length=CHUNK_MAX, profile? → {data, offset, size, done} · errors 400 "offset/length out of range" (hermes_cli/web_routers/transfer.py:88)
- [x] OPS-364 `POST /api/ops/transfer/chunk` [S] · query profile? · body {upload_id?, offset:int, data:base64} → {upload_id, received} · errors 400 "offset must be a non-negative integer"; 413 "Chunk is too large"; 404 "Unknown upload"; 400 "data is not base64"; 400 "A new upload starts at offset 0" (hermes_cli/web_routers/transfer.py:131)
- [x] OPS-365 `POST /api/ops/transfer/restore` [S] · query profile? · body {upload_id, size, request_key?} → {…, archive, keep_host} · errors 404 "Unknown upload"; 409 "The upload holds {} bytes, not {}"; 400 "The upload is not a valid zip file" (hermes_cli/web_routers/transfer.py:162) — tests `an upload that arrived whole is put over the agent, its bots off and its jobs paused`, `a transfer replaces the agent, keeps what its host set up, and its undo puts it back`, `an import that keeps the host touches nothing when it cannot finish what it starts`, `an import that was cut off is undone by its first undo point, with the agents it had brought`
- [x] OPS-366 `POST /api/ops/transfer/pack` [S] · query profile? · body {profiles:[str]} → {archive, size, profiles} · errors 400 "profiles must be a non-empty list of agent names"; 400 (hermes_cli/web_routers/transfer.py:213) (the pack is 0600 and lies only in the backups folder of the home; tests in packages/ops/profile_receive_tests.blood and packages/dashboard/agents_transfer_tests.blood)
- [x] OPS-367 `POST /api/ops/transfer/pack/discard` [S] · query profile? · body {archive} → {ok} · errors 403 "Not a transfer pack" (hermes_cli/web_routers/transfer.py:234)
- [x] OPS-368 `GET /api/ops/transfer/profiles` [S] · query profile? → {names, host} (hermes_cli/web_routers/transfer.py:253)
- [x] OPS-369 `POST /api/ops/transfer/profiles` [S] · query profile? · body {upload_id, size, profiles, request_key?} → {ok, name, action_id, replayed} or {ok, name, action_id} · errors 404 "Unknown upload"; 409 "The upload holds {} bytes, not {}" (hermes_cli/web_routers/transfer.py:297) (the work is done when the answer comes, `status` shows it meanwhile; `..`, links, absolute names, a second folder and a file twice are refused with nothing written, test `nothing of an upload is written outside of the new agent`; the upload is deleted however the run ends)
- [x] OPS-370 `GET /api/ops/transfer/profiles/status` [S] · query action_id, profile? → {name, …, result, lines, line_count} (hermes_cli/web_routers/transfer.py:344) (test `agents go from one machine to another over the routes, once, and can be taken back`)
- [x] OPS-371 `POST /api/ops/transfer/profiles/undo` [S] · query profile? · body {action_id} → {ok, removed, failed, lines} (hermes_cli/web_routers/transfer.py:351) (only the folder this very run made goes, known by a token and its inode; same test)

#### `hermes_cli/web_routers/ui_preferences.py`

- [x] OPS-372 `GET /api/ui-preferences` [S, surface:ui_preferences] → {exists, revision, values, generation} · errors 503 (hermes_cli/web_routers/ui_preferences.py:33) — test `the preferences are a page of the Webapp only, and refusals have upstream's numbers`
- [x] OPS-373 `PATCH /api/ui-preferences` [S, surface:ui_preferences] · body {values:dict[str, ?str]]={}, bases:dict[str, ?str]]={}, seed:bool=False} → {exists, revision, values, generation} · errors 400; 503 (hermes_cli/web_routers/ui_preferences.py:41) — tests `the preferences are a page of the Webapp only, and refusals have upstream's numbers`, `the first word of a page only adds what is missing, and makes no store from nothing`, `two writers keep what the other changed`, `a store that cannot be read is never written over, and a broken one is kept beside the new one`

#### `hermes_cli/web_routers/uploads.py`

- [x] OPS-374 `POST /api/chat/file-upload` [S, surface:browser_files] · multipart {file} → {ok, path, size, staged_upload} · errors 413 "File is too large; cap is {} MiB" (hermes_cli/web_routers/uploads.py:23) — tests `a file for a chat is kept in the profile's own folder under a plain name, whatever the browser calls it`, `files somebody picked arrive at the routes that take them, up to the size each one allows`

#### `hermes_cli/web_routers/webapp.py`

- [x] OPS-375 `WEBSOCKET /api/host-terminal` [WS] (hermes_cli/web_routers/webapp.py:45) — tests `a ticket made for it opens one shell once, and its word brings the same shell back`, `nothing but a ticket with its name opens a shell, and that ticket opens nothing else`, `the server of the app has shells, and a signed-in browser loses its own when it is signed out`, `a shell ends with its profile`
- [x] OPS-376 `POST /api/webapp/window-ticket` [S*, private-webapp] → {ticket} (hermes_cli/web_routers/webapp.py:148) — test `a launch link opens the Webapp once, for a page of its own address, and says nothing else`
- [ ] OPS-377 `POST /api/webapp/experiments/evaluate` [S] · body {experiments:[…]} (only that key) → {variants} · errors 404 "Not Found"; 400 "Invalid experiments"; 400 "Invalid JSON" (hermes_cli/web_routers/webapp.py:272) <!-- void: the makers of the original try out variants of their pages with it, and count the outcome (decision D11); this port has one variant -->
- [x] OPS-378 `POST /api/webapp/socket-ticket` [S] · query socket='', profile?, plugin?, connection_id? → {ticket, ttl_seconds, plugin, connection_id} or {tickets, ttl_seconds} · errors 400 "Plugin and connection scopes are minted one ticket per request" (hermes_cli/web_routers/webapp.py:372) — tests `a ticket of one profile never opens the socket of another, and what it is made for is checked first`, `the ticket of a plugin at a saved gateway opens that plugin there and nothing else`, `nothing but a ticket with its name opens a shell, and that ticket opens nothing else`; a ticket named `gateway` for another profile than the server's own is refused with 409, as one server here has the sessions of one profile
- [x] OPS-379 `POST /webapp/window-session` [PUB, private-webapp] → {detail, reason} or {token} · errors 403 "Webapp window handoff requires a same-origin request"; 403 "Webapp window link expired or was already used; open a new window" (hermes_cli/web_routers/webapp.py:422) — test `a launch link opens the Webapp once, for a page of its own address, and says nothing else`
- [x] OPS-380 `GET /webapp/launch` [PUB, private-webapp] → HTML (hermes_cli/web_routers/webapp.py:520) — tests `a launch link opens the Webapp once, for a page of its own address, and says nothing else`, `signing out every tab ends its sockets, its tickets and its pages, and the next link works`
- [x] OPS-381 `GET /webapp/window` [PUB, private-webapp] → HTML (hermes_cli/web_routers/webapp.py:588) — test `a launch link opens the Webapp once, for a page of its own address, and says nothing else`

#### `hermes_cli/web_routers/webapp_access.py`

- [x] OPS-382 `GET /api/webapp-access/status` [S, surface:web_access] · query profile? → {…, start_progress} (hermes_cli/web_routers/webapp_access.py:173) — in the window's own server and on the Webapp, `start_progress` is the restart a start asked for while it runs; tests `only a program of this account on this computer may change who reaches the Webapp`, `a start writes where the Webapp is and restarts the gateway, a stop only turns it off`
- [x] OPS-383 `POST /api/webapp-access/start` [S, surface:web_access] · query profile? · body {mode:str, public_url:?str=None} → {…, start_progress} (hermes_cli/web_routers/webapp_access.py:199) — `lan` needs an address other devices reach, `public` an https address, both a way to sign in; a profile with a gateway of its own gets a free port once; tests `a start writes where the Webapp is and restarts the gateway, a stop only turns it off`, `a profile with a gateway of its own gets a port nobody else has, once`
- [x] OPS-384 `POST /api/webapp-access/stop` [S, surface:web_access] · query profile? → {…, …} (hermes_cli/web_routers/webapp_access.py:239) — only `webapp.enabled` changes, the address stays for the next start; test `a start writes where the Webapp is and restarts the gateway, a stop only turns it off`
- [x] OPS-385 `POST /api/webapp-access/restart` [S, surface:web_access] · query profile? → {…, …} (hermes_cli/web_routers/webapp_access.py:253) — the same restart without a change of settings, with the same refusals; test `a start writes where the Webapp is and restarts the gateway, a stop only turns it off`

#### `hermes_cli/web_routers/webapp_relay_proxy.py`

- [x] OPS-386 `GET|POST|PUT|PATCH|DELETE /api/relay/{connection_id}/{path:path}` [S] → {error, connection_id, detail, …} or stream · errors 404 "No such connection"; 400 "Not a route this relay carries" (hermes_cli/web_routers/webapp_relay_proxy.py:268) — test `the Webapp keeps the list of gateways, tries one, and carries requests to it without showing what is saved`; an answer is carried whole, up to 128 MB, and not as a stream
- [x] OPS-387 `WEBSOCKET /api/relay/{connection_id}/{path:path}` [WS] (hermes_cli/web_routers/webapp_relay_proxy.py:454) — test `a relayed socket opens with a ticket of its own, carries both ways, and ends when its gateway goes from the list`; the sockets a gateway is known to have, not those of plugins

#### `hermes_cli/dashboard_auth/routes.py`

- [x] OPS-388 `GET /login` [PUB] → HTML (hermes_cli/dashboard_auth/routes.py:332)
- [x] OPS-389 `GET /api/auth/providers` [PUB] → {providers} or {detail} (hermes_cli/dashboard_auth/routes.py:342) — test `an app signs its user in through the browser and gets the tokens once`
- [x] OPS-390 `GET /auth/login` [PUB] · query provider, next='' → redirect · errors 404 "Unknown provider: {}"; 404 "Provider does not support interactive login: {}"; 404 "Provider has no interactive login: {}" (hermes_cli/dashboard_auth/routes.py:362) — tests `a browser is sent to the identity provider and comes back signed in where it wanted to go`, `a provider without a page of its own to sign in on is said so`
- [x] OPS-391 `GET /auth/native/authorize` [PUB] · query provider='', code_challenge='', code_challenge_method='', redirect_uri='', state='' → HTML or redirect · errors 400 "code_challenge_method must be S256"; 400 "code_challenge required"; 404 "Unknown provider: {}"; 400 "Provider does not support native login: {}"; 503 (hermes_cli/dashboard_auth/routes.py:442) — tests `an app signs its user in through the browser and gets the tokens once`, `only an address on this machine in its one spelling gets a code`
- [x] OPS-392 `GET /auth/callback` [PUB] · query code='', state='', error='', error_description='' → redirect · errors 400 "Missing PKCE state cookie"; 400 "Unknown provider in cookie: {}"; 400 "OAuth error from provider: {} ({})"; 400 "OAuth state mismatch (CSRF check failed)"; 400 "Invalid code: {}"; 503 "Provider unreachable: {}" (hermes_cli/dashboard_auth/routes.py:518) — tests `a browser is sent to the identity provider and comes back signed in where it wanted to go`, `a way back that is not the one of this sign-in signs nobody in`
- [x] OPS-393 `POST /auth/password-login` [PUB] · body {provider:str (max_length=128), username:str, password:str, next:str=''} → {ok, next} · errors 429 "Too many login attempts. Try again shortly."; 404 "Unknown provider"; 400 "This native sign-in was started for a different provider; use that provider's form or rest"; 401 "Invalid credentials"; 500 "Provider misconfigured"; 503 "Provider unreachable: {}" (hermes_cli/dashboard_auth/routes.py:630)
- [x] OPS-394 `POST /auth/logout` [PUB] → redirect (hermes_cli/dashboard_auth/routes.py:681)
- [x] OPS-395 `GET /api/auth/me` [SESSION] → {user_id, email, display_name, org_id, provider, expires_at} · errors 401 "Unauthorized" (hermes_cli/dashboard_auth/routes.py:717)
- [x] OPS-396 `POST /api/auth/ws-ticket` [SESSION] → {ticket, ttl_seconds} (hermes_cli/dashboard_auth/routes.py:749)
- [x] OPS-397 `POST /auth/native/token` [PUB] · body {code:str, code_verifier:str} → {access_token, refresh_token, token_type, expires_at, provider, user_id, login_id} · errors 400 "Invalid or expired authorization code." (hermes_cli/dashboard_auth/routes.py:771) — test `an app signs its user in through the browser and gets the tokens once`
- [x] OPS-398 `POST /auth/native/logout` [PUB] · body {login_id:str='', token:str, access_token:str=''} → {revoked} (hermes_cli/dashboard_auth/routes.py:795) · port: the sign-ins of apps at the Webapp are in a list of their own — tests `an app signs its user in through the browser and gets the tokens once`, `behind sign-in a browser's login hangs on the Webapp's token, and the sign-in of an app on itself`
- [x] OPS-399 `POST /auth/native/refresh` [PUB] · body {refresh_token:str, provider:str=''} → {error, detail} or {access_token, refresh_token, token_type, expires_at, provider, user_id, login_id} · errors 400 "refresh_token required"; 503 "Auth provider {} unreachable" (hermes_cli/dashboard_auth/routes.py:813) — test `an app signs its user in through the browser and gets the tokens once`

#### `hermes_cli/web_server_dashboard.py`

- [x] OPS-400 `GET /{full_path:path}` [PUB] → {error} (hermes_cli/web_server_dashboard.py:177) — `hermes serve` answers 404 "Headless backend (hermes serve): web UI disabled". Test `the files of a built dashboard come packed and are kept, its page is not, and a missing file is no page` (packages/server/bundle_tests.blood)
- [x] OPS-401 `GET /assets/{filename}.css` [PUB] → {error} or file bytes or raw body (hermes_cli/web_server_dashboard.py:273) — with and without `X-Forwarded-Prefix`, a missing file is `{"error":"not found"}`. Same test as OPS-400
- [x] OPS-402 `GET /{full_path:path}` [PUB] → {detail} or file bytes or {error} (hermes_cli/web_server_dashboard.py:313) — the page is never kept by a browser, a missing asset and a path out of the folder are 404. Same test as OPS-400; an unknown `/api/…` is no page: packages/server/panel_tests.blood

#### Routes registered without a decorator

- [x] OPS-403 `POST /api/chat/image-upload` [S] · body {data_url, filename?} or multipart file (route class override) → stored image; over-limit 413 (hermes_cli/web_routers/files.py:782, hermes_cli/web_models.py:118) — test `a picture or a clip for a chat is known by its bytes or its ending and lands among the profile's pictures`
- [x] OPS-404 `POST /api/chat/media-upload` [S] · multipart or data-URL media upload for chat (hermes_cli/web_routers/files.py:831) — test `a picture or a clip for a chat is known by its bytes or its ending and lands among the profile's pictures`
- [x] OPS-405 `POST /api/skills/hub/review` and `POST /api/skills/hub/confirm` [S] answer through `missing_extension` (feature not installed) (hermes_cli/web_routers/skills.py:34-35) — test `the listener owns unknown paths and must attest the gate`
- [ ] OPS-406 `GET|POST|PUT|PATCH|DELETE|OPTIONS|HEAD /api/plugins/{name}/{path}` [S] → the enabled plugin's own API; disabled/unknown plugin 404 `{"detail":"Plugin not found"}` only after auth passed; secondary-profile plugins are forwarded to that profile's host (hermes_cli/web_server_dashboard.py:1320,1471; hermes_cli/web_server.py:532-559) — open: the API of an enabled plugin answers below `/api/plugins/<name>/`, after the sign-in and for the methods it names (test `the dashboard asks a plugin only for somebody it knows, on its own pages`, packages/server/plugin_pages_tests.blood). Different: an unknown plugin is `{"detail":"Not Found"}`, and the plugins of another profile are not forwarded to that profile's host: 404, they answer in the dashboard of that profile

### 3.2 Dashboard authentication and request boundary

#### Surfaces and gate decision
- [ ] OPS-407 Four surfaces `serve`, `dashboard`, `gateway`, `webapp` with per-surface policy flags serves_spa, html_token, host_terminal, launch_link, gateway_ticket, own_origin_cookie_writes, web_access, browser_files, desktop_plugins, ui_preferences, client_direct_voice, gateway_connections; unset surface reads `gateway` when a gateway runner is attached else `dashboard` (hermes_cli/web_server_surface.py:61-97) — open: `serve`, `dashboard` and `webapp` differ as they should, also with the Webapp inside a gateway, which is the surface `webapp`. In the original `gateway` is the private listener for native clients, which also serves pages with a token in them; here that door carries sessions only, so there is no such surface and none of its flags
- [x] OPS-408 Gate (`auth_required`) engages when the bind host is not in {localhost, 127.0.0.1, ::1} (RFC1918/CGNAT/link-local count as public) or when the configured public URL has a non-loopback hostname (hermes_cli/web_server_boundary.py:216-226; hermes_cli/web_server.py:397-408)
- [x] OPS-409 Exception: loopback bind + `HERMES_DESKTOP=1` + (`HERMES_DASHBOARD_SESSION_TOKEN` or SSH session token or owner nonce) does not let `dashboard.public_url` engage the gate (hermes_cli/web_server_boundary.py:230-249) — test `a server an app started ends with the app, and one reached through SSH when nobody comes`
- [x] OPS-410 `--insecure` is accepted and ignored; on a non-loopback bind it logs "--insecure no longer bypasses dashboard authentication…" (hermes_cli/web_server.py:1166-1173)
- [x] OPS-411 Gate engaged with no registered provider refuses to start with the multi-line "Refusing to bind dashboard to {host} — … but no auth providers are registered." message listing password / OAuth / session-token fixes; exit code is the fatal-config code, or 1 when a sign-in plugin failed to load (retryable) (hermes_cli/web_server.py:1014-1130,1175-1186; hermes_cli/web_server_boundary.py:45-62) · port: no sign-in comes from a plugin that could fail to load, so the refusal is always final — tests `a server its settings keep from starting ends with 78, so that no supervisor tries again`, `a refusal to start names what asked for a sign-in and how to get rid of it`
- [x] OPS-412 When an admitted provider can admit more than one account, startup warns that every account acts as the one owner (hermes_cli/dashboard_auth/single_owner.py:13-27; hermes_cli/web_server.py:1192-1195) — test `a server of somebody else's that decides who signs in is warned about`

#### Signing in through an identity provider: what to register
This port has no client of its own anywhere. Whoever wants the button registers one:
- Any OpenID Connect server (`self-hosted`): a client for the authorization code flow with PKCE (S256), redirect address `<dashboard.public_url>/auth/callback`, scopes `openid profile email`, and a refresh token if people should stay signed in. Then set `dashboard.oauth.self_hosted.issuer` and `.client_id`, or `HERMES_DASHBOARD_OIDC_ISSUER` and `HERMES_DASHBOARD_OIDC_CLIENT_ID`; a client with a secret puts it in `.client_secret`. Everybody that client lets in acts as the owner.
- Nous Portal (`nous`): an agent client of the user's own Portal account (its id starts with `agent:`), in `dashboard.oauth.client_id` or `HERMES_DASHBOARD_OAUTH_CLIENT_ID`.

#### Credentials on loopback
- [x] OPS-413 Session token: `HERMES_DASHBOARD_SESSION_TOKEN` (literal, or `file:<path>` read utf-8-sig and stripped), else `token_urlsafe(32)` per process; unreadable/empty token file exits with "HERMES_DASHBOARD_SESSION_TOKEN names an unreadable/empty token file (<path>)" (hermes_cli/web_server_session_token.py:16-38)
- [x] OPS-414 Token accepted from header `X-Hermes-Session-Token` or `Authorization: Bearer`, constant-time compare against the current browser credential or the provisioned token (hermes_cli/web_server.py:320-332; hermes_cli/web_server_boundary.py:64-84) — test `on this machine the token works in its own header and as a bearer`
- [x] OPS-415 `?token=` accepted only for `/api/files/download`; path-bound file tickets also admit (hermes_cli/web_server.py:341-350) — test `a file is sent to who may read it, and a ticket opens that file only`
- [x] OPS-416 Every `/api/*` path not in the public list and not `/api/mcp/oauth/callback/*` answers 401 `{"detail":"Unauthorized"}` without a credential (hermes_cli/web_server.py:576-595) — test `no route answers without a credential`
- [x] OPS-417 Public API paths are exactly /api/health, /api/status, /api/config/defaults, /api/config/schema, /api/model/info, /api/dashboard/themes, /api/dashboard/plugins, /api/cron/fire (exact match, no prefixes) (hermes_cli/dashboard_auth/public_paths.py:10-27) — the same seven by their exact route, beside `/api/auth/providers` and the way back of an MCP sign-in; `/api/cron/fire` asks for one, since its caller, the hosted scheduler, has no place here (D11). Tests `exactly these routes answer without a credential`, `no route answers without a credential`

#### Request boundary (all modes)
- [x] OPS-418 Host header must match: exact bound host, loopback aliases when bound to loopback (or with a loopback companion socket), a configured public hostname, or anything when bound 0.0.0.0/::; else 400 "Invalid Host header. Dashboard requests must use the bound hostname or the configured public hostname." (hermes_cli/web_server.py:500-521; hermes_cli/web_server_boundary.py:127-190)
- [x] OPS-419 Host parsing fails closed on `://`, quotes, whitespace, `/?#@`, unbracketed multi-colon, non-numeric port, bad IPv6 brackets (hermes_cli/web_server_boundary.py:127-152)
- [x] OPS-420 CORS allows only trusted loopback origins (same port as bound, the configured loopback public origin, or `HERMES_DESKTOP_DEV_SERVER`), all methods and headers; preflight answered before auth (hermes_cli/web_server.py:692-712; hermes_cli/web_server_boundary.py:360-375) — test `only the server's own pages read its answers, and a browser may ask first without a credential`
- [x] OPS-421 "Direct local" = loopback socket peer + exactly one loopback Host + none of forwarded, x-forwarded-{for,host,proto,port,server,prefix}, x-real-ip, cf-connecting-ip, cf-ray, true-client-ip, via; only such callers see issuer ids / gateway diagnostics (hermes_cli/web_server_boundary.py:192-215; hermes_cli/web_routers/status_public.py) — test `the status names the listener only to a program next to it, and the gateway's words only to who is known`
- [x] OPS-422 JSON/text responses >= 1024 bytes are gzip level 5 when negotiated; excludes Range, attachments, Accept-Ranges media, event-stream, compressed types (hermes_cli/web_server.py:420-470) — tests `small answers, downloads, media, pieces and streams are not packed`, `a browser gets the same answer packed, and the plain one when it wants that`
- [x] OPS-423 Public auth request bodies are capped at 64 KiB → 413 `{"detail":"Request body too large"}` (hermes_cli/dashboard_auth/body_limit.py:12-51)
- [x] OPS-424 Chat upload bodies are capped before parsing: file = webapp attachment max + 64 KiB framing; image 25 MiB raw; media 64 MiB raw (base64-inflated +64 KiB) (hermes_cli/web_upload_limit.py:22-34) — test `files somebody picked arrive at the routes that take them, up to the size each one allows`
- [x] OPS-425 `?profile=` authenticated requests wait for that profile's secret-source pull before the handler runs (hermes_cli/web_server.py:479-497) — test `a request for another profile waits for the keys in that profile's vault, and never gets those of this server`

#### Gated mode
- [x] OPS-426 Order: peer-pass (only for /api/peer/) → native-HTTP ticket → registered token routes → cookie/bearer gate → host check (hermes_cli/web_server.py:599-615) — tests `a pass of another agent opens what it allows and nothing else, and nothing else opens that route`, `another hermes tells of a new plugin with the token of this server, and that opens one route`, `behind the sign-in only what a browser needs for signing in comes without one`
- [x] OPS-427 Gate-public: exact /auth/{login,callback,password-login,logout}, /auth/native/{authorize,token,refresh,logout}, /login, /api/auth/providers, /webapp/gateway-connections/oauth/callback, /favicon.ico, /apple-touch-icon.png, /notification-worker.js; prefixes /api/mcp/oauth/callback/, /assets/, /dashboard-plugins/, /ds-assets/, /fonts/, /fonts-terminal/ (hermes_cli/dashboard_auth/middleware.py:42-58) — also the way back of a sign-in to a saved gateway: it leads to 127.0.0.1, where the browser may have no cookie of this Webapp, and its word is known to one waiting sign-in and fits once; test `behind the sign-in only what a browser needs for signing in comes without one`
- [x] OPS-428 Unauthenticated /api/* → 401 `{"error":"unauthenticated"|"session_expired","detail":"Unauthorized","reason":…,"login_url":…}`; other paths → 302 `/login?next=<urlencoded path?query>`; `next` never points at /login, /auth/, /api/auth/ or /api (hermes_cli/dashboard_auth/middleware.py:100-160; hermes_cli/dashboard_auth/request_utils.py:19-130)
- [x] OPS-429 Auto-SSO: an HTML load with exactly one interactive non-password provider 302s to `/auth/login?provider=…` once, guarded by a 60 s `hermes_sso_attempt` cookie (hermes_cli/dashboard_auth/middleware.py:163-190) — test `a browser is sent to the identity provider and comes back signed in where it wanted to go`
- [x] OPS-430 Bearer access tokens are verified with the provider stack (no cookie, no server refresh); on the Webapp surface a browser-login token is not accepted as bearer (only native-app-issued, deployment token, Portal machine pass) (hermes_cli/dashboard_auth/middleware.py:200-235) · port: without the Webapp — tests `an app signs its user in through the browser and gets the tokens once`, `a token counts only with the right signature, for this client, from this issuer and in its time`
- [x] OPS-431 `X-Hermes-Session-Token` is consulted only with no bearer and no session cookie, and only the `session-token` provider verifies it (hermes_cli/dashboard_auth/middleware.py:238-262) — test `the token of a deployment opens a dashboard with a sign-in to programs, and nothing else does`
- [x] OPS-432 Expired access cookie with a refresh cookie is rotated transparently and both cookies re-set; refresh rejected → 401 `session_expired` and cookies cleared; provider unreachable → 503 `{"detail":"Auth provider '<name>' unreachable"}` with cookies kept (hermes_cli/dashboard_auth/middleware.py:300-435) — test `many requests with one old sign-in renew it once, and a provider that does not answer signs nobody out`
- [x] OPS-433 Concurrent refreshes of one refresh token are single-flighted; success replayed 30 s, failure 5 s, max 256 entries; no success cache when the provider has refresh_reuse_detection=False (hermes_cli/dashboard_auth/refresh_singleflight.py:28-138) · port: both providers notice a token that is used twice — test `many requests with one old sign-in renew it once, and a provider that does not answer signs nobody out`
- [x] OPS-434 Cookie writes from another page get 403: own-origin surfaces (dashboard, webapp) require the listener's origin ("Cookie-authenticated writes must come from the … own origin…"); others reject Sec-Fetch-Site same-site/cross-site; the same applies to GET /api/git/review/{list,diff,rev-parse} and /api/memory/providers/* (hermes_cli/dashboard_auth/middleware.py:75-98,365-385) — tests `a read that runs git or asks a memory provider is not started by another page either`, `what works by a cookie is only taken from the dashboard's own page`, `no route takes a write that comes from another page`
- [x] OPS-435 Cookies: hermes_session_at (Max-Age = token TTL), hermes_session_rt (30 d), hermes_session_provider (30 d), hermes_session_pkce (10 min, SameSite=None over HTTPS), hermes_sso_attempt (60 s), hermes_webapp_signin (30 d); HttpOnly, SameSite=Lax, Path=prefix or /; over HTTPS `__Host-` (no prefix) or `__Secure-` (prefix) name; gateway Webapp suffixes `_<gateway>` (hermes_cli/dashboard_auth/cookies.py:20-140) · port: without the cookies of the Webapp — tests `a browser is sent to the identity provider and comes back signed in where it wanted to go`, `over https only the cookie name of this very place counts, and signing out ends every name`
- [x] OPS-436 Over HTTPS only the expected prefixed cookie name is read; clearing deletes all three variants (hermes_cli/dashboard_auth/cookies.py:150-200) — test `over https only the cookie name of this very place counts, and signing out ends every name`
- [x] OPS-437 PKCE cookie value is unpadded base64url JSON with sorted keys, compact separators; legacy flat forms also parse (hermes_cli/dashboard_auth/cookies.py:110-260) — test `the cookie of a sign-in on its way is JSON in order, and the older spellings are read`
- [x] OPS-438 `X-Forwarded-Prefix` is normalised (max 256, reject quotes <> whitespace backslash) and applied to login URLs, redirects and cookie Path; rejected values warn once (hermes_cli/dashboard_auth/prefix.py:21-80)
- [x] OPS-439 Public URL resolution: env `HERMES_DASHBOARD_PUBLIC_URL` (blank = unset) then `dashboard.public_url`; malformed warns and is ignored; used verbatim for OAuth redirect_uri and Host/Origin trust; gateway Webapp uses `webapp.public_url` instead (hermes_cli/dashboard_auth/prefix.py:84-137; hermes_cli/web_server.py:1143-1150) · port: without the Webapp — tests `a public address without its scheme is passed over and said so`, `a browser is sent to the identity provider and comes back signed in where it wanted to go`
- [x] OPS-440 Webapp sign-in binding: cookie = hex HMAC-SHA256("webapp-sign-in") keyed with the browser session token; mismatch = signed out; rotating the token (`hermes webapp --sign-out`) signs out every tab, closes its sockets with 4401 and ends its tickets; native sign-in token record at webapp/native-sign-in-tokens.json (hermes_cli/webapp_sign_in.py:53-60; hermes_cli/web_session_sockets.py:63) — tests `behind sign-in a browser's login hangs on the Webapp's token, and the sign-in of an app on itself`, `signing out every tab ends its sockets, its tickets and its pages, and the next link works`

#### Login flows
- [x] OPS-441 `GET /login` is a server-rendered page (no SPA, no token) listing providers: buttons for OAuth, a username/password form for password providers (hermes_cli/dashboard_auth/login_page.py; hermes_cli/dashboard_auth/routes.py:332)
- [x] OPS-442 `GET /auth/login` unknown/non-interactive provider → 404 "Unknown provider: '<p>'" / "Provider does not support interactive login" (hermes_cli/dashboard_auth/routes.py:362-440) — test `a provider without a page of its own to sign in on is said so`
- [x] OPS-443 `GET /auth/callback` errors: 400 "Missing PKCE state cookie", "Unknown provider in cookie", "OAuth error from provider: {error} ({desc})", "OAuth state mismatch (CSRF check failed)", "Invalid code: …", 503 "Provider unreachable: …"; a repeat of a completed callback within 120 s (max 1024) lands again instead of failing (hermes_cli/dashboard_auth/routes.py:518-628; hermes_cli/dashboard_auth/completed_callbacks.py:23-61) — tests `a browser is sent to the identity provider and comes back signed in where it wanted to go`, `a way back that is not the one of this sign-in signs nobody in`
- [x] OPS-444 Password login: 10 attempts per client IP per window (max 4096 buckets) → 429 "Too many login attempts. Try again shortly."; wrong user or password → 401 "Invalid credentials" (no username oracle); client IP never read from X-Forwarded-For directly (hermes_cli/dashboard_auth/routes.py:568-680; hermes_cli/dashboard_auth/request_utils.py:22-31) · **open: the limit counts all sign-ins together, because the listener does not tell a handler who asks** · port: an address that cannot be told shares one count with the others like it
- [x] OPS-445 Native-app flow (RFC 8252): code_challenge_method must be S256; redirect_uri must be canonical http loopback IP literal without fragment/userinfo; pending 600 s, code 120 s, 256 entries, 8 per IP; `POST /auth/native/token` redeems code+verifier → tokens, else 400 "Invalid or expired authorization code." (hermes_cli/dashboard_auth/routes.py:442-517,771-849; hermes_cli/dashboard_auth/native_flow.py:28-169) — tests `an app signs its user in through the browser and gets the tokens once`, `only an address on this machine in its one spelling gets a code`
- [x] OPS-446 `POST /auth/logout` best-effort revokes refresh and access session on every provider, clears cookies, 302 → {prefix}/login (hermes_cli/dashboard_auth/routes.py:681-716)
- [x] OPS-447 `POST /api/auth/ws-ticket` mints a single-use `token_urlsafe(32)` ticket, TTL 30 s, bound to user+provider → {ticket, ttl_seconds} (hermes_cli/dashboard_auth/ws_tickets.py:20-70; hermes_cli/dashboard_auth/routes.py:749)
- [x] OPS-448 Audit log `$HERMES_HOME/logs/dashboard-auth.log`: one JSON object per line, token-like fields stripped, fields capped at 256 chars + "...[truncated]", rotation 5 MiB × 3 (hermes_cli/dashboard_auth/audit.py:18-118)
- [x] OPS-449 Token-route seam: only exact registered paths accept machine bearer tokens; unrecognised → 401 `{"error":"unauthenticated"}`, provider unreachable → 503 (hermes_cli/dashboard_auth/token_auth.py:22-94) — test `a token a plugin knows opens the route for programs alone, its pass the one for agents, and a silent plugin ends nothing`
- [x] OPS-450 Peer pass: `/api/peer/*` opens only with a pass minted for this agent; no provider support → 404 {"error":"peer_access_unavailable"}; otherwise 401 "A peer pass for this agent is required."; peer access contract version 2 (hermes_cli/dashboard_auth/peer_pass.py:28-82) — tests `without a provider of passes that route is not there, and each thing that is out of reach has its own answer`, `a pass of another agent opens what it allows and nothing else, and nothing else opens that route`
- [x] OPS-451 Native local clients authenticate HTTP with one-use header `X-Hermes-Gateway-Ticket`; bad → 401, wrong profile → 403 {"detail":"profile_scope_mismatch"} (hermes_cli/dashboard_auth/native_http.py:15-317) — tests `a pass carries one request of a program on this machine, and no page can use one`, `a pass is for its own profile, which a request without a name means too`, `the socket of a plugin opens with a pass, and no other socket does`; a program gets its pass over the Webapp's control route
- [x] OPS-452 Cross-process plugin activation POST accepts the backend process credential only (hermes_cli/dashboard_auth/plugin_activation.py:10-20) — test `another hermes tells of a new plugin with the token of this server, and that opens one route`

#### Bundled auth providers
- [x] OPS-453 Provider contract: name, display_name, capability flags supports_password/token/peer_pass/session, interactive_login, refresh_reuse_detection, single_account; start_login, complete_login, verify_session, refresh_session, revoke_session(_access), complete_password_login, verify_token, verify_peer_pass (hermes_cli/dashboard_auth/base.py:110-217) · port: a plugin names its providers in `register` and answers `dashboard_auth` in its own process (docs/plugins.md, "Signing in to the dashboard"); the first plugin keeps a name two ask for, `issued_to_native_app` is not asked — tests `a provider of a plugin signs people in like one of this server, and only for what it says it can do`, `a token a plugin knows opens the route for programs alone, its pass the one for agents, and a silent plugin ends nothing`, `a plugin offers ways to sign in, and only its answer lets somebody in`, `a plugin's own process signs people in to the dashboard, and one that hangs signs nobody in`
- [x] OPS-454 `basic` provider: config `dashboard.basic_auth.{username,password_hash,password,…}`, HMAC-signed session tokens; env overrides (plugins/dashboard_auth/basic/__init__.py)
- [x] OPS-455 `self_hosted` OIDC provider: issuer/client id from `dashboard.oauth`, PKCE, JWKS verification (plugins/dashboard_auth/self_hosted/__init__.py) · port: ES512 is refused, its curve is not there — tests `the identity providers come from the settings, the environment first, and none has a client of its own`, `a token counts only with the right signature, for this client, from this issuer and in its time`, `what an identity provider says about itself is taken only from its own address`, `a client with a secret shows it the way the provider asks for it`
- [x] OPS-456 `nous` provider: Portal OAuth; client id from env `HERMES_DASHBOARD_OAUTH_CLIENT_ID` or `dashboard.oauth.client_id`, portal URL `HERMES_DASHBOARD_PORTAL_URL`; a skip reason is reported in the refusal message (plugins/dashboard_auth/nous/__init__.py) · port: the client id is the user's own, none is built in (see above: what to register) — tests `the identity providers come from the settings, the environment first, and none has a client of its own`, `a token of the Portal needs the right agent, the dashboard's scope and a contract this version knows`
- [x] OPS-457 `session_token` provider: verifies the deployment `HERMES_DASHBOARD_SESSION_TOKEN` as bearer and `/api/ws?token=` (plugins/dashboard_auth/session_token/__init__.py) — tests `the token of a deployment opens a dashboard with a sign-in to programs, and nothing else does`, `a token this deployment was given counts for others too, unless the settings say no`
- [x] OPS-458 `drain` provider: token-only credential for the NAS drain route (plugins/dashboard_auth/drain/__init__.py) — tests `the key of a hosting service opens the drain route and nothing else, and nothing else opens that route`, `a key that is easy to guess counts as none`

### 3.3 WebSockets
- [x] OPS-459 Upgrade checks mirror HTTP: Host and Origin (non-http(s) origins such as file://, app://, null pass), loopback bind admits only loopback peers; close codes 4401 bad credential, 4403 host/origin, 4408 peer, 4404 chat disabled (hermes_cli/web_server_chat.py:140-206,462-495; hermes_cli/web_server_boundary.py:253-420) · port: every refusal comes before the socket opens, so a client sees HTTP 403, as it does from upstream; the chat cannot be turned off there either — tests `a server for this machine opens its sockets to callers on this machine only`, `a turn runs over the socket, and strangers and foreign pages do not get one`
- [x] OPS-460 Loopback auth: `?token=` (Webapp surface: one-use socket ticket); gated: `?ticket=` (30 s, single use), `?internal=` (process-lifetime, server-spawned children only) or `?token=` = provider access token; the loopback session token is refused in gated mode (hermes_cli/web_server_chat.py:206-441) · port: no process this server starts dials it, so no `internal` credential exists and one is refused; the tickets of the Webapp surface are WEB rows — test `where people sign in a socket takes a ticket once or the token of a sign-in, never the token of this machine`
- [x] OPS-461 Socket-named tickets (gateway, host-terminal, speak-stream, transcribe-stream, relay, plugin) open only that socket; host-terminal, relay, plugin open only with their own ticket; batch max 64 names, body 8 KiB (hermes_cli/web_session_sockets.py:44-63) — tests `a relayed socket opens with a ticket of its own, carries both ways, and ends when its gateway goes from the list`, `a ticket of one profile never opens the socket of another, and what it is made for is checked first`, `nothing but a ticket with its name opens a shell, and that ticket opens nothing else`
- [x] OPS-462 Subprotocol tickets: `hermes-gateway-v1` + `hermes-gateway-ticket.<t>`, `hermes-plugin-v1` + `hermes-plugin-ticket.<t>`; more than one ticket protocol or missing base is invalid (hermes_cli/web_server_boundary.py:267-300) — tests `where people sign in a socket takes a ticket once or the token of a sign-in, never the token of this machine`, `the socket of a plugin opens with the one ticket made for it, in the list of protocols`
- [x] OPS-463 Keepalive: loopback binds never ping; other binds use `dashboard.ws_ping_interval` / `ws_ping_timeout` (default 20 s, dead peer detected within 100 s, 2 strikes); a stalled write aborts after 60 s (hermes_cli/web_server_keepalive.py:62-246) — tests `a client that answers no ping is let go, one that misses the first is not`, `a page that stops reading is dropped, and the server stays free for the others`
- [x] OPS-464 `/api/console`: client frames {type:ping|input|command(line/command)|confirm(command)|cancel}; server frames pong, output{id,stream}, clear, complete{id?,status,command,prompt}, error; prompt "hermes> "; command timeout 60 s, output cap 50000 chars, one command at a time ("A console command is already running."), 4 executor threads (hermes_cli/web_routers/chat_ws.py:122-464) — tests `the console of the page runs the chosen commands, asks before it changes something and never a shell`, `a console line is one of upstream's commands or is refused with its words`, `what a command says is cut at fifty thousand letters, and one that takes too long is named`
- [x] OPS-465 `/api/pty`: binary terminal stream; client resize escape `ESC[RESIZE:<cols>;<rows>]` consumed server-side; query resume, cwd, profile, channel (^[A-Za-z0-9._-]{1,128}$), fresh, attach; server may first send {"type":"resume","id":…}; child EOF closes 4410; stalled input closes 1013 "PTY input stalled" (hermes_cli/web_routers/chat_ws.py:420-672; hermes_cli/web_server_chat.py:46,62) — tests `a terminal of the page runs the chat, takes what is typed and the size of the window, and ends with its socket`, `a terminal and a console open only for the own page with the key, and a program that is not there says so`, `only a whole message sets the size of the window`
- [x] OPS-466 PTY keep-alive registry: detached sessions kept 30 min, max 16, 1 MiB replay buffer replayed on reattach with the same `attach` token (halved when a replay times out) (hermes_cli/web_server_chat.py:62-64; hermes_cli/pty_session.py:28-45) — tests `a terminal whose page comes back shows what it missed, has one viewer, and ends with the server`, `sixteen terminals are kept, the longest unseen goes first, and a megabyte of each is shown again`
- [x] OPS-467 `/api/ws` JSON-RPC sidecar (methods owned by the tui_gateway area); `/api/pub?channel=` fans each text frame to `/api/events?channel=` subscribers; bad channel closes 4400 (hermes_cli/web_routers/chat_ws.py:670-804) — tests `what is told to a channel goes to all who listen to it, in order and to nobody else`, `a channel has a plain name, and who does not read is let go`, `a turn runs over the socket, and strangers and foreign pages do not get one`
- [x] OPS-468 Standalone serve/dashboard relays `/api/ws` to a running gateway; close 4513 gateway unavailable, 4514 gateway lost; older clients get approval/clarify prompts translated (ids `relay-prompt-*`) (hermes_cli/web_server_session_relay.py:31-40; hermes_cli/web_server_session_relay_prompts.py:30-40) — a real run with a gateway, a dashboard beside it and two pages proves the relay, both ends and the closes; the translation for older clients in `a request in an old shape is brought into today's, and every other frame stays as it came`, `an old client is asked with the request it knows, and its answer reaches the gateway once` and the three tests after them (packages/dashboard/old_wire_tests.blood)
- [x] OPS-469 `/api/host-terminal`: owner-bound host shells; control frames prefixed "\0HERMES_TERMINAL_META:" + JSON {shell,terminalId,cwd,reconnected,retentionSeconds,truncated} / {terminalId,closed:true}; retention 900 s, max 16 shells, input queue 64 frames or 1 MiB; 4403 "host terminal requires an authenticated or loopback listener" (hermes_cli/web_host_terminal_sessions.py:31-46,280-296; hermes_cli/web_routers/webapp.py:45-60) — tests `a ticket made for it opens one shell once, and its word brings the same shell back`, `a shell belongs to who started it, and sixteen are the most`, `nothing but a ticket with its name opens a shell, and that ticket opens nothing else`, `a long text that is pasted into a shell arrives whole`; what is typed waits from 1 MiB on, however many frames it came in
- [x] OPS-470 `/api/audio/transcribe-stream`: client {"sample_rate":8000-48000}, binary s16le mono PCM, {"eos":true}; server {"type":"partial","text"}, {"type":"final","transcript","provider"}, {"type":"error","message"} ("no live STT for the configured provider"); query profile, purpose=conversation|dictation, mode=preview (hermes_cli/web_routers/audio.py:584-678) — tests `somebody speaks and listens over a socket of his own, with the profile he names`, `dictation: sound in, words out while the user speaks, all of them at the end`
- [x] OPS-471 `/api/audio/speak-stream`: client {"text"}, {"done":true}, {"stop":true}; server {"type":"start","sample_rate","channels"}, binary PCM, {"type":"end"}, or {"type":"fallback"} (hermes_cli/web_routers/audio.py:680-863) — tests `somebody speaks and listens over a socket of his own, with the profile he names`, `a reply is spoken sentence by sentence while it is written`
- [x] OPS-472 `/api/display/ws?display_ticket=`: raw RFB bridged to the profile's 0600 unix socket; input passes only for the lease holder; close 4000 control-taken, 4001 desktop gone, 4401 bad ticket, 4403 not allowed, 1003 protocol (hermes_cli/web_routers/display.py:36-276) (packages/server/screen_view.blood: `a sign-in leads to a ticket and the ticket to the picture, once and for nobody else`)

### 3.4 Server lifecycle, profile scoping, static assets, files

The Webapp of a gateway (`webapp.enabled: true`) is the surface `webapp` of `packages/server` as one more job of the gateway process:

1. `Porch.open` takes `webapp.host` and `webapp.port` while the gateway starts, before it says that it is ready. Who connects already waits.
2. Without `webapp.enabled` nothing is opened, no host is started and no file is written.
3. A port somebody has, an unusable setting or an address nobody could sign in to is logged and told by `hermes webapp --status`. The gateway goes on without a Webapp.
4. It answers once the session host of the gateway's own profile is there, with the same sessions as the door of the gateway. `Porch.serve` runs inside that host; when the host is made anew, the port is taken again.
5. Other profiles are reached as from any dashboard: over the gateway that has their sessions.
6. It ends with the gateway: no new turns while the others finish, then the sockets close, then the port is free for the next gateway.
7. `webapp/gateway.json` of the home says `starting`, `serving`, `unavailable` or `off` with the reason, and whose process it is. `webapp/server.json` is the same note `hermes webapp` leaves.
8. `hermes webapp` beside it asks it for a link and says that the gateway serves it. A new `--host` or `--port` is saved and needs `hermes gateway restart`.
9. The window turns it on and off over `/api/webapp-access/…`, only from a program of this account on this machine.
10. `webapp.isolate_listener` (a process of its own for the listener) is not ported and is refused by name.

- [x] OPS-473 `hermes serve` (headless) and `hermes dashboard` flags: --port (9119, 0=auto), --host (127.0.0.1), --insecure (no-op), --skip-build, --isolated, --open-profile (hidden), --stop, --status; serve adds --no-open (hidden), --ssh-session-token-file PATH, --ssh-owner-nonce NONCE; dashboard adds --no-open, --external-supervisor (hidden), --tui (ignored) (hermes_cli/subcommands/dashboard.py:36-140) — real run of every flag; `--open-profile` of another profile says where its pages are
- [x] OPS-474 Deprecation line on a tty stderr after ready (not for --isolated or HERMES_DESKTOP): the two "`hermes dashboard`/`serve` is deprecated" texts (hermes_cli/subcommands/dashboard.py:21-33) — test `a person at a terminal learns that a command is on its way out, a program does not`
- [ ] OPS-475 `dashboard register [--name --redirect-uri --portal-url]` creates a Portal OAuth client and writes HERMES_DASHBOARD_OAUTH_CLIENT_ID to .env (hermes_cli/dashboard_register.py; hermes_cli/subcommands/dashboard.py:141-160) <!-- void: it registers a sign-in client with the account service of Nous Research; here the user puts a client id of their own in the settings (decision D12), and the command says so -->
- [x] OPS-476 `dashboard password [--username (default configured or admin)] [--password-stdin]` stores a hash in dashboard.basic_auth and creates the signing secret; password never on argv (hermes_cli/dashboard_password.py; hermes_cli/subcommands/dashboard.py:161-175) — tests `a password is kept as a hash with a signing secret, and its first line is all of it`, `without a usable password nothing is written`
- [x] OPS-477 `--stop` / `--status` find servers by scanning process command lines for `hermes dashboard|serve` and SIGTERM them (hermes_cli/dashboard_procs.py; hermes_cli/main_dashboard.py) · port: services of systemd/launchd are not looked up
- [x] OPS-478 Ready sentinel written to fd 1: headless prints `HERMES_BACKEND_READY port=N` then `HERMES_DASHBOARD_READY port=N`, dashboard only the latter; `HERMES_DESKTOP_READY_FILE` also written (hermes_cli/web_server.py:1480-1500; hermes_cli/web_server_lifecycle.py) — test `the command serves until the session host closes and says where`, `the dashboard opens its page in the browser, and nobody else on the machine reads the link`
- [x] OPS-479 Port in use prints `BACKEND_PORT_IN_USE port=N` and exits 75; if the holder is this home's gateway the message says so instead of retrying (hermes_cli/web_server_lifecycle.py:441-442; hermes_cli/web_server_port_holder.py) — test `the command serves until the session host closes and says where`
- [x] OPS-480 Parent watchdog: HERMES_PARENT_PID / _NONCE / _START_MARKER, poll HERMES_SERVE_WATCHDOG_POLL_S, exit ceiling 10 s (hermes_cli/web_server_lifecycle.py:300-420) — tests `the parent is gone when its process is, or is another one by now, and in doubt it is there`, `a server an app started ends with the app, and one reached through SSH when nobody comes`, `a server whose end hangs is gone after ten seconds, and one across SSH is asked for a sign of life each minute`
- [x] OPS-481 X-Forwarded-For/Proto trusted only from 127.0.0.1/::1 by default (hermes_cli/web_server_lifecycle.py:541)
- [x] OPS-482 SSH-isolated backends (--ssh-session-token-file) exit after 900 s with no client; tunnel ping 60 s/600 s; retire when the Desktop's backend.lock.json no longer names them (poll 15 s) (hermes_cli/web_server_idle_exit.py:34-38; hermes_cli/web_server_owner_exit.py:24) — tests `without a client an app's server ends after its time, never during a turn`, `a server is replaced only by a whole lock that names another start, twice and between turns`, `a server whose end hangs is gone after ten seconds, and one across SSH is asked for a sign of life each minute`, `a client that answers no ping is let go, one that misses the first is not`
- [x] OPS-483 `/api/health/retirement` prepare/commit/cancel freezes admission then lets a Desktop stop a pooled serve child only when process, session, delegation, cron and human-input ledgers are idle; unreadable = not idle (hermes_cli/web_routers/status.py:204-240; hermes_cli/web_server_idle_proof.py) · port: this server runs no cron jobs of its own, so there is no cron ledger to read — test `turns, questions, subagents and what cannot be read keep a server from being idle`
- [x] OPS-484 Desktop-owned serve runs a 60 s cron ticker unless a live gateway owns cron for this home ("Desktop cron scheduler waiting: …") (hermes_cli/web_server.py:86-188) — test `a ticker that yields leaves the jobs to another process, and takes them up when that is gone`; in a real run `hermes serve`, started as an app does it over SSH, ran a job that was due, and beside a gateway left it to that
- [x] OPS-485 Each minute an in-process request to /api/sessions?limit=1 feeds dashboard health; health window 300 s (hermes_cli/web_server.py:618-763) — test `the status tells failed requests and unreadable sessions, and says no more than that` · port: asked when somebody wants the status, at most once a minute, and `unknown` before the first conversation
- [ ] OPS-486 Event-loop stall > 5 s logs "event loop stalled %.1fs" (hermes_cli/web_server.py:1540-1548) (open: the server has no event loop that could stall: requests run on workers of their own)
- [x] OPS-487 `GATEWAY_HEALTH_URL` probes a remote gateway with `GATEWAY_HEALTH_TIMEOUT` (default 1 s, clamped to max 1 s) (hermes_cli/web_server.py:764-788) — test `a gateway in another container is asked for its health, with the key where one is needed, and for a second at most`
- [x] OPS-488 Gateway restart from the dashboard has a 10 s cooldown; concurrent callers reuse the running action (hermes_cli/web_server.py:813-865) — test `pages that ask again while the gateway restarts do not restart it again`
- [x] OPS-489 Background actions run `hermes <args>` subprocesses logging to $HERMES_HOME/logs/<name>.log, status via /api/actions/{name}/status (log tail ≤256 KiB); update log lines `=== hermes-update started|completed <32hex> ===` (hermes_cli/web_server_gateway.py:332-600; hermes_cli/web_routers/actions.py:68-75,763) — tests `of a long log a page gets the last 256 KiB, from the start of a line`, `a command a page starts runs for its profile, without this profile's keys, and is told about by name`, `a page's update says under its name that it is done, and nothing of the kind when it failed or has no such name`
- [x] OPS-490 Action children get HERMES_ACTION_ID and HERMES_NONINTERACTIVE (hermes_cli/web_server_gateway.py) — tests `a command a page starts knows its number and that nobody answers it`, `a command a page starts runs for its profile, without this profile's keys, and is told about by name`
- [x] OPS-491 `?profile=<name>` scopes config, env, secrets, sessions, cron etc. to that profile home; unknown profile errors (hermes_cli/web_server_profiles.py) — tests `a profile in the address gets its own settings, keys, chats, skills and jobs, and an unknown one an error`, `settings, models and profiles are read and changed`
- [x] OPS-492 SPA mount: `HERMES_WEB_DIST` or packaged web_dist; hashed assets `Cache-Control: public, max-age=31536000, immutable`, HTML `no-store, no-cache, must-revalidate`; .br/.gz siblings negotiated; missing assets/ fonts/ return 404 not index.html; headless returns 404 JSON (hermes_cli/web_server_dashboard.py:97-320; hermes_cli/web_server_static_assets.py:32-116) — test `the files of a built dashboard come packed and are kept, its page is not, and a missing file is no page`
- [x] OPS-493 `html_token` surfaces inject the session token into HTML; others serve a token-free bootstrap; private launch prints a one-use link (window ticket 30 s, launch ticket 60 s, max 128) (hermes_cli/web_server_dashboard.py:150-320; hermes_cli/web_routers/webapp.py:29-36,422-590) — tests `the built page comes with a policy for its own scripts, and without the token`, `a launch link opens the Webapp once, for a page of its own address, and says nothing else`, `the Webapp runs where the settings say, and the command beside it opens it, shows it and signs out`
- [x] OPS-494 Themes: built-ins plus $HERMES_HOME/dashboard-themes/*.yaml; layout variants standard|cockpit|tiled; asset keys bg,hero,logo,crest,sidebar,header; component buckets card,header,footer,sidebar,tab,progress,badge,backdrop,page; custom CSS ≤32 KiB; active theme config `dashboard.theme`, font `dashboard.font` (hermes_cli/web_server_dashboard.py:380-620) — tests `themes list the built-in ones and the user's own, and choices are kept`, `a theme may choose its layout, its pictures and its parts from fixed names, and 32768 characters of its own style`
- [ ] OPS-495 Dashboard plugins: manifest discovery in plugin dirs (project plugins only with HERMES_ENABLE_PROJECT_PLUGINS), assets served under /dashboard-plugins/ with traversal blocked, backend router mounted at /api/plugins/<name>/; hub cache 5 s; secondary-profile plugins run in their own host (4 threads, 60 s request timeout) (hermes_cli/web_server_dashboard.py:830-1544; hermes_cli/web_server_plugin_profiles.py:39-58) — open: pages, their files and the backend of a plugin written for this program are there and tested (packages/dashboard/plugin_pages_tests.blood, packages/server/plugin_pages_tests.blood). A plugin of the original whose backend is a Python router cannot be loaded, and the plugins of another profile answer only in the dashboard of that profile
- [x] OPS-496 Config web schema: every DEFAULT_CONFIG key typed boolean|number|list|object|string plus virtual fields, with options; locked (managed) keys reported (hermes_cli/web_server_config.py:317-360) · port: what this home adds and what is locked goes only to a caller the server knows; the route itself stays open. Voices of plugins, other context engines and plugin terminals are not in the lists, as there are none — test `the settings page learns what can be chosen, what this home adds to it and what is locked`
- [x] OPS-497 `/api/env/reveal` limited to 5 per 30 s window (hermes_cli/web_routers/config_env.py:59-60)
- [x] OPS-498 Managed files root: HERMES_DASHBOARD_FILES_ROOT, hosted /opt/data, else unrestricted local; containment checked after symlink resolution (≤40 hops); credential dirs and the backend_migration stores are hidden/refused (hermes_cli/web_server_files.py:22-23; hermes_cli/web_routers/files.py:120-200) · port: without a root of its own the home of the user is it (D23) — tests `the file and git routes stay inside the files root`, `file reads require an authorized root and reject aliases of credentials`, `sign-ins that were moved behind a link stay hidden where they really are`
- [x] OPS-499 File limits: managed file 100 MiB; fs text source 64 MiB, preview 8 MiB, write 8 MiB; media 25 MiB; remote media proxy 20 s, 3 redirects, allow-listed image hosts (hermes_cli/web_server.py:789-793; hermes_cli/web_routers/files.py:83,241-246,643-700) — tests `a file is read up to the limit of its route, and one that is larger is refused whole`, `a picture is fetched from the hosts of generators only, and every redirect is looked at`
- [x] OPS-500 File tickets: download TTL 60 s with 3 redemptions, stream TTL 3600 s, max 1024, bound to exact route+query, GET/HEAD only (hermes_cli/web_server_file_tickets.py:39-50) — tests `a ticket for a download lasts a minute and three uses, one for a player an hour, and old ones make room`, `a file is sent to who may read it, and a ticket opens that file only`
- [x] OPS-501 Audio transcription upload ≤25 MiB; session import ≤25 MiB; bulk delete ≤500 ids (hermes_cli/web_routers/audio.py:54; hermes_cli/web_routers/sessions.py:74,695) — tests `an uploaded recording: what is refused, what is understood, and that no file stays`, `a selection of more than five hundred chats and an import past its size are refused whole`
- [x] OPS-502 Git rail shells out to `git`/`gh` with 30 s timeouts; untracked scan cap 500 files/1 MiB per file; commit context diff 120000 chars; trunk branches main|master (hermes_cli/web_git.py:29-38) — tests `git gets half a minute, new files are counted up to five hundred of a mebibyte, and a draft sees 120000 characters`, `git status, worktrees, branches and base branches of a clone`
- [x] OPS-503 Relay proxy `/api/relay/{id}/{path}`: never forwards cookies/own credentials/forwarding headers; upstream 401 → 409 `relay_reconnect`; header X-Hermes-Relay-Refusal; rejects dot segments; frame cap 384 MiB (hermes_cli/web_routers/webapp_relay_proxy.py:45-260) — tests `a relayed request carries the saved credential and nothing of this server, and what comes back stays content`, `a path that leads somewhere else once it is read is not carried, and a redirect stays below its relay`
- [x] OPS-504 Peer proxy forwards only listed (method,path) with permission agents:message|agents:control|agents:files, body ≤10 MB, adds API_SERVER_KEY and X-Hermes-Peer-Principal; messaging passes reach only the Bot Chat (hermes_cli/web_routers/peer.py:40-101,253) — tests `a pass of another agent opens what it allows and nothing else, and nothing else opens that route`, `without a provider of passes that route is not there, and each thing that is out of reach has its own answer`
- [x] OPS-505 RoomLink proxy requires header X-Hermes-Room-Grant, forwards only content-type, idempotency-key, user-agent; connect 10 s, read/write 60 s (hermes_cli/web_routers/room_link.py:26-28) (test: hermes.server "a room elsewhere reaches a lent bot only signed in, with its grant and on the routes of a room")
- [x] OPS-506 Web Access routes work only for native Desktop on the same machine; start/stop write `webapp:` config and restart the gateway, followed up to 90 s (hermes_cli/web_routers/webapp_access.py:35-46; hermes_cli/webapp_access.py) — a browser, a proxy, a tunnel and another server of this machine are each refused (test `only a program of this account on this computer may change who reaches the Webapp`), a restart is followed for 90 s and its failure shown with the reason
- [x] OPS-507 `hermes webapp [--host (saved webapp.host, default 127.0.0.1)] [--port (webapp.port, default 9120)] [--no-open] [--force-build] [--skip-build] [--build-only|--status|--sign-out]` plus `register` and `password` subcommands (hermes_cli/subcommands/webapp.py:27-121; hermes_cli/webapp.py) — a real run in a browser proves the words, the pages, sign-in and ends; the pages ship with Hermes, so `--build-only` says they are ready and `--force-build` that they cannot be rebuilt, as the sealed desktop app of the original does: test `the command keeps the place, asks the running one, and signs everybody out` (packages/server/webapp_tests.blood)

### 3.5 Gateway CLI and service management

#### Verbs and flags
- [x] OPS-508 `gateway run [-v|-vv] [-q] [--listen HOST:PORT] [--replace] [--force] [--no-supervise]` runs in the foreground; hidden `--platform`, `--external-supervisor`, `--idle-exit`, `--sessions-only` (hermes_cli/subcommands/gateway.py:40-130; hermes_cli/gateway_runtime_start.py:128-130) — every flag works (OPS-516, OPS-571, GWY-033), `--listen` in a run of the whole program (hermes-611b13ad)
- [x] OPS-509 `gateway start [--system] [--all] [--force]`, `stop [--system] [--all] [-y|--yes|--interrupt]`, `restart [--system] [--all] [--force] [-y|--interrupt] [--detach]`, `status [--system]` (hermes_cli/subcommands/gateway.py:200-245) — tests `a person installs, starts, looks at, stops and takes away the service`, `all means the one gateway of the host, and stop ends the separate ones too`, `a restart lets the work end, waits for the next gateway and names what it finds`, `foreground stop is consumed before restart and targets the original PID and start tick`
- [x] OPS-510 `gateway install [--force] [--system] [--run-as-user U] [--force-unit-path] [--no-start-now] [--no-start-on-login]`, `uninstall [--system]` (hermes_cli/subcommands/gateway.py:245-270) — tests `a person installs, starts, looks at, stops and takes away the service`, `a unit that is out of date is written anew, one of the original or of another home is not`, `a service of the system needs root and an account, and both scopes at once are pointed out`; `systemctl` and `loginctl` are stand-ins there, so that a real systemd takes the unit is not shown
- [x] OPS-511 `gateway list` (profiles and their status), `setup` (platform wizard), `migrate-legacy [--dry-run] [-y]` (hermes_cli/subcommands/gateway.py:279-291) — tests `a profile the host serves is parked, served again and restarted by the host`, `units of an older release are found in both places and taken away, somebody else's are not`, `an installer's question is asked once, and the setup offers what is missing`
- [x] OPS-512 `gateway migrate [--multiplex] [--dry-run] [-y] [--backends [--apply|--restore|--status]] [--json]` (hermes_cli/subcommands/gateway.py:293-318) — `--multiplex`, `--dry-run`, `-y` and `--backends [--json]` work (OPS-543, OPS-546); `--apply`, `--restore`, `--status` and `--detach` as in OPS-547
- [x] OPS-513 `gateway ensure|attach [--timeout 60] [--json] [--no-replace | --start | --recover]`, `service-status [--json]`, `tickets [--json|--probe|--serve]` (hermes_cli/subcommands/gateway.py:140-200) — tests `an absent gateway is started once with the words of its home, and one that dies says why`, `attach gives one ticket for the socket, and a refusal is one line`, `tickets are handed out line by line, each request gets one answer, and none goes to the wrong profile`, `the state of the login service is one line for programs, and an answer nobody gave is an error`. `attach` ends with `session_authority_unavailable` at a gateway of this port: it does not open the session socket in its own process yet
- [ ] OPS-514 `gateway enroll [--token] [--connector-url] [--gateway-id (default gw-<hostname>)] [--wake-url]` writes relay credentials to .env; refused on managed installs (hermes_cli/subcommands/gateway.py:319-340; hermes_cli/gateway_enroll.py) <!-- void: it signs the machine up with the connector service of Nous Research, which is not part of this port (decision D11); the command says so -->
- [x] OPS-515 `hermes proxy start [--provider nous|xai] [--host 127.0.0.1] [--port 8645]`, `proxy status`, `proxy providers` (hermes_cli/subcommands/gateway.py:348-366; proxy implementation belongs to the provider area) — tests `the proxy says who is logged in, wants a login, a free port and a key only its owner can read` and those of packages/llm/provider_proxy_tests.blood

#### Process rules
- [x] OPS-516 Run guard: a supervised service already running refuses a shell `gateway run` ("A gateway is already running under … for this profile.") unless --force; a running unsupervised PID refuses with "To replace it from here: `hermes gateway run --replace`." (hermes_cli/gateway.py:4160-4220) — tests `a gateway that a service runs is noticed, one that only is installed is not` (packages/ops), run with the built program: a second full gateway is refused
- [x] OPS-517 Root inside the official container is refused unless HERMES_ALLOW_ROOT_GATEWAY=1 (hermes_cli/gateway.py:4225-4240) — test `the official image does not run its gateway as root unless somebody says so`
- [x] OPS-518 Start banner box "☤ Hermes Gateway Starting... / Messaging platforms + cron scheduler / Press Ctrl+C to stop" (hermes_cli/gateway.py:4412-4417) — run with the built program: every gateway scenario begins with the box
- [x] OPS-519 Exit codes: 75 = restart me (service restart), 78 = fatal config, do not restart (gateway/restart.py:13-18) — tests `a gateway whose account another one has ends with the code after which no service starts it again`, `restart waits for running work, says so now and then, and answers the chat from the next process` (packages/gateway); run with the built program: it ends with 75 after `/restart`
- [x] OPS-520 Drain settings: agent.restart_drain_timeout=0 (env HERMES_RESTART_DRAIN_TIMEOUT), agent.cron_drain_timeout=30 (HERMES_CRON_DRAIN_TIMEOUT), agent.restart_after_turn_timeout=1800 (HERMES_RESTART_AFTER_TURN_TIMEOUT), gateway.signal_interrupt_grace_timeout=1, post-interrupt grace 5 s (hermes_cli/config_defaults.py:93,99,105,2017; gateway/restart.py:48-60) — tests `running turns get the drain time, and a second stop ends the wait`, `jobs and API runs get half a minute at the end of the process, what the settings say, or what the chats get`, `a turn that hears no interruption holds the end up for a second and is taken up again`, `restart waits for running work, says so now and then, and answers the chat from the next process` (packages/gateway)
- [x] OPS-521 Crash-loop guard: HERMES_GATEWAY_MAX_STARTS within HERMES_GATEWAY_START_WINDOW_S (hermes_cli/gateway.py) — test `more starts than allowed in the window wait longer each time, up to five minutes`
- [x] OPS-522 Loop liveness states alive|wedged|unknown, stale after 90 s; a wedged gateway is force-stopped without graceful drain ("event loop is unresponsive — skipping graceful drain…") (hermes_cli/gateway.py:354-362,3552) — test `a gateway whose loop is dead is not waited for, and no other one is called dead`; the end comes from `systemctl kill`, this program sends no signal itself
- [x] OPS-523 Orphan reaping waits 30 s polling 0.2 s; restart watcher gives up after 120 s on Windows but waits indefinitely on POSIX for the old PID to exit (hermes_cli/gateway.py:1011,1815-1816; hermes_cli/gateway_restart_watcher.py) — no scan for orphans: a process this program did not start gets no signal here. The next gateway waits for the one before it (tests `the successor gets the same arguments and environment and knows whom to wait for` (packages/gateway), `a restart lets the work end, waits for the next gateway and names what it finds`)
- [x] OPS-524 Restart watcher respawns with a clean environment so one profile's .env tokens never leak into a sibling (hermes_cli/gateway_restart_env.py) — test `an absent gateway is started once with the words of its home, and one that dies says why`: a started gateway gets the environment without what belongs to the caller or to another profile
- [x] OPS-525 Stop/restart with turns in flight asks for confirmation unless -y/--interrupt (hermes_cli/gateway_lifecycle_guards.py:26; hermes_cli/subcommands/gateway.py:211,228) (audit: -y ignored with active turns; only --interrupt tested) — tests `a profile the host serves is parked, served again and restarted by the host`, `a restart lets the work end, waits for the next gateway and names what it finds`
- [x] OPS-526 Lifecycle verbs refuse a service definition that pins another HERMES_HOME: "Refusing to remove {}: it runs HERMES_HOME=…, but this process has HERMES_HOME=…" (hermes_cli/gateway_lifecycle_guards.py; hermes_cli/gateway.py:3469-3480) (audit: refusal omits HERMES_HOME paths; message not tested) — test `a unit that is out of date is written anew, one of the original or of another home is not`
- [x] OPS-527 `restart` under an external supervisor signals and waits (verify 15 s) instead of running a second foreground gateway (hermes_cli/gateway_supervised_restart.py:22-214) — test `a gateway with a supervisor of its own goes back to it, and nothing is started in its place`
- [x] OPS-528 Start failures a build always repeats are recorded in <home>/logs/gateway-start-refusal.json so waiting clients stop (hermes_cli/gateway_start_refusal.py) — test `a gateway that cannot start leaves word for who asked`
- [x] OPS-529 Runtime state files: <home>/gateway.pid, gateway.lock (0600), gateway_state.json (served_profiles, code identity), control socket (gateway/status.py:42-46,310; hermes_cli/gateway_runtime_discovery.py:106-150) — tests `a second gateway cannot overwrite the running owner's pid or release its lock`, `the launch gateway's status file names the channels of every profile, and forgets those of one that left`, `programs of this user reach the socket in the home, over a leftover file, and it is gone with the gateway` (packages/gateway)
- [x] OPS-530 Status distinguishes incompatible runtime: "… but cannot serve this Hermes (…)" + "It was started by another Hermes version; TUI, Desktop and chat cannot attach to it." (hermes_cli/gateway_status_notes.py:47-64) — test `status says when the running gateway is of another release`; only another `runtime_protocol` counts

#### ensure / attach / tickets (machine interface)
- [x] OPS-531 `ensure` prints one compact sorted-key JSON line {state, endpoint, reason_code, detail, client_code_sha}; states ready|starting|absent|draining|incompatible|inaccessible|conflict (hermes_cli/gateway_runtime_cli.py:20-45; hermes_cli/gateway_runtime.py:46-56) — tests `an absent gateway is started once with the words of its home, and one that dies says why`, `what a gateway says of itself is checked before a client believes it`
- [x] OPS-532 ensure/attach exit codes: 0 ready; 2 invalid invocation; 3 incompatible; 4 authorization/profile_mismatch/gateway_elevated/gateway_other_session; 5 deadline/starting/absent; 6 draining; 7 inaccessible/conflict (hermes_cli/gateway_runtime_cli.py:14-20) — tests `attach gives one ticket for the socket, and a refusal is one line`, `a client is told which place is not safe and how to mend it`, `an absent gateway is started once with the words of its home, and one that dies says why`
- [x] OPS-533 Endpoint record {profile_id, instance_id, authority_epoch, runtime_protocol, api_origin, supervisor: none|systemd|launchd|windows|external, capabilities (sorted), control_home, code_sha, sessions_only (only when true)} (hermes_cli/gateway_runtime.py:25-65) — tests `what a gateway says of itself is checked before a client believes it`, `attach gives one ticket for the socket, and a refusal is one line`; `code_sha` is always null, a release of this port has a version and no commit
- [x] OPS-534 `attach` adds url, protocol "hermes-gateway-v1", protocols, ticket, start_context.windows_service_session, or `message` on refusal (hermes_cli/gateway_runtime_cli.py:60-122) — test `attach gives one ticket for the socket, and a refusal is one line`; the ticket comes from a gateway that hands out session tickets, which ours does not yet
- [x] OPS-535 Default ensure deadline 60 s, extended up to 300 s while the owner keeps consuming CPU (≥0.1 s per 15 s window); explicit timeout is hard (hermes_cli/gateway_runtime.py:22; hermes_cli/gateway_runtime_progress.py:25-34) — tests `an absent gateway is started once with the words of its home, and one that dies says why` and `the wait for a start moves on while the gateway works, to five minutes, and never when somebody said how long`
- [x] OPS-536 ensure replaces an older-protocol gateway of this install once (SIGTERM 10 s, force 5 s); never a newer one or another install's (hermes_cli/gateway_runtime_replace.py:25-170) — test `a gateway of an older release is asked to end once, one that is not ours is not`; it is asked with the note it reads and never forced
- [x] OPS-537 On-demand start spawns `gateway run --quiet --idle-exit` (plus --sessions-only for the dashboard relay) and reports the last 15 lines of output if it dies (hermes_cli/gateway_runtime_start.py:128-288) — test `an absent gateway is started once with the words of its home, and one that dies says why`
- [x] OPS-538 `service-status --json` = {available, backend, installed, enabled, choice: install|decline|null, managed, reason}; creates nothing under HERMES_HOME (hermes_cli/gateway_setup_service.py:439-455; hermes_cli/gateway_runtime_cli.py:100-122) — tests `the state of the login service is one line for programs, and an answer nobody gave is an error`, `a no is kept, a service that is there stays, and login start goes without the gateway`
- [x] OPS-539 `tickets`: protocol 1, purposes native-http|native-profile-create|native-profile-registry|interactive, request line ≤64 KiB, idle exit 600 s, error `profile_not_served`; tickets only on stdout (hermes_cli/gateway_runtime_tickets.py:23-36) — test `tickets are handed out line by line, each request gets one answer, and none goes to the wrong profile`; the end after 600 s of silence is not run

#### Profiles and multiplexing
- [x] OPS-540 One gateway per host serves all profiles (`gateway.multiplex_profiles` default true; explicit false is retired and treated as unset); `gateway.standalone: true` opts one profile out (hermes_cli/config_defaults.py:2082; hermes_cli/gateway_multiplex_mode.py) — tests `without a word in the settings a gateway serves every profile, unless one still runs its own`, `one gateway serves live profiles and the environment decides before the config` (packages/gateway)
- [x] OPS-541 Per-profile start/install of a served profile is refused with the "Exactly one gateway per host…" text; --force for a separate UNIX user / outside-profiles home (hermes_cli/gateway.py:3987-4070) — test `a profile the host serves is parked, served again and restarted by the host` (both the refusal and `--force`), with the gateway's end in `profiles are served, set aside and looked for over the control socket, each with its own answer` (packages/gateway)
- [x] OPS-542 Named-profile start/stop inside the host gateway is a control request, settle 30 s (hermes_cli/gateway_profile_lifecycle.py:29) — tests `a profile the host serves is parked, served again and restarted by the host`, `without a host a parked profile loses its mark and is not taken for a running one`, and the gateway's end in `profiles are served, set aside and looked for over the control socket, each with its own answer` (packages/gateway)
- [x] OPS-543 `migrate --multiplex` preflight (duplicate credentials, secondary port binders), manifest gateway_migration.json, verify ≤90 s, compensating rollback restores only the default's service (hermes_cli/gateway_migrate.py:42-44,686,1179) — tests `gateways of profiles come down to the one of the host, and the plan is told before`, `a run that was cut off is taken up again, whatever else is in the way, and its note goes at the end`, `a run that fails leaves one gateway and not none, and keeps its note when it cannot`, `what one process cannot do for several profiles is named, and a foreign unit is not touched`, `the migration sees the channels of each profile as the one gateway would, and nothing of the shell` (app/live_settings_tests.blood). Only webhooks share a port here, so a second API server is named as well, and a channel with a port of its own keeps it
- [x] OPS-544 Automatic migration after update is blocked across service domains, UNIX users or home trees (hermes_cli/gateway_migrate_guards.py:151) — tests `an update crosses no border of account, service manager or folder`, `what stands in the way of one gateway is told after the update and nothing is changed` (packages/ops)
- [x] OPS-545 Platform config changes are pushed to the live gateway with control verb `reconcile-platforms` (hermes_cli/gateway_platform_live.py) — tests `the bots of a profile follow its settings at once, and every change is told to one asker` (packages/gateway), `on request the bots of a profile follow its settings at once, and the answer says what became of them` (app/live_settings_tests.blood), `what a running gateway makes of a changed setting stands below the command`
- [x] OPS-546 `migrate --backends` reports serve/dashboard services (units hermes-serve*, hermes-dashboard*, hermes-backend*, launchd, Windows task/startup, manual); never touches desktop-ssh/desktop-local (hermes_cli/gateway_migrate_backends.py:41-45; hermes_cli/gateway_migrate_backends_plan.py:26) — test `backends are told apart by what runs and who keeps it running, and nothing is changed`; on a Mac only jobs of launchd are found, as the process table says nothing there
- [x] OPS-547 `--backends --apply` writes manifest backend_migration.json + backup dir backend_migration/ before the first change; final states done|rolled_back|restored; a killed run is rolled back by the next invocation; exit 2 invalid, 3 preflight blocked, 8 plan changed (hermes_cli/gateway_migrate_backends_apply.py:77-103,1613) — killed behind every single change and in the middle of each, with a unit and with a backend started by hand, with no gateway, one that stands still and one that runs: the next `--apply` or `--restore` always puts everything back, and the one after it moves; tests `a move that ends behind any of its changes can be taken back: …` (four), `a way back that ends behind any of its changes goes on with the next run`, `a change that fails once leaves everything as it was, or a record the next run finishes`, on a pretended service manager; codes 2, 3, 6, 8 in `one move at a time, and only the one that was shown`. Other than the original: a free lock is the proof that an earlier run is over; what a person changed in `config.yaml` and `.env` after the move stays at the way back, which takes out only what the move itself wrote (the original refuses), test `what a person changed after the move stays when it is taken back`

#### systemd
- [x] OPS-548 Unit name `hermes-gateway`, `hermes-gateway-<profile>` or `-<sha256(home)[:8]>`; user unit in $XDG_CONFIG_HOME/systemd/user, system unit in /etc/systemd/system (hermes_cli/gateway.py:2074-2200) (audit: custom-home sha256 suffix not tested) — tests `the units are the original's, line by line`, `a service of the system needs root and an account, and both scopes at once are pointed out`
- [x] OPS-549 Unit text: Description "Hermes Agent Gateway - Messaging Platform Integration"; After/Wants=network-online.target (system also user@<uid>.service); StartLimitIntervalSec=0 (hermes_cli/gateway_systemd_unit_text.py:40-80; hermes_cli/gateway.py:2075) (audit: Description, network-online, StartLimitIntervalSec not asserted in tests) — test `the units are the original's, line by line`: byte by byte against the original's generator
- [x] OPS-550 [Service]: Type=simple, or notify + NotifyAccess=main + WatchdogSec when systemd_watchdog_seconds>0; User/Group/HOME/USER/LOGNAME for system units; Environment PATH, HERMES_HOME, HERMES_SUPERVISED_CHILD=1; Restart=always; RestartSec=5; RestartForceExitStatus=75; SuccessExitStatus=75; RestartPreventExitStatus=78; KillMode=mixed; KillSignal=SIGTERM; ExecReload=/bin/kill -USR1 $MAINPID; ExecStop/ExecStopPost (best-effort); TimeoutStopSec; journal output (hermes_cli/gateway_systemd_unit_text.py:56-92) — tests `the units are the original's, line by line`, `units are the same but for what an old systemd drops`. Always `Type=simple`: Blood opens no datagram socket, so there is no `sd_notify`, and `hermes gateway install` says so when `systemd_watchdog_seconds` is set. No `ExecStopPost`
- [x] OPS-551 TimeoutStopSec = max(60, max(drain, cron+10) + 30) (gateway/restart.py:362-376)
- [x] OPS-552 WantedBy=default.target (user) or multi-user.target (system) (hermes_cli/gateway_systemd_unit_text.py:92)
- [x] OPS-553 An installed unit that differs from the generated one (ignoring RestartMaxDelaySec/RestartSteps) is rewritten and daemon-reloaded on start/restart ("↻ Updated gateway … service definition") (hermes_cli/gateway.py:3095-3185) — tests `a unit that is out of date is written anew, one of the original or of another home is not`, `units are the same but for what an old systemd drops`
- [x] OPS-554 System install: needs root; run-as-user required, refuses root without explicit `--run-as-user root`; refuses user unit inside a container (hermes_cli/gateway.py:2575-2640) — tests `a service of the system needs root and an account, and both scopes at once are pointed out`, `an account is found by its name or its number, and a home below sudo moves with it`; a stand-in cannot show that systemd starts the unit as that account
- [x] OPS-555 User install enables linger (loginctl) and waits 5 s for /run/user/<uid>/bus, with the manual commands on failure (hermes_cli/gateway.py:3190-3280) — test `what systemd cannot do is said with the way on`, `a person installs, starts, looks at, stops and takes away the service`
- [x] OPS-556 Both user and system units installed warns and defaults to the user unit (hermes_cli/gateway.py:2559-2565) — test `a service of the system needs root and an account, and both scopes at once are pointed out`
- [x] OPS-557 Start-limit rate limiting prints the reset-failed instructions (hermes_cli/gateway.py:1300-1340) — tests `a restart lets the work end, waits for the next gateway and names what it finds`, `what systemd cannot do is said with the way on`
- [x] OPS-558 Legacy `hermes.service` units are detected and removable with migrate-legacy (hermes_cli/gateway.py:2436-2550) — test `units of an older release are found in both places and taken away, somebody else's are not`
- [x] OPS-559 Definitions are never overwritten by a different home that resolves to the same name (hermes_cli/gateway_service_owner.py; hermes_cli/gateway_service_writes.py)

#### launchd (macOS)
- [x] OPS-560 Plist ~/Library/LaunchAgents/ai.hermes.gateway[-<suffix>].plist with Label, ProgramArguments, WorkingDirectory, EnvironmentVariables(PATH, HERMES_HOME, HERMES_SUPERVISED_CHILD=1), LimitLoadToSessionType [Aqua, Background], RunAtLoad, KeepAlive{SuccessfulExit:false}, SoftResourceLimits NumberOfFiles (hermes_cli/gateway.py:2716-2720; hermes_cli/gateway_launchd.py:395-470) (audit: LimitLoadToSessionType, RunAtLoad, env keys not tested) — tests `the property list says what the original's says, and how its own program is started`, `launchd starts a job at login unless its name is switched off`. Exit 78 becomes 0 in the start script, and there is no wrapper for the time stamps of stderr
- [x] OPS-561 launchctl exit 3/113/125 = job unloaded; 5/125 = domain unsupported → detached fallback process with "launchd cannot supervise it" warning; supervision verified within 20 s (hermes_cli/gateway_launchd.py:77-101,1001) — tests `a job is installed, started, stopped and taken away, and the exit codes of launchctl say how`, `what launchd cannot manage runs beside it, and what it does manage gets no second gateway`
- [x] OPS-562 PATH tail in the plist is refreshed from the user's shell PATH (hermes_cli/gateway_launchd.py:493-494) — test `the property list says what the original's says, and how its own program is started`
- [x] OPS-563 An unmanaged start on macOS runs as a one-off launchd job to keep Local Network access (hermes_cli/gateway_launchd_runtime.py) — test `a gateway without a service runs as a job of its own once, and nothing is left behind`
- [ ] OPS-564 launchd stop clamps exit timeout to 60 s with 10 s cleanup reserve (gateway/restart.py:79-86) — open: the clamp to 60 s with 10 s kept back is there and tested as a number (packages/gateway/process.blood, `Profile.drain_budget`); no run under a real launchd

#### Windows
- [ ] OPS-565 Scheduled Task `Hermes_Gateway[_<profile>]` via `schtasks /Create /XML`: logon trigger delay PT30S, InteractiveToken + LeastPrivilege, IgnoreNew, runs on battery, no time limit, restart every PT1M up to 999; schtasks calls time out 15 s (hermes_cli/gateway_windows.py:47-69,580-620) <!-- void: this program is not built for Windows; its background service runs on Linux and macOS -->
- [ ] OPS-566 Fallback when registration is refused: Startup-folder .vbs chaining <home>\gateway-service\<task>.vbs; relaunches on exit 75, max 5 restarts/hour, 15 s delay, waits for a running update up to 7200 s; exit 78 → 0 (hermes_cli/gateway_windows_startup.py:46-59; hermes_cli/gateway_windows.py:76) <!-- void: this program is not built for Windows; its background service runs on Linux and macOS -->
- [ ] OPS-567 Manual start uses a direct hidden-console launcher, not `schtasks /Run`; start attestation in state/gateway.start-attestation.json (max age 24 h) (hermes_cli/gateway_windows.py:1154-1202) <!-- void: this program is not built for Windows; its background service runs on Linux and macOS -->
- [ ] OPS-568 An elevated detached gateway re-launches itself with the normal user token (hermes_cli/gateway_windows_unelevated.py) <!-- void: this program is not built for Windows; its background service runs on Linux and macOS -->
- [ ] OPS-569 Microsoft Store installs launch through the app execution alias (hermes_cli/gateway_windows_store.py) <!-- void: this program is not built for Windows; its background service runs on Linux and macOS -->

#### s6 (container) and service manager
- [ ] OPS-570 Service manager backends systemd|launchd|windows|s6; profile names ^[a-z0-9][a-z0-9_-]*$ ≤251 chars; s6 static scandir /run/service, dynamic /run/hermes-service, service prefix gateway- (hermes_cli/service_manager.py:22-235) — open: systemd, launchd and s6 (test `where s6 runs the gateways, start, stop and restart go to the service the image has`); no Windows, and a service for a new profile is not written: a service of s6 is a shell script
- [x] OPS-571 Inside the s6 image `gateway run` redirects to the supervised service unless --no-supervise / HERMES_GATEWAY_NO_SUPERVISE (hermes_cli/subcommands/gateway.py:101-130; hermes_cli/gateway.py:4750-4760) — test `gateway run in such a container starts the service instead, unless it is the service or was told not to`; the two programs of s6 are stand-ins

#### Saved gateway connections (Webapp)
- [x] OPS-572 <root>/gateway-connections.json (0600, registry version 2 + revision, importedFrom), tokens in gateway-connection-tokens.json; directory lock <store>.lock; atomic replace; kinds local|remote|cloud|ssh; label ≤64; quarantine cap 20; listener polls every 1.5 s (hermes_cli/gateway_connections.py:89-102; hermes_cli/gateway_connections_normalize.py:15-21; hermes_cli/gateway_connections_watch.py:24) — tests `a list of any profile lies at the root, its owner's alone, in the form upstream writes`, `a broken file is kept beside the new one, one that cannot be read stays, and a dead lock ends`, `changes at the same time all stay`; instead of one listener every open socket looks each 1.5 s
- [x] OPS-573 Normalisation errors: "Remote gateway URL is required.", "Remote gateway URL must be http:// or https://, got …", "Every connection needs a name…", "Connection name is too long (max N characters)." (hermes_cli/gateway_connections_normalize.py:125-449) — test `what a form leaves out stays, and a name, an address or a token that will not do is refused`
- [x] OPS-574 Test button probes GET <url>/api/status with the saved credential, 8 s (hermes_cli/gateway_connections_probe.py:22-56) — test `the test button asks with what is saved, tells the version, and never shows a password or a token`
- [x] OPS-575 OAuth connections use native PKCE with the callback on this gateway, login TTL 600 s, refresh skew 60 s (hermes_cli/gateway_connections_oauth.py:34-41) — test `a sign-in goes through the browser once, belongs to its row and its address, and is renewed before it ends`
- [x] OPS-576 SSH connections: system ssh, BatchMode=yes, StrictHostKeyChecking=accept-new, ControlMaster persist 300 s (per-command ssh on Windows), remote lock ~/.hermes/desktop-ssh schema 2 protocol 1, remote must be Linux/macOS, ready timeout 120 s (hermes_cli/gateway_connections_ssh_transport.py:30-44; hermes_cli/gateway_connections_ssh_remote.py:28-42) — tests `a gateway behind SSH gets a server of its own, is used again with its token, and leaves nothing behind`, `a changed host key, a wanted password, an update and somebody else's record each end the attempt with a reason`; no Windows

#### Setup wizard and classic-CLI gateway client (merge with CLI owner)
- [x] OPS-577 `gateway setup` shows a platform status table, per-platform prompts, then offers a service install (systemd|launchd|Scheduled Task), remembering install|decline (hermes_cli/gateway_setup_wizard.py; hermes_cli/gateway_setup_service.py) — tests `an installer's question is asked once, and the setup offers what is missing`, `a no is kept, a service that is there stays, and login start goes without the gateway`; there is no Scheduled Task, as there is no build for Windows
- [ ] OPS-578 Classic chat never builds an agent: turns are `prompt.submit` to the gateway and failures say "…no local fallback" (hermes_cli/gateway_agent.py:246; hermes_cli/gateway_client.py:413-458) <!-- void: the chat runs the session host inside its own process, by decision (D15); there is one code path and no local fallback beside it -->
- [x] OPS-579 Attached files must be readable regular files under the size limit (hermes_cli/gateway_agent.py:128-132) — the chat holds its session itself, so nothing is staged on a gateway; a file that cannot go along ends the run before the model is asked. Real run of `hermes chat -q hi --image …`: missing, a folder, a pipe, unreadable, 60 MB and 120 MB each name the file and exit with 1 or 2, a small picture goes along
- [x] OPS-580 Unsupported flags on the gateway path: "Unsupported gateway CLI options: … No local fallback or policy changes were made."; --resume-none: "No previous CLI session to continue…"; non-interactive without input: "Noninteractive chat requires --query or --oneshot" (hermes_cli/gateway_chat.py:124-430) — tests `flags a bare run cannot keep are named, each with the way that works` and `-c and --resume latest go on with the last conversation of this folder, a name finds its own` (packages/cli/launch_tests.blood). Different on purpose: without a terminal what comes in on stdin is the question; only when nothing comes either it is "Error: a query is required.", exit 2 (real run)
- [x] OPS-581 Gateway-served slash commands /stop /approve /answer /discard /branch /model /compress /yolo /quit /title /undo [N] /retry /new /reset /queue /bg /btw /rollback /goal /loop /heartbeat /diff session /reload /handoff /personality /busy /approvals /footer /fast /refine /review plus plugin commands from commands.catalog (hermes_cli/gateway_chat_view.py; hermes_cli/gateway_chat_commands.py; hermes_cli/gateway_setting_commands.py; hermes_cli/gateway_side.py) — there is no chat as a client of a gateway (D15), the chat answers them itself; each has its own ticked row in docs/port/cli.md: CLI-002 to CLI-054, CLI-091, CLI-1895 to CLI-1902, CLI-1993, CLI-2034, CLI-2036 to CLI-2043. `/reset` is another name of `/new`. `/answer <prompt_id>` does not exist: a question is answered where it stands
- [x] OPS-582 Background-process dock and notification turns come from the gateway (process.list/kill/stop) (hermes_cli/gateway_tools.py; hermes_cli/gateway_tools_notify.py) — the dock is CLI-1733, list, kill and stop are TUI-152 and TUI-154; work that ends in the background is told to the model: test `a finite turn goes on with the results of its background work, other turns are not held up` (packages/agent/turn_tests.blood)
- [ ] OPS-583 After `session.replay_gap` the viewer resumes and never splices the reply across the gap (hermes_cli/gateway_replay_gap.py) <!-- void: no second process between the chat and its conversation, so no gap to replay (D15); the browser's and the gateway's replay gap is in TUI and OPS rows of their own -->
- [x] OPS-584 `--list-tools` / `--list-toolsets` answer without a session (hermes_cli/gateway_chat_listing.py:52) — as CLI-1660 (upstream does not reach this from the program: its parser refuses `--list-tools` and `--list-toolsets` as unrecognized arguments, compared with `hermes chat --list-tools`) — the original does not reach it from the program: its parser refuses both flags as unrecognized arguments, and so does the port, compared with `hermes chat --list-tools`


### 3.6 Update pipeline

Note: upstream updates a git checkout in place (fetch, pull, reinstall Python/Node deps, restart gateways). A binary port replaces the middle (dependency install, syntax guard, checkout stash); the user-visible contract below (flags, lock, receipts, channels, refusals, gateway handling) is what other parts and clients see.

- [x] OPS-585 `hermes update` flags: --gateway (prompts over files), --check, --plan, --list-venv-holders, --check-state-compat, --no-backup, --backup, --yes/-y, --keep-stash, --branch NAME, --switch-branch, --force, --force-venv (Windows), --set-channel, --install-id, --channel (hermes_cli/subcommands/update.py:12-126). — tests `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`, `a chat is asked over two files, and silence or an old answer is no yes`, `a new program that cannot read the saved state of a profile does not take the place of the old one`, `pre-update backup honors the configured mode and one-shot flags` · port: the flags for branches and channels are refused (D20)
- [x] OPS-586 `--force` on POSIX stops every gateway at once without waiting for running work; without it the update never kills a busy gateway (hermes_cli/subcommands/update.py:12-126, hermes_cli/update_cmd_posix_pause.py). — test `updating refuses an unowned or busy gateway and restarts only a verified unit`
- [x] OPS-587 `--check` prints "✓ Already up to date." or "⚕ Update available: N commit(s) behind <ref>." then "  Run '<command>' to install." and changes nothing (hermes_cli/update_cmd_check.py:200-237). · port: names the newer release instead of a number of commits — test `an update that cannot work changes nothing and says how to do it by hand`
- [x] OPS-588 `--check` outside a git checkout prints "✗ Not a git repository — cannot check for updates." and exits 1; an unknown branch prints "✗ Branch '<b>' not found on <remote>." and exits 1 (hermes_cli/update_cmd.py:631-667). · port: a check needs no checkout and looks at the releases (D20); `--branch` is refused with the reason and exit 2 — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-589 `--plan` is read-only and lists the fleet the update would touch; serves owned by a client supervisor (desktop, desktop-ssh) are marked client-owned (hermes_cli/update_inventory.py). — test `a server that runs this program is in the plan with who has to start it again`
- [x] OPS-590 Channels are main, stable and canary; release tags are `v<core>` (stable), `canary.<YYYYMMDDTHHMMSSZ>-v<core>`, `commit.<stamp>-v<core>`, legacy `v<core>+canary.<stamp>` (hermes_cli/update_channel.py). · port: releases of this project only; `--channel` is refused with the reason and exit 2 (D20) — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-591 The persisted channel is config `update.installs.<first 16 hex of sha256 of install root>.channel`; --channel overrides for one run, --set-channel persists, --install-id prints id and path (hermes_cli/update_channel.py). · port: `--install-id` prints the id; `--channel` and `--set-channel` are refused and nothing is saved (D20) — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-592 Official source checkouts default to stable (exact release commit); main follows the branch; package channels are baked into the build (hermes_cli/subcommands/update.py:95-135). · port: there is no source checkout to follow; a `.git` folder beside the program is not looked at (D20) — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [ ] OPS-593 A retired channel prints "→ Source subscription moved to <destination>" (hermes_cli/update_cmd.py:839). <!-- void: there are no channels to retire: a one-file program follows its own releases (D20) -->
- [x] OPS-594 Config `updates.check` (default true) controls passive banner/version checks only; --check still works when false (hermes_cli/config_defaults.py:2254-2255). — test `a newer release is told once a day's question found it, unless nobody wants to know`
- [x] OPS-595 The CLI banner prefetches the check in the background and shows "⚠ N commit(s) behind" (hermes_cli/banner.py:282-340). · port: names the newer release instead of a number of commits, and it is the one the last start heard of — test `a chat begins at once and tells of the newer release the last one heard of`
- [x] OPS-596 Config `updates.pre_update_backup` = quick (default) | full | off; legacy true means full, false means off; --backup forces full once, --no-backup forces off once (hermes_cli/config_defaults.py:2256-2265).
- [x] OPS-597 The quick snapshot copies pairing JSONs, cron jobs, config.yaml, .env, auth.json and profile DBs to <HERMES_HOME>/state-snapshots/, skips files over 1 GiB with a warning, keeps 1, includes sqlite -wal/-shm/-journal, and is restored with /snapshot (hermes_cli/config_defaults.py:2256-2265, hermes_cli/update_cmd_maint.py). · port: a database is copied with the committed changes of its `-wal` already in it, so no file lies beside the copy; only one Blood cannot read keeps its `-wal` — tests `the state of every profile is saved before an update, one copy each, without files that are too large`, `live backup reads committed WAL data without stopping the gateway`, `a chat lists, makes and prunes snapshots, and import puts one back`
- [x] OPS-598 `full` additionally writes a backup zip to <HERMES_HOME>/backups/ (restored by `hermes import`), keeping `updates.backup_keep` (default 5, floor 1) (hermes_cli/config_defaults.py:2266-2268). — test `the state of every profile is saved before an update, one copy each, without files that are too large`
- [x] OPS-599 Config `updates.non_interactive_local_changes` = stash (default) | discard for runs without a TTY; interactive runs always stash and ask; --keep-stash leaves the stash (hermes_cli/config_defaults.py:2269-2273). · port: an update changes one file, so local changes are neither put away nor dropped; the setting and `--keep-stash` change nothing (D20) — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-600 Config `updates.auto_switch_parked_branch` (default true): a clean checkout on another branch is switched to the target; a dirty one skips the code update with "⚠ Update finished — code update SKIPPED…" and exit 1 (hermes_cli/config_defaults.py:2274-2278, hermes_cli/update_cmd.py:1340-1355). · port: the branch of a checkout is not looked at; the setting changes nothing (D20) — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-601 Config `updates.parked_branch_strategy` = switch (default) | update_in_place (merge origin/<target> into the branch after a pre-update-<stamp> tag; conflict prints "✗ Merge conflict between local commits and upstream — update stopped, nothing was changed."); --switch-branch overrides once (hermes_cli/config_defaults.py:2279-2283, hermes_cli/update_cmd.py:866). · port: D20: one program file has no branch; `--switch-branch` is refused and the setting changes nothing — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`
- [x] OPS-602 Config `updates.refresh_cua_driver` (default true) refreshes an installed cua-driver during update, macOS only (hermes_cli/config_defaults.py:2284-2286). — test `an update brings the newer desktop driver where Hermes brought the old one, unless the settings or an own driver say no`; on Linux too, as the original does, and on Windows it says what to run
- [x] OPS-603 After the pull a syntax check of startup files runs; on failure the checkout rolls back to the pre-pull commit ("→ Rolling back to <sha>...") and exits 1 (hermes_cli/update_cmd.py:917-999). — test `an update that cannot work changes nothing and says how to do it by hand` · port: the new program is started once before the swap, so there is nothing to roll back (D24)
- [x] OPS-604 An update that moved no code prints "✗ Code did not move — update was a no-op." (hermes_cli/update_cmd.py). — test `an update that cannot work changes nothing and says how to do it by hand` · port: a release that is not newer prints "✓ Already up to date." (D24)
- [x] OPS-605 An in-progress git operation blocks with "✗ Cannot update while a Git <operation> is in progress in <root>." (hermes_cli/update_cmd.py). — test `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone` · port: a checkout is not looked at (D20, D24)
- [x] OPS-606 An interrupted pull leaves `.git/hermes-update-pull`; the next launch restores the checkout (hermes_cli/update_cmd_commit.py, hermes_cli/update_cmd.py:1277). — tests `an update that somebody cut off is no obstacle, and the lock of the folder is waited for`, `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone` · port: the swap is one rename (D24)
- [x] OPS-607 A fork origin prints "⚠ Updating from fork:"; when git cannot fetch, a ZIP download fallback is offered ("→ Falling back to ZIP download...") (hermes_cli/update_cmd.py). — tests `what belongs to a source checkout is refused with the reason, and a checkout beside the program is left alone`, `an update that cannot work changes nothing and says how to do it by hand` · port: releases come from one place, and the way by hand is printed (D20, D24)
- [x] OPS-608 Image-managed installs (docker, nix, apt/termux) refuse: print the real update command, record a `refused` receipt and exit 2 (hermes_cli/update_contract.py). · port: names who manages the install instead of a command, as the package there is upstream's — test `an install somebody else looks after is not updated, and that is on record`
- [x] OPS-609 Commit builds print "This build doesn't get updates. Ask the developer who gave it to you for a new build." (hermes_cli/update_contract.py). — test `an update that cannot work changes nothing and says how to do it by hand` · port: a build without a release number (D24)
- [x] OPS-610 An update to a release that predates the gateway runtime is refused while state.db has session_admissions or worker_executions rows (hermes_cli/update_downgrade_guard.py). — test `a new program that cannot read the saved state of a profile does not take the place of the old one` · port: the new program is asked `--check-state-compat` (D24)
- [x] OPS-611 Only one update at a time: marker `<root HERMES_HOME>/.hermes-update-in-progress`; a live holder makes the second run exit 2 (hermes_cli/update_lock.py).
- [x] OPS-612 The marker is judged dead/ours/live by pid plus process creation time (tolerance 2.0 s), not age; an empty marker is given 5 s; a v1 marker without creation time expires after 20 minutes; `ct:`, `delegate:` and `run:<id>` lines are honoured; BOM, CRLF and spaces are tolerated (hermes_cli/update_lock.py:659-720). — test `the mark of an update counts while its process lives`
- [x] OPS-613 A second lock on the checkout (`<git common dir>/hermes-update.lock` or `<install root>/.hermes-update.lock`) waits 3 s on contention; the marker mutex `<marker>.lock` waits 10 s (hermes_cli/update_lock.py). — test `an update that somebody cut off is no obstacle, and the lock of the folder is waited for` · port: the lock of the mark is held for one write only and has no limit (D24)
- [x] OPS-614 Env HERMES_UPDATE_HANDOFF_PID lets a child take over the parent's marker (hermes_cli/update_lock.py). — test `an update runs under the mark of the program that started it, and gives it back`
- [x] OPS-615 Every run writes a JSON receipt to <root HERMES_HOME>/logs/update_receipts/update_*.json and updates latest-update.json; the newest 20 are kept (hermes_cli/update_receipt.py:154-200).
- [x] OPS-616 Receipt outcome is running, success, partial, failed or refused; it records steps, skips, stages, followups, gateway_restart results, fleet, stop_reason, exit_code and initiator (hermes_cli/update_receipt.py:791-956). — test `the receipt of an update tells how it ended, where, and what it left out`
- [x] OPS-617 Env HERMES_UPDATE_STATUS_FILE receives stage progress as JSON; HERMES_UPDATE_UI_ACTIVE marks a UI-driven run (hermes_cli/update_stage.py).
- [x] OPS-618 A UI can cancel before the commit point via `<root>/logs/.update-gate-<action id>` with states cancel|forced|committed; action ids match `^[A-Za-z0-9_-]{8,128}$`; 64 gate files are kept (hermes_cli/update_cancel_gate.py). — test `a page that cancels first stops the update, and one that comes late does not`
- [ ] OPS-619 --gateway mode exchanges `.update_pending.json`, `.update_prompt.json`, `.update_response`, `.update_output.txt`, `.update_exit_code` in HERMES_HOME; the gateway streams output chunks to the chat and forwards prompts (gateway/run_notifications_update.py:100-290, gateway/slash_commands.py:1890-1910). — open: `hermes update --gateway` asks over `.update_prompt.json` and `.update_response` (test `a chat is asked over two files, and silence or an old answer is no yes`), and `/update` in a chat streams the output and tells the end (test `/update runs the program's own updater, tells the chat what it says and starts the new version`); it starts with `--yes`, so there is no question to pass on and none is
- [x] OPS-620 Before replacing code, the update pauses running gateways (stop timeout 120 s, ready timeout 30 s) and restarts them afterwards (hermes_cli/update_cmd_posix_pause.py).
- [x] OPS-621 After restart the fleet is verified for up to 120 s; failure reports "gateways may still run pre-update code or were stopped without a successor; recover with `hermes gateway restart`" and marks the receipt partial (hermes_cli/update_cmd_fleet_verify.py). — tests `updating refuses an unowned or busy gateway and restarts only a verified unit`, `gateways an update that died left stopped are started by a later start of Hermes, and named when they cannot`
- [x] OPS-622 A died updater leaves a restart obligation (`host-update-restart.json` version 1, per-profile `fleet_restart_pending`) that a later process settles; recovery outcomes are verified|relaunch_attempted|failed (hermes_cli/update_host_obligation.py, hermes_cli/update_restart_recovery.py). · port: the note is `host-update-restart-<install id>.json`; what came of it is said, not stored — test `gateways an update that died left stopped are started by a later start of Hermes, and named when they cannot`
- [x] OPS-623 After the code update the config schema is migrated for the active profile and every sibling profile; a failed step is reported (hermes_cli/update_cmd_config.py:60-260). — test `the new program brings the settings of every profile up to date, and one it cannot is named`
- [x] OPS-624 Exit codes: 0 success, 1 failure, 2 refused or concurrent, 130 interrupted (hermes_cli/update_cmd.py:631-840, hermes_cli/update_lock.py). — tests `an update its user stops ends at once with 130, says so in its record and leaves the program alone`, `an update that is stopped once the new program is in place keeps it and leaves only the extras out`


### 3.7 Config migrations and `hermes migrate`

README allows dropping migrations from releases the port never had. These lines apply if a home written by upstream must load in the port. Each step is `(target version, rule)`; all are in hermes_cli/config_migrations.py:1217-1410 unless noted.

- [x] OPS-625 Current `_config_version` is 67 (hermes_cli/config_defaults.py:2622).
- [x] OPS-626 Configs below version 12 are not migrated, stay byte-for-byte untouched and print "This config predates version 12 (~2 years old) and can no longer be auto-migrated. Back up <home>/config.yaml and run `hermes setup` to regenerate, or manually set _config_version: 12 after reviewing the changelog." (hermes_cli/config_migrations.py:190-222).
- [x] OPS-627 A config without `_config_version` gets only the legacy-key steps 12,14,16,17,29,33,38,39,42,43,46,50,51,52,56,58,60,67; steps 46 and 50 run on every pass whatever the stamp (hermes_cli/config_migrations.py:1411-1450).
- [x] OPS-628 The document is written once, only when changed; each step prints a `✓` notice; a failing side effect is a warning, not a failed step (hermes_cli/config_migrations.py:240-300). — tests `config migrate writes once, leaves a file that is up to date alone and only warns when something beside it fails` and `config migrate prints notices for migrated settings such as lsp defaults`
- [x] OPS-629 Step 12: `custom_providers` list → `providers` map (hermes_cli/config_migrations.py:371).
- [x] OPS-630 Step 13: clears LLM_MODEL and OPENAI_MODEL from .env (hermes_cli/config_migrations.py:428).
- [x] OPS-631 Step 14: `stt.model` → provider-specific block (hermes_cli/config_migrations.py:447).
- [x] OPS-632 Step 16: `display.tool_progress_overrides` → `display.platforms.*` (hermes_cli/config_migrations.py:479).
- [x] OPS-633 Step 17: `compression.summary_{model,provider,base_url}` → `auxiliary.compression` (hermes_cli/config_migrations.py:500).
- [x] OPS-634 Step 21: plugins become opt-in; installed, not-disabled user plugins are added to `plugins.enabled` (hermes_cli/config_migrations.py:558).
- [x] OPS-635 Step 23: seeds `curator` and `auxiliary.curator` defaults (hermes_cli/config_migrations.py:578).
- [x] OPS-636 Step 25: `model_catalog.ttl_hours` 24 → 1 (hermes_cli/config_migrations.py:1226).
- [x] OPS-637 Step 29: `memory.write_mode` / `skills.write_mode` → boolean `write_approval` (hermes_cli/config_migrations.py:619).
- [x] OPS-638 Steps 31/32: `agent.verify_on_stop` set false when missing, "auto", or the baked-in true (hermes_cli/config_migrations.py:1231-1253).
- [x] OPS-639 Step 33: folds `delegation.max_async_children` into `max_concurrent_children` (hermes_cli/config_migrations.py:644).
- [x] OPS-640 Step 34: resets `display.personality` to none and removes personality text from `agent.system_prompt` (hermes_cli/config_migrations.py:672).
- [x] OPS-641 Step 35: `display.background_process_notifications` all → concise (hermes_cli/config_migrations.py:1258).
- [x] OPS-642 Steps 36/57: `delegation.max_iterations` 50 → 250, then 250 → unset (unlimited) (hermes_cli/config_migrations.py:1269,1368).
- [x] OPS-643 Step 37: `delegation.max_concurrent_children` 3 → 10 (hermes_cli/config_migrations.py:1278).
- [x] OPS-644 Step 38: removes the legacy Relay plugin from `plugins.enabled` with a warning (hermes_cli/config_migrations.py:724).
- [x] OPS-645 Step 39: removes toolset `bfl` from saved toolset lists (hermes_cli/config_migrations.py:749).
- [x] OPS-646 Step 40: drops `model_catalog.ttl_hours: 1` (ttl_minutes default 20) (hermes_cli/config_migrations.py:1290).
- [x] OPS-647 Step 41: rewrites the plugin-era SOUL.md section in profiles (hermes_cli/config_migrations.py:771).
- [x] OPS-648 Step 42: removes `cron.model_drift_guard` (hermes_cli/config_migrations.py:1298).
- [x] OPS-649 Step 43: removes `gateway.multiplex_profile_allowlist` (hermes_cli/config_migrations.py:1308).
- [x] OPS-650 Step 44: faster curator prune defaults (hermes_cli/config_migrations.py:1317).
- [x] OPS-651 Step 45: adds the `connections` toolset to saved `platform_toolsets` lists (hermes_cli/config_migrations.py:786).
- [x] OPS-652 Step 46: `mcp_servers.*.disabled: true` → `enabled: false` (hermes_cli/config_migrations.py:831).
- [x] OPS-653 Step 47: drops `compression.threshold_tokens: 256000` (hermes_cli/config_migrations.py:1326).
- [x] OPS-654 Step 48: drops old-default sandbox image values under `terminal.*` (hermes_cli/config_migrations.py:855).
- [x] OPS-655 Step 49: drops the old `terminal.vercel_runtime` default and env TERMINAL_VERCEL_RUNTIME (hermes_cli/config_migrations.py:880).
- [x] OPS-656 Step 50: removes `security.tirith_*` (hermes_cli/config_migrations.py:920).
- [x] OPS-657 Step 51: removes `cron.bot_chat_delivery_timeout_seconds` (hermes_cli/config_migrations.py:1342).
- [x] OPS-658 Step 52: drops `browser.backend` and `browser.extension_control`; moves AGENT_BROWSER_* .env settings to `browser.*` (hermes_cli/config_migrations_browser.py).
- [x] OPS-659 Step 53: `agent.clarify_timeout` 3600 → 90 (hermes_cli/config_migrations.py:1356).
- [x] OPS-660 Step 54: drops template-seeded `prompt_caching.cache_ttl: "5m"` (hermes_cli/config_migrations.py:968).
- [x] OPS-661 Steps 55/66: record core-era use of platforms that left core (hermes_cli/config_migrations.py:1001,1182).
- [x] OPS-662 Step 56: MoA `openai-codex` advisor on retired gpt-5.5 moves to the replacement model (hermes_cli/config_migrations.py:1020).
- [x] OPS-663 Step 58: existing homes keep `voice.voice_chat_mode: chained` (new default auto) (hermes_cli/config_migrations.py:1095).
- [x] OPS-664 Steps 59/61: unset saved `voice.gpt_live.model` old defaults (hermes_cli/config_migrations.py:1110,1123).
- [x] OPS-665 Step 60: resets the LSP defaults once (hermes_cli/config_migrations.py:1381).
- [x] OPS-666 Step 62: unsets the retiring default `tts.gemini.model` (hermes_cli/config_migrations.py:1169).
- [x] OPS-667 Step 63: larger `paste_collapse_threshold` / `paste_collapse_char_threshold` defaults (hermes_cli/config_migrations.py:1136).
- [x] OPS-668 Step 64: drops `compression.hygiene_hard_message_limit: 400` only while compression is enabled (hermes_cli/config_migrations.py:1391).
- [x] OPS-669 Step 65: appends the reporting paragraph to an unedited default SOUL.md (hermes_cli/config_migrations.py:780).
- [x] OPS-670 Step 67: unsets seeded `stt.local.model: base` (now TinyASR) (hermes_cli/config_migrations.py:1206).
- [x] OPS-671 After migration, exfiltration-shaped MCP stdio entries are disabled (hermes_cli/config_migrations.py, disable_suspicious_mcp_servers).
- [x] OPS-672 `hermes migrate` with no type detects other agents' setups (OpenClaw, Claude Code, Codex CLI, Cursor, Grok Bot, OpenBot) and offers import (hermes_cli/subcommands/migrate.py, hermes_cli/migrate.py:17-47).
- [ ] OPS-673 `hermes migrate <agent>` flags: --source, --dry-run, --overwrite, -y/--yes; openclaw --migrate-secrets; grok-bot/openbot --activate-routines, --bot NAME (repeatable); runs `import-agent` from the agent-importers plugin, previewing first (hermes_cli/subcommands/migrate.py). — open: openclaw with --migrate-secrets (`packages/migrate/openclaw_tests.blood`), grok-bot with --activate-routines and --bot (`packages/migrate/grok_bot_tests.blood`), Claude Code, Codex and Cursor (`packages/migrate/agents_tests.blood`) are read: --source, --dry-run, --overwrite, --yes, preview first. The export a Grok Bot writes has a format of this port's own, since the original's is not in the pinned source. Missing: openbot, refused with a clear sentence, because the schema of its database stands nowhere in the pinned source; of the guide for OpenClaw `--preset user-data`, `--skill-conflict rename` (a skill that is here already stays, or --overwrite replaces it), --workspace-target and --no-backup
- [x] OPS-674 `hermes migrate xai [--apply] [--no-backup]`: dry-run by default; rewrites retired xAI model ids in config.yaml after a timestamped backup (hermes_cli/migrate.py:53-112).
- [ ] OPS-675 `hermes migrate relay [--all-profiles] [--no-validate]`: turns HERMES_NEMO_RELAY_ATIF_*/ATOF_* into <home>/relay-plugins.toml, sets HERMES_NEMO_RELAY_PLUGINS_TOML, comments the old lines; `hermes update` runs it for every profile (hermes_cli/subcommands/migrate.py, hermes_cli/relay_plugin_migrate.py:1-20). — open: nothing in this program reads relay-plugins.toml or exports to NeMo Relay (its exporter is a Python package), so a file written here would have no reader; the old variables are only reported by `hermes migrate`


### 3.8 Managed local runtime (llama.cpp)

- [x] OPS-676 Config `local_runtime.enabled` (default false: detection only), `backend` (auto|cuda|metal|vulkan|hip|cpu; auto = CUDA on NVIDIA, Metal on macOS, Vulkan on other GPUs, else CPU), `models_max` 4, `port` 0, `detect_ports` [] (hermes_cli/config_defaults.py:2610-2621).
- [x] OPS-677 Providers `llamacpp`, `llama.cpp`, `llama-cpp` with no base_url resolve to the managed server from its state file, else a detected external llama-server, else wait for the managed one during boot (hermes_cli/local_runtime/endpoint.py). — tests `provider llamacpp without an address is the server of this machine, one found here, or the one just starting`, `a server somebody else runs here is used while Hermes has none, unless it wants a key`
- [x] OPS-678 Detection probes ports 8080 and 9931 plus `detect_ports`, identifies a real llama-server by /props (build_info and model fields), and reports 401 as detected with auth_required (hermes_cli/local_runtime/detect.py).
- [x] OPS-679 Models live in <root HERMES_HOME>/models and runtime state in <root HERMES_HOME>/runtimes/llamacpp/ (machine-wide, not per profile) (hermes_cli/local_runtime/bootstrap.py:57-62, binaries.py:40-44).
- [x] OPS-680 `ensure_local_runtime(config)` is a no-op when disabled or running, and never downloads at session start (hermes_cli/local_runtime/bootstrap.py, __init__.py).
- [x] OPS-681 The server is one llama-server in router mode on 127.0.0.1, preferred port 18434, ephemeral port with a warning if busy (hermes_cli/local_runtime/supervisor.py:37-72,231).
- [x] OPS-682 Spawn flags: --host --port --api-key-file (or --api-key) --models-max --models-autoload --metrics --slots --no-ui --jinja, a direct-IO flag if supported, --models-preset presets.ini or --models-dir (hermes_cli/local_runtime/supervisor.py:220-250).
- [x] OPS-683 One API key per install is stored 0600 in runtimes/llamacpp/.api_key and reused if at least 16 chars; it is masked in the spawn log (hermes_cli/local_runtime/supervisor.py:76-150).
- [x] OPS-684 State file runtimes/llamacpp/server.json (0600) is written at spawn: base_url, api_key, pid, create_time, start_time, executable, owner_pid, owner_create_time, owner_start_time (hermes_cli/local_runtime/supervisor.py:270-295). — test `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`
- [x] OPS-685 Startup waits up to 120 s for /health 200; early exit reports "llama-server exited rc=N during startup (log: …)", timeout "llama-server not healthy after 120s (log: …)" (hermes_cli/local_runtime/supervisor.py:297-310). — tests `a model that is on this machine becomes the default: the server starts, learns of new models, gives memory back and stops`, `stable private key and early server exit leave no stale state`, `a server that never gets well is stopped after its time, which is two minutes`
- [x] OPS-686 Readiness also needs a generation probe: "Reply with exactly one word: the capital of France." must contain "paris" at temperature 0 (hermes_cli/local_runtime/supervisor.py).
- [x] OPS-687 A crashed router restarts with backoff 1, 5, 15, 60 s; a failed model child is reported through /models exit_code and not retried (hermes_cli/local_runtime/supervisor.py). · port: a model that fails inside the router is the router's own business; nothing here starts it again — tests `a server that ended by itself comes back after 1, 5, 15 and then every 60 seconds, unless somebody asks for something`, `the server a chat started answers it, comes back after a crash and ends with the chat`
- [x] OPS-688 The process tree dies with the owner on every OS; credential-looking env vars (_API_KEY, _TOKEN, _SECRET, PASSWORD, _CREDENTIALS, _ACCESS_KEY) are stripped from the child (hermes_cli/local_runtime/processes.py). (tests `the router and help probe omit provider keys and custom credential variables`, `the server ends with everything it started as soon as its Hermes is gone, and its own end is reported`, `the server a chat started answers it, comes back after a crash and ends with the chat`; and a run of the built program on Linux: no server is left after an orderly end or after SIGKILL; there is no Windows build yet)
- [x] OPS-689 A leftover router recorded in server.json is reclaimed only when pid, create time and executable all match (hermes_cli/local_runtime/recovery.py). — test `a recorded server is only ended when its Hermes is gone and it is surely the same process`
- [x] OPS-690 The context window starts no lower than 64 Ki tokens, targets 144 Ki, grows by 1.5x at 85% occupancy up to the model's native max, with a speed floor of 6 tok/s and 1.5 GiB runtime overhead (hermes_cli/local_runtime/context_policy.py). — tests `the window starts at 64K and climbs by half to the model's own maximum`, `a window grows at 85 percent, on an idle server that is fast enough, while memory lasts`
- [x] OPS-691 Only a server this process supervises grows its context in session (hermes_cli/local_runtime/growth.py). (hermes.local `only the server this program looks after grows, and only it is asked about pictures that way`, `a full session of a local model gets the next larger window where the card has room for it`; hermes.llm `a full conversation of a model on this machine gets more window first, and nobody else is asked`)
- [x] OPS-692 Memory budget: discrete GPUs use the device query; unified-memory machines budget from free RAM minus 20% headroom; margin max(2 GiB, 9%) (hermes_cli/local_runtime/hardware.py). — test `the memory of a machine: a card with its margin, one memory for all, or the system's own`
- [x] OPS-693 Device types are probed in a disposable child process with a deadline (hermes_cli/local_runtime/devices.py). — test `a card of its own counts with its own memory, and one inside the processor with the system's`
- [x] OPS-694 The memory estimator is advisory and rounds unknown shapes up (hermes_cli/local_runtime/estimator.py). — tests `what the header of a model does not explain is counted as the larger size`, `tensor sizes by type, the state of recurrent blocks and a cache that cannot be small`
- [x] OPS-695 GGUF reading touches header and tensor table only; split files match `-NNNNN-of-NNNNN.gguf` (hermes_cli/local_runtime/gguf.py). — tests `tensor sizes by type, the state of recurrent blocks and a cache that cannot be small`, `schema four catalog selects split files and assets and keeps the last usable refresh for six hours`
- [x] OPS-696 The curated catalog is packaged catalog.json (schema 4), refreshed every 6 h from the upstream repository raw URL (hermes_cli/local_runtime/catalog.py).
- [x] OPS-697 Hugging Face browse searches GGUF repos (15 s timeout, 5 min cache, 128 entries), classifies quant and companion files (hermes_cli/local_runtime/hf_browse.py). — tests `an answer of Hugging Face is kept for five minutes, and 128 of them at most`, `Hugging Face answers become hits and builds with a rough fit`, `browsing takes one projector and one head for the chosen model`
- [x] OPS-698 mmproj and MTP-head companions of sideloaded models are recorded in sideload_assets.json and re-applied on every presets.ini regeneration (hermes_cli/local_runtime/sideload.py). — tests `a declared companion stays through every rewrite and a broken file is left to the user`, `a projector and a head go with the model they name, or with the only one there`
- [x] OPS-699 Managed vision models accept image/png and image/jpeg only, and images are not diverted to a cloud model (hermes_cli/local_runtime/capabilities.py). (hermes.local `only the server this program looks after grows, and only it is asked about pictures that way`; hermes.llm `the model server of this machine gets a picture as PNG or a sentence about it, and no other one is touched`)
- [x] OPS-700 Model load progress comes only from the router's /models/sse stream (reconnect 3 s, stale 120 s, text stage 85%) (hermes_cli/local_runtime/load_progress.py). — tests `the progress of a load comes from the server's stream and is forgotten when it says nothing for two minutes`, `how far a load is counts the text model most, over all its stages`
- [x] OPS-701 Engine binaries are installed by the tool store from pinned, SHA-256-verified artifacts, one directory per build and backend with manifest.json (hermes_cli/local_runtime/binaries.py). · port: manifest.json is upstream's layout before its package manager; here as there now the tool store keeps the list — tests `tool store checks the archive then the installed tree, and removes only its own entry`, `selecting another version preserves pins held by sibling installs`


### 3.9 Tool store (the part of `pm/` that survives a binary port)

- [ ] OPS-702 `hermes pm` verbs: lock [--bump NAME VERSION], install [names] [--extra] [--without] [--tools-only] [--trust-recorded] [--test-environment] [--target], env, doctor [--repair], repair, environment NAME [--extra] [--requirement], gc, bundle --out [--ref] [--cache], status, update [names] [--check] [--target] [--skip-target] [--uv] [--pnpm] [--termux] (pm/cli.py:1062-1142). Python/Node venv verbs have no meaning in a Blood binary. <!-- void: `hermes pm` installs Python, Node and their packages for the original; this program is one file and needs none of them; what this program itself downloads goes on where it stopped and is checked by its hash (decision D26) -->
- [x] OPS-703 pm/lock.json is `{schema, packages:{name:{artifacts:{target:{url, sha256}}}}}`; 23 packages including llamacpp-{cpu,cuda,hip,metal,vulkan}, whispercpp-cpu, ffmpeg, ripgrep, git, gh, node, chromium, cua-driver, bws, iron-proxy, hermes-asr, uv, python (pm/lock.json).
- [ ] OPS-704 Targets: win32-x64, win32-arm64, linux-x64, linux-arm64, linux-x64-musl, linux-arm64-musl, linux-arm64-bionic, darwin-x64, darwin-arm64; host arch detection sees through Rosetta/WOW64 (pm/store.py). <!-- void: the list names the systems `hermes pm` has Python and Node packages for, and this port has no such packages (decision D26) -->
- [x] OPS-705 Downloads are https only, except loopback and a user's own http npm mirror (pinned sha256, at most 256 MiB); config `security.require_https_downloads` removes the mirror exception and an unreadable config counts as required (pm/downloader.py:1-80). — tests `only pinned registry artifacts can use a configured HTTP mirror and strict config forbids it`, `redirect policy blocks HTTPS downgrade before a second request`, `loopback downloads publish verified bytes only and stream a model separately`
- [x] OPS-706 Downloads are multi-connection, range-resumable (1 MiB minimum range, checkpoint 5 s), bound to remote length, strong ETag and pinned hash; a hash mismatch fails; bytes are published by atomic replace (pm/downloader.py:1-370). — eight connections from 8 MiB on, where the server says it knows pieces and has a strong tag; pieces of 1 to 64 MiB, written down every 5 s and at a pause; one connection when more are refused; the hash is looked at before the file is published. Tests `a large file comes over several connections, whole and in its version`, `a download in pieces that was stopped or cut off goes on with what it has`, `what is missing is cut into pieces, and what arrived is one list without overlaps`, and those in `fetch_tests.blood`
- [x] OPS-707 Large model downloads are deliberately unverified (no sha256) (pm/downloader.py:4-6).
- [x] OPS-708 A pinned mirror at https://hermes-assets.nousresearch.com/upstream/sha256/ is tried after the origin (pm/artifact-mirror.json). UNKNOWN whether a community port may use it.
- [x] OPS-709 Config `security.allow_lazy_installs` gates on-demand installs; an unreadable config counts as off (pm/install.py).
- [ ] OPS-710 Entries are machine-wide, keyed by digest, with installed state in facts.json; `gc` removes unreferenced entries and `doctor` compares state to the lock (pm/__init__.py:1-20, pm/cli.py:1095-1120). <!-- void: there is no store of installed packages that could be cleaned up or compared (decision D26) -->
- [x] OPS-711 Env HERMES_INSTALL_ROOT locates the install (pm/paths.py).


### 3.10 Container image and boot

- [ ] OPS-712 Volume /opt/data is HERMES_HOME; also HERMES_WRITE_SAFE_ROOT=/opt/data, XDG_RUNTIME_DIR=/tmp/hermes-runtime, HERMES_RUNTIME_DIR=/opt/hermes/tools (Dockerfile:220,489-500,551). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-713 ENTRYPOINT is docker/entrypoint-dispatch.sh: as PID 1 it execs s6 `/init` with main-wrapper.sh; otherwise it warns, skips supervision and runs stage2 then the command (Dockerfile:585, docker/entrypoint-dispatch.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-714 Command routing: no arguments runs `hermes`; a first argument that is an executable on PATH is run as is; anything else is `hermes <args>` (docker/main-wrapper.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-715 `docker run --user <other uid>` is refused with the text that names HERMES_UID/HERMES_GID and PUID/PGID (docker/main-wrapper.sh, docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-716 HERMES_UID/HERMES_GID (aliases PUID/PGID, default 10000) remap the hermes user; volume files are re-owned once, recorded in .hermes-uid-remap (docker/stage2-hook.sh, docker-compose.yml). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-717 Symlinked paths are never chowned or chmodded; config.yaml is chmod 640 (docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-718 First boot seeds .env (0600), config.yaml and SOUL.md only when missing (docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-719 API_SERVER_KEY is generated into .env when neither env nor file has one; a container value shorter than 16 chars warns that the api_server will refuse to start; an .env value wins over the container env (docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-720 Container-set HERMES_PORTAL_BASE_URL, NOUS_PORTAL_BASE_URL and NOUS_INFERENCE_BASE_URL are mirrored into .env and removed when unset (docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-721 The mounted Docker socket group is added to the hermes user (docker/stage2-hook.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-722 Boot migrates config unless HERMES_SKIP_CONFIG_MIGRATION or HERMES_IGNORE_USER_CONFIG=1 (scripts/docker_config_migrate.py:40-60). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-723 Boot reconciliation registers one s6 gateway service per profile and starts those whose `desired_state` (else `gateway_state`) is running; `draining` and `degraded` count as running, `starting` and `startup_failed` do not; a legacy `gateway run` container with no state seeds running (hermes_cli/container_boot.py:20-200). <!-- void: this repository ships no container image; the row is a shell script of the image of the original. What the program owes it, it does: `gateway start` and `stop` under s6 write `desired_state` (OPS-570) -->
- [ ] OPS-724 HERMES_DASHBOARD=1|true|yes starts the supervised dashboard on HERMES_DASHBOARD_HOST (default 0.0.0.0) port HERMES_DASHBOARD_PORT (default 9119); HERMES_DASHBOARD_INSECURE only prints that it no longer disables auth; exit 78 is not restarted (docker/s6-rc.d/dashboard/run, finish). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-725 `docker exec … hermes` drops to the hermes user unless HERMES_DOCKER_EXEC_AS_ROOT=1; without s6-setuidgid it exits 126 (docker/hermes-exec-shim.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-726 The tini-compatible shim accepts and ignores tini flags so old `tini -- …` entrypoints keep working (docker/tini-shim.sh). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->
- [ ] OPS-727 Compose runs two services on host networking sharing ~/.hermes: `gateway run` and `dashboard --host 127.0.0.1 --no-open` (docker-compose.yml). <!-- void: this repository ships no container image; the row is a shell script of the image of the original -->


### 3.11 Install scripts and the installer stage protocol

Product tree may not contain shell; these lines describe what any installer (the Tauri bootstrap installer or a user's one-liner) expects.

- [ ] OPS-728 install.sh / install.ps1 flags: --branch, --commit, --channel, --dir, --hermes-home, --stage NAME, --manifest, --json, --non-interactive, --skip-setup, --skip-browser|--no-playwright, --skip-computer-use, --include-desktop, --install-gateway-service, --no-gateway-service, --verbose, -h; PowerShell spellings accepted by both (scripts/install.sh:40-105, scripts/install.ps1:30-60). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->
- [ ] OPS-729 Env HERMES_HOME (default ~/.hermes; Windows %LOCALAPPDATA%\hermes), HERMES_INSTALL_DIR, HERMES_INSTALL_CHANNEL, HERMES_REPO_URL, HERMES_INSTALL_VERBOSE (scripts/install.sh:23-30, scripts/install.ps1:30-35). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->
- [ ] OPS-730 `--manifest` prints `{"protocol_version":1,"stages":[{name,title,category,needs_user_input}]}` with stages prerequisites, repository, venv, python-deps, config, products, setup, gateway, complete (desktop only with --include-desktop); -ProtocolVersion prints 1 (scripts/install.sh:575-612, scripts/install.ps1:1821). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->
- [ ] OPS-731 `--stage NAME` runs one stage and reports its result even when interrupted by INT, TERM or HUP (scripts/install.sh:1418-1460). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->
- [ ] OPS-732 The installer adds ~/.local/bin to PATH in shell rc files only when no line already does, honouring ZDOTDIR (scripts/install.sh:1231-1270). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->
- [ ] OPS-733 The bootstrap installer is a Tauri app with commands start_bootstrap, cancel_bootstrap, get_bootstrap_status, launch_hermes_desktop, start_update, get_mode, get_log_path, get_hermes_home, open_log_dir; it drives the stage protocol and reads the update marker with the same rules as update_lock.py (apps/bootstrap-installer/src-tauri/src/bootstrap.rs:95-200, marker.rs). <!-- void: an installer is a shell script, and this port has one file to copy; no shell belongs in the product tree -->


### 3.12 Batch runner

- [x] OPS-734 batch_runner flags: --dataset_file, --batch_size, --run_name, --distribution (default), --model (anthropic/claude-sonnet-4.6), --api_key, --base_url (https://openrouter.ai/api/v1), --max_turns 10, --num_workers 4, --resume, --verbose, --list_distributions, --ephemeral_system_prompt, --log_prefix_chars 100, --providers_allowed, --providers_ignored, --providers_order, --provider_sort, --reasoning_effort, --reasoning_disabled, --prefill_messages_file, --max_samples (batch_runner.py:878-902).
- [x] OPS-735 Input is JSONL with `prompt` per line; optional `image`/`docker_image` and `cwd` per row; ShareGPT or role/content `conversations`/`messages` also supply the prompt text (batch_runner.py:179-232,400-420).
- [x] OPS-736 A docker image named by a row is inspected then pulled before any tokens are spent; failure is "Docker image not available: <image>" (batch_runner.py:189-215).
- [x] OPS-737 Output goes to data/<run_name>/ : batch_N.jsonl, checkpoint.json, statistics.json, trajectories.jsonl (batch_runner.py BatchRunner.__init__).
- [x] OPS-738 Each result row has conversations (from/value, secrets redacted), metadata {batch_num,timestamp,model}, partial, tool_stats {tool:{count,success,failure}} covering every known tool (batch_runner.py:276-375).
- [x] OPS-739 A prompt with no reasoning in any turn writes a `{"discarded":"no_reasoning","prompt":…}` tombstone, excluded from trajectories.jsonl (batch_runner.py:341-355).
- [x] OPS-740 Reasoning = `<REASONING_SCRATCHPAD>` in content or a non-empty `reasoning` field (batch_runner.py:146-150).
- [x] OPS-741 checkpoint.json is `{run_name, completed_prompts, batch_stats, last_updated}`, written atomically after each batch; --resume also scans batch_*.jsonl by prompt text; failed prompts are retried (batch_runner.py:379-400).
- [x] OPS-742 Combining drops corrupted entries with unknown tool names (batch_runner.py:44-46).
- [x] OPS-743 Batch agents run without persistent memory unless compression.checkpoint_required (batch_runner.py:262-264). — test `batch output survives reorder retries failures and skips saved redacted prompts and tombstones`: the model gets the instruction, the examples and the prompt and nothing else; a batch run folds no conversation, so there is nothing to keep a checkpoint for
- [x] OPS-744 17 toolset distributions: default, image_gen, research, science, development, safe, balanced, minimal, terminal_only, terminal_web, creative, reasoning, browser_use, browser_only, browser_tasks, terminal_tasks, mixed_tasks; each toolset is rolled independently, "a+b" keys roll once (toolset_distributions.py).

### 3.13 Trajectory compressor

- [x] OPS-745 trajectory_compressor flags: --input, --output (default adds _compressed), --config (configs/trajectory_compression.yaml), --target_max_tokens, --tokenizer, --sample_percent, --seed 42, --dry_run; file or directory input (trajectory_compressor.py:881-900).
- [x] OPS-746 YAML keys and defaults: tokenizer moonshotai/Kimi-K2-Thinking (trust_remote_code true), target_max_tokens 15250, summary_target_tokens 750, protect first system/human/gpt/tool, protect_last_n_turns 4, summarization model google/gemini-3-flash-preview, base_url OpenRouter, api_key_env OPENROUTER_API_KEY, temperature 0.3, max_retries 3, retry_delay 2, add_summary_notice true, suffix _compressed, num_workers 4, max_concurrent_requests 50, skip_under_target true, save_over_limit true, per_trajectory_timeout 300, metrics on, metrics_output_file compression_metrics.json (trajectory_compressor.py:147-196).
- [x] OPS-747 Only the middle region is replaced by one summary turn prefixed "[CONTEXT SUMMARY]:"; the boundary never splits a tool response from its call (trajectory_compressor.py:400-600).
- [x] OPS-748 The notice "\n\nSome of your previous tool responses may be summarized to preserve context." is appended to the system turn (trajectory_compressor.py:147-196,590-595).
- [x] OPS-749 A summary stopped for length counts as a failure; after max_retries a fixed fallback summary is used (trajectory_compressor.py:486-545).
- [x] OPS-750 compression_metrics.json holds a `summary` of totals plus per-trajectory records with compressed region {start_idx,end_idx,turns_count} (trajectory_compressor.py:196-300). — test `length stop exhausts retries and saves fallback and metrics`


### 3.14 Shared metrics and gateway monitoring

- [ ] OPS-751 Config `telemetry.shared_metrics.{enabled:false, send:false, endpoint:"https://telemetry.nousresearch.com/v1/telemetry"}`; `send` without `enabled` logs an error (hermes_cli/config_defaults.py:2236-2248). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-752 The endpoint is not env-overridable; non-HTTPS is refused except localhost (hermes_cli/config_defaults.py:2243-2247, hermes_cli/observability/shared_metrics_send_config.py). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-753 The first-run offer has two answers, "Share with Nous" (both on) and "No thanks" (both off), writes offer_version 2, and re-asks once if an older "No thanks" lacks it (hermes_cli/observability/shared_metrics_consent.py). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-754 A package is sent only if its whole period lies inside a recorded consent window; a window closes at the last confirmed moment on withdrawal (hermes_cli/config_defaults.py:2240-2242, shared_metrics/store.py:92-105). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-755 Data lives in <HERMES_HOME>/telemetry/shared_metrics/ : metrics.sqlite3 (0600) and outbox/<package_id>.json, directory 0700 (hermes_cli/observability/shared_metrics/store.py:234-242,870). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-756 SQLite tables: telemetry_state(key,value), counter_aggregates(period_start, metric_name, hermes_version, os_family, architecture, install_method, dimensions_json, value, packaged_value), package_outbox(package_id, period_start, period_end, payload_json, created_at, exported_at, + send columns), send_consent_windows(opened_at,last_confirmed_at,closed_at), consent_marks(name obs|data, stamp) (shared_metrics/store.py:54-112). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-757 Packages are daily delta packages; local history is kept 30 days (shared_metrics/store.py:43,781,885). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-758 Package JSON is schema `hermes.shared_metrics.v4`: schema_version, package_id, install_id, period_start, period_end, generated_at, resource{architecture,hermes_version,install_method,os_family}, metrics[] with closed enum dimensions and no additional properties (hermes_cli/observability/schemas/hermes.shared_metrics.v4.schema.json). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-759 Metric names are the 75 `hermes.*` counters fixed by the v4 schema; non-shipped names (skills, plugins, settings, models) are reported as `custom`, never values, paths, URLs or branch names (schemas v4; shared_metrics_disabled.py, shared_metrics_install.py). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-760 Send: POST JSON, gzip above 4096 bytes, 30 s timeout, 3 attempts with backoff 1 s ×5, at most 20 packages per pass, claim lease 300 s, failure backoff 15 min up to 1 h, 25 attempts total (hermes_cli/observability/shared_metrics_sender.py). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-761 202 = sent; 400 and 413 = never retry; 429 honours Retry-After; 5xx and network errors keep the package (hermes_cli/observability/shared_metrics_sender.py:1-20,95-130). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [ ] OPS-762 Delivery health `hermes.telemetry.delivery{event: sent|rejected|deferred|retried|expired|overflow}` never opens a package by itself (hermes_cli/observability/shared_metrics/delivery.py). <!-- void: this port sends nothing about its use to anybody and counts nothing for the makers of the original (decision D11) -->
- [x] OPS-763 `monitoring.install_id` ("" mints a UUID), `monitoring.gateway_health_export.{enabled:false, metrics_enabled, diagnostic_events_enabled, warning_error_events_enabled, export_interval_seconds:60, logs_export_interval_seconds:5, resource_attributes}`, `monitoring.export.otlp.{enabled:false, endpoint, headers_env}` (header values come from named env vars only) (hermes_cli/config_defaults.py:1985-2007). — tests `the export starts only when it is on and has a place to go, writes an install id and reads its headers when it sends` and its neighbours in packages/monitor/health_tests.blood
- [x] OPS-764 `hermes monitoring status` shows settings, export state and redaction posture (hermes_cli/subcommands/monitoring.py:8-19). — test `monitoring says what is set and whether anything is sent`


### 3.15 Plugin SDK host

The public `hermes_sdk` facade and the hook/registration behaviour are listed by `docs/port/extensions.md`; lines here cover only host-side rules in `hermes_cli/plugin_sdk`. Deduplicate at slicing time.

- [ ] OPS-765 A package is an SDK plugin only if it binds a `Plugin()` (or relative re-export); it is inspected without importing it, also on unsupported platforms (hermes_cli/plugin_sdk/admission.py:14-60,199).
- [ ] OPS-766 A native entry point wins over SDK declarations unless it is itself one of the exported declarations (hermes_cli/plugin_sdk/runtime.py:151).
- [ ] OPS-767 Plugin HTTP follows the profile's network policy, follows no redirects and keeps credentials in Hermes; bodies over the byte limit, stacked or unknown content encodings are refused; only an installed plugin directory may declare requires_auth (hermes_cli/plugin_sdk/http.py:1-230).
- [ ] OPS-768 CLI actions mount under `hermes <name>`; duplicate commands, repeated parent arguments and positional arguments beside subcommands are rejected; alias collisions are arbitrated (hermes_cli/plugin_sdk/cli.py:42-75, cli_aliases.py).
- [ ] OPS-769 A refused provider is skipped with the rest of the plugin loaded; a malformed declaration fails the load; duplicate providers, bad slash command names and bad blueprints are errors (hermes_cli/plugin_sdk/activation.py:300-450).
- [ ] OPS-770 If Hermes cannot build a hook's event, an SDK hook that could refuse or rewrite stops the turn or withholds the output (fail closed) (hermes_cli/plugin_sdk/delivery.py:18-260).
- [ ] OPS-771 Time spent building the event is not counted against the plugin's hook deadline (hermes_cli/plugin_sdk/delivery.py:23).
- [ ] OPS-772 Manifest export and drift check refuse changes to author metadata and require one plugin.yaml/.yml and __init__.py (hermes_cli/plugin_sdk/manifest.py:25-93).
- [ ] OPS-773 Unload releases everything the load registered at once (hermes_cli/plugin_sdk/activation.py:482).

### 3.16 Repo-only tooling with a user-visible trace

- [ ] OPS-774 `scripts/`, `evals/`, `website/`, `apps/docs`, `nix/`, `web/` have no product behaviour beyond the rows in §2; `web/` is the deprecated dashboard whose HTTP contract is §3.1.


### 3.17 `gateway migrate` detail

- [x] OPS-775 `migrate --multiplex` defines "converged" by topology (no secondary profile owns a gateway process or unit), is re-runnable, has no standalone rollback command, and a manifest on disk outranks preflight (hermes_cli/gateway_migrate.py:1-22). — tests `gateways of profiles come down to the one of the host, and the plan is told before`, `a run that was cut off is taken up again, whatever else is in the way, and its note goes at the end`
- [x] OPS-776 `hermes update` auto-runs the multiplex migration within guard boundaries and an opt-out (hermes_cli/gateway_migrate.py:20-22, gateway_migrate_guards.py). — tests `after an update the gateways of the profiles become one by themselves, unless somebody said no or a gateway is not ready`, `an update crosses no border of account, service manager or folder`, `what stands in the way of one gateway is told after the update and nothing is changed`, `release checksum mismatch cannot move the installed binary and success keeps rollback` (packages/ops)
- [x] OPS-777 `migrate --backends` alone (and with --json) is report only: it changes no service, writes no unit or ledger and opens no connection; it matches running backends by argv and installed units by hermes-serve*, hermes-dashboard*, hermes-backend* (hermes_cli/gateway_migrate_backends.py:1-30). — test `backends are told apart by what runs and who keeps it running, and nothing is changed`
- [x] OPS-778 Apply steps in order: preflight, manifest, webapp_bundle, write_config, gateway_service, stop_old_backend, start_gateway, verify (hermes_cli/gateway_migrate_backends_plan.py:24-25). — the same names in the same order, test `a run in the background is believed once it says that it holds the lock, and a refused one leaves its reason`; the Webapp is a part of this program, so `webapp_bundle` has nothing to fetch
- [x] OPS-779 Backend migration exit codes: 0 ok, 2 usage, 3 blocked, 6 unsupported (hermes_cli/gateway_migrate_backends_plan.py:22). — 0, 2 and 6 as in the original (test `backends are told apart by what runs and who keeps it running, and nothing is changed`); 3 in the tests of OPS-547
- [x] OPS-780 desktop-ssh and desktop-local backends are never touched (hermes_cli/gateway_migrate_backends_plan.py:26). — same test: nothing is ever touched, as no backend is moved
- [x] OPS-781 Nix units, Nix launchd agents and s6 slots are refused with manual steps naming webapp.enabled/host/port; Hermes Cloud agents are refused (hermes_cli/gateway_migrate_backends_plan.py:40-60,1370). — tests `a backend only a person can move gets the steps for its kind`, `a move is held back by everything that would lose something, and the reason says what to do`; hosted machines are void here (D11). A `hermes.service` of old and a gateway unit of the Python program hold the move back and say what to do first, where the original replaces them
- [x] OPS-782 HERMES_DASHBOARD_* sign-in variables are carried over with the backend (hermes_cli/gateway_migrate_backends_plan.py:27-37). — only names are ever printed, and what `.env` already says wins; the kill tests of OPS-547 look at the file and its mode after every end. The registration of a sign-in at Nous is not part of this port, and a record that holds one is left to the program that wrote it
- [x] OPS-783 Printed and recorded commands redact secret-named values and URL userinfo (hermes_cli/gateway_migrate_backends_plan.py:318-322). — tests `a command is shown without what is secret in it` (also in the report and its JSON), `OPS-783 a command line is shown without the secrets in it`
- [x] OPS-784 Run manifest is `{version:1, kind, state: running|failed|done|rolled_back|restored, step, message, steps:[{name,state: pending|running|done|failed}]}` (hermes_cli/gateway_migrate_backends_apply.py:79-116,245). — tests of OPS-547 and OPS-778; it is replaced as a whole after every step, and one that cannot be read stops everything and is never written over
- [x] OPS-785 A failed step rolls back and restarts the old backend; verify waits 300 s, restart handoff 240 s, rollback verify 60 s (hermes_cli/gateway_migrate_backends_apply.py:1346-1368, gateway_migrate_backends_timeouts.py). — 300 s, 240 s and 60 s as in the original; tests of OPS-547, on a pretended clock
- [x] OPS-786 Only one backend migration per home at a time (hermes_cli/gateway_migrate_backends_lock.py). — test `one move at a time, and only the one that was shown`; the lock goes with the process, so a run that was killed leaves none
- [x] OPS-787 `--detach` runs apply/restore detached and records a refused detached run for `--status` (hermes_cli/gateway_migrate_backends_detach.py). — test `a run in the background is believed once it says that it holds the lock, and a refused one leaves its reason`

## 4. Wire and file formats

Shapes other areas or external clients depend on. Route request/response shapes are in §3.1. `<root>` is the root HERMES_HOME, `<home>` the profile's.

| Format | Exact shape | Evidence |
|---|---|---|
| Browser cookies | `hermes_session_at`, `hermes_session_rt`, `hermes_session_provider`, `hermes_session_pkce`, `hermes_sso_attempt`, `hermes_webapp_signin`, with `__Host-`/`__Secure-` variants over HTTPS; PKCE value is base64url (no pad) compact JSON with sorted keys | `hermes_cli/dashboard_auth/cookies.py:110-260` (OPS-435..437) |
| Auth headers | `X-Hermes-Session-Token`, `Authorization: Bearer`, `X-Hermes-Gateway-Ticket` (one use), `X-Hermes-Room-Grant`, `X-Hermes-Peer-Principal`, `X-Hermes-Relay-Refusal` | `hermes_cli/web_server.py:320-332`, `hermes_cli/dashboard_auth/native_http.py:15-317`, `hermes_cli/web_routers/room_link.py:26-28` |
| WebSocket ticket | `?ticket=` / `?token=` / `?internal=` / `?display_ticket=`, or subprotocols `hermes-gateway-v1` + `hermes-gateway-ticket.<t>`, `hermes-plugin-v1` + `hermes-plugin-ticket.<t>` | `hermes_cli/web_server_boundary.py:267-300` |
| Close codes | 4400 bad channel, 4401 credential, 4403 host/origin, 4404 chat disabled, 4408 peer, 4513/4514 gateway unavailable/lost, 4000/4001 display control taken/desktop gone, 1003 protocol | OPS-459, OPS-468, OPS-472 |
| `/api/pty` | binary stream; client escape `ESC[RESIZE:<cols>;<rows>]`; server `{"type":"resume","id":…}` | OPS-465 |
| `/api/host-terminal` control frame | `\0HERMES_TERMINAL_META:` + JSON `{shell,terminalId,cwd,reconnected,retentionSeconds,truncated}` or `{terminalId,closed:true}` | OPS-469 |
| Live STT | client `{"sample_rate":N}`, s16le mono frames, `{"eos":true}`; server `partial`, `final`, `error` | OPS-470 |
| Update action log | `=== hermes-update started|completed <32 hex> ===` in `<home>/logs/<name>.log` | OPS-489 |
| Auth audit log | `<home>/logs/dashboard-auth.log`, JSON lines, 5 MiB x 3 | `hermes_cli/dashboard_auth/audit.py:18-118` |
| `gateway ensure/attach` | one compact, key-sorted JSON line: discovery result fields, `endpoint`, `client_code_sha`, `start_context.windows_service_session`; attach adds `url`, `protocol`, `protocols`, `ticket` | `hermes_cli/gateway_runtime_cli.py:24-122` |
| `gateway tickets` | JSON lines. `hello{protocol:1,endpoint}`; request `{id:int|str, purpose, profile?}`; reply `{id,ok:true,ticket,expires_in}` or `{id,ok:false,error:{code,message}}`; fatal `{type:"error",error:{code,reason_code,message}}`; `--probe` prints `{protocol,purposes,windows_service_session}` | `hermes_cli/gateway_runtime_tickets.py:23-200` |
| Gateway control socket | AF_UNIX (pipe on Windows), peer uid checked with SO_PEERCRED / getpeereid; unsafe mode or owner is refused (`unsafe_control_*`). Protocol itself belongs to the gateway area | `hermes_cli/gateway_runtime_discovery.py:80-205` |
| `<home>/gateway.pid` record | `{pid, kind, argv, start_time, hermes_home, pidns}` | `gateway/status.py:768-776` |
| `<home>/gateway_state.json` | pid record + `gateway_state, exit_reason, restart_requested, active_agents, platforms{name:{state,error_code,error_message,needs_attention,retrying_since,metrics,ingress_url,listener_base}}, session_store{status}, updated_at`, code identity; `desired_state` for container boot | `gateway/status.py:803-810,1090-1130` |
| `gateway-connections.json` | `{version:2, revision, primary, launchMode, lastUsed, connections:[{id,kind,label,url,authMode,…}], quarantined, disconnectedCloudMachines}`; shared with the Electron Desktop, which writes it too | `hermes_cli/gateway_connections.py:89-210`, `tests/fixtures/gateway_connections/normalize_cases.json` |
| `gateway-connection-tokens.json` | `{version:1, revision:N, tokens:{<connection id>: NativeTokenSet}}` | `hermes_cli/gateway_connections_oauth.py`, `gateway_connections.py:90` |
| Gateway migration manifests | `gateway_migration.json`; `backend_migration.json` (+ `backend_migration/` backups), §3.17 | `hermes_cli/gateway_migrate.py:42`, `gateway_migrate_backends_apply.py:245` |
| Update marker | `<root>/.hermes-update-in-progress`: `<pid>\n<started_at>\nct:<secs.3>\n[delegate:<pid> ct:<ct>\n]`, `run:<id>`; also read by the Rust installer and Desktop | `hermes_cli/update_lock.py:659-720`, `apps/bootstrap-installer/src-tauri/src/marker.rs`, `tests/fixtures/update_marker_corpus.json` |
| Update receipt | `<root>/logs/update_receipts/update_*.json` + `latest-update.json`; `{schema:1, kind:"update", started_at, finished_at, argv, pid, outcome, pre_update, post_update, steps[{name,ok,detail,at}], skips[{name,reason,at}], gateway_restart{…}, fleet[], stages, followups, update_id, stop_class, exit_code, stop_reason, initiator}` | `hermes_cli/update_receipt.py:154-200,791-956` |
| Gateway-mode update IPC | `<home>/.update_pending.json` (+`.claimed`), `.update_prompt.json`, `.update_response`, `.update_output.txt`, `.update_exit_code` | `gateway/run_notifications_update.py:106-109` |
| Restart obligation | `host-update-restart.json` `{version:1,…}`; per-profile `fleet_restart_pending` | `hermes_cli/update_host_obligation.py` |
| `config.yaml` version | `_config_version: 67` | `hermes_cli/config_defaults.py:2622` |
| Local runtime | `runtimes/llamacpp/{server.json,.api_key,presets.ini}`; `sideload_assets.json` | §3.8 |
| Tool lock | `{schema, packages:{name:{artifacts:{target:{url,sha256}}}}}` | `pm/lock.json` |
| Shared metrics | SQLite tables and `hermes.shared_metrics.v4` JSON, §3.14 | `hermes_cli/observability/schemas/hermes.shared_metrics.v4.schema.json` |
| Installer stage protocol | `{"protocol_version":1,"stages":[{name,title,category,needs_user_input}]}` | `scripts/install.sh:605-612` |
| Batch output | `data/<run>/{batch_N.jsonl,trajectories.jsonl,checkpoint.json,statistics.json}` | §3.12 |

UNKNOWN: the exact `statistics.json` and per-turn trajectory fields beyond those in §3.12; the full `platforms{…}` metrics sub-object.

## 5. Interfaces

### Calls into other areas

| Callee area | What this area uses | Where |
|---|---|---|
| CLI (commands, config) | `load_config`/`save_config`, `.env` writers, profile resolution, `migrate_config(interactive, quiet)`, subcommand parser registration | `hermes_cli/config.py`, `hermes_cli/config_migrations.py`, `hermes_cli/subcommands/` |
| Gateway runtime | `discover_gateway_endpoint(home, timeout)`, `attach_gateway(home, start, recover, timeout)`, `mint_ticket(home, endpoint, purpose|scope)`, `TicketStore`, `write_runtime_status(...)`, control socket | `hermes_cli/gateway_runtime*.py`, `gateway/status.py` |
| TUI gateway | `/api/ws` JSON-RPC methods are served by `tui_gateway`; this area only carries the socket | `hermes_cli/web_routers/chat_ws.py:670-804` |
| State | `SessionDB` (session list, search, messages, analytics), downgrade-guard ledger tables | `hermes_cli/web_routers/sessions.py`, `analytics.py`, `update_downgrade_guard.py` |
| Cron, MCP, skills, memory, tools, models/providers, messaging platforms | the management functions each REST router wraps | router files in §2 |
| Plugins | dashboard plugin manifests and routers, dashboard-auth providers (`basic`, `drain`, `nous`, `self_hosted`, `session_token`), image/TTS providers | `plugins/dashboard_auth/`, OPS-453..458, OPS-495 |
| Platform/host | process identity and start time, host facts, subprocess env builder | `process_identity`, `hermes_platform`, `terminal_backends.local.build_subprocess_env` |

### Calls into this area

| Caller | Entry point | Where |
|---|---|---|
| Electron Desktop, webapp browser | every route and socket in §3.1/§3.3, `gateway ensure/attach/tickets`, connection files, update receipts and marker | §3, §4 |
| Gateway | `/update` (spawns `hermes update --gateway`), dashboard-auth for the served web surface, shared-metrics events | `gateway/slash_commands.py:1890-1910` |
| Agent loop / providers | `ensure_local_runtime(config)`, llamacpp endpoint resolution, vision capability answers, metrics counters | `hermes_cli/local_runtime/` |
| Tools | tool store `ensure(name)` / `env_for(*names)` | `pm/__init__.py` |
| Plugins | `hermes_sdk` `Services` adapters | `hermes_cli/plugin_sdk/services.py` |
| Installers, containers, service managers | CLI verbs `gateway run|install|start|stop`, `dashboard --host --port --no-open --external-supervisor`, exit codes 75/78 | §3.5, §3.10 |

## 6. Outside dependencies

| Upstream dependency | Used for here | Replacement |
|---|---|---|
| FastAPI, Starlette, uvicorn | all HTTP routes, middleware, static files, lifespan | `http` (server, routing, OpenAPI) |
| pydantic (`web_models.py`) | request bodies and 422 errors | `std.json` decoding. GAP: FastAPI's 422 `detail[]` shape is client-visible; write one formatter |
| python-multipart | file uploads | GAP unless `http` parses multipart (UNKNOWN: not stated in packages.md); small RFC 7578 parser |
| websockets / Starlette WebSocket | sockets in §3.3 | `http` WebSockets |
| httpx | OAuth, relay and peer proxies, plugin HTTP, probes | `http`, `http.tls` (unaudited). GAP: SOCKS proxy support UNKNOWN |
| PyJWT + cryptography | OIDC/JWKS id-token checks in `self_hosted` and `nous` providers | `jwt` (early, unaudited) + `crypto` |
| password hashing, HMAC, random tokens | basic auth, tickets, cookies | `crypto` / `std.crypto` (Argon2 present; UNKNOWN: whether the stored hash format of the basic provider matches it) |
| PyYAML / ruamel.yaml | config and manifests, comment-preserving writes | `yaml` (early). GAP: comment preservation UNKNOWN; without it, saving config drops user comments |
| sqlite3 | metrics store, session queries | `bsqlite` / `sql.sqlite` |
| psutil | process table, create time, listeners, memory, kill trees | GAP: a small `/proc` + libproc + Toolhelp module over `std`; start with Linux |
| ptyprocess / pywinpty | `/api/pty`, host terminals | `pty` (+ `vt` if screen state is needed). GAP: Windows ConPTY support UNKNOWN |
| AF_UNIX peer credentials (ctypes) | control socket owner check | GAP: UNKNOWN whether `std` exposes SO_PEERCRED; if not, FFI is not allowed, so rely on 0600 directory permissions and report it |
| systemctl, launchctl, schtasks, loginctl, s6 | service management | external programs through `std` process spawning |
| git, gh | update, web git routes, coding rail | external `git`/`gh`; `git` package is read-only and early |
| OpenSSH client | saved connections over SSH | external `ssh` |
| tarfile / zipfile / lzma | backups, profile transfer, tool store | `tar`, `zip`, `xz`, `std.compress` |
| urllib downloader | tool store, models | `http` with Range requests |
| llama.cpp `llama-server` | local inference | same external binary |
| GGUF reader | local model metadata | `gguf` (early) |
| NVIDIA/Vulkan/Metal probes (ctypes, nvidia-smi) | hardware budget | `nvidia-smi` and `llama-server --list-devices` as subprocesses. GAP: `devices.py` asks ggml through FFI |
| NeMo Relay (`nemo_relay`) | observability export, plugin subscriber | GAP: no Blood build; drop or talk OTLP directly (`otel`, `otel.http`) |
| OpenTelemetry export | gateway health export | `otel.http` |
| fire, rich | batch runner and compressor CLI | `cli`, `ansi`, `terminal` |
| transformers tokenizer (`trust_remote_code`) | token counting in the compressor | GAP: no tokenizer package listed; use provider token counts or a BPE file reader |
| multiprocessing | batch worker pool | `std.tasks`; isolation per worker differs (tool sandboxes, cwd overrides) |
| PIL | image handling in routes | `image` |
| Office helper script (`report_export.py`) | docx/pdf export | GAP: `pdf` package reads only; keep `md`, return "not ported yet" for docx/pdf |
| Dynamic Python plugin import | dashboard plugin routers, SDK packages | GAP: no dynamic loading; plugin design belongs to the extensions area |
| Node, pnpm, uv, CPython | build and runtime of the Python product | not needed |

## 7. Oracles

Best first. Paths exist in the pinned checkout; none were run for this map.

1. `tests/fixtures/update_marker_corpus.json` with `tests/hermes_cli/test_update_marker_corpus.py`: language-neutral (51 judge, 10 release, 6 contract cases).
2. `tests/fixtures/gateway_connections/normalize_cases.json`: language-neutral normalizer cases.
3. `tests/hermes_cli/serve_handler_ledger.json`: 728 handler entries; use it to check route coverage.
4. `tests/hermes_cli/test_dashboard_auth_*.py`: gate, cookies, middleware, native flow, password login, next-path safety, audit.
5. `tests/hermes_cli/test_web_server*.py` (70 files) and `tests/dashboard/`.
6. `tests/hermes_cli/test_gateway*.py` (178 files), `tests/gateway/`.
7. `tests/hermes_cli/test_update*.py` (163 files), `evals/update_pipeline/`.
8. `tests/hermes_cli/test_config_migration*.py` (16 files).
9. `tests/hermes_cli/test_local_runtime*.py` (GGUF, hardware budget, supervisor, recovery).
10. `tests/hermes_cli/test_shared_metrics*.py` (35 files) and the v4 JSON schema.
11. `tests/docker/`, `tests/hermes_cli/test_container_boot.py`.
12. `tests/test_batch_runner_*.py`, `tests/test_trajectory_compressor_async.py`.
13. `tests/pm/` (downloader and store cases only).
14. `evals/shared_gateway/cases.json`, `evals/webhook_auth/`, `evals/dashboard_auth/`.

## 8. Slices

Paths are proposals; the orchestrator owns the workspace layout. Line estimates assume about 0.7 Blood lines per upstream non-test line of the ported files. That ratio is an assumption, not a measurement. Ported or merged upstream files total about 163k lines.

| # | Slice | Proposed Blood paths | Checklist ids | Needs | Est. Blood lines |
|---|---|---|---|---|---|
| S1 | HTTP server core: lifecycle, request boundary, auth gate, static, profile scoping | `packages/server/` | 407-440, 473-507, 774 | core, config | 7,000 |
| S2 | Login flows, providers, native-app tokens | `packages/dashauth/` | 388-399, 441-458 | S1 | 5,000 |
| S3 | WebSockets: pty, host terminal, sidecar, relay, audio, display | `packages/server/ws/` | 33-37, 459-472 | S1, S2, gateway runtime | 4,000 |
| S4 | REST: config, env, sessions, status, models, OAuth, profiles, delegation | `packages/server/api_core/` | 44-59, 97-100, 225-240, 270-290, 294-312, 330-349 | S1, state, llm | 8,000 |
| S5 | REST: files, git, audio, uploads, transfer, display, UI prefs | `packages/server/api_files/` | 16-27, 106-128, 144-165, 291-292, 363-374, 403-406 | S1 | 6,000 |
| S6 | REST: cron, MCP, messaging, skills, tools, memory, ops, actions, analytics, dashboard UI | `packages/server/api_manage/` | 1-15, 32, 60-96, 101-105, 166-168, 187-224, 241-268, 313-329, 350-362, 400-402 | S1, tools, cron, extensions | 9,000 |
| S7 | Webapp remote access and saved connections | `packages/remote/` | 38-43, 129-143, 269, 293, 375-387, 572-576 | S1, S2 | 8,000 |
| S8 | Gateway CLI and service management (systemd, launchd, Windows, s6) | `packages/service/` | 508-571 | gateway runtime, CLI | 15,000 |
| S9 | `gateway migrate` (multiplex, backends) | `packages/service/migrate/` | 775-787, 28-31 | S8. Droppable if no upstream install is ever converted | 6,000 |
| S10 | Setup wizard and classic-CLI client lines | CLI owner's package | 577-584 | S8, CLI | 1,500 |
| S11 | Update: lock, receipts, channels, refusals, gateway pause/restart/verify, binary swap | `packages/update/` | 585-624 | S8 | 6,000 |
| S12 | Config migrations and `hermes migrate` | `packages/migrate/` | 625-675 | config | 2,500 |
| S13 | Tool store (downloader, lock, store) | `packages/toolstore/` | 702-711 | core | 2,000 |
| S14 | Local runtime | `packages/localrt/` | 169-186, 676-701 | S13, llm | 4,500 |
| S15 | Shared metrics and monitoring | `packages/metrics/` | 751-764 | config, state | 6,000 (much less if not collected) |
| S16 | Container image, boot reconcile, installers | `docker/`, release tooling (shell is banned in the product tree) | 712-733 | S8, S11 | 1,200 |
| S17 | Batch runner and trajectory compressor | `packages/batch/` | 734-750 | agent, llm | 1,400 |
| S18 | Plugin SDK host | with the extensions area | 765-773 | extensions | 3,000 |

Order: S1, S2, then S4/S5/S6 in parallel; S3 and S7 after S2; S13 before S14; S8 before S9, S10, S11; S12, S17 any time; S15, S16, S18 last. Total about 96,000 Blood lines. That is below 0.7 x 163k (about 114,000) because update, metrics, migrations and installer code shrinks most in a single binary; treat 96k-115k as the range.

## 9. Traps

- `--insecure` is accepted and ignored. Do not restore it (OPS-410).
- RFC1918, CGNAT and link-local binds are public; only localhost, 127.0.0.1 and ::1 skip the gate. A public `dashboard.public_url` engages the gate even on loopback, except for Desktop-spawned serves (OPS-408, 409).
- Middleware order is a security property: peer pass, native ticket, token routes, cookie/bearer gate, then host check (OPS-426).
- Client IP for login rate limits never comes from X-Forwarded-For (OPS-444).
- Socket-named tickets open only their socket; host-terminal, relay and plugin sockets refuse generic tickets (OPS-461).
- A relay upstream 401 is turned into 409 `relay_reconnect` so the browser does not sign itself out (OPS-503).
- The local API key and port are stable across restarts on purpose: sessions persist them (§3.8).
- A health 200 from llama-server is not readiness; the generation probe is (§3.8).
- llama-server reads the key file byte for byte, so a hand-edited file falls back to argv (`supervisor.py:220-228`).
- Update liveness is pid plus creation time, never marker age (except v1) (§3.6). A PID check alone steals or keeps locks wrongly.
- POSIX update never kills a busy gateway without `--force` (§3.6).
- Migration steps rewrite a value only while it equals the old default. An unstamped config gets only legacy-key steps, and steps 46 and 50 rerun regardless of stamp (§3.7).
- Container boot treats `draining`/`degraded` as running but not `starting`/`startup_failed`, to avoid both stuck gateways and crash loops (§3.10).
- Shared metrics default off; the endpoint is deliberately not env-overridable; withdrawal closes the consent window at the last confirmed time, not now (§3.14).
- Delivery-health rows never open a metrics package, so sending cannot trigger more sending (§3.14).
- `gateway service-status` answers before logging or boot maintenance, so it must not create anything under HERMES_HOME (`gateway_runtime_cli.py`).
- `gateway-connections.json` has two writers (Desktop and the server): keep the revision and lock rules and carry unknown quarantine keys (§4).
- Compressor boundaries must not separate a tool response from its call (§3.13).
- Licence: never embed a Nous registered OAuth client ID or secret; the `nous` provider already reads its client id from `dashboard.oauth.client_id` / `HERMES_DASHBOARD_OAUTH_CLIENT_ID` (`plugins/dashboard_auth/nous/__init__.py:4-6`). The asset mirror and telemetry endpoints are Nous Research's services. Whether the port may send to their telemetry endpoint or mirror is UNKNOWN and needs an owner decision.

### Open UNKNOWNs

- Must the port load an existing upstream HERMES_HOME? It decides §3.7, `left_core_migration/`, `memory_provider_migration.py` and S9.
- `scripts/desktop-update/`: Desktop area or nobody.
- Comment-preserving YAML writes, ConPTY, multipart parsing, SO_PEERCRED and SOCKS support in Blood (§6).
- Basic-auth stored password hash format versus Blood's Argon2 (§6).
- Error lists in §3.1 cover errors raised inside the handlers; errors raised deeper in shared helpers may be missing.
- A number of line references in §3.2-§3.17 point at a whole file or an approximate range; confirm before copying constants.
