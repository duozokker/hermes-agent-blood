# Decisions

Settled by the orchestrator so that no worker has to guess. Reopen one only with evidence, in your report.

| # | Question | Decision |
|---|---|---|
| D1 | Which package owns what | See the table below. One upstream file has one owner; the owner listed there wins over any map. |
| D2 | Existing user databases | `bsqlite` 0.0.28 cannot open an upstream `state.db`: it refuses expression indexes, `UPSERT` inside triggers and trigram FTS. Such a file is never changed. The port then keeps its own `state.blood.db` next to it and says so once; conversations come over with upstream's session export and this port's import. A database made here keeps upstream's tables and columns, so SQLite and upstream can read it. An own database of an older version is refused with a clear message. |
| D3 | Python plugins, `handler.py` hooks, `plugin_api.py` | Cannot run and are refused by name with a clear message. The plugin manifest, gating and hook names stay the same; a plugin's code is any executable that speaks JSON-RPC over stdio, with the same hook and tool names. |
| D4 | Tools that run model-written Python (`execute_code`, `browser_exec`) | `execute_code` runs the user's own `python3` as a sandboxed child, as upstream does; the interpreter is an outside program, not part of this port. `browser_exec` works the same way and needs upstream's `browser-harness` Python package on the machine. |
| D5 | Skills | `SKILL.md` files are data and load unchanged. A skill whose helper script is Python runs it with the user's interpreter through the terminal tool, as upstream does. Bundled scripts are rewritten in Blood later, category by category. |
| D6 | TLS | `tls.awslc` (AWS-LC) for every real connection. Never the pure Blood TLS for keys. |
| D7 | Missing SQL features | Walk lineage in Blood code instead of `WITH RECURSIVE`; build JSON in Blood; cut snippets in Blood. Trigram search is "not ported yet" until `bsqlite` has the tokenizer; plain search stays. |
| D8 | YAML | Config is read with the `yaml` package plus the YAML 1.1 booleans upstream users rely on (`on/off/yes/no`). An edit keeps comments and order: change the lines, do not re-emit the file. |
| D9 | MCP server requests (sampling, elicitation), legacy SSE | Our own client layer in `hermes.mcp` on top of Blood's `mcp` types; not a fork of the package. |
| D10 | Desktop | Native window with Blood `ui`; it talks to the same RPC server as the TUI. No web engine: the in-app browser opens the system browser. |
| D11 | Telemetry, Nous billing screens, NeMo Relay, managed cloud onboarding | Not in the port. The commands say so. |
| D12 | Anonymous Nous free tier and any registered OAuth client | Not in the port: the ids belong to Nous Research. The user puts a client id of their own in the config. |
| D13 | Local ML models (wake word, local TTS and STT) | Outside programs when installed, else a clear message. |
| D14 | Translations | English first; the locale files are data and load unchanged. |
| D15 | Chat without a gateway process | The session host in `hermes.rpc` is a library. CLI and TUI run it in-process; the gateway and `hermes serve` expose the same host over sockets. Same methods, same events, no second code path. |
| D16 | Interrupts inside tools | A tool layer declares `needs { hermes.core.Front }` and checks `Front.stopped()` between steps and while it waits. |
| D17 | WhatsApp Web and Photon (Node bridges upstream) | The port speaks to the bridge or sidecar over HTTP on 127.0.0.1 and contains neither: no Blood library speaks those protocols and the port ships no JavaScript. It starts one only when the user has configured its path, `platforms.whatsapp.extra.bridge_script` for upstream's Node bridge and `platforms.photon.extra.sidecar_dir` (or `PHOTON_SIDECAR_DIR`) for the Photon sidecar, and it never downloads or installs one. Without the path the user runs it. WhatsApp Cloud API is ported completely. |
| D18 | Platform send and receive rules named in both `gateway.md` and `platforms.md` | The kit in `packages/platforms/kit` owns them. The gateway owns sessions, authorization, commands and delivery order. |
| D19 | A plugin's tool without a `toolset` | It belongs to a toolset named after its plugin. Upstream refuses the whole plugin there, because its Python call lacks an argument; a plugin of this port answers in JSON, and the field came later. |
| D20 | How a running program learns of a newer release and gets it | From the release list of this project's own public repository (`packages/ops/release.blood`) and from nowhere else; upstream's releases are another program and are never asked for or run. The highest full release counts; while there is none, the highest pre-release. `hermes update` takes only the archive for this system, only when `SHA256SUMS` of the same release names its checksum, starts the new program once with `--version`, and only then stops gateways and swaps the file; the old one stays as `hermes.old`. Where that cannot work (no archive for the system, no checksum, a program that does not start) nothing is changed and the way to do it by hand is printed. Somebody who did not ask is told at the start of a chat from a question asked at most once a day; `updates.check: false` turns that off. Channels, branches and the other steps for a source checkout have no meaning for a one-file program: `--branch`, `--switch-branch`, `--channel` and `--set-channel` are refused with that reason and exit 2, before anything is asked or changed; the settings for local changes and parked branches change nothing, and a checkout beside the program is neither read nor touched. |
| D21 | Why `GET /api/mcp/oauth/callback/{name}` answers anyone | A browser that comes back from signing in to an MCP server cannot bring the dashboard's credential, and upstream has the route public too. It is the 19th and last one without a credential (`FOR_ANYONE` in `packages/server/routes_tests.blood` names them all; the next one needs a decision of its own). GET only and behind the Host check. What counts is the secret word of a sign-in the page started: 48 random bytes, taken out of the list before the code is exchanged, good once, for five minutes, for the server in the path and the profile that started it. Whatever does not fit gets one and the same page, before anything is asked or written. The pages are fixed texts, and nothing of the address reaches a log or an error. A sign-in server that announces that it names itself has to; Figma does not keep that promise, so it signs in with `hermes mcp login` only. |
| D22 | What `GET /api/config/schema` tells someone who is not signed in | The same form as everybody gets: every setting with its kind, its section and the fixed choices. What this home adds (names of its own voices, a provider that is set, the zones of the machine) and `locked_keys` go only to a caller the server knows, and a profile in the address counts only for them. Upstream tells everyone. The route stays one of the 19. |
| D23 | Which folder the files and git pages of the dashboard may touch | `HERMES_DASHBOARD_FILES_ROOT` if set, in a hosted container its data folder, else the home of the user. Upstream's local dashboard reaches every file its account can read; here a stolen session must not reach more than the home, and who needs more names a folder. A root that was asked for and cannot be used is an error, never another folder. |
| D24 | What `hermes update` answers where upstream looks at a git checkout | The program is one file, and the new one takes its name in a single rename. So nothing is half done: whoever stops it before that keeps the old program, and the next update clears away what was left. In place of a syntax check with a way back, the downloaded program is started once before the swap and has to answer `--version`. A release that is not newer prints "✓ Already up to date." and exits 0; older ones are never offered, so there is no "code did not move". A git operation in progress, an interrupted pull or a fork beside the program are not looked at. A build whose version is no release number prints upstream's "This build doesn't get updates…" and exits 2. Before the swap the new program is also asked `update --check-state-compat`: when it says that it cannot read the saved state of a profile (exit 4), the update stops with the reason and nothing is changed; one that does not know the question is taken. Upstream's lock file `.hermes-update.lock` lies beside the program and is waited for 3 s, and `HERMES_UPDATE_HANDOFF_PID` lets an update run under the mark of the program that started it, unless that is a gateway or a dashboard. |
| D25 | What of `state.db` belongs to C SQLite and not to us | `bsqlite` has no `journal_size_limit`, no `checkpoint_fullfsync`, no FTS5 segment merge, none of the SQLite releases with the WAL-reset bug, and none of the errors after which upstream leaves WAL; the rows about those stay open (STA-057, 058, 060, 061, 062, 069). It also cannot close a connection without its last checkpoint, so a writer whose log was deleted keeps a copy of it beside the database first. |
| D26 | What of upstream's package manager `hermes pm` comes over | Nothing of its store: no `hermes pm` verbs (OPS-702), no list of targets (OPS-704), no machine-wide entries with `gc` and `doctor` (OPS-710). They install Python, Node and their packages; this program is one file. What it does download (the local model server, models, its own update) goes on where it stopped, over one connection, and counts only when its hash fits (OPS-705, OPS-706). |
| D27 | How agents move between two computers from the dashboard | A pack is held in memory, so one transfer is at most 1 GiB. Receiving runs inside the request, and the status route tells how far it is. A link that leads out of an agent refuses that agent; a link inside it is left out and counted. Paths of a Windows sender stay as they are. |
| D28 | How the dashboard looks at memory providers that are plugins | It asks the plugin in a process of its own, apart from the conversations, and gives one that belongs to another profile none of the server's keys. Python packages a provider names are shown and not installed, and do not decide whether it is ready: a plugin brings its own Python. Its check and install lines run through `/bin/bash -c`. The panel for `surface=declared` is always empty. |
| D29 | What `hermes sessions recover` saves of a damaged database | Every row of a table that can be read, by ranges of row numbers; where the low edge of a table is damaged the search starts at 1. The ledger of running work is never copied. Reading loose pages (`.recover` of the `sqlite3` program) is not ported. |
| D30 | What a new or copied profile never gets | Bot tokens, allowlists, the sections and the saved identity of every channel, unless asked for with `--clone-channels`; and no login that renews itself, whatever provider, because its refresh token works once. Upstream drops those logins only for providers it knows to be like that. The profile reads the default profile's instead. |
| D31 | Which formats a report of the dashboard is exported to | Markdown with its pictures. Word and PDF answer `documents_env_missing`: they are made by Python packages of the office skill. A picture counts as whole by its first and its last bytes; it is copied and never decoded. |

## Packages

| Package | Folder | Owns |
|---|---|---|
| `hermes.core` | `packages/core` | contracts, JSON helpers, home folder |
| `hermes.config` | `packages/config` | profiles, scratch, `config.yaml`, `.env`, logging, files, paths, process identity |
| `hermes.net` | `packages/net` | URL safety, guarded HTTP, proxies |
| `hermes.socket` | `packages/socket` | WebSocket client for platforms, browser, voice |
| `hermes.safety` | `packages/safety` | redaction, file safety, command approval rules |
| `hermes.store` | `packages/store` | `state.db`: sessions, messages, search, usage, leases |
| `hermes.llm` | `packages/llm` | wires, routes, providers, credentials, errors, retry, catalog, usage |
| `hermes.compact` | `packages/compact` | token estimates, compaction, prompt caching |
| `hermes.agent` | `packages/agent` | turn loop, tool rounds, interrupt, steer, recovery, subagents |
| `hermes.prompt` | `packages/prompt` | system prompt, context files, SOUL, memory files, personalities |
| `hermes.tools` | `packages/tools` | registry, toolsets, file tools, todo, memory, session search, clarify |
| `hermes.terminal` | `packages/terminal` | terminal and process tools, all execution backends, `execute_code` |
| `hermes.web` | `packages/web` | web search, web extract, vision, image, video, speech tools |
| `hermes.browser` | `packages/browser` | browser and computer-use tools |
| `hermes.mcp` | `packages/mcp` | MCP client and server |
| `hermes.skills` | `packages/skills` | skill format, tools, trust, hub, curator |
| `hermes.plugins` | `packages/plugins` | manifests, hook bus, plugin processes, shell hooks |
| `hermes.cron` | `packages/cron` | schedules, jobs, delivery |
| `hermes.kanban` | `packages/kanban` | boards, dispatcher, workers |
| `hermes.gateway` | `packages/gateway` | sessions per chat, authorization, delivery, commands, supervisor |
| `hermes.platforms` | `packages/platforms/<name>` | one adapter per folder |
| `hermes.rpc` | `packages/rpc` | the JSON-RPC server behind TUI, desktop and dashboard |
| `hermes.server` | `packages/server` | HTTP API, dashboard routes, OpenAI-compatible API |
| `hermes.tui` | `packages/tui` | terminal UI |
| `hermes.cli` | `packages/cli` | commands, setup, doctor, classic REPL |
| `hermes.acp` | `packages/acp` | ACP server |
| `hermes.desktop` | `packages/desktop` | desktop app |
