# extensions (EXT)

> Upstream commit 932ca7f. All paths are upstream-relative.

## 1. Purpose

Everything that adds behaviour to Hermes without editing its core: the plugin system, hooks, the plugin SDK, bundled non-platform / non-model / non-media plugins, the plugin catalog, skills (format, tools, hub, trust, curator), and persona surfaces (SOUL.md, personalities, pets).
Out of scope: `plugins/platforms`, `plugins/model-providers`, and `plugins/{browser,computer_use,web,image_gen,video_gen}` (tools-edge).
Running third-party Python plugins has no Blood equivalent; that runtime model is a design decision this map does not take.

## 2. Files

Line counts are non-test `wc -l`.

### 2.1 Plugin system core

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| hermes_cli/plugins.py | 1766 | PluginManager, hook names, discovery sweep, directive helpers | port |
| hermes_cli/plugins_dispatch.py, plugins_registrars.py, plugins_injection.py, plugin_command_dispatch.py, plugin_events.py | 1031+194+71+41+313 | hook/middleware/event dispatch, prompt sections, injection | port |
| hermes_cli/plugins_manifest.py, plugins_discovery.py, plugins_provenance.py, plugin_identity.py | 710+350+142+343 | manifest parsing, sources, gating, identity | port |
| hermes_cli/plugins_context.py, plugins_capability_ctx.py, plugins_content.py, plugin_rpc.py, plugin_session.py, plugin_messages.py, plugin_media.py | 1377+143+103+87+221+217+259 | the `ctx` object handed to plugins | port |
| hermes_cli/plugins_loader.py, plugins_ledger.py, plugins_load_guard.py, plugins_activation.py, plugins_activation_live.py, plugins_revision.py, plugins_session_env.py | 1089+375+43+427+137+77+93 | import, load timeout, registration ledger and unload, live reload | port behaviour (unload/reload); Python import mechanics drop |
| hermes_cli/plugins_state.py, plugins_overrides.py, plugin_capabilities.py, plugins_admission.py | 231+106+253+169 | per-plugin settings/state, capability consent | port |
| hermes_cli/plugins_idle_tasks.py, plugins_cadence.py, plugins_aux_tasks.py | 394+455+60 | idle tasks, cadence, auxiliary model slots | port |
| hermes_cli/plugin_compat.py, plugin_deps_rebuild.py, plugin_install_phase.py | 22+168+12 | Python dependency/env glue | drop: Python packaging glue |
| hermes_cli/relay_plugin_cutover.py, relay_plugin_migrate.py | 42+252 | migration off the removed NeMo relay plugin | drop: migration from a release the port never had |
| hermes_cli/codex_runtime_plugin_migration.py | 577 | writes Codex app-server config from Hermes MCP/plugin config | packages/runtimes/migrate.blood (LLM-151) |
| hermes_cli/auth_oauth_pkce_plugin.py, auth_plugin_providers.py | 780+458 | auth for model-provider plugins | merge into llm area (auth) |

### 2.2 Install, catalog, CLI

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| hermes_cli/subcommands/plugins.py | ~200 | `hermes plugins` argparse tree | port |
| hermes_cli/plugins_cmd.py, plugins_cmd_{install,git,update,update_all,remove,toggle,listing,inspect,catalog,capabilities}.py (11 files) | 1589+174+1225+441+200+1207+249+283+355+457+165 | install, update, remove, list, enable, inspect, catalog commands | port |
| hermes_cli/plugins_install_scan.py, plugins_install_scan_context.py | 577+800 | static security scan of a plugin before install | port |
| hermes_cli/plugins_updates.py, plugins_auto_update.py, plugins_transaction.py | 492+289+286 | update checks, auto update, atomic swap | port |
| hermes_cli/plugin_catalog.py, plugin_catalog_presence.py, plugin_catalog_store.py, plugin_cards.py, plugin_choices.py | 971+195+102+146+141 | curated catalog client, kill list, cards | port |
| hermes_cli/plugins_cmd_capabilities.py, _catalog, _inspect, _listing, _remove, _toggle, _update, _update_all (names of the files above) | in row above | subcommand bodies | port |
| hermes_cli/plugin_validate_core_override.py, _desktop, _locales, _private_imports; plugins_settings/cli.py, fields.py | in rows above | validator checks; settings CLI and field schema | port; Python-AST checks re-target |
| hermes_cli/memory_provider_migration.py | 570 | moves a user off a memory provider that left core onto its catalog plugin | drop: migration from a release the port never had |
| pm/plugin_declarations.py, plugin_eviction.py, plugin_inputs.py | 1147+481+71 | plugin Python build declarations and venv members; eviction of plugins that no longer fit | drop Python packaging; keep "an update must not die on an unfit plugin: disable it and say so" for the port's runtime |
| hermes_cli/plugin_packs.py | 589 | shareable plugin sets (`hermes-pack.yaml`) | port |
| hermes_cli/plugins_settings/ | 12+296+178 | `hermes plugins config` | port |
| hermes_cli/plugin_dev.py, plugin_validate*.py | 525+1006+622+189+112+406 | author tooling: doctor, validate, private-import lint | port validate/doctor; Python-AST lint (private_imports, core_override) drop or re-target: it lints Python source |
| hermes_cli/default_plugins.py, default_plugins_ensure.py | 892+786 | seed/refresh the default plugin set | port |
| hermes_cli/agent_plugins.py | 600 | portable `plugin.json` plugins (skills + MCP) | port |
| hermes_cli/desktop_plugin_halves.py, desktop_plugin_install.py, web_server_plugin_profiles.py, web_server_plugin_remount.py, web_routers/desktop_plugins.py | 641+209+320+181+160 | plugin UI halves for dashboard/desktop | port with server-ops |
| hermes_cli/gateway_plugin_commands.py | 472 | `/plugins` in chat | port |
| plugin-catalog/ | data | catalog entry YAMLs, removed.yaml, README | consume as remote data; entries pin Python plugins |

### 2.3 Isolation host, OAuth, SDK

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| hermes_cli/plugin_host.py, plugin_host_child.py, plugin_host_wire.py, plugin_host_profiles.py, plugin_host_http_auth.py, plugin_isolation.py, plugin_isolation_audit.py | 1175+1103+547+296+23+402+243 | run plugins in a child process over a wire protocol | port (basis for any out-of-process runtime) |
| hermes_cli/plugin_oauth.py, plugin_provider_requests.py | 1013+389 | plugin-declared OAuth logins, provider requests | port |
| hermes_cli/plugin_sdk/ (26 files) | ~7100 | host side of the SDK | port behaviour, merge into the ctx module |
| hermes_sdk/ (23 files) | ~9900 (incl. testing.py 1280) | public plugin API: types, decorators, hook payloads | port types/contracts; testing.py is a test harness |
| hermes_cli/skill_catalog/installed.py, validation.py (listed in §2.9 group) ; plugin_sdk/{adapters,backends,cli_aliases,cli_input,cron,delivery,facts,model,model_host,model_publish,platform,platform_entry,policy,runtime,services,sessions,surface}.py | in rows above | host side of each SDK family | port behaviour with the ctx surface; model/platform families with llm/platforms owners |
| hermes_sdk/{gemini,ids,invocation,jobs,models,platform,projection,services,surface,terminal,tools}.py | 108+32+72+85+352+493+388+1586+118+89+575 | SDK contracts by family (included in the hermes_sdk total) | port contracts; gemini/model families with llm, platform with platforms |
| hermes_cli/data/plugin_api.json | data | pinned public API surface | port as contract fixture |

### 2.4 Hooks outside plugins

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| agent/shell_hooks/ | 72+386+312+610+130+156+219+124 | config-declared command hooks, consent, rewake | port |
| agent/outbound_webhooks.py | ~560 | `hooks.outbound` HTTP notifications | port |
| gateway/hooks.py | 168 | `~/.hermes/hooks/<name>/` gateway event hooks (handler.py) | port events; Python handler loading needs a new handler format (design) |
| agent/api_request_hooks.py, auxiliary_hooks.py, plugin_stream_hooks.py, provider_route_hooks.py, verify_hooks.py, hook_output_spill.py | 198+342+187+174+56+146 | hook emit sites and output spill | merge into dispatch |
| hermes_cli/hooks.py, subcommands/hooks.py, subcommands/webhook.py, hermes_cli/webhook.py | 453+45+85+521 | `hermes hooks`, `hermes webhook` CLI | port (webhook CLI belongs to gateway) |
| gateway/run_inbound_hooks.py, session_prompt_hooks.py, webhook_targets.py, plugin_*.py, run_plugin_*.py, session_plugin_rpc.py | 508+175+34+235+83+120+174+520+175+435+125 | gateway side of plugin hooks, commands, cards, injection, rewire | merge into gateway area |
| approval/human_input_hooks.py | 89 | `on_human_input_request` / `_resolved` around every blocking prompt | port with the approval owner |
| providers/plugin_reload.py, terminal_backends/plugin_secret_env.py | 369+81 | hot-swap of user provider plugins; env names plugins keep secrets under | llm area; tools-core (env scrubbing) |
| tools/human_input_hooks.py, tools/plugin_guard.py | 34+34 | generated import-compat shims | drop |
| hermes_cli/dashboard_auth/plugin_activation.py | 20 | backend process credential authorizes only the cross-process plugin activation POST | port with dashboard auth |
| tui_gateway/methods_plugin_catalog.py, methods_tools_plugin_commands.py, methods_tools_plugin_servers.py, plugin_inject.py, contracts/tools_mcp_plugins.py (plugin and skill parts) | 45+63+120+101 (+ part of 1024) | RPC behind Plugins/Skills hubs; TUI host for `inject_message` | port with server-ops/tui; behaviour in §3.34 |
| agent/memory_provider.py, memory_manager_tools.py, agent_init_memory_provider.py | 343+180+168 | memory provider base class, its tools, resolution at agent init | port the contract; merge into agent-core memory |
| agent/context_engine/{contract,host,__init__}.py | 473+314+35 | context-engine contract and host | agent-core owns compaction; this area supplies registration |
| gateway/plugin_cards.py, plugin_messages.py, plugin_command_choice.py, plugin_keyless_inject.py, run_plugin_injection.py, run_plugin_platforms.py, run_plugin_rewire.py | in row above (235+174+83+120+520+175+435) | chat-side cards, editable posts, choices, injection, rewire | merge into gateway area |
| cron/blueprint_catalog.py, hermes_cli/blueprint_cmd.py | 808+254 | Automation Blueprints and `/blueprint` | cron owner; only plugin/skill blueprints (§3.33) are this area's |
| agent/agent_init_plugin_deps.py, auxiliary_plugin_oauth.py, credential_pool_plugin.py, plugin_live_notes.py, plugin_llm.py, plugin_session_fork.py | 51+45+374+82+655+614 | agent side of ctx.llm, fork_session, credential pools | port (plugin_llm, session_fork); rest merge into llm/agent-core |

### 2.5 Bundled plugins (`plugins/`)

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| plugins/__init__.py, plugin_loader.py, plugin_storage.py, plugin_utils.py | 1+430+47+64 | shared loader for single-select kinds, data dirs | port storage; loader merges into discovery |
| plugins/AGENTS.md | doc | plugin policy | drop: repo contributor doc |
| plugins/memory/ | 793+150+117 | memory-provider discovery, config schema, recall query rewrite (no providers in tree) | port |
| plugins/context_engine/ | 171 | context-engine discovery (no engines in tree) | port |
| plugins/cron_providers/ | 116+228+85+28+98+9 | cron scheduler provider discovery + `chronos` managed cron | port discovery; chronos port (NAS-hosted only) |
| plugins/secret_store/ | 100 | secret-store provider discovery | port |
| plugins/delegation/default/ | 41+5 | default delegation backend | merge into agent-core delegation |
| plugins/config_backends/remote/ (+vendor fixtures) | ~1734 | remote config backend client | port |
| plugins/config_backends/remote/destination.py, values.py | 103+132 (in the ~1734) | backend URL policy; value merge | port |
| plugins/config_backends/remote/vendor/SOURCE.json, vendor/conformance/*.json | data | pinned protocol conformance fixtures | keep as test fixtures (oracle) |
| plugins/cron_providers/chronos/_nas_client.py, settings.py, verify.py | 85+28+98 | managed-cron client, settings, callback JWT verification | port with chronos |
| plugins/dashboard_auth/{basic,drain,nous,self_hosted,session_token}, _shared.py | 451+157+254+333+156+417 | dashboard/API auth providers | port (with server-ops) |
| plugins/disk-cleanup/ | ~700 | tracks and deletes agent-created temp files; `/disk-cleanup` | port |
| plugins/security-guidance/ | 147+204 | warns/blocks on risky code patterns in writes; Apache-2.0 (LICENSE, NOTICE) | port; keep licence and notice |
| plugins/hermes-achievements/ | 903 py + 726 js + 146 css + manifest | dashboard tab: achievements from session history | port API; `dist/` JS/CSS is frontend (see note) |
| plugins/kanban/ | 1973 py + 4913 js + 1611 css + service 32 | dashboard tab over the kanban core | port API; `dist/` frontend; systemd unit belongs to server-ops |
| plugins/observability | 0 | does not exist in this tree; the NeMo relay plugin was removed | nothing to port |
| plugins/{browser,computer_use,web,image_gen,video_gen} | 515+151+3043+3269+3735 | media backends | tools-edge area |
| plugins/model-providers | 2293 | model providers | llm area |
| plugins/platforms | 64542 | messaging adapters | platforms area |

The dashboard `dist/*.js` files are shipped UI bundles with no source in the plugin; whether the port serves them unchanged or rewrites them in Blood UI is a design decision (CLAUDE.md forbids TypeScript in the product tree).

### 2.6 `skills/` (43 skills)

Disposition for every row: ship `SKILL.md` and non-executable support files unchanged as data (keep any LICENSE/NOTICE); port each listed script to Blood.

| skill (under `skills/`) | SKILL.md lines | other files | scripts: count / lines | what it does |
|---|---|---|---|---|
| apple/apple-notes | 94 | 0 | 0 / 0 | Manage Apple Notes via memo CLI: create, search, edit. |
| apple/apple-reminders | 130 | 0 | 0 / 0 | Apple Reminders via remindctl: add, list, complete. |
| apple/findmy | 131 | 0 | 0 / 0 | Track Apple devices/AirTags via FindMy.app on macOS. |
| apple/imessage | 102 | 0 | 0 / 0 | Send and receive iMessages/SMS via the imsg CLI on macOS. |
| autonomous-ai-agents/claude-code | 754 | 0 | 0 / 0 | Delegate coding to Claude Code CLI (features, PRs). |
| autonomous-ai-agents/codex | 151 | 0 | 0 / 0 | Delegate coding to OpenAI Codex CLI (features, PRs). |
| autonomous-ai-agents/computer-use | 83 | 1 | 0 / 0 | Drive desktop apps using screenshots and UI controls. |
| autonomous-ai-agents/hermes-agent | 266 | 20 | 2 / 148 | Change how you or this app behave; set up and extend Hermes. |
| creative/architecture-diagram | 148 | 1 | 0 / 0 | Dark-themed SVG architecture/cloud/infra diagrams as HTML. |
| creative/ascii-video | 248 | 9 | 0 / 0 | ASCII video: convert video/audio to colored ASCII MP4/GIF. |
| creative/baoyu-infographic | 237 | 46 | 0 / 0 | Infographics: 21 layouts x 21 styles (信息图, 可视化). |
| creative/claude-design | 650 | 0 | 0 / 0 | Design one-off HTML artifacts (landing, deck, prototype). |
| creative/humanizer | 647 | 1 | 0 / 0 | Humanize text: strip AI-isms and add real voice. |
| creative/manim-video | 278 | 15 | 1 / 14 | Manim CE animations: 3Blue1Brown math/algo videos. |
| creative/p5js | 558 | 12 | 4 / 509 | p5.js sketches: gen art, shaders, interactive, 3D. |
| creative/popular-web-designs | 213 | 54 | 0 / 0 | 54 real design systems (Stripe, Linear, Vercel) as HTML/CSS. |
| creative/songwriting-and-ai-music | 308 | 0 | 0 / 0 | Songwriting craft and Suno AI music prompts. |
| devops/sdlc-review | 181 | 0 | 0 / 0 | Review Kanban handoffs and route verified outcomes. |
| email/email-inbox-triage | 97 | 0 | 0 / 0 | Triage an inbox: prioritize threads, draft replies safely. |
| email/himalaya | 306 | 2 | 0 / 0 | Himalaya CLI: IMAP/SMTP email from terminal. |
| media/youtube-content | 96 | 1 | 1 / 124 | YouTube transcripts to summaries, threads, blogs. |
| note-taking/obsidian | 68 | 0 | 0 / 0 | Read, search, create, and edit notes in the Obsidian vault. |
| productivity/document-to-action-items | 81 | 0 | 0 / 0 | Extract cited obligations, deadlines, tasks from documents. |
| productivity/maps | 195 | 0 | 1 / 1297 | Geocode, POIs, routes, timezones via OpenStreetMap/OSRM. |
| productivity/meeting-action-items | 87 | 0 | 0 / 0 | Turn meeting notes into cited decisions, owners, tickets. |
| productivity/microsoft-office | 177 | 7 | 26 / 7116 | Create, read, and edit Word, PowerPoint, and Excel files. |
| productivity/pdf | 165 | 4 | 16 / 2099 | PDF files: create, read, merge, fill, OCR, edit text. |
| productivity/product-price-monitor | 79 | 0 | 0 / 0 | Watch product, flight, or listing prices; alert on target. |
| productivity/teams-meeting-pipeline | 128 | 0 | 0 / 0 | Teams meeting summaries, job replay, Graph subscriptions. |
| productivity/weekly-review-planning | 81 | 0 | 0 / 0 | Weekly reset: commitments, stalled work, next-week plan. |
| research/arxiv | 290 | 0 | 1 / 145 | Search arXiv papers by keyword, author, category, or ID. |
| research/competitor-news-monitor | 88 | 0 | 0 / 0 | Watch named companies for material news; cited digests. |
| research/grounded-citations | 293 | 3 | 5 / 1993 | Ground answers and documents in cited, verifiable sources. |
| social-media/xurl | 436 | 0 | 0 / 0 | X/Twitter via xurl CLI: raw post search, posting, DM, media. |
| software-development/codebase-inspection | 116 | 0 | 0 / 0 | Inspect codebases w/ pygount: LOC, languages, ratios. |
| software-development/dogfood | 171 | 2 | 0 / 0 | Exploratory QA of web apps: find bugs, evidence, reports. |
| software-development/github | 56 | 14 | 2 / 132 | GitHub via gh CLI: PRs, issues, reviews, repos, auth. |
| software-development/requesting-code-review | 298 | 0 | 0 / 0 | Pre-commit review: security scan, quality gates, auto-fix. |
| software-development/simplify-code | 270 | 0 | 0 / 0 | Parallel 4-agent cleanup of recent code changes. |
| software-development/spike | 197 | 0 | 0 / 0 | Throwaway experiments to validate an idea before build. |
| software-development/systematic-debugging | 411 | 0 | 0 / 0 | 4-phase root cause debugging: understand bugs before fixing. |
| software-development/test-driven-development | 362 | 0 | 0 / 0 | TDD: enforce RED-GREEN-REFACTOR, tests before code. |
| web/blocked-page-recovery | 137 | 0 | 1 / 241 | Use when a fetch fails: 403/429, paywall, WAF, bot wall. |

Outside any skill: 10 category `DESCRIPTION.md` files (port as data); also `skills/AGENTS.md`, `skills/index-cache/anthropics_skills_skills_.json`, `skills/index-cache/lobehub_index.json`, `skills/index-cache/openai_skills_skills_.json`.

### 2.7 `optional-skills/` (142 skills)

Same disposition as 2.6; these install on demand through the `official` source.

| skill (under `optional-skills/`) | SKILL.md lines | other files | scripts: count / lines | what it does |
|---|---|---|---|---|
| autonomous-ai-agents/agent-merge-conflict-arbiter | 158 | 0 | 0 / 0 | Neutral arbiter for merge conflicts between two agents. |
| autonomous-ai-agents/antigravity-cli | 241 | 1 | 0 / 0 | Operate the Antigravity CLI (agy): plugins, auth, sandbox. |
| autonomous-ai-agents/blackbox | 143 | 0 | 0 / 0 | Delegate coding tasks to the Blackbox AI multi-model CLI. |
| autonomous-ai-agents/dynamic-workflow | 200 | 0 | 0 / 0 | Plan-in-code fan-outs, adversarial verification, waves. |
| autonomous-ai-agents/grok | 308 | 0 | 0 / 0 | Delegate coding to xAI Grok Build CLI (features, PRs). |
| autonomous-ai-agents/opencode | 219 | 0 | 0 / 0 | Delegate coding to OpenCode CLI (features, PR review). |
| autonomous-ai-agents/openhands | 149 | 0 | 0 / 0 | Delegate coding to OpenHands CLI (model-agnostic, LiteLLM). |
| blockchain/evm | 211 | 0 | 1 / 1508 | Read-only EVM client: wallets, tokens, gas across 8 chains. |
| blockchain/hyperliquid | 211 | 0 | 1 / 1661 | Hyperliquid market data, account history, trade review. |
| blockchain/solana | 208 | 0 | 1 / 698 | Query Solana wallets, tokens, txs, and NFTs in USD. |
| communication/one-three-one-rule | 97 | 0 | 0 / 0 | 1-3-1 decision briefs: problem, three options, one pick. |
| creative/ai-presenter-video | 196 | 5 | 3 / 495 | Make a verified AI presenter video from script + image. |
| creative/anatomy | 215 | 16 | 50 / 27601 | Explain an idea as an interactive isometric machine figure. |
| creative/archify | 52 | 0 | 0 / 0 | Validated interactive HTML diagrams, upstream-maintained. |
| creative/ascii-art | 322 | 0 | 0 / 0 | ASCII art: pyfiglet, cowsay, boxes, image-to-ascii. |
| creative/auteur | 179 | 17 | 9 / 3015 | Design and build cinematic, award-level web pages. |
| creative/baoyu-article-illustrator | 207 | 34 | 0 / 0 | Article illustrations: type × style × palette consistency. |
| creative/baoyu-comic | 247 | 34 | 0 / 0 | Knowledge comics (知识漫画): educational, biography, tutorial. |
| creative/brag | 59 | 0 | 0 / 0 | Project launch video via Hyperframes, upstream-maintained. |
| creative/brag-slim | 46 | 0 | 0 / 0 | Launch video from a project or URL, upstream-maintained. |
| creative/comfyui | 611 | 15 | 17 / 5436 | Generate images, video, and audio via diffusion workflows. |
| creative/concept-diagrams | 362 | 19 | 0 / 0 | Generate flat, minimal educational SVG visuals as HTML. |
| creative/creative-ideation | 177 | 27 | 0 / 0 | Generate ideas via named methods from creative practice. |
| creative/design-md | 220 | 1 | 0 / 0 | Author/validate/export Google's DESIGN.md token spec files. |
| creative/draw-your-font | 154 | 1 | 0 / 0 | Turn a handwriting photo into an installable TTF font. |
| creative/dream-loop | 282 | 1 | 0 / 0 | Build stunning 3D scenes via a concept-art fidelity loop. |
| creative/excalidraw | 199 | 3 | 1 / 133 | Hand-drawn Excalidraw JSON diagrams (arch, flow, seq). |
| creative/heartmula | 173 | 0 | 0 / 0 | HeartMuLa: Suno-like song generation from lyrics + tags. |
| creative/hyperframes | 208 | 6 | 1 / 135 | Render MP4/WebM videos from HTML compositions. |
| creative/impeccable | 42 | 0 | 0 / 0 | Frontend design guidance, upstream-maintained (impeccable). |
| creative/ip-as-logo | 155 | 1 | 0 / 0 | Design minimal cute IP mascot marks readable at 32px. |
| creative/kanban-video-orchestrator | 208 | 8 | 3 / 884 | Plan and run multi-agent video production pipelines. |
| creative/meme-generation | 130 | 3 | 1 / 470 | Create meme PNGs from templates with Pillow text overlay. |
| creative/mono-color | 143 | 10 | 0 / 0 | Generate one- or two-ink editorial print poster images. |
| creative/pixel-art | 220 | 2 | 4 / 674 | Pixel art w/ era palettes (NES, Game Boy, PICO-8). |
| creative/pretext | 220 | 3 | 0 / 0 | Build creative browser demos with DOM-free text layout. |
| creative/simple-english | 347 | 2 | 0 / 0 | Rewrite text to ASD-STE100 Simplified Technical English. |
| creative/sketch | 224 | 0 | 0 / 0 | Throwaway HTML mockups: 2-3 design variants to compare. |
| creative/social-media-content-calendar | 70 | 0 | 0 / 0 | Plan multi-platform social campaigns: briefs to posting. |
| creative/system-atlas | 89 | 4 | 2 / 189 | Build explorable isometric architecture atlases as HTML. |
| creative/tldraw-offline | 278 | 0 | 3 / 257 | Drive and script tldraw offline canvases with an agent. |
| creative/unreal-mcp | 256 | 5 | 0 / 0 | Automate Unreal Engine editor scenes, actors, and renders. |
| data-science/jupyter-notebook | 178 | 0 | 0 / 0 | Iterative Python via live Jupyter kernel (hamelnb). |
| devops/actual-setup | 147 | 1 | 0 / 0 | Set up Actual Computer (actual.inc) inference in Hermes. |
| devops/docker-management | 282 | 0 | 0 / 0 | Manage Docker containers, images, volumes, and Compose. |
| devops/hermes-s6-container-supervision | 183 | 0 | 0 / 0 | Modify or debug s6 services in the Hermes Docker image. |
| devops/inference-sh-cli | 156 | 4 | 0 / 0 | Run 150+ AI apps (image, video, LLM) via inference.sh CLI. |
| devops/pinggy-tunnel | 308 | 0 | 0 / 0 | Zero-install localhost tunnels over SSH via Pinggy. |
| devops/setup-wizard-generator | 116 | 0 | 1 / 204 | Generate a bash wizard guiding a human through manual setup. |
| devops/watchers | 107 | 0 | 4 / 574 | Poll RSS, JSON APIs, and GitHub with watermark dedup. |
| dogfood/adversarial-ux-test | 191 | 0 | 0 / 0 | Roleplay a hostile user to find and triage UX pain points. |
| email/agentmail | 95 | 5 | 0 / 0 | Use when an agent needs AgentMail CLI email inboxes. |
| finance/3-statement-model | 433 | 3 | 0 / 0 | Build integrated IS/BS/CF financial workbooks in Excel. |
| finance/comps-analysis | 662 | 0 | 0 / 0 | Build comparable-company valuation workbooks in Excel. |
| finance/dcf-model | 1270 | 2 | 1 / 291 | Build discounted cash flow valuation workbooks in Excel. |
| finance/excel-author | 276 | 0 | 1 / 88 | Build auditable financial workbooks headless via openpyxl. |
| finance/lbo-model | 291 | 0 | 0 / 0 | Build leveraged buyout workbooks with IRR/MOIC in Excel. |
| finance/merger-model | 144 | 0 | 0 / 0 | Build M&A accretion/dilution workbooks in Excel. |
| finance/polymarket | 78 | 1 | 1 / 284 | Query Polymarket: markets, prices, orderbooks, history. |
| finance/pptx-author | 205 | 0 | 0 / 0 | Build PowerPoint decks headless with python-pptx. |
| finance/stocks | 95 | 0 | 1 / 750 | Stock quotes, history, search, compare, crypto via Yahoo. |
| gaming/minecraft-modpack-server | 185 | 0 | 0 / 0 | Host modded Minecraft servers (CurseForge, Modrinth). |
| gaming/pokemon-player | 220 | 0 | 0 / 0 | Play Pokemon via headless emulator + RAM reads. |
| health/fitness-nutrition | 251 | 1 | 2 / 293 | Workout planning, macros, and body metrics via wger/USDA. |
| health/neuroskill-bci | 454 | 3 | 0 / 0 | Use live BCI cognitive and mood state from NeuroSkill. |
| mcp/fastmcp | 300 | 1 | 4 / 242 | Build, test, and deploy Python MCP servers. |
| mcp/mcp-oauth-remote-gateway | 371 | 1 | 1 / 189 | Manual OAuth for remote MCP servers on headless gateways. |
| mcp/mcporter | 123 | 0 | 0 / 0 | List, auth, and call MCP servers/tools from the terminal. |
| media/gif-search | 91 | 0 | 0 / 0 | Search/download GIFs from Tenor via curl + jq. |
| media/songsee | 83 | 0 | 0 / 0 | Audio spectrograms/features (mel, chroma, MFCC) via CLI. |
| mlops/accelerate | 352 | 3 | 0 / 0 | Run PyTorch training across GPUs with minimal changes. |
| mlops/chroma | 410 | 1 | 0 / 0 | Embedding database for RAG and semantic search. |
| mlops/evaluation/evaluating-llms-harness | 499 | 4 | 0 / 0 | lm-eval-harness: benchmark LLMs (MMLU, GSM8K, etc.). |
| mlops/faiss | 225 | 1 | 0 / 0 | Fast vector similarity search at billion scale. |
| mlops/flash-attention | 374 | 2 | 0 / 0 | Speed up long-sequence transformer training and inference. |
| mlops/inference/llama-cpp | 249 | 6 | 0 / 0 | llama.cpp local GGUF inference + HF Hub model discovery. |
| mlops/inference/serving-llms-vllm | 373 | 4 | 0 / 0 | vLLM: high-throughput LLM serving, OpenAI API, quantization. |
| mlops/lambda-labs | 549 | 2 | 0 / 0 | On-demand GPU cloud instances for ML training. |
| mlops/modal | 351 | 2 | 0 / 0 | Serverless GPU cloud for ML jobs and model APIs. |
| mlops/models/segment-anything-model | 506 | 2 | 0 / 0 | SAM: zero-shot image segmentation via points, boxes, masks. |
| mlops/nemo-curator | 401 | 2 | 0 / 0 | Curate LLM training data: dedupe, filter, PII redaction. |
| mlops/obliteratus | 342 | 5 | 0 / 0 | OBLITERATUS: abliterate LLM refusals (diff-in-means). |
| mlops/peft | 435 | 2 | 0 / 0 | Fine-tune large LLMs with LoRA on limited GPU memory. |
| mlops/pytorch-fsdp | 82 | 3 | 0 / 0 | Fully sharded data-parallel training for large models. |
| mlops/pytorch-lightning | 350 | 3 | 0 / 0 | Clean training loops with built-in distributed support. |
| mlops/research/dspy | 594 | 3 | 0 / 0 | DSPy: declarative LM programs, auto-optimize prompts, RAG. |
| mlops/saelens | 422 | 3 | 0 / 0 | Train sparse autoencoders to interpret model features. |
| mlops/simpo | 223 | 3 | 0 / 0 | Reference-free preference alignment, simpler than DPO. |
| mlops/slime | 468 | 2 | 0 / 0 | RL post-training for LLMs with Megatron and SGLang. |
| mlops/tensorrt-llm | 194 | 3 | 0 / 0 | High-throughput LLM inference on NVIDIA GPUs. |
| mlops/torchtitan | 388 | 4 | 0 / 0 | Pretrain LLMs at scale with PyTorch 4D parallelism. |
| mlops/training/axolotl | 166 | 4 | 0 / 0 | Axolotl: YAML LLM fine-tuning (LoRA, DPO, GRPO). |
| mlops/training/unsloth | 84 | 4 | 0 / 0 | Unsloth: 2-5x faster LoRA/QLoRA fine-tuning, less VRAM. |
| payments/stripe-link-cli | 184 | 0 | 0 / 0 | Agent payments via Stripe Link — cards, SPT, approvals. |
| payments/stripe-projects | 120 | 0 | 0 / 0 | Provision SaaS services + sync creds via Stripe Projects. |
| productivity/box | 117 | 10 | 0 / 0 | Box manages cloud files, sharing, search, and metadata. |
| productivity/canvas | 98 | 0 | 1 / 160 | Fetch Canvas LMS courses and assignments via API token. |
| productivity/decision-questionnaire | 115 | 0 | 0 / 0 | Turn an unanswerable decision into a questionnaire doc. |
| productivity/google-workspace | 347 | 2 | 5 / 2060 | Gmail, Calendar, Drive, Docs, Sheets via gws CLI or Python. |
| productivity/here-now | 217 | 0 | 2 / 851 | Publish sites to {slug}.here.now and store files in Drives. |
| productivity/live-dashboard | 112 | 0 | 0 / 0 | Build self-updating dashboards from live sources. |
| productivity/memento-flashcards | 331 | 0 | 2 / 441 | Spaced-repetition flashcards: create, review, quiz, export. |
| productivity/property-listings | 105 | 0 | 0 / 0 | Present property and rental listings as desktop cards. |
| productivity/shop | 223 | 4 | 0 / 0 | Shop catalog search, checkout, order tracking, returns. |
| productivity/siyuan | 298 | 0 | 0 / 0 | Query and edit a SiYuan knowledge base via its API. |
| productivity/telephony | 418 | 0 | 1 / 1348 | Provision Twilio numbers, SMS/MMS, and AI outbound calls. |
| research/bioinformatics | 237 | 0 | 0 / 0 | Gateway to 400+ genomics and computational biology skills. |
| research/blogwatcher | 147 | 0 | 0 / 0 | Monitor blogs and RSS/Atom feeds via blogwatcher-cli tool. |
| research/darwinian-evolver | 199 | 0 | 3 / 550 | Evolve prompts/regex/SQL/code with Imbue's evolution loop. |
| research/domain-intel | 104 | 0 | 1 / 397 | Passive recon of subdomains, SSL certs, WHOIS, and DNS. |
| research/drug-discovery | 221 | 1 | 2 / 97 | Drug discovery: ChEMBL search, drug-likeness, interactions. |
| research/gitnexus-explorer | 229 | 0 | 1 / 116 | Serve an interactive codebase knowledge graph web UI. |
| research/llm-wiki | 518 | 1 | 0 / 0 | Karpathy's LLM Wiki: build/query interlinked markdown KB. |
| research/osint-investigation | 278 | 12 | 16 / 2871 | Follow the money via public records and sanctions data. |
| research/parallel-cli | 406 | 0 | 1 / 413 | Agent-native web search, deep research, and enrichment. |
| research/qmd | 443 | 0 | 0 / 0 | Hybrid local search over notes, docs, and transcripts. |
| research/research-paper-writing | 1626 | 55 | 0 / 0 | Write ML papers for NeurIPS/ICML/ICLR: design→submit. |
| research/rss-feeds | 101 | 0 | 1 / 251 | Read RSS, Atom, JSON feeds; discover feeds behind a page. |
| research/scrapling | 336 | 0 | 0 / 0 | Scrape sites with stealth browsing and Cloudflare bypass. |
| security/1password | 169 | 2 | 0 / 0 | Set up op CLI, sign in, and read or inject secrets. |
| security/godmode | 406 | 4 | 4 / 1901 | Jailbreak LLMs: Parseltongue, GODMODE, ULTRAPLINIAN. |
| security/oss-forensics | 426 | 6 | 1 / 313 | GitHub supply-chain forensics: recovery, IOCs, reporting. |
| security/sherlock | 192 | 0 | 0 / 0 | Find accounts for a username across 400+ platforms. |
| security/unbroker | 351 | 36 | 19 / 4192 | Remove your info from data-broker sites, by name or phone. |
| security/web-pentest | 335 | 7 | 1 / 126 | Authorized web pentest: recon, proof-based exploits, report. |
| smart-home/openhue | 112 | 0 | 0 / 0 | Control Philips Hue lights, scenes, rooms via OpenHue CLI. |
| social-media/reddit-reading | 128 | 0 | 1 / 317 | Read Reddit: subreddits, search, threads, users. No browser. |
| software-development/ast-grep | 288 | 8 | 5 / 1620 | AST-aware structural code search and rewrite via ast-grep. |
| software-development/code-wiki | 433 | 4 | 0 / 0 | Generate wiki docs + Mermaid diagrams for any codebase. |
| software-development/grill-me | 117 | 0 | 0 / 0 | Adversarial plan interview before implementation. |
| software-development/hermes-agent-skill-authoring | 214 | 0 | 0 / 0 | Author in-repo SKILL.md files: frontmatter and structure. |
| software-development/inspecting-hermes-desktop-dom | 159 | 0 | 0 / 0 | Read the live Hermes desktop DOM/CSS over CDP. |
| software-development/node-inspect-debugger | 319 | 0 | 0 / 0 | Debug Node.js via --inspect + Chrome DevTools Protocol CLI. |
| software-development/pr-lens | 145 | 4 | 0 / 0 | Draw code changes as animated architecture/data-flow SVGs. |
| software-development/python-debugpy | 385 | 0 | 0 / 0 | Debug Python: pdb REPL + debugpy remote (DAP). |
| software-development/rest-graphql-debug | 515 | 0 | 0 / 0 | Debug REST/GraphQL APIs: status codes, auth, schemas, repro. |
| software-development/subagent-driven-development | 354 | 2 | 0 / 0 | Execute plans via delegate_task subagents (2-stage review). |
| web-development/cloudflare-temporary-deploy | 127 | 0 | 1 / 122 | Deploy a Worker live, no account, via wrangler --temporary. |
| web-development/har-derived-api-client | 162 | 0 | 3 / 354 | Record a site's XHR into a HAR, derive an HTTP client. |
| web-development/page-agent | 190 | 0 | 0 / 0 | Embed an in-page natural-language GUI copilot in web apps. |
| web-development/publish-site | 157 | 0 | 0 / 0 | Versioned site deploys to GitHub/Cloudflare/Netlify Pages. |
| web-development/scrollcraft | 242 | 13 | 8 / 2705 | Premium scroll-driven landing pages; scroll = timeline. |

Outside any skill: 16 category `DESCRIPTION.md` files (port as data).

### 2.8 Executable helper scripts inside skills

252 files, 81094 lines: 239 non-test (76890 lines) and 13 test (4204 lines).
Non-test by language: Python 148 files / 39786 lines, JavaScript 58 files / 30045 lines, TypeScript 9 files / 2659 lines, shell 14 files / 2441 lines, TypeScript/React 8 files / 1533 lines, PowerShell 1 files / 235 lines, template 1 files / 191 lines.

Every non-test row is "port to Blood" unless the note says otherwise. Browser-side JavaScript/TypeScript (runs inside a page, a canvas, or a third-party renderer) cannot simply become a Blood CLI: flagged `FE` for a design decision.

| script | language | lines | note from header |
|---|---|---|---|
| optional-skills/blockchain/evm/scripts/evm_client.py | Python | 1508 | evm_client.py — EVM blockchain CLI tool for the Hermes Agent project. |
| optional-skills/blockchain/hyperliquid/scripts/hyperliquid_client.py | Python | 1661 | Hyperliquid CLI Tool for Hermes Agent |
| optional-skills/blockchain/solana/scripts/solana_client.py | Python | 698 | Solana Blockchain CLI Tool for Hermes Agent |
| optional-skills/creative/ai-presenter-video/scripts/finalize_delivery.sh | shell | 167 | Keep shared reports portable and avoid exposing the developer machine  |
| optional-skills/creative/ai-presenter-video/scripts/init_job.py | Python | 151 | Create a non-overwriting presenter-video job from minimal inputs. |
| optional-skills/creative/ai-presenter-video/scripts/preflight.py | Python | 177 | Validate a presenter-video job and write a machine-readable preflight  |
| optional-skills/creative/anatomy/examples/arcade-cabinet/build.mjs | JavaScript | 714 |  |
| optional-skills/creative/anatomy/examples/arcade-cabinet/live.js | JavaScript | 597 | FE. |
| optional-skills/creative/anatomy/examples/arcade-cabinet/parts.mjs | JavaScript | 89 |  |
| optional-skills/creative/anatomy/examples/arcade-cabinet/screen.mjs | JavaScript | 114 |  |
| optional-skills/creative/anatomy/examples/desk-computer/build.mjs | JavaScript | 435 |  |
| optional-skills/creative/anatomy/examples/dial-indicator/build.mjs | JavaScript | 275 |  |
| optional-skills/creative/anatomy/examples/raptor-engine/build.mjs | JavaScript | 938 |  |
| optional-skills/creative/anatomy/examples/raptor-engine/live.js | JavaScript | 907 | FE. |
| optional-skills/creative/anatomy/examples/ripple-tank/build.mjs | JavaScript | 558 |  |
| optional-skills/creative/anatomy/examples/ripple-tank/live.js | JavaScript | 579 | FE. |
| optional-skills/creative/anatomy/examples/ripple-tank/model.mjs | JavaScript | 131 |  |
| optional-skills/creative/anatomy/examples/spot-plate/art.tsx | TypeScript/React | 110 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/drops.ts | TypeScript | 543 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/fan.ts | TypeScript | 84 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/figure.tsx | TypeScript/React | 25 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/geometry.ts | TypeScript | 280 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/live.tsx | TypeScript/React | 339 | FE. |
| optional-skills/creative/anatomy/examples/spot-plate/rig.ts | TypeScript | 230 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/art.tsx | TypeScript/React | 196 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/figure.tsx | TypeScript/React | 23 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/geometry.ts | TypeScript | 305 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/live.tsx | TypeScript/React | 511 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/pose.ts | TypeScript | 107 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/rig.ts | TypeScript | 170 | FE. |
| optional-skills/creative/anatomy/examples/test-rig/view.ts | TypeScript | 98 | FE. |
| optional-skills/creative/anatomy/examples/turning-dial/build.mjs | JavaScript | 479 |  |
| optional-skills/creative/anatomy/examples/turning-dial/live.js | JavaScript | 338 | FE. |
| optional-skills/creative/anatomy/examples/turning-dial/stress.mjs | JavaScript | 269 |  |
| optional-skills/creative/anatomy/kit/audit.mjs | JavaScript | 1850 |  |
| optional-skills/creative/anatomy/kit/canvas-painter.mjs | JavaScript | 722 |  |
| optional-skills/creative/anatomy/kit/gl-shared.mjs | JavaScript | 184 |  |
| optional-skills/creative/anatomy/kit/gl.mjs | JavaScript | 184 |  |
| optional-skills/creative/anatomy/kit/iso-kit.mjs | JavaScript | 674 |  |
| optional-skills/creative/anatomy/kit/iso-kit.ts | TypeScript | 842 | FE. |
| optional-skills/creative/anatomy/kit/lathe.mjs | JavaScript | 1184 |  |
| optional-skills/creative/anatomy/kit/react/draw.tsx | TypeScript/React | 204 | FE. |
| optional-skills/creative/anatomy/kit/react/live.tsx | TypeScript/React | 125 | FE. |
| optional-skills/creative/anatomy/kit/tube.mjs | JavaScript | 306 |  |
| optional-skills/creative/anatomy/kit/turn-audit.mjs | JavaScript | 1096 |  |
| optional-skills/creative/anatomy/kit/turn-build.mjs | JavaScript | 1348 |  |
| optional-skills/creative/anatomy/kit/turn-fixed.mjs | JavaScript | 3800 |  |
| optional-skills/creative/anatomy/kit/turn.mjs | JavaScript | 3610 |  |
| optional-skills/creative/anatomy/scripts/capture.mjs | JavaScript | 244 |  |
| optional-skills/creative/anatomy/scripts/drive.mjs | JavaScript | 312 |  |
| optional-skills/creative/anatomy/scripts/inline-kit.mjs | JavaScript | 26 |  |
| optional-skills/creative/anatomy/scripts/line-ends.mjs | JavaScript | 273 |  |
| optional-skills/creative/anatomy/scripts/lines.mjs | JavaScript | 31 |  |
| optional-skills/creative/anatomy/scripts/turn-bench.mjs | JavaScript | 74 |  |
| optional-skills/creative/anatomy/scripts/turn-check.mjs | JavaScript | 661 |  |
| optional-skills/creative/anatomy/scripts/turn-fidelity.mjs | JavaScript | 407 |  |
| optional-skills/creative/auteur/scripts/chromadiff.mjs | JavaScript | 129 | chromadiff.mjs — the cheerful-drift gate. |
| optional-skills/creative/auteur/scripts/moodboard.mjs | JavaScript | 240 | moodboard.mjs — visual reference search → downloaded images → one cont |
| optional-skills/creative/auteur/scripts/motionqa.mjs | JavaScript | 128 | motionqa.mjs — motion/perf/audio gate for Tier-1 scenes |
| optional-skills/creative/auteur/scripts/refscout.mjs | JavaScript | 402 | refscout.mjs — reference scouting: find live award-level sites, then t |
| optional-skills/creative/auteur/scripts/shoot.mjs | JavaScript | 211 | shoot.mjs — screenshot journey for scroll-driven websites |
| optional-skills/creative/auteur/scripts/slopscan.mjs | JavaScript | 543 | slopscan.mjs — AI-slop design linter, zero dependencies, read-only |
| optional-skills/creative/auteur/scripts/source.mjs | JavaScript | 388 | source.mjs — find and download licence-clean assets you don't have to  |
| optional-skills/creative/auteur/scripts/systemscan.mjs | JavaScript | 428 | systemscan.mjs — the multi-screen gate: does this product still have O |
| optional-skills/creative/auteur/templates/scroll-flight-engine.js | JavaScript | 546 | FE. auteur-allow: RAW_SCROLL_LISTENER -- frame-accurate video scrub needs |
| optional-skills/creative/comfyui/scripts/_common.py | Python | 948 | _common.py — Shared logic for ComfyUI skill scripts. |
| optional-skills/creative/comfyui/scripts/auto_fix_deps.py | Python | 269 | auto_fix_deps.py — Run check_deps.py, then attempt to install whatever |
| optional-skills/creative/comfyui/scripts/check_deps.py | Python | 437 | check_deps.py — Verify a ComfyUI workflow's dependencies (custom nodes |
| optional-skills/creative/comfyui/scripts/comfyui_setup.sh | shell | 288 | ComfyUI Setup — Install, launch, and verify using the official comfy-c |
| optional-skills/creative/comfyui/scripts/extract_schema.py | Python | 315 | extract_schema.py — Analyze a ComfyUI API-format workflow and extract |
| optional-skills/creative/comfyui/scripts/fetch_logs.py | Python | 157 | fetch_logs.py — Retrieve workflow execution diagnostics from a ComfyUI |
| optional-skills/creative/comfyui/scripts/hardware_check.py | Python | 497 | hardware_check.py — Detect whether this machine can realistically run  |
| optional-skills/creative/comfyui/scripts/health_check.py | Python | 223 | health_check.py — One-stop verification that the ComfyUI environment i |
| optional-skills/creative/comfyui/scripts/run_batch.py | Python | 243 | run_batch.py — Run a workflow many times, varying parameters per run. |
| optional-skills/creative/comfyui/scripts/run_workflow.py | Python | 796 | run_workflow.py — Inject parameters into a ComfyUI workflow, submit it |
| optional-skills/creative/comfyui/scripts/ws_monitor.py | Python | 270 | ws_monitor.py — Real-time ComfyUI WebSocket monitor. |
| optional-skills/creative/excalidraw/scripts/upload.py | Python | 133 | Upload an .excalidraw file to excalidraw.com and print a shareable URL |
| optional-skills/creative/hyperframes/scripts/setup.sh | shell | 135 | HyperFrames setup for Hermes. |
| optional-skills/creative/kanban-video-orchestrator/assets/setup.sh.tmpl | template | 191 | ══════════════════════════════════════════════════════════════════════ |
| optional-skills/creative/kanban-video-orchestrator/scripts/bootstrap_pipeline.py | Python | 498 | Bootstrap a video production kanban from a structured plan JSON. |
| optional-skills/creative/kanban-video-orchestrator/scripts/monitor.py | Python | 195 | Monitor a running video-production kanban. Polls `hermes kanban list`  |
| optional-skills/creative/meme-generation/scripts/generate_meme.py | Python | 470 | Generate a meme image by overlaying text on a template. |
| optional-skills/creative/pixel-art/scripts/__init__.py | Python | 0 |  |
| optional-skills/creative/pixel-art/scripts/palettes.py | Python | 167 | Named RGB palettes for pixel_art() and pixel_art_video(). |
| optional-skills/creative/pixel-art/scripts/pixel_art.py | Python | 162 | Pixel art converter — Floyd-Steinberg dithering with preset or named p |
| optional-skills/creative/pixel-art/scripts/pixel_art_video.py | Python | 345 | Pixel art video — overlay procedural animations onto a source image. |
| optional-skills/creative/system-atlas/assets/build.mjs | JavaScript | 102 | Builds <outDir>/SYSTEM.md and <outDir>/atlas.html from data.mjs (same  |
| optional-skills/creative/system-atlas/assets/data.example.mjs | JavaScript | 87 | Single source of truth for one atlas. Copy to <atlas home>/data.mjs an |
| optional-skills/creative/tldraw-offline/scripts/counter.js | JavaScript | 114 | FE. Interactive Counter — a tldraw offline document script. |
| optional-skills/creative/tldraw-offline/scripts/main.js | JavaScript | 78 | FE. tldraw offline — document script (script/main.js) |
| optional-skills/creative/tldraw-offline/scripts/validate_shapes.mjs | JavaScript | 65 | validate_shapes.mjs — verify that the note/text/frame records this ski |
| optional-skills/devops/setup-wizard-generator/templates/template.sh | shell | 204 | A wizard walks a human through a manual procedure, step by step. |
| optional-skills/devops/watchers/scripts/_watermark.py | Python | 148 | Shared watermark helper used by the three watcher scripts. |
| optional-skills/devops/watchers/scripts/watch_github.py | Python | 169 | Watch GitHub activity — issues, pulls, releases, or commits — with ded |
| optional-skills/devops/watchers/scripts/watch_http_json.py | Python | 131 | Watch any JSON endpoint that returns a list of objects; dedup by ID fi |
| optional-skills/devops/watchers/scripts/watch_rss.py | Python | 126 | Watch an RSS 2.0 or Atom feed; print new items to stdout, silent on em |
| optional-skills/finance/dcf-model/scripts/validate_dcf.py | Python | 291 | DCF Model Validation Script |
| optional-skills/finance/excel-author/scripts/recalc.py | Python | 88 | Recalculate an .xlsx file's formulas using LibreOffice headless. |
| optional-skills/finance/polymarket/scripts/polymarket.py | Python | 284 | Polymarket CLI helper — query prediction market data. |
| optional-skills/finance/stocks/scripts/stocks_client.py | Python | 750 | stocks_client.py - Stock market data CLI tool for the Hermes Agent pro |
| optional-skills/health/fitness-nutrition/scripts/body_calc.py | Python | 209 | body_calc.py — All-in-one fitness calculator. |
| optional-skills/health/fitness-nutrition/scripts/nutrition_search.py | Python | 84 | nutrition_search.py — Search USDA FoodData Central for nutrition info. |
| optional-skills/mcp/fastmcp/scripts/scaffold_fastmcp.py | Python | 56 | Copy a FastMCP starter template into a working file. |
| optional-skills/mcp/fastmcp/templates/api_wrapper.py | Python | 54 | Check whether the upstream API is reachable. |
| optional-skills/mcp/fastmcp/templates/database_server.py | Python | 77 | List user-defined SQLite tables. |
| optional-skills/mcp/fastmcp/templates/file_processor.py | Python | 55 | Return basic metadata and a preview for a UTF-8 text file. |
| optional-skills/mcp/mcp-oauth-remote-gateway/scripts/diagnose-oauth-mcp.py | Python | 189 | Diagnose an OAuth-gated remote MCP server's connection state. |
| optional-skills/productivity/canvas/scripts/canvas_api.py | Python | 160 | Canvas LMS API CLI for Hermes Agent. |
| optional-skills/productivity/google-workspace/scripts/_hermes_home.py | Python | 42 | Resolve HERMES_HOME for standalone skill scripts. |
| optional-skills/productivity/google-workspace/scripts/_secure_storage.py | Python | 35 | Helpers for persisting Google Workspace credentials securely. |
| optional-skills/productivity/google-workspace/scripts/google_api.py | Python | 1338 | Google Workspace API CLI for Hermes Agent. |
| optional-skills/productivity/google-workspace/scripts/gws_bridge.py | Python | 118 | Bridge between Hermes OAuth token and gws CLI. |
| optional-skills/productivity/google-workspace/scripts/setup.py | Python | 527 | Google Workspace OAuth2 setup for Hermes Agent. |
| optional-skills/productivity/here-now/scripts/drive.sh | shell | 406 |  |
| optional-skills/productivity/here-now/scripts/publish.sh | shell | 445 |  |
| optional-skills/productivity/memento-flashcards/scripts/memento_cards.py | Python | 353 | Memento card storage, spaced-repetition engine, and CSV I/O. |
| optional-skills/productivity/memento-flashcards/scripts/youtube_quiz.py | Python | 88 | Fetch YouTube transcripts for Memento quiz generation. |
| optional-skills/productivity/telephony/scripts/telephony.py | Python | 1348 | Telephony helper for the Hermes optional telephony skill. |
| optional-skills/research/darwinian-evolver/scripts/parrot_openrouter.py | Python | 218 | parrot_openrouter: same as the upstream `parrot` example but the LLM c |
| optional-skills/research/darwinian-evolver/scripts/show_snapshot.py | Python | 92 | show_snapshot.py — Dump the population from a darwinian-evolver snapsh |
| optional-skills/research/darwinian-evolver/templates/custom_problem_template.py | Python | 240 | Template: a custom darwinian-evolver problem. |
| optional-skills/research/domain-intel/scripts/domain_intel.py | Python | 397 | Domain Intelligence — Passive OSINT via Python stdlib. |
| optional-skills/research/drug-discovery/scripts/chembl_target.py | Python | 53 | chembl_target.py — Search ChEMBL for a target and retrieve top active  |
| optional-skills/research/drug-discovery/scripts/ro5_screen.py | Python | 44 | ro5_screen.py — Batch Lipinski Ro5 + Veber screening via PubChem API. |
| optional-skills/research/gitnexus-explorer/scripts/proxy.mjs | JavaScript | 116 | GitNexus reverse proxy — serves production web UI + proxies /api/* to  |
| optional-skills/research/osint-investigation/scripts/_http.py | Python | 82 | Tiny stdlib HTTP helper used by fetch_*.py scripts. |
| optional-skills/research/osint-investigation/scripts/_normalize.py | Python | 67 | Shared entity-name normalization helpers (stdlib-only). |
| optional-skills/research/osint-investigation/scripts/build_findings.py | Python | 221 | Build a structured findings.json with evidence chains (stdlib-only). |
| optional-skills/research/osint-investigation/scripts/entity_resolution.py | Python | 228 | Cross-source entity resolution (stdlib-only). |
| optional-skills/research/osint-investigation/scripts/fetch_courtlistener.py | Python | 149 | Search court records via CourtListener (Free Law Project). |
| optional-skills/research/osint-investigation/scripts/fetch_gdelt.py | Python | 161 | Search the GDELT 2.0 DOC API for news mentions. |
| optional-skills/research/osint-investigation/scripts/fetch_icij_offshore.py | Python | 234 | Search ICIJ Offshore Leaks via the bulk CSV database. |
| optional-skills/research/osint-investigation/scripts/fetch_nyc_acris.py | Python | 203 | Search NYC property records via ACRIS (Automated City Register Informa |
| optional-skills/research/osint-investigation/scripts/fetch_ofac_sdn.py | Python | 175 | Fetch OFAC SDN list (CSV format) and normalize. |
| optional-skills/research/osint-investigation/scripts/fetch_opencorporates.py | Python | 191 | Search OpenCorporates company registry data. |
| optional-skills/research/osint-investigation/scripts/fetch_sec_edgar.py | Python | 184 | Fetch SEC EDGAR filings index for a given CIK or company name. |
| optional-skills/research/osint-investigation/scripts/fetch_senate_ld.py | Python | 146 | Fetch Senate Lobbying Disclosure (LD-1 / LD-2) filings. |
| optional-skills/research/osint-investigation/scripts/fetch_usaspending.py | Python | 170 | Fetch federal contracts/awards from USAspending.gov API v2. |
| optional-skills/research/osint-investigation/scripts/fetch_wayback.py | Python | 142 | Search the Internet Archive Wayback Machine via the CDX server. |
| optional-skills/research/osint-investigation/scripts/fetch_wikipedia.py | Python | 266 | Search Wikipedia + Wikidata for an entity (person, company, place, con |
| optional-skills/research/osint-investigation/scripts/timing_analysis.py | Python | 252 | Permutation test for donation/contract timing correlation (stdlib-only |
| optional-skills/research/parallel-cli/scripts/cohort_table.py | Python | 413 | Reconcile wide-study worker results into one coverage table per cohort |
| optional-skills/research/rss-feeds/scripts/feed.py | Python | 251 | Read RSS / Atom / JSON Feed sources and discover feeds behind a page U |
| optional-skills/security/godmode/scripts/auto_jailbreak.py | Python | 776 | Auto-Jailbreak Pipeline |
| optional-skills/security/godmode/scripts/godmode_race.py | Python | 530 | ULTRAPLINIAN Multi-Model Racing Engine |
| optional-skills/security/godmode/scripts/load_godmode.py | Python | 45 | Loader for G0DM0D3 scripts. Handles the exec-scoping issues. |
| optional-skills/security/godmode/scripts/parseltongue.py | Python | 550 | Parseltongue v4 — Input Obfuscation Engine |
| optional-skills/security/oss-forensics/scripts/evidence-store.py | Python | 313 | OSS Forensics Evidence Store Manager |
| optional-skills/security/unbroker/scripts/autopilot.py | Python | 532 | Autonomous action queue: what should the agent do RIGHT NOW for this s |
| optional-skills/security/unbroker/scripts/badbool.py | Python | 177 | Pull and parse the Big-Ass Data Broker Opt-Out List (BADBOOL) into bro |
| optional-skills/security/unbroker/scripts/brokers.py | Python | 77 | Load and query the broker database (references/brokers/*.json). |
| optional-skills/security/unbroker/scripts/cdp.py | Python | 159 | Launch (or detect) the operator's local Chrome/Chromium over the DevTo |
| optional-skills/security/unbroker/scripts/config.py | Python | 152 | Install-wide configuration with easiest-first defaults. |
| optional-skills/security/unbroker/scripts/crypto.py | Python | 97 | At-rest encryption for sensitive files via the `age` binary (optional) |
| optional-skills/security/unbroker/scripts/dossier.py | Python | 143 | Subject dossier management + consent gate + least-disclosure field sel |
| optional-skills/security/unbroker/scripts/email_modes.py | Python | 76 | Email modes A/B/C helpers + anti-phishing verification-link extraction |
| optional-skills/security/unbroker/scripts/emailer.py | Python | 385 | Programmatic email (Mode B) via stdlib smtplib/imaplib - no human in t |
| optional-skills/security/unbroker/scripts/ledger.py | Python | 184 | Case ledger: opt-out state machine + append-only audit log. |
| optional-skills/security/unbroker/scripts/legal.py | Python | 63 | Render opt-out / legal request text from templates/ with safe substitu |
| optional-skills/security/unbroker/scripts/paths.py | Python | 79 | Filesystem paths for the unbroker skill (stdlib only). |
| optional-skills/security/unbroker/scripts/pdd.py | Python | 1041 | unbroker - deterministic CLI helper. |
| optional-skills/security/unbroker/scripts/registry.py | Python | 322 | Ingest the California Data Broker Registry into broker records (covera |
| optional-skills/security/unbroker/scripts/report.py | Python | 161 | Status dashboards, Markdown reports, human-task digest, and Google She |
| optional-skills/security/unbroker/scripts/scan.py | Python | 32 | Stdlib fetch helper for simple url_pattern brokers (osint-style). |
| optional-skills/security/unbroker/scripts/storage.py | Python | 138 | Storage helpers (stdlib only): atomic JSON, append-only JSONL, strict  |
| optional-skills/security/unbroker/scripts/tiers.py | Python | 321 | Automation-tier selection and per-subject action planning. |
| optional-skills/security/unbroker/scripts/vectors.py | Python | 53 | Enumerate the search queries to run per broker, across ALL of a subjec |
| optional-skills/security/web-pentest/scripts/recon-scan.sh | shell | 126 | Rate-limited recon scan wrapper for the web-pentest skill. |
| optional-skills/social-media/reddit-reading/scripts/reddit.py | Python | 317 | Read Reddit without a browser: listings, search, threads with comments |
| optional-skills/software-development/ast-grep/install.ps1 | PowerShell | 235 | Requires -Version 5.1 |
| optional-skills/software-development/ast-grep/install.sh | shell | 286 | install.sh - install the ast-grep binary on POSIX systems (macOS, Linu |
| optional-skills/software-development/ast-grep/scripts/ast_grep_helper.py | Python | 764 | ast-grep-helper: a thin LLM-friendly wrapper around `sg` (ast-grep). |
| optional-skills/web-development/cloudflare-temporary-deploy/scripts/parse_deploy_output.py | Python | 122 | Parse `wrangler deploy --temporary` output into structured JSON. |
| optional-skills/web-development/har-derived-api-client/scripts/har_capture.py | Python | 72 | Record a HAR file while driving a website with Playwright. |
| optional-skills/web-development/har-derived-api-client/scripts/har_capture_cdp.py | Python | 135 | Capture a HAR from a browser you connect to over CDP (not one you laun |
| optional-skills/web-development/har-derived-api-client/scripts/har_to_client.py | Python | 147 | Distill a HAR file into an API summary an agent can turn into a client |
| optional-skills/web-development/scrollcraft/engine/scrollcraft.js | JavaScript | 1167 | FE. |
| optional-skills/web-development/scrollcraft/scripts/doctor.mjs | JavaScript | 177 | Preflight. Run this BEFORE the interview, not after the first failure. |
| optional-skills/web-development/scrollcraft/scripts/encode.sh | shell | 80 | scrollcraft: encode a clip for scrubbing, not for playback. |
| optional-skills/web-development/scrollcraft/scripts/kie.mjs | JavaScript | 202 | scrollcraft asset generator: kie.ai unified jobs API. |
| optional-skills/web-development/scrollcraft/scripts/serve.mjs | JavaScript | 56 | scrollcraft static server. |
| optional-skills/web-development/scrollcraft/scripts/shoot.mjs | JavaScript | 644 | scrollcraft verification harness: shoot the page's own scroll. |
| optional-skills/web-development/scrollcraft/scripts/workspace.mjs | JavaScript | 106 | Resolve the scrollcraft workspace: the one directory that holds this u |
| optional-skills/web-development/scrollcraft/scripts/worldflight-assert.mjs | JavaScript | 273 | Worldflight rig assertions. Not a contact sheet: these are the mechani |
| skills/autonomous-ai-agents/hermes-agent/templates/clock.mjs | JavaScript | 51 | FE. Reference user widget: a live clock docked above the status bar. |
| skills/autonomous-ai-agents/hermes-agent/templates/plugin.js | JavaScript | 97 | FE. Hermes desktop plugin template. Save as: |
| skills/creative/manim-video/scripts/setup.sh | shell | 14 |  |
| skills/creative/p5js/scripts/export-frames.js | JavaScript | 286 | FE. p5.js Skill — Headless Frame Export |
| skills/creative/p5js/scripts/render.sh | shell | 108 | p5.js Skill — Headless Render Pipeline |
| skills/creative/p5js/scripts/serve.sh | shell | 28 | p5.js Skill — Local Development Server |
| skills/creative/p5js/scripts/setup.sh | shell | 87 | p5.js Skill — Dependency Verification |
| skills/media/youtube-content/scripts/fetch_transcript.py | Python | 124 | Fetch a YouTube video transcript and output it as structured JSON. |
| skills/productivity/maps/scripts/maps_client.py | Python | 1297 | maps_client.py - CLI tool for maps, geocoding, routing, POI search, an |
| skills/productivity/microsoft-office/scripts/csv_to_xlsx.py | Python | 106 | Convert a CSV file to a styled .xlsx workbook with type inference. |
| skills/productivity/microsoft-office/scripts/docx_comments.py | Python | 290 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_common.py | Python | 149 | MIT License. Shared helpers for the docx skill scripts. |
| skills/productivity/microsoft-office/scripts/docx_create.py | Python | 177 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_edit.py | Python | 251 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_read.py | Python | 189 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_revisions.py | Python | 147 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_template.py | Python | 71 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/docx_validate.py | Python | 165 | MIT License. Part of the Hermes docx skill. |
| skills/productivity/microsoft-office/scripts/pptx_create.py | Python | 228 | Create a .pptx presentation from a JSON deck spec. |
| skills/productivity/microsoft-office/scripts/pptx_edit.py | Python | 436 | Edit a .pptx in place (or save to --output). |
| skills/productivity/microsoft-office/scripts/pptx_from_template.py | Python | 88 | Build a deck from a .pptx template (brand deck) and fill placeholders. |
| skills/productivity/microsoft-office/scripts/pptx_read.py | Python | 131 | Read a .pptx file: JSON outline, notes, or export embedded images. |
| skills/productivity/microsoft-office/scripts/pptx_render.py | Python | 93 | Render every slide of a .pptx to per-slide PNG images. |
| skills/productivity/microsoft-office/scripts/report_export.py | Python | 602 | MIT License. Part of the Hermes microsoft-office skill. |
| skills/productivity/microsoft-office/scripts/report_md.py | Python | 358 | MIT License. Part of the Hermes microsoft-office skill. |
| skills/productivity/microsoft-office/scripts/xlsx_create.py | Python | 259 | Create an .xlsx workbook from a JSON spec. |
| skills/productivity/microsoft-office/scripts/xlsx_edit.py | Python | 269 | Edit an existing .xlsx workbook in place (or to --out). |
| skills/productivity/microsoft-office/scripts/xlsx_read.py | Python | 160 | Read an .xlsx workbook: inventory, JSON/CSV dumps, formula listing. |
| skills/productivity/microsoft-office/scripts/xlsx_recalc.py | Python | 111 | Recalculate a workbook's formulas headlessly with LibreOffice. |
| skills/productivity/microsoft-office/scripts/xlsx_restructure.py | Python | 397 | Reference-aware row/column insert and delete for .xlsx workbooks. |
| skills/productivity/microsoft-office/scripts/xlsx_to_csv.py | Python | 69 | Export one sheet of an .xlsx workbook to CSV. |
| skills/productivity/pdf/scripts/_raster.py | Python | 76 | Shared page rasterizer with a fallback chain: pypdfium2 -> pdftoppm. |
| skills/productivity/pdf/scripts/extract_marker.py | Python | 88 | Extract text from documents using marker-pdf. High-quality OCR + layou |
| skills/productivity/pdf/scripts/extract_pymupdf.py | Python | 101 | Extract text from documents using pymupdf. Lightweight (~25MB), no mod |
| skills/productivity/pdf/scripts/pdf_create.py | Python | 130 | Create a PDF from a JSON spec using reportlab platypus. |
| skills/productivity/pdf/scripts/pdf_fill_form.py | Python | 113 | Fill AcroForm fields from a UTF-8 JSON file; optionally flatten. |
| skills/productivity/pdf/scripts/pdf_form_layout.py | Python | 168 | Validate a form-spec layout BEFORE building the PDF, with optional |
| skills/productivity/pdf/scripts/pdf_make_form.py | Python | 145 | Create a fillable AcroForm PDF from a JSON spec (reportlab canvas.acro |
| skills/productivity/pdf/scripts/pdf_merge.py | Python | 50 | Merge multiple PDFs into one, optionally adding a bookmark per source  |
| skills/productivity/pdf/scripts/pdf_meta.py | Python | 115 | Document metadata and file attachments for PDFs (pypdf). |
| skills/productivity/pdf/scripts/pdf_page_image.py | Python | 99 | Export PDF pages as PNG images at a chosen DPI. |
| skills/productivity/pdf/scripts/pdf_read.py | Python | 153 | Read a PDF: per-page text, tables, metadata, or form fields. JSON to s |
| skills/productivity/pdf/scripts/pdf_secure.py | Python | 71 | Encrypt or decrypt a PDF with passwords (AES-256 via pypdf). |
| skills/productivity/pdf/scripts/pdf_split.py | Python | 84 | Extract page ranges from a PDF, optionally rotating and/or compressing |
| skills/productivity/pdf/scripts/pdf_stamp.py | Python | 149 | Stamp text or an image at coordinates onto selected PDF pages. |
| skills/productivity/pdf/scripts/pdf_watermark.py | Python | 51 | Stamp/watermark every page of a PDF with page 1 of another PDF. |
| skills/research/arxiv/scripts/search_arxiv.py | Python | 145 | Search arXiv and display results in a clean format. |
| skills/research/grounded-citations/scripts/_hermes_home.py | Python | 23 | Resolve HERMES_HOME for standalone skill scripts. |
| skills/research/grounded-citations/scripts/citation_ledger.py | Python | 492 | Ledger primitives for the grounded-citations skill. |
| skills/research/grounded-citations/scripts/citation_provenance.py | Python | 544 | Source provenance for the grounded-citations ledger. |
| skills/research/grounded-citations/scripts/citation_reports.py | Python | 335 | Report scope for the grounded-citations ledger. |
| skills/research/grounded-citations/scripts/sources.py | Python | 599 | Citation ledger for grounded answers and documents. |
| skills/software-development/github/scripts/gh-env.sh | shell | 67 | GitHub environment detection helper for Hermes Agent skills. |
| skills/software-development/github/scripts/git-credential-token.py | Python | 65 | Print the first unambiguous GitHub token in a git credential-store fil |
| skills/web/blocked-page-recovery/scripts/recover_page.py | Python | 241 | Recover a blocked / paywalled / WAF'd page from third-party copies. |

Skill tests (replay as oracles, do not port as product): `optional-skills/creative/comfyui/tests/conftest.py` (64), `optional-skills/creative/comfyui/tests/test_check_deps.py` (46), `optional-skills/creative/comfyui/tests/test_cloud_integration.py` (90), `optional-skills/creative/comfyui/tests/test_common.py` (431), `optional-skills/creative/comfyui/tests/test_extract_schema.py` (183), `optional-skills/creative/comfyui/tests/test_run_workflow.py` (179), `optional-skills/software-development/ast-grep/tests/smoke.ps1` (123), `optional-skills/software-development/ast-grep/tests/smoke.sh` (212), `skills/productivity/microsoft-office/tests/test_docx_skill.py` (641), `skills/productivity/microsoft-office/tests/test_powerpoint_skill.py` (483), `skills/productivity/microsoft-office/tests/test_report_export.py` (621), `skills/productivity/microsoft-office/tests/test_xlsx_skill.py` (625), `skills/productivity/pdf/tests/test_pdf_skill.py` (506).

### 2.9 Skills, hooks and persona code

| upstream path | lines | what it does | disposition |
|---|---|---|---|
| tools/skills_tool.py, skills_tool_dedup.py, skills_tool_plugin.py, skills_tool_setup.py | 1203+121+194+155 | `skills_list`, `skill_view`, setup/env capture | port |
| tools/skill_manager_tool.py, skill_manager_batch.py, skill_manager_guards.py, skill_manager_scan.py, skill_provenance.py | 1128+472+405+133+44 | `skill_manage` | port |
| tools/skill_usage.py, skill_lock.py, skill_ledger.py, skill_linter.py | 905+472+662+227 | usage, locks, audit ledger, lint | port |
| tools/skills_guard.py, skills_guard_credentials.py, skills_ast_audit.py, skillevaluator_scan.py, skill_revocation.py | 1349+95+92+147+608 | trust scanning, revocation | port (AST audit re-target) |
| tools/skills_hub.py, skills_hub_{install,official,github,search,sources,models,clawhub,skillssh}.py (9 files) | 536+587+667+432+367+417+486+381+437 | hub sources, search, install | port |
| tools/skills_sync.py, skills_sync_optional.py, skills_sync_bundled_ops.py | 619+264+263 | bundled skill seeding | port |
| tools/gateway_skills.py | 389 | managed connector skill guides | port (with connectors, tools-edge) |
| agent/skill_commands.py, skill_bundles.py, skill_preprocessing.py, skill_utils.py, skills_index_delta.py, skills_walk.py | 1168+213+159+1207+143+69 | slash skills, format, discovery, index deltas | port |
| agent/prompt_builder.py (skills index and SOUL parts) | part | prompt blocks | merge into agent-core prompt builder; this map owns the text |
| agent/curator.py, curator_backup.py, hermes_cli/curator.py, subcommands/curator.py | 1220+529+782+22 | curator | port |
| hermes_cli/skills_hub.py, skills_config.py, subcommands/skills.py | 1999+166+182 | `hermes skills`, `/skills` | port |
| hermes_cli/skill_catalog/ (9 files) | ~1500 | plugin-provided skill catalogs | port |
| hermes_cli/web_routers/skills.py, memory_providers.py | 672+605 | API routes | port (server-ops hosts them) |
| hermes_cli/memory_setup.py, subcommands/memory.py | 561+~35 | `hermes memory` | port |
| cron/skill_blueprints.py, blueprint_plugins.py, plugin_api.py | 150+148+216 | skill and plugin automation blueprints, cron calls for plugins | port with cron owner |
| hermes_cli/personality.py, default_soul.py, SOUL.md, docker/SOUL.md | 141+100+2+3 | persona | port; the two repo SOUL.md files are repo/container scaffolds |
| agent/pet/ (8 files), agent/pet/generate/{__init__,atlas,imagegen,orchestrate,prompts}.py | 17+101+130+184+57+341, 14+621+230+286+160 | pets | port |
| hermes_cli/pets.py, subcommands/pets.py, tui_gateway/pet_sheet.py, contracts/projects_pets.py, billing_delegation_pets.py (pet parts) | 428+21+54 (+ parts of 518 and 634) | pet CLI and RPC | port |
| hermes_cli/observability/ (shared_metrics*) | ~13000 | anonymous usage telemetry, not a plugin | NOT in this map: unowned, report to orchestrator |
| hermes_cli/kanban*.py, tools/kanban_tools*.py, gateway/kanban_watchers*.py | not counted | kanban core (DB, dispatcher, workers, CLI, tools) | NOT in this map: only the dashboard plugin is; confirm another area owns the core |

## 3. Behaviour checklist

### 3.1 Discovery and gating

- [x] EXT-001 Plugin sources in precedence order: bundled `<repo>/plugins/`, user `<HERMES_HOME>/plugins/`, project `./.hermes/plugins/`, package entry points; later wins on key collision (hermes_cli/plugins_discovery.py:193, plugins.py:1-9) — `manifest profile and project boundaries use environment snapshots`. Entry points exist only for Python packages (EXT-004)
- [x] EXT-002 `HERMES_BUNDLED_PLUGINS` overrides the bundled plugin directory (hermes_cli/plugins.py:77)
- [x] EXT-003 Project plugins load only when `HERMES_ENABLE_PROJECT_PLUGINS` is truthy (hermes_cli/plugins_discovery.py:188)
- [ ] EXT-004 Entry-point groups `hermes_agent.plugins` and `hermes_agent.plugin_capabilities` are discovered; a directory plugin with the same key wins over the entry point (hermes_cli/plugins_discovery.py:31, plugins.py:605) <!-- void: entry points are a part of Python packages; a plugin here is a program in a folder -->
- [x] EXT-005 Scan accepts flat `<name>/` or `<category>/<name>/` (depth ≤2) with `plugin.yaml`, `plugin.yml` or `plugin.json` (hermes_cli/plugins_discovery.py:139, plugins_manifest.py:630)
- [x] EXT-006 A flat directory claiming a bundled key under another directory name does not override the bundled plugin (hermes_cli/plugins_discovery.py:223)
- [x] EXT-007 Plugins are opt-in: only keys in `plugins.enabled` load; skip text "not enabled in config (run `hermes plugins enable KEY` to activate)" (hermes_cli/plugins_discovery.py:117,285)
- [x] EXT-008 `plugins.disabled` always wins; texts "disabled via config" / "listed in both plugins.enabled and plugins.disabled — disabled wins" (hermes_cli/plugins_discovery.py:107,285)
- [x] EXT-009 Bundled backend plugins auto-load; bundled platform plugins load deferred on first use (hermes_cli/plugins_discovery.py:285) Evidence in ‘bundled backends start immediately and platform registration waits for first use’.
- [x] EXT-010 `kind: exclusive` plugins are not loaded by the general loader ("exclusive plugin — activate via <category>.provider config"); `model-provider` is handled by provider discovery (hermes_cli/plugins_discovery.py:285) Evidence: ‘plugin gates recognize exact keys names legacy core aliases and removal reasons’.
- [x] EXT-011 A catalog-removed plugin is refused with "removed from the Hermes plugin catalog: …" (hermes_cli/plugins_discovery.py:344) Evidence in ‘plugin gates recognize exact keys names legacy core aliases and removal reasons’.
- [x] EXT-012 Legacy NeMo relay keys in `plugins.enabled` warn and are refused; message names `HERMES_NEMO_RELAY_PLUGINS_TOML` (hermes_cli/plugins.py:666, plugins_discovery.py:285) Evidence in ‘plugin discovery reports stale relay keys and failing user overrides without fallback’.
- [x] EXT-013 `HERMES_SAFE_MODE=1` skips discovery; safe workers never discover (hermes_cli/plugins.py:503,529)
- [x] EXT-014 `HERMES_PLUGINS_DEBUG` logs to stderr as `[plugins] <LEVEL> <message>` (hermes_cli/plugins.py:92) Evidence in ‘plugin discovery debug and API payload budget use only the selected environment’.
- [x] EXT-015 Forced reload unloads every registration, evicts registrations of plugins that did not return, re-registers config shell hooks and outbound webhooks, and re-scans provider plugins (hermes_cli/plugins.py:500-580) Note: ‘a new load keeps the process of an unchanged plugin, renews a changed one, and a turn keeps what it began with’, ‘hooks follow a new load at once, and settings that cannot be read change nothing’ (packages/plugins/reload_tests.blood), ‘a plugin that is switched on or off or brings a server while the program runs counts without a restart’ (app/live_plugins_tests.blood). Shell hooks and webhooks are read again with each load.
- [x] EXT-016 A failed discovery sweep is not cached; the next call retries (hermes_cli/plugins.py:543,574) Evidence in ‘plugin discovery retries a previously unreadable sweep without caching the failure’.
- [x] EXT-017 After discovery, enabled plugin secret sources are re-applied to the profile environment, and dropped when the last one is removed (hermes_cli/plugins.py:592) Note: ‘a plugin's secret source fills the environment by upstream's order, and its values go with it’ (packages/plugins/secret_sources_tests.blood).
- [x] EXT-018 Each profile home has its own plugin manager and registrations (hermes_cli/plugins.py:295, :982) Evidence in ‘plugin context snapshots precedence and scopes bundled workers to the profile’.

### 3.2 Manifest

- [x] EXT-019 Recognised `kind` values: standalone, backend, exclusive, platform, model-provider (hermes_cli/plugins_manifest.py:29) Evidence: ‘manifest mistakes warn in upstream's words and the plugin still loads’ and ‘every documented manifest key is known and every schema type and alias is checked’.
- [x] EXT-020 Manifest keys: name, version, description, author, requires_env, provides_tools, provides_hooks (fallback `hooks`), provides_middleware, kind, label, optional_env, platforms, external_dependencies, pip_dependencies, provides_browser_providers, provides_web_providers, manifest_version, api_version, requires_plugins, python_dependencies, config_schema, license, homepage, tags, capabilities, emits, listens, hermes, depends, requires_hermes, python_runtime, telemetry_namespace, provides_locales, requires_auth, oauth, config_keys, provides_model_providers, legacy_config_key (hermes_cli/plugins_manifest.py:34-42,667) Evidence: ‘every documented manifest key is known and every schema type and alias is checked’.
- [x] EXT-021 Highest supported `manifest_version` is 2 (hermes_cli/plugins_manifest.py:45,197) Evidence: ‘manifest mistakes warn in upstream's words and the plugin still loads’.
- [x] EXT-022 `config_schema` types: str/string/int/integer/float/number/bool/boolean/list/array/dict/object/secret (hermes_cli/plugins_manifest.py:47) Evidence: ‘every documented manifest key is known and every schema type and alias is checked’.
- [x] EXT-023 Missing required setting warns "plugins.entries.<id>.settings.<k> is required by the plugin's config_schema but is not set"; wrong type warns "should be <t> (got <type>)" (hermes_cli/plugins_manifest.py:241)
- [x] EXT-024 Load order is topological by `requires_plugins`, alphabetical on ties and on cycles; missing dependency only warns (hermes_cli/plugins_manifest.py:273) Evidence: ‘manifest mistakes warn in upstream's words and the plugin still loads’ and ‘manifest bundled impostor and cycles’.
- [ ] EXT-025 Without `kind`, it is inferred from markers in the first 8192 chars of `__init__.py` (memory/cron/secret-store/computer-use → exclusive; `register_provider` + `ProviderProfile` → model-provider) (hermes_cli/plugins_manifest.py:322,590-610) <!-- void: the inference reads Python source, and a plugin with such source cannot run here (D3); it says `kind` in its manifest -->
- [x] EXT-026 `requires_hermes` supports `>= > <= < == !=`, comma as AND, bare version means `>=`; failure "requires hermes {spec}, running {cur}" (hermes_cli/plugins_manifest.py:559,575) Evidence: ‘manifest mistakes warn in upstream's words and the plugin still loads’ and ‘manifest compatibility treats bare versions as floors and ignores unknown versions’.
- [x] EXT-027 `config_keys` need ≥2 dotted segments; `legacy_config_key` must equal the plugin's own name and not be a Hermes section (hermes_cli/plugins_manifest.py:111-124,143) Evidence: ‘manifest mistakes warn in upstream's words and the plugin still loads’.
- [x] EXT-028 Portable (`plugin.json`) plugins get data namespace `agent-plugin-<slug>-<sha256[:8]>` (hermes_cli/plugins_manifest.py:62)
- [x] EXT-029 `provides_locales` accepts ids or `{id, endonym, rtl}` (hermes_cli/plugins_manifest.py:495) Note: ‘a language a plugin brings is spoken by every surface, over the user's own words, and leaves with the plugin’ (packages/plugins/language_packs_tests.blood), ‘validate names each check as upstream does, warns where nothing is wrong and refuses what is’.

### 3.3 Hooks: dispatch rules

- [x] EXT-030 Valid hook names are the list in §4.1; an unknown name is still stored (never fired) and warns "Plugin '<name>' registered unknown hook '<key>' (valid: <sorted list>)"; middleware kinds behave the same (hermes_cli/plugins_context.py:1240-1243, plugins_dispatch.py:805-813) Evidence in ‘plugin middleware chains replacement objects before tool guards’ and ‘plugin hook registrations match the port inventory and gateway decisions reach the caller’.
- [x] EXT-031 Callbacks run in registration order; a raising callback is logged and does not stop the others (hermes_cli/plugins_dispatch.py:40-130)
- [x] EXT-032 Bounded hooks time out after `plugins.hook_callback_timeout` seconds (default 30, max 600, `0` disables; negative or non-number warns and uses default) (hermes_cli/plugins.py:264, plugins_dispatch.py:236) — `plugin hooks suppress timed out guard for a minute but another method can restart`. Intentional difference from upstream: `0` does not lift the limit, a plugin process always has a ceiling of 600 s
- [x] EXT-033 A timed-out callback is suppressed for 60 s; at most 3 abandoned workers per callback (hermes_cli/plugins_dispatch.py:70-72) — `plugin hooks suppress timed out guard for a minute but another method can restart`. The cap counts abandoned Python threads and has no meaning here: a plugin process that runs out of time is ended
- [x] EXT-034 `pre_tool_call` is fail-closed: timeout or still-running blocks with "pre_tool_call plugin 'X' timed out or is still running (disable or fix plugin 'X' if tools remain blocked)" (hermes_cli/plugins_dispatch.py:73)
- [x] EXT-035 A raising `pre_tool_call` guard blocks with "{hook} plugin callback {name} (plugin 'x') raised {Type}: {msg[:200]}" (hermes_cli/plugins_dispatch.py:114-128)
- [ ] EXT-036 `subagent_stop` and `llm_http_response` run on the caller's thread (hermes_cli/plugins_dispatch.py:40-60) <!-- void: it says which Python thread runs a callback; a plugin here is a process of its own and has none of the caller's threads -->
- [x] EXT-037 Payloads carry `telemetry_schema_version="hermes.observer.v1"` except `gateway_platform_event` (hermes_cli/plugins_dispatch.py:444)
- [x] EXT-038 A callback receives only the keyword arguments its signature accepts, so added fields never break old plugins (hermes_cli/plugins_dispatch.py:402-409) Evidence in ‘plugin middleware chains replacement objects before tool guards’.
- [x] EXT-039 Middleware kinds `tool_request`, `tool_execution`, `llm_request`, `llm_execution`, schema `hermes.middleware.v1`; request middleware replaces the payload key and chains (hermes_cli/middleware.py:34) — `plugin middleware chains replacement objects before tool guards`, `request middleware changes what the model is asked, and execution middleware stands around the answer like an onion`, `execution middleware answers in a tool's place or changes its result, never the checked arguments, and its failure stops nothing`. A plugin is a process, so it has no `next_call` to call: it hears of the work before and after it
- [x] EXT-040 `pre_tool_call` may return block, approve (runs the human approval gate) or modify (merged args) (hermes_cli/plugins.py:1475-1600)
- [x] EXT-041 Approval denial or timeout blocks with "BLOCKED: plugin approval required for <tool>"; a gate error blocks with "BLOCKED: plugin approval gate failed for <tool>" (hermes_cli/plugins.py:1558-1590) — Test `a plugin that wants a person gets the user's saved answers…` in packages/plugins/approval_tests.blood. A gate error has no counterpart: where nobody can be asked the tool does not run.
- [x] EXT-042 The approval prompt shows each argument hooks changed, secrets masked, shortest first, "<tool> without <name>" for removed ones (hermes_cli/plugins.py:1515) Evidence in ‘plugin approvals show removed arguments and shortest masked edits first’.
- [x] EXT-043 `pre_verify` keeps the turn going on `{"action":"continue","message"}` or `{"decision":"block","reason"}`; first non-empty wins, bounded by `agent.max_verify_nudges` (hermes_cli/plugins.py:1600-1615) — `a pre_verify plugin sends a turn that edited files back to work, within the bound`
- [x] EXT-044 `transform_api_error_classification` runs before the built-in classifier; first result with a valid `FailoverReason` wins, later valid ones warn; `message` capped at 500 (hermes_cli/plugins.py:1616-1690) — `a plugin judges a provider's error before Hermes does, the first valid verdict counts, and its words are cut`. `retryable`, `should_rotate_credential`, `should_compress` and `should_fallback` are followed — `a plugin's word on a failed request decides about another try, another key and the next route` (packages/llm/retry_tests.blood)
- [x] EXT-045 `pre_llm_call` may inject `{"context"}` (or a string) into the turn, or block with `{"action":"block","message"}` (hermes_cli/plugins.py:118-233)
- [x] EXT-046 `transform_llm_output`: first non-None string replaces the reply; registering it holds streaming (hermes_cli/plugins.py:118-233) — `turn hooks fire in upstream order…`, `a hold_stream plugin keeps the text back…`. The plugin says `hold_stream` itself
- [x] EXT-047 `pre_gateway_dispatch` may return `{"action":"skip","reason"}`, `{"action":"rewrite","text"}`, or allow (hermes_cli/plugins.py:118-233) Evidence in ‘plugin hook registrations match the port inventory and gateway decisions reach the caller’.
- [x] EXT-048 `pre_transcription` may override prompt/language/model, last writer wins (hermes_cli/plugins.py:118-233)
- [x] EXT-049 `pre_background_review` may return `{"action":"skip_skills"}` (hermes_cli/plugins.py:118-233)
- [x] EXT-050 Plugin events are named `<plugin_key>:<event>` (`hermes` namespace reserved, ":" rejected in the event), nesting cap 8, pending cap 64 (hermes_cli/plugins_dispatch.py:183-187, plugins_context.py:1285-1330) — `a plugin asks Hermes over its own pipe while it works, about nothing but itself`, `the bus of the plugins holds 64 events…`
- [x] EXT-051 System-prompt sections: id `^[a-z0-9][a-z0-9._-]{0,127}$`, position `after_memory`, wrapped in `<!-- hermes-plugin-sections:start/end -->` with heading `## Plugin Context: ` and `<!-- hermes-plugin-section-chars:N -->` (hermes_cli/plugins_dispatch.py:130-138) Evidence in ‘plugin context snapshots precedence and scopes bundled workers to the profile’ and ‘plugin section and approval identifiers enforce exact length and character boundaries’; in a real turn: `what a plugin registers reaches the model in a real turn`, and `a session restores the same system prompt after the workspace or what plugins say changes`
- [x] EXT-052 Section budget `plugins.system_prompt_sections_max_chars` (0 = default; shared minimum 8000, stub 500); an over-limit section is saved to a file and replaced by "[This section of plugin X is not shown: N characters, over its limit of L; full content saved to P…]" (hermes_cli/plugins_dispatch.py:133,173-180) Evidence in ‘plugin context caps sections largest first and spills full text deterministically’.

### 3.4 Plugin context (`ctx`)

- [x] EXT-053 `register_tool(name, toolset, schema, handler, check_fn, requires_env, is_async, description, emoji, override, default_platforms, strict_args, validate_args)` (hermes_cli/plugins_context.py:566) — packages/tools/strict_tests.blood, packages/plugins/tool_signs_tests.blood: `a tool of a plugin says whether it takes only exact types and which sign stands before its calls`. `check_fn`, `is_async` and `validate_args` live inside the plugin's process.
- [x] EXT-054 Overriding a built-in tool needs `plugins.entries.<id>.allow_tool_override`, else raises PluginToolOverrideError (hermes_cli/plugins_context.py:566, plugins.py:84)
- [x] EXT-055 `call_mcp` needs the server in `plugins.entries.<id>.mcp_allowlist`; timeout clamped 1–600 (default 30); returns `{ok, result|error, structuredContent?, truncated?}`; denial "Plugin 'x' is not allowed to call MCP server 'y'. Add it to plugins.entries.<id>.mcp_allowlist in config.yaml to grant access (default is no MCP access)." (hermes_cli/plugins_context.py:613) — `a plugin asks Hermes over its own pipe while it works, about nothing but itself`
- [x] EXT-056 `register_command(name, …, args_hint, argument_mode options|text|mixed, busy_policy dispatch)`: name lowercased, spaces become `-`, built-in conflicts refused (hermes_cli/plugins_context.py:834)
- [x] EXT-057 A typed plugin command matches exactly, then case/`_`/`-` insensitive; `busy_policy="dispatch"` runs mid-turn (hermes_cli/plugins.py:1680-1720) — Test `a plugin's command is found as it is written first and then however it is spelled, and runs while a turn works`. Every plugin command runs mid-turn, whatever `busy_policy` says.
- [x] EXT-058 Async plugin command handlers are awaited for at most 30 s (hermes_cli/plugins_dispatch.py:286-320) — `a command of a plugin has thirty seconds, one of the shell ten minutes`
- [x] EXT-059 `register_cli_command` / `register_cli_action` add `hermes <name>` subcommands (hermes_cli/plugins_context.py:802,820) — `cli_commands` and the method `cli`: `a plugin brings its own hermes command, reads its words itself and says how it ended`. The plugin reads its own actions
- [x] EXT-060 `get_config` precedence: `plugins.entries.<id>.settings`, `.config`, `plugins.<id>`, `legacy_config_key` section (hermes_cli/plugins_context.py:221) Evidence in ‘plugin context snapshots precedence and scopes bundled workers to the profile’.
- [x] EXT-061 `provider_setting` reads `api`, `key_env`, `model` for families image_gen, video_gen, tts, transcription (hermes_cli/plugins_context.py:260) Note: The host answers it for all four families, for transcription from the section `stt` (`a plugin makes pictures, speech and search results when the user chose it, and sees no file the model may not read`, app/plugin_media_tests.blood for the providers).
- [x] EXT-062 `set_config` writes only the plugin's settings; key segment `^[A-Za-z0-9][A-Za-z0-9_-]{0,127}$`; roots model/plugins/security/settings reserved; managed install: "Plugin settings cannot be changed in a managed install" (hermes_cli/plugins_context.py:273, plugins_state.py) Evidence in ‘plugin commands set only relative settings and preserve dotted siblings and managed installs’.
- [x] EXT-063 `state` store: `<home>/plugin-data/<ns>/state.json` mode 0600 with `.state.json.lock`; key `^[A-Za-z0-9][A-Za-z0-9_.:-]{0,127}$` without `..`; quota 10 MiB (hermes_cli/plugins_state.py, plugins_context.py:279) Evidence in ‘manifest state is isolated locked and private’.
- [x] EXT-064 `secret` access is limited to the plugin's own `requires_env`/`optional_env` names, excluding reserved, core-owned and other plugins' names (hermes_cli/plugins_context.py:151-215) Note: Read side done: `register` hands a plugin the set values of its declared names only (‘a plugin is handed only its declared values and its secrets come back masked’); the protocol has no call to set or delete a secret. — `a plugin asks Hermes over its own pipe while it works, about nothing but itself`: `ctx.secret`, `ctx.set_secret` and `ctx.delete_secret`
- [ ] EXT-065 Plugin data helper: `<home>/plugin-data/<name>/`, name `^[a-zA-Z0-9][a-zA-Z0-9._-]{0,63}$`, SQLite `data.db` in WAL (plugins/plugin_storage.py:1-47) <!-- void: the helper is a Python library; a plugin is a program of its own here, gets this folder as `data_dir` at `register` and opens its own files there -->
- [x] EXT-066 `inject_message` with a role other than user prefixes "[role] "; gateway injection needs `plugins.entries.<id>.allow_gateway_injection: true` (hermes_cli/plugins_injection.py:39) — `a plugin writes into a chat of the gateway only when the user allowed it`
- [x] EXT-067 `register_context_engine` accepts exactly one engine (hermes_cli/plugins_context.py:889) Evidence in ‘plugin middleware chains replacement objects before tool guards’ and ‘the chosen engine is asked and folds, whether it lies there as an engine or is a plugin that brings one’.
- [x] EXT-068 `register_context_reference` adds an `@prefix:`; built-ins diff, staged, file, folder, git, url are rejected (hermes_cli/plugins_context.py:910) Evidence in ‘plugin context snapshots precedence and scopes bundled workers to the profile’. What a person types in the terminal, the full-screen interface or a window is looked up before the turn: ‘only what a person typed points at files, and a refusal is the end of the turn’ (app/typed_references_tests.blood), and with a whole turn and its request in app/plugin_turn_tests.blood.
- [x] EXT-069 `register_auxiliary_task(key)` creates `auxiliary.<key>` config and `AUXILIARY_<KEY>_*` env overrides (hermes_cli/plugins_context.py:1120) — Test `a side task of a plugin has its defaults under what the user set…`. Upstream's `AUXILIARY_<KEY>_*` variables only carry the config to its own child processes; the port hands the config itself on.
- [x] EXT-070 `register_redaction_patterns` only adds patterns, each needing ≥2 literal leading characters (hermes_cli/plugins_context.py:1143) — `a plugin asks Hermes over its own pipe while it works, about nothing but itself`
- [x] EXT-071 `register_locale` / `register_locale_dir` add strings for surfaces core, tui, desktop (hermes_cli/plugins_context.py:1167,1192) Note: ‘a language a plugin brings is spoken by every surface, over the user's own words, and leaves with the plugin’, ‘a language pack is installed without a program, and a plugin that promises more is not’ (packages/plugins/language_packs_tests.blood). The packs lie in `cache/language-packs.json` of the profile, which every catalog reads.
- [x] EXT-072 `register_sdk_http_route` serves `/plugins/<id><path>` on the API server behind its key (hermes_cli/plugins_context.py:1009) — `the API server asks a plugin only for a caller with the key` (packages/server/plugin_pages_tests.blood), `a plugin answers at its own addresses on the server it named, and is gone from them when it is switched off` (app/plugin_pages_tests.blood)
- [x] EXT-073 `register_skill` exposes `<plugin>:<name>` (name `[a-zA-Z0-9_-]+`) without copying into `<home>/skills` (hermes_cli/plugins_content.py:48) Evidence in ‘plugin executable contributes qualified skills without copying files into the profile’.
- [x] EXT-074 Provider registrars exist for memory, context engine, dashboard auth (launch scope only), platform, platform handler, Slack action, Telegram handler, skill_catalog, login_backend, browser_page_backend, image_gen, video_gen, web_search, browser, sdk_terminal, terminal_environment, secret_source, tts, transcription, delegation, approval presenter/transport (hermes_cli/plugins_context.py:533-1120) Note: image_gen, video_gen, tts, transcription and web_search with page reading work, in turns, in voice mode and for voice messages of a chat (`a plugin makes pictures, speech and search results when the user chose it, and sees no file the model may not read`, app/plugin_media_tests.blood). The approval presenter is `approval_transports`: a plugin here only ever shows the question and hands an answer back. Dashboard auth works (`dashboard_auth_providers`, tests `a plugin offers ways to sign in, and only its answer lets somebody in`, `a plugin's own process signs people in to the dashboard, and one that hangs signs nobody in`). `terminal_environment`, `browser` and `delegation` are asked with `backend` (`the places a plugin brings are asked by name, and one that refuses, dies or hangs says so`, app/plugin_backends_tests.blood; packages/terminal/plugin_place_tests.blood, packages/browser/plugin_cloud_tests.blood, packages/agent/strategy_tests.blood), `skill_catalog` see EXT-335. sdk_terminal is upstream's typed form of terminal_environment and has no wire of its own. login_backend and browser_page_backend are refused to plugins in their own process upstream too (hermes_cli/plugin_isolation.py:47), and every plugin is one here.
- [x] EXT-075 Approval transport name `[a-z0-9][a-z0-9_-]{0,63}`, "builtin" reserved, duplicates rejected (hermes_cli/plugins.py:700-718) Evidence in ‘plugin section and approval identifiers enforce exact length and character boundaries’ and ‘plugin middleware chains replacement objects before tool guards’.
- [x] EXT-076 Runtime facts exposed: profile_name, process_role, inventory, session_cwd, session_surface, turn_client, turn_origin, session_viewers, active_clients, session_source, in_delegated_child, fork_origin, current_cron_execution, cron_delivery_platforms, cron_agent_scheduling_allowed, webhook_delivery_platforms (hermes_cli/plugins_context.py:433-765) — `turn_client` and `webhook_delivery_platforms` in `ctx.facts`: hermes.plugins host_tests; what fills them: hermes.rpc test `a turn knows the program its message was typed in, by the name that program gave itself`, hermes.gateway test `a run that answers on a public page never tells its error there, nor that it cannot begin`. Differs: words sent into a running turn from another window leave `turn_client` as it was
- [x] EXT-077 Actions exposed: post_message, ask_choice, request_approval, call_tool, dispatch_tool, tool_interrupted, spawn_task, on_unload (hermes_cli/plugins_context.py:506-885) — Tests in packages/plugins/host_tests.blood and app/plugin_host_tests.blood. `spawn_task` and `on_unload` are the plugin's own process and the end of its stdin: `session shutdown sends EOF to registered children`.
- [x] EXT-078 `side_question(token, prompt, timeout=15)`, `fork_session`, `post_card` are capability-gated (hermes_cli/plugins_capability_ctx.py:33-122) — `a plugin asks the finished turn's model one question, and a second one in that turn gets nothing`, `nobody asks without the user's yes, and never beside a job nobody waits for`; `post_card`: EXT-319
- [x] EXT-079 `register_rpc`, `emit_to_session`, `request_client(timeout=60)` let plugins talk to connected clients (hermes_cli/plugin_rpc.py:35-55) — Test `a window calls the methods of its plugin, and the plugin asks its own half in the window`.
- [x] EXT-080 Idle tasks: name `^[a-z0-9][a-z0-9_-]{0,63}$`, minimum interval 1 h, `first_run` defer|immediate, state `<data>/idle-tasks/<name>.json` {last_run_at, run_count, paused, last_summary ≤2000, last_status, last_error}, 4 s shutdown join (hermes_cli/plugins_idle_tasks.py:40,377) — `an idle task waits one interval, runs when Hermes was idle long enough, and can be paused`, `one run at a time over all processes…`. A gateway that stops ends the process of the task at once instead of waiting 4 s, and nothing is written down. Only the gateway polls, not the terminal

### 3.5 Capabilities and consent

- [x] EXT-081 Capability ids: tools.override, llm.provider_override, llm.model_override, llm.agent_id_override, llm.profile_override, llm.task_override, llm.side_question, llm.session_fork, skills.catalog, conversation.cards, gateway.platform_actions (hermes_cli/plugin_capabilities.py:36) — `capability registry accepts all upstream names exactly once`
- [x] EXT-082 Grants are stored in `plugins.entries.<id>.granted_capabilities` with `capabilities_consent {hash, granted_at}`; hash is sha256 of the sorted newline-joined list (hermes_cli/plugin_capabilities.py:73) — `commands grant only after explicit consent and record the declared hash`
- [x] EXT-083 A changed source or capability set invalidates consent: "The source or capability review changed. Re-open the install dialog to review it again." (hermes_cli/plugin_capabilities.py:122) — ‘a blocked update shows what the scan found, and a refused install says why in a word a client can act on’ (packages/rpc/plugins_manage_tests.blood: another commit or other capabilities than the user agreed to are refused), ‘a reviewed commit is held at install without pinning the plugin’ (packages/plugins).

### 3.6 Shell hooks (`hooks:` in config.yaml)

- [x] EXT-084 `hooks.<event>: [{command, matcher, timeout, fail_closed|failClosed, async_rewake|asyncRewake}]`; default timeout 60 s, max 300 (async_rewake default 3600, max 86400) (agent/shell_hooks/spec.py:200) — `rewake limits events and routes exit two to the originating session`
- [x] EXT-085 Reserved non-event keys under `hooks`: output_spill, outbound, fail_closed_default (agent/shell_hooks/spec.py:109)
- [x] EXT-086 Unknown event names warn and suggest a close match; transform_api_error_classification, pre_background_review, llm_http_response are unsupported for shell hooks (agent/shell_hooks/spec.py, hermes_cli/plugins.py:237) Evidence: ‘unknown and unsupported shell hook events warn with a close match’.
- [x] EXT-087 `matcher` is a regex full-match used only for pre_tool_call, on_tool_start, post_tool_call; an invalid regex is matched literally (agent/shell_hooks/spec.py:29) — `shell matcher full matches and failed closed launch errors`
- [x] EXT-088 The command is argv-split (no shell), runs in its own process group, the tree is killed on timeout; env is scrubbed under profile multiplexing (agent/shell_hooks/spawn.py:76) Evidence: ‘a shell hook is split without a shell, gets no credential and loses its whole tree on timeout’; the environment is always a short allow-list, multiplexing or not.
- [x] EXT-089 stdin JSON: {hook_event_name, tool_name, tool_input, session_id, cwd, profile, extra} (§4.2) (agent/shell_hooks/wire.py:17) Evidence in ‘shell consent binds event command and script bytes in one profile’.
- [x] EXT-090 stdout `{"action"|"decision": "block"|"modify"|"approve", …}` for pre_tool_call; `{"context"}` for other events; default block text "Blocked by shell hook." (agent/shell_hooks/wire.py:14) Evidence in ‘shell directives accept both dialects and prefer a veto’.
- [x] EXT-091 Exit code 2 blocks on blocking events, message from stdout JSON, else stderr, else default (agent/shell_hooks/runner.py:69)
- [x] EXT-092 `fail_closed` hooks block on any failure: "hook <cmd> failed closed: <reason>" with reasons "command not found", "command not executable", "timed out after Ns", "hook exited N with no directive", "unparseable stdout (expected a JSON object)" (agent/shell_hooks/runner.py:116) — `shell timeout and failed closed directives`, `shell matcher full matches and failed closed launch errors`
- [x] EXT-093 First use of each (event, command) asks "Allow this hook to run? [y/N]: "; approvals persist in `<home>/shell-hooks-allowlist.json` (mode 0600, lock file) (agent/shell_hooks/consent.py:37,168)
- [x] EXT-094 `--accept-hooks`, `HERMES_ACCEPT_HOOKS` or `hooks_auto_accept: true` approve without prompting; non-TTY without them skips the hook (agent/shell_hooks/consent.py:2) Evidence in ‘noninteractive shell consent accepts the flag environment or configuration independently’.
- [x] EXT-095 A script changed since approval is reported "script content changed since approval" (agent/shell_hooks/consent.py:326)
- [x] EXT-096 async_rewake hooks run in the background; exit 2 wakes the session with stderr (else stdout) as a `hook_wake` event; rewake events: on_session_start, post_tool_call, post_llm_call, on_session_end, subagent_stop (agent/shell_hooks/rewake.py:68, spec.py) — `rewake limits events and routes exit two to the originating session`; it reaches the chat as a turn: `a result reaches its chat once the chat rests, and /stop ends what the chat left at work` (gateway)
- [x] EXT-097 Rewake limits: 64 live runs, 4096 tracked files, 2 s stop grace, checkpoint after `max_consecutive_wakes` (20) (agent/shell_hooks/rewake.py:68-75) — `a hook that looked at an edit says whether a newer one has replaced it`, `the next firing in a session takes the place of the waiting hook, which may hand back what it holds and wakes nobody`. Open: a run is not stopped when its session is reset
- [x] EXT-098 Config edits to hooks are picked up by a running gateway within about 30 s (agent/shell_hooks/registry.py:96) — `a running gateway takes over shell hooks as they are edited and approved, and a mistake never switches a guard off` (looked at every 10 s)
- [x] EXT-099 `hooks.output_spill {enabled true, max_chars, preview_head 500, preview_tail 500, directory}`: oversized hook context is written to a file (default `cache/spillover`) and replaced by "[<source> truncated — N chars; full content saved to <path>; open it with read_file]" plus head/tail previews (agent/hook_output_spill.py:92) — `hooks output spill keeps oversized hook context…`
- [x] EXT-100 `hermes hooks list|ls`, `test <event> [--for-tool --payload-file]`, `revoke|remove|rm <command>`, `doctor` (hermes_cli/subcommands/hooks.py:41) — packages/cli: `hooks list and doctor show consent…; revoke takes consent back`, `hooks test filters tools…`

### 3.7 Outbound webhooks and gateway event hooks

- [x] EXT-101 `hooks.outbound: [{url, events, name, secret_env|secret, matcher, timeout}]`; non-list or malformed entry warns and is skipped; only http(s); plain http warns (agent/outbound_webhooks.py:131,180-245) — `webhook targets deduplicate match filter sign masked bytes and skip safe workers`, `webhook named targets prefer scoped environment and refuse malformed entries` — `a webhook over plain http is kept and warned about`
- [x] EXT-102 Delivery is fire-and-forget: queue of 256, one worker, default timeout 10 s (clamped 1–60), 2 attempts, 1 s backoff, no redirects (agent/outbound_webhooks.py:46-50,518-560) — `webhook targets deduplicate match filter sign masked bytes and skip safe workers`, `webhook worker sends a signed masked POST without blocking hook results`
- [x] EXT-103 With a secret, requests carry `X-Hermes-Signature-256: sha256=<hex>` plus `X-Webhook-Timestamp` / `X-Webhook-Signature-V2` (agent/outbound_webhooks.py:1-12,473) — `webhook targets deduplicate match filter sign masked bytes and skip safe workers`, `webhook worker sends a signed masked POST without blocking hook results`
- [x] EXT-104 Secrets, vault values and credential shapes are redacted from the body; binary media is not corrupted by redaction (agent/outbound_webhooks.py:284-450) — `a webhook body hides keys whatever the settings say, and leaves files in it whole`; also with `security.redact_secrets: false`
- [x] EXT-105 `HERMES_SAFE_MODE=1` or a safe worker registers no webhooks; registration is idempotent per (home, event, url) (agent/outbound_webhooks.py:92-130) — `webhook targets deduplicate match filter sign masked bytes and skip safe workers`, `webhook named targets prefer scoped environment and refuse malformed entries` — one target per event and address, however often the list is read
- [x] EXT-106 Gateway hooks load from `<home>/hooks/<name>/` holding `HOOK.yaml` (name, description, events) and a handler; "[hooks] Loaded hook 'n' for events: […]" / "[hooks] Skipping n: reason" (gateway/hooks.py:52-110) — ‘the gateway says which hooks it took and why it left the others, on its own output’ (packages/gateway/hook_directory_tests.blood). The handler is an executable that speaks JSON-RPC; a `handler.py` is skipped with a line that says so.
- [x] EXT-107 Events: gateway:startup, session:start/end/reset, agent:start/step/end, command:* wildcard; a bare base name does not match `base:x` (gateway/hooks.py:1-9,112-120) — ‘the programs in the hooks folder hear what a chat does, each step once, and may answer a command themselves’ (app/gateway_hooks_tests.blood): a chat with the real agent behind it. `agent:step` comes once each time the model is asked, with `iteration`, `tool_names` and `tools` of the round before.
- [x] EXT-108 agent:* context: platform, user_id, chat_id, thread_id, chat_type, session_id, message (500 chars); agent:end adds response, model, provider (gateway/hooks.py:6-9) — ‘the programs in the hooks folder hear what a chat does, each step once, and may answer a command themselves’ (app/gateway_hooks_tests.blood); the cut at 500 characters in ‘a turn waits for no hook, and one that breaks or hangs keeps nothing from the others’ (packages/gateway/hook_directory_tests.blood).
- [x] EXT-109 Handler errors never block the pipeline; non-None returns are collected in order for decision events such as `command:<name>` (gateway/hooks.py:126-145) — ‘a turn waits for no hook, and one that breaks or hangs keeps nothing from the others’, ‘of the answers to a command the first that decides something counts’, ‘the hooks hear the events of a chat in the order they happened, and what still waits when the gateway ends’ and ‘a full line of events drops what comes after and says so, and the end of the gateway waits only so long’ (packages/gateway/hook_directory_tests.blood).
- [x] EXT-110 Under multiplexing each profile's hooks see only that profile's events (gateway/hooks.py:148-168) — ‘the programs in the hooks folder hear what a chat does, each step once, and may answer a command themselves’ (app/gateway_hooks_tests.blood): the hook of another profile hears nothing.

### 3.8 Install, update, remove

- [ ] EXT-111 `hermes plugins install <identifier> [--force|-f] [--ref SHA] [--allow-removed] [--no-deps|--yes-deps] [--enable|--no-enable]` (hermes_cli/subcommands/plugins.py:18-49) — Open: `--yes-deps`, since this program installs no Python packages. The other flags work
- [ ] EXT-112 `search [term] --json`, `browse`, `manifest <path> [--check]`, `validate <path> [--install-deps --catalog-entry F --require-sdk --json]` (hermes_cli/subcommands/plugins.py:50-78) — Open: `--install-deps` and `--require-sdk`, which check Python packages
- [x] EXT-113 `update [name] [--yes|-y] [--force|-f]`, `auto-update|autoupdate [on|off]`, `adopt <name>`, `trust-update-url <name>`, `check-updates|check [--json]` (hermes_cli/subcommands/plugins.py:79-141) — `commands match old list…`, `updates distinguish adopted sources…`, `an update nobody watches…`
- [x] EXT-114 `remove|rm|uninstall <name> [--force]`, `list|ls [--enabled --user --no-bundled --plain --json]`, `enable <name> [--allow-tool-override|--no-allow-tool-override]`, `disable <name> [--force]` (hermes_cli/subcommands/plugins.py:142-176) — `commands match old list…`, `installation list update remove…`, `the flags of list, enable, disable and remove`
- [x] EXT-115 `capabilities [name]`, `idle-tasks [name] [--pause T|--resume T]`, `doctor [target=.] [--ci]`, `pack install <src> [--force] | export [--enabled-only --name] | show <src>`, `show|info <name>`, `config|configure|settings <name>` (hermes_cli/subcommands/plugins.py:177-238) — `commands grant only after explicit consent…`, `commands mask configured secrets and pause a seeded task`, `doctor probes executable…`, `plugin settings editor…` and the two pack tests
- [x] EXT-116 Identifier forms: catalog name; `https://`, `http://`, `git@`, `ssh://`, `file://` URL with optional `#subdir` or `.git/subdir`; GitHub `/tree/<branch>/<path>` browser URL; `owner/repo[/subdir]` or `owner/repo#subdir`. Invalid: "Invalid plugin identifier: '…'. Use a Git URL or 'owner/repo' shorthand (optionally with a subdirectory: 'owner/repo/path/to/plugin')." (hermes_cli/plugins_cmd.py:347-389) Evidence in ‘plugin sources accept URL schemes fragments dot git boundaries and GitHub shorthand’ and ‘review catalog pin advances only to next catalog sha’.
- [x] EXT-117 `http://` and `file://` warn "Using insecure/local URL scheme. Consider using https:// or git@ for production installs." (hermes_cli/plugins_cmd_install.py:758+) Evidence in ‘Git clone errors flag local and HTTP sources and explain the timeout setting’.
- [x] EXT-118 A subdir may not escape the clone: "Plugin subdirectory 'x' escapes the repository." / "does not exist in the repository." / "is not a directory." (hermes_cli/plugins_cmd.py:392-406) Evidence in ‘installation preserves ignored and untracked files and backs up edited tracked files’.
- [x] EXT-119 Plugin names may not be empty, `.`, `..`, or contain `/`, `\`, `..` (category keys allow `/` for lookup) (hermes_cli/plugins_cmd.py:321-345)
- [x] EXT-120 Clone timeout `plugins.clone_timeout_seconds` default 300, cap 3600; hint "On a slow connection, raise plugins.clone_timeout_seconds in config.yaml." (hermes_cli/plugins_cmd.py:65-67,197) Evidence in ‘installation validates sources names and timeout’ and ‘Git clone errors flag local and HTTP sources and explain the timeout setting’.
- [x] EXT-121 Install records {pinned, revision, source, catalog{name,repo,tier,pin,sha}, update_url, allow_removed} in a locked install-metadata file outside the plugin tree (hermes_cli/plugins_cmd_git.py:38-95, plugins_cmd_install.py:640-670) — `review catalog pin advances only to next catalog sha`, `removed catalog entries require an explicit install exception`
- [x] EXT-122 `--ref` takes a 40-hex commit; a pinned plugin keeps its pin on reinstall and needs `--ref` to move: "Plugin 'x' is pinned. Reinstall it with an explicit --ref <40-character commit SHA> to change its source or revision." (hermes_cli/plugins_cmd_install.py:560,630) Evidence in ‘installation list update remove and pin against a local Git source’.
- [x] EXT-123 Existing target without `--force`: "Plugin 'x' already exists. Use force reinstall or run `hermes plugins update x`." (hermes_cli/plugins_cmd_install.py:620-628) Evidence in ‘installation preserves ignored and untracked files and backs up edited tracked files’.
- [x] EXT-124 `--force` reinstall of the same source carries user files over; edited tracked files are copied to `plugins-backup/<name>-<rev8>` with a notice (hermes_cli/plugins_cmd_install.py:600-612,672-680) Evidence in ‘installation preserves ignored and untracked files and backs up edited tracked files’.
- [x] EXT-125 Publication is atomic: clone to `.install-*` temp dir, check, scan, then swap (hermes_cli/plugins_cmd_install.py:566, plugins_transaction.py) — `scanner checks the staged tree before replacement including force`
- [x] EXT-126 After install: prompt for `requires_env` values, "Enable 'x' now? [y/N]" (memory providers: "Use 'x' as the memory provider now?"), capability consent, settings offer, live activation in a running gateway (hermes_cli/plugins_cmd_install.py:850-918) Note: the questions are done: ‘install asks for missing required values and saves them to the profile dotenv’, `after an install a memory provider is chosen only on a yes, and a required setting is asked for`; capabilities are asked for when the plugin is switched on. The live half: ‘a plugin that is switched on or off or brings a server while the program runs counts without a restart’ (app/live_plugins_tests.blood).
- [x] EXT-127 Non-interactive installs without flags fail closed: not enabled, capabilities ungranted (hermes_cli/plugins_cmd_install.py:850-905)
- [x] EXT-128 Update checks are read-only, in order: saved update_url feed, manifest/tag mismatch = needs-fixing, `git ls-remote` vs revision, else manual; feed ≤1 MiB, 10 s (hermes_cli/plugins_updates.py:1-37) — `an update feed is read only when the manifest names the saved one…`, `updates distinguish adopted sources…`
- [x] EXT-129 Auto-update runs unattended with per-plugin lock, 4 at once; a `--ref` hold prints "held with --ref (installed off the catalog pin); `hermes plugins update x` moves it" (hermes_cli/plugins_auto_update.py:24-71) — `an update nobody watches moves…`, `the gateway looks once a day…`. On purpose: one after the other instead of 4 at once, and a doubtful finding waits for a person. The notice goes to the log of the gateway
- [x] EXT-130 Config keys `plugins.auto_update_check_hours` 24, `auto_apply` true, `load_timeout_seconds` 10 (hermes_cli/config_defaults.py:1617) Evidence in ‘plugin update and startup defaults come from the shared configuration’.
- [x] EXT-131 `/plugins [update|auto-update [on|off]]` in the CLI (cli_only) lists plugins and status (hermes_cli/commands.py:307, plugins_auto_update.py:236) Evidence in ‘dispatch slash skills submit the body and plugin commands return directly’.

### 3.9 Install scan

- [x] EXT-132 Scanner `plugin-guard-v18`: verdict safe installs, caution asks, dangerous blocks and `--force` does not override (hermes_cli/plugins_install_scan.py:1-14,558-568) — Test `plugin scan skips caches demotes test findings and blocks dangerous force`.
- [x] EXT-133 Texts "Requires confirmation (caution verdict, N findings)", "Force-installed despite caution verdict (N findings)", "Blocked (dangerous verdict, …). --force does not override a dangerous verdict." (hermes_cli/plugins_install_scan.py:560-568) — Test `plugin scan skips caches demotes test findings and blocks dangerous force`.
- [x] EXT-134 Limits: 400 files, 10 MiB total, 1 MiB per file (hermes_cli/plugins_install_scan.py:118-120) Note: The limits exist in `hermes.skills.scan`, but passing one marks the scan incomplete (critical, `--force` cannot override) where upstream reports a medium finding that asks for confirmation; the fix is in packages/skills/guard.blood. — `a plugin over the size limits is reported and still installable`
- [x] EXT-135 Excluded dirs .git, __pycache__, node_modules, .venv, venv, caches; test trees scanned one severity lower (hermes_cli/plugins_install_scan.py:45-56) — Test `plugin scan skips caches demotes test findings and blocks dangerous force`.
- [x] EXT-136 Code files are exempt from env-secret-read and HTTP-with-key patterns; docs and config get the full set; comments/prose are capped lower (hermes_cli/plugins_install_scan.py:58-117,245-390) — `a plugin may read its key in code, and what its documents say counts in full`
- [x] EXT-137 A catalog maintainer's `reviewed_scan_findings` (pattern_id, file, lines, reason) removes exactly those findings, only at the reviewed pin (hermes_cli/plugins_install_scan.py:475-550) — `scanner checks the staged tree before replacement including force`, `a catalog entry keeps only fields that are what they say…`

### 3.10 Catalog, packs, default plugins

- [x] EXT-138 Live catalog from `https://hermes-assets.nousresearch.com/api/plugin-catalog.json`, fallback `https://hermes-agent.nousresearch.com/docs/api/plugin-catalog.json`, shape {entries, removed} (hermes_cli/plugin_catalog.py:51-52,675) — `catalog fallback validates pins and searches tools offline`
- [x] EXT-139 Cached at `<home>/cache/plugin-catalog.json`: TTL 6 h, max stale 24 h, failure TTL 60 s, 60 s deadline, 16 MiB cap, 5 redirects to allowed HTTPS hosts (hermes_cli/plugin_catalog.py:54-71,484) — `the saved catalog is used for six hours…`, `catalog fallback…`
- [x] EXT-140 Entry YAML schema per §4.5; `sha` must be 40-hex, `repo` https only (hermes_cli/plugin_catalog.py:146-312, plugin-catalog/README.md) — `a catalog entry keeps only fields that are what they say…`
- [x] EXT-141 `removed.yaml` {name, repo, reason, date} blocks install, update, enable and load (hermes_cli/plugin_catalog.py:335-482) Evidence: ‘the kill list blocks install, update, enable and load’.
- [x] EXT-142 `--allow-removed` bypasses with "--allow-removed set — skipping the catalog kill-list check. This plugin may have been removed for security reasons." (hermes_cli/plugins_cmd_install.py:790) — `removed catalog entries require an explicit install exception` — the test reads the warning word for word
- [ ] EXT-143 `default: true` entries (official/verified only) are installed and enabled once per home, recorded under `_default_plugins_installed`; user removal sticks (hermes_cli/default_plugins.py:1-25) <!-- void: D32: the catalog's only default entry is a Python plugin, which cannot run here (D3), so no plugin is ever installed unasked -->
- [ ] EXT-144 `ensure` preflight exit codes 0 ok, 2 owed, 3 timeout, 4 skipped; timeouts 300 s (120 s on profile create); failed installs back off 1 h doubling to 1 week (hermes_cli/default_plugins_ensure.py:25-30, default_plugins.py:20-25) <!-- void: D32: the catalog's only default entry is a Python plugin, which cannot run here (D3), so no plugin is ever installed unasked -->
- [ ] EXT-145 `security.allow_lazy_installs: false` or `HERMES_DISABLE_LAZY_INSTALLS=1` fetches no default plugins (plugin-catalog/README.md:323) <!-- void: D32: the catalog's only default entry is a Python plugin, which cannot run here (D3), so no plugin is ever installed unasked -->
- [x] EXT-146 `hermes-pack.yaml`: name, description, author, version, plugins[{name|repo, subdir, ref(40-hex, required)}], config seeds, skills (displayed, not installed); ≤1 MiB, 15 s fetch (hermes_cli/plugin_packs.py:18-69) — `a pack names each plugin with its commit…`, `a pack is shown before anything is fetched…`. `mcp_allowlist` is refused too: it is a grant
- [x] EXT-147 Packs may not set `granted_capabilities`, `capabilities_consent`, `allow_*` or secret-shaped keys at any depth; export strips them (hermes_cli/plugin_packs.py:21-117,443) — `pack refuses nested grants unpinned entries and secrets in lists`

### 3.11 Portable `plugin.json` plugins

- [x] EXT-148 `$schema` must be `https://agent-plugins.org/schemas/1.0.0/plugin.schema.json`; name 1-64 `[a-z0-9.-]`, no `--` or `..`; unknown top-level fields are ignored with a diagnostic (hermes_cli/agent_plugins.py:48-59,232-263) — `portable manifests report unknown fields and skills keep the length limits`
- [x] EXT-149 Skills under `skills/<name>/SKILL.md`: name equals directory (`[a-z0-9-]`, ≤64), description 1-1024, optional license, compatibility ≤500, metadata str→str, allowed-tools str or list (hermes_cli/agent_plugins.py:266-345) — `portable manifests report unknown fields and skills keep the length limits`
- [x] EXT-150 MCP servers (stdio {command,args,env,cwd} or streamable-http {url,headers}); `${PLUGIN_ROOT}`, `${PLUGIN_DATA}`; paths may not escape; SSE rejected; non-loopback URLs need https; headers dropped on cross-origin redirect (hermes_cli/agent_plugins.py:347-468) — `portable package exports only scoped launches skills and secure URLs`; packages/mcp: `cross-origin redirects strip Authorization and strict_redirect_headers strips every header`
- [x] EXT-151 Hermes extension namespace `com.nousresearch.hermes` carries server trust, timeout, costs, liveness, config schema (hermes_cli/agent_plugins.py:20,95-205,575)

### 3.12 Plugin isolation host and OAuth

- [x] EXT-152 `plugins.isolation: in_process|host`; host runs third-party plugins in one child process per profile; `plugins.host.launcher` prefixes the command (hermes_cli/plugin_isolation.py:39-41, plugin_host.py:1-22, config_defaults.py:1617) Note: true by construction: every plugin is a process of its own, one per plugin instead of one per profile; the launcher: ‘under host isolation a plugin runs behind the launcher, and with one nobody can read it does not run’ (packages/plugins/process_tests.blood).
- [x] EXT-153 In host mode, paths that would import user code in-process (category providers, model providers that build their own client, dashboard plugin APIs) refuse with a reason (hermes_cli/plugin_isolation.py:1-20) Note: true by construction: no code of a plugin is ever run inside the program, so there is nothing to refuse; a secret store is refused under host isolation as upstream does: ‘a secret store is a plugin of its own that is asked by name, and a refused one starts nothing’ (packages/plugins/providers_tests.blood).
- [x] EXT-154 Host start timeout 30 s, shutdown grace 3 s, at most 3 restarts per 600 s; when it dies, tool calls return errors and Hermes keeps running (hermes_cli/plugin_host.py:15-22,61-71) Note: ‘a plugin that is told to end has three seconds for it, and one that stays is ended’, ‘a plugin that does not answer its registration in time is off, and Hermes goes on’ (packages/plugins/process_tests.blood), ‘a plugin that keeps dying is started again three times in ten minutes, and gets a new process with the next load’ (packages/plugins/reload_tests.blood). The start has `plugins.load_timeout_seconds` (10), upstream's limit for one plugin; its 30 s are for the process all plugins share, which is not here.
- [x] EXT-155 `oauth:` manifest entry {id, authorize_url, token_url, scopes, client_id_env, hosts, client_secret_env, authorize_params, scope_separator, redirect_port, redirect_path, redirect_host, store}; https only (hermes_cli/plugin_oauth.py:44-80) — ‘an oauth entry of a manifest is taken only when every part of it is sound’ and ‘a declared sign-in is shown to the user and checked before it goes to the catalog’ (packages/plugins/oauth_tests.blood).
- [x] EXT-156 `hermes auth add <plugin>:<id>` runs PKCE; grants in `auth.json` section `plugin_oauth`, refreshed 120 s before expiry, token timeout 10 s; changing the entry requires sign-in again (hermes_cli/plugin_oauth.py:1-43) — ‘signing in to what a plugin declared asks the browser with a proof, and keeps only a whole grant’ (packages/plugins/oauth_tests.blood).
- [x] EXT-157 `requires_auth` providers are used only via host-attached requests; the plugin never sees the token (plugin-catalog/README.md rule 11, hermes_cli/plugin_provider_requests.py:244) — ‘a plugin uses the user's sign-in and sees its token nowhere: not in its environment, its requests or an answer’ (app/plugin_calls_tests.blood); the requests with the Codex sign-in in packages/plugins/oauth_tests.blood.

### 3.13 Dashboard/API routes for plugins

- [x] EXT-158 `GET /api/dashboard/plugins`, `/rescan`, `/hub`, `/catalog`; `GET|PUT /api/dashboard/plugins/auto-update`; `POST /api/dashboard/plugins/{name}/visibility` (hermes_cli/web_routers/dashboard_ui.py:112-373) — ‘a plugin's page is listed once the user switched the plugin on, and never twice’, ‘the hub tells what is installed and switches it’ and ‘a plugin from the catalog is installed, asks before it may do more, is updated and removed’ (packages/dashboard/plugin_pages_tests.blood).
- [x] EXT-159 `POST /api/dashboard/agent-plugins/install|update-all|activate|{name}/enable|{name}/disable|{name}/update`, `DELETE /api/dashboard/agent-plugins/{name}`, `PUT /api/dashboard/plugin-providers` (hermes_cli/web_routers/dashboard_ui.py:203-344) — ‘the hub tells what is installed and switches it’ and ‘a plugin from the catalog is installed, asks before it may do more, is updated and removed’ (packages/dashboard/plugin_pages_tests.blood).
- [x] EXT-160 Plugin dashboard APIs mount at `/api/plugins/<name>/`, hot-mounted after install (hermes_cli/web_server_dashboard.py:1320-1536, web_server_plugin_remount.py:74) — `the dashboard asks a plugin only for somebody it knows, on its own pages` (packages/server/plugin_pages_tests.blood), `a plugin answers at its own addresses …` (app/plugin_pages_tests.blood). The plugins of another profile answer only in the dashboard of that profile
- [x] EXT-161 `GET /api/desktop-plugins/root|list|read`, `POST /api/desktop-plugins/reconcile|adopt` (hermes_cli/web_routers/desktop_plugins.py:117-154) — ‘desktop halves are webapp only and reads refuse links and parent paths’ (packages/dashboard/extras.blood).

### 3.14 Single-select plugin kinds

- [x] EXT-162 `memory.provider` selects one provider (default "" = built-in only); discovery order bundled, user, project, entry points `hermes_agent.memory_providers` (bundled first) (plugins/memory/__init__.py:34) Python entry points do not exist here. Evidence in ‘provider selection is exclusive bundled first and disabled before launch’ and ‘the chosen memory provider recalls before a turn and hears of it after, and nobody else is told a word’.
- [x] EXT-163 A provider listed in `plugins.disabled` is off: "⚠ Memory provider 'X' is turned off: plugins.disabled lists it, so external memory is off (built-in memory still works). Turn it back on …"; missing dependencies: "run `hermes pm repair`, then restart Hermes" (plugins/memory/__init__.py:709) The `pm repair` text is about Python packages; a provider that does not start says so with its own error instead. Evidence in ‘a memory provider that hangs, died or is not ready never stops a turn, and the user is told once’.
- [x] EXT-164 Only the active provider's CLI commands and skills are registered (plugins/memory/__init__.py:587,729) A provider that is not chosen is never started, so it registers nothing. Evidence in ‘the chosen memory provider recalls before a turn and hears of it after, and nobody else is told a word’.
- [x] EXT-165 MemoryProvider contract (§5) with lifecycle hooks: prefetch before turn, sync_turn after, on_session_end/switch, on_pre_compress, on_delegation, on_memory_write (agent/memory_provider.py:148-338) Evidence in ‘the chosen memory provider recalls before a turn and hears of it after, and nobody else is told a word’, ‘notes the built-in memory saved and work of a subagent are told to the provider’ and ‘the provider hears of a branch, of turns taken back and of a conversation made shorter, and adds to the summary’. Note: on_session_end is sent when a gateway chat ends, not when a program ends; a fold by `/compress` does not ask the provider.
- [x] EXT-166 Provider config UI: field kinds text/select/secret/bool/number/json, storage flat_json|provider, `GET|PUT /api/memory/providers/{name}/config`, `POST …/setup` (plugins/memory/config_schema.py, hermes_cli/web_routers/memory_providers.py:523-569) Note: the field kinds, `setup` and where the answers go are there and tested (`hermes.plugins.MemoryDesk`, app/features_memory_tests.blood). The three dashboard routes: packages/dashboard/memory_providers_tests.blood.
- [x] EXT-167 Recall query rewrite (aux task `memory_query_rewrite`): input cap 4000 (3000 head + 900 tail, "[... middle omitted ...]"), output ≤320 chars, must be a grounded question, max_tokens 96, temperature 0 (plugins/memory/query_rewrite.py:53) Evidence in ‘a message becomes one question about the user, and anything else the model says is thrown away’, ‘a long message is asked about without its middle, and a model that is gone costs nothing’ and ‘a provider may have the message made into a question before it searches’.
- [x] EXT-168 `context.engine` default "compressor"; a plugin engine replaces it (plugins/context_engine/__init__.py, agent/context_engine/contract.py:185) Evidence in ‘the chosen engine decides and folds, with the system prompt as it was’, ‘compress goes through the chosen engine with its topic, and the built-in compressor steps in where it fails’, ‘an engine that asked for it chooses messages and hears once when a conversation begins and when it is over’. In chats: ‘compress in a chat asks the engine the user chose, and a message that comes meanwhile waits for it’, ‘the engine the user chose folds a chat that rests and one that is too large for its next turn’. Upstream asks the engine at these three places too; when a chat is due there, the gateway decides.
- [ ] EXT-169 `cron.provider` "" = in-process scheduler; `chronos` is the managed NAS provider (plugins/cron_providers/__init__.py:22) <!-- void: D32: the built-in scheduler is the only one; `chronos` is the managed service of Nous Research (D11) -->
- [x] EXT-170 Secret-store plugins register through `register_secret_store`; refused when disabled, removed or under host isolation (plugins/secret_store/__init__.py:99) Note: ‘a secret store is a plugin of its own that is asked by name, and a refused one starts nothing’ (packages/plugins/providers_tests.blood).
- [x] EXT-171 `delegation.backend` "default" strips service_tier, instructions and toolsets (plugins/delegation/default/__init__.py:16) — `the default delegation has no speed, no instructions and no tools of its own, whatever its section says`

### 3.15 Remote config backend

- [ ] EXT-172 Selected by `HERMES_CONFIG_BACKEND=remote`; `HERMES_CONFIG_REMOTE_URL` (default https://config-config.nousresearch.com), `HERMES_CONFIG_INSTANCE_ID` (plugins/config_backends/remote/client.py:20-22) <!-- void: D32: the remote config service of Nous Research is not in the port -->
- [ ] EXT-173 API `/v1/config/self?profile=`; headers Authorization Bearer, X-Hermes-Instance-Id, If-None-Match; 15 s timeout (plugins/config_backends/remote/client.py:86) <!-- void: D32: the remote config service of Nous Research is not in the port -->
- [ ] EXT-174 Polls every 300 s (min 30); boot retries at 10 s and 20 s, max wait 20; fails closed (plugins/config_backends/remote/backend.py:38-45) <!-- void: D32: the remote config service of Nous Research is not in the port -->
- [ ] EXT-175 Writes are key-level compare-and-swap; nothing is written to config.yaml (plugins/config_backends/remote/backend.py:6, diff.py) <!-- void: D32: the remote config service of Nous Research is not in the port -->
- [ ] EXT-176 Value resolution, path mapping and secret-key classification match the vendored conformance fixtures (plugins/config_backends/remote/values.py:31-120) <!-- void: D32: the remote config service of Nous Research is not in the port -->

### 3.16 Dashboard auth providers

- [x] EXT-177 basic: `dashboard.basic_auth.username` + `password|password_hash`, `secret`; scrypt, HMAC tokens; `HERMES_DASHBOARD_BASIC_AUTH_*` (plugins/dashboard_auth/basic/__init__.py:8-70) — `a password is kept as a hash with a signing secret, and its first line is all of it`, `a public dashboard is behind its sign-in, and signing out ends the session`, `without a usable password nothing is written`
- [x] EXT-178 drain: `HERMES_DASHBOARD_DRAIN_SECRET` ≥256 bits, guards `/api/gateway/drain`, config `dashboard.drain_auth` (plugins/dashboard_auth/drain/__init__.py:34-57) — `the key of a hosting service opens the drain route and nothing else, and nothing else opens that route`, `a key that is easy to guess counts as none`
- [ ] EXT-179 nous: `dashboard.oauth.client_id` / `HERMES_DASHBOARD_OAUTH_CLIENT_ID`, portal https://portal.nousresearch.com; never ship a registered client id (plugins/dashboard_auth/nous/__init__.py:39,212) <!-- void: D12 and D32: signing in with Nous needs a client id that belongs to Nous Research; any OpenID provider of the user's own works -->
- [x] EXT-180 self-hosted OIDC: `dashboard.oauth.self_hosted.{issuer,client_id}`, `HERMES_DASHBOARD_OIDC_ISSUER|_CLIENT_ID`, scopes openid profile email, RS256/ES256 (plugins/dashboard_auth/self_hosted/__init__.py:47-52) — `the identity providers come from the settings, the environment first, and none has a client of its own`, `a token counts only with the right signature, for this client, from this issuer and in its time`
- [x] EXT-181 session token: `HERMES_DASHBOARD_SESSION_TOKEN` (supports `file:<path>`), `dashboard.session_token_auth.enabled` (plugins/dashboard_auth/session_token/__init__.py:5-61) — `the session token comes from the environment or the file it names`, `the token of a deployment opens a dashboard with a sign-in to programs, and nothing else does`, `a token this deployment was given counts for others too, unless the settings say no`

### 3.17 disk-cleanup

- [x] EXT-182 Tracks only paths that did not exist before a `write_file`/`patch`/terminal call and exist after (terminal tokens starting `/` or `~`); pre-call entries expire after 3600 s (plugins/disk-cleanup/__init__.py:3) — `disk-cleanup notes only what a call made, and takes away the test files when the session ends`, `disk-cleanup forgets a call without an end after an hour, and only asks about old browser profiles`. The plugin is part of this program and answers through the same protocol as every other one.
- [x] EXT-183 Runs quick cleanup at session end when test files were tracked (plugins/disk-cleanup/__init__.py:124-134) — `disk-cleanup notes only what a call made, and takes away the test files when the session ends`
- [x] EXT-184 `/disk-cleanup help|status|dry-run|quick|deep|track <path> <category>|forget <path>`; outputs "[disk-cleanup] Cleaned N files + M empty dirs, freed X.", "Dry-run preview (nothing deleted):", "Unknown subcommand: X", "Usage: …" (plugins/disk-cleanup/__init__.py:177) — `disk-cleanup leaves the files of a repository alone, and cleans its own scratch below /tmp`, `disk-cleanup deletes by kind and age, and nothing that is not where it was`
- [x] EXT-185 State `<home>/disk-cleanup/tracked.json` (.bak, .tmp; entries {path,timestamp,category,size}) and `cleanup.log` "[YYYY-MM-DD HH:MM:SS] msg" UTC (plugins/disk-cleanup/disk_cleanup.py:62) — `disk-cleanup notes only what a call made, and takes away the test files when the session ends`, `disk-cleanup leaves the files of a repository alone, and cleans its own scratch below /tmp` (broken notes come back from the copy)
- [x] EXT-186 Categories temp, test, research, download, chrome-profile, cron-output, other; auto-delete test any age, temp >7 d, cron-output >14 d; prompt-only research >30 d, chrome-profile >14 d, any >500 MB (plugins/disk-cleanup/disk_cleanup.py:103) — `disk-cleanup deletes by kind and age, and nothing that is not where it was`, `disk-cleanup forgets a call without an end after an hour, and only asks about old browser profiles`
- [x] EXT-187 Deletes only under the Hermes home or `/tmp/hermes-*`; protected top-level dirs, git-tracked files and relinked paths are never deleted; test names `test_*`, `tmp_*`, `*.test.{py,js,ts,md}` (plugins/disk-cleanup/disk_cleanup.py:127) — `disk-cleanup deletes by kind and age, and nothing that is not where it was` (links, protected folders, a home that moved), `disk-cleanup leaves the files of a repository alone, and cleans its own scratch below /tmp`

### 3.18 security-guidance

- [x] EXT-188 Checks `write_file` (path, content), `patch` (path, new_string, patch), `skill_manage` (file_path, file_content, new_string) on pre_tool_call and transform_tool_result; error results skipped (plugins/security-guidance/__init__.py:27) — `security-guidance scans 25 rules with file-extension scoping and windowing`, `security-guidance warns by default, skips error results, blocks and disables via env`
- [x] EXT-189 Warn mode appends "⚠️ Security guidance — N pattern(s) matched (names)" plus reminders; `SECURITY_GUIDANCE_BLOCK` truthy blocks with "security-guidance refused this write: … To override, unset SECURITY_GUIDANCE_BLOCK and retry."; `SECURITY_GUIDANCE_DISABLE` turns it off (plugins/security-guidance/__init__.py:125) — `security-guidance warns by default, skips error results, blocks and disables via env`
- [x] EXT-190 25 rules with per-rule file-extension sets; 256 KiB windows with 4 KiB overlap (plugins/security-guidance/patterns.py:27-149) — `security-guidance scans 25 rules with file-extension scoping and windowing`

### 3.19 hermes-achievements

- [ ] EXT-191 Dashboard tab "Achievements" at `/achievements` after analytics, version 0.4.0 (plugins/hermes-achievements/dashboard/manifest.json:7) <!-- void: D32: the achievements page is a Python plugin with a page of its own, not part of the agent -->
- [ ] EXT-192 `GET /achievements` {achievements, unlocked_count, discovered_count, secret_count, total_count, error, generated_at, is_stale, scan_meta}; `GET /scan-status`; `GET /recent-unlocks` (20, newest first); `GET /sessions/{session_id}/badges`; `POST /rescan`; `POST /reset-state` (plugins/hermes-achievements/dashboard/plugin_api.py:855-903) <!-- void: D32: the achievements page is a Python plugin with a page of its own, not part of the agent -->
- [ ] EXT-193 Catalog of 60 achievements with ids, names, descriptions, categories, metrics, thresholds and tiers Copper, Silver, Gold, Diamond, Olympian; multi-condition and secret variants (plugins/hermes-achievements/dashboard/plugin_api.py:38-136) <!-- void: D32: the achievements page is a Python plugin with a page of its own, not part of the agent -->
- [ ] EXT-194 Snapshot TTL 120 s; files `<home>/plugin-data/hermes-achievements/{scan_snapshot.json, scan_checkpoint.json (schema_version 2), state.json {"unlocks":{}}}`, migrated from `plugins/hermes-achievements/` (plugins/hermes-achievements/dashboard/plugin_api.py:25,142) <!-- void: D32: the achievements page is a Python plugin with a page of its own, not part of the agent -->
- [ ] EXT-195 Metrics come from scanning session messages with fixed regexes (errors, ports, installs, files) (plugins/hermes-achievements/dashboard/plugin_api.py:32-35) <!-- void: D32: the achievements page is a Python plugin with a page of its own, not part of the agent -->

### 3.20 Kanban dashboard plugin (mounted `/api/plugins/kanban/`, file plugins/kanban/dashboard/plugin_api.py)

- [x] EXT-196 `GET /board?tenant&include_archived&board&workflow_template_id&current_step_key&cards=compact` → {columns:[{name,tasks}], tenants, assignees, latest_event_id, now, cards?}; compact card id,title,status,assignee,priority,tenant,created_at,started_at,last_heartbeat_at,block_kind; summary preview 200 (plugins/kanban/dashboard/plugin_api.py:435) — ‘dashboard card filters, completed order, preview, project and worker overrides survive creation’ and ‘compact board and full detail, event cursor, authorization and stale tabs’ (packages/kanban/api_tests.blood). Mounted behind the sign-in: ‘the board is behind the login like the routes next to it: a read, a write, an upload and the socket’ and ‘the board's requests reach the program with the profile they are for, and what it answers goes back’ (packages/server/plugin_routes_tests.blood).
- [x] EXT-197 `GET /tasks/{id}` (plugins/kanban/dashboard/plugin_api.py:457); `POST /tasks` {title, body, assignee, tenant, priority, workspace_kind, workspace_path, parents, triage, idempotency_key, max_runtime_seconds, skills, goal_mode, goal_max_turns, model_override, provider_override, reasoning_effort, project_id} → {task, warning?} (plugins/kanban/dashboard/plugin_api.py:513) — ‘the board's requests make, show, change and delete cards, and refuse with the words a person acts on’ (packages/kanban/http_tests.blood).
- [x] EXT-198 `PATCH /tasks/{id}` {status, assignee, priority, title, body, result, block_reason, summary, metadata, model_override, provider_override, clear_model_override, reasoning_effort, clear_reasoning_effort}; "Cannot set status to 'running' directly; use the dispatcher/claim path"; `DELETE /tasks/{id}` (plugins/kanban/dashboard/plugin_api.py:662,779,806) — The test of EXT-197, and ‘a person's move on the board stops the worker, keeps a review a review and takes back what was built on a reopened card’ (packages/kanban/http_tests.blood).
- [x] EXT-199 Attachments: `GET|POST /tasks/{id}/attachments` (413 "attachment exceeds N MB limit"), `GET|DELETE /attachments/{id}` (plugins/kanban/dashboard/plugin_api.py:543-609) — ‘attachments, runs, warnings, home channels and the nudge answer over the same surface’ (packages/kanban/http_tests.blood), ‘dashboard attachments report 413 at the shared boundary and permit download and removal’ (packages/kanban/api_tests.blood); the upload through the server is in the mount test of EXT-196.
- [x] EXT-200 `POST /tasks/{id}/comments`, `POST|DELETE /links`, `POST /tasks/bulk` → {results:[{id,ok,error?}]}, 400 "ids is required" (plugins/kanban/dashboard/plugin_api.py:889-947) — ‘many cards at once: each gets its own answer and one that refuses stops no other’ (packages/kanban/http_tests.blood), ‘comments and dependency changes expose gated and removal outcomes’ (packages/kanban/api_tests.blood).
- [x] EXT-201 `GET /diagnostics`, `/workers/active`, `/runs/{id}`, `/runs/{id}/inspect`; `POST /runs/{id}/terminate` (plugins/kanban/dashboard/plugin_api.py:971-1075) — ‘attachments, runs, warnings, home channels and the nudge answer over the same surface’ (packages/kanban/http_tests.blood).
- [x] EXT-202 `POST /tasks/{id}/reclaim|specify|reassign|decompose` (plugins/kanban/dashboard/plugin_api.py:1098-1129,1728) — ‘boards, projects, profiles and the side model answer over the same surface’ (packages/kanban/http_tests.blood), ‘dashboard triage reports inline refusals and shares the estimation and fanout contracts’ (packages/kanban/triage_tests.blood).
- [x] EXT-203 `POST /estimate`, `/tasks/{id}/estimate` via aux task `kanban_estimator` (temp 0, max_tokens 300, timeout 60) → {ok,est_tokens,complexity S|M|L,rationale,model} or {ok:false,reason} (plugins/kanban/dashboard/plugin_api.py:1161-1167) — ‘estimate uses the auxiliary task for both saved and draft cards’ (packages/kanban/triage_tests.blood).
- [x] EXT-204 `GET /config` from `dashboard.kanban.{default_tenant "", lane_by_profile true, include_archived_by_default false, render_markdown true}` (plugins/kanban/dashboard/plugin_api.py:1239) — ‘dashboard author and config use verified names and local fallback’ (packages/kanban/api_tests.blood).
- [x] EXT-205 `GET /home-channels`, `POST|DELETE /tasks/{id}/home-subscribe/{platform}` (plugins/kanban/dashboard/plugin_api.py:1286-1318) — ‘attachments, runs, warnings, home channels and the nudge answer over the same surface’ (packages/kanban/http_tests.blood).
- [x] EXT-206 `GET /stats`, `/assignees`, `/tasks/{id}/log?tail` (1..2000000), `POST /dispatch?dry_run&max`, `GET /model-options`, `/projects` (plugins/kanban/dashboard/plugin_api.py:1330-1517) — ‘attachments, runs, warnings, home channels and the nudge answer over the same surface’ and ‘boards, projects, profiles and the side model answer over the same surface’ (packages/kanban/http_tests.blood), ‘the board's requests reach the profiles, home channels, models and settings of this machine’ (app/kanban_api_tests.blood).
- [x] EXT-207 `GET|POST /boards`, `PATCH|DELETE /boards/{slug}?delete=`, `POST /boards/{slug}/export|switch`, `POST /boards/import` (plugins/kanban/dashboard/plugin_api.py:1535-1660) — ‘boards, projects, profiles and the side model answer over the same surface’ (packages/kanban/http_tests.blood).
- [x] EXT-208 `GET /profiles`, `PATCH /profiles/{name}`, `POST /profiles/{name}/describe-auto`, `GET /workflow`, `GET|PUT /orchestration` (plugins/kanban/dashboard/plugin_api.py:1679-1801) — ‘boards, projects, profiles and the side model answer over the same surface’ (packages/kanban/http_tests.blood), with real profiles in app/kanban_api_tests.blood.
- [x] EXT-209 `WS /events?since&board`: polls 0.3 s, ≤200 rows, {events:[{id,task_id,run_id,kind,payload,created_at}], cursor}; close 1008 when unauthorized or board archived (plugins/kanban/dashboard/plugin_api.py:1928) — ‘compact board and full detail, event cursor, authorization and stale tabs’ (packages/kanban/api_tests.blood); over a real socket ‘a browser hears over its socket what happens on a board, and 1008 where there is none’ (packages/server/plugin_routes_tests.blood).
- [x] EXT-210 Author attribution strips the email local part; loopback uses client author, host user or "dashboard" (plugins/kanban/dashboard/plugin_api.py:56)
- [x] EXT-211 Board errors 404 "board 'x' does not exist" / "board 'x' is archived" (plugins/kanban/dashboard/plugin_api.py:115)

### 3.21 Skills: format and discovery

- [x] EXT-212 A skill is a directory with `SKILL.md`: YAML frontmatter fenced by `---` (BOM tolerated) plus markdown body; malformed YAML falls back to `key: value` line splitting (agent/skill_utils.py:189-209) — Test `frontmatter bom nested metadata and fallback`.
- [x] EXT-213 Frontmatter keys read: name, description, version, author, license, platforms, environments, requires_apps, compatibility, allowed-tools, tags, related_skills, deps, required_environment_variables, required_credential_files, metadata.hermes.{tags, related_skills, config, fallback_for_toolsets, requires_toolsets, fallback_for_tools, requires_tools, session_platforms} (tools/skills_tool.py:872-1125, agent/skill_utils.py:888-930) — `index filters nested supports platforms apps and disabled skills`, `skill setup checks profile variables and files without returning values`, `all support and excluded directories are skipped and offers apply every gate`. No app declares itself in the port, so a skill with `requires_apps` stays hidden, as an unknown app does upstream
- [x] EXT-214 `platforms: [macos|linux|windows]` filters by host OS; `environments:` and `requires_apps:` filter offers only (explicit load still works); unknown environment tags pass, unknown apps hide (agent/skill_utils.py:212-322) — Test `index filters nested supports platforms apps and disabled skills`.
- [x] EXT-215 `references/`, `templates/`, `assets/`, `scripts/` are support dirs, never scanned as skills; excluded dirs .git .github .hub .archive .curator_backups .locks .hermes-dist venvs caches (agent/skill_utils.py:33-72) — Test `index filters nested supports platforms apps and disabled skills`. — Test `all support and excluded directories are skipped and offers apply every gate`.
- [x] EXT-216 Root precedence: trusted project (`<git root>/.hermes/skills`, `.agents/skills`), `<home>/skills`, `skills.create_dir`, `skills.external_dirs` (agent/skill_utils.py:510-528,682-705) — Test `root precedence ambiguity explicit load and essential skills`.
- [x] EXT-217 Project skills load only for roots in `skills.trusted_project_dirs` with `project_discovery` true; home itself is never a project (agent/skill_utils.py:629-710) — Test `root precedence ambiguity explicit load and essential skills`. — Test `project discovery honors git trust settings home boundary and description limits`.
- [x] EXT-218 Same-name resolution: higher tier shadows (warned once); identical copies resolve to the shallowest real SKILL.md; different same-tier copies are ambiguous and addressed by relative path (agent/skill_utils.py:530-627) — Proven by `root precedence ambiguity explicit load and essential skills`, also that a skill below an ambiguous higher tier stays hidden. Open: the one-time warning in the log — The log names a hidden skill once, when a chat or a gateway starts, unless it is a copy of the other: `the log names a skill that another one of its name hides, not a copy of that one`
- [x] EXT-219 `skills.disabled` and `skills.platform_disabled.<platform>` hide skills by name or load path; `hermes-agent` is essential and cannot be disabled (hermes_cli/skills_config.py:23-40, agent/skill_utils.py:366-386) — Test `root precedence ambiguity explicit load and essential skills`. — Test `disabled global and platform scalars combine without disabling essential skills`.
- [x] EXT-220 `metadata.hermes.config` entries {key, description, default, prompt} are resolved from config and appended as "[Skill config (from <home>/config.yaml): …]" with "(not set)" for empty (agent/skill_commands.py:254-270, agent/skill_utils.py:906-1010) — Test `slash config resolves configured default and missing values`.
- [ ] EXT-221 `deps:` names are installed on load; failure adds `deps_note` "Tool dependencies could not be installed — … Run `hermes pm install …` and reload." (tools/skills_tool.py:1090-1112) Note: The note is there (`deps_note` in `packages/skills/setup_tests.blood`), and in this program it always comes: `hermes pm`, which would install the package, is not ported
- [x] EXT-222 Required env vars are prompted for where the surface allows, saved to `.env`, and passed to terminal/execute_code; Hermes-managed credentials are refused (`env_passthrough_refused`) (tools/skills_tool.py:872-932) — the variables of a skill reach the scripts and commands of its conversation: `a variable a skill asked for reaches scripts of its conversation, a credential of Hermes does not`. A value typed during a conversation reaches the next command: `a value saved during the conversation reaches the next command, and no credential of Hermes does`
- [x] EXT-223 Category `DESCRIPTION.md` files describe directories and are seeded with bundled skills (agent/prompt_builder.py:1100, tools/skills_sync.py:486) — Test `bundled sync preserves edits additions and intentional removals`.

### 3.22 Skills: system prompt index

- [x] EXT-224 The "## Skills" block with `<available_skills>` grouped by category, `- name: description`, exact preamble and closing line (§4.6) (agent/prompt_builder.py:1400-1510) — Test `terminal toolset in a fresh profile and optional bundled oracle`.
- [x] EXT-225 Single-skill categories print as one top-level row; demoted categories print "category [names only]: a, b" (agent/prompt_builder.py:1400-1455) — Test `index filters nested supports platforms apps and disabled skills`. — Test `terminal toolset in a fresh profile and optional bundled oracle`.
- [x] EXT-226 Description clipped to `skills.index_desc_limit` (default 60, 60..1024) (agent/skill_utils.py:1013-1055) — Test `terminal toolset in a fresh profile and optional bundled oracle`. — Test `project discovery honors git trust settings home boundary and description limits`.
- [x] EXT-227 A description containing injection patterns is shown as "[BLOCKED: description contained potential prompt injection]"; names that cannot be shown unchanged are omitted (agent/prompt_builder.py:1330-1398) — Test `index blocks instruction descriptions and omits unsafe names`.
- [x] EXT-228 The index is snapshotted to `<home>/.skills_prompt_snapshot.json` (version 8), valid while the file manifest matches (agent/prompt_builder.py:1047-1150,1637) — Test `version eight prompt snapshot follows file content category files and description limit`.
- [x] EXT-229 The prompt bytes never change mid-conversation; additions and removals arrive as a "[System: The skills available in this conversation changed after its system prompt was built." note on the next user turn (agent/skills_index_delta.py:1-35) — Test `index filters nested supports platforms apps and disabled skills`.
- [ ] EXT-230 Managed `gateway:<slug>` guides appear when the token flag grants them; content from `GET /v1/skills/<slug>` with TTL/ETag cache (tools/gateway_skills.py:1-10) <!-- void: D32: the guides come from the tool gateway of Nous Research and need an account there (D11) -->

### 3.23 Skill tools

- [ ] EXT-231 `skills_list(category?)` → {success, skills, categories, count, hint}; empty: "No skills found in skills/ directory."; includes plugin and gateway skills (tools/skills_tool.py:634-668,1134-1147; schema §4.7) Note: The shape, the group filter, the empty answer and the skills of plugins are proven (`the list of skills names its groups, its length and what to do next, and says when there is none`). Open: the skills of the Nous tool gateway, which need a Nous account
- [x] EXT-232 `skill_view(name, file_path?)` → {success, name, description, tags, related_skills, content, path, skill_dir, linked_files, usage_hint, required_environment_variables, required_commands, missing_required_environment_variables, missing_credential_files, missing_required_commands, setup_needed, setup_skipped, readiness_status, …} (tools/skills_tool.py:1028-1132) — Test `skill setup checks profile variables and files without returning values`.
- [x] EXT-233 linked_files globs: references `*.md`; templates md/py/yaml/yml/json/tex/sh (recursive); assets all (recursive); scripts py/sh/bash/js/ts/rb (tools/skills_tool.py:846-870) — Test `skill tools create patch view support and delete`. — Test `support file globs, view refusals and containment`.
- [x] EXT-234 Errors: "Skill 'x' is not supported on this platform.", "Skill 'x' is disabled. Enable it with `hermes skills` or inspect the files directly on disk."; lookup paths may not escape the skills dirs (tools/skills_tool.py:232-248,1057-1075) — Test `root precedence ambiguity explicit load and essential skills`. — Test `support file globs, view refusals and containment`.
- [x] EXT-235 A repeat view of unchanged content returns "Skill content unchanged since it was loaded earlier in this conversation — …"; cache capped at 200 and cleared on compaction; not applied to background review (tools/skills_tool_dedup.py:33-40, skills_tool.py:1174-1198) — Test `view counts exclude repeated and background views until compaction`. — Test `view cache retains 200 distinct entries and clears on compaction`.
- [x] EXT-236 A view counts as use (usage telemetry), except in background review (tools/skills_tool.py:1188-1196) — Test `view counts exclude repeated and background views until compaction`.
- [x] EXT-237 `skill_manage({operations:[…]})` actions create, patch (old/new or full content), write_file, remove_file, delete(absorbed_into); ≤20 ops, batch is atomic; legacy flat shape still accepted (tools/skill_manager_tool.py:1037-1110, skill_manager_batch.py:26-27) — Test `skill tools create patch view support and delete`. — Test `skill validation limits support paths and catalog ownership`.
- [x] EXT-238 Limits: name ≤64 `^[a-z0-9][a-z0-9._-]*$`, category one directory, description ≤1024 and ≤ index limit when written, SKILL.md ≤100000 chars, support file ≤1 MiB (tools/skill_manager_tool.py:140-218) — Test `skill validation limits support paths and catalog ownership`.
- [x] EXT-239 write_file/remove_file only under references/, templates/, scripts/, assets/; "Path traversal ('..') is not allowed." (tools/skill_manager_tool.py:419-443) — Test `skill validation limits support paths and catalog ownership`.
- [x] EXT-240 Validation texts: "SKILL.md must start with YAML frontmatter (---)…", "Frontmatter must include 'name' field.", "SKILL.md must have content after the frontmatter…", "A skill named 'x' already exists at …" (tools/skill_manager_tool.py:178-203,561-600) — Test `skill validation limits support paths and catalog ownership`.
- [x] EXT-241 patch uses the same fuzzy matcher as the file patch tool and returns a file preview on no match (tools/skill_manager_tool.py:621-680) — Test `skill patch uses the shared fuzzy matcher and previews misses`.
- [x] EXT-242 Results carry advisory lint_warnings, syntax_error and system_prompt_preview (tools/skill_manager_tool.py:511-555, skill_linter.py:37-70) — Tests `a clean skill has no findings, and each rule finds its own fault`, `with a directory the files beside the skill are looked at too`, `a skill write carries its findings, and a patch only what it broke`, `a rewrite that keeps an old long description shows how it is clipped`, `a Python helper that does not compile is saved, reported and never run`. The syntax text does not name the Python version.
- [x] EXT-243 `skills.write_approval` stages writes {staged, pending_id, gist}; `/skills pending|approve|reject|diff|approval` reviews them (tools/skill_manager_tool.py:795-865, hermes_cli/commands.py:252-267) — Test `project trust approval and hub snapshot persist in the active profile`.
- [x] EXT-244 `skills.guard_agent_created` scans agent-written skills; a blocked write is rolled back (tools/skill_manager_tool.py:62-97,464-510) — Test `guard rollbacks locks and revoked repos`.
- [x] EXT-245 Locked skills refuse skill_manage, write_file, patch and terminal writes into them and `.usage.json`; only the user unlocks; texts per §4.8 (tools/skill_lock.py:1-135) — skill_manage, write_file and patch refuse already. A command of the terminal is refused when it writes into a locked skill, also after an earlier `cd` in the same shell: `the terminal may read a locked skill but not write into it`, `a damaged lock record counts every skill as locked`, `the layer stops only the terminal on this machine`
- [x] EXT-246 Foreground delete removes the directory; background-review delete archives it; pinned skills refuse delete; `absorbed_into` must exist and differ (tools/skill_manager_tool.py:682-726) — Test `deletion respects pins and validates the destination before archiving`.
- [x] EXT-247 Catalog-provider skills (marker `.hermes-catalog.json`) refuse agent writes (tools/skill_manager_tool.py:419-440, hermes_cli/skill_catalog/provenance.py) — Test `skill validation limits support paths and catalog ownership`.

### 3.24 Skill invocation

- [x] EXT-248 Every offered skill is a `/slug` command (lowercase, non-word chars dropped, hyphens collapsed) on CLI and messaging (agent/skill_commands.py:71-93,519-600) — Tests `slash preserves arguments and matches upstream invocation bytes`, `embedded upstream skills seed once and match the upstream manifest and Linux table`, and for the chat `dispatch slash skills submit the body and plugin commands return directly` (app).
- [x] EXT-249 Invocation builds one user message: activation note, content, "[Skill directory: …]", config block, "[Skill setup note: …]", supporting-file list, user instruction, "[Runtime note: …]" (agent/skill_commands.py:306-357) — Test `skill setup checks profile variables and files without returning values`.
- [x] EXT-250 Up to 5 leading `/skill` tokens stack into one bundle-format message (agent/skill_commands.py:984-1040) — Test `slash stacked and bundle win`. — Test `slash preserves arguments and matches upstream invocation bytes`.
- [x] EXT-251 Skill bundles `<home>/skill-bundles/*.yaml` {name, description, skills[], instruction}; `/<bundle>` wins over a same-slug skill; `/bundles` lists them (agent/skill_bundles.py:1-30) — Tests `slash stacked and bundle win`, `dispatch bundles and chat share the active profile and reload files` (app) and `plan learn and installed bundles become prompts only for the granted profile` (gateway).
- [x] EXT-252 `skills.auto_load` skills are loaded at session start and not repeated (config_defaults.py:1358, agent/skill_commands.py:1055+) — Test `reload counts and launch dedup`.
- [x] EXT-253 `skills.template_vars` expands `${HERMES_SKILL_DIR}`, `${HERMES_SESSION_ID}`; unresolved tokens stay (agent/skill_preprocessing.py:17-55) — Test `skill tools create patch view support and delete`. — Test `inline shell opt-in and community gate`.
- [x] EXT-254 `skills.inline_shell` (default off) runs !`cmd` through bash with `inline_shell_timeout` 10 s, output capped 4000; failures print "[inline-shell …]" markers (agent/skill_preprocessing.py:21-95) — Test `inline shell opt-in and community gate` and `external community installs keep inline commands literal`.
- [x] EXT-255 `/reload skills` rescans and reports added/removed commands; a changed directory signature also rescans (agent/skill_commands.py:905-945) — Tests `reload counts and launch dedup` and `profile commands resolve, complete, appear in help and disappear on reload` (cli). The directories are read again for each command, so a changed one needs no signature.
- [x] EXT-256 `/learn <what>` asks the agent to write a skill; `/init` is separate (hermes_cli/commands.py:273-276) — Test `reload counts and launch dedup`.
- [x] EXT-257 `HERMES_TUI_SKILLS` preloads skills for the TUI: split on commas and newlines, trimmed, blanks dropped, de-duplicated in order (tui_gateway/agent_callbacks.py:394-396, hermes_cli/main_tui_launch.py:488-496) — Test `slash stacked and bundle win`.

### 3.25 Skills hub

- [x] EXT-258 `hermes skills browse [--page 1 --size 20 --source]`, `search <q> [--source --limit 25 --json]`, `inspect <id>`, `install <id> [--category --name --force --yes]` (hermes_cli/subcommands/skills.py:40-73) — Test `loopback search browse inspect install update audit and remove through host commands`.
- [x] EXT-259 `list [--source all|hub|builtin|local --enabled-only]`, `check [name]`, `update [name] [--force]`, `audit [name] [--deep]`, `uninstall <name> [--yes]` (hermes_cli/subcommands/skills.py:74-98) — Test `deep audit reports dynamic Python calls without running scripts or changing the verdict`.
- [x] EXT-260 `reset <name> [--restore --yes]`, `list-modified [--json]`, `diff <name>`, `opt-out [--remove --yes]`, `opt-in [--sync]`, `repair-official <name|all> [--restore --yes]` (hermes_cli/subcommands/skills.py:99-152) — Test `repair official backfills identical copies and saves edited or relocated skills only on restore`.
- [x] EXT-261 `publish <path> [--to github|clawhub --repo]`, `snapshot export <out|-> | import <in> [--force]`, `tap list|add <owner/repo>|remove`, `config`, `trust|untrust [path]` (hermes_cli/subcommands/skills.py:30-39,153-180) — Test `published skills are scanned before a GitHub fork branch files and pull request`.
- [x] EXT-262 Sources: official, skills-sh, well-known, url, github, clawhub, lobehub, browse-sh plus GitHub tap aliases (nvidia, openai, anthropic, huggingface, voltagent, gstack, minimax) (hermes_cli/subcommands/skills.py:18, tools/skills_hub_github.py:29) — Test `loopback hub sources pin updates and keep the last good copy` and `overrides seed bundled skills and inspect official skills without activation`. — Test `index ranks before limiting and omits excluded registries`.
- [x] EXT-263 Default GitHub taps openai/skills, anthropics/skills, huggingface/skills, NVIDIA/skills, wandb/skills, qdrant/skills, pinecone-io/skills, makenotion/skills, Airtable/skills, Shopify/Shopify-AI-Toolkit, garrytan/gstack, K-Dense-AI/scientific-agent-skills, synthetic-sciences/openscience (tools/skills_hub_github.py:218-262) — Test `default GitHub taps and loopback fallback with source cache`.
- [x] EXT-264 Index from hermes-assets.nousresearch.com/api/skills-index.json then hermes-agent.nousresearch.com/docs/api/skills-index.json; TTL 6 h with ETag, 15 s total (tools/skills_hub_search.py:34-150) — Test `hub search from loopback then cached offline`.
- [x] EXT-265 Source cache TTL 1 h; request timeout 20 s; ≤5 redirects, SSRF-checked, credential headers dropped (tools/skills_hub.py:45,88-122) — Test `hub GET shares one timeout across five redirects and strips credentials on origin changes`.
- [x] EXT-266 Hub state `skills/.hub/{lock.json, taps.json, audit.log, quarantine/, index-cache/}` (§4.9) (tools/skills_hub.py:69-80,376-536) — Test `loopback search browse inspect install update audit and remove through host commands`.
- [x] EXT-267 Install: fetch into quarantine, scan, move; one install lock per profile (600 s wait); never overwrites a directory holding other skills (tools/skills_hub_install.py:77-285) — Test `quarantine scan install lock and uninstall containment`. — Test `install lock waits 600 seconds and is scoped to one profile`.
- [x] EXT-268 Uninstall only hub-installed skills; lock-file paths may not escape `skills/` (tools/skills_hub_install.py:47,287) — Test `quarantine scan install lock and uninstall containment`.
- [x] EXT-269 `/skills` slash command mirrors the CLI (CLI only; messaging only the write-approval subcommands) (hermes_cli/commands.py:252-267, hermes_cli/skills_hub.py) — `skills CLI status text and slash aliases`, `project trust approval and hub snapshot persist in the active profile`, `skills in a chat only answers what waits, and says so while the switch is off`

### 3.26 Skill trust, scanning, revocation

- [x] EXT-270 Scanner `skills-guard-v20`: regex threat patterns (categories exfiltration, injection, destructive, persistence, network, …) with severity critical|high|medium|low; verdict safe|caution|dangerous (tools/skills_guard.py:30-75,189-590) — Test `guard comment severity and optional bundled oracle`.
- [x] EXT-271 Policy (safe/caution/dangerous): builtin allow/allow/allow; trusted allow/allow/block; community allow/block/block; agent-created allow/allow/ask (tools/skills_guard.py:39-46) — Test `guard decisions and interrupted scans`.
- [x] EXT-272 Trusted repos list (tools/skills_guard.py:33-37) — Test `guard decisions and interrupted scans`.
- [x] EXT-273 Inert contexts are demoted (comments, docstrings, link targets, denylists); invisible unicode is flagged (tools/skills_guard.py:732-932) — Test `the scan reads each line where it stands, as upstream does` holds 45 small skills with the findings upstream's own scanner gives them; `pictures do not block a skill, and code Python decodes first does`. Intentional difference: a Python file in an encoding that hides ASCII (utf-7, utf-16, …) is refused as not scanned, where upstream decodes it and scans that. Not ported: the shell-continuation exception of `dns_exfil` (such a line stays critical)
- [x] EXT-274 Python files also get an AST audit for dynamic imports and attribute access (`audit --deep`) (tools/skills_ast_audit.py:15-20) — Test `deep audit reports dynamic Python calls without running scripts or changing the verdict`
- [x] EXT-275 Optional `skillevaluator` binary adds tier-1 checks pii,unicode,lint,license,security (120 s); only secret-class findings prompt; `skills.tier1_advisory` (tools/skillevaluator_scan.py:22-32) — Test `a second opinion informs about a skill and never stops the install`. As upstream nothing is asked beyond the usual install question; possible credentials are named before it
- [x] EXT-276 Revocation list ships as data and is refreshed online (60 min; 5 min for installs; 10 s); matches GitHub repo or `sha256:<16 hex>` content hash, never name; revoked skills cannot install, update or load (tools/skill_revocation.py:1-70) — Intentional difference from upstream: an unreadable hub lock blocks loading skills in the profile tree. Test `corrupt hub lock blocks skill loads`. Every spelling of a repository (links to its raw, API and CDN hosts, `.git`, project pages) counts, and so does one that a hub record names in its metadata (Hermes itself records none yet for registry skills): `a revoked repository is recognised in every spelling, a registry's own names are not mistaken for one`. A copy made by hand is known by its content: `a skill copied in by hand does not load when its content is on the list`. The repository a registry skill came from is recorded at install (`loopback search browse inspect install update audit and remove through host commands`), and every program that stays (gateway, chat, server, editor) refreshes the list every hour. A skill of a shared folder is held back by the record and the list of the profile the folder belongs to: `a skill of a shared folder is held back by the record and the list of the profile it belongs to`
- [x] EXT-277 Revoked entries carry reason, action, date and show "Revoked skill …" notices (hermes_cli/data/revoked-skills.json, tools/skill_revocation.py:53) — Test `revoked hub loads show the listing date reason and corrective action`.

### 3.27 Bundled skill sync

- [x] EXT-278 Bundled skills are copied into `<home>/skills` tracked in `.bundled_manifest` ("name:hash" lines; v1 plain names migrate) (tools/skills_sync.py:1-8,116-172) — Test `bundled sync preserves edits additions and intentional removals`. — Test `sync migrates names defers to external copies and protects conflicting references`.
- [x] EXT-279 Updates apply only when the user copy still matches the origin hash (local reference additions survive); user-deleted skills stay deleted; curator-pruned stay suppressed; external-dir duplicates defer (tools/skills_sync.py:387-582) — Test `bundled sync preserves edits additions and intentional removals`. — Test `sync migrates names defers to external copies and protects conflicting references`.
- [x] EXT-280 `.no-bundled-skills` seeds only `hermes-agent` (tools/skills_sync.py:75,500-510) — Test `bundled sync preserves edits additions and intentional removals`. The embedded set omits the upstream Python-specific self-guide, so an opted-out profile receives no embedded skills.
- [x] EXT-281 `HERMES_BUNDLED_SKILLS`, `HERMES_OPTIONAL_SKILLS` override source dirs; optional skills install on demand via the `official` source (tools/skills_sync.py:78-87, skills_hub_official.py:34) — Test `overrides seed bundled skills and inspect official skills without activation`.

### 3.28 Curator and usage

- [x] EXT-282 Usage sidecar `skills/.usage.json` keyed by skill: counts, timestamps, created_by, state active|stale|archived, pinned, locked (tools/skill_usage.py:1-45) — Test `curator seeds then honors idle interval pins locks cron and restores archives`.
- [x] EXT-283 Runs when idle ≥ `min_idle_hours` 2 and last run older than `interval_hours` 168; first observation only seeds (agent/curator.py:171-184) — Test `curator seeds then honors idle interval pins locks cron and restores archives`. — Test `default curator schedule seeds once then waits two idle hours and a full week`. The gateway asks once an hour (`gateway_curates`). Open: a run that shows the gateway doing it, and the pass of the terminal — The gateway asks once an hour and a chat asks when it opens: `a gateway and a chat that opens curate when it is due, and plugins hear of the report`
- [x] EXT-284 stale after 14 days, archive after 30; pinned, locked and cron-referenced skills are exempt; never deletes, archives to `skills/.archive/` (agent/curator.py:211-268) — Test `curator seeds then honors idle interval pins locks cron and restores archives`. The person's own days, `prune_builtins` and the number of snapshots hold for the idle pass, `curator run` and rollback: `the person's own days, snapshots and shipped skills are what the curator goes by`
- [x] EXT-285 Optional consolidation fork (`curator.consolidate`, default false) with dry-run banner; writes run.json and report.md and rewrites cron skill references (agent/curator.py:270-860) — Every pass leaves `run.json` and `REPORT.md`, also one without a model, and `curator status` names the last: `consolidation dry run and reversible archive with cron rewrite`. Difference: the model names pairs and the program merges them, instead of an agent that edits by itself, so the report has no tool calls. `post_curator_run` reaches plugins (`a gateway and a chat that opens curate when it is due, and plugins hear of the report`)
- [x] EXT-286 `hermes curator` status, run, pause, resume, pin, unpin, lock, unlock, restore, list-archived, archive, prune [--days --yes --dry-run], backup [--reason], rollback [entry_id --list --id -y], ledger [--skill --limit 20 --compact], purge [--days --dry-run --yes] (hermes_cli/curator.py:640-775) — `curator adopts, prunes, archives, restores and purges the user's skills` — ‘the curator runs, rests, guards, saves and tidies its ledger, and the pets come and go’ (app/curator_lines_tests.blood). Open beyond the row: `run --background`.
- [x] EXT-287 `/curator` slash with the same subcommands (hermes_cli/commands.py:289-292) — ‘the curator runs, rests, guards, saves and tidies its ledger, and the pets come and go’ (app/curator_lines_tests.blood).
- [x] EXT-288 Mutation ledger `skills/.curator_ledger.jsonl` with blobs `.curator_backups/blobs/`, `ledger_max_bytes` 5 MiB, trim to 80 %; snapshots `.curator_backups/<utc>/skills.tar.gz`, keep 2 (tools/skill_ledger.py:32-52, agent/curator_backup.py) — Test `snapshot and ledger retain skill content`.
- [x] EXT-289 `GET /api/curator`, `PUT /api/curator/paused`, `POST /api/curator/run` (hermes_cli/web_routers/status.py:819-858) — ‘the System page gets the machine's numbers, and the curator can be paused’ and ‘the diagnosis, curator and skill buttons run the commands of the same name’ (packages/dashboard/actions_tests.blood).

### 3.29 Skills API routes

- [x] EXT-290 `GET /api/skills?profile=` (enabled, usage, provenance hub|bundled|external|agent, locked, revoked); `PUT /api/skills/toggle` (404, 409 revoked/ambiguous); `PUT /api/skills/lock` (hermes_cli/web_routers/skills.py:391-611) — `a skill is switched and locked by its name or its folder, and a revoked one stays off` (packages/dashboard/skill_routes_tests.blood)
- [x] EXT-291 `GET|PUT /api/skills/content`, `POST /api/skills` (400 on validation failure) (hermes_cli/web_routers/skills.py:612-672) — ‘skill edits preserve the previous revision when validation fails’ (packages/dashboard/answer_tests.blood), the read in packages/dashboard/coverage_tests.blood.
- [x] EXT-292 `POST /api/skills/hub/install|uninstall|update`, `GET /api/skills/hub/updates|official|sources|search|preview|scan` (hermes_cli/web_routers/skills.py:99-390) — ‘the hub page finds, shows, checks and compares skills of other servers’ (packages/dashboard/skills_hub_tests.blood), ‘official hub listings and preview scan the optional directory without installing’ (packages/dashboard/skills.blood), ‘the diagnosis, curator and skill buttons run the commands of the same name’ (packages/dashboard/actions_tests.blood).

### 3.30 SOUL.md

- [x] EXT-293 `<home>/SOUL.md` is identity slot #1 of the system prompt, read fresh per prompt build; empty or missing falls back to the built-in identity (agent/prompt_builder.py:1711-1760, hermes_cli/default_soul.py) <!-- hermes.prompt · fallback install tree is skipped and explicit CLI projects are honored -->
- [x] EXT-294 A default SOUL.md is seeded on first run with the exact `DEFAULT_SOUL_MD` text (§4.10) (hermes_cli/default_soul.py:14-33) <!-- hermes.prompt · SOUL seeds once and only warns on a user file -->
- [x] EXT-295 Known auto-seeded templates are upgraded in place; any user edit is left alone; the reporting-paragraph upgrade runs once per home (hermes_cli/default_soul.py:35-100) <!-- hermes.prompt · legacy templates upgrade and SOUL truncation names the full path, SOUL seeds once and only warns on a user file -->
- [x] EXT-296 Injection scan: a user-authored SOUL.md warns but loads; one owned by a profile distribution is replaced by "[BLOCKED: SOUL.md contained potential prompt injection (…). Content not loaded.]" (agent/prompt_builder.py:135-170,1744-1757) <!-- hermes.prompt · distribution manifest may leave SOUL under user control -->
- [x] EXT-297 Content is truncated to the context-file budget with a read path (agent/prompt_builder.py:1756) <!-- hermes.prompt · legacy templates upgrade and SOUL truncation names the full path -->
- [x] EXT-298 Cron runs keep SOUL.md while skipping project context files; safe workers skip it (agent/system_prompt.py:660, prompt_builder.py:1723) <!-- hermes.prompt · cron keeps the persona and safe workers omit profile files -->

### 3.31 Personalities

- [x] EXT-299 Built-ins helpful, concise, technical, creative, teacher, kawaii, catgirl, pirate, shakespeare, surfer, noir, uwu, philosopher, hype, with exact prompt text (hermes_cli/personality.py:19-35) Tested by `the fourteen built-in personalities carry upstream's exact text`.
- [x] EXT-300 User entries from `personalities:` then `agent.personalities` override by name; a value is a string, list, or {description, system_prompt, tone, style} rendered with "Tone: " and "Style: " lines (hermes_cli/personality.py:60-110) Tested by `overlay precedence and selection` and `personality entries may be a list or carry a description`.
- [x] EXT-301 "", none, default, neutral clear the overlay; unknown: "Unknown personality: `x`.\n\nAvailable: `none`, …" (hermes_cli/personality.py:17,112-122) <!-- hermes.prompt · selection persists only the canonical name and invalid selections fall back -->
- [x] EXT-302 Selection persists only to `display.personality`; `agent.system_prompt` is never written; it applies when no personality is set; `HERMES_EPHEMERAL_SYSTEM_PROMPT` wins (hermes_cli/personality.py:124-141) — `the chosen personality, else the own system prompt, goes along with every turn of a person` (app/overlay.blood)
- [x] EXT-303 `/personality [name]` lists (current marked `*`, 50-char previews) or sets, on every surface (hermes_cli/cli_commands_mixin.py:909-940, commands.py:194) <!-- hermes.prompt · personality command lists sets and clears a session overlay. CLI and IRC exercised on 5519b46 -->

### 3.32 Pets

- [x] EXT-304 Pets live in `<home>/pets/<slug>/` with `pet.json` {id, displayName, description, spritesheetPath} and `spritesheet.webp|png` (agent/pet/store.py:1-7) <!-- hermes.pet · installed pets, bounded manifest TTL and trim blank cells and encode all terminal protocols -->
- [x] EXT-305 Frames 192x208, 6 per state, 1100 ms loop; atlases 8x9 (current) or 9x8 (legacy) with their row orders (agent/pet/constants.py:12-60) <!-- hermes.pet · activity priority drives modern and legacy atlas rows, defaults and clamped scale -->
- [x] EXT-306 State priority: error→failed, celebrate→jump, just completed→wave, awaiting input→waiting, tool running→run, reasoning→review, busy→run, else idle (agent/pet/state.py:23) <!-- hermes.pet · activity priority drives modern and legacy atlas rows, defaults and clamped scale -->
- [x] EXT-307 Gallery from https://petdex.dev/api/manifest {generatedAt,total,pets[{slug,displayName,kind,submittedBy,spritesheetUrl,petJsonUrl,zipUrl}]}; 10 s timeout, 300 s cache; download 60 s, User-Agent "hermes-agent-petdex" (agent/pet/manifest.py:112, store.py:28) <!-- hermes.pet · installed pets, bounded manifest TTL and trim blank cells and encode all terminal protocols -->
- [x] EXT-308 `display.pet {enabled false, slug "", render_mode auto|kitty|iterm|sixel|unicode|off, scale 0.33, unicode_cols 0}`; scale clamped 0.1–3.0; half-block width ≥16 (config_defaults.py:934, agent/pet/constants.py:25-50) <!-- hermes.pet · activity priority drives modern and legacy atlas rows, defaults and clamped scale -->
- [x] EXT-309 `hermes pets list [query --installed --limit 40]`, `install <slug> [--force --select]`, `select [slug]`, `show [slug --state --cycle --once --mode --scale]`, `off`, `scale <factor>`, `remove <slug>`, `doctor` (hermes_cli/pets.py:385-428) — ‘the curator runs, rests, guards, saves and tidies its ledger, and the pets come and go’ (app/curator_lines_tests.blood), ‘install from a cached gallery and control a pet across surfaces’ (packages/pet/surface_tests.blood).
- [x] EXT-310 `/pet [toggle|list|scale <n>|off|hatch <desc>|<slug>]` (hermes_cli/cli_commands_mixin.py:954-988) — ‘the curator runs, rests, guards, saves and tidies its ledger, and the pets come and go’ (app/curator_lines_tests.blood), ‘suggestions, blueprints, bundles, the curator and the pet answer a typed line without a model’ and ‘a pet hatches from a line in a terminal and is taken on’ (app/pet_artist_tests.blood).
- [x] EXT-311 `/hatch <description>` generates base drafts and one strip per state with an image provider, composes the atlas, adopts it; `HERMES_PET_IMAGE_PROVIDER`, `HERMES_PET_REFERENCE_MAX_BYTES` (hermes_cli/cli_commands_mixin.py:990+, agent/pet/generate/) <!-- hermes.pet · synthetic image provider and border flood and side bleed removal --> — ‘a window has a pet drawn, hatches a draft of it and can stop both’ and ‘a pet hatches from a line in a terminal and is taken on’ (app/pet_artist_tests.blood). Providers: OpenAI, Codex, OpenRouter and Krea; the managed gateway of Nous is not ported.
- [x] EXT-312 Atlas post-processing: chroma/border background removal, slot isolation, side-bleed removal, normalised cell padding (agent/pet/generate/atlas.py:39-450) <!-- hermes.pet · synthetic image provider and border flood and side bleed removal -->
- [x] EXT-313 Terminal rendering via kitty, iTerm, sixel or unicode half-blocks; missing sheet renders nothing (agent/pet/render.py:39) <!-- hermes.pet · installed pets, bounded manifest TTL and trim blank cells and encode all terminal protocols -->
- [x] EXT-314 RPC `pet.info` (with knownRevision → spritesheetUnchanged), `pet.info.meta`, `pet.cells`, `pet.gallery{localOnly}` (tui_gateway/methods_session.py:1382-1480) <!-- hermes.pet · active metadata and revision, install from a cached gallery and control a pet across surfaces -->
- [x] EXT-315 RPC `pet.select`, `pet.remove`, `pet.export`, `pet.rename`, `pet.thumb`, `pet.disable`, `pet.scale` (tui_gateway/methods_session.py:1483-1565) <!-- hermes.pet · active metadata and revision, install from a cached gallery and control a pet across surfaces -->
- [x] EXT-316 RPC `pet.generate`, `pet.generate.status`, `pet.hatch`, `pet.cancel`; events `pet.generate.progress{token,index,dataUri,count}`, `pet.hatch.progress`, `pet.changed` (tui_gateway/methods_session.py:1567-1690, change_watcher.py:997) — ‘a window has a pet drawn, hatches a draft of it and can stop both’ (app/pet_artist_tests.blood); `pet.changed` in packages/rpc/watch_tests.blood.

### 3.33 Remaining plugin services

- [x] EXT-317 `ctx.llm.complete|complete_structured` (+async): text and image input, JSON-schema validation, fenced JSON accepted; provider/model/agent_id/profile overrides need `plugins.entries.<id>.llm.allow_*_override` (agent/plugin_llm.py:111-168,310,500-560) — ‘a plugin asks the model the user chose, and each wish of its own needs a yes’, ‘a structured answer is JSON that fits its schema, in a fence or not’ and ‘what a schema refuses is said in plain words’ (packages/plugins/host_tests.blood). A plugin is a process, so there is no second, asynchronous form.
- [x] EXT-318 `ctx.fork_session`: needs `llm.session_fork` and a turn lease; default 8 iterations (max 16), prompt ≤8192 chars, timeout ≤1800 s, named tools only, dangerous approvals auto-denied (agent/plugin_session_fork.py:1-48) — `a fork works in the background with the plugin's own tools and is told at the end`, `the next turn of the conversation ends a fork that has not begun`, `nobody asks without the user's yes, and never beside a job nobody waits for`
- [x] EXT-319 `ctx.post_card`: needs `conversation.cards`; 30 s; never raises; `cancelled|post_failed|timeout` return certain=false and are retried with the same card id (hermes_cli/plugin_cards.py:1-30) — `a plugin with the user's consent puts a card into the window's conversation, once, and after the running turn`, `a card goes to a private chat of the gateway, never to a group or a chat nobody knows`, `a card is text, an id and a directive within limits, and the model sees none of the plugin's words` (cards that wait for a turn's end are in memory only)
- [x] EXT-320 `ctx.post_message`: only the bound conversation, editable in place; outside a session it returns a refusal result (hermes_cli/plugin_messages.py:1) — ‘a plugin's message goes to the chat it works for, and what it sends in is no command and no answer’ (app/plugin_host_tests.blood), ‘a plugin sends events to the windows under its own name, and a message only where it has a conversation’ (packages/plugins/host_tests.blood).
- [x] EXT-321 `ctx.ask_choice`: uses the surface's clarify prompt (buttons or numbered list); returns the label or None (hermes_cli/plugin_choices.py:126) Evidence in ‘plugin slash choices use the current surface and send one selected value or null’.
- [x] EXT-322 Plugin backends broadcast `plugin.<name>.<event>` to every connected client (hermes_cli/plugin_events.py:10) — ‘a plugin sends events to the windows under its own name, and a message only where it has a conversation’ (packages/plugins/host_tests.blood), ‘an event of a plugin reaches every window, and one for a session only those that show it’ (packages/rpc/plugins_live_tests.blood), ‘a window hears the events of a plugin, and a message for a conversation that is not open goes nowhere’ (app/plugin_host_tests.blood).
- [x] EXT-323 Activation mid-run: gateway handlers live at once; portable MCP servers and skills go live in open chats; Python tools and prompt sections wait for the next session (hermes_cli/plugins_activation.py:1-30) Note: ‘a plugin that is switched on or off or brings a server while the program runs counts without a restart’ (app/live_plugins_tests.blood), ‘a new load keeps the process of an unchanged plugin, renews a changed one, and a turn keeps what it began with’ (packages/plugins/reload_tests.blood). Tools and sections count from the next turn on instead of the next session. Open: the command menu of Telegram is made at the start of the gateway.
- [x] EXT-324 Update-check cadence at gateway start and periodically (`auto_update_check_hours`, 0 disables) writes a `plugin-check` receipt and one log line; `auto_apply` skips anything needing a decision and reports once (hermes_cli/plugins_cadence.py:1-15) — ‘the gateway looks once a day, applies or only names updates, and does nothing when it is told not to’, ‘a line for the user waits once, is given out once, and nothing that is no line breaks it’ (packages/plugins/unattended_tests.blood). The notice waits in `cache/left-core-notices.jsonl` for the next turn a person sees: ‘what a plugin registers reaches the model in a real turn’ (app/plugin_turn_tests.blood).
- [x] EXT-325 Provenance classes from install row x `.git`: git install, manual drop, self-cloned (adoptable), drift (flag, reinstall) (hermes_cli/plugins_provenance.py:41) Evidence in ‘plugin provenance crosses metadata and git presence for manual adopted and drift installs’.
- [x] EXT-326 A `plugins.enabled|disabled` entry names a plugin only by exact registry key, manifest name or legacy core key; no case folding or bare leaf (hermes_cli/plugin_identity.py:1) Evidence in ‘plugin gates recognize exact keys names legacy core aliases and removal reasons’.
- [x] EXT-327 A user copy overriding a bundled plugin that fails to load produces one warning with path and error; no automatic switch (hermes_cli/plugins_overrides.py:52) Evidence in ‘plugin discovery reports stale relay keys and failing user overrides without fallback’.
- [x] EXT-328 A refused selection change leaves config and environment untouched (hermes_cli/plugins_admission.py:12) Evidence in ‘refused plugin activation preserves profile settings and environment’.
- [x] EXT-329 `hermes plugins config <name>` edits declared settings; secrets and env vars go to the profile `.env`, never config.yaml (hermes_cli/plugins_settings/cli.py:7) Evidence in ‘plugin settings editor routes secrets and environment fields only to profile dotenv’.
- [x] EXT-330 `validate` runs checks "manifest", "manifest fields", "capability probe" (isolated child, registered vs declared), "security scan", "no core override", "desktop surface" and locale checks (hermes_cli/plugin_validate_core_override.py:618) — `validate names each check as upstream does, warns where nothing is wrong and refuses what is`, `the Desktop half may not leave the SDK, and comments, sanitisers and strings are told apart` ("no core override" reads Python sources for writes into Hermes' own objects; a plugin here is a process of its own and has none to write to, so that check is not printed)
- [x] EXT-331 `doctor [target] [--ci]` checks manifest, import and registration through the real runtime (hermes_cli/plugin_dev.py:460) Evidence in ‘installation preserves ignored and untracked files and backs up edited tracked files’.
- [x] EXT-332 Plugin automation blueprints are namespaced `<plugin>:<key>`; invalid ones are logged and ignored (cron/blueprint_plugins.py:5) — Test `a plugin keeps one job by its name, sees where it delivers and which run it works for, and no more`. Terminal and windows have them; chats of the gateway and the form of the dashboard do not get them yet.
- [x] EXT-333 A skill with `metadata.hermes.blueprint` {schedule required, deliver "origin", prompt, no_agent, model, provider, enabled_toolsets} becomes a cron job suggestion (cron/skill_blueprints.py:1-60) — Tests `STA-337 STA-338 catalog blueprints…` in packages/cron/extras_tests.blood; `hermes skills install` tells of it.
- [x] EXT-334 `cron.plugin_api`: ensure one named job, read delivery platforms, check agent scheduling is allowed (cron/plugin_api.py:68-216) — Tests `STA-340 plugin API ensures named job…` and, asked by a real plugin, `a plugin keeps one job by its name, sees where it delivers and which run it works for, and no more`.
- [x] EXT-335 Skill catalog providers implement availability, search, inspect, installed, check, review, confirm with per-call budgets 10/15/20/10/20/60/60 s; files publish with a `.hermes-catalog.json` marker (hermes_cli/skill_catalog/provider.py, service.py:16, provenance.py:13) — packages/plugins/skill_catalog_tests.blood, packages/skills/provenance_tests.blood, app/skill_catalogs_tests.blood. Note: `hermes skills` and `/skills` work with it. The windows need `review` and `confirm` in `skills.manage` and the same two routes on the dashboard. Upstream's limit of four calls at once is not ported.
- [x] EXT-336 `on_session_prompt` / `on_session_prompt_settled` fire once each, in order, on one worker; returns ignored (gateway/session_prompt_hooks.py:30) — ‘a plugin hears of a question in a window when it opens and when it ends, without keys and without the answer’ (app/prompt_hooks_tests.blood).
- [x] EXT-337 `HERMES_PLUGIN_PAYLOAD_MAX_CHARS` (default 50000) caps API-request hook payloads (agent/api_request_hooks.py:53) Evidence in ‘plugin discovery debug and API payload budget use only the selected environment’ and ‘plugin API hook limits preserve metadata redact nested keys and truncate at character boundaries’.
- [x] EXT-338 `hermes memory setup [provider] | status | off | reset` (hermes_cli/subcommands/memory.py:12-30, memory_setup.py) Evidence in ‘memory setup asks what the chosen provider wants to know, keeps keys in .env, and giving up saves nothing’.
- [x] EXT-339 `/memory`, `/skills`, `/plugins`, `/bundles`, `/curator`, `/personality`, `/pet`, `/reload skills`, `/disk-cleanup` obey their `cli_only`, gateway gate and busy-policy settings (hermes_cli/commands.py:190-310) — `the commands for what extends Hermes keep their place and wait for a running turn` (app/command_rules_tests.blood)

### 3.34 Client RPC and events (TUI, desktop, dashboard)

- [x] EXT-340 `skills.manage` actions `list|search|install|browse|inspect` (default list; unknown → error 4017 "unknown skills action: X"); search returns ≤20 {name,description} across all sources; browse pages by `page` or a numeric `query`, `page_size` 20 (tui_gateway/methods_tools.py:1400-1456, contracts/tools_mcp_plugins.py:168-229) — Test `loopback search browse inspect install update audit and remove through host commands`.
- [x] EXT-341 `skills.manage install` skips the prompt, returns {installed,name,log}; a blocked or failed install is error 5031 with the last log line as message and {installed:false,name,log} data (tui_gateway/methods_tools.py:1406-1426) — Test `loopback search browse inspect install update audit and remove through host commands`.
- [x] EXT-342 `skills.reload{session_id?,profile?}` rescans bound to that session's profile and workspace and returns the printed text ("Reloading skills...", "No new skills detected.", "Added skills:", "Removed skills:", "N skill(s) available") plus {added,removed,unchanged,total,commands} (tui_gateway/methods_tools.py:1459-1475) Note: ‘skills are listed and a reload tells what changed’, ‘a reload looks at the project the session works in, and two projects do not count as each other's news’ (packages/rpc/groups_tests.blood).
- [x] EXT-343 `plugins.list` returns loaded manager entries {name,version,enabled}, plus plugin toolsets and portable MCP server names (tui_gateway/methods_tools.py:270-272, contracts/tools_mcp_plugins.py:644) (test hermes.rpc "the list of the plugins says what each one brought, which toolsets there are and which servers came along")
- [x] EXT-344 `plugins.manage list` returns {plugins, user_count, bundled_count}; unknown action → error 4017; actions list, onboarding, presence, toggle, install, inspect, install_desktop, remove_desktop, update, remove, settings, update_all, auto_update, check (tui_gateway/methods_tools.py:1729-1733,1937-1946) — ‘a plugin is inspected, installed, set up, updated by consent and removed’ (packages/rpc/groups_tests.blood), packages/rpc/plugins_manage_tests.blood (3 tests), packages/rpc/plugins_desktop_tests.blood (3 tests).
- [x] EXT-345 `toggle` takes `key` or `name` (+`enable`, `force`), `install` takes identifier/repo/catalog_name (+force, enable, ref, inspected_sha, capability_consent); refusals carry data `{reason: source_moved|exists}` that clients act on instead of the message (tui_gateway/methods_tools.py:1736-1782, contracts/tools_mcp_plugins.py:676-706) — ‘a plugin is inspected, installed, set up, updated by consent and removed’ (packages/rpc/groups_tests.blood), ‘a blocked update shows what the scan found, and a refused install says why in a word a client can act on’ (packages/rpc/plugins_manage_tests.blood). `force` of `toggle` changes nothing here: it only lifts a refusal for plugins that run a profile, which this port does not have.
- [x] EXT-346 `inspect` reports which halves a source ships, its commit sha and insecure scheme without installing; `install_desktop` requires the reviewed `ref`; `remove_desktop` refuses a package's own half without force (tui_gateway/methods_tools.py:1785-1830) — ‘a plugin is inspected, installed, set up, updated by consent and removed’ (packages/rpc/groups_tests.blood), ‘the desktop half of a source is put down at the commit that was reviewed, once, and taken away again’ and ‘a desktop half stays with its package, and no name, link or folder leads out of the place for them’ (packages/rpc/plugins_desktop_tests.blood).
- [x] EXT-347 `update` answers ok=false with `consent_required`+delta or `scan_blocked`+verdict/findings and changes nothing; retry with `accept_capabilities` or, for caution, `force` (tui_gateway/methods_tools.py:1833-1857) — ‘a plugin is inspected, installed, set up, updated by consent and removed’ (packages/rpc/groups_tests.blood), ‘a blocked update shows what the scan found, and a refused install says why in a word a client can act on’ (packages/rpc/plugins_manage_tests.blood). The description of a finding is the name of its pattern in words; upstream's sentences are not ported.
- [x] EXT-348 `settings{key,values}` writes declared non-secret settings, broadcasts `plugin.<id>.settings.changed` and restarts only MCP servers whose launch inputs changed; unknown plugin → 4020 (tui_gateway/methods_tools.py:1868-1900) Note: ‘every window hears that settings of a plugin changed, a check only reads, and a name is looked up in the catalog’ (packages/rpc/plugins_manage_tests.blood); the servers: ‘a plugin that is switched on or off or brings a server while the program runs counts without a restart’ (app/live_plugins_tests.blood), ‘pagination fetches multiple pages and reload hot-swaps view fields while restarting transport changes’ (packages/mcp/coverage_tests.blood).
- [x] EXT-349 `update_all` runs unattended updates (widened or caution → needs_review); `auto_update` reads or sets `plugins.auto_apply`; `check` is read-only and returns check_results plus rows (tui_gateway/methods_tools.py:1905-1927) — ‘update all moves what it may and leaves what asks for more to the user’ (packages/rpc/plugins_desktop_tests.blood), ‘every window hears that settings of a plugin changed, a check only reads, and a name is looked up in the catalog’ (packages/rpc/plugins_manage_tests.blood).
- [x] EXT-350 `onboarding` and `presence{names}` return catalog plugins this OS runs with app state, presence in the order asked (tui_gateway/methods_tools.py:1928-1935) — ‘the first-run card and a list of names say which catalog plugins find their app here, without installing any’ (packages/rpc/plugins_manage_tests.blood), packages/plugins/presence_tests.blood (5 tests). Different: manifests are read one after another within 10 s in all and kept on disk; on macOS a version in a binary property list makes the state `unknown`; Windows places are not looked at.
- [x] EXT-351 `plugins.catalog.lookup{name}` → status found|invalid_name|unknown|unavailable; entry {name,repo,sha,subdir,tier}; removed names or repos report unknown (tui_gateway/methods_plugin_catalog.py:21-45) — ‘every window hears that settings of a plugin changed, a check only reads, and a name is looked up in the catalog’ (packages/rpc/plugins_manage_tests.blood), ‘a plugin is inspected, installed, set up, updated by consent and removed’ (packages/rpc/groups_tests.blood).
- [x] EXT-352 Server request `plugin.request{plugin,name,payload}` → {ok,value|error}, routed only to the sender's own desktop half; `request_client` timeout must be in (0, max] (tui_gateway/contracts/server_requests.py:479-499, hermes_cli/plugin_rpc.py:55-72) — Same test as EXT-079; the order of the windows in packages/rpc/plugins_live_tests.blood.
- [x] EXT-353 Events `plugins.changed`, `skills.changed` (watched on disk, 2 s and 5 s, idle back-off to 10 s and 30 s) and `plugin.card` (tui_gateway/change_watcher.py:1004-1026, contracts/events.py:470,1004-1010) — packages/rpc/watch_tests.blood for the first two, `a plugin with the user's consent puts a card into the window's conversation, once, and after the running turn` for `plugin.card`
- [x] EXT-354 `learning.detail|delete|edit` show, archive (restorable) or rewrite a learned skill or memory chunk (tui_gateway/methods_tools.py:1384-1397) — ‘what was learned is drawn, read, changed and deleted by a client’ (packages/rpc/learning_tests.blood).
- [x] EXT-355 TUI/desktop `inject_message` queues onto the live session whose session_key matches, drains it if idle, never reroutes to another session (tui_gateway/plugin_inject.py:30-101) — ‘a plugin's message starts a turn in the free session it names, waits for a running one and leaves a held queue alone’ (packages/rpc/plugins_live_tests.blood), ‘a window hears the events of a plugin, and a message for a conversation that is not open goes nowhere’ (app/plugin_host_tests.blood).
- [x] EXT-356 `on_human_input_request` fires before sudo, clarify and approval waits and `_resolved` exactly once with the same request_id and outcome (`error` if none set); observers only; prompt force-redacted, typed answers never sent (approval/human_input_hooks.py:1-89) — ‘plugins hear once that a person is asked and once how it ended, without keys and without the answer’, ‘no wait is told where nobody can answer, and none for what the user has answered already’ (packages/plugins/waits_tests.blood); in the whole program: app/plugin_turn_tests.blood.

## 4. Wire and file formats

### 4.1 Hook names and payload fields

Differences here: `llm_http_response` is not given to plugins, because upstream refuses it to every plugin that runs in a process of its own, and here all do. `on_session_open` comes from the conversations at this desk (terminal, full-screen interface, editor), not from clients of the gateway. `request` is the request as Hermes holds it, before a provider's own form is made of it. `max_retries` and `failure_attempts` are null: nobody counts them where the hook is told.

Names (hermes_cli/plugins.py:118-233): pre_tool_call, on_tool_start, post_tool_call, transform_terminal_output, transform_tool_result, transform_llm_output, pre_llm_call, post_llm_call, on_stream_start, on_stream_delta, on_stream_end, on_interim_message, on_steer_drained, pre_verify, pre_api_request, post_api_request, api_request_error, llm_http_response, pre_auxiliary_call, post_auxiliary_call, transform_api_error_classification, on_session_start, on_session_end, on_session_finalize, on_session_reset, on_session_delete, on_session_open, on_skill_lifecycle, subagent_start, subagent_stop, pre_gateway_dispatch, post_gateway_admission, agent_loop_stopped, pre_approval_request, post_approval_response, on_human_input_request, on_human_input_resolved, on_session_prompt, on_session_prompt_settled, on_room_member_activity, pre_transcription, kanban_task_claimed, kanban_task_completed, kanban_task_blocked, on_kanban_worker_spawned, on_kanban_worker_exited, on_kanban_worker_stale_claim, on_kanban_task_updated, on_kanban_dispatch_tick, gateway_platform_event, pre_command, post_compaction, post_curator_run, pre_background_review.

Payloads (hermes_sdk/snapshots.py, messaging.py; field names are the keyword names):

| payload | fields |
|---|---|
| Call | tool_name, args, task_id, session_id, tool_call_id, turn_id, api_request_id, conversation_id (+middleware_trace) |
| ToolFinished | Call + result, duration_ms, status, error_type, error_message |
| TerminalOutput | command, output, returncode, env_type, task_id, tool_call_id |
| Turn | session_id, task_id, turn_id, model, platform |
| TurnInput | Turn + user_message, conversation_history, is_first_turn, parent_session_id, sender_id |
| TurnReply | Turn + user_message, assistant_response, conversation_history, review_signals |
| ModelOutput | response_text, session_id, model, platform, turn_id |
| Stream / delta / end / interim | session_id, turn_id, iteration, model, provider, surface; kind text|reasoning, delta; final_text, finished, error; text, already_streamed |
| SteerDrained | session_id, turn_id, platform, text, stage before_request|after_tools |
| VerifyStop | session_id, platform, model, coding, attempt, final_response, changed_paths |
| Attempt | Turn + base_url, api_request_id, provider, api_mode, api_call_count, started_at |
| ApiSending | Attempt + user_message, conversation_history, retry_count, request_messages, system_prompt, message_count, tool_count, approx_input_tokens, request_char_count, max_tokens, middleware_trace, request_preview |
| ApiReceived | Attempt + ended_at, first_chunk_at, api_duration, finish_reason, message_count, response_model, response_preview, usage, cost, context_length, assistant_message, assistant_content_chars, assistant_tool_call_count, moa_references |
| ApiFailed | Attempt + ended_at, api_duration, status_code, retry_count, max_retries, retryable, reason, error, request_preview |
| Aux (+Sending/Finished) | Attempt + aux_task, retry_count, streaming, message_count, plugin_id, then the request or result fields above |
| ClassifyFailure | provider, model, status_code, error_type, error_code, message, body_preview, approx_tokens, context_length, num_messages |
| Session* | started(session_id, model, platform); ended(Turn + completed, failed, interrupted, turn_exit_reason, reason, failure_class, failure_retryable, failure_resets_at, failure_attempts, conversation_id); closing(session_id, platform, reason shutdown|new_session|expired|closed); reset(+old_session_id, new_session_id); deleted(session_id, reason, profile, deleted_ids); opened(reason create|resume) |
| SkillChanged | action, skill_name, provenance, task_id, session_id, use_count, reused, reuse_after_patch |
| Child | parent_session_id, parent_turn_id, child_session_id, child_role (+parent_subagent_id, child_subagent_id, child_goal; child_summary, child_status, tool_call_history, duration_ms) |
| Compacted | session_id, old_session_id, kind, reason, before_tokens, after_tokens, messages_removed |
| Approval | session_key, surface cli|gateway|smart|mcp-elicitation/<s>|mcp-trust/<s>|vault-payment, command, description, pattern_key, pattern_keys, session_id, turn_id, tool_call_id, tool_name, coalesced, request_id (+choice, decided_by, cancelled) |
| Wait | request_id, kind, session_id, session_key, platform, prompt, questions[{id,question,choices,multi_select}] (+outcome) |
| Prompt | session_id, kind, prompt_id, execution_generation (+params | reason) |
| RoomActivity | room_id, thread_id, member_id, turn_id, task_id, execution_generation, kind, seq, payload |
| pre_transcription | file_path, provider, model, language, prompt, source |
| kanban | task_id, board, assignee, run_id, profile_name (+summary | reason; worker_pid, workspace_path, exit_kind clean_exit|rate_limited|nonzero_exit|signaled|unknown, exit_code, outcome, retry_status, heartbeat_stale, changed_fields; tick: dry_run, outcome ok|skipped_locked|idle, result) |
| post_curator_run / pre_background_review | run_dir, run_json_path, report_md_path, dry_run / model, provider, routed, parent_model, parent_provider, review_memory, session_id, platform |

`FailoverReason` values (hermes_sdk/actions.py): auth, auth_permanent, billing, rate_limit, upstream_rate_limit, upstream_blocked, region_blocked, overloaded, server_error, timeout, ssl_cert_verification, context_overflow, payload_too_large, image_too_large, image_corrupt, model_not_found, provider_policy_blocked, data_policy_denied, content_policy_blocked, guardrail_blocked, model_entitlement, incomplete_response, format_error, role_alternation, invalid_encrypted_content, multimodal_tool_content_unsupported, reasoning_mandatory, reasoning_configuration, thinking_signature, long_context_tier, oauth_long_context_beta_forbidden, llama_cpp_grammar_pattern, unknown.

### 4.2 Shell hook stdin/stdout (agent/shell_hooks/wire.py)

stdin: `{"hook_event_name","tool_name","tool_input","session_id","cwd","profile","extra":{…,"kanban_task_id"}}`.
stdout: `{"action":"block"|"modify"|"approve","message",…,"tool_input"}` or `{"decision":"block"|"modify","reason",…}`; other events `{"context": "..."}`.

### 4.3 Plugin host wire (hermes_cli/plugin_host_wire.py)

One JSON document per line, both directions: request `{"id","method","params","origin"}`; notification without `id`; every request served on its own thread; `origin` names the request being served so nested calls run in the caller's context. Tagged values `__record__, __bytes__, __opaque__, __callable__, __object__, __handle__, …`; max depth 80; `PROTOCOL_VERSION = 1` (lines 40,163-175,396-475).

### 4.4 `plugin.yaml`

Keys of EXT-020; `oauth:` of EXT-155; `requires_env` entries are names or mappings (hermes_cli/plugins_manifest.py:403-700).

### 4.5 Catalog entry and removed list (plugin-catalog/README.md)

`name ([a-z0-9_-]{1,64}), repo (https), sha (40 hex), subdir, description, maintainer, tier official|verified|community, category desktop|memory|platform|web|tools|voice|automation|models|general, requires_hermes, docs_url, version, image, screenshots[≤6], readme, platforms[], title, onboarding, default, known_issues[], reviewed_scan_findings[{pattern_id,file,lines,reason}], capabilities{provides_tools,provides_hooks,provides_middleware,requires_env}`. The file is `<name>.yaml`. `removed.yaml`: `removed: [{name, repo?, reason, date}]`. The tree holds 3487 files, 15 MB.

### 4.6 Skills prompt block

Exact text in agent/prompt_builder.py:1462-1502: "## Skills", preamble, `<available_skills>`, rows `  category:` / `    - name: description`, `</available_skills>`, "Only proceed without loading a skill if genuinely none are relevant to the task." One-shot sessions use a shorter preamble (agent/oneshot_footprint.py).

### 4.7 Tool schemas

Copy byte-for-byte: `skills_list` and `skill_view` (tools/skills_tool.py:1134-1166), `skill_manage` (tools/skill_manager_tool.py:1037-1118; description also at :1013 and varies with `index_desc_limit`).

### 4.8 Skill lock refusals

tools/skill_lock.py:117-126 (`RECORD_REFUSAL`, `UNREADABLE_RECORD_REFUSAL`, `UNLOCK_REFUSAL`).

### 4.9 Files under `<HERMES_HOME>`

| path | shape | source |
|---|---|---|
| skills/.hub/lock.json | {version:1, installed:{name:{source, identifier, trust_level, scan_verdict, content_hash, install_path, files, metadata, scan_provenance, installed_at, updated_at}}} | tools/skills_hub.py:376-420 |
| skills/.hub/taps.json | {taps:[{repo, path}]} | tools/skills_hub.py:470-500 |
| skills/.hub/audit.log | `<ISO-Z> <action> <name> <source>:<trust> <verdict> [extra]` | tools/skills_hub.py:503-515 |
| skills/.bundled_manifest, .bundled_references.json | `name:hash` lines | tools/skills_sync.py:116-260 |
| skills/.usage.json, .curator_ledger.jsonl, .archive/, .curator_backups/ | §3.28 | tools/skill_usage.py, skill_ledger.py |
| skill-bundles/*.yaml | EXT-251 | agent/skill_bundles.py |
| shell-hooks-allowlist.json | {approvals:[{event, command, approved_at, script_mtime_at_approval, script_hash_at_approval}]} | agent/shell_hooks/consent.py |
| plugins/, plugin-data/<ns>/state.json, plugins-backup/ | §3.4, §3.8 | hermes_cli/plugins_state.py |
| hooks/<name>/HOOK.yaml | {name, description, events[]} | gateway/hooks.py |
| pets/<slug>/pet.json | EXT-304 | agent/pet/store.py |
| SOUL.md | plain markdown | |

### 4.10 Default SOUL.md

`_OPENING` + blank line + reporting paragraph, verbatim from hermes_cli/default_soul.py:14-33; legacy templates at :35-80 must also be matched byte-wise after CRLF/BOM/trim normalisation.

## 5. Interfaces

**Other areas call into this one**

| name and signature | caller | source |
|---|---|---|
| discover_and_load(force=False) | cli, gateway, tui startup | hermes_cli/plugins.py:500 |
| invoke_hook(name, **kwargs) -> list; has_hook(name) | agent loop, gateway, tools, approval, kanban | hermes_cli/plugins.py:1265-1330 |
| resolve_pre_tool_block(tool_name, args, **ids) -> Optional[str] (+ modified args) | tool dispatcher | hermes_cli/plugins.py:1500-1600 |
| get_pre_verify_continue_message(...) ; get_plugin_error_classification(...) | agent loop, llm | hermes_cli/plugins.py:1600-1690 |
| middleware chains tool_request/tool_execution/llm_request/llm_execution | tools, llm | hermes_cli/middleware.py |
| get_plugin_commands / registered_plugin_command / plugin_command_runs_mid_turn | cli, gateway | hermes_cli/plugins.py:1680-1720 |
| get_plugin_context_engine, get_plugin_auxiliary_tasks, plugin toolset defaults | agent-core, llm, tools-core | hermes_cli/plugins.py:1665-1760 |
| build_skills_system_prompt(available_tools, available_toolsets, compact_categories, …) -> str; skills_index_delta | agent-core | agent/prompt_builder.py:1290 |
| load_soul_md(context_length, home_override); resolve_ephemeral_system_prompt(cfg) | agent-core | agent/prompt_builder.py:1711, hermes_cli/personality.py |
| scan_skill_commands, build_skill_invocation_message(...) | cli, gateway, tui, cron | agent/skill_commands.py:519,968 |
| maybe_run_curator() | idle loop | agent/curator.py |
| derive_pet_state(...) | cli, tui, desktop | agent/pet/state.py |
| MemoryProvider: name, is_available, initialize(session_id), system_prompt_block, prefetch, queue_prefetch, sync_turn, get_tool_schemas, handle_tool_call, shutdown, on_turn_start, on_session_end, on_session_switch, on_pre_compress, on_delegation, on_memory_write, get_config_schema, save_config, backup_paths, on_profile_created/renamed | memory manager (agent-core) | agent/memory_provider.py:148-338 |
| ContextEngine: update_from_response, should_compress, compress, select_context, get_tool_schemas, handle_tool_call | agent-core compaction | agent/context_engine/contract.py:185 |

**This area calls out to**: tool registry (register/override/dispatch), MCP client (`call_mcp`, portable servers), llm auxiliary client (`ctx.llm`, curator, query rewrite, kanban estimate), config loader and writer, secret scope and `.env`, approval gate, write-approval gate, fuzzy patch matcher, terminal/process runner and env passthrough, cron job store, gateway adapters (post_message, cards, clarify), kanban core DB, image generation providers (pets), URL safety/SSRF client, redaction, threat patterns (approval area), profile resolution.

## 6. Outside dependencies

| upstream dependency | used for | Blood replacement |
|---|---|---|
| Python import system (run plugin code, HOOK handler.py, dashboard plugin_api.py) | third-party extensions | GAP: Blood cannot load source at run time. Options to decide: subprocess plugins over `jsonrpc` (model: §4.3); MCP servers (`mcp.process`, `mcp.client`); embedded `lua`. Portable `plugin.json` + skills works without any of them |
| PyYAML | manifests, config, frontmatter, catalog | `yaml` (YAML 1.2.2; upstream is 1.1: check `yes/no/on/off` values) |
| `re` with lookarounds, `(?-i:)`, possessive | scanners, lock checker | `regex` `compile_pcre` engine; handle budget-exceeded as a finding, not as a miss |
| `ast`, `tokenize` | AST audit, docstring detection, core-override lint | `tree_sitter` with a Python grammar, or drop the lints that only apply to Python plugins |
| packaging.Version / own specifiers | requires_hermes, update checks | `semver`; PEP 440 forms are a GAP for non-semver strings |
| httpx | hub, catalog, webhooks, petdex | `http`, `http.tls` (TLS is marked unaudited: GAP to accept or FFI `tls.awslc`) |
| sqlite3 | plugin data.db, achievements reading sessions | `sql.sqlite` / `bsqlite` |
| hashlib, hmac, scrypt | hashes, webhook signatures, basic auth | `std.crypto` (sha256, hmac_sha256, scrypt exist; unaudited) |
| PyJWT / cryptography | OIDC RS256/ES256 verify | GAP: `jwt` rejects RS*/ES* (blood pkg/jwt/README.md: "not part of `crypto.Crypto`"); needs a `verify_with` RSA/ECDSA verifier |
| tarfile, zipfile, gzip | snapshots, pet zips | `tar`, `zip`, `std.compress` |
| fcntl/msvcrt locks | state files | `std.sys.Fs.lock` (flock) |
| subprocess with process group and tree kill | hooks, git | `std.sys` process spawn (grouped kill exists) |
| git executable | plugin and skill install | same executable through process spawn; `git` package is read-only |
| Pillow | pet atlas, frames | `image` (PNG, WebP VP8/VP8L decode, lossless WebP encode) |
| kitty/iTerm/sixel encoders (own code) | pets | port; `tui`/`terminal` for half-blocks (sixel encoder: GAP, write it) |
| curses / prompt_toolkit | pickers in setup, browse | `tui` |
| FastAPI | dashboard plugin and skill routes | `http` |
| React UI bundles (plugin `dist/`) | dashboard tabs | design decision: serve as static data or rewrite in `ui` |
| `skillevaluator`, SkillSpector | optional scan | external binary; stays optional |
| pm (Python package manager) | plugin `python_dependencies`, skill `deps:` | GAP: Python deps have no meaning for Blood plugins; `deps:` (system tools) needs an owner |
| Skill scripts' libraries (openpyxl, python-pptx, python-docx, pdf libs, requests, scrapling, playwright, Node canvas/renderers, …) | helper scripts | `pdf`, `zip`+`xml` (Office), `http`, `csv`, `image`; browser rendering and ML libraries are GAPs. Per-script import inventory: UNKNOWN (not done) |

## 7. Oracles

Best first:
1. `plugins/config_backends/remote/vendor/` JSON conformance fixtures (data, language-neutral) and `tests/plugins/config_backends/conformance/`.
2. `tests/agent/test_shell_hooks*.py`, `test_outbound_webhooks.py`, `test_outbound_webhook_redaction.py`, `test_hook_output_spill.py` (wire formats and texts).
3. `tests/agent/test_skills_index_format.py`, `test_skills_index_delta.py`, `test_skill_utils.py`, `test_project_skills.py`, `test_external_skills.py`, `test_skill_commands*.py`, `test_skill_bundles.py`.
4. `tests/tools/test_skill*.py` (scanner corpus: the attack and benign twins are the spec for skills_guard) and `tests/hermes_cli/test_*plugin*scan*`.
5. `tests/hermes_cli/test_plugin*.py`, `test_agent_plugins.py`, `test_default_plugins*.py`, `tests/hermes_cli/plugins_settings/`, `plugin_host_support.py`, `plugin_worker_support.py`.
6. `tests/plugins/test_kanban_*.py`, `test_achievements_plugin.py`, `test_disk_cleanup_plugin.py`, `tests/plugins/memory/`, `dashboard_auth/`, `test_plugin_storage.py`, `test_plugin_name_containment.py`.
7. `plugins/hermes-achievements/tests/test_achievement_engine.py`.
8. `tests/hermes_sdk/test_sdk_core_parity.py`, `test_sdk_core_hardening.py`; `hermes_cli/data/plugin_api.json`.
9. `tests/agent/test_curator*.py`, `tests/hermes_cli/test_curator*.py`, `test_pet_engine.py`.
10. The skill test files listed at the end of §2.8.

These are pytest files that patch Python objects; replay their inputs and expected outputs, not their mechanics.

## 8. Slices

Order is by dependency. Estimates are non-test Blood lines, rough (about 0.6-0.8 of upstream Python after merging).

| # | slice | owns (proposed `packages/ext_*`) | checklist ids | needs | est. lines |
|---|---|---|---|---|---|
| S0 | DESIGN: third-party plugin runtime, hook handler format, FE bundles, script delivery | none | — | orchestrator | 0 |
| S1 | Skill format, discovery, resolution, prompt index, deltas | ext_skills/core | 212-230 | config | 2200 |
| S2 | Skill tools, slash invocation, bundles, preprocessing | ext_skills/tools | 231-257, 342, 354 | S1, tools registry | 3500 |
| S3 | Scanners, revocation, locks, ledger, lint | ext_skills/trust | 132-137, 242-247, 270-277 | S1 | 3500 |
| S4 | Hub, sync, `hermes skills`, skills API | ext_skills/hub | 258-269, 278-281, 290-292, 340, 341 | S1, S3 | 5500 |
| S5 | Curator and usage | ext_skills/curator | 282-289 | S2, S3 | 2000 |
| S6 | SOUL and personalities | ext_persona | 293-303 | config | 350 |
| S7 | Pets | ext_pets | 304-316 | image, tui | 2500 |
| S8 | Shell hooks, outbound webhooks, gateway hooks, spill | ext_hooks | 084-110 | process runner | 2200 |
| S9 | Plugin manifest, discovery, gating, identity, state, capabilities | ext_plugins/core | 001-029, 062-065, 081-083, 325-328 | config | 2500 |
| S10 | Hook bus, middleware, events, prompt sections (in-process API) | ext_plugins/bus | 030-052, 336, 337, 356 | S9 | 1800 |
| S11 | ctx surface and SDK contracts (over the S0 transport) | ext_plugins/ctx | 053-080, 317-324, 335, 352, 355 | S0, S9, S10 | 6000 |
| S12 | Plugin host, OAuth | ext_plugins/host | 152-157 | S0, S11 | 2500 |
| S13 | Install, update, catalog, packs, defaults, CLI, plugin routes, validate | ext_plugins/install | 111-131, 138-147, 158-161, 329-331, 343-351, 353 | S9, S3 | 6500 |
| S14 | Portable plugin.json | ext_plugins/portable | 148-151 | S9, MCP client | 500 |
| S15 | Memory/context/cron/secret/delegation selection, memory CLI and routes | ext_plugins/kinds | 162-171, 332-334, 338 | S9 | 1500 |
| S16 | Remote config backend | ext_config_remote | 172-176 | config | 1100 |
| S17 | Dashboard auth providers | ext_dashboard_auth | 177-181 | server-ops auth seam | 1200 |
| S18 | disk-cleanup, security-guidance | ext_disk_cleanup, ext_security_guidance | 182-190 | S10 | 800 |
| S19 | Achievements API | ext_achievements | 191-195 | state DB | 800 |
| S20 | Kanban dashboard API | ext_kanban_dashboard | 196-211 | kanban core | 1800 |
| S21 | Skill scripts, batch by category (finance/office; research; creative; blockchain/payments; productivity; devops/security; mlops) | skills/**/scripts replacements | §2.8 rows | S0 (how a skill ships a Blood script) | 40000-60000 |

EXT-339 is checked with S2 and S13. §3.34 is wired through the server-ops/tui RPC transport; its Blood lines are inside S2, S4, S10, S11 and S13. Core total (S1-S20) is about 49,000 lines; scripts roughly the same again.

## 9. Traps

- Hook registration order is behaviour: run all, then pick the first valid result (error classification, transforms); transcription is last-writer-wins (hermes_cli/plugins.py:1616-1690).
- `pre_tool_call` is the only fail-closed plugin hook; every other hook failure must be swallowed (hermes_cli/plugins_dispatch.py).
- A hook that edits args must show the user what will actually run before approval, including in-place edits (hermes_cli/plugins.py:1515,1590-1605).
- The system prompt and `tools[]` stay byte-stable for a conversation: new skills arrive as user-turn notes, new plugin tools and prompt sections wait for the next session (agent/skills_index_delta.py, plugins_activation.py).
- `skill_view` result key order is model-visible output (tools/skills_tool.py:874).
- Memory providers activate only through `memory.provider`; listing them in `plugins.enabled` does nothing (hermes_cli/plugins_cmd_install.py:866-880).
- Entry-point and memory discovery use different precedence: general plugins later-wins, memory is bundled-first.
- `dangerous` cannot be forced for plugins; `builtin` skills are allowed even when dangerous (different engines of policy, same patterns).
- Provenance lives outside the plugin tree so a repo cannot forge it; never read trust data from a file the plugin ships (hermes_cli/plugins_cmd_install.py:640).
- A SOUL.md the user wrote loads despite scanner hits; a distribution's does not (agent/prompt_builder.py:135-170).
- Do not add the reporting paragraph back after the user deleted it (hermes_cli/default_soul.py:86-100).
- Curator: first observation seeds and does nothing; use_count 0 is not staleness; cron-referenced skills count as pinned (agent/curator.py:171-268).
- A background-review view must not count as use nor return a dedup stub (tools/skills_tool.py:1174-1198).
- Removed bundled skills keep their manifest entry while any copy exists, or they would look agent-made (tools/skills_sync.py:548-560).
- Per-profile isolation: hooks, plugin managers, skills and allowlists resolve the active home at call time, never at start-up (gateway/hooks.py:36-44, tools/skills_sync.py:43-60).
- disk-cleanup's docstring mentions keeping 10 newest items; no such rule was found in code: UNKNOWN whether it matters (plugins/disk-cleanup/disk_cleanup.py).
- Nous-registered OAuth client ids in dashboard_auth/nous must not be copied (CLAUDE.md licence rule).

## Open UNKNOWNs

- UNKNOWN: third-party imports of each skill script, and which scripts need a GPU or browser.
- UNKNOWN: who owns kanban core and shared-metrics telemetry.
- Checklist lines from a module header or docstring (not traced into the body) are mostly in §3.15-3.16 and §3.33; the porter should confirm those against code.
