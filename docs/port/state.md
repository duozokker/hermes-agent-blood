# Parity map: `state` (ids STA-NNN)

Upstream pin: commit 932ca7f. All paths are relative to the upstream root. `UNKNOWN:` marks what the code did not tell.
Status: **mapped, nothing ported**. 405 checklist lines. Line references without a number mean "read that file"; they are the places where this map is at file level, not line level. (sections are filled one at a time).

## 1. Purpose

Durable state and the ground it stands on: `HERMES_HOME` layout and profiles, `state.db`/`shared-state.db` (sessions, messages, search, leases, admissions, rooms), config-independent utilities (time, YAML, logging, files, URL safety, platform facts).
Also the two subsystems that run off that state on a clock: scheduled jobs (`cron/`) and the kanban board with its dispatcher.
Most other areas reach disk through this one; the file and table formats in §4 are read by external tools and must not drift.

## 2. Files

### Home, process, config primitives

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `hermes_constants.py` | 1851 | HERMES_HOME resolution, profile layout/identity/tombstones, home modes, subprocess HOME, dir permissions, managed mode, scratch dir, reasoning-effort parsing, provider base URLs | port → `base/home`; drop :1719-1830 (venv and partial-update helpers, Python packaging) |
| `{hermes_constants_scratch.py,hermes_constants_scratch_detach.py,hermes_constants_scratch_stuck.py}` | 860 | Scratch-directory pruner: detached child, reaping of processes in doomed entries, stuck-entry state | merge into `base/scratch` |
| `hermes_scope.py` | 348 | Tenant/principal/fence types and per-task scope (home, secrets, terminal) carried across threads | port → `base/scope` (ContextVar plumbing becomes Blood effects/handlers) |
| `hermes_time.py` | 170 | Configured IANA timezone, per profile; deadline clock | port → `base/time` |
| `hermes_yaml.py` | 247 | YAML 1.1 load/dump with fixed formatting and comment-preserving round-trip editing | port → `base/yaml` |
| `hermes_logging.py` | 1182 | Log files, formats, rotation, redaction, per-profile routing, async queue | port → `base/log`; drop Windows `concurrent-log-handler` fallback plumbing unless Windows ships |
| `hermes_dir_acl.py` | 765 | Windows elevated-process ACL repair for new user directories | port (Windows only; elsewhere it is plain mkdir) |
| `{home_retirement.py,registration_lifecycle.py}` | 258 | Release in-process caches when a profile home is retired; generation leases for replaceable plugin registrations | merge into `base/home` (registry) and the plugin host; no file or wire behaviour |
| `process_identity.py` | 172 | `pid=…:pidns=…` holder strings and kernel-proof dead-holder detection | port → `base/process` |
| `utils/*.py` (15 files incl. `AGENTS.md`; `files.py` 1054, `url_safety.py` 879) | 2868 | Atomic writes, URL/SSRF safety, env parsing, git, path containment, text sanitising, spill-file safety; `__init__` = JSON/env helpers | port → `base/{files,url,url_safety,env,text,path,git}`; drop `AGENTS.md` |
| `hermes_platform/{AGENTS.md,__init__.py,declaration.py}` | 322 | Declared platform requirements of tools/plugins (OS, binaries, apps) | port → `platform/declare` |
| `hermes_platform/host/*.py` | 1182 | Machine facts: OS, arch, container/Termux, GPU adapters, CUDA driver, filesystems, product summary | port → `platform/host`; macOS PCI and Windows probes only where those OSes ship |
| `hermes_platform/resolver/*.py` | 1510 | Locating installed apps, git, Windows Store packages, known folders; availability probes | port → `platform/resolve` |

### Area entry points and shims

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `persistence_assembly.py` | 476 | The one door that opens a store (`open_persistence`, `open_persistence_reader`, `open_store_admin`) and picks the backend | merge into `store/open` |
| `{hermes_state.py,hermes_state_common.py,hermes_state_registry.py}` | 675 | Deprecated `SessionDB` compat surface for plugins (removed in v1.3.0, :27), registry, two title constants | drop: deprecated compat shim |
| `hermes_state_loop_guard.py` | 143 | Debug guard against SQLite calls on the asyncio loop; config `gateway.sessiondb_loop_guard` warn/raise/record/off | drop: asyncio-specific; accept and ignore the config key |
| `sqlite_support.py` | 1076 | Opening SQLite safely: WAL choice and fallbacks, pragmas, file modes, zeroed-file quarantine | port → `store/sqlite` |
| `{storage_errors.py,storage_limits.py,storage_space.py,storage_user_copy.py}` | 549 | Failure-cause classification, user-facing storage copy, resume/export row limits, disk-full reserve file | port → `store/errors`, `base/disk_reserve` |
| `{lineage_adoption.py,session_keys.py,session_rescue.py}` | 132 | Profile from a gateway session key; JSONL rescue of messages when `state.db` is replaced; adopt a compression lineage from another profile | merge into `store/sessions` |
| `session_retention.py` | 313 | Delete hooks, per-session file cleanup, auto-archive, auto-prune, VACUUM | port → `store/retention` |

### `persistence/` contracts (backend-neutral)

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `persistence/__init__.py`, `persistence/AGENTS.md`, `persistence/core/*` | 1888 | Store open/capabilities, identity, typed errors, scope context, artifacts, health, canonical JSON/keys, admin verbs, async wrapper | merge into `store/core`; drop `io_guard.py`/`aio.py`/allow-list (Python event-loop guard) |
| `persistence/conversation/*.py` (`sessions.py` 1424, `messages.py` 1506) | 3509 | Records and protocols for sessions, messages, search, lineage, usage | merge into `store/{sessions,messages,search,usage}` |
| `persistence/authority/*.py` | 2797 | Admissions, runtime ownership, bindings, coordination (leases, obligations, delegations, handoffs), resumable subagents | merge into `store/authority/*` |
| `persistence/gateway/*.py` | 1337 | Gateway routing and hosted-room records | merge into `store/{routing,rooms}` |
| `persistence/workers/*.py` | 1173 | Worker executions, receipts, compaction and delegation protocols and vocabularies | merge into `store/workers` |
| `persistence/housekeeping/*.py` | 708 | Maintenance limits, profile identity, state_meta protocols | merge into `store/retention`, `store/meta` |

### `persistence/sqlite/` backend

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `persistence/sqlite/{_schema.py,_schema_ddl.py}` | 3257 | All DDL, additive column reconcile, FTS setup/rebuild, data migrations v16–v35 | port schema + reconcile + FTS rebuild → `store/schema`; data migrations: drop for stores the port creates (see §9 on opening upstream databases) |
| `persistence/sqlite/{__init__.py,_backend.py,_dashboard_procs.py,_holder.py,_registry.py,long_read.py,services.py}` | 3110 | Connection ownership, write retry, checkpoint cadence, halt-on-replaced-file, backend registry | port → `store/sqlite/holder` |
| `persistence/sqlite/_state/*.py` (`repair.py` 1301, `dbfile.py` 891, `holders.py` 653) | 5249 | Write lock, read pool, error classes, repair, db-file identity/quarantine, foreign-holder detection, POSIX lock guards | port → `store/sqlite/{write,dbfile,repair,holders}`; macOS fd scan (`darwinfds.py`) only for macOS |
| `persistence/sqlite/conversation/*.py` (not `_store/`) | 3019 | Protocol implementations for sessions/messages/search/lineage/usage incl. usage analytics | merge into `store/{sessions,messages,search,usage}` |
| `persistence/sqlite/conversation/_store/*.py` | 15153 | The SQL: session create/list/end, message append/read/rewrite, compaction, titles, search, timeline, paging, display rows | port → `store/{sessions,messages,search,…}` (largest block) |
| `persistence/sqlite/authority/*.py` | 6188 | SQL for admissions, runtime claims, guards, coordination tables, subagents, bindings | port → `store/authority/*` |
| `persistence/sqlite/workers/*.py` | 2650 | SQL for worker executions, receipts, compression locks, runtime workers | port → `store/workers` |
| `persistence/sqlite/gateway/{_hosted_rooms_common.py,_hosted_rooms_legacy_import.py,_hosted_rooms_schema.py,_hosted_store.py,_hosted_work.py,hosted_room_attachments.py,hosted_room_driver.py,hosted_room_peers.py,hosted_room_policy.py,hosted_room_replicas.py,hosted_rooms.py}` | 5329 | Hosted rooms store (`shared-state.db`): rooms, events, replicas, peers, policy, driver, attachments, work records | port → `store/rooms/*`; drop `_hosted_rooms_legacy_import.py` (import from a release the port never had) |
| `persistence/sqlite/gateway/{__init__.py,_delivery_ledger.py,_local_lineage.py,_routes.py,routing.py}` | 1572 | Routing index, peer lookup, orphan adoption, delivery ledger, local lineage | port → `store/{routing,delivery}` |
| `persistence/sqlite/housekeeping/*.py` | 2117 | Retention SQL, export/import, profile identity, settled results, state_meta | port → `store/{retention,portability,meta}` |
| `persistence/sqlite/admin/*.py` | 5661 | Backup/snapshot, doctor, repair, recovery, lost-and-found salvage, reconcile, profile repair, schema history, maintenance verbs | port → `store/admin/*`; `_schema_history.py` only for upstream databases |

### `session_rules/` (pure rules the store and agent share; matched by `session_*`)

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `session_rules/{checkpoints.py,plain_batches.py,recovery.py,replay_blocks.py,results.py,safe_continuation.py,tool_call_entries.py,tool_call_names.py,tool_call_uids.py,tool_outcomes.py,tool_result_order.py,tool_result_pairing.py,turn_spans.py,turns.py}` | 4030 | Message-sequence repair, summary/scaffold markers, tool-result pairing, interrupted-batch replay notices, turn results | port → `store/rules/turns` (agree ownership with agent-core) |
| `session_rules/{hosted_attachments.py,hosted_rooms.py,hosted_tasks.py}` | 949 | Validation and limits of hosted rooms, attachments, driver tasks | merge into `store/rooms` |
| `session_rules/{imports.py,legacy_local.py,local_create.py,route_entries.py,state_compat.py}` | 1194 | Import validation, pre-authority history binding, create-retry matching, state compatibility, route entries | port; `legacy_local.py` drop unless upstream databases are opened |
| `session_rules/{onboarding_first_tasks.py,onboarding_flow.py}` | 764 | First-run onboarding flow as data | port (UI areas consume it) |
| other `session_rules/*.py` (18 files: `session_ids`, `automation`, `media`, `activity`, …) | 1302 | Session ids, activity, sources, display kinds, automation (goal/heartbeat/loop) codecs, media and prompt projections | port → `store/rules/*` |

### `cron/`

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `cron/{__init__.py,constants.py,env_settings.py,job_args.py,job_definition.py,jobs.py,jobs_error_text.py,jobs_invariants.py,jobs_model_pin.py,jobs_normalize.py,jobs_oneshot_diagnostics.py,jobs_time.py,jobs_tristate.py,store_health.py}` | 5221 | Job store `cron/jobs.json`, schedule parsing, job fields, validation, claims, store health | port → `cron/store`, `cron/schedule` |
| `cron/{cancellation.py,dispatch_hold.py,execution_identity.py,extra_fire.py,fire_claim_loss.py,missed_runs.py,occurrences.py,quota_hold.py,scheduler.py,scheduler_bookkeeping.py,scheduler_diagnostics.py,scheduler_gateway_gate.py,scheduler_liveness.py,scheduler_ownership.py,scheduler_provider.py,scheduler_session_cleanup.py,scheduler_thread.py,scheduler_tick.py,scheduler_turn_verdict.py,unreachable_retry.py}` | 7594 | Tick, due selection, catch-up, claims, concurrency, timeouts, cancellation, retries | port → `cron/scheduler` |
| `cron/{scheduler_adoption.py,scheduler_authority.py,scheduler_detached_worker.py,scheduler_worker_env.py,scheduler_worker_failure.py,scheduler_worktree_maintenance.py,worker_bootstrap.py}` | 791 | Restart-safe external worker hand-off and adoption; worktree prune | merge into `cron/scheduler`; drop `worker_bootstrap.py`, `scheduler_worker_env.py` (Python import path) |
| `cron/{bot_chat_legacy.py,delivery_outcome.py,delivery_queue.py,inbox.py,scheduler_delivery.py,scheduler_delivery_media.py,scheduler_delivery_origin.py,scheduler_delivery_room.py,scheduler_delivery_standalone.py,scheduler_delivery_unloaded.py,scheduler_failure_copy.py}` | 4183 | Delivery target resolution, live/standalone send, media, room/inbox targets, durable queue, failure notices | port → `cron/delivery`; drop `bot_chat_legacy.py` (drains a pre-port queue) |
| `cron/{lifecycle_guard.py,monitor.py,notepad.py,prompt_scan.py,scheduler_preflight.py,scheduler_pregate.py,scheduler_prompt.py,scheduler_script.py,script_reader.py,session_notes.py}` | 4722 | Prompt assembly, preflight, pre-run scripts and gates, monitor mode, injection scan, gateway-lifecycle guard, notepad | port → `cron/{prompt,script,guard,notepad}` |
| `cron/{executions.py,incidents.py}` | 1112 | Execution ledger and incident records (`cron/executions.db`) | port → `cron/ledger` |
| `cron/{blueprint_catalog.py,blueprint_plugins.py,plugin_api.py,routine_offer.py,skill_blueprints.py,suggestion_catalog.py,suggestions.py}` | 1990 | Automation blueprints, suggested jobs, repeat-this offer, plugin calls | port → `cron/blueprints` |
| `cron/scripts/{__init__,classify_items}.py` | 173 | `classify_items` helper run by cron jobs as `python3 -m` | port as a `hermes` subcommand (no Python scripts in the port) |
| `cron/AGENTS.md` | 198 | Contributor notes (behaviour source) | drop: contributor doc |

### Kanban

| upstream path | lines | what it does | decision |
|---|---:|---|---|
| `hermes_cli/kanban_db*.py` (`kanban_db.py` 4073, `_dispatch` 2709, `_connect` 1348, `_workspace` 1033), `kanban_{constants,workflow,boards}.py` | 11841 | `kanban.db` schema and operations, boards, dispatcher, respawn guard, schedule, workspaces, worker context, notify subscriptions | port → `kanban/{db,boards,dispatch,workspace,context}` |
| `hermes_cli/{kanban.py,kanban_ops.py,kanban_output.py,kanban_parser.py,kanban_transfer.py}` | 2916 | `hermes kanban` verbs, `/kanban`, output, export/import | port → `kanban/cli` |
| `hermes_cli/kanban_{decompose,specify,swarm,diagnostics}.py`, `hermes_cli/kanban_triage/*` | 2054 | LLM triage (decompose/specify), swarm graph, triage hold/promote/retry, board diagnostics | port → `kanban/triage`, `kanban/diagnostics` |
| `agent/{kanban_stop.py,kanban_turn_recovery.py}`, `hermes_cli/goals/kanban_loop.py`, `hermes_cli/{kanban_notify_thread.py,kanban_owner_recovery.py,kanban_pr_acceptance.py,kanban_pr_acceptance_store.py,kanban_resume_guard.py,kanban_worker_client.py,kanban_worker_env.py,kanban_worker_log.py,kanban_worker_preflight.py}` | 2095 | Spawned-worker side: env allow-list, logs, preflight, admission client, PR acceptance, resume guard, goal loop, turn-end guard | port → `kanban/worker` |
| `gateway/{kanban_watchers.py,kanban_watchers_common.py,kanban_watchers_dispatcher.py,kanban_watchers_notifier.py,session_kanban.py}`, `gateway/platforms/base_kanban_media.py` | 2485 | Gateway-hosted dispatcher loop, completion notifier, admission of claims, media allow paths | port → `kanban/gateway` (agree ownership with gateway area) |
| `tools/{kanban_tools.py,kanban_tools_schemas.py,kanban_toolset_context.py}` | 1963 | Model tools `kanban_*` and their JSON schemas | port → `kanban/tools` |
| `plugins/kanban/dashboard/{manifest.json,plugin_api.py}` | 1987 | Dashboard HTTP/WebSocket API under `/api/plugins/kanban/` | port → `kanban/api` |
| `plugins/kanban/dashboard/dist/{index.js,style.css}` | 6524 | Built dashboard UI (`index.js` 4913, `style.css` 1611) | UNKNOWN: a built web asset, not Blood source; ownership (web UI area or ship as-is) is the orchestrator's call |
| `plugins/kanban/systemd/hermes-kanban-dispatcher.service` | 32 | Deprecated standalone dispatcher unit | port only if the standalone `daemon` verb ships; otherwise drop: deprecated |

Total: 431 files, 145936 lines (every line counted, including blank and comment lines, `AGENTS.md` notes and the built dashboard bundle). Kanban UI code also lives in `apps/desktop/src/plugins/kanban/` and belongs to the desktop UI, not to this area.

## 3. Behaviour checklist

### HERMES_HOME, profiles, directory policy
- [x] STA-001 `HERMES_HOME` wins; unset gives `~/.hermes` (plus `HERMES_DATA_DIR_SUFFIX`) on POSIX and `%LOCALAPPDATA%\hermes` (else `~/AppData/Local/hermes`) on Windows; env vars and `~` in the value are expanded (hermes_constants.py:69-81,250-257)
- [x] STA-002 An in-process override of the home (set/reset/get) takes precedence over `HERMES_HOME` (hermes_constants.py:33-58,250-257)
- [x] STA-003 The account default home comes from the passwd database, not `$HOME` (hermes_constants.py:89-113)
- [x] STA-004 A home of the form `<root>/profiles/<name>` resolves its root to `<root>`; `..` segments are handled before that test (hermes_constants.py:116-197)
- [x] STA-005 Under `sudo` (euid 0 with `SUDO_USER`) the default home is the invoking user's home (hermes_constants.py:200-216)
- [x] STA-006 When `HERMES_HOME` is unset while `<default>/active_profile` names a non-default profile, stderr gets one warning: "[HERMES_HOME fallback] HERMES_HOME is unset but active profile is {active!r}. Falling back to {fallback_home}, which is the DEFAULT profile — not {active!r}. Any data this process writes will land in the wrong profile. The subprocess spawner should pass HERMES_HOME explicitly (see issue #18594)." (hermes_constants.py:219-247)
- [x] STA-007 Profile ids match `^[a-z0-9][a-z0-9_-]{0,63}\Z`; the root home's profile name is `default`, `<root>/profiles/<n>` is `<n>` (hermes_constants.py:405-484,489)
- [x] STA-008 A directory counts as a profile only with a servable identity file among config.yaml, .env, SOUL.md, profile.yaml, auth.json, state.db; an empty `.env` does not count (hermes_constants.py:485-529)
- [x] STA-009 Deleted profiles leave `profiles/.deleted/<name>` holding `deleted\n`, or `incomplete\n` while deletion is unfinished (hermes_constants.py:377,530-531)
- [x] STA-010 No code path may recreate the directory of a deleted or missing named profile; creating directories under it is refused (hermes_constants.py:572-700)
- [x] STA-011 Cache directories honour a populated legacy name (`image_cache`, `audio_cache`, …) and otherwise use `cache/<kind>` (hermes_constants.py:735-811, hermes_cli/home_layout.py:70-87)
- [x] STA-012 User-facing paths print the home as `~/…`, and commands for a named profile are printed with `-p <name> ` (hermes_constants.py:885-915)
- [x] STA-013 Terminal home mode config accepts isolated/profile_home/profile-home→profile and host/user/real_home/real-home→real; `TERMINAL_HOME_MODE` is auto/real/profile; containers use `{HERMES_HOME}/home` for subprocess `HOME` (hermes_constants.py:983-1045)
- [x] STA-014 Subprocesses that get a profile `HOME` also get `HERMES_REAL_HOME` with the real one (hermes_constants.py:1048)
- [x] STA-015 `HERMES_MANAGED_DIR`, `HERMES_HOME`, `GATEWAY_STATUS_REPORT_URL`, `HERMES_INSTALL_STATE_DIR` and `HERMES_POOL_CLAIM_SECRET` are never set from `.env` or secret sources (case-insensitive) (hermes_constants.py:1118-1132)
- [x] STA-016 Managed mode is on when `HERMES_MANAGED` is set or `<home>/.managed` exists; true/1/yes/empty mean `nixos`; brew/homebrew/false/0/no/off mean not managed (hermes_constants.py:1133-1165)
- [x] STA-017 Home and its directories are chmod 0700, or `HERMES_HOME_MODE` (octal); managed mode leaves modes alone; containers (or `HERMES_CONTAINER`/`HERMES_SKIP_CHMOD`) apply only an explicit mode (hermes_constants.py:1217-1258)
- [ ] STA-018 `HERMES_UID`/`HERMES_GID` chown created directories (hermes_constants.py:1181-1216) (open: the folders are private and tested; giving a file to another user needs chown, which Blood's packages do not have)
- [x] STA-019 Private stores are created under umask 0o077 (hermes_constants.py:1261-1283) (each private file is made 0600 on its own, which also reaches a container or a folder outside the home: `hermes.config.write_private`, used for `skills/.usage.json`, `cron/jobs.json`, `bot_relay/*` and the files of the API server; test `a private file is closed to others also when it was open, keeps its link and leaves nothing beside it` and the modes in the tests of their packages)
- [x] STA-020 Home initialisation creates cron, sessions, logs, logs/curator, memories, pairing, hooks, image_cache, audio_cache, skills (managed mode requires cron, sessions, logs, memories) and seeds `SOUL.md` when absent (hermes_cli/home_layout.py:54-65, hermes_cli/config_home.py:67)
- [x] STA-021 Initialisation failure reads "Cannot initialize Hermes directory {path}: {exc}. Directory links: … Check the directory/link target, mount availability and access permissions; restore the mount or repair the link before retrying. Hermes has not replaced the link or created its missing target."; directory links under home are neither replaced nor chmodded (hermes_cli/config_home.py:8)
- [x] STA-022 Credential and config files are written 0600 (hermes_cli/config.py:488)
- [x] STA-023 `<home>/cache/scratch` is the temp directory handed to tools (`TMPDIR`/`TMP`/`TEMP`, `HERMES_SCRATCH_DIR`); a user-set `TMPDIR` is not overridden (hermes_constants.py:1069-1073,1284-1430)
- [x] STA-024 Scratch entries idle 24 h are pruned, at most once per 3600 s (stamp `.last_prune`), by a detached process logging to `logs/scratch-prune.log` (5 MiB × 3) (hermes_constants.py:1069-1073,1284-1430)
- [ ] STA-025 Unix-socket temp directories are limited to 50 characters; macOS always uses `/tmp` (hermes_constants.py:1080-1089) (open: the rule is there and tested, `socket_dir` in packages/config/scratch.blood, and nothing calls it: the sockets of the gateway, of SSH and of the screen lie in the home or choose a short folder themselves)
- [x] STA-026 The pruner stops same-user processes whose cwd is inside a doomed entry (3 s grace) and runs `git worktree prune` for removed worktrees (hermes_constants_scratch.py:6)
- [x] STA-027 An entry that cannot be deleted is recorded in `.prune_stuck.json` (with a lock file), retried after 7 days; mtimes up to 86400 s in the future are tolerated (hermes_constants_scratch_stuck.py:31)
- [x] STA-028 A gateway fatal configuration error exits 78 (hermes_constants.py:1086) (test `a gateway whose account another one has ends with the code after which no service starts it again`)

### Shared constants and small parsers
- [x] STA-029 Reasoning effort accepts minimal, low, medium, high, xhigh, max, ultra, persistent; none/false/disabled give `{"enabled": False}`; per-model overrides match the model name (hermes_constants.py:1433-1548)
- [x] STA-030 Indicator styles are ascii, emoji, kaomoji, unicode; default kaomoji (hermes_constants.py:23-24) — test `settings are read and written through the host, with upstream's words` (default kaomoji, the four names), `packages/tui/status.blood` is what draws them
- [x] STA-031 Web app attachments are capped at 16 MiB (hermes_constants.py:30) — test `files somebody picked arrive at the routes that take them, up to the size each one allows` (packages/server/multipart_tests.blood)
- [ ] STA-032 Windows and WSL paths are translated into each other where a path crosses the boundary (hermes_constants.py:1618-1628) (open: no path is translated: the program runs inside WSL like on any Linux)
- [x] STA-033 The network IPv4 preference can be forced for all outbound connections (hermes_constants.py:1644-1670) (`hermes.net.PreferIpv4` around every client of the program, off unless `network.force_ipv4` is set; test `with force_ipv4 a name is answered with IPv4 only, and a host that has none is still reached` in packages/net/family.blood)
- [x] STA-034 Default provider bases: `https://openrouter.ai/api/v1`, `https://ai-gateway.vercel.sh/v1` (hermes_constants.py:1673,1716) — test `resolve every registry row with isolated credentials`

### Time, YAML, logging
- [x] STA-035 Timezone order: `HERMES_TIMEZONE` (ignored while one process multiplexes profiles), then `timezone` in config.yaml with the managed overlay, then server local; cached per profile (hermes_time.py:60-164)
- [x] STA-036 An invalid zone logs "Invalid timezone '%s': %s. Falling back to server local time." (hermes_time.py:145)
- [x] STA-037 Deadlines use a clock that keeps running across suspend (CLOCK_BOOTTIME, else monotonic) (hermes_time.py:44)
- [x] STA-038 YAML is read as 1.1 (`yes/no/on/off` are booleans) and duplicate keys are rejected (hermes_yaml.py:1)
- [ ] STA-039 YAML is dumped block style, indent mapping=2 sequence=4 offset=2, keys sorted by default, width 80, unicode unescaped (hermes_yaml.py:134) (open: block style, the indent of lists and letters beyond ASCII are tested, `lists are indented under their key` and `written yaml reads back as the same data`; keys keep their order and long lines stay whole, as upstream's own writer of config.yaml does it. Nothing here writes YAML sorted or folded)
- [x] STA-040 Editing a config file in place keeps comments and quoting and never re-wraps long lines (hermes_yaml.py:179)
- [x] STA-041 `logs/agent.log` at `logging.level` (default INFO), rotated at `logging.max_size_mb` (default 5) keeping `logging.backup_count` (default 3) (hermes_logging.py:418-441)
- [x] STA-042 `logs/errors.log` takes WARNING and above (2 MB × 2); `logs/gateway.log` INFO (5 MB × 3) only in gateway mode; `logs/gui.log` INFO (10 MB × 5) only in gui mode (hermes_logging.py:418-441)
- [x] STA-043 File line format `%(asctime)s %(levelname)s%(session_tag)s %(name)s: %(message)s` with session tag ` [<session id>]`; verbose console format `%(asctime)s - %(name)s - %(levelname)s%(session_tag)s - %(message)s`, time `%H:%M:%S` (hermes_logging.py:109-110,280,476)
- [x] STA-044 Every log line passes secret redaction, including output of detached processes (hermes_logging.py:168-189) — tests `a record lands in the files of its level and part, redacted and tagged`, `what a program without a terminal says is cleaned before it reaches the file it goes into` · port: the gateway gets it by one layer; the output of a dashboard action goes into its own file as the program wrote it, as upstream's does
- [x] STA-045 Component logs select by logger prefix: gateway, agent, tools, cli, cron, gui (hermes_logging.py:334-352)
- [x] STA-046 Listed third-party loggers are held at WARNING (hermes_logging.py:244-254)
- [x] STA-047 `--verbose` adds DEBUG console output (hermes_logging.py:466)
- [ ] STA-048 Records are written off-thread through a queue of 4096 that drops the oldest when full (hermes_logging.py:847-930) (open: a record is written at once by who makes it; there is no queue)
- [x] STA-049 A multiplexing gateway routes each record to the log directory of the profile that produced it (hermes_logging.py:694-845)
- [x] STA-050 External rotation of a log file is detected and the file reopened; managed mode creates logs 0660 (hermes_logging.py:542)

### Process identity and disk-full handling
- [x] STA-051 Lock holders are recorded as `pid=<n>:pidns=<inode of /proc/self/ns/pid>:…`; a holder is reclaimed only on kernel proof that it is dead; rows without a namespace stamp wait for TTL (process_identity.py:1-172)
- [x] STA-052 `<root>/.disk_reserve` is a file of random bytes armed only when free space is at least 16× its size (storage_space.py:19) — test `the reserve is real bytes, changes size, and goes at zero`
- [x] STA-053 On ENOSPC or EDQUOT the reserve is released; every command checks and releases it at start when the disk is full (4096-byte probe `.space-probe-*`) (storage_space.py:21) — test `a full disk gives the reserve back on ENOSPC and EDQUOT using a 4096-byte probe`; every command asks for it at its start (app/main.blood)
- [ ] STA-054 On Windows, an elevated process repairs ACLs of directories it creates for the user and refuses reparse points (hermes_dir_acl.py:702)

### SQLite opening, WAL, pragmas
- [x] STA-055 `database.journal_mode` accepts `wal` or `delete`; default `wal`, an invalid value means `wal` (sqlite_support.py:165)
- [x] STA-056 A database already in WAL is never switched back while it is live (sqlite_support.py:165-730)
- [ ] STA-057 WAL falls back to `DELETE` when SQLite reports "locking protocol", "not authorized" or "disk i/o error" (sqlite_support.py:37) (open: not applicable: `bsqlite` reports none of these three; a file system on which WAL cannot be switched on keeps `DELETE` (D25))
- [ ] STA-058 SQLite versions with the WAL-reset bug (3.7.0–3.51.2 except 3.50.7 and 3.44.6 backports) use `DELETE` for new databases (sqlite_support.py:139) (not applicable: the WAL-reset bug belongs to C SQLite releases; the port uses its own engine, bsqlite)
- [x] STA-059 Cross-VM filesystems (virtiofs, 9p) refuse WAL; new stores on network filesystems (nfs, cifs, smb, sshfs) keep a rollback journal unless configured otherwise (sqlite_support.py:167)
- [ ] STA-060 WAL files are capped by `journal_size_limit` 64 MiB (sqlite_support.py:39) (not applicable: `journal_size_limit` is a C SQLite pragma that bsqlite does not have)
- [ ] STA-061 `database.synchronous` accepts OFF/NORMAL/FULL/EXTRA or 0–3; macOS never goes below FULL and sets `checkpoint_fullfsync=1` (sqlite_support.py:729-763) (open: the levels and the macOS FULL floor are ported; `checkpoint_fullfsync` is not, bsqlite has no such pragma)
- [ ] STA-062 `database.cache_size`, `mmap_size`, `temp_store`, `wal_autocheckpoint`, `journal_size_limit` are applied as pragmas when set (sqlite_support.py:766-791) (`cache_size`, `mmap_size`, `temp_store` and `wal_autocheckpoint` are applied; `journal_size_limit` is not applicable: bsqlite has no such pragma)
- [x] STA-063 Default open: busy timeout 5000 ms, WAL on, foreign keys off (sqlite_support.py:810-857)
- [x] STA-064 The database file, `-wal` and `-shm` are 0600 (sqlite_support.py:909)
- [x] STA-065 A database that cannot be written is reported before use (sqlite_support.py:984)
- [x] STA-066 A zero-filled database file is detected and moved aside, not opened (sqlite_support.py:1056, persistence/sqlite/_state/dbfile.py:81)

### `state.db` writing, halting, repair
- [x] STA-067 The writer connection has a 1.0 s SQLite timeout and `foreign_keys=ON`; writes start `BEGIN IMMEDIATE` and retry with 20–150 ms jitter, 250 ms–1 s after 2 s (persistence/sqlite/_holder.py:623-646) (every write waits up to 20 s in all: the lock is asked for in slices of 1 s, and between two of them it rests 20–150 ms, after 2 s 250 ms–1 s; tests `a write outlasts another program's lock` (packages/store/write_tests.blood) and `a turn gets its prompt and keeps it although another program writes for six seconds` (app/prompt_lock_tests.blood))
- [x] STA-068 Write patience is 20 s by default, 60 s for transcript writes, 0.5 s for activity stamps (persistence/sqlite/_holder.py:300)
- [ ] STA-069 Every 50 writes run a PASSIVE checkpoint (never TRUNCATE); every 1000 writes merge FTS segments (500 pages, 4 commands) (persistence/sqlite/_holder.py:317) (open: the 50-write PASSIVE checkpoint runs; bsqlite refuses the FTS segment merge)
- [ ] STA-070 Token counters are written off-thread: up to 64 deltas per write, writer idles out after 30 s (persistence/sqlite/_holder.py:323) (open: token counts are written with the message they belong to, in its transaction; there is no second writer whose queue could be lost)
- [ ] STA-071 Reads use a pool of at most 8 connections per file (process cap 256, 64 descriptors reserved, 0.5 s wait), read busy timeout 5 s; read-only reads retry SQLITE_IOERR 3 times 0.05 s apart (persistence/sqlite/_state/readpool.py:35-60, persistence/sqlite/_holder.py:100-106) (open: reads wait 5 s, and opening tries again three times 0.05 s apart when the disk reports a fault, test `a file somebody has to himself for a moment is opened all the same` (packages/store/write_tests.blood); there is no pool to limit: a request opens a connection of its own and closes it)
- [ ] STA-072 Writer-mutex timeout raises "database is locked (in-process state.db writer mutex exceeded write patience)" (persistence/sqlite/_state/write.py:113) (open: there is no writer mutex in the process to wait for: each turn writes over a connection of its own, and SQLite's lock between connections holds within the process too. A write that waited 20 s in vain reports `database is locked`)
- [x] STA-073 Writing halts permanently for the process when the database file was replaced, its WAL generation was deleted, or the image is structurally corrupt, each with its own message (persistence/sqlite/_state/errors.py:120-161) — tests `replacing state.db diverts later appends to UTF-8 JSONL even after the original inode returns`, `a log that was deleted stops the writer, is kept beside the database once, and later messages go to a file`, `damage outside the search index stops the writer for good, and the message is not lost`
- [x] STA-074 The lost WAL generation is preserved in `state.db.retired-wal-*` (main image copied up to 512 MiB) (persistence/sqlite/_state/dbfile.py:458-475) — test `a log that was deleted stops the writer, is kept beside the database once, and later messages go to a file` · port: Linux, where a process can still read a file without a name
- [x] STA-075 When `state.db` is replaced under a running process, the unsaved messages are appended to `<sessions>/<session id>.jsonl`, one JSON object per line, non-ASCII kept (session_rescue.py:11)
- [x] STA-076 File identity is tracked by the header `application_id` and `state_meta.db_file_generation` (persistence/sqlite/_state/dbfile.py:245, persistence/sqlite/_holder.py:1218, persistence/sqlite/_state/errors.py:119)
- [ ] STA-077 Foreign processes holding the database are detected (`/proc` on Linux, libproc on macOS, Restart Manager on Windows) before destructive maintenance (persistence/sqlite/_state/holders.py:55) (open: found on Linux and tested in `structural maintenance names holding pids and diagnose skips write probe on held >1 GB store`; on macOS there is no list of holders yet)
- [ ] STA-078 Repair takes a cross-process lock (120 s) and an integrity check holds a renewable 900 s lease (persistence/sqlite/_state/repair.py:45-47,835-847) (open: the 120 s lock of a repair is there and tested; the lease renews the watchdog of a start, which here does not end a process that checks a database)
- [x] STA-079 FTS rebuilds are serialised by a cross-process file lock with 120 s timeout (persistence/sqlite/_state/common.py:183-186)
- [x] STA-080 New columns added to the schema appear on existing databases at open without a version bump (persistence/sqlite/_schema.py:817)
- [x] STA-081 A new database records `schema_version` 35, `store_instance_id` (uuid4) and `store_created_at_utc` (persistence/sqlite/_schema.py:1036-1143) (audit: store_created_at_utc never asserted in tests)
- [x] STA-082 Duplicate non-null titles found at open are renamed `Title #k` before the unique title index is created (persistence/sqlite/_schema.py:184)
- [x] STA-083 A damaged FTS index is marked `state_meta.fts_stale`, searches keep working by fallback, and it is rebuilt with 60 s→3600 s backoff (persistence/sqlite/_schema.py:92-105) — tests `a damaged search index keeps no message out, searches go on, and it is made anew`, `an index that cannot be made anew is tried again after one minute, then two, and at last once an hour`

### Storage failure reporting
- [x] STA-084 Storage failures are classified into locked, compression, compression_closed, turn_lease, corrupt, fts_index, replaced, deleted_wal, disk, session_row_missing, unknown, in the order typed cause, FTS-scoped corruption (code 267), lock codes, FK constraint, message phrases, disk (storage_errors.py:83-203)
- [x] STA-085 Each cause has fixed user-facing gloss and action text, e.g. locked: "the session database is locked by another Hermes process" / "Wait a moment and try again; if it persists, stop the other Hermes process (`hermes {profile_arg}gateway stop`)." (storage_user_copy.py:36) (audit: locked gloss text not asserted in tests)
- [x] STA-086 The other causes read: "Free some disk space, then try again.", "the session database file is read-only or not writable", "the session database file is damaged", "the session search index is damaged (the messages themselves are intact)", "the session database file was replaced while Hermes was running", "another process is compressing this session" + "Send your message again once compression finishes.", "this session was rotated by context compression", "another Hermes process took over this session" (storage_user_copy.py:43) (audit: read-only, replaced, and compression gloss texts untested)
- [x] STA-087 Repair advice reads "Run `hermes {profile_arg}doctor --fix` to diagnose and repair." and links https://hermes-agent.nousresearch.com/docs/user-guide/session-storage-recovery (storage_user_copy.py:19)
- [x] STA-088 An unusable store is announced as "Hermes can't open its session history right now…" with "Sessions will not be saved until this is fixed."; disk-full and unsaved-reply notices have their own copy (storage_user_copy.py:120-162)
- [x] STA-089 Resume and export refuse more than 20000 messages; `sessions.max_resume_messages` and `sessions.max_export_messages` override, 0 disables (storage_limits.py, persistence/sqlite/conversation/_store/core.py:17) (audit: 20000 default and config key loading untested)

### Sessions
- [x] STA-090 Session ids have the shape `YYYYMMDD_HHMMSS_<hex>`, minted in one place (session_rules/session_ids.py:42)
- [x] STA-091 An exact id wins, else a unique id prefix resolves (persistence/conversation/sessions.py:1195)
- [x] STA-092 Creating a session upserts: values an earlier writer set are kept; a placeholder `unknown` source is replaced (persistence/conversation/sessions.py:959-975)
- [x] STA-093 Ending a session is first-wins; reset may overwrite a recoverable end (persistence/conversation/sessions.py:976-991)
- [x] STA-094 End reasons: recoverable `agent_close`, `ws_orphan_reap`, `superseded_by_resume`, `startup_orphan_reap`; automatic adds `tui_shutdown`, `ws_disconnect`, `idle_timeout`, `lru_evict`; boundary `session_reset`, `session_switch`, `idle`, `daily`, `suspended`, `resume_pending_expired`, `new_session`; also `compression`, `adopted_by_profile`, `orphaned_compression`, `superseded_by_repair` (persistence/conversation/sessions.py:109-131, persistence/gateway/routing.py:50)
- [x] STA-095 Child sessions carry `_delegate_from`, `_branched_from` or `_reset_from` in `model_config`; listings hide children except branch and reset children (persistence/conversation/sessions.py:334,526)
- [x] STA-096 Listing defaults: limit 20, order by `started_at` (or last lineage activity), archived and hidden excluded, a compressed conversation shown as one row carrying its tip's fields (persistence/conversation/sessions.py:526-577,1273) (audit: default limit 20 not asserted in tests)
- [x] STA-097 Listing preview is the first user turn, at most 60 characters, newlines flattened, skill and auto-load scaffolds (`[IMPORTANT: The user has invoked the …`, `[IMPORTANT: The "…`) and compaction summaries stripped (persistence/conversation/sessions.py:189-193, persistence/sqlite/conversation/_store/sql_common.py:95-142)
- [x] STA-098 `kanban`, `tool` and `oneshot` sources are internal and left out of user listings (persistence/conversation/sessions.py:136) (audit: tool source exclusion untested)
- [x] STA-099 Session status reads EMPTY, COMPLETE, INTERRUPTED or ERROR from the last transcript row; finish reasons `error`, `agent_error`, `content_filter` mean error (persistence/conversation/sessions.py:186,358)
- [x] STA-100 Recent browse returns conversations by latest activity under a deadline (candidate cap 2048, lineage cap 8192) and raises a timeout rather than a partial list (persistence/conversation/sessions.py:196-197,325,1370)
- [x] STA-101 Archive, pin, hide and read flags apply to the whole compression lineage; pinning unhides; only a newer message makes a read entry unread (persistence/conversation/sessions.py:1100-1116)
- [x] STA-102 Delete removes the session, its local lineage and recursive delegate children; bulk delete can skip sessions under a live lease (persistence/conversation/sessions.py:1121-1152,1261)
- [x] STA-103 Empty sessions (untitled, no messages, no children) can be swept; pinned rows are kept (persistence/conversation/sessions.py:1145-1152) (audit: titled, non-empty, and parent-session retention untested)
- [x] STA-104 Activity stamps store a description clamped to 120 characters with ellipsis and a provenance from unknown, `agent.compression`, `agent.compression_timeout`, `agent.compression_cooldown`, `agent.compression_turnhold`; a session is active within 300 s (persistence/conversation/sessions.py:199-231, session_rules/activity.py:12-13)
- [x] STA-105 `set_yolo` persists `yolo_mode` in `model_config` (persistence/conversation/sessions.py:180,1061)
- [x] STA-106 A runtime model lock is stored under `model_config.browser_model_lock` with `updated_at`; changing the model drops it (persistence/conversation/sessions.py:157,1045-1060)
- [x] STA-107 Rows are stamped with the owning profile; a row is owned when its owner is unset or equals the scope's profile (persistence/conversation/sessions.py:1187-1194)
- [x] STA-108 Old `cli` rows under the kanban workspaces root are retagged `kanban` once per root (state_meta `kanban_worker_source_retagged:<root>`) (persistence/conversation/sessions.py:148-154,1161)

### Titles
- [x] STA-109 A stored title is sanitised: lone surrogates → U+FFFD; control, zero-width, bidi, U+FFFC and interlinear characters removed; whitespace collapsed; empty means none (persistence/conversation/sessions.py:268-290)
- [x] STA-110 Titles longer than 100 characters are refused: "Title too long ({n} chars, max 100)" (persistence/conversation/sessions.py:139,289)
- [x] STA-111 Titles are unique; a conflict writes nothing and names the holder (persistence/conversation/sessions.py:292-300) (audit: conflict error naming holder untested)
- [x] STA-112 Provenance ranks derived < llm < user; automatic titles only replace a strictly lower one (persistence/conversation/sessions.py:343,1006)
- [x] STA-113 A repeated base title becomes `<base> #N`; resolving a title picks the newest `#N` (persistence/conversation/sessions.py:1219-1226)
- [x] STA-114 The hidden canonical title `Bot Chat` cannot be renamed by a user (persistence/conversation/sessions.py:142,302)

### Messages and transcript
- [x] STA-115 A message append writes one row and bumps `message_count`/`tool_call_count` atomically; a batch is one transaction and reports per-row disposition (persistence/conversation/messages.py:1183-1192) (test `a message is one row and its counts, and a batch is all of them or none`; a batch answers the id of each row)
- [x] STA-116 Structured content is stored as `\x00json:` + JSON text (persistence/conversation/messages.py:138) (audit: raw \x00json: DB format not asserted)
- [x] STA-117 Every row gets a durable `message_uid`, tool calls get per-occurrence uids, and tool results pair to calls by them (session_rules/tool_call_uids.py:13, persistence/sqlite/conversation/_store/uid_rows.py:21)
- [x] STA-118 Three read views: ACTIVE (live rows), DISPLAY (live plus compaction-archived, one per logical message), ALL (including rewound) (persistence/conversation/messages.py:159)
- [x] STA-119 Replacing a transcript has three modes: destructive, preserve_existing_archive, archive_dropped (persistence/conversation/messages.py:167)
- [x] STA-120 Compaction archives live rows (`active=0, compacted=1`) and inserts the replacement in one transaction, checked against a watermark and held-message coverage (persistence/conversation/messages.py:420-515,1226, persistence/sqlite/conversation/_store/messages_sql.py:96)
- [x] STA-121 Rewinding the Nth user turn deactivates it and everything after; an unavailable target is an error with nothing written (persistence/conversation/messages.py:786,1218) (audit: unavailable rewind target error untested)
- [x] STA-122 A safety-refused turn is kept for display only, with "This message was refused by the model's safety filter — try a different query." (persistence/conversation/messages.py:150-156,1222) (audit: exact safety-refusal notice text untested)
- [x] STA-123 `display_kind` `hidden` rows never show; other display kinds mark producer bookkeeping as not human input (session_rules/display_kinds.py:15)
- [x] STA-124 Reactions: one emoji per author per row, the same emoji again clears it; unseen user reactions are delivered to the model once (persistence/conversation/messages.py:1295-1302)
- [x] STA-125 Reading is paged by offset, `after_id`, or an opaque backward cursor: unpadded base64url of JSON `["m1", position, row id, view, lineage tag]`, at most 512 characters, error "invalid transcript cursor" (persistence/conversation/messages.py:881-986)
- [x] STA-126 Resume refuses a load above the row limit with a typed too-large error carrying the count (persistence/conversation/messages.py:772,1344)
- [x] STA-127 Replay repairs role alternation and unmatched tool calls before sending history to a model (session_rules/turns.py:1746, session_rules/tool_result_order.py:23, session_rules/tool_result_pairing.py:24)
- [x] STA-128 Interrupted tool batches get replay-only notices according to the tool's effect class; they are not written back (session_rules/recovery.py:20)
- [x] STA-129 Timeline lists human prompts in order (default page 500); a prompt page returns up to 120 rows (persistence/conversation/messages.py:1370-1389)
- [x] STA-130 Detached delegation results are appended once, keyed by (`delegation_id`, delivery notice) (persistence/conversation/messages.py:827-842,1202)
- [x] STA-131 Compression failure records a cooldown deadline and error on the session (persistence/conversation/messages.py:1283-1293)
- [x] STA-132 Transcript files referenced by sessions are `.json` / `.jsonl`; voice delegation transcripts are capped at 6000 characters (persistence/core/artifacts.py:19, session_rules/voice_transcripts.py:19)

### Search
- [x] STA-133 Query syntax: words ANDed, `"phrases"`, uppercase `AND`/`OR`/`NOT` (precedence adjacency, NOT, AND, OR), `prefix*`; max 2048 characters (persistence/conversation/search.py:1-44)
- [x] STA-134 Sanitising: characters `+{}():^@/#&|~[]<>,;!?$=\'` become spaces (`%` too without CJK), stray quotes are spaces, leading `*` and leading/trailing operators are dropped, words joined by `.`, `_`, `-` become phrases; nothing left means no results (persistence/conversation/search.py:1-12)
- [x] STA-135 Word matching is whole-word, case-insensitive, diacritic-insensitive over content, tool name and tool-call JSON; only the first 8192 characters of tool content are indexed (persistence/conversation/search.py:14-18)
- [x] STA-136 Zero hits retry as substring match (all words ≥3 chars; skips tool rows, `cron`/`subagent` sessions and delegates), then as OR of the units (persistence/conversation/search.py:19-20)
- [x] STA-137 A `tool` role filter searches by substring with OR groups and NOT (persistence/conversation/search.py:21)
- [x] STA-138 CJK queries use the trigram index when every CJK word has ≥3 characters, else any-word substring (persistence/conversation/search.py:22) (note: bsqlite has no trigram tokenizer, so the first case is a substring scan with the same matches)
- [x] STA-139 While an index is stale or rebuilding, search falls back to scanning rows so messages stay findable (persistence/conversation/search.py:24)
- [x] STA-140 Filters: rewound rows hidden unless `include_inactive`; source include/exclude, role, `after_ts` inclusive / `before_ts` exclusive on session start, session ids, sender scope, compacted-in-session (persistence/conversation/search.py:26) (audit: include_inactive, rewound rows, source exclude untested)
- [x] STA-141 Sort relevance, newest or oldest; hits carry id, session_id, role, snippet (matches between `>>>` and `<<<`, `...` where cut), timestamp, tool_name, source, model, session_started, context (previous/self/next, 200 characters each) (persistence/conversation/search.py:28-30)
- [x] STA-142 A deferred index rebuild reports total, indexed and percent (persistence/conversation/search.py:105-121)

### Usage accounting
- [x] STA-143 Token counts, API call counts, estimated and actual cost are accumulated per session and per (model, billing provider, base URL, billing mode, task) route (persistence/conversation/usage.py:39-97,135)
- [x] STA-144 Auxiliary-model calls are recorded per task and summed over the lineage (persistence/conversation/usage.py:140,175)
- [x] STA-145 Totals count root sessions with at least 1 message; input+output tokens and billed cost, else estimate (persistence/conversation/usage.py:96-115,171)
- [x] STA-146 Analytics by day, model, route, tool, skill and task feed `insights`/usage views (persistence/conversation/usage.py:205-262)
- [x] STA-147 A durable prompt-cache clock and context generation are stored per session (persistence/conversation/usage.py:126,182-194)

### Compression lineage
- [x] STA-148 Compression publishes a child session, ends the parent with `compression`, and the lineage resolves to its tip (persistence/conversation/lineage.py:59,99-119)
- [x] STA-149 A compression parent with no continuation and no live child is reopened; empty continuations older than seven days end `orphaned_compression` (persistence/conversation/lineage.py:63-70)
- [x] STA-150 Compression counters are durable per session: fallback streak, ineffective count, overload streak, compaction count, recovery deadline (persistence/conversation/lineage.py:75-98)
- [x] STA-151 Resuming a conversation owned by another profile copies the lineage in and archives (never deletes) the donor with `adopted_by_profile`, refusing when the donor has more messages (lineage_adoption.py:9)

### Admissions (the durable input queue)
- [x] STA-152 One admission row per (principal, target session, request id); an exact retry returns the same row, a different payload is `admission_conflict` with `{"field": "request_id", "detail": "this request id was already admitted with another payload"}` (persistence/authority/admissions.py:350-359, persistence/authority/vocabulary.py:31) (audit: admission_conflict error code and detail JSON untested)
- [x] STA-153 The payload digest is SHA-256 of canonical JSON `{"target","payload"}` (sorted keys, compact), ignoring the client stamp so an upgrade between send and retry still matches (persistence/authority/vocabulary.py:60-88)
- [x] STA-154 A session holds at most 32 queued inputs; the next is refused `queue_full` (persistence/authority/vocabulary.py:28)
- [x] STA-155 Intents `queue`, `steer`, `redirect`; statuses `queued`, `started`, `unknown`, `terminal`; outcomes `completed`, `interrupted`, `rejected`, `failed`, `cancelled`, `steering`, `steered` (persistence/authority/admissions.py:66-93) (audit: steering and cancelled outcomes not asserted)
- [x] STA-156 Every write is fenced by the store epoch, every running turn by (epoch, session generation); a stale caller gets `stale_epoch`/`stale_generation` (persistence/authority/admissions.py:376-382)
- [x] STA-157 A person's Stop holds the queue durably; new input or Resume releases it unless something is `unknown` (persistence/authority/admissions.py:353,387-394)
- [x] STA-158 Steering hands a queued input to the running turn; delivered text settles `steered` or `interrupted`, undelivered text is requeued at its old position (persistence/authority/admissions.py:376-402) (audit: undelivered steer requeue position untested)
- [x] STA-159 After a restart, started admissions of a dead epoch become `unknown`; only an operator (or the chat owner) resolves them (persistence/authority/admissions.py:419-431)
- [x] STA-160 A retry within 7 days gets the byte-exact stored reply, even after the session is retired (tombstones) (persistence/authority/vocabulary.py:60) (audit: 7-day tombstone window untested)
- [x] STA-161 Cron runs are admitted as principal `cron-owner` with request ids `cron:<job>:<execution>` (persistence/authority/vocabulary.py:36-38)

### Runtime ownership, mutations, bindings
- [ ] STA-162 One process owns a store's runtime by epoch; session changes are receipted mutations: model, branch, reasoning, workspace, editor_mcp, edit_policy, compress, delete, reset, import, rewind, rename, archive, sidebar (persistence/authority/runtime.py:133-330)
- [x] STA-163 A model or reasoning pick made while a turn runs is stored and applied at the next turn boundary (persistence/authority/runtime.py:530-548)
- [x] STA-164 `delete` can refuse `session_pinned`; deletions owe plugins an `on_session_delete` event after commit (persistence/authority/runtime.py:220,484)
- [x] STA-165 Local session creation is a durable receipt freezing its launch policy (source, model, cwd, request); a retried create returns the stored one (persistence/authority/bindings.py:115-190, session_rules/local_create.py)
- [x] STA-166 API-server and bot-room session ids are bound durably with a generation; a spent generation is never reused (persistence/authority/bindings.py:225-270, persistence/authority/runtime.py:556-593)

### Locks, leases, handoffs
- [x] STA-167 Compression lock: table `compression_locks`, TTL 300 s, expired or dead-pid rows are reclaimed, holder refresh extends it (persistence/authority/coordination.py:509-522)
- [x] STA-168 Turn lease: table `session_turn_leases`, one per conversation (lineage root), TTL 300 s (floor 0.1 s), expired or dead-holder rows reclaimed, rows expired over 24 h swept (persistence/authority/coordination.py:80,523-535)
- [x] STA-169 Transcript writes carry the lease holder and are refused when another holder owns the conversation (persistence/conversation/messages.py:1183, persistence/sqlite/conversation/_store/messages_sql.py:47)
- [x] STA-170 A gateway hygiene-failure streak is counted per session key (persistence/authority/coordination.py:537-545)
- [x] STA-171 Session handoff: `handoff_state` pending → running → completed|failed, error cut to 500 chars; stale running rows are failed at startup (persistence/authority/coordination.py:263-290,547-570)

### Background delegation ledger
- [x] STA-172 Each background delegation is a durable row with owner pid/start time, state, delivery state `pending`/`delivered`/`dropped` and at most 8 delivery attempts (persistence/authority/coordination.py:83,331,504-640)
- [x] STA-173 A new dispatch is refused `delegation_capacity` at 1000 pending reports (persistence/authority/coordination.py:96)
- [x] STA-174 Delivery claims go stale after 300 s; completions older than 48 h are dropped instead of replayed; the orphan sweep waits 60 s idle (persistence/authority/coordination.py:85-89,594-603)
- [x] STA-175 Delivered rows are pruned after 7 days and at most 50 settled rows are kept (persistence/authority/coordination.py:91-93,578)
- [x] STA-176 Boot recovery marks delegations of dead owners `unknown`; dispatch is allowed from cli, tui, gui, tool and oneshot sessions (persistence/authority/coordination.py:100,590)
- [x] STA-177 Resumable subagents have states running, claimed, resumable, completed, stopped, superseded; limits `delegation.resumable_ttl_hours` and `delegation.max_resumable`; 2 automatic resume attempts; expired rows kept 7 days (persistence/authority/subagents.py:42-66,99) (hermes.store "resumable subagents enforce states, 2 auto-resume attempts, TTL, pin caps and 7-day expired retention"; app/ledger.blood writes every run of `delegate_task` there, with the limits of the settings: app "a subagent that took its program down with it is taken up twice, and then its chat hears that once", "a program that dies before it started what it took gives it back", "what a person ends stays ended, and what nobody wants to go on any more is told"; `action=continue` is AGT-241)

### Outbound delivery obligations
- [x] STA-178 A reply is recorded as an obligation before sending (`pending` → `attempting` → `delivered`|`failed`|`abandoned`) and recovered after a crash (persistence/authority/coordination.py:638-665)
- [x] STA-179 At most 3 attempts, abandoned after 24 h, delivered/abandoned pruned after 7 days, 500 rows kept (persistence/authority/coordination.py:122-128)
- [x] STA-180 A recovered reply after reconnect is prefixed "♻️ Recovered reply — the messaging platform reconnected after the original delivery failed, so this may be a duplicate:\n\n" (persistence/authority/coordination.py:131-133)
- [x] STA-181 A recovered reply after a rate limit is prefixed "♻️ Recovered reply — the messaging platform's rate limit refused the original, so part of it may already have arrived above:\n\n"; `flood_control:<seconds>` sets the earliest retry (default 60 s) (persistence/authority/coordination.py:134-140,164-200)
- [x] STA-182 A send refused `peer_must_write_first` waits for the peer to write again (persistence/authority/coordination.py:136-138,170)

### Worker executions and receipts
- [x] STA-183 Child worker processes are registered in `worker_executions`, adopted with a secret digest, and write through receipts keyed by sequence so retries are exactly-once (persistence/workers/executions.py:50-135,210)
- [x] STA-184 Child reservation is refused `delegation_depth_exceeded` or `delegation_capacity` (persistence/workers/executions.py:109)
- [x] STA-185 Receipt payloads are limited to 64 MiB, results to 376 MiB (persistence/workers/vocabulary.py:97-104)
- [x] STA-186 A detached worker whose liveness is inconclusive at boot is held and re-checked at 0, 1, 3, 7, 15, 30 s (persistence/workers/executions.py:130-160)
- [ ] STA-187 Managed workers perform session, transcript, usage, lease, compression and delegation writes only through receipted operations named `session.*`, `transcript.append`, `usage.*`, `compression.*`, `delegation.*`, `tool.dispatch`, `child.reserve` (persistence/workers/sessions.py:135, persistence/workers/compression.py:38, persistence/workers/delegations.py:168)

### Store interface and errors
- [x] STA-188 One door opens a store: writer, reader (never creates, migrates or repairs; bounded patience) and admin (read-only option; `AdminUnsupported` without physical admin) (persistence_assembly.py:283, persistence/AGENTS.md:16) (`hermes.store.open` for a writer and for a reader, `admin.blood` for the rest; tests `app connections reserve five seconds for competing writers and never create missing files`, `a writer tightens a database that others can read, a reader leaves it`, `repair checks a snapshot, refuses contention and preserves its pre-repair backup`)
- [x] STA-189 Failures at the boundary are typed (`NotFound`, `SessionRowMissing`, `Conflict`, contention, store-replaced, resume-too-large …); expected negative results are return values (persistence/core/errors.py:69-398) (`hermes.store.Error` and `Cause`; test `typed storage causes and extended codes take precedence over ambiguous messages`)
- [ ] STA-190 Every operation is scoped to a tenant, principal and profile home (persistence/core/context.py, hermes_scope.py:37-88) (open: a store belongs to one profile home and an admission to one principal; there is no tenant, which only a hosted server with many owners has)

### Gateway routing and peer state
- [x] STA-191 Each gateway chat maps (scope, session_key) to a stored entry (`gateway_routing.entry_json`); session keys look like `agent:<namespace>:…` and the namespace names the profile (persistence/sqlite/gateway/_routes.py:111-125, session_keys.py)
- [x] STA-192 A route is recovered by session key, else by the peer tuple (source, user, chat, thread); ended rows are reused only for recoverable end reasons or completed handoffs (persistence/sqlite/gateway/_routes.py:22,206-276)
- [x] STA-193 Orphaned history is adopted onto a new row only across a gap of at most 900 s (persistence/gateway/routing.py:53)
- [x] STA-194 A repaired route ends the old row `superseded_by_repair` (persistence/gateway/routing.py:50)
- [x] STA-195 Telegram DM topic mode has its own tables, version key `telegram_dm_topic_schema_version`, and lists up to 10 unlinked sessions (persistence/gateway/routing.py:59, persistence/conversation/sessions.py:1388)

### Hosted rooms (Group Chats)
- [x] STA-196 Rooms hold an ordered event log; actor kinds user (`message.user`), member (`message.member`), gateway (`member.unavailable`, `room.activity`, `room.assignment`, `room.continued`, `room.routed`, `room.stop_requested`, `turn.deferred|reassigned|cancelled|failed|settled|started|tools`), system (`authority.claimed|lost`, `room.context_set|created|disbanded|members_changed|renamed|workspace_set`); kinds match `^[a-z][a-z0-9_.-]*$` (session_rules/hosted_rooms.py:100-136)
- [x] STA-197 Protocol version 2; ids ≤128 chars, names ≤200, 128 members, event JSON ≤256 KiB, log page ≤500 events / 2 MiB, 256 active rooms (session_rules/hosted_rooms.py:100-120)
- [x] STA-198 Per room 50000 events / 256 MiB, per gateway 16 MiB of events, with 64 events / 1 MiB reserved for control events; disbanded rooms are tombstoned 90 days (512 kept) (session_rules/hosted_rooms.py:116-127)
- [x] STA-199 Attachments: 8 per message, 15 MB each, 25 MB per message, 512 MiB and 50000 per room, 2 GiB and 200000 per gateway; uncommitted uploads (100 MiB / 64 per room) expire after 1 h, classic ones after 7 days, disbanded rooms after 15 min (session_rules/hosted_attachments.py:16-35) (test: hermes.rooms "a message takes eight files, fifteen megabytes each and twenty-five together", "a room holds 512 MiB in 50000 files and a gateway 2 GiB in 200000, and what nobody sent or whose room ended goes"; the classic groups that a client ran do not exist here)
- [x] STA-200 Driver tasks: prompt ≤128 KiB, result JSON ≤256 KiB, 128 input events; 2048 terminal tasks retained for 30 days; statuses include queued, running, stopping, indeterminate, deferred, settled, failed, cancelled (session_rules/hosted_tasks.py:18-47, persistence/gateway/hosted_rooms.py:99-102)
- [x] STA-201 A driver holds a room lease of about 15 s with a process generation; only the holder settles tasks (persistence/sqlite/gateway/hosted_room_driver.py:67-104, _hosted_rooms_legacy_import.py:30)
- [x] STA-202 Remote replicas are limited to 256 rooms / 256 MiB; owed revocations are retried for 30 days (session_rules/hosted_rooms.py:362, persistence/gateway/hosted_rooms.py:109) (test: hermes.rooms "a home keeps at most 256 copies of rooms and 256 MiB of one, and gives a grant back for 30 days at most")
- [ ] STA-203 Work records can be shared with a peer under permission `work_records`: 128 tasks, 256 receipts, 128 KiB per record, store 4 MiB / 512 rows (session_rules/hosted_rooms.py:380-420) <!-- void: upstream keeps these records beside its room tasks and nothing reads, sends or grants them: `work_records` is named in no grant and no route -->

### Retention and cleanup
- [x] STA-204 `sessions.auto_prune` default false; `sessions.retention_days` 90; `sessions.min_interval_hours` 24; a negative retention skips pruning with a warning (hermes_cli/config_defaults.py:2180-2190, session_retention.py:199-217) (audit: 90-day retention, 24h interval and warning untested)
- [x] STA-205 `sessions.auto_archive` default false, `sessions.auto_archive_days` 3; archiving hides, never deletes, pinned exempt (hermes_cli/config_defaults.py:2190-2193, session_retention.py:158) (audit: 3-day archive threshold and config key untested)
- [x] STA-206 `sessions.vacuum_after_prune` true, `sessions.min_vacuum_interval_days` 30: VACUUM only after rows were freed, with no other holder and freelist ratio > 0.25 (hermes_cli/config_defaults.py:2196-2200, session_retention.py:270-305)
- [x] STA-207 Open, pinned or mid-turn sessions are never deleted; stale open rows of cli, cron, kanban, acp, api_server, subagent, tool, recovered older than the retention are closed `startup_orphan_reap` (session_retention.py:206, persistence/housekeeping/maintenance.py:77) (audit: startup_orphan_reap reason and 6 stale sources untested)
- [x] STA-208 Untitled empty open rows of cron, kanban, subagent, tool, recovered are deleted after 24 h; empty untitled `tui` ghost rows after 24 h (persistence/housekeeping/maintenance.py:58-74) (audit: 24h cutoff, titled guard and 4 sources untested)
- [x] STA-209 Run stamps are kept in state_meta `last_auto_archive`, `last_auto_prune`, `last_vacuum` (session_retention.py:164,230,272)
- [x] STA-210 Pruning or deleting removes `<id>.json`, `<id>.jsonl`, `session_<id>.json`, `request_dump_<id>_*.json` in the sessions directory (session_retention.py:63)
- [x] STA-211 Plugin hook `on_session_delete` receives `{session_id, reason: delete|prune|archive, profile, deleted_ids?, sessions_dir?}` (session_retention.py:3)
- [x] STA-212 Spilled tool results and pruned originals (`cache/spillover`, `cache/pruned`) no longer referenced are collected (session_retention.py, session_rules/media.py:51-52)
- [x] STA-213 Settled admissions release their payloads and media once nothing references them (persistence/sqlite/housekeeping/_settled_results.py:17) — `STA-213 a deleted chat gives back the files only it held…` and `a link in the place of a folder is not followed` (packages/store/media_tests.blood): files of a deleted chat go once no waiting message and no other chat names them

### Backup, doctor, repair, recovery, import/export
- [x] STA-214 Snapshots are WAL-safe online backups (10 s timeout); restore runs only under a maintenance reservation and never lowers the runtime epoch (persistence/sqlite/admin/_backup.py:651-734)
- [x] STA-215 Verification checks size, header magic and `integrity_check`, skipping the pragma above 2 GiB (persistence/sqlite/admin/_backup.py:36,314,699)
- [x] STA-216 Structural maintenance is refused while other processes hold the file, naming them; `--force` overrides where offered (persistence/core/admin.py:74-100)
- [x] STA-217 Doctor probes: opens cleanly, rolled-back write, FTS health, integrity, journal mode; skips the write probe on a live-held store over 1 GB: "state.db write-health probe skipped: store is held by a live writer and larger than 1 GB …" (persistence/sqlite/admin/_doctor.py:31-289, persistence/core/admin.py:21)
- [x] STA-218 Journal mode can be converted offline between `delete` and `wal` (persistence/sqlite/admin/_doctor.py:218)
- [x] STA-219 Schema repair works on a snapshot and copies success back, returning `{repaired, strategy, …}`, with a backup by default (persistence/sqlite/admin/_doctor.py:282, persistence/sqlite/_state/repair.py:1266) (`hermes sessions repair` runs `hermes.store.repair`; tests in packages/store/admin_tests.blood and app/session_repair_tests.blood, which also repairs a home whose `state.db` is destroyed)
- [x] STA-220 Offline recovery never opens the damaged source with SQLite, needs 256 MiB headroom, and writes a separate output file, salvaging rows by rowid ranges (persistence/sqlite/admin/_recovery.py:39-63,343,1189) (test `a damaged stretch of messages is left out and told, every other message is saved, the source stays as it was` in packages/ops/recover_tests.blood; and a run of the built program, `hermes sessions recover`, on a store with one broken page: 2992 of 3002 messages saved; test `sessions recover is reached through the program`)
- [ ] STA-221 Lost-and-found salvage can rebuild rows from the `sqlite3` CLI `.recover` output (persistence/sqlite/admin/_lost_and_found.py:31-66) (open: needs the `sqlite3` program of version 3.55 or newer on the machine; `hermes sessions recover` says that this way is not ported when the list of tables itself is gone)
- [x] STA-222 VACUUM, FTS index rebuild (restartable, store stays usable) and FTS storage optimisation are admin verbs with progress (persistence/sqlite/admin/_maintenance.py:228-870) (tests `STA-222 the search index is made anew in steps that are told, and a stopped run is finished` (packages/cli) and `a chunked full-text rebuild reports progress while search stays usable` (packages/store): `hermes sessions optimize` says how far it is, other programs write between two steps, and `optimize-storage` finishes a run that was stopped)
- [x] STA-223 Profile repair finds and moves sessions filed under the wrong profile and rekeys `agent:main:` rows (persistence/sqlite/admin/profile_repair.py:179-541) (tests in packages/store/profile_repair_tests.blood and packages/ops/profile_repair_tests.blood)
- [x] STA-224 Session export/import: import limits 500 sessions, 10000 messages per session, 50000 total, 5 MiB per session, 25 MiB total (persistence/housekeeping/maintenance.py:87-91, session_rules/imports.py)
- [x] STA-225 Clients watch the session list through state_meta `sessions_list_revision`, bumped once per committed change to listed fields; a change journal keeps 4096 rows (persistence/housekeeping/maintenance.py:94-109)
- [x] STA-226 Opening a store written by a newer build is refused or allowed by the declared compatibility facts (schema_version, writer, epoch) (session_rules/state_compat.py, persistence/sqlite/admin/_backup.py:800)

### First-run onboarding and session-adjacent rules
- [x] STA-227 Onboarding is a stored run (`model_config.onboarding_run`) advanced by events; card timeout 300 s (session_rules/onboarding_flow.py:19, persistence/conversation/sessions.py:183,1038) <!-- hermes.onboarding · persist onboarding and build catalog gates -->
- [x] STA-228 The first-task catalog limits what the model may offer on the build card (session_rules/onboarding_first_tasks.py:265) <!-- hermes.onboarding · persist onboarding and build catalog gates -->
- [x] STA-229 Goal/heartbeat/loop state moves with a session across compression; defaults: 250 max turns, gate timeout 300 s, 3 gate retries, 100 max ticks (session_rules/automation.py:14,30-31,197) <!-- hermes.onboarding · compression preserves opaque state and previews shorten leading references -->
- [x] STA-230 File references `@file:`, `@folder:`, `@image:`, `@line:` are shown as short labels in chat previews (session_rules/reference_labels.py:12) <!-- hermes.onboarding · compression preserves opaque state and previews shorten leading references -->

### Files and atomic writes
- [x] STA-231 State files are written to a temp file beside the target, fsynced, atomically renamed, and the directory fsynced; a symlinked target stays a symlink (utils/files.py:249-343,442-525)
- [ ] STA-232 An existing file keeps its mode and owner across a rewrite (utils/files.py:122-180) (open: the mode is kept and tested; Blood's standard library can neither read nor set the owner of a file)
- [x] STA-233 Cross-device and bind-mount renames (EXDEV, EBUSY) fall back to copy; contended Windows replaces retry 4 times (20–100 ms) then rewrite in place (utils/files.py:182-248) — test `a file that is mounted on its own is rewritten where it is, and any other refusal leaves it whole` · port: no Windows
- [x] STA-234 Create-if-absent never overwrites an existing file (utils/files.py:358-386, utils/atomic_rename.py:30-89)
- [x] STA-235 Files discovered by name in user trees are refused when not regular files (FIFO, socket, device) (utils/files.py:59-80)
- [x] STA-236 File caches key on (mtime_ns, size, inode, ctime_ns), digesting contents while the mtime is younger than 2 s (utils/files.py:31-121)
- [x] STA-237 JSON writes use indent 2 by default and survive surrogate-escaped strings; unreadable or non-object JSON reads as `{}` (utils/files.py:526-571)
- [x] STA-238 A group- or world-readable credential file triggers a warning (utils/files.py:572-591)
- [x] STA-239 Dotted-key set/unset on YAML preserves comments, order and quoting, force-quotes YAML 1.1 ambiguous strings, and writes only text proven to read back identically (utils/files.py:605-1018)
- [x] STA-240 Spill and cache files are created exclusively without following symlinks (0700 dirs, 0600 files); shared-temp dirs must be owned by the user (utils/spill_safety.py:27-96) — test `a spill file never goes through a planted link` · port: std names no owner, so a folder that is open to others and cannot be closed counts as somebody else's
- [x] STA-241 Path checks reject `..` escapes, resolved paths outside the root, and control or line-separator characters (utils/path_safety.py:8-30, utils/path_containment.py:7-27)

### URL safety (SSRF)
- [x] STA-242 Cloud metadata hosts and addresses are always blocked: `metadata.google.internal`, `metadata.goog`, 169.254.169.254, 169.254.170.2, 169.254.169.253, 100.100.100.200, `fd00:ec2::254`, all of 169.254.0.0/16, including IPv4-mapped forms (utils/url_safety.py:75-92) (hermes.net tests “metadata stays blocked even with private access” and “public mapped addresses use their IPv4 verdict and only eight candidates leave the guard”)
- [x] STA-243 Private, loopback, link-local, reserved, multicast, unspecified, CGNAT 100.64.0.0/10 and special-use IPv6 addresses are blocked, judging mapped addresses by their IPv4 (utils/url_safety.py:100-137,484-492) (hermes.net tests “metadata stays blocked even with private access” and “public mapped addresses use their IPv4 verdict and only eight candidates leave the guard”)
- [x] STA-244 `security.allow_private_urls: true` (or `HERMES_ALLOW_PRIVATE_URLS`, legacy `browser.allow_private_urls`, a managed pin first) disables private-range blocking only; it is resolved per profile under multiplexing (utils/url_safety.py:149-224) (hermes.net tests “private access is resolved afresh for each profile” and “profile private URL preference yields to explicit environment and managed values”)
- [x] STA-245 `security.fake_ip_ranges` (default empty) lists proxy fake-ip blocks that may be dialed; loopback and RFC1918 cannot be declared (utils/url_safety.py:138-147,232-272,471) (hermes.net test “profile proxy ranges never include private networks and QQ only trusts HTTPS”)
- [x] STA-246 `https://multimedia.nt.qq.com.cn` may resolve to private space (utils/url_safety.py:95,539) (hermes.net test “profile proxy ranges never include private networks and QQ only trusts HTTPS”)
- [x] STA-247 Every DNS answer is checked and failure to resolve is not fetched (distinct verdict from blocked) (utils/url_safety.py:554-628) (hermes.net test “mixed DNS blocks the entire destination including late answers”)
- [x] STA-248 Connections re-validate at connect time and dial the vetted IP with the original Host/SNI (at most 8 candidates); redirects are re-checked (utils/url_safety.py:96,634-796,869) (hermes.net tests “reactor checks DNS again after preflight and refuses a mapped loopback before connect” and “redirect to metadata refused with original Host and default User-Agent”)
- [x] STA-249 URLs a parser could read two ways (backslashes, ambiguous authority, bad host labels, bad `xn--`) are refused; hosts are IDNA-normalised with Unicode dots (utils/url_safety.py:283-385) (hermes.net test “canonical URL and origin”)
- [x] STA-250 Non-ASCII URLs are percent/IDNA-encoded before request (utils/url_safety.py:42-74) (hermes.net test “canonical URL and origin”)
- [x] STA-251 Default User-Agent is `Mozilla/5.0 (compatible; HermesAgent/1.0)` (utils/url_safety.py:797-808) (hermes.net test “redirect to metadata refused with original Host and default User-Agent”)
- [x] STA-252 Provider base URLs are compared by exact host or origin (scheme, host, port); subdomain match only for dot-suffixes (utils/urls.py:6-70) (hermes.net test “origin comparison ignores paths but keeps scheme, host and effective port”)

### Env, booleans, text
- [x] STA-253 Truthy strings are 1, true, yes, on; falsy are 0, false, no, off; unknown values keep the default (utils/env.py:8-24, utils/booleans.py:8-37)
- [x] STA-254 Proxy env vars are normalised (`socks://` → `socks5://`, bare `host:port` gets a scheme) and IPv6 `NO_PROXY` entries rewritten (utils/env.py:43-121) — tests `NO_PROXY is read like upstream's`, `how a proxy is written down`, `the system's proxy is the first variable that is set, and one nobody can read is an error` · port: read in the right form where it is used; programs we start get the variables as they are
- [x] STA-255 Subprocess output has ANSI sequences stripped before reaching the model; stored text echoed to a terminal keeps only newlines and tabs; model text keeps SGR colour only (utils/text.py:8-118) (test `an answer colours a terminal but never clears or retitles it, and a pipe gets it unchanged` (packages/cli))
- [x] STA-256 Unicode TAG characters are removed from untrusted tool output (valid emoji tag sequences kept); MCP metadata also loses bidi controls (utils/text.py:119-156) — `letters nobody sees are taken out of what a tool says, and a flag made of them stays` (packages/agent); everything an MCP server sends goes through it too, `packages/mcp/text_tests.blood`
- [x] STA-257 JSON Schema `multipleOf` is judged on written decimals (utils/json_schema.py:9-28) — `a decimal step is judged on the written decimals` (answers of subagents and plugins), `a decimal step is judged on the decimals as written` (arguments of a tool)
- [ ] STA-258 Pollers skip unchanged files that had no work, rechecking after 60 s (utils/unchanged_empty.py:12-50) (open: nothing polls files this way)

### Platform facts and app resolution
- [ ] STA-259 Machine facts (OS, architecture, container, Termux, GPU adapters, CUDA driver, filesystems, product summary) are detected once per process without reading env except container/Termux checks (hermes_platform/host/facts.py:29, hermes_platform/host/runtime.py:9, hermes_platform/AGENTS.md:8) (open: nothing collects them in one place. Each part looks at what it needs when it needs it: packages/local the memory and the GPU, packages/voice and packages/terminal the container and Termux)
- [ ] STA-260 Tool and plugin requirements are declared (platform, binaries, apps) and availability is reported from that declaration (hermes_platform/declaration.py:30, hermes_platform/resolver/availability.py:63) (open: nothing here would ask. Only `requires_apps` of a skill and the declared application of an MCP catalog entry read it; no entry of ours declares one, and a skill that wants an application stays hidden, EXT-213)
- [ ] STA-261 git is located per platform; on macOS `/usr/bin/xcode-select -p` is probed with 2 s bound (success cached, failure re-tried after 5 s) (hermes_platform/resolver/git.py:7) (open: git is taken from PATH. It matters on a Mac without the command line tools only, where the first `git` opens a window of Apple; no Mac was there to try it on)
- [ ] STA-262 Installed apps, Windows Store packages and known folders are resolved through one resolver (hermes_platform/resolver/app.py:42, windows_package.py, known_dirs.py) (open: as STA-260)

### Cron: schedules
- [x] STA-263 A duration (`30m`, `2h`, `1d`, `hour`; units m/min/mins/minute(s), h/hr(s)/hour(s), d/day(s)) or `every <duration>` is a recurring interval, shown `every <N>m` (cron/jobs.py:678-710,787,847-860)
- [x] STA-264 `every monday 9am`, `weekdays at 9am`, `every day at 14:00`, `every monday, wednesday at noon` compile to 5-field cron; day words sunday…saturday (and abbreviations), day/daily/everyday, weekday(s)=1-5, weekend(s)=0,6; times `9am`, `9:30am`, `14:00`, bare hour, noon, midday, midnight (cron/jobs.py:693-771,802-816)
- [x] STA-265 Five or more fields of `[A-Za-z0-9*-,/]` are a cron expression (names like MON-FRI allowed), validated; error "Invalid cron expression '…': …" (cron/jobs.py:774-784,818-822)
- [x] STA-266 An ISO date/timestamp is a one-shot; without an offset it is read in the job's timezone, else the profile's; shown `once at YYYY-MM-DD HH:MM` (cron/jobs.py:824-841)
- [x] STA-267 `in 30m` is a one-shot measured in elapsed time across DST, shown `once in 30m` (cron/jobs.py:843-855)
- [x] STA-268 Any other text fails with "Invalid schedule '…'. Use:" plus the five accepted forms (cron/jobs.py:861-867)
- [x] STA-269 `repeat` accepts an integer or forever/infinite/inf/none (unlimited) and once/one/1x; ≤0 is unlimited; one-shots default to 1; else "Invalid repeat value …: use an integer, 'forever', or 'once'." (cron/jobs.py:649-675,1845-1846)

### Cron: job store and lifecycle
- [x] STA-270 Jobs live in `<home>/cron/jobs.json` as `{"jobs":[…],"updated_at":…}`, indent 2, UTF-8, mode 0600, written atomically under a lock; a BOM is accepted and invalid control characters are tolerated on read (cron/jobs.py:1384-1394,1575-1640)
- [x] STA-271 A write never drops jobs another writer added unless they were removed on purpose (cron/jobs.py:1526-1600)
- [x] STA-272 An unreadable store fails with "Failed to read cron database: …" / "Cron database corrupted and unrepairable: …" (cron/jobs.py:1396-1415)
- [x] STA-273 Writers serialise on `cron/.jobs.lock` with 30 s timeout plus a per-job fire lock (cron/jobs.py:115,258-413)
- [x] STA-274 New job id is 12 hex characters; default name is the first 50 characters of the prompt, first skill or script (cron/jobs.py:1848,1867-1873)
- [x] STA-275 A job needs a prompt, a script or a skill; `no_agent` needs a script; `monitor_script` and `monitor_url` are exclusive and incompatible with `no_agent` (cron/jobs.py:1862-1866, cron/jobs_invariants.py)
- [x] STA-276 `deliver` defaults to `origin` when created from a chat, else `local` (cron/jobs.py:1847)
- [x] STA-277 `paused` with `paused_reason` creates a job that does not run; default reason "Created paused; awaiting operator approval." (cron/jobs.py:1842,1908-1910)
- [x] STA-278 `id`, `paused_draft`, `owner_plugin` cannot be updated: "Cron job field(s) cannot be updated: …" (cron/jobs.py:432,2109-2111)
- [x] STA-279 `workdir` must be an absolute existing directory: "Cron workdir does not exist: …" / "Cron workdir is not a directory: …" (cron/jobs.py:1681-1700)
- [x] STA-280 Jobs are addressed by id, else case-insensitive name; an ambiguous name is an error (cron/jobs.py:1935-1962)
- [x] STA-281 A completed job is retired in place (kept for listing); completed one-shots are removed after 7 days (cron/jobs.py:1670,2835)
- [x] STA-282 A finished job records last_run_at, last_status, last_error, last_delivery_error, failure_streak and bumps repeat.completed (cron/jobs.py:2413-2597)
- [x] STA-283 Stored error text is redacted and length-bounded before it is persisted (cron/jobs_error_text.py:12)
- [x] STA-284 Output of every run is saved to `<home>/cron/output/<job id>/<YYYY-MM-DD_HH-MM-SS>.md`, keeping the newest `cron.output_retention` (50) (cron/jobs.py:3349-3390)
- [x] STA-285 Ids that would escape the output directory are refused: "Invalid cron job id for output path: …" (cron/jobs.py:435-445)
- [x] STA-286 Creating a job that would restart or stop the gateway itself is refused (cron/lifecycle_guard.py:1731)
- [x] STA-287 Prompts are scanned: "Blocked: prompt matches threat pattern '…'. Cron prompts must not …" and "Blocked: prompt contains invisible unicode U+XXXX (possible injection)." (cron/prompt_scan.py:30-135)
- [x] STA-288 An unwritable store (ENOSPC, EROFS, EACCES) puts cron in a degraded state, probed every 60 s, and reported (cron/store_health.py:27) — tests `STA-288 store health probes writability, throttles re-probes to 60s and reports degraded state`, `STA-288 status and list report a store that takes no writes`, `packages/cron/notices_tests.blood`; compared with upstream on a folder without write permission

### Cron: firing
- [x] STA-289 The ticker runs every 60 s inside the gateway, one tick per home under `cron/.tick.lock`, and writes `cron/ticker_heartbeat` (`<epoch> <pid>`), `cron/ticker_last_success` and a last-error marker (cron/jobs.py:102,1280-1380, cron/scheduler.py:1294)
- [x] STA-290 A recurring job's `next_run_at` advances before it is dispatched (at most once across crashes); a slot lost to a dead owner is restored once (cron/jobs.py:2703-2750, cron/occurrences.py)
- [x] STA-291 A run is late-but-run within grace (half the period, clamped 120 s–2 h; `grace_minutes` overrides, floor 120 s); beyond it one catch-up runs and missed slots are skipped (cron/jobs.py:948-989)
- [x] STA-292 Per job `catch_up`, then `grace_minutes`, then `cron.catch_up_missed` (default true) decide catch-up; one-shots get 120 s unless `catch_up` (cron/jobs.py:117, cron/missed_runs.py)
- [x] STA-293 Listings label dispatch `on_time`, `late` (over 300 s) or `catch_up` (cron/jobs.py:971-989)
- [x] STA-294 `jitter_seconds` (0–3600) delays each cron slot by a fixed amount; `grace_minutes` is 0–1440 (cron/jobs_time.py:35-39)
- [x] STA-295 `timezone` pins a job's wall clock to an IANA zone (cron/jobs_time.py:60)
- [x] STA-296 One-shots are claimed (`run_claim`) before running; claim TTL follows `HERMES_CRON_TIMEOUT` (default 1800 s) and is heartbeated every 60 s (cron/jobs.py:213-233,2598-2700, cron/scheduler.py:1374)
- [x] STA-297 A fire claim has TTL 300 s with 60 s skew and is fenced per job; a result from a lost claim is discarded visibly (cron/constants.py:9-17, cron/fire_claim_loss.py)
- [x] STA-298 A manual run is an extra fire that leaves the schedule's next slot in place (cron/extra_fire.py:60)
- [x] STA-299 Runs are parallel up to `cron.max_parallel_jobs` or `HERMES_CRON_MAX_PARALLEL` (default unbounded; 1 = serial); a job still running is not started twice (cron/scheduler.py:4014-4025)
- [x] STA-300 An agent run is stopped after 600 s without activity (`HERMES_CRON_TIMEOUT`, 0 = unlimited) (cron/jobs.py:218-233, cron/scheduler_liveness.py)
- [x] STA-301 A multiplexing gateway ticks every served profile's store; only one process owns the tick for a home (cron/scheduler_provider.py:651, cron/scheduler_ownership.py:38) — run: one gateway with the profiles `default` and `work`, each with a due script job; both ran once, and `cron status` of `work` sees the ticker. Test `two processes ticking at once run a due job once` · port: each profile has a ticker of its own inside the one gateway, so a broken store stops no other
- [x] STA-302 A headless tick (`hermes cron tick`) refuses agent jobs without a live gateway (or `HERMES_TUI_GATEWAY_URL`) and stamps `last_fire_error` (cron/scheduler_gateway_gate.py:36) — test `STA-302 headless tick refuses agent jobs without a gateway while running script jobs`; `hermes cron tick` compared with upstream
- [x] STA-303 A gateway drain holds dispatch without losing one-shot grace, at most 1800 s (cron/dispatch_hold.py:27-29)
- [x] STA-304 A quota answer with a retry-after parks the job until the window reopens (cron/quota_hold.py:29)
- [x] STA-305 Fires that provably ran no tool because the model was unreachable are retried after 300, 900, 1800 s (storage busy: 60, 300 s), silently; `cron.retry_unreachable: false` disables (cron/unreachable_retry.py:44-80) — test `STA-305 storage_busy retries at 60s and 300s and cron.retry_unreachable false disables retries`, `an unreachable provider is tried again before anybody is told`
- [x] STA-306 Preflight (`cron.preflight`, default true) blocks a run with a broken provider key, delivery target or skill and alerts once (cron/scheduler_preflight.py:31)
- [x] STA-307 A running job can be cancelled; its schedule is untouched (cron/cancellation.py:35)
- [ ] STA-308 Executions can be isolated in an external worker that survives gateway restarts; `cron.require_restart_safe_scope` (cron/scheduler_authority.py, cron/scheduler.py:3425-3480) (open: a job runs inside the gateway or the `hermes cron` that started it and ends with it, STA-334; its run is then closed as cut short and the chat hears so)

### Cron: prompt, scripts, monitor, notepad
- [x] STA-309 Cron runs are fresh sessions; the final response is what is delivered; `skills` are loaded before the prompt in order (cron/scheduler_prompt.py:29)
- [x] STA-310 `context_from` prepends the latest output of the named jobs; `continuity` includes the job's own previous output (cron/scheduler_prompt.py:204-260, tools/cronjob_tools.py:1350-1370)
- [x] STA-311 Scripts must resolve inside `<home>/scripts`: "Blocked: script path resolves outside the scripts directory (…)"; NUL or invalid paths are blocked (cron/scheduler_script.py:347-390)
- [x] STA-312 `.sh`/`.bash` run with bash, `.py` with Python or the job's `interpreter` (absolute or `~`, a python executable); shebangs are ignored (cron/scheduler_script.py:400-445)
- [x] STA-313 Script timeout 3600 s (`cron.script_timeout_seconds`, `HERMES_CRON_SCRIPT_TIMEOUT`); the whole process tree is killed (cron/scheduler.py:1371, cron/scheduler_script.py)
- [x] STA-314 Script stdout is injected into the prompt, or with `no_agent` delivered verbatim; empty stdout sends nothing (cron/scheduler_pregate.py, tools/cronjob_tools.py:1345)
- [x] STA-315 Monitor mode hashes the source's exact output; unchanged = no agent run; changed injects a "MONITOR CHANGE DETECTED" diff (diff ≤4000, output ≤8000 chars when over the tool-result limit); source failure is an error and keeps the old hash; URL timeout 30 s (cron/monitor.py:1-35)
- [x] STA-316 Each job has a durable key/value notepad in `cron/notepad.db` (cron/notepad.py:50)

### Cron: delivery and failures
- [ ] STA-317 `deliver` tokens: `local`, `origin`, a platform name (home channel), `platform:chat[:thread]`, comma lists, `all`, `bot-chat[@profile]`, `room:<room_id>[@<profile>]`, `inbox`; `origin` without an origin falls back to a home channel (cron/scheduler_delivery.py:650-740, cron/inbox.py, cron/scheduler_delivery_room.py) (open: `bot-chat` and `room:`, which `cronjob_manage` and `hermes cron create` and `edit` refuse. The Bot Chat and hosted rooms are there, but no job writes into them: `Courier` has no way in, and `GatewayMail` and `ApartMail` refuse both. All others: `deliver names chats`; `inbox`: `a job files into the Inbox when asked, and by itself when a chat of the app makes it, but never what only a script prints`, `a turn gets the job's model, folder and toolsets` and `a job's newest conversation is filed at its end, unread until it is read, and a chat somebody goes on with is no news`. Jobs made over the HTTP API or the dashboard are not checked, as upstream; a target nobody serves fails at the delivery)
- [x] STA-318 A response that is, or starts or ends with a line of, `[SILENT]`, `SILENT`, `NO_REPLY` or `NO REPLY` is not delivered; the same words mid-sentence are (cron/scheduler.py:553-568)
- [x] STA-319 Delivered output is wrapped "Cronjob Response: <name>\n(job_id: <id>)\n-------------\n\n…\n\nTo stop or manage this job, send me a new message (e.g. \"stop reminder <name>\")." unless `cron.wrap_response` or the job says otherwise (cron/scheduler_delivery.py:1860-1872)
- [x] STA-320 `failure_deliver` redirects failure notices (`local` suppresses them) (cron/scheduler.py, tools/cronjob_tools.py:1325)
- [x] STA-321 Failure notices are one plain-language line by error class (cron/scheduler_failure_copy.py:17)
- [x] STA-322 Output goes through the live adapter first (confirm 60 s), else an out-of-process send (`cron.standalone_send_timeout_seconds` 60; media 300 s); unconfirmed sends are recorded in `last_delivery_unverified` (cron/scheduler_delivery.py:757-775,1333, cron/scheduler_delivery_standalone.py) (sent once over the connected channel; a chat that gives no proof is kept in `last_delivery_unverified`, test `a refused result is told about elsewhere and written back to the job`. Without a gateway each message goes out through a `hermes send` of its own with both time limits, and one that may have arrived is not sent again: app test `without a gateway a message goes out through a sender of its own, once, and in time`. Deviations: the live channel is waited for as long as its own requests last, not 60 s; IRC and chats behind a relay need the gateway, their messages wait for it)
- [ ] STA-323 Agent-run deliveries are queued durably per profile and their outcome written back to the run (waiting 300 s by default) (cron/delivery_queue.py:37, cron/delivery_outcome.py) (open: queued and settled; nothing waits 300 s because only the external worker of STA-308 would)
- [x] STA-324 `attach_to_session` (or `cron.mirror_delivery`, default false) makes a delivery replyable by mirroring it into the chat's transcript (cron/scheduler_delivery.py:113) — tests `a result is wrapped, marked and mirrored as the job says`, `a mirrored delivery lands in the chat's conversation, and nowhere when there is none`
- [x] STA-325 `cron.delivery.notify` (default true) marks sends as final so the platform notifies (cron/scheduler_delivery.py:1108)
- [x] STA-326 Every attempt is a row in `cron/executions.db` with status claimed, running, completed, failed, unknown, cancelled or missed; dead owners' rows become `unknown` (cron/executions.py:34-60)
- [x] STA-327 Failures group into incidents by (job, normalized error) through detected → alerted → resolved/closed; repeats are withheld for `cron.failure_repeat_alert_hours` (6); classes rate_limit, timeout, auth, delivery, config, script, agent (cron/incidents.py, cron/scheduler.py:328-370)

### Cron: commands, tool, suggestions
- [x] STA-328 `hermes cron list [--all]` and `create|add <schedule> [prompt]` with `--name --deliver --failure-deliver --repeat --skill --script --monitor-script --monitor-url --workdir --model --pin --provider --reasoning-effort --interpreter --timezone --grace-minutes --jitter-seconds --paused --paused-reason` (hermes_cli/subcommands/cron.py:45-137) — tests `cron create, list, edit, pause, resume and remove say what upstream says`, `STA-330 create, edit, pause, resume, cancel and remove answer as upstream words it`; 55 commands compared with upstream
- [x] STA-329 `hermes cron edit` adds `--schedule --prompt --add-skill --remove-skill --clear-skills --agent --no-agent --no-continuity --unpin` (hermes_cli/subcommands/cron.py:138-208) — tests `cron create, list, edit, pause, resume and remove say what upstream says`, `STA-330 create, edit, pause, resume, cancel and remove answer as upstream words it`; compared with upstream
- [x] STA-330 `hermes cron pause|resume [--at ISO|--run-now]|run|cancel [--reason]|remove|rm|delete <job>` (hermes_cli/subcommands/cron.py:209-245) — tests `STA-330 cron run runs the job now and says how it went`, `STA-330 create, edit, pause, resume, cancel and remove answer as upstream words it`; compared with upstream
- [x] STA-331 `hermes cron status`, `runs|history [job] [--limit 20, max 500]`, `incidents [list|ack] [id] [--state …]`, `doctor`, `tick` (hermes_cli/subcommands/cron.py:245-264) — tests `STA-331 status, list and doctor say nothing fires when no scheduler serves the home`, `STA-331 doctor and list name what went wrong with the last run`, `cron runs, incidents and notepad show what is recorded`; compared with upstream
- [x] STA-332 Model tool `cronjob_manage` with `action` create|list|update|pause|resume|remove|run|cancel and properties job_id, pinned, prompt, schedule, name, repeat, deliver, failure_deliver, skills, catch_up, wrap_response (on|off|inherit), script, monitor, no_agent, context_from, continuity, enabled_toolsets, workdir, timezone, jitter_seconds, attach_to_session, paused, paused_reason; only `action` required (tools/cronjob_tools.py:1268-1386)
- [x] STA-333 The model cannot choose a job's model; `pinned` locks the current main model (tools/cronjob_tools.py:794, cron/jobs_model_pin.py)
- [ ] STA-334 Config `cron.`: catch_up_missed, allow_agent_scheduling (false), proactive (true), preflight, model, model_provider, provider, chronos.{portal_url,callback_url,expected_audience,nas_jwks_url}, wrap_response, delivery.notify, mirror_delivery, max_parallel_jobs, output_retention, script_timeout_seconds, session_db_timeout_seconds (10), media_send_timeout_seconds, require_restart_safe_scope, failure_repeat_alert_hours (hermes_cli/config_defaults.py:1704) (open: Chronos, which needs an account with Nous Research, D32, and `require_restart_safe_scope`, since jobs run inside the gateway: a scope belongs to a process, and there is none to put into one. Upstream's default, to go on without a scope, is what happens here; with the setting on, upstream refuses every job on a host without scopes, and here that would be every job everywhere. `standalone_send_timeout_seconds` and `media_send_timeout_seconds` are read, STA-322. `session_db_timeout_seconds` has nothing to limit: every opening of a database here has a limit)
- [x] STA-335 Env: `HERMES_CRON_TIMEOUT`, `HERMES_CRON_SCRIPT_TIMEOUT`, `HERMES_CRON_MAX_PARALLEL`, `HERMES_CRON_INFLIGHT_MAX_MINUTES`, `HERMES_CRON_SESSION`, `HERMES_CRON_MEDIA_SEND_TIMEOUT`, `HERMES_CRON_SESSION_DB_TIMEOUT`, `HERMES_CRON_DRAIN_TIMEOUT`, `HERMES_CRON_AUTO_DELIVER_{PLATFORM,CHAT_ID,THREAD_ID}` are set or read per run (cron/scheduler.py:850-865,4014, cron/env_settings.py) (`HERMES_CRON_TIMEOUT`, `_SCRIPT_TIMEOUT`, `_MAX_PARALLEL`, `_DRAIN_TIMEOUT` and `_MEDIA_SEND_TIMEOUT` are read. The commands of a run are told `HERMES_CRON_SESSION` and `HERMES_CRON_AUTO_DELIVER_*`: `a run names its chat to its commands and to the jobs it makes`; a job's own script gets `HERMES_CRON_SCRIPT` only, as upstream. `_INFLIGHT_MAX_MINUTES` and `_SESSION_DB_TIMEOUT` have nothing to do here: a claim lives by its heartbeat, and every opening of a database has a limit)
- [x] STA-336 Suggested jobs are offered for one-tap accept; sources catalog, blueprint, usage, integration; at most 5 pending; states pending, accepted, dismissed (cron/suggestions.py:35-50) — tests `STA-336 /suggestions seeds the starters, then accepts, dismisses and clears`, `blueprint and suggestions in a chat answer there, and a bare blueprint becomes the next turn`
- [x] STA-337 Catalog blueprints: morning-brief, important-mail, weekly-review, workday-start, custom-reminder, evening-winddown, news-digest, bill-renewal-watch, price-watch, competitor-watch, habit-checkin, hydration-move, meal-plan, learn-daily, gratitude-journal, on-this-day, with typed slots rendered by every surface (cron/blueprint_catalog.py:110-560) — tests `STA-337 /blueprint lists, finds, seeds and schedules as upstream words it`, `blueprint and suggestions in a chat answer there, and a bare blueprint becomes the next turn`, `packages/dashboard/cron_tests.blood`
- [x] STA-338 Skills and plugins can contribute blueprints (cron/skill_blueprints.py:47, cron/blueprint_plugins.py:33) (skills: `STA-338 a skill that was just installed suggests its schedule once, and one that was there says nothing`; plugins: EXT-332)
- [ ] STA-339 After a finished task the CLI, TUI and desktop may offer to repeat it on a schedule (8 s budget) (cron/routine_offer.py:30-31) <!-- void: upstream offers it only in an experiment group of its shared metrics (D11); without them nothing is ever offered -->
- [x] STA-340 Plugins can schedule a named job and read a job's delivery target and current execution id (cron/plugin_api.py:31, cron/execution_identity.py:42) (over the pipe of a plugin: `cron_ensure_named_job`, `cron_delivery_platforms`, `current_cron_execution`; tests in packages/cron/extras_tests.blood and packages/plugins/host_tests.blood. A chat command of a plugin gets "not available here")
- [x] STA-341 Bundled classifier: urgent items are emitted, others dropped (run by jobs as a script) (cron/scripts/classify_items.py:25) (`hermes cron classify`, also behind `-p <profile>`; tests in packages/cron/extras_tests.blood and app/features_cron.blood)

### Kanban: boards, storage, task model
- [x] STA-342 The board home is `HERMES_KANBAN_HOME`, else the default Hermes root (shared by all profiles) (hermes_cli/kanban_db.py:403-413)
- [x] STA-343 Board `default` uses `<root>/kanban.db`, `<root>/kanban/{workspaces,attachments,logs}`; other boards live under `<root>/kanban/boards/<slug>/`; `HERMES_KANBAN_DB`, `HERMES_KANBAN_WORKSPACES_ROOT`, `HERMES_KANBAN_ATTACHMENTS_ROOT` pin paths (hermes_cli/kanban_db.py:414-424,550-598)
- [x] STA-344 Board slugs match `^[a-z0-9][a-z0-9\-_]{0,63}$`: "invalid board slug '…': must be 1-64 chars, lowercase alphanumerics / hyphens / underscores, not starting with '-' or '_'" (hermes_cli/kanban_db.py:376-389)
- [x] STA-345 Current board: per-call override, `HERMES_KANBAN_BOARD`, the `<root>/kanban/current` file, else default; missing, malformed or archived boards fall through (hermes_cli/kanban_db.py:420-460)
- [x] STA-346 Board metadata is `board.json` (name, description, icon, color, default workdir, dispatch settings, archived) (hermes_cli/kanban_db_boards.py:1, hermes_cli/kanban_boards.py:16)
- [x] STA-347 Task ids are `t_` + 8 hex characters; `idempotency_key` deduplicates creation (hermes_cli/kanban_db.py:995-998)
- [x] STA-348 Statuses triage, todo, scheduled, ready, running, blocked, review, done, plus archived; manual moves follow the workflow table (triage→todo|ready; todo→triage|scheduled|ready; scheduled→triage|todo|ready; ready→triage|todo|scheduled|blocked|review|done; running→triage|todo|scheduled|ready|blocked|review|done; blocked→triage|todo|scheduled|ready|done; review→triage|todo|ready|done; any→archived) (hermes_cli/kanban_workflow.py:114-142)
- [x] STA-349 Workspace kinds scratch, worktree, dir; scratch is deleted after completion, worktrees are created with git (hermes_cli/kanban_db.py:120, hermes_cli/kanban_db_workspace.py)
- [x] STA-350 Block kinds dependency, needs_input, capability, transient; repeated block/unblock beyond 2 escalates (hermes_cli/kanban_constants.py:17, hermes_cli/kanban_db.py:119)
- [x] STA-351 New tasks may start `running` or `blocked` (hermes_cli/kanban_constants.py:14)
- [x] STA-352 A child is not ready until its parents are done (hermes_cli/kanban_db.py:1986, hermes_cli/kanban_db_graph.py:10)
- [x] STA-353 Attachments are limited to 25 MiB from dashboard, tools and CLI alike (hermes_cli/kanban_db.py:140)
- [x] STA-354 Task events include commented, edited, linked, unlinked, attached, blocked, unblocked, scheduled, spawned, worker_registered, claim_rejected, reclaimed, reclaim_deferred, stale, timed_out, gave_up, review_requested, promoted_manual, reprioritized, reconciled, respawn_guarded, skipped_nonspawnable, pr_acceptance, archived (hermes_cli/kanban_db.py:1796)
- [x] STA-355 Sort orders created, created-desc, priority, priority-desc, status, assignee, title, updated, completed-desc (hermes_cli/kanban_constants.py:29-40)
- [x] STA-356 A board opened with corruption is backed up (10 kept); busy timeout 120 s (`HERMES_KANBAN_BUSY_TIMEOUT_MS`), 5 jittered busy retries; init lock 10 s; checkpoint every 300 s (hermes_cli/kanban_db_connect.py:39-51,222,1257-1259) (a whole look at the file at most once an hour, the hour is kept beside it; test `damage inside a board is found when it is opened: a wrong entry of an index is mended, more is left alone, each with a copy`)
- [x] STA-357 Cross-board export/import preserves tasks, attachments and optionally logs; dispatchable statuses are handled so imports do not start running (hermes_cli/kanban_transfer.py:51)

### Kanban: claims and dispatcher
- [x] STA-358 A claim is an atomic ready→running transition with a claim lock and TTL 15 min (`HERMES_KANBAN_CLAIM_TTL_SECONDS`), heartbeats extend it; a claim without heartbeat progress for 1 h is stale (hermes_cli/kanban_db.py:291-311, hermes_cli/kanban_constants.py:21)
- [x] STA-359 The dispatcher runs inside the gateway every `kanban.dispatch_interval_seconds` (60) when `kanban.dispatch_in_gateway` is true (`HERMES_KANBAN_DISPATCH_IN_GATEWAY`), one tick per board under a lock (hermes_cli/config_defaults.py:1800, gateway/kanban_watchers_dispatcher.py:54) — test `one gateway dispatches: not beside a held lock, not switched off, not while paused; the caps follow config.yaml`
- [x] STA-360 Each tick reclaims stale/crashed/orphaned runs, promotes ready cards and spawns workers within `max_in_progress` (derived 2–8 from memory when unset), `max_in_progress_per_profile`, `dispatch_profiles` and a per-tick spawn cap; `max_spawn: 0` pauses (hermes_cli/kanban_db_dispatch.py:1662-1663)
- [x] STA-361 Crash detection waits 30 s after start (`HERMES_KANBAN_CRASH_GRACE_SECONDS`); liveness is (pid, process start time) (hermes_cli/kanban_db.py:295-311)
- [x] STA-362 `kanban.failure_limit` (default 2) consecutive failures blocks the card (hermes_cli/kanban_constants.py:25)
- [x] STA-363 Worker exit 75 requeues without counting a failure (rate limit, cooldown 300 s up to 6 h, reset hints up to 14 days); exit 78 blocks at once (hermes_cli/kanban_db.py:312-317, hermes_cli/kanban_db_respawn_guard.py:64-79)
- [x] STA-364 A worker that exits without a terminal board call is a protocol violation; 3 are allowed (hermes_cli/kanban_db_dispatch.py:894-930)
- [x] STA-365 A card is not respawned within 1 h of a success or while a respawn guard holds it (hermes_cli/kanban_db_respawn_guard.py:64)
- [x] STA-366 `max_runtime_seconds` kills a worker after a 30 s grace; terminal workers are reaped after 120 s; running tasks without heartbeat for `dispatch_stale_timeout_seconds` (14400) are reclaimed (hermes_cli/kanban_db_dispatch.py:37,43,705)
- [x] STA-367 `kanban.reconcile_orphans` repairs runs with no worker; `kanban.default_assignee` fills unassigned ready cards; `kanban.review_dispatch` spawns reviewers for review cards (hermes_cli/kanban_db_default_assignee.py:20, hermes_cli/config_defaults.py:1855)
- [x] STA-368 `scheduled` cards wake at their `--until` deadline (hermes_cli/kanban_db_schedule.py:159)
- [x] STA-369 Config `kanban.`: auto_subscribe_on_create, notify_in_gateway, dispatch_in_gateway, review_dispatch, dispatch_interval_seconds, failure_limit, worker_log_rotate_bytes (2 MiB), worker_log_backup_count (1), orchestrator_profile, default_assignee, max_in_progress, max_in_progress_per_profile, dispatch_profiles, auto_decompose, auto_decompose_per_tick (3), dispatch_stale_timeout_seconds, reconcile_orphans, done_sub_retention_days (30) (hermes_cli/config_defaults.py:1790)

### Kanban: workers
- [x] STA-370 Workers get an allow-listed environment including `HERMES_KANBAN_TASK`, `HERMES_KANBAN_DB`, `HERMES_KANBAN_BOARD`, `HERMES_KANBAN_WORKSPACE`, `HERMES_KANBAN_BRANCH`, `HERMES_KANBAN_RUN_ID`, `HERMES_KANBAN_CLAIM_LOCK`, `HERMES_TENANT`, `HERMES_KANBAN_GOAL_MODE`, `HERMES_KANBAN_GOAL_MAX_TURNS` (hermes_cli/kanban_worker_env.py:56, hermes_cli/kanban_db_dispatch.py:2408)
- [x] STA-371 Board is a hard isolation boundary for a worker, tenant a soft filter; a delegated child cannot act as the task's worker (cron/AGENTS.md:163, tools/kanban_toolset_context.py:16)
- [x] STA-372 Worker context shows the body (≤8 KiB), at most 10 prior attempts and 30 comments, fields ≤4 KiB, comments ≤2 KiB (hermes_cli/kanban_db_context.py:24-28)
- [x] STA-373 Tool use heartbeats automatically at most every 60 s; new human comments are polled at most every 6 s and injected (tools/kanban_tools.py:564,651)
- [x] STA-374 A worker turn ending without complete/block/review is nudged (`HERMES_KANBAN_STOP_NUDGE`); retryable turn failures recover in place (`HERMES_KANBAN_TURN_RECOVERY`) (agent/kanban_stop.py:35, agent/kanban_turn_recovery.py:55)
- [x] STA-375 Goal-mode workers are driven turn by turn until the card is finished or `goal_max_turns` (hermes_cli/goals/kanban_loop.py:49)
- [ ] STA-376 The worker's turn is admitted through the durable queue of the owning gateway (wait 180 s, margin 60 s) (hermes_cli/kanban_worker_client.py:25-27, gateway/session_kanban.py) (open: `packages/kanban/admission.blood` has the waits, the one admission and the claim rules, test `owner submission retries only the receipt, admission is unique, and pending or ambiguous attempts cannot be reclaimed`; no server answers `kanban.run`, so a worker runs its turn itself)
- [x] STA-377 A completion contract can require PR acceptance evidence before done (hermes_cli/kanban_pr_acceptance.py:23)
- [x] STA-378 Worker logs are per board and rotated; `hermes kanban log <task> [--tail]` reads them (hermes_cli/kanban_worker_log.py:20)

### Kanban: model tools
- [x] STA-379 `kanban_show {task_id?}` and `kanban_attachments {task_id?}` (tools/kanban_tools_schemas.py:50,384)
- [x] STA-380 `kanban_list {assignee?, status?, tenant?, include_archived?, limit?}` default 50, max 200 (tools/kanban_tools_schemas.py:8-9,67)
- [x] STA-381 `kanban_complete {task_id?, summary?, metadata?, result?, created_cards?, artifacts?}`; claimed created cards are verified (tools/kanban_tools_schemas.py:93)
- [x] STA-382 `kanban_block {task_id?, reason*, kind?}` and `kanban_schedule {task_id?, reason?, until?}` (tools/kanban_tools_schemas.py:171,206)
- [x] STA-383 `kanban_request_review {task_id?, summary*, reviewer?, metadata?, artifacts?}` and `kanban_request_changes {task_id?, reason*}` (tools/kanban_tools_schemas.py:231,282)
- [x] STA-384 `kanban_heartbeat {task_id?, note?}` and `kanban_comment {task_id*, body*}` (tools/kanban_tools_schemas.py:300,317)
- [x] STA-385 `kanban_attach {task_id?, filename*, content_base64*, content_type?}` and `kanban_attach_url {task_id?, url*, filename?, content_type?}` (tools/kanban_tools_schemas.py:337,362)
- [x] STA-386 `kanban_create {title*, assignee*, body, parents, tenant, priority, workspace_kind, workspace_path, project, triage, idempotency_key, max_runtime_seconds, initial_status, skills, goal_mode, completion_contract, goal_max_turns, model, provider}` (tools/kanban_tools_schemas.py:396)
- [x] STA-387 `kanban_unblock {task_id*}` and `kanban_link {parent_id*, child_id*}` (tools/kanban_tools_schemas.py:534,548)
- [x] STA-388 Workers get the worker tool set; `kanban_list`/`kanban_unblock` only where the toolset is enabled for a platform (tools/kanban_toolset_context.py:16, tools/kanban_tools.py:104)

### Kanban: CLI, notifications, triage, diagnostics
- [x] STA-389 `hermes kanban` board verbs: boards list|create|rm|switch|show|rename|set-default-workdir|export|import, init (flags `--all --name --description --icon --color --switch --default-workdir --delete --output --no-attachments --include-logs --as`) (hermes_cli/kanban_parser.py:95-200)
- [x] STA-390 Task verbs: create (`--body --body-file --assignee --parent --workspace --branch --project --triage --idempotency-key --max-runtime --created-by --skill --max-retries --model --provider --completion-contract --goal --goal-max-turns --initial-status`), list|ls (`--mine --assignee --status --tenant --session --archived --sort --workflow-template-id --step-key`), show, assign, set-model, reclaim, reassign, link, unlink, claim, comment, attach, attachments, attach-rm, complete, edit, block, schedule, unblock, request-review, request-changes, reopen-review, promote, archive (hermes_cli/kanban_parser.py:100) — tests `every recorded command answers on both streams and ends as the original did`, `packages/kanban/cli_tests.blood`; compared with upstream
- [x] STA-391 Operations verbs: swarm, diagnostics, tail, dispatch (`--dry-run --max --failure-limit`), daemon (deprecated standalone, `--force --pidfile`), watch, stats, notify-subscribe, notify-list, notify-unsubscribe, log, runs, heartbeat, assignees, context, specify, decompose, gc (`--event-retention-days --log-retention-days`), repair (hermes_cli/kanban_parser.py:220) — tests `every recorded command answers on both streams and ends as the original did`, `packages/kanban/cli_tests.blood`; compared with upstream · port: `watch` and `tail` end on Ctrl+C without the line `(stopped)`
- [x] STA-392 `/kanban` runs the same verbs inside chat surfaces (hermes_cli/kanban.py:1465)
- [x] STA-393 Notification subscriptions per (task, platform, chat, thread) deliver terminal events with mode notify, notify+wake or wake; after 12 failed sends a subscription is dropped; done subscriptions are kept 30 days (hermes_cli/kanban_db_notify.py, hermes_cli/kanban_constants.py, gateway/kanban_watchers_notifier.py:76)
- [x] STA-394 Gateway GC of boards runs hourly (gateway/kanban_watchers.py:38)
- [x] STA-395 `specify` expands a triage card with an auxiliary model (max tokens `HERMES_KANBAN_SPECIFY_MAX_TOKENS` 6000, floor 1500); `decompose` fans it into child tasks; auto-decompose handles 3 per tick (hermes_cli/kanban_specify.py:31, hermes_cli/kanban_decompose.py)
- [x] STA-396 `swarm` builds workers → verifier → synthesizer graphs (hermes_cli/kanban_swarm.py:54)
- [x] STA-397 Diagnostics kinds: block_unblock_cycling, hallucinated_cards, prose_phantom_refs, repeated_crashes, repeated_failures, review_dependency_deadlock, running_with_open_parents, stale_running, stranded_in_ready, stuck_in_blocked, triage_aux_unavailable, each with suggested actions (comment, reassign, reclaim, cli_hint) and a severity filter (hermes_cli/kanban_diagnostics.py:256)

### Kanban: dashboard API (`/api/plugins/kanban`)
- [x] STA-398 Tasks: GET `/board`, GET|PATCH|DELETE `/tasks/{task_id}`, POST `/tasks`, POST `/tasks/bulk`, GET|POST `/tasks/{task_id}/attachments`, GET|DELETE `/attachments/{attachment_id}`, POST `/tasks/{task_id}/comments`, POST|DELETE `/links` (plugins/kanban/dashboard/plugin_api.py:435) — tests `the board's requests make, show, change and delete cards, and refuse with the words a person acts on`, `many cards at once: each gets its own answer and one that refuses stops no other`, `attachments, runs, warnings, home channels and the nudge answer over the same surface` in `packages/kanban/http_tests.blood`; mounted: `packages/server/plugin_routes_tests.blood`
- [x] STA-399 Runs and recovery: GET `/diagnostics`, `/workers/active`, `/runs/{run_id}`, `/runs/{run_id}/inspect`, `/tasks/{task_id}/log`; POST `/runs/{run_id}/terminate`, `/tasks/{task_id}/{reclaim,specify,reassign,estimate,decompose}`, `/estimate`, `/dispatch` (plugins/kanban/dashboard/plugin_api.py:971) — tests `attachments, runs, warnings, home channels and the nudge answer over the same surface` and its neighbours in `packages/kanban/http_tests.blood`; mounted: `packages/server/plugin_routes_tests.blood`
- [x] STA-400 Boards and setup: GET|POST `/boards`, PATCH|DELETE `/boards/{slug}`, POST `/boards/{slug}/{export,switch}`, POST `/boards/import`, GET `/config`, `/home-channels`, `/stats`, `/assignees`, `/model-options`, `/projects`, `/profiles`, `/workflow`, `/orchestration`; PUT `/orchestration`; PATCH `/profiles/{profile_name}`; POST `/profiles/{profile_name}/describe-auto`; POST|DELETE `/tasks/{task_id}/home-subscribe/{platform}` (plugins/kanban/dashboard/plugin_api.py:1535) — tests `boards, projects, profiles and the side model answer over the same surface` in `packages/kanban/http_tests.blood`, `the board's requests reach the profiles, home channels, models and settings of this machine`
- [x] STA-401 WebSocket `/events` streams task events (plugins/kanban/dashboard/plugin_api.py:1928) — test `a browser hears over its socket what happens on a board, and 1008 where there is none`

### Remaining formats and compatibility
- [x] STA-402 `sessions/sessions.json` is a legacy mirror of the route index, written with a README sentinel key; `gateway.write_sessions_json: false` turns it off (gateway/session_persistence.py:30-46) (test `database routing survives stale mirrors refuses traversal and respects disabled mirror`)
- [x] STA-403 `gateway.sessiondb_loop_guard` accepts warn, raise, record, off (upstream debug aid; the port only needs to accept it) (hermes_state_loop_guard.py:9) (test `STA-403 each mode of the loop guard …` (packages/ops/doctor_tests.blood))
- [x] STA-404 `HERMES_MACHINE_ID` names the machine in cron claims; default `hostname:pid` (cron/jobs.py:2740-2751)
- [x] STA-405 Suggested jobs persist in `<home>/cron/suggestions.json`; a malformed file reads as empty with a warning (cron/suggestions.py:47-70)


## 4. Wire and file formats

### 4.1 `state.db`: core tables (`SCHEMA_VERSION = 35`, `FTS_STORAGE_VERSION = 3`)

Placeholders in the upstream f-strings are resolved: journal table `sessions_change_journal`, cron principal `cron-owner`, steering outcome `steering`.

#### Core tables and base indexes

Source: `persistence/sqlite/_schema_ddl.py:192-560`

```sql
CREATE TABLE IF NOT EXISTS schema_version (
    version INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS system_prompts (
    hash TEXT PRIMARY KEY,
    prompt TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
    id TEXT PRIMARY KEY,
    runtime_revision INTEGER NOT NULL DEFAULT 0,
    runtime_generation INTEGER NOT NULL DEFAULT 0,
    source TEXT NOT NULL,
    created_source TEXT,
    user_id TEXT,
    session_key TEXT,
    chat_id TEXT,
    chat_type TEXT,
    thread_id TEXT,
    display_name TEXT,
    origin_json TEXT,
    expiry_finalized INTEGER DEFAULT 0,
    model TEXT,
    model_config TEXT,
    system_prompt TEXT,
    system_prompt_hash TEXT,
    parent_session_id TEXT,
    started_at REAL NOT NULL,
    ended_at REAL,
    end_reason TEXT,
    message_count INTEGER DEFAULT 0,
    tool_call_count INTEGER DEFAULT 0,
    input_tokens INTEGER DEFAULT 0,
    output_tokens INTEGER DEFAULT 0,
    cache_read_tokens INTEGER DEFAULT 0,
    cache_write_tokens INTEGER DEFAULT 0,
    reasoning_tokens INTEGER DEFAULT 0,
    cwd TEXT,
    git_branch TEXT,
    git_repo_root TEXT,
    git_metadata_generation INTEGER NOT NULL DEFAULT 0,
    billing_provider TEXT,
    billing_base_url TEXT,
    billing_mode TEXT,
    estimated_cost_usd REAL,
    actual_cost_usd REAL,
    cost_status TEXT,
    cost_source TEXT,
    pricing_version TEXT,
    title TEXT,
    title_source TEXT,
    last_activity_at REAL,
    last_activity_description TEXT,
    last_activity_provenance TEXT,
    -- When the running turn started; NULL while idle (conversation/_store/turn_clock.py).
    turn_started_at REAL,
    api_call_count INTEGER DEFAULT 0,
    handoff_state TEXT,
    handoff_platform TEXT,
    handoff_error TEXT,
    compression_failure_cooldown_until REAL,
    compression_failure_error TEXT,
    compression_fallback_streak INTEGER NOT NULL DEFAULT 0,
    compression_ineffective_count INTEGER NOT NULL DEFAULT 0,
    compression_recovery_deadline REAL,
    compression_overload_streak INTEGER NOT NULL DEFAULT 0,
    -- Committed compactions of this session (#146153): the compressor restores it on bind.
    compression_count INTEGER NOT NULL DEFAULT 0,
    profile_name TEXT,
    transport_profile TEXT,
    rewind_count INTEGER NOT NULL DEFAULT 0,
    archived INTEGER NOT NULL DEFAULT 0,
    auto_archived INTEGER NOT NULL DEFAULT 0,
    pinned INTEGER NOT NULL DEFAULT 0,
    hidden INTEGER NOT NULL DEFAULT 0,
    last_read_at REAL,
    tool_names TEXT,
    transcript_revision INTEGER NOT NULL DEFAULT 0,
    prompt_cache_clock TEXT,
    project_id TEXT,
    FOREIGN KEY (parent_session_id) REFERENCES sessions(id),
    FOREIGN KEY (system_prompt_hash) REFERENCES system_prompts(hash)
);

CREATE TABLE IF NOT EXISTS messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    session_id TEXT NOT NULL REFERENCES sessions(id),
    role TEXT NOT NULL,
    content TEXT,
    tool_call_id TEXT,
    tool_calls TEXT,
    tool_name TEXT,
    effect_disposition TEXT,
    timestamp REAL NOT NULL,
    token_count INTEGER,
    finish_reason TEXT,
    reasoning TEXT,
    reasoning_content TEXT,
    reasoning_details TEXT,
    codex_reasoning_items TEXT,
    codex_message_items TEXT,
    platform_message_id TEXT,
    observed INTEGER DEFAULT 0,
    _compressed_summary INTEGER NOT NULL DEFAULT 0,
    active INTEGER NOT NULL DEFAULT 1,
    compacted INTEGER NOT NULL DEFAULT 0,
    api_content TEXT,
    display_kind TEXT,
    display_metadata TEXT,
    display_identity BLOB,
    display_order INTEGER,
    message_uid TEXT,
    absorbed_message_uids TEXT,
    tool_call_uids TEXT,
    tool_call_uid TEXT
);

CREATE TABLE IF NOT EXISTS tool_attempts (
    request_row INTEGER NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
    call_uid TEXT NOT NULL,
    attempt_uid TEXT NOT NULL,
    PRIMARY KEY (request_row, call_uid, attempt_uid)
);

CREATE TABLE IF NOT EXISTS session_model_usage (
    session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    model TEXT NOT NULL,
    billing_provider TEXT NOT NULL DEFAULT '',
    billing_base_url TEXT NOT NULL DEFAULT '',
    billing_mode TEXT NOT NULL DEFAULT '',
    task TEXT NOT NULL DEFAULT '',
    api_call_count INTEGER NOT NULL DEFAULT 0,
    input_tokens INTEGER NOT NULL DEFAULT 0,
    output_tokens INTEGER NOT NULL DEFAULT 0,
    cache_read_tokens INTEGER NOT NULL DEFAULT 0,
    cache_write_tokens INTEGER NOT NULL DEFAULT 0,
    reasoning_tokens INTEGER NOT NULL DEFAULT 0,
    estimated_cost_usd REAL NOT NULL DEFAULT 0,
    actual_cost_usd REAL NOT NULL DEFAULT 0,
    cost_status TEXT,
    cost_source TEXT,
    first_seen REAL,
    last_seen REAL,
    PRIMARY KEY (session_id, model, billing_provider, billing_base_url, billing_mode, task)
);

CREATE TABLE IF NOT EXISTS runtime_epoch (
    singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
    epoch INTEGER NOT NULL CHECK (epoch > 0),
    instance_id TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS session_admissions (
    seq INTEGER PRIMARY KEY AUTOINCREMENT,
    admission_id TEXT NOT NULL UNIQUE,
    request_id TEXT NOT NULL,
    principal_id TEXT NOT NULL,
    target_session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE RESTRICT,
    lineage_json TEXT NOT NULL,
    payload_json TEXT NOT NULL,
    payload_digest TEXT NOT NULL,
    intent TEXT NOT NULL CHECK (intent IN ('queue','steer','redirect')),
    status TEXT NOT NULL CHECK (status IN ('queued','started','unknown','terminal')),
    outcome TEXT,
    owner_epoch INTEGER,
    generation INTEGER,
    -- The transcript high-water mark the claim snapshotted: ``messages.id`` at the instant the turn
    -- became ``started``, so every row this turn writes is above it (``branch``'s active-turn boundary).
    transcript_mark INTEGER,
    -- Epoch seconds of the claim that made the row ``started``; NULL for a row claimed before the column existed.
    started_at REAL,
    UNIQUE (principal_id, target_session_id, request_id),
    CHECK (status != 'started' OR (owner_epoch IS NOT NULL AND generation IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS session_admissions_pending
    ON session_admissions(target_session_id, status, seq);
-- Cron run history finds a job's unified-runtime runs by the scheduler principal's request ids
-- (``cron:<job>:<execution>``); without this a lookup walked
-- every cron admission of every job. Partial: interactive turns, the bulk of admissions, pay
-- nothing for it. The constant leading column gives the planner equality + range over a covering
-- index, so it beats the UNIQUE autoindex's bare principal_id prefix even without ANALYZE stats.
-- The WHERE is built from CRON_PRINCIPAL_ID, the literal the run queries inline, so they cannot drift.
CREATE INDEX IF NOT EXISTS idx_session_admissions_cron_request
    ON session_admissions(principal_id, request_id, target_session_id) WHERE principal_id = 'cron-owner';
-- Settled rows stay for good, so the lookups below scanned a table that only grows. Open rows are a handful:
-- a query meets the partial index only when it repeats ``status != 'terminal'`` itself.
CREATE INDEX IF NOT EXISTS idx_session_admissions_open
    ON session_admissions(status, principal_id, target_session_id) WHERE status != 'terminal';
CREATE INDEX IF NOT EXISTS idx_session_admissions_steering
    ON session_admissions(outcome, owner_epoch) WHERE status = 'terminal' AND outcome = 'steering';
CREATE INDEX IF NOT EXISTS idx_session_admissions_request
    ON session_admissions(request_id, principal_id, target_session_id);
CREATE TABLE IF NOT EXISTS worker_executions (
    execution_id TEXT PRIMARY KEY,
    session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE RESTRICT,
    kind TEXT NOT NULL CHECK (kind IN ('cron','child','compute','kanban')),
    owner_epoch INTEGER NOT NULL,
    generation INTEGER NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('registered','running','unknown','terminal')),
    adoption_digest TEXT NOT NULL,
    last_sequence INTEGER NOT NULL DEFAULT 0 CHECK (last_sequence >= 0)
);
-- Lineage-wide worker exclusion (claim/register/reset) probes every row of a conversation's lineage
-- inside the write transaction; without this each probe scanned the whole (only-growing) table.
CREATE INDEX IF NOT EXISTS idx_worker_executions_session_status
    ON worker_executions(session_id, status);
CREATE INDEX IF NOT EXISTS idx_worker_executions_open
    ON worker_executions(status, owner_epoch) WHERE status != 'terminal';
CREATE TABLE IF NOT EXISTS worker_receipts (
    execution_id TEXT NOT NULL REFERENCES worker_executions(execution_id) ON DELETE RESTRICT,
    sequence INTEGER NOT NULL CHECK (sequence > 0),
    payload_digest TEXT NOT NULL,
    result_json TEXT NOT NULL,
    PRIMARY KEY (execution_id, sequence)
);

CREATE TABLE IF NOT EXISTS state_meta (
    key TEXT PRIMARY KEY,
    value TEXT
);

-- Which session each sessions_list_revision bump touched (written by the same triggers, newest rows only).
CREATE TABLE IF NOT EXISTS sessions_change_journal (
    revision INTEGER PRIMARY KEY,
    session_id TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS gateway_routing (
    scope TEXT NOT NULL DEFAULT '',
    session_key TEXT NOT NULL,
    entry_json TEXT NOT NULL,
    updated_at REAL NOT NULL,
    PRIMARY KEY (scope, session_key)
);

CREATE TABLE IF NOT EXISTS gateway_hygiene_state (
    session_key TEXT PRIMARY KEY,
    failure_streak INTEGER NOT NULL DEFAULT 0
);

-- Monotonic conversation generation per routing peer (#96811).
--
-- A host-declared conversation key (X-Hermes-Session-Key / build_session_key)
-- is per-CHAT and outlives any single conversation on it, so the prompt-cache
-- affinity scope derived from it must be qualified by which conversation is
-- currently live. Deriving that from the session rows themselves
-- (COUNT/MAX over _RESET_END_REASONS boundaries) cannot prove non-reuse:
-- delete_session() and bulk pruning remove ended rows, so an aggregate can
-- return a pair it already emitted and hand a new conversation a retired
-- affinity identity.
--
-- This counter lives outside prunable session history and only ever
-- increments, once per boundary actually written, so a generation can never
-- be reused for a peer even if every session row behind it is deleted.
--
-- These rows are deliberately NEVER garbage-collected, including when every
-- session row for the peer is gone. Collecting one resets that peer to "no
-- generation", so its next boundary writes generation = 1 again and re-issues
-- a gwk_ scope a retired conversation already used — exactly the ABA this
-- table exists to close. Do not add it to delete_session()'s cascade or to any
-- prune sweep. One (TEXT, TEXT, INTEGER) row per routing peer is the intended,
-- bounded cost.
CREATE TABLE IF NOT EXISTS conversation_generations (
    source TEXT NOT NULL,
    session_key TEXT NOT NULL,
    generation INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (source, session_key)
);

-- Per-backend liveness heartbeat (#94895). Each serve / tui_gateway process
-- registers a row at startup and refreshes ``last_heartbeat`` periodically.
-- The startup orphan sweep (sessions.startup_orphan_reap) consults this
-- table to avoid reaping rows whose owning backend is still alive but
-- just idle (multi-backend state.db shared by isolated serve processes).
-- A backend whose ``last_heartbeat`` is older than the heartbeat staleness
-- window is treated as dead; rows without ANY matching heartbeat fall back
-- to the original staleness predicate so legacy deployments keep working.
CREATE TABLE IF NOT EXISTS gateway_heartbeats (
    backend_id TEXT PRIMARY KEY,
    pid INTEGER NOT NULL,
    started_at REAL NOT NULL,
    last_heartbeat REAL NOT NULL,
    profile TEXT NOT NULL DEFAULT '',
    host TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS compression_locks (
    session_id TEXT PRIMARY KEY,
    holder TEXT NOT NULL,
    acquired_at REAL NOT NULL,
    expires_at REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS session_turn_leases (
    conversation_id TEXT PRIMARY KEY,
    holder TEXT NOT NULL,
    acquired_at REAL NOT NULL,
    expires_at REAL NOT NULL
);

CREATE TABLE IF NOT EXISTS async_delegations (
    delegation_id TEXT PRIMARY KEY,
    origin_session TEXT NOT NULL,
    origin_ui_session_id TEXT NOT NULL DEFAULT '',
    parent_session_id TEXT,
    state TEXT NOT NULL,
    dispatched_at REAL NOT NULL,
    completed_at REAL,
    updated_at REAL NOT NULL,
    event_json TEXT,
    result_json TEXT,
    delivery_state TEXT NOT NULL DEFAULT 'pending',
    delivery_attempts INTEGER NOT NULL DEFAULT 0,
    delivered_at REAL,
    owner_pid INTEGER,
    owner_started_at INTEGER,
    task_json TEXT,
    -- Owner-side execution fence (unified runtime).
    owner_execution_id TEXT,
    delivery_claim TEXT,
    delivery_claimed_at REAL,
    -- Mirrors the delegation tool's own CREATE TABLE (tools/async_delegation.py
    -- _initialize_schema). Keeping the canonical fresh-install shape identical
    -- to the tool's avoids a silent schema drift: the tool's lazy
    -- ALTER TABLE ADD COLUMN used to be the only source of this column, so two
    -- databases at the same schema_version had different
    -- async_delegations shapes depending on whether the delegation tool had
    -- ever run, breaking rebuild/replay pipelines that reconstruct state.db
    -- from the canonical schema (#94691).
    origin_session_id TEXT NOT NULL DEFAULT ''
);

-- Durable subagent records (persistence.authority.subagents): what delegate_task(action='continue') rebuilds a
-- child from after a restart or crash, and the worktree pin the startup sweep honours (``pinned``).
CREATE TABLE IF NOT EXISTS resumable_subagents (
    subagent_id TEXT PRIMARY KEY,
    state TEXT NOT NULL,
    pinned INTEGER NOT NULL DEFAULT 0,
    stop_cause TEXT,
    owner_pid INTEGER,
    owner_started_at INTEGER,
    record_json TEXT NOT NULL,
    created_at REAL NOT NULL,
    updated_at REAL NOT NULL,
    expires_at REAL
);

CREATE INDEX IF NOT EXISTS idx_sessions_source ON sessions(source);
CREATE INDEX IF NOT EXISTS idx_sessions_source_id ON sessions(source, id);
CREATE INDEX IF NOT EXISTS idx_sessions_parent ON sessions(parent_session_id);
CREATE INDEX IF NOT EXISTS idx_sessions_started ON sessions(started_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_session ON messages(session_id, timestamp);
CREATE INDEX IF NOT EXISTS idx_messages_session_id ON messages(session_id, id);
-- Partial index for the Insights assistant tool-call scan
-- (agent/insights.py _get_tool_usage / _get_skill_usage): those queries filter
-- messages by role='assistant' AND tool_calls IS NOT NULL, a small fraction of
-- rows on a large state.db. role and tool_calls are base columns, so this can
-- live in SCHEMA_SQL rather than DEFERRED_INDEX_SQL.
CREATE INDEX IF NOT EXISTS idx_messages_assistant_calls_by_session
    ON messages(session_id)
    WHERE role = 'assistant' AND tool_calls IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_compression_locks_expires ON compression_locks(expires_at);
CREATE INDEX IF NOT EXISTS idx_session_turn_leases_expires ON session_turn_leases(expires_at);
CREATE INDEX IF NOT EXISTS idx_session_model_usage_session ON session_model_usage(session_id);
CREATE INDEX IF NOT EXISTS idx_session_model_usage_model ON session_model_usage(model);
CREATE INDEX IF NOT EXISTS idx_async_delegations_delivery
    ON async_delegations(delivery_state, completed_at);
```

#### Deferred indexes and triggers (run after column reconciliation)

Source: `persistence/sqlite/_schema_ddl.py:645-809`

```sql
DROP TRIGGER IF EXISTS sessions_turn_clock_end;
CREATE TRIGGER IF NOT EXISTS sessions_turn_clock_end
AFTER UPDATE OF ended_at ON sessions
WHEN new.ended_at IS NOT NULL AND new.turn_started_at IS NOT NULL
BEGIN
    -- An ended session runs no turn, whichever of the end paths closed it.
    UPDATE sessions SET turn_started_at = NULL WHERE id = new.id;
END;
DROP TRIGGER IF EXISTS sessions_runtime_ledger_delete_guard;
CREATE TRIGGER IF NOT EXISTS sessions_runtime_ledger_delete_guard
BEFORE DELETE ON sessions
WHEN EXISTS (SELECT 1 FROM session_admissions WHERE target_session_id = old.id)
  OR EXISTS (SELECT 1 FROM worker_executions WHERE session_id = old.id)
BEGIN
    SELECT RAISE(ABORT, 'Refused to delete a session that has gateway runtime history: state.db was upgraded by a newer Hermes, and this older Hermes cannot delete such sessions. Downgrading is unsupported. Run hermes update to go back to the newer release, or restore the pre-update snapshot: https://hermes-agent.nousresearch.com/docs/getting-started/updating#rolling-back-to-an-older-release');
END;
DROP TRIGGER IF EXISTS messages_transcript_revision_update;
CREATE TRIGGER IF NOT EXISTS messages_transcript_revision_update
AFTER UPDATE OF role, content, api_content, tool_calls, tool_call_id, tool_name, reasoning, reasoning_content,
    reasoning_details ON messages
BEGIN
    -- An in-place rewrite (prompt expansion, multimodal context, a redaction) moves neither the
    -- active row count nor the highest id; this write-side revision is what a transcript-derived
    -- cache keys on (conversation_revision). Whoever wrote the row, old builds included.
    UPDATE sessions SET transcript_revision = transcript_revision + 1 WHERE id = new.session_id;
END;
DROP TRIGGER IF EXISTS messages_display_revision_update;
CREATE TRIGGER IF NOT EXISTS messages_display_revision_update
AFTER UPDATE OF codex_reasoning_items, codex_message_items, display_kind, display_metadata ON messages
BEGIN
    -- A reaction, a display rewrite or checkpoint pruning: a transcript poller's cursor
    -- (transcript_cursor_state) keys on these too. Its own name, so an older build's open, which
    -- recreates the trigger above with that build's column list, leaves this one in place.
    UPDATE sessions SET transcript_revision = transcript_revision + 1 WHERE id = new.session_id;
END;
CREATE INDEX IF NOT EXISTS idx_messages_session_active
    ON messages(session_id, active, timestamp);
CREATE INDEX IF NOT EXISTS idx_messages_display_page
    ON messages(session_id, display_order, active DESC, id DESC)
    WHERE active = 1 OR compacted = 1;
CREATE INDEX IF NOT EXISTS idx_messages_display_backfill
    ON messages(session_id) WHERE (display_order IS NULL OR display_identity IS NULL)
    AND (active = 1 OR compacted = 1);
CREATE INDEX IF NOT EXISTS idx_messages_display_identity
    ON messages(session_id, display_identity, display_order)
    WHERE display_identity IS NOT NULL AND (active = 1 OR compacted = 1);
DROP TRIGGER IF EXISTS messages_message_uid_insert;
CREATE TRIGGER IF NOT EXISTS messages_message_uid_insert
AFTER INSERT ON messages WHEN new.message_uid IS NULL
BEGIN
    -- Every row carries a message_uid, whoever wrote it: a build that predates the column binds NULL, so
    -- the store mints one on its behalf (the current build always binds a uid; this never fires for it).
    -- The note lives inside the body: a comment before DROP/CREATE would defeat the settled-trigger skip.
    UPDATE messages SET message_uid = lower(hex(randomblob(16))) WHERE id = new.id;
END;
DROP TRIGGER IF EXISTS messages_display_order_insert;
CREATE TRIGGER IF NOT EXISTS messages_display_order_insert
AFTER INSERT ON messages WHEN new.display_order IS NULL
BEGIN
    UPDATE messages SET display_order = COALESCE((
        SELECT display_order FROM messages
        WHERE session_id = new.session_id AND id <> new.id
          AND (active = 1 OR compacted = 1)
          AND display_identity = new.display_identity AND display_order IS NOT NULL
        ORDER BY display_order LIMIT 1
    ), new.id) WHERE id = new.id;
END;
DROP TRIGGER IF EXISTS messages_display_visibility_update;
CREATE TRIGGER IF NOT EXISTS messages_display_visibility_update
AFTER UPDATE OF active, compacted ON messages
WHEN (new.active = 1 OR new.compacted = 1) <> (old.active = 1 OR old.compacted = 1)
BEGIN
    UPDATE messages SET display_order = MIN(new.id, COALESCE((
        SELECT display_order FROM messages
        WHERE session_id = new.session_id AND id <> new.id
          AND (active = 1 OR compacted = 1)
          AND display_identity = new.display_identity AND display_order IS NOT NULL
        ORDER BY display_order LIMIT 1
    ), new.id)) WHERE id = new.id
      AND (new.active = 1 OR new.compacted = 1);
    UPDATE messages SET display_order = (SELECT display_order FROM messages WHERE id = new.id)
    WHERE session_id = new.session_id AND id <> new.id AND (active = 1 OR compacted = 1)
      AND display_identity = new.display_identity
      AND (new.active = 1 OR new.compacted = 1);
    UPDATE messages SET display_order = (
        SELECT MIN(peer.id) FROM messages AS peer
        WHERE peer.session_id = old.session_id AND (peer.active = 1 OR peer.compacted = 1)
          AND peer.display_identity = old.display_identity
    ) WHERE session_id = old.session_id AND (active = 1 OR compacted = 1)
      AND display_identity = old.display_identity
      AND NOT (new.active = 1 OR new.compacted = 1);
END;
DROP TRIGGER IF EXISTS messages_display_identity_update;
CREATE TRIGGER IF NOT EXISTS messages_display_identity_update
AFTER UPDATE OF role, content, timestamp, tool_call_id, tool_calls, tool_name,
                display_kind ON messages
WHEN new.role IS NOT old.role
  OR new.content IS NOT old.content
  OR new.timestamp IS NOT old.timestamp
  OR new.tool_call_id IS NOT old.tool_call_id
  OR new.tool_calls IS NOT old.tool_calls
  OR new.tool_name IS NOT old.tool_name
  OR (new.display_kind IS NOT old.display_kind AND new.role = 'user')
BEGIN
    -- display_kind keys only a user row (steer / handoff): settling a held reply keeps its slot.
    UPDATE messages SET display_identity = NULL, display_order = NULL
    WHERE id = new.id OR (
        session_id = old.session_id AND display_identity = old.display_identity
        AND (active = 1 OR compacted = 1)
    );
END;
DROP TRIGGER IF EXISTS messages_display_identity_delete;
CREATE TRIGGER IF NOT EXISTS messages_display_identity_delete
AFTER DELETE ON messages WHEN old.active = 1 OR old.compacted = 1
BEGIN
    UPDATE messages SET display_order = (
        SELECT MIN(peer.id) FROM messages AS peer
        WHERE peer.session_id = old.session_id AND (peer.active = 1 OR peer.compacted = 1)
          AND peer.display_identity = old.display_identity
    ) WHERE session_id = old.session_id AND (active = 1 OR compacted = 1)
      AND display_identity = old.display_identity;
END;
CREATE INDEX IF NOT EXISTS idx_messages_active_null
    ON messages(active) WHERE active IS NULL;
-- Logical-identity recovery (agent.transcript_repair._active_logical_message_row) runs inside the write lock.
CREATE INDEX IF NOT EXISTS idx_messages_session_uid
    ON messages(session_id, message_uid) WHERE active = 1;
CREATE INDEX IF NOT EXISTS idx_sessions_session_key
    ON sessions(session_key, started_at DESC);
CREATE INDEX IF NOT EXISTS idx_sessions_gateway_peer
    ON sessions(source, user_id, chat_id, chat_type, thread_id, started_at DESC);
CREATE INDEX IF NOT EXISTS idx_sessions_handoff_state
    ON sessions(handoff_state, started_at);
CREATE INDEX IF NOT EXISTS idx_sessions_system_prompt_hash
    ON sessions(system_prompt_hash);
CREATE INDEX IF NOT EXISTS idx_sessions_tool_names
    ON sessions(tool_names);
-- Recent-session browsing must never derive recency by scanning messages.
-- This expression is the durable, indexable approximation used to preselect
-- a small candidate set before compression-chain and preview hydration.
CREATE INDEX IF NOT EXISTS idx_sessions_effective_activity
    ON sessions(COALESCE(last_activity_at, started_at) DESC, started_at DESC);
-- CLI/TUI listings match gateway rows stored as source='local' by created_source,
-- before LIMIT. created_source is reconciled onto legacy DBs, so this index lives
-- here rather than in SCHEMA_SQL. A source-only index would walk every local row
-- (Desktop and TUI included) to find one surface.
CREATE INDEX IF NOT EXISTS idx_sessions_local_created_started
    ON sessions(created_source, started_at DESC)
    WHERE source = 'local';
CREATE INDEX IF NOT EXISTS idx_sessions_project_id
    ON sessions(project_id)
    WHERE project_id IS NOT NULL;
-- The Inbox listing key (cron/inbox.py): the newest LIVE sessions carrying the marker. A JSON marker
-- has no column to index, so the index sorts on started_at and makes the marker the partial
-- predicate: the planner walks only the keyed rows instead of scanning sessions, and a compressed root
-- (end_reason='compression') drops out here as well as in the query. The predicate expression must
-- stay byte-identical to _sql_json_extract('model_config', '$.cron_inbox') in
-- recent_model_config_key_ids, or SQLite cannot use the index. model_config and end_reason are
-- reconciled onto legacy DBs, so this index lives here rather than in SCHEMA_SQL.
CREATE INDEX IF NOT EXISTS idx_sessions_model_config_key_live
    ON sessions(started_at DESC)
    WHERE json_extract((CASE WHEN json_valid(model_config) THEN model_config ELSE json_object() END), '$.cron_inbox') IS NOT NULL
      AND COALESCE(end_reason, '') != 'compression';
```

#### Additional indexes created by the initializer

Source: `persistence/sqlite/_schema_ddl.py:569-601; persistence/sqlite/_schema.py:184-186,1079-1083; persistence/sqlite/conversation/_store/uid_projection.py:220`

```sql
CREATE INDEX IF NOT EXISTS idx_state_meta_local_lineage ON state_meta((CASE WHEN key GLOB 'gateway.local_policy.v1:*' AND json_valid(value) THEN json_array_length(value, '$.lineage') END));
CREATE INDEX IF NOT EXISTS idx_state_meta_local_policy_target
    ON state_meta(key, (CASE WHEN json_valid(value) THEN json_extract(value, '$.entry.session_id') END))
    WHERE key GLOB 'gateway.local_policy.v1:*';
CREATE INDEX IF NOT EXISTS idx_state_meta_local_target ON state_meta (
    CAST(CASE WHEN json_valid(value) THEN json_extract(value, '$.entry.session_id') END AS TEXT)
) WHERE key GLOB 'gateway.local_policy.v1:*';
CREATE INDEX IF NOT EXISTS idx_messages_platform_msg_id ON messages(session_id, platform_message_id) WHERE platform_message_id IS NOT NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_sessions_title_unique ON sessions(title) WHERE title IS NOT NULL;
-- only on a store whose messages table is empty at schema time:
CREATE INDEX IF NOT EXISTS idx_messages_session_any_uid ON messages(session_id, message_uid) WHERE message_uid IS NOT NULL;
```

#### Session-list revision triggers

Source: `persistence/sqlite/_schema_ddl.py:603-637; persistence/housekeeping/maintenance.py:94-109`

```sql
DROP TRIGGER IF EXISTS sessions_list_revision_insert;
CREATE TRIGGER IF NOT EXISTS sessions_list_revision_insert
AFTER INSERT ON sessions
BEGIN
    INSERT INTO state_meta(key, value) VALUES ('sessions_list_revision', 1)
    ON CONFLICT(key) DO UPDATE SET value = CAST(value AS INTEGER) + 1;
    INSERT OR REPLACE INTO sessions_change_journal(revision, session_id) VALUES ((SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision'), new.id);
    DELETE FROM sessions_change_journal
    WHERE revision <= (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision') - 4096 OR revision > (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision');
END;
DROP TRIGGER IF EXISTS sessions_list_revision_delete;
CREATE TRIGGER IF NOT EXISTS sessions_list_revision_delete
AFTER DELETE ON sessions
BEGIN
    INSERT INTO state_meta(key, value) VALUES ('sessions_list_revision', 1)
    ON CONFLICT(key) DO UPDATE SET value = CAST(value AS INTEGER) + 1;
    INSERT OR REPLACE INTO sessions_change_journal(revision, session_id) VALUES ((SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision'), old.id);
    DELETE FROM sessions_change_journal
    WHERE revision <= (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision') - 4096 OR revision > (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision');
END;
DROP TRIGGER IF EXISTS sessions_list_revision_update;
CREATE TRIGGER IF NOT EXISTS sessions_list_revision_update
AFTER UPDATE OF id, source, session_key, display_name, model, parent_session_id, started_at, ended_at, end_reason, message_count, tool_call_count, cwd, git_branch, git_repo_root, title, title_source, profile_name, archived, pinned, hidden, last_read_at, handoff_state, project_id ON sessions
WHEN old.id IS NOT new.id
  OR old.source IS NOT new.source
  OR old.session_key IS NOT new.session_key
  OR old.display_name IS NOT new.display_name
  OR old.model IS NOT new.model
  OR old.parent_session_id IS NOT new.parent_session_id
  OR old.started_at IS NOT new.started_at
  OR old.ended_at IS NOT new.ended_at
  OR old.end_reason IS NOT new.end_reason
  OR old.message_count IS NOT new.message_count
  OR old.tool_call_count IS NOT new.tool_call_count
  OR old.cwd IS NOT new.cwd
  OR old.git_branch IS NOT new.git_branch
  OR old.git_repo_root IS NOT new.git_repo_root
  OR old.title IS NOT new.title
  OR old.title_source IS NOT new.title_source
  OR old.profile_name IS NOT new.profile_name
  OR old.archived IS NOT new.archived
  OR old.pinned IS NOT new.pinned
  OR old.hidden IS NOT new.hidden
  OR old.last_read_at IS NOT new.last_read_at
  OR old.handoff_state IS NOT new.handoff_state
  OR old.project_id IS NOT new.project_id
BEGIN
    INSERT INTO state_meta(key, value) VALUES ('sessions_list_revision', 1)
    ON CONFLICT(key) DO UPDATE SET value = CAST(value AS INTEGER) + 1;
    INSERT OR REPLACE INTO sessions_change_journal(revision, session_id) VALUES ((SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision'), new.id);
    DELETE FROM sessions_change_journal
    WHERE revision <= (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision') - 4096 OR revision > (SELECT CAST(value AS INTEGER) FROM state_meta WHERE key = 'sessions_list_revision');
END;
```

#### FTS5 word index (view, virtual table, triggers)

Source: `persistence/sqlite/_schema_ddl.py:840-921`

```sql
-- Stable projection the base word index reads and writes through: the view
-- computes EXACTLY what the triggers/backfill insert, so 'rebuild' and the
-- integrity checker always agree with the stored index.
CREATE VIEW IF NOT EXISTS messages_fts_src AS
    SELECT id,
           CASE WHEN role = 'tool'
                THEN substr(COALESCE(content, ''), 1, 8192)
                ELSE content END AS content,
           tool_name, tool_calls
    FROM messages;

CREATE VIRTUAL TABLE IF NOT EXISTS messages_fts USING fts5(
    content,
    tool_name,
    tool_calls,
    content='messages_fts_src',
    content_rowid='id'
);

CREATE TRIGGER IF NOT EXISTS messages_fts_insert AFTER INSERT ON messages
WHEN (new.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                         WHERE key = 'fts_rebuild_high_water'), -1)
   OR new.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                          WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts(rowid, content, tool_name, tool_calls)
    VALUES (
        new.id,
        CASE WHEN new.role = 'tool'
         THEN substr(COALESCE(new.content, ''), 1, 8192)
         ELSE new.content END,
        new.tool_name,
        new.tool_calls
    );
END;

CREATE TRIGGER IF NOT EXISTS messages_fts_delete AFTER DELETE ON messages
WHEN (old.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                         WHERE key = 'fts_rebuild_high_water'), -1)
   OR old.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                          WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts(messages_fts, rowid, content, tool_name, tool_calls)
    VALUES (
        'delete',
        old.id,
        CASE WHEN old.role = 'tool'
         THEN substr(COALESCE(old.content, ''), 1, 8192)
         ELSE old.content END,
        old.tool_name,
        old.tool_calls
    );
END;

-- UPDATE OF skips the trigger entirely for non-content column writes
-- (status/compacted/observed/etc.), which is stronger than the WHEN gate
-- alone and avoids FTS I/O saturation on large state.db (#68858 / #73639).
CREATE TRIGGER IF NOT EXISTS messages_fts_update
AFTER UPDATE OF content, tool_name, tool_calls, role ON messages
WHEN (old.content IS NOT new.content
    OR old.tool_name IS NOT new.tool_name
    OR old.tool_calls IS NOT new.tool_calls
    OR old.role IS NOT new.role)
   AND (old.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                           WHERE key = 'fts_rebuild_high_water'), -1)
     OR old.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                            WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts(messages_fts, rowid, content, tool_name, tool_calls)
    VALUES (
        'delete',
        old.id,
        CASE WHEN old.role = 'tool'
         THEN substr(COALESCE(old.content, ''), 1, 8192)
         ELSE old.content END,
        old.tool_name,
        old.tool_calls
    );
    INSERT INTO messages_fts(rowid, content, tool_name, tool_calls)
    VALUES (
        new.id,
        CASE WHEN new.role = 'tool'
         THEN substr(COALESCE(new.content, ''), 1, 8192)
         ELSE new.content END,
        new.tool_name,
        new.tool_calls
    );
END;
```

#### FTS5 trigram index (view, virtual table, triggers)

Source: `persistence/sqlite/_schema_ddl.py:947-1027`

```sql
CREATE VIEW IF NOT EXISTS messages_fts_trigram_src AS
    SELECT m.id, m.role, m.content, m.tool_name
    FROM messages AS m
    JOIN sessions AS s ON s.id = m.session_id
    WHERE m.role <> 'tool' AND s.source NOT IN ('cron', 'subagent') AND json_extract((CASE WHEN json_valid(s.model_config) THEN s.model_config ELSE json_object() END), '$._delegate_from') IS NULL;

CREATE VIRTUAL TABLE IF NOT EXISTS messages_fts_trigram USING fts5(
    content,
    tool_name,
    content='messages_fts_trigram_src',
    content_rowid='id',
    tokenize='trigram'
);

CREATE TRIGGER IF NOT EXISTS messages_fts_trigram_insert AFTER INSERT ON messages
WHEN new.role <> 'tool'
   AND EXISTS (SELECT 1 FROM sessions
               WHERE id = new.session_id AND source NOT IN ('cron', 'subagent') AND json_extract((CASE WHEN json_valid(model_config) THEN model_config ELSE json_object() END), '$._delegate_from') IS NULL)
   AND (new.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                           WHERE key = 'fts_rebuild_high_water'), -1)
     OR new.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                            WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts_trigram(rowid, content, tool_name)
    VALUES (new.id, new.content, new.tool_name);
END;

CREATE TRIGGER IF NOT EXISTS messages_fts_trigram_delete AFTER DELETE ON messages
WHEN old.role <> 'tool'
   AND EXISTS (SELECT 1 FROM sessions
               WHERE id = old.session_id AND source NOT IN ('cron', 'subagent') AND json_extract((CASE WHEN json_valid(model_config) THEN model_config ELSE json_object() END), '$._delegate_from') IS NULL)
   AND (old.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                           WHERE key = 'fts_rebuild_high_water'), -1)
     OR old.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                            WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts_trigram(messages_fts_trigram, rowid, content, tool_name)
    VALUES ('delete', old.id, old.content, old.tool_name);
END;

CREATE TRIGGER IF NOT EXISTS messages_fts_trigram_update
AFTER UPDATE OF content, tool_name, role ON messages
WHEN (old.content IS NOT new.content
    OR old.tool_name IS NOT new.tool_name
    OR old.role IS NOT new.role)
   AND (old.id > COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                           WHERE key = 'fts_rebuild_high_water'), -1)
     OR old.id <= COALESCE((SELECT CAST(value AS INTEGER) FROM state_meta
                            WHERE key = 'fts_rebuild_progress'), -1))
BEGIN
    INSERT INTO messages_fts_trigram(messages_fts_trigram, rowid, content, tool_name)
    SELECT 'delete', old.id, old.content, old.tool_name
    WHERE old.role <> 'tool'
      AND EXISTS (SELECT 1 FROM sessions
                  WHERE id = old.session_id AND source NOT IN ('cron', 'subagent') AND json_extract((CASE WHEN json_valid(model_config) THEN model_config ELSE json_object() END), '$._delegate_from') IS NULL);
    INSERT INTO messages_fts_trigram(rowid, content, tool_name)
    SELECT new.id, new.content, new.tool_name
    WHERE new.role <> 'tool'
      AND EXISTS (SELECT 1 FROM sessions
                  WHERE id = new.session_id AND source NOT IN ('cron', 'subagent') AND json_extract((CASE WHEN json_valid(model_config) THEN model_config ELSE json_object() END), '$._delegate_from') IS NULL);
END;
```

#### Derived lookup tables (created by the initializer, filled by triggers and the housekeeping walk)

Source: `persistence/sqlite/conversation/_store/rare_rows.py:25-61; reply_hold_rows.py:17-44; uid_rows.py:19-33`

```sql
CREATE TABLE IF NOT EXISTS message_rare_rows (session_id TEXT NOT NULL, kind TEXT NOT NULL, id INTEGER NOT NULL, PRIMARY KEY (session_id, kind, id)) WITHOUT ROWID;
CREATE TRIGGER IF NOT EXISTS messages_rare_rows_insert AFTER INSERT ON messages WHEN (new.tool_name IN ('todo_list', 'todo') OR new.absorbed_message_uids IS NOT NULL OR new.role = 'user') BEGIN INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'todo', new.id WHERE new.tool_name IN ('todo_list', 'todo'); INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'absorbed', new.id WHERE new.absorbed_message_uids IS NOT NULL; INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'user', new.id WHERE new.role = 'user'; END;
CREATE TRIGGER IF NOT EXISTS messages_rare_rows_update AFTER UPDATE OF session_id, role, tool_name, absorbed_message_uids ON messages WHEN (new.tool_name IN ('todo_list', 'todo') OR new.absorbed_message_uids IS NOT NULL OR new.role = 'user') BEGIN INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'todo', new.id WHERE new.tool_name IN ('todo_list', 'todo'); INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'absorbed', new.id WHERE new.absorbed_message_uids IS NOT NULL; INSERT OR IGNORE INTO message_rare_rows(session_id, kind, id) SELECT new.session_id, 'user', new.id WHERE new.role = 'user'; END;
-- walk start marker: INSERT (session_id='', kind='', id=MAX(rowid)+1 or 0) when absent
CREATE TABLE IF NOT EXISTS message_reply_holds (session_id TEXT NOT NULL, id INTEGER NOT NULL, PRIMARY KEY (session_id, id)) WITHOUT ROWID;
CREATE TRIGGER IF NOT EXISTS messages_reply_holds_insert AFTER INSERT ON messages WHEN COALESCE(instr(new.display_metadata, '"pending_silence_turn"'), 0) > 0 BEGIN INSERT OR IGNORE INTO message_reply_holds(session_id, id) VALUES (new.session_id, new.id); END;
CREATE TRIGGER IF NOT EXISTS messages_reply_holds_update AFTER UPDATE OF session_id, display_metadata ON messages WHEN COALESCE(instr(new.display_metadata, '"pending_silence_turn"'), 0) > 0 BEGIN INSERT OR IGNORE INTO message_reply_holds(session_id, id) VALUES (new.session_id, new.id); END;
CREATE TRIGGER IF NOT EXISTS messages_reply_holds_release AFTER UPDATE OF display_metadata ON messages WHEN COALESCE(instr(old.display_metadata, '"pending_silence_turn"'), 0) > 0 AND NOT COALESCE(instr(new.display_metadata, '"pending_silence_turn"'), 0) > 0 BEGIN DELETE FROM message_reply_holds WHERE session_id = new.session_id AND id = new.id; END;
-- only on a store that had history before the any-uid index existed:
CREATE TABLE IF NOT EXISTS message_uid_rows (session_id TEXT NOT NULL, message_uid TEXT NOT NULL, id INTEGER NOT NULL, PRIMARY KEY (session_id, message_uid, id)) WITHOUT ROWID;
CREATE TRIGGER IF NOT EXISTS messages_uid_rows_insert AFTER INSERT ON messages WHEN new.message_uid IS NOT NULL BEGIN INSERT OR IGNORE INTO message_uid_rows VALUES (new.session_id, new.message_uid, new.rowid); END;
CREATE TRIGGER IF NOT EXISTS messages_uid_rows_update AFTER UPDATE OF session_id, message_uid ON messages WHEN new.message_uid IS NOT NULL BEGIN INSERT OR IGNORE INTO message_uid_rows VALUES (new.session_id, new.message_uid, new.rowid); END;
CREATE TRIGGER IF NOT EXISTS messages_uid_rows_delete AFTER DELETE ON messages WHEN old.message_uid IS NOT NULL BEGIN DELETE FROM message_uid_rows WHERE session_id = old.session_id AND message_uid = old.message_uid AND id = old.rowid; END;
```

### 4.2 `state.db`: tables owned by features (created on first use)

#### Telegram DM topics (created on `/topic` opt-in only; `state_meta.telegram_dm_topic_schema_version = 3`)

Source: `persistence/sqlite/gateway/_routes.py:324-402`

```sql
CREATE TABLE IF NOT EXISTS telegram_dm_topic_mode (                    chat_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    enabled INTEGER NOT NULL DEFAULT 1,
                    activated_at REAL NOT NULL,
                    updated_at REAL NOT NULL,
                    has_topics_enabled INTEGER,
                    allows_users_to_create_topics INTEGER,
                    capability_checked_at REAL,
                    intro_message_id TEXT,
                    pinned_message_id TEXT,
                    PRIMARY KEY (profile_name, chat_id)
                """,
);
CREATE TABLE IF NOT EXISTS telegram_dm_topic_bindings (                    chat_id TEXT NOT NULL,
                    thread_id TEXT NOT NULL,
                    user_id TEXT NOT NULL,
                    session_key TEXT NOT NULL,
                    session_id TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
                    managed_mode TEXT NOT NULL DEFAULT 'auto',
                    linked_at REAL NOT NULL,
                    updated_at REAL NOT NULL,
                    PRIMARY KEY (profile_name, chat_id, thread_id)
                """,
    ),
);
CREATE UNIQUE INDEX IF NOT EXISTS idx_telegram_dm_topic_bindings_session ON telegram_dm_topic_bindings(session_id);
CREATE INDEX IF NOT EXISTS idx_telegram_dm_topic_bindings_user ON telegram_dm_topic_bindings(profile_name, user_id, chat_id);
```

#### Gateway delivery obligations

Source: `persistence/sqlite/gateway/_delivery_ledger.py:32-58`

```sql
CREATE TABLE IF NOT EXISTS delivery_obligations (
            obligation_id TEXT PRIMARY KEY,
            session_key TEXT NOT NULL,
            platform TEXT NOT NULL,
            chat_id TEXT NOT NULL,
            thread_id TEXT,
            content TEXT NOT NULL,
            state TEXT NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0,
            created_at REAL NOT NULL,
            updated_at REAL NOT NULL,
            owner_pid INTEGER,
            owner_started_at INTEGER,
            last_error TEXT,
            adapter_profile TEXT,
            routing_metadata TEXT
        );
```

#### Subagent record lookup indexes

Source: `persistence/sqlite/authority/subagents.py:56-82`

```sql
CREATE INDEX IF NOT EXISTS idx_resumable_subagents_due ON resumable_subagents(expires_at) WHERE state IN ('resumable','completed','stopped','superseded');
CREATE INDEX IF NOT EXISTS idx_resumable_subagents_expired ON resumable_subagents(updated_at) WHERE state='expired';
CREATE INDEX IF NOT EXISTS idx_resumable_subagents_pinned ON resumable_subagents(updated_at) WHERE pinned=1;
CREATE INDEX IF NOT EXISTS idx_resumable_subagents_unit ON resumable_subagents(CAST(CASE WHEN json_valid(record_json) THEN json_extract(record_json, '$.unit_id') END AS TEXT));
```

### 4.3 Hosted rooms (Group Chats) store

These tables live in either of two files, chosen per call by `placement` (`persistence/sqlite/gateway/_hosted_store.py:1-60,130-190`): `profile` is the profile's `state.db`; `shared` is `<install root>/shared-state.db` (beside `profiles/`; WAL, foreign keys, 10 s busy wait). Attachments use the directory `hosted-room-attachments` (`_hosted_store.py:30-32`). The first open of `shared-state.db` copies rows once from the root `state.db`, never driver leases or router claims (`persistence/sqlite/gateway/_hosted_rooms_legacy_import.py:1-40`).

#### Rooms, events, links, remote runs, grants

Source: `persistence/sqlite/gateway/_hosted_rooms_schema.py:28-127,229-233`

```sql
CREATE TABLE IF NOT EXISTS hosted_rooms (
            room_id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            members_json TEXT NOT NULL,
            authority_gateway_id TEXT NOT NULL,
            authority_epoch INTEGER NOT NULL DEFAULT 1 CHECK (authority_epoch >= 1),
            next_seq INTEGER NOT NULL DEFAULT 1 CHECK (next_seq >= 1),
            event_bytes INTEGER NOT NULL DEFAULT 0 CHECK (event_bytes >= 0),
            revision INTEGER NOT NULL DEFAULT 1 CHECK (revision >= 1),
            created_at REAL NOT NULL,
            updated_at REAL NOT NULL,
            disbanded_at REAL
        );

CREATE TABLE IF NOT EXISTS hosted_room_events (
            room_id TEXT NOT NULL,
            seq INTEGER NOT NULL CHECK (seq >= 1),
            event_id TEXT NOT NULL,
            kind TEXT NOT NULL,
            actor_json TEXT NOT NULL,
            authority_epoch INTEGER CHECK (authority_epoch IS NULL OR authority_epoch >= 1),
            payload_json TEXT NOT NULL,
            created_at REAL NOT NULL,
            PRIMARY KEY (room_id, seq),
            UNIQUE (room_id, event_id),
            FOREIGN KEY (room_id) REFERENCES hosted_rooms(room_id)
        );

CREATE TABLE IF NOT EXISTS hosted_room_retired_ids (
            room_id TEXT PRIMARY KEY,
            retired_at REAL NOT NULL
        );

CREATE TABLE IF NOT EXISTS hosted_room_links (
            room_id TEXT NOT NULL,
            member_id TEXT NOT NULL,
            target_url TEXT NOT NULL,
            target_profile TEXT NOT NULL,
            grant TEXT NOT NULL,
            catalog_json TEXT NOT NULL,
            cancellation_scope_id TEXT NOT NULL,
            trace_id TEXT NOT NULL,
            transport_security TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'ready',
            updated_at REAL NOT NULL,
            connection_id TEXT NOT NULL DEFAULT '',
            PRIMARY KEY (room_id, member_id)
        );

CREATE TABLE IF NOT EXISTS hosted_room_remote_runs (            room_id TEXT NOT NULL,
            home_install_id TEXT NOT NULL,
            authority_gateway_id TEXT NOT NULL,
            authority_epoch INTEGER NOT NULL CHECK (authority_epoch >= 1),
            member_id TEXT NOT NULL,
            task_id TEXT NOT NULL,
            execution_generation INTEGER NOT NULL CHECK (execution_generation >= 1),
            target_install_id TEXT NOT NULL,
            target_profile TEXT NOT NULL,
            run_id TEXT NOT NULL,
            session_id TEXT NOT NULL,
            created_at REAL NOT NULL,
            updated_at REAL NOT NULL,
            PRIMARY KEY (
                room_id, home_install_id, authority_gateway_id, authority_epoch,
                member_id, target_install_id, target_profile, task_id,
                execution_generation
);

CREATE TABLE IF NOT EXISTS hosted_room_revoked_grants (
            scope_key TEXT PRIMARY KEY,
            expires_at REAL NOT NULL,
            revoked_before REAL NOT NULL
        );

CREATE TABLE IF NOT EXISTS hosted_room_peer_reservations (
            room_id TEXT NOT NULL,
            member_id TEXT NOT NULL,
            target_profile TEXT NOT NULL,
            authority_gateway_id TEXT NOT NULL,
            authority_epoch INTEGER NOT NULL CHECK (authority_epoch >= 1),
            expires_at REAL NOT NULL,
            revoked_at REAL,
            created_at REAL NOT NULL,
            updated_at REAL NOT NULL,
            PRIMARY KEY (room_id, member_id, target_profile)
        );

CREATE TABLE IF NOT EXISTS hosted_room_owed_revokes (
            room_id TEXT NOT NULL,
            member_id TEXT NOT NULL,
            grant_digest TEXT NOT NULL,
            target_url TEXT NOT NULL,
            grant TEXT NOT NULL,
            expires_at REAL NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0,
            next_attempt_at REAL NOT NULL,
            created_at REAL NOT NULL,
            held INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (room_id, member_id, grant_digest)
        );

CREATE INDEX IF NOT EXISTS idx_hosted_room_events_cursor ON hosted_room_events(room_id, seq);
CREATE INDEX IF NOT EXISTS idx_hosted_room_events_kind ON hosted_room_events(room_id, kind, seq);
```

#### Router claims, handoffs, legacy-import marker

Source: `persistence/sqlite/gateway/hosted_rooms.py:71-73,499-503; _hosted_rooms_legacy_import.py:142`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_router_claims (
    room_id TEXT NOT NULL, discussion_event_id TEXT NOT NULL, owner TEXT NOT NULL, expires_at REAL NOT NULL,
    PRIMARY KEY(room_id, discussion_event_id));
CREATE TABLE IF NOT EXISTS hosted_room_gateway_handoffs (room_id TEXT PRIMARY KEY, handed_at REAL NOT NULL);
CREATE TABLE IF NOT EXISTS hosted_room_legacy_imports (source TEXT PRIMARY KEY, imported_at REAL NOT NULL, rooms INTEGER NOT NULL);
```

#### Replicas

Source: `persistence/sqlite/gateway/hosted_room_replicas.py:50-66`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_replicas (
            room_id TEXT PRIMARY KEY, name TEXT NOT NULL, members_json TEXT NOT NULL,
            authority_gateway_id TEXT NOT NULL,
            authority_epoch INTEGER NOT NULL CHECK (authority_epoch >= 1),
            last_seq INTEGER NOT NULL DEFAULT 0 CHECK (last_seq >= 0),
            latest_seq INTEGER NOT NULL DEFAULT 0, event_bytes INTEGER NOT NULL DEFAULT 0,
            created_at REAL NOT NULL, updated_at REAL NOT NULL
        );

CREATE TABLE IF NOT EXISTS hosted_room_replica_events (
            room_id TEXT NOT NULL, seq INTEGER NOT NULL CHECK (seq >= 1), event_id TEXT NOT NULL,
            kind TEXT NOT NULL, actor_json TEXT NOT NULL, authority_epoch INTEGER,
            payload_json TEXT NOT NULL, created_at REAL NOT NULL,
            PRIMARY KEY (room_id, seq)
        );
```

#### Driver leases and tasks

Source: `persistence/sqlite/gateway/hosted_room_driver.py:136-169`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_driver_leases (
            room_id TEXT PRIMARY KEY, gateway_id TEXT NOT NULL,
            authority_epoch INTEGER NOT NULL CHECK (authority_epoch >= 1), process_generation TEXT NOT NULL,
            lease_generation INTEGER NOT NULL CHECK (lease_generation >= 1),
            expires_at REAL NOT NULL, acquired_at REAL NOT NULL, updated_at REAL NOT NULL, released_at REAL,
            FOREIGN KEY (room_id) REFERENCES hosted_rooms(room_id));

CREATE TABLE IF NOT EXISTS hosted_room_driver_tasks (
            room_id TEXT NOT NULL, task_id TEXT NOT NULL, thread_id TEXT NOT NULL, turn_id TEXT NOT NULL,
            source_event_seq INTEGER NOT NULL CHECK (source_event_seq >= 1),
            payload_json TEXT NOT NULL, payload_digest TEXT NOT NULL,
            status TEXT NOT NULL CHECK (status IN (
                'queued', 'running', 'settled', 'failed', 'cancelled', 'indeterminate', 'deferred', 'stopping')),
            execution_generation INTEGER NOT NULL DEFAULT 0 CHECK (execution_generation >= 0),
            cancel_generation INTEGER NOT NULL DEFAULT 0 CHECK (cancel_generation >= 0),
            run_gateway_id TEXT, run_process_generation TEXT, run_lease_generation INTEGER, cancel_id TEXT,
            settlement_id TEXT, settlement_status TEXT, result_json TEXT, created_at REAL NOT NULL,
            updated_at REAL NOT NULL, started_at REAL, terminal_at REAL, indeterminate_at REAL,
            PRIMARY KEY (room_id, task_id), UNIQUE (room_id, thread_id, turn_id),
            FOREIGN KEY (room_id) REFERENCES hosted_rooms(room_id));

CREATE INDEX IF NOT EXISTS idx_hosted_room_driver_tasks_status
    ON hosted_room_driver_tasks(room_id, status, source_event_seq, created_at, task_id);
```

#### Discussion policy checkpoints

Source: `persistence/sqlite/gateway/hosted_room_policy.py:44-80`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_policy_capacity (
        singleton INTEGER PRIMARY KEY CHECK(singleton=1), max_active_events INTEGER NOT NULL);

CREATE TABLE IF NOT EXISTS hosted_room_policy_cursors (
        room_id TEXT PRIMARY KEY, through_seq INTEGER NOT NULL DEFAULT 0,
        stopped_through_seq INTEGER NOT NULL DEFAULT 0, updated_at REAL NOT NULL DEFAULT 0);

CREATE TABLE IF NOT EXISTS hosted_room_policy_threads (
        room_id TEXT NOT NULL, thread_id TEXT NOT NULL, discussion_event_id TEXT NOT NULL,
        latest_user_seq INTEGER NOT NULL, completed INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY(room_id, thread_id));

CREATE INDEX IF NOT EXISTS idx_hosted_room_policy_pending
        ON hosted_room_policy_threads(room_id, completed, latest_user_seq, thread_id);

CREATE TABLE IF NOT EXISTS hosted_room_policy_events (
        room_id TEXT NOT NULL, thread_id TEXT NOT NULL, discussion_event_id TEXT NOT NULL,
        seq INTEGER NOT NULL, event_json TEXT NOT NULL, PRIMARY KEY(room_id, seq));

CREATE INDEX IF NOT EXISTS idx_hosted_room_policy_events_active
        ON hosted_room_policy_events(room_id, discussion_event_id, seq);

CREATE TABLE IF NOT EXISTS hosted_room_policy_watermarks (
        room_id TEXT NOT NULL, thread_id TEXT NOT NULL, member_id TEXT NOT NULL,
        seen_through_seq INTEGER NOT NULL, PRIMARY KEY(room_id, thread_id, member_id));

CREATE TABLE IF NOT EXISTS hosted_room_policy_publications (
        room_id TEXT NOT NULL, task_id TEXT NOT NULL, kind TEXT NOT NULL,
        execution_generation INTEGER NOT NULL DEFAULT 0, seq INTEGER NOT NULL,
        PRIMARY KEY(room_id, task_id, kind, execution_generation));

CREATE TABLE IF NOT EXISTS hosted_room_policy_transcript (
        room_id TEXT NOT NULL, thread_id TEXT NOT NULL, seq INTEGER NOT NULL,
        kind TEXT NOT NULL, settled_seq INTEGER, PRIMARY KEY(room_id, thread_id, seq));

CREATE TABLE IF NOT EXISTS hosted_room_policy_transcript_state (
        room_id TEXT PRIMARY KEY, schema_version INTEGER NOT NULL);

CREATE INDEX IF NOT EXISTS idx_hosted_room_user_thread
       ON hosted_room_events(room_id, json_extract(payload_json, '$.thread_id'), seq)
       WHERE kind='message.user';
```

#### Attachments (`catalog_name TEXT` is added by ALTER after creation)

Source: `persistence/sqlite/gateway/hosted_room_attachments.py:60-124`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_attachment_blobs (
                blob_id TEXT PRIMARY KEY,
                sha256 TEXT NOT NULL UNIQUE,
                size INTEGER NOT NULL CHECK (size > 0),
                ref_count INTEGER NOT NULL CHECK (ref_count > 0),
                created_at REAL NOT NULL
            );

CREATE TABLE IF NOT EXISTS hosted_room_attachments (
                attachment_id TEXT PRIMARY KEY,
                upload_id TEXT NOT NULL,
                room_id TEXT NOT NULL,
                event_id TEXT,
                kind TEXT NOT NULL,
                name TEXT NOT NULL,
                size INTEGER NOT NULL CHECK (size > 0),
                mime TEXT NOT NULL,
                sha256 TEXT NOT NULL,
                blob_id TEXT NOT NULL,
                recipient_member_ids_json TEXT NOT NULL DEFAULT '[]',
                viewer_access INTEGER NOT NULL DEFAULT 0 CHECK (viewer_access IN (0, 1)),
                state TEXT NOT NULL CHECK (state IN ('uploaded', 'committed', 'disbanded')),
                created_at REAL NOT NULL,
                updated_at REAL NOT NULL,
                expires_at REAL,
                UNIQUE (room_id, upload_id),
                FOREIGN KEY (blob_id) REFERENCES hosted_room_attachment_blobs(blob_id)
            );

CREATE INDEX IF NOT EXISTS idx_hosted_room_attachments_room_state
               ON hosted_room_attachments(room_id, state, created_at);

CREATE INDEX IF NOT EXISTS idx_hosted_room_attachments_expiry
               ON hosted_room_attachments(expires_at);

CREATE INDEX IF NOT EXISTS idx_hosted_room_attachments_event
               ON hosted_room_attachments(room_id, event_id);

ALTER TABLE hosted_room_attachments ADD COLUMN catalog_name TEXT;
```

#### Work records (tables; triggers below are templates over `<t>` = `hosted_room_work_records_source`)

Source: `persistence/sqlite/gateway/_hosted_work.py:58-222; session_rules/hosted_rooms.py:418,590`

```sql
CREATE TABLE IF NOT EXISTS hosted_room_work_records_invalid (
        evidence_id INTEGER PRIMARY KEY, source_table TEXT NOT NULL,
        room_id TEXT NOT NULL, revision INTEGER NOT NULL, digest TEXT NOT NULL, record_json TEXT NOT NULL,
        target_install_id TEXT, route_generation TEXT, status TEXT,
        disposition TEXT NOT NULL CHECK(disposition='invalid'));
CREATE TABLE IF NOT EXISTS hosted_room_work_records_source (
            room_id TEXT NOT NULL, revision INTEGER NOT NULL, digest TEXT NOT NULL, record_json TEXT NOT NULL,
            producer_gateway_id TEXT NOT NULL, producer_epoch INTEGER NOT NULL,
            disposition TEXT NOT NULL CHECK(disposition IN ('current','superseded_authority','historical','invalid')),
            PRIMARY KEY(room_id,producer_gateway_id,producer_epoch),
            FOREIGN KEY(room_id) REFERENCES hosted_rooms(room_id) ON DELETE CASCADE);
```

#### Work record triggers (upstream text, Python f-string; `{table}`, size and count expressions are computed)

Source: `persistence/sqlite/gateway/_hosted_work.py:122-217`

```python
# The budget, immutability, replace and authority-transition triggers of the work-record tables.
def _guards(conn, tables):
    total, count = usage_sql((*tables, INVALID_TABLE))
    for table in tables:
        for operation in ("INSERT", "UPDATE"):
            key = "room_id=NEW.room_id AND producer_gateway_id=NEW.producer_gateway_id AND producer_epoch=NEW.producer_epoch"
            old_size = (f"COALESCE((SELECT {row_size_sql(table)} FROM {table} WHERE {key}),0)"
                        if operation == "INSERT" else row_size_sql(table, "OLD."))
            new_size = row_size_sql(table, "NEW.")
            old_count = f"(SELECT COUNT(*) FROM {table} WHERE {key})" if operation == "INSERT" else "1"
            conn.execute(f"DROP TRIGGER IF EXISTS trg_{table}_budget_v2_{operation.lower()}")
            conn.execute(f"DROP TRIGGER IF EXISTS trg_{table}_budget_v3_{operation.lower()}")
            name = f"trg_{table}_budget_v4_{operation.lower()}"
            sql = f"""CREATE TRIGGER {name}
                BEFORE {operation} ON {table} WHEN (
                    (({new_size})>({old_size}) AND ({total})-({old_size})+({new_size})>{MAX_STORE_BYTES})
                    OR ({old_count}=0 AND ({total}>{MAX_STORE_BYTES} OR {count}+1>{MAX_STORE_ROWS})))
                BEGIN SELECT RAISE(ABORT, 'work record storage is full'); END"""
            # Recreate only a missing or changed trigger: every DROP/CREATE advances SQLite's schema cookie,
            # which session-list watchers read as "rescan every session" (#167447).
            installed = conn.execute("SELECT sql FROM sqlite_master WHERE type='trigger' AND name=?", (name,)).fetchone()
            if installed is None or installed[0] != sql:
                conn.execute(f"DROP TRIGGER IF EXISTS {name}")
                conn.execute(sql)
        conn.execute(f"""CREATE TRIGGER IF NOT EXISTS trg_{table}_immutable_v2
            BEFORE UPDATE ON {table} WHEN
                NEW.room_id!=OLD.room_id OR NEW.producer_gateway_id!=OLD.producer_gateway_id
                OR NEW.producer_epoch!=OLD.producer_epoch
                OR (OLD.disposition!='current' AND (NEW.record_json!=OLD.record_json OR NEW.revision!=OLD.revision
                    OR NEW.digest!=OLD.digest OR NEW.disposition!=OLD.disposition))
            BEGIN SELECT RAISE(ABORT, 'historical work record is immutable'); END""")
        conn.execute(f"""CREATE TRIGGER IF NOT EXISTS trg_{table}_delete_v2 BEFORE DELETE ON {table}
            WHEN OLD.disposition!='current' AND EXISTS (SELECT 1 FROM hosted_rooms
                WHERE room_id=OLD.room_id AND disbanded_at IS NULL)
            BEGIN SELECT RAISE(ABORT, 'historical work record is immutable'); END""")
        # INSERT OR REPLACE performs a delete internally. Refuse it before the
        # uniqueness conflict can remove an immutable snapshot.
        conn.execute(f"""CREATE TRIGGER IF NOT EXISTS trg_{table}_replace_v2
            BEFORE INSERT ON {table} WHEN EXISTS (SELECT 1 FROM {table} p WHERE p.room_id=NEW.room_id
                AND p.producer_gateway_id=NEW.producer_gateway_id AND p.producer_epoch=NEW.producer_epoch
                AND p.disposition!='current')
            BEGIN SELECT RAISE(ABORT, 'historical work record is immutable'); END""")
    # A raw authority update by an older owner must also freeze old evidence.
    conn.execute("DROP TRIGGER IF EXISTS trg_work_authority_transition_v2")
    conn.execute(f"""CREATE TRIGGER IF NOT EXISTS trg_work_authority_transition_v3
        AFTER UPDATE OF authority_gateway_id,authority_epoch ON hosted_rooms BEGIN
        UPDATE {SOURCE_TABLE} SET disposition='historical' WHERE room_id=NEW.room_id AND disposition='current'
            AND (producer_gateway_id!=NEW.authority_gateway_id OR producer_epoch!=NEW.authority_epoch);
        END""")


def validate_stored_locked(conn, table, row):
    """Validate the consumed row; invalidate only its unchanged current version.

    The savepoint joins the caller's write transaction. Historical rows are never rewritten.
    """
    try:
        return validate_stored(row)
    except InvalidStoredWorkRecord:
        if row["disposition"] == "current":
            # Match all examined values, not merely a key that may since have
            # been replaced. IS preserves NULL/BLOB distinctions in old stores.
            fields = list(row.keys())
            where = " AND ".join(f'"{k}" IS ?' for k in fields)
            conn.execute("SAVEPOINT work_record_invalidate")
            try:
                conn.execute(f"UPDATE {table} SET disposition='invalid' WHERE {where}", [row[k] for k in fields])
            except BaseException:
                conn.execute("ROLLBACK TO work_record_invalidate")
                conn.execute("RELEASE work_record_invalidate")
                raise
            conn.execute("RELEASE work_record_invalidate")
        raise


# Upserts the current record of its scope after the budget check.
def save_locked(conn, table, record):
    data = encode(record)
    fields = ["room_id", "producer_gateway_id", "producer_epoch", "revision", "digest", "record_json", "disposition"]
    values = [*scope(record), record["revision"], record["digest"], data, "current"]
    keys = fields[:3]
    _budget(conn, table, dict(zip(fields, values)))
    updates = ','.join(f'{k}=excluded.{k}' for k in fields if k not in keys)
    conn.execute(f"INSERT INTO {table} ({','.join(fields)}) VALUES ({','.join('?' for _ in fields)}) "
                 f"ON CONFLICT({','.join(keys)}) DO UPDATE SET {updates}", values)


# Refuses every insert, update and delete on the invalid-evidence table.
def _invalid_guards(conn):
    # There is no reviewed retirement grant in this runtime. Opaque evidence
    # cannot acquire a first-writer owner or be reclaimed by an ordinary writer.
    for operation in ("INSERT", "UPDATE", "DELETE"):
        conn.execute(f"""CREATE TRIGGER IF NOT EXISTS trg_work_invalid_{operation.lower()}
            BEFORE {operation} ON {INVALID_TABLE}
            BEGIN SELECT RAISE(ABORT, 'invalid work evidence is immutable'); END""")
```

### 4.4 `<home>/cron/executions.db`

Opened with `synchronous=FULL` and the ledger busy timeout; the same file holds the delivery outbox and incidents.

#### executions

Source: `cron/executions.py:73-114`

```sql
CREATE TABLE IF NOT EXISTS executions (
             id TEXT PRIMARY KEY,
             job_id TEXT NOT NULL,
             source TEXT NOT NULL,
             process_id TEXT NOT NULL,
             pid INTEGER NOT NULL,
             process_started_at INTEGER,
             status TEXT NOT NULL CHECK(status IN
               ('claimed','running','completed','failed','unknown','cancelled','missed')),
             handoff_pending INTEGER NOT NULL DEFAULT 0,
             handoff_started_at REAL,
             claimed_at TEXT NOT NULL,
             started_at TEXT,
             finished_at TEXT,
             error TEXT
           );
-- added by ALTER TABLE when absent: delivery_outcome TEXT, scheduled_instant TEXT, progress_at TEXT, owed_obligation TEXT
CREATE INDEX IF NOT EXISTS idx_executions_job_claimed ON executions(job_id, claimed_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS idx_executions_status_claimed ON executions(status, claimed_at DESC, id DESC);
CREATE INDEX IF NOT EXISTS idx_executions_occurrence ON executions(job_id, scheduled_instant) WHERE status='completed';
```

#### deliveries

Source: `cron/delivery_queue.py:108-140`

```sql
CREATE TABLE IF NOT EXISTS deliveries (
             execution_id TEXT PRIMARY KEY,
             job_json TEXT NOT NULL,
             content TEXT NOT NULL,
             for_failure INTEGER NOT NULL DEFAULT 0,
             status TEXT NOT NULL CHECK(status IN
               ('pending','delivering','delivered','failed','unknown','suppressed')),
             owner_process_id TEXT,
             owner_pid INTEGER,
             owner_started_at INTEGER,
             created_at TEXT NOT NULL,
             finished_at TEXT,
             error TEXT
           );

CREATE TABLE IF NOT EXISTS delivery_tombstones (
             execution_id TEXT PRIMARY KEY,
             terminal_status TEXT NOT NULL CHECK(terminal_status IN
               ('delivered','failed','unknown','suppressed')),
             finished_at TEXT
           );
```

#### cron_incidents

Source: `cron/incidents.py:76-104`

```sql
CREATE TABLE IF NOT EXISTS cron_incidents (
             id            TEXT PRIMARY KEY,
             job_id        TEXT NOT NULL,
             error_sig     TEXT NOT NULL,
             state         TEXT NOT NULL,
             failure_type  TEXT NOT NULL DEFAULT 'unknown',
             first_seen_at TEXT NOT NULL,
             last_seen_at  TEXT NOT NULL,
             acked_at      TEXT,
             alerted_at    TEXT,
             closed_at     TEXT,
             error         TEXT NOT NULL,
             output_file   TEXT
           );
CREATE INDEX IF NOT EXISTS idx_cron_incidents_job ON cron_incidents(job_id);
CREATE INDEX IF NOT EXISTS idx_cron_incidents_state ON cron_incidents(state);
```

### 4.5 `<home>/cron/notepad.db`

#### cron_notepad

Source: `cron/notepad.py:47-58`

```sql
CREATE TABLE IF NOT EXISTS cron_notepad (
             job_id TEXT NOT NULL,
             key TEXT NOT NULL,
             value TEXT NOT NULL,
             updated_at TEXT NOT NULL,
             PRIMARY KEY (job_id, key)
           );
```

### 4.6 Kanban board database (`kanban.db`, one per board)

#### Declared schema

Source: `hermes_cli/kanban_db.py:777-991`

```sql
CREATE TABLE IF NOT EXISTS tasks (
    id                   TEXT PRIMARY KEY,
    title                TEXT NOT NULL,
    body                 TEXT,
    assignee             TEXT,
    status               TEXT NOT NULL,
    priority             INTEGER DEFAULT 0,
    created_by           TEXT,
    created_at           INTEGER NOT NULL,
    started_at           INTEGER,
    completed_at         INTEGER,
    workspace_kind       TEXT NOT NULL DEFAULT 'scratch',
    workspace_path       TEXT,
    branch_name          TEXT,
    -- Optional link to a first-class Project (hermes_cli/projects_db). When set,
    -- the task's worktree is anchored under the project's primary repo with a
    -- deterministic branch name instead of a random wt/<task-id> fallback.
    project_id           TEXT,
    claim_lock           TEXT,
    claim_expires        INTEGER,
    tenant               TEXT,
    result               TEXT,
    idempotency_key      TEXT,
    -- Unified consecutive-failure counter. Incremented on spawn
    -- failure, timeout, or crash; reset only on successful completion.
    -- The circuit breaker in _record_task_failure trips when this
    -- exceeds DEFAULT_FAILURE_LIMIT consecutive non-successes.
    consecutive_failures INTEGER NOT NULL DEFAULT 0,
    worker_pid           INTEGER,
    -- Restart-stable fingerprint of worker_pid ("<boot/instantiation epoch>|<start time>",
    -- kanban_db_dispatch._process_fingerprint) recorded at spawn: liveness and kills require pid
    -- AND fingerprint to agree, so a PID recycled after a reboot is never read as our worker or
    -- signalled. NULL = legacy row (pre-fingerprint spawn); 'unverified' = capture failed at
    -- spawn (held while live, never signalled). Column keeps its INTEGER affinity for the
    -- start-time-only integer values older rows carry.
    worker_started_at    INTEGER,
    -- Short excerpt of the most recent failure's error text.
    last_failure_error   TEXT,
    max_runtime_seconds  INTEGER,
    last_heartbeat_at    INTEGER,
    -- Pointer into task_runs for the currently-active run (NULL if no
    -- run is in-flight). Denormalised for cheap reads.
    current_run_id       INTEGER,
    -- Forward-compat for v2 workflow routing. In v1 the kernel writes
    -- these when the task is opted into a template but otherwise ignores
    -- them; the dispatcher doesn't consult them for routing yet.
    workflow_template_id TEXT,
    current_step_key     TEXT,
    -- Force-loaded skills for the worker on this task, stored as JSON.
    -- Passed to the worker via `--skills`. NULL or empty array = no extras.
    skills               TEXT,
    -- Per-task model override. When set, the dispatcher passes -m <model>
    -- to the worker, overriding the profile's default model. NULL = use
    -- the profile default.
    model_override       TEXT,
    -- Provider the model override belongs to. When set (alongside
    -- model_override), the dispatcher passes --provider <name> so the
    -- worker resolves the model against the right backend instead of the
    -- profile's configured provider. NULL = profile provider.
    provider_override    TEXT,
    -- Per-task reasoning effort for the worker (minimal|low|medium|high|
    -- xhigh|max|ultra, or 'none' for thinking off). When set, the dispatcher
    -- passes --reasoning <level> so the worker runs at that depth regardless
    -- of the profile's agent.reasoning_effort. NULL = profile setting.
    reasoning_effort     TEXT,
    -- Per-task override for the consecutive-failure circuit breaker.
    -- The value is the failure count at which the breaker trips — e.g.
    -- ``max_retries=1`` blocks on the first failure. NULL (the common
    -- case) falls through to the dispatcher-level ``kanban.failure_limit``
    -- config and then ``DEFAULT_FAILURE_LIMIT``.
    max_retries          INTEGER,
    -- When 1, the dispatched worker runs in a Ralph-style goal loop: an
    -- auxiliary judge re-evaluates the worker's response against the
    -- card title/body after each turn and feeds a continuation prompt
    -- back into the SAME session until the judge agrees the work is done
    -- or ``goal_max_turns`` is exhausted. NULL/0 = classic single-shot
    -- worker (the default).
    goal_mode            INTEGER NOT NULL DEFAULT 0,
    -- Goal-loop turn budget for ``goal_mode`` workers. NULL = use the
    -- goals-engine default.
    goal_max_turns       INTEGER,
    -- Originating chat/agent session id when the task was created from
    -- inside an agent loop that propagated ``HERMES_SESSION_ID``. NULL
    -- for tasks created from the CLI, dashboard, or any path that doesn't
    -- set the env var, and for an id with no ``sessions`` row in this
    -- profile's state.db (kanban_create verifies before stamping). Indexed
    -- so per-session list queries stay cheap on larger boards.
    session_id           TEXT,
    -- Typed block reason set by ``block_task`` (one of VALID_BLOCK_KINDS, or
    -- NULL for legacy/un-typed blocks). Drives routing: ``dependency`` never
    -- sits in ``blocked`` (goes to ``todo`` for parent-gating); the others go
    -- to ``blocked`` for a human. Preserved across unblock so a re-block for
    -- the SAME kind can be recognised as a loop.
    block_kind           TEXT,
    -- Unblock-loop counter. Incremented each time a task is re-blocked for the
    -- same truly-blocked reason after having been unblocked. When it reaches
    -- BLOCK_RECURRENCE_LIMIT the task is routed to ``triage`` instead of
    -- ``blocked`` so a cron can't spin it forever. Reset to 0 only on a
    -- successful completion — NOT on unblock (resetting on unblock is exactly
    -- the amnesia that let the loop run unbounded).
    block_recurrences    INTEGER NOT NULL DEFAULT 0,
    -- Wake deadline (epoch) set by ``schedule_task`` from ``--until`` / a
    -- SCHEDULED_UNTIL marker; the dispatcher tick wakes due parks. NULL =
    -- event-park, woken only by unblock.
    scheduled_until      INTEGER
);

CREATE TABLE IF NOT EXISTS task_links (
    parent_id  TEXT NOT NULL,
    child_id   TEXT NOT NULL,
    PRIMARY KEY (parent_id, child_id)
);

CREATE TABLE IF NOT EXISTS task_comments (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id    TEXT NOT NULL,
    author     TEXT NOT NULL,
    body       TEXT NOT NULL,
    created_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS task_events (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id    TEXT NOT NULL,
    run_id     INTEGER,
    kind       TEXT NOT NULL,
    payload    TEXT,
    created_at INTEGER NOT NULL
);

-- Historical attempt record. Each time the dispatcher claims a task, a
-- new row is created here; claim state, PID, heartbeat, runtime cap,
-- and structured summary all live on the run, not the task. Multiple
-- rows per task id when the task was retried after crash/timeout/block.
-- v2 of the kanban schema will use ``step_key`` to drive per-stage
-- workflow routing; in v1 the column is nullable and unused (kernel
-- ignores it).
CREATE TABLE IF NOT EXISTS task_runs (
    id                  INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id             TEXT NOT NULL,
    profile             TEXT,
    step_key            TEXT,
    status              TEXT NOT NULL,
    -- status: running | done | blocked | crashed | timed_out | failed | released
    claim_lock          TEXT,
    claim_expires       INTEGER,
    worker_pid          INTEGER,
    -- Spawn-time start fingerprint of worker_pid (see tasks.worker_started_at). Retained with
    -- worker_pid after the run ends so a worker that outlives its terminal transition can
    -- still be found and reaped; NULL = legacy row, never signalled.
    worker_started_at   INTEGER,
    max_runtime_seconds INTEGER,
    last_heartbeat_at   INTEGER,
    started_at          INTEGER NOT NULL,
    ended_at            INTEGER,
    outcome             TEXT,
    -- outcome: completed | blocked | crashed | timed_out | spawn_failed |
    --          gave_up | reclaimed | (null while still running)
    summary             TEXT,
    metadata            TEXT,
    error               TEXT
);

-- Files attached to a task (PDFs, images, source documents). The blob
-- lives on disk under ``attachments_root(board)/<task_id>/<stored_name>``;
-- this row carries metadata + the absolute ``stored_path`` so the
-- dashboard can list/download and ``build_worker_context`` can surface
-- the absolute path to the worker (which has full file-tool access). See
-- #35338.
CREATE TABLE IF NOT EXISTS task_attachments (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id      TEXT NOT NULL,
    filename     TEXT NOT NULL,
    stored_path  TEXT NOT NULL,
    content_type TEXT,
    size         INTEGER NOT NULL DEFAULT 0,
    uploaded_by  TEXT,
    created_at   INTEGER NOT NULL
);

-- Subscription from a gateway source (platform + chat + thread) to a
-- task. The gateway's kanban-notifier watcher tails task_events and
-- pushes ``completed`` / ``blocked`` / ``spawn_auto_blocked`` events to
-- the original requester so human-in-the-loop workflows close the loop.
CREATE TABLE IF NOT EXISTS kanban_notify_subs (
    task_id       TEXT NOT NULL,
    platform      TEXT NOT NULL,
    chat_id       TEXT NOT NULL,
    thread_id     TEXT NOT NULL DEFAULT '',
    user_id       TEXT,
    user_id_alt   TEXT,
    chat_type     TEXT,
    notifier_profile TEXT,
    delivery_mode TEXT NOT NULL DEFAULT 'notify',
    delivery_metadata TEXT,
    created_at    INTEGER NOT NULL,
    last_event_id INTEGER NOT NULL DEFAULT 0,
    last_ping_event_id INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (task_id, platform, chat_id, thread_id)
);

CREATE INDEX IF NOT EXISTS idx_tasks_status          ON tasks(status);
CREATE INDEX IF NOT EXISTS idx_links_child           ON task_links(child_id);
CREATE INDEX IF NOT EXISTS idx_links_parent          ON task_links(parent_id);
CREATE INDEX IF NOT EXISTS idx_comments_task         ON task_comments(task_id, created_at);
CREATE INDEX IF NOT EXISTS idx_events_task           ON task_events(task_id, created_at);
CREATE INDEX IF NOT EXISTS idx_runs_task             ON task_runs(task_id, started_at);
CREATE INDEX IF NOT EXISTS idx_runs_status           ON task_runs(status);
CREATE INDEX IF NOT EXISTS idx_attachments_task      ON task_attachments(task_id, created_at);
CREATE INDEX IF NOT EXISTS idx_notify_task           ON kanban_notify_subs(task_id);
```

#### Indexes added after column reconciliation

Source: `hermes_cli/kanban_db_connect.py:975-1029`

```sql
CREATE INDEX IF NOT EXISTS idx_tasks_assignee_status ON tasks(assignee, status);
CREATE INDEX IF NOT EXISTS idx_tasks_tenant ON tasks(tenant);
CREATE INDEX IF NOT EXISTS idx_tasks_idempotency ON tasks(idempotency_key);
CREATE INDEX IF NOT EXISTS idx_tasks_session_id ON tasks(session_id);
CREATE INDEX IF NOT EXISTS idx_events_run ON task_events(run_id, id);
CREATE INDEX IF NOT EXISTS idx_events_non_heartbeat ON task_events(task_id, id) WHERE kind != 'heartbeat';
```

### 4.7 `HERMES_HOME` layout

Sources: `hermes_cli/home_layout.py:54-87`, `hermes_cli/home_data_layout.py:47-72`, `hermes_constants.py:345-700`. `<root>` is the default home; a named profile is `<root>/profiles/<name>/` with the same layout.

```
<home>/
  config.yaml  .env  .op.env  auth.json  SOUL.md  profile.yaml  proxy_token
  state.db  state.db-wal  state.db-shm  state.db.retired-wal-*     # 0600
  sessions/            sessions.json (legacy route mirror), <id>.json|.jsonl, session_<id>.json,
                       request_dump_<id>_*.json, saved/
  memories/  skills/  plugins/  skins/  hooks/  pairing/  scripts/
  logs/                agent.log errors.log gateway.log gui.log scratch-prune.log curator/
  cron/                jobs.json .jobs.lock .tick.lock ticker_heartbeat ticker_last_success
                       executions.db notepad.db suggestions.json output/<job_id>/<ts>.md external-workers/
                       usage_audit.jsonl inflight_forced_releases.jsonl
  cache/               images audio videos documents screenshots web exec delegation piper-voices
                       scratch/ spillover/ pruned/
  platforms/           pairing/ whatsapp/session/ whatsapp_cloud/media/ matrix/store/
  backups/ (backups/config/)  vault/  mcp-tokens/  webapp/  browser-profile/  runtime/
  downloads/connectors/  sticker_cache.json  gateway.pid  processes.json  channel_directory.json
  channel_aliases.json  response_store.db  runs_idempotency.db  verification_evidence.db
  telemetry/shared_metrics/metrics.sqlite3
<root> only:
  profiles/<name>/   profiles/.deleted/<name>   active_profile   shared-state.db
  hosted-room-attachments/   kanban.db   kanban/{current,boards/<slug>/,workspaces,attachments,logs}
  .disk_reserve   models/  runtimes/  node/
```

Legacy directory names that are honoured when already populated: `image_cache`, `audio_cache`, `video_cache`, `document_cache`, `browser_screenshots`, `web_cache`, `exec_spill`, `delegation_cache`, `piper_voices_cache`, `pairing`, `whatsapp/session`, `whatsapp_cloud/media`, `matrix/store`.
Secret caches: `bws_cache.json`, `bws_cache.enc.json`, `op_cache.json`, `photon-sidecar.json`. Protected from tools: `state.db`, `sessions`, `browser-profile`, `webapp` and the credential directories (`mcp-tokens`, `vault`, pairing, WhatsApp session, Matrix store, `backend_migration`).
Files written by other areas are listed only so that this area's layout code does not collide with them.

### 4.8 Locks, leases, claims

| what | where | holder / fence | lifetime |
|---|---|---|---|
| write transaction | every SQLite store | `BEGIN IMMEDIATE`, jittered retry | patience 20 s / 60 s / 0.5 s |
| compression lock | `compression_locks(session_id)` | `pid=<n>:pidns=<ino>:turn=…` | TTL 300 s, refreshed; dead pid reclaimed |
| turn lease | `session_turn_leases(conversation_id)` | same string | TTL 300 s; swept 24 h after expiry |
| runtime authority | `state.db` epoch + session generation | integer fence on every write | until the next owner raises the epoch |
| delegation delivery claim | `async_delegations` | claim id | stale after 300 s |
| cron tick | `cron/.tick.lock` | file lock | one tick |
| cron store | `cron/.jobs.lock` + per-job fire lock | file lock | 30 s acquire timeout |
| cron fire claim / one-shot run claim | fields in `jobs.json` | owner string | 300 s (+60 s skew) / 1800 s default, heartbeated |
| kanban claim | `tasks.claim_lock`, `claim_expires` | claim string, pid + start time | 15 min, heartbeated |
| hosted room driver | `hosted_room_driver_leases` | gateway id + process generation | about 15 s heartbeat |
| FTS rebuild / repair | lock files beside `state.db` | `flock` | 120 s acquire timeout |

Holder strings: `process_identity.py:40,95-172`. A TTL row may be reclaimed early only when the holder is structured, in this pid namespace and provably dead.

### 4.9 WAL and retention settings

`journal_mode=WAL` (config `database.journal_mode`), fallbacks to `DELETE` as listed in §3 (`sqlite_support.py:37-165`); `journal_size_limit` 64 MiB; writer `foreign_keys=ON`; PASSIVE checkpoint every 50 writes and never TRUNCATE while another holder may exist; kanban checkpoints every 300 s; the cron ledger uses `synchronous=FULL` and busy timeout 30 s (`cron/executions.py:34-49`). Optional pragmas come from `database.*` (`sqlite_support.py:729-791`).

Retention in one place: sessions (opt-in, 90 days; `hermes_cli/config_defaults.py:2180-2200`), completed cron one-shots 7 days, cron output 50 files per job, delegations 7 days / 50 rows, obligations 7 days / 500 rows, admission exact-retry 7 days, resumable subagents 7 days after expiry, disbanded rooms 90 days, terminal room tasks 30 days, done kanban subscriptions 30 days, corrupt kanban backups 10, scratch 24 h idle.

### 4.10 `cron/jobs.json`

`{"jobs": [job, …], "updated_at": "<ISO-8601 with offset>"}` (`cron/jobs.py:1575-1592`). A new job record (`cron/jobs.py:1878-1924`):

```json
{"id":"<12 hex>","name":"…","prompt":"…","skills":[],"skill":null,"model":null,"provider":null,
 "base_url":null,"script":null,"no_agent":false,"monitor_script":null,"monitor_url":null,
 "monitor_state":null,"context_from":null,
 "schedule":{"kind":"once","run_at":"<ISO>","display":"once at 2026-02-03 14:00"},
 "schedule_display":"…","repeat":{"times":null,"completed":0},"enabled":true,"state":"scheduled",
 "paused_at":null,"paused_reason":null,"created_at":"<ISO>","next_run_at":"<ISO>","last_run_at":null,
 "last_status":null,"last_error":null,"last_delivery_error":null,"last_delivery_unverified":null,
 "last_failure":null,"failure_streak":0,"deliver":"local","origin":null,"enabled_toolsets":null,
 "workdir":null}
```

`schedule` is one of `{"kind":"once","run_at",…}`, `{"kind":"interval","minutes",…}`, `{"kind":"cron","expr",…}`, each with `display` (`cron/jobs.py:774-857`). Present only when set: `attach_to_session, reasoning_effort, failure_deliver, interpreter, timezone, grace_minutes, jitter_seconds, catch_up, wrap_response, paused_draft, owner_plugin` (`cron/jobs.py:1914-1922`). Written at run time: `run_claim` (`{by, at}`), `fire_claim`, `pending_slot`, `manual_run_at`, `manual_run_prompt`, `manual_run_restore_at`, `last_dispatch`, `last_fire_error`, `preflight_alerted`, `quota_hold_until`, `quota_hold_cron_expr`, `canonical_completions` (`cron/jobs.py:2242-2300,3248-3290`, `cron/extra_fire.py:13-65`, `cron/quota_hold.py:29-30`, `cron/delivery_outcome.py:51`). Sub-records: `fire_claim` = `{"at","by"}` with `by` = `<machine id>:<uuid4 hex>` (`cron/jobs.py:2808`); `pending_slot` = `{"scheduled_at","at","by"}` (`cron/occurrences.py:222-226`); `last_dispatch` = `{"scheduled_at","dispatched_at","lateness_seconds","kind": on_time|late|catch_up}` (`cron/jobs.py:3278-3284`). The machine id is `HERMES_MACHINE_ID`, else `hostname:pid` (`cron/jobs.py:2740-2751`). `run_claim` can be `{"outage": true}` or null (`cron/jobs.py:2455,2696`); read `cron/jobs.py:3255-3270` for its full claim shape.

Suggested jobs live in `<home>/cron/suggestions.json`; an unreadable or malformed file is logged and read as empty (`cron/suggestions.py:47-70`). UNKNOWN: its record fields (not read).

### 4.11 Other files other parts read

- Session export: one object per session = the `sessions` row plus `messages` (wire rows) and `timings`; a lineage export is the tip's object with `segments`, `lineage_session_ids`, `message_count`, `messages`, `timings` (`persistence/housekeeping/maintenance.py:344-360`). Import takes the same objects (`persistence/sqlite/housekeeping/_portability.py:270-300`).
- Rescue file `<sessions>/<id>.jsonl`: one message dict per line, `ensure_ascii=False`, non-dicts as `{"content": "…"}` (`session_rescue.py`).
- `sessions/sessions.json`: legacy mirror of `gateway_routing` keyed by session key, with a leading `_`-prefixed README entry that loaders skip; off with `gateway.write_sessions_json: false` (`gateway/session_persistence.py:30-46`).
- `state_meta` keys: `sessions_list_revision`, `store_instance_id`, `store_created_at_utc`, `db_file_generation`, `fts_storage_version`, `fts_stale`, `fts_rebuild_high_water`, `fts_rebuild_progress`, `fts_rebuild_deferral`, `fts_optimize_available`, `fts_self_repair`, `last_auto_archive`, `last_auto_prune`, `last_vacuum`, `telegram_dm_topic_schema_version`, `gateway.local_policy.v1:*`, `kanban_worker_source_retagged:<root>`, `provider_outage:<…>`.
- Transcript cursor: unpadded base64url JSON `["m1", position, row_id, view, lineage_tag]` (`persistence/conversation/messages.py:880-986`).

## 5. Interfaces

Signatures below are the upstream names; they say what crosses the boundary, not how the port must spell it.

**Offered to other areas**

| provided | upstream signature | used by |
|---|---|---|
| Home and profile | `get_hermes_home()`, `get_default_hermes_root()`, `set/reset_hermes_home_override`, `display_hermes_home()`, `get_hermes_dir(new, old)`, `mkdir_under_hermes_home`, `get_subprocess_home`, `is_managed` (`hermes_constants*.py`) | every area |
| Scope | `Principal`, `Fence`, scope push/pop/carry (`hermes_scope.py:37-348`) | gateway, agent, server |
| Time, YAML, log | `hermes_time.now()`, `hermes_yaml.safe_load/safe_dump`, logging setup by mode | every area |
| Files and URLs | `atomic_write_text/bytes`, `atomic_json_write`, `atomic_roundtrip_yaml_save/patch`, `is_safe_url`, `create_ssrf_safe_client`, `strip_ansi`, `strip_unicode_tags` (`utils/`) | config, tools, web, platforms |
| Store doors | `open_persistence(scope)`, `open_persistence_reader(target, patience_s)`, `open_store_admin(path, read_only)` (`persistence_assembly.py`) | agent, cli, gateway, tui, server |
| Repositories | `SessionRepository`, `MessageRepository`, `SessionSearch`, `UsageRepository`/`UsageAnalytics`, `LineageRepository`, `AdmissionRepository`, `SessionRuntimeRepository`, `SessionBindingRepository`, `CoordinationRepository`+`SubagentLedger`, `WorkerExecutionRepository`, routing and hosted-room repositories, state_meta, profile identity (`persistence/*/`) | agent, gateway, cli, tui, server |
| Pure rules | `session_rules.turns` (message repair, markers), `recovery`, `session_ids`, `display_kinds` | agent-core (loop and compression) |
| Cron | `create_job(...)`, `update_job`, `pause/resume/trigger/remove_job`, `list_jobs`, `resolve_job_ref`, `parse_schedule`, `tick()`, scheduler provider start (`cron/jobs.py`, `cron/scheduler*.py`), `plugin_api` | cli, gateway, dashboard, tools, plugins |
| Kanban | board/task operations (`hermes_cli/kanban_db*.py`), `/kanban`, `kanban_*` tool handlers, dispatcher tick, plugin API routes | cli, gateway, tui, server, agent |

**Needed from other areas** (from the upstream imports)

| needed | upstream source | owner area (likely) |
|---|---|---|
| config loading with managed overlay, effective settings | `hermes_cli.config`, `config_effective`, `config_backend`, `managed_scope` | cli / config |
| profiles list and resolution | `hermes_cli.profiles` | cli |
| secret redaction and profile secret scope | `agent.redact`, `agent.secret_scope` | agent-core |
| run one agent turn with a toolset, skills, MCP | `run_agent`, `tools.toolsets`, `hermes_cli.runtime_provider`, `hermes_cli.auth` | agent-core, llm, tools |
| deliver a message, home channels, platform capabilities | `gateway.delivery`, `gateway.config`, `gateway.session_context` | gateway, platforms |
| talk to / claim ownership of the running gateway | `hermes_cli.gateway_client`, `gateway.runtime_ownership`, `gateway.status` | gateway |
| safe read-only SQLite inspection, projects DB | `hermes_cli.sqlite_safe_read`, `hermes_cli.sqlite_util`, `hermes_cli.projects_db` | **belongs with this area** (cron and persistence depend on it); UNKNOWN whether another brief already owns them |
| auxiliary LLM calls (titles, specify, decompose, estimate) | `agent.auxiliary_client` (used by kanban triage) | llm |
| delegation context fence | `agent.delegation_context` | agent-core |
| plugin hooks (`on_session_delete`, lifecycle, blueprints) | `hermes_cli.lifecycle`, plugin host | tools / plugins |

`hermes_cli/{home_layout,config_home,home_data_layout,sqlite_util,sqlite_safe_read}.py`, `tools/cronjob_tools.py`, `hermes_cli/cron.py`, `hermes_cli/subcommands/cron.py` and `hermes_cli/web_server_cron.py` carry behaviour listed above but are **outside this brief's file list**: the orchestrator should make sure exactly one area claims each.

## 6. Outside dependencies

| library | used for | replacement |
|---|---|---|
| `sqlite3` (CPython, system SQLite) | all stores | `bsqlite` / `sql.sqlite`, **with the gaps below** |
| SQLite FTS5 `trigram` tokenizer | `messages_fts_trigram`, CJK and substring search (`persistence/sqlite/_schema_ddl.py:965-1000`) | GAP: `bsqlite` FTS5 accepts only `unicode61`/`porter` (`pkg/bsqlite/README.md:59`; no "trigram" in its sources). Smallest close: add the trigram tokenizer to `pkg/bsqlite`; else serve those queries by scanning rows (the contract allows substring fallback) and never create the table |
| SQL `snippet()` | search snippets (`persistence/sqlite/conversation/_store/search.py:499,936`) | GAP: only `bm25` is recognised (`pkg/bsqlite/sql.blood:1007`). Smallest close: build the `>>>…<<<` excerpt in Blood |
| `WITH RECURSIVE` | lineage, continuation and routing walks (17 occurrences, e.g. `persistence/sqlite/_schema_ddl.py:88`, `persistence/sqlite/conversation/_store/sessions.py:48`, `hermes_cli/kanban_db.py:3624`) | GAP: listed unsupported (`pkg/bsqlite/README.md:59`). Smallest close: walk in Blood inside one read transaction, or add it to `bsqlite` |
| `json_group_array` / `json_group_object` | 6 uses | GAP: unsupported. Aggregate in Blood |
| general correlated subqueries, `ATTACH`, `VACUUM INTO`, `EXPLAIN` | listings, admin and repair SQL | GAP: unsupported. Audit every statement against `bsqlite` before porting it; rewrite as joins |
| `sqlite3` online backup API and `sqlite3` CLI `.recover` | snapshots, salvage | GAP: none found in `bsqlite`. Snapshot = copy under a read transaction + checkpoint; salvage = page walker over `bsqlite` internals |
| POSIX `fcntl`/`flock` | cron, kanban, repair locks | `std` file locks (`std.os.FlockMode`) |
| `ruamel.yaml` | YAML 1.1 read, comment-preserving edit | `yaml` is YAML **1.2.2** (early). GAP: add 1.1 boolean resolution on top and a comment-preserving editor |
| `croniter` | cron expressions, month/day names, next run | `schedule` (5-field POSIX cron, names, Vixie day rule). Upstream also accepts 6 fields (`cron/jobs.py:818-822`): GAP for seconds field, small |
| `zoneinfo` | IANA zones | `time` |
| `logging` + handlers, `concurrent-log-handler` | log files, rotation | `std.Log` with `log` sinks; size rotation and per-profile routing UNKNOWN in `log` (check before writing) |
| `psutil`, `/proc`, libproc, Restart Manager | holder detection, process liveness, kill trees | `std.sys.Fs`/`Process` on Linux; GAP for macOS and Windows probes |
| `httpx`, `aiohttp`, `httpcore` | guarded HTTP client, monitor URL, attach-by-URL | `http` + `http.tls` (unaudited). GAP: connect-time IP pinning hook; verify `http` lets the caller choose the dialed address |
| `ipaddress`, `idna` | SSRF rules, IDNA hosts | `std.url`; GAP: IDNA/punycode UNKNOWN, IP range tables written in Blood |
| `hashlib`, `uuid`, `secrets`, `base64` | digests, ids, cursors | `std.hash`, `std.crypto` (unaudited), `std.encoding`, `std.sys.Random` |
| `difflib` | monitor diffs | `diff` (FFI, already Blood's) |
| `jsonschema` | tool argument validation | UNKNOWN: no validator found in the package list; check `std.json` |
| `subprocess`, process groups | cron scripts, workers, git | `std.sys.Process`; PTY not needed here |
| `pywin32`, `ctypes` Windows APIs | ACL repair, app resolution | GAP (Windows only): stub with "not ported yet" until Windows ships |
| FastAPI / Pydantic | kanban dashboard routes | `http` routing |

`bsqlite` also refuses expression indexes on write and caps one WAL generation at 262144 frames (`pkg/bsqlite/README.md`); long migrations and VACUUM of large stores must stay under it.

## 7. Oracles

Best first (paths under upstream `tests/`):

1. `contracts/conversation/`, `contracts/authority/`, `contracts/core/`, `contracts/housekeeping/`, `contracts/gateway/`, `contracts/workers/` (backend-neutral behaviour of every repository verb; `contracts/_reference/` is a reference implementation)
2. `persistence_sqlite/core/test_runtime_schema.py`, `test_schema_folder.py`, `test_fts_*.py`, `persistence_sqlite/admin/`
3. `cron/test_jobs.py`, `test_catchup_policy.py`, `test_cron_timezone_migration_catchup.py`, `test_cron_script.py`, `test_cron_*delivery*.py`, `test_delivery_queue*.py`, `cron/*lifecycle_guard*`
4. `hermes_cli/test_kanban_*.py` (about 100 files; start with `test_kanban_db.py`, `test_kanban_core_functionality.py`, `test_kanban_workflow.py`, `test_kanban_diagnostics.py`), `tools/test_kanban_tools.py`
5. `utils/test_url_safety*.py`, `test_roundtrip_yaml_*.py`, `test_atomic_*.py`, `test_spill_safety.py`, `test_path_safety.py`
6. `test_hermes_constants.py`, `test_hermes_logging.py`, `test_hermes_yaml.py`, `hermes_platform/`, `session_rules/`

Also replay: a `state.db`, `kanban.db` and `jobs.json` produced by upstream in a temp home (generate them outside the port tree) opened by the port and compared row by row.

## 8. Slices

Line estimates are Blood product lines without tests, roughly 0.5–0.8 of the upstream lines they replace. `packages/base` and `packages/store` exist; the other directory names are proposals for the orchestrator.

| # | slice | owned Blood paths | checklist | needs | est. lines |
|---|---|---|---|---|---:|
| S0 | **SQLite gaps**: recursive-walk strategy, trigram tokenizer, snippet, feature audit of §4 DDL against `bsqlite` | `packages/store/compat/` (tokenizer work is in Blood's `bsqlite`, outside this repo: report it) | 138-139 | — | 1500 |
| S1 | home, profiles, scratch, managed mode, scope | `packages/base/{home,scratch,scope}*` | 001-034 | — | 3000 |
| S2 | time, YAML (1.1 + round-trip), logging | `packages/base/{time,yaml,log}*` | 035-050 | S1 | 3000 |
| S3 | files, paths, text, env, process identity, disk reserve | `packages/base/{files,path,text,env,process,disk}*` | 051-054, 231-241, 253-258 | S1 | 1800 |
| S4 | URL safety and guarded HTTP | `packages/base/url*` or `packages/net/` | 242-252 | S3 | 1200 |
| S5 | platform facts and resolution | `packages/platform/` | 259-262 | S3 | 1500 |
| S6 | SQLite opening, holder, write/read pool, errors, schema + reconcile | `packages/store/{sqlite,schema,errors}*` | 055-089, 188-190 | S0, S3 | 5000 |
| S7 | sessions, titles, lineage, session rules (ids, sources) | `packages/store/{sessions,titles,lineage}*` | 090-114, 148-151 | S6 | 6000 |
| S8 | messages, transcript, compaction, replay rules | `packages/store/{messages,rules}*` | 115-132 | S7; agree `session_rules.turns` with agent-core | 8000 |
| S9 | search and usage accounting | `packages/store/{search,usage}*` | 133-137, 140-147 | S8, S0 | 3000 |
| S10 | admissions, runtime, bindings, locks, obligations, delegation, workers | `packages/store/{authority,workers}*` | 152-187 | S7, S8 | 9000 |
| S11 | routing and hosted rooms | `packages/store/{routing,rooms}*` | 191-203 | S7, S10 | 5000 |
| S12 | retention, export/import, backup, doctor, repair, recovery, onboarding data | `packages/store/{retention,admin,portability}*` | 204-230, 402-403 | S7-S10 | 6000 |
| S13 | cron store and schedules, ledger, notepad | `packages/cron/{store,schedule,ledger,notepad}*` | 263-288, 404-405 | S2, S3, S6 | 4000 |
| S14 | cron firing, prompt, scripts, monitor | `packages/cron/{scheduler,prompt,script,monitor}*` | 289-316 | S13, S10; agent-core | 6000 |
| S15 | cron delivery, commands, tool, blueprints | `packages/cron/{delivery,cli,tool,blueprints}*` | 317-341 | S14; gateway | 5000 |
| S16 | kanban database, boards, workspaces, context | `packages/kanban/{db,boards,workspace,context}*` | 342-357 | S3, S6 | 5000 |
| S17 | kanban dispatcher and workers | `packages/kanban/{dispatch,worker,gateway}*` | 358-378 | S16, S10; agent-core, gateway | 6000 |
| S18 | kanban tools, CLI, notifications, triage, diagnostics, dashboard API | `packages/kanban/{tools,cli,notify,triage,diagnostics,api}*` | 379-401 | S16, S17; llm, server | 6000 |

Total about 86000 lines. S1–S5 can run in parallel. S0 must be answered before S6.

## 9. Traps

- **One first end wins, reset overrides.** `end_session` never overwrites an end stamp, except that a reset may promote a recoverable end (`persistence/conversation/sessions.py:976-991`). Automatic ends are not user closes.
- **Advance before dispatch.** Cron moves `next_run_at` before running and stamps `pending_slot`; "fixing" this to advance after the run turns a crash into a repeated side effect (`cron/jobs.py:2703-2750,3285-3297`).
- **A bare duration is recurring.** `30m` means every 30 minutes; only `in 30m` is once (`cron/jobs.py:843-857`).
- **Grace has a floor of 120 s** even for `grace_minutes: 0`, or every on-time run would count as missed (`cron/jobs.py:952-961`).
- **`[SILENT]` matching is positional**, not a substring test (`cron/scheduler.py:553-568`).
- **Saving jobs merges** jobs added by another process back in; a rewrite that trusts memory deletes them (`cron/jobs.py:1526-1600`).
- **Never TRUNCATE the WAL or switch journal mode while another process may hold the file**; never unlink `-wal`/`-shm` (`persistence/sqlite/_holder.py`, `persistence/sqlite/_state/dbfile.py:458-475`). Opening and closing a second descriptor on a locked database file drops POSIX locks (`persistence/sqlite/_state/lockguard.py`).
- **The compression lock and the turn lease are different keys**: lock per session row, lease per conversation (lineage root).
- **A dead pid in another pid namespace proves nothing**: such rows wait for TTL (`process_identity.py:95-172`).
- **Empty `.env` does not make a directory a profile**, and a tombstone beats every identity file; recreating a deleted profile's folder by a stale writer is the bug these guards exist for (`hermes_constants.py:485-700`).
- **Scoped settings must not be cached process-wide** under multiplexing (timezone, SSRF opt-out, fake-ip ranges) (`hermes_time.py:60-164`, `utils/url_safety.py:149-272`).
- **Exit codes 75 and 78 are protocol** between kanban worker and dispatcher.
- **`priority` sorts DESC** and `priority-desc` sorts ASC in kanban's sort table; this looks inverted and is copied as is (`hermes_cli/kanban_constants.py:29-40`).
- **Upstream databases.** The port drops old migrations, but a user's existing `state.db` may be at any older `SCHEMA_VERSION`: decide whether to open it (needs `_reconcile_columns` plus data migrations v16–v35) or to refuse with a clear message. Never open a newer one blindly (`session_rules/state_compat.py`). This is a design question for the orchestrator.
- **Two processes, two implementations.** If upstream and the port ever share a home, both must honour the same lock files, holder strings, epochs and triggers; triggers in the schema run in whichever engine writes.
