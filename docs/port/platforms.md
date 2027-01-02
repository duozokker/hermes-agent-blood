# Parity map: platforms (PLT)

Status: complete (every adapter in the pinned tree covered; open points are marked UNKNOWN or GAP). Line references are into the pinned upstream (commit 932ca7f). Short paths:
`base.py` = `gateway/platforms/base.py`; `tg/` = `plugins/platforms/telegram/`; other adapters are
named by their directory under `plugins/platforms/`.

## 1. Purpose

Every chat/network surface the gateway talks through: the adapters under `plugins/platforms/*` and
`gateway/platforms/*`, the WhatsApp Node bridge, and each adapter's setup flow and config bridge.
An adapter turns platform traffic into `MessageEvent`s and renders replies, media, prompts and buttons.

## 2. Files

`__init__.py` files (3-135 lines) and `plugin.yaml` manifests are Python plugin packaging: drop the glue, keep the manifest fields the registry needs (gateway area). `gateway_env.py` files hold env-var seeding and are merged into the adapter's config reader. `adapter_*.py` files are mixins split off for size and are merged back. Adapter contract, API server, webhook ingress and registry files are listed in `gateway.md` (GWY), not here.

| upstream path (`plugins/platforms/` unless rooted) | non-test lines | what it does | port / merge into X / drop + why |
|---|---|---|---|
| telegram/adapter.py | 6671 | Bot API adapter core | port |
| telegram/{telegram_markdown, rich_parts, rich_markdown, rich_code_regions, telegram_rich_media, telegram_entities, telegram_latex, telegram_chunking, telegram_split}.py | 2731 | MarkdownV2, rich messages, chunking | port (telegram rendering) |
| telegram/{telegram_network, telegram_pool, telegram_polling_probe, telegram_send_path_recovery, telegram_send_errors, telegram_flood_window, telegram_flood_cooldown, telegram_media_flood, telegram_media_retry, telegram_draft_budget}.py | 1836 | fallback IPs, polling health, flood control, retries | port; merge PTB pool workarounds into the own HTTP client (drop what only patches PTB) |
| telegram/{update_admission, telegram_held_inbound, telegram_batching, telegram_album, telegram_media_group, telegram_text_photo_pairing, telegram_ingress, telegram_intake, telegram_context, telegram_group_observe, telegram_addressing, telegram_voice_mention, telegram_live_gates, telegram_replacement, telegram_live_location, telegram_dice, telegram_ids}.py | 2039 | inbound admission, batching, group rules | port (telegram inbound) |
| telegram/{telegram_media_fetch, telegram_audio_meta, telegram_media_budget}.py | 366 | media download and upload budgets | port |
| telegram/{telegram_topic_routing, dm_topic_callbacks, telegram_topic_transfer, telegram_dm_topic_send, telegram_vault_code, telegram_clarify_multi, telegram_clarify_binding, telegram_resolved_prompt, inline_picker, telegram_picker_labels, callback_answer, telegram_overflow_edit, telegram_status_indicator, telegram_status, telegram_typing_gate, telegram_outbound, dashboard_card, adapter_hint}.py | 1633 | topics, buttons, pickers, status, typing | port |
| telegram/{standalone, gateway_env, __init__}.py | 523 | send without a running gateway; env seeding | port standalone; merge env; drop packaging |
| discord/adapter.py | 6580 | gateway WebSocket + REST adapter | port |
| discord/{voice/*, voice_mixer, adapter_opus, adapter_voice_info, ffmpeg_utils}.py | 1444 | voice channels: receive, mix, Grok bridge | port as its own slice |
| discord/{adapter_media, standalone_rest}.py | 758 | media send; gateway-less REST send | port |
| discord/{adapter_exec_approval_view, adapter_command_sync, adapter_vault_code, adapter_thread_titles, adapter_component_auth, adapter_slash_auth, adapter_live_gates, adapter_authorization, adapter_reactions, mention_policy, adapter_config_readers, recovery}.py | 1326 | approvals, slash sync, auth, reactions, recovery store | merge into discord adapter modules |
| discord/onboarding.py | 294 | interactive setup | port (setup) |
| discord/{send_targets, gateway_env, dashboard_card, adapter_hint, __init__}.py | 59 | target syntax, env, card text, hint | merge; drop packaging |
| slack/adapter.py + adapter_*.py | 8132 | Socket Mode + Web API adapter | port |
| slack/block_kit.py | 700 | markdown to Block Kit | port |
| slack/{file_urls, send_targets, gateway_env, dashboard_card, adapter_hint, __init__}.py | 154 | helpers | merge; drop packaging |
| whatsapp/{adapter, bridge_ownership, gateway_env}.py | 1993 | client of the local Node bridge, bridge lifecycle | port |
| whatsapp_cloud/{adapter, setup_wizard, gateway_env}.py | 1589 | Meta Cloud API webhook adapter and wizard | port |
| gateway/platforms/whatsapp_common.py | 415 | allowlists, mention gating, markdown, JIDs for both WhatsApp adapters | port, shared by both |
| scripts/whatsapp-bridge/{bridge.js, bridge_helpers.js} | 2295 | Baileys (WhatsApp Web) HTTP bridge | GAP, needs a decision: JavaScript is barred from the product tree and Blood has no WhatsApp Web protocol (section 6) |
| scripts/whatsapp-bridge/{passkey_*, allowlist, session_health, owner_message_gate, outbound_ids, status_ack, bridge_auth}.js | 761 | pairing passkey, gating, health, bridge auth | same decision as bridge.js |
| signal/*.py | 1788 | signal-cli HTTP client, formatting, rate limits, setup | port; drop register.py/__init__.py packaging |
| matrix/adapter.py + {adapter_sync, adapter_catch_up, adapter_html, media_download, session_proxy, voice_mention, send_targets, gateway_env, dashboard_card, adapter_hint, reactions/*, rooms/*}.py | 3990 | Client-Server API adapter | port |
| matrix/{olm_vodozemac, adapter_crypto, crypto_backend, crypto_store}.py | 1074 | E2EE | port as its own slice (GAP, section 6) |
| matrix/crypto_migration.py | 192 | one-way libolm to vodozemac pickle migration | drop: migration from a release the port never had. UNKNOWN: whether the port must read an existing upstream `crypto.db` |
| mattermost/*.py | 878 | REST + WebSocket adapter | port |
| irc/adapter.py | 626 | IRC over TCP/TLS | port |
| ntfy/adapter.py | 381 | ntfy HTTP stream and publish | port |
| email/{adapter, gateway_env}.py | 1108 | IMAP poll + SMTP send | port |
| google_chat/{adapter, oauth, cards, setup_files, attachment_notes}.py | 2800 | Pub/Sub intake, Chat REST, user OAuth, cards | port |
| teams/{adapter, summary_writer}.py | 1265 | Bot Framework adapter; meeting summary writer | port |
| gateway/platforms/msgraph_webhook.py | 391 | Graph change-notification listener (route surface is GWY-458/459) | port with teams |
| line/adapter.py | 1045 | LINE Messaging API webhook | port |
| bluebubbles/{adapter, gateway_env}.py | 908 | BlueBubbles REST + webhook (iMessage) | port |
| photon/{adapter, auth, cli, sidecar_paths}.py | 3278 | iMessage through Photon: auth, setup, sidecar control | port |
| photon/sidecar/*.mjs | 1595 | spectrum-ts Node sidecar | GAP, same decision as the WhatsApp bridge |
| buzz/{adapter, nostr_auth, buzz_cursors, send_targets}.py | 2241 | Nostr relay adapter and `buzz` CLI | port |
| a2a/{adapter, protocol, tools, security, card_signature}.py | 2509 | Agent2Agent server, client tools, card signing | port |

There is no SMS and no Feishu adapter in this tree (`ls plugins/platforms` shows 18 directories, all listed above). `gateway/relay/adapter.py` and `gateway/session_local.py` subclass the adapter base but are not messaging platforms; they belong to the gateway area.

## 3. Behaviour checklist

### 3.1 Shared adapter base

- [x] PLT-001 Adapters expose `connect(is_reconnect)`, `disconnect`, `send`, `edit_message` (default `error="Not supported"`), `delete_message` (default false), `send_typing`, `stop_typing`, `get_chat_info` -> `{name,type,chat_id}` (base.py:2474-2512, gateway/platforms/ADDING_A_PLATFORM.md) (no separate `stop_typing`: the indicator is a hint that expires; tests: kit/rules_tests.blood, each adapter's contract test)
- [x] PLT-002 `SendResult` carries `success, message_id, error, raw_response, retryable, retry_after, continuation_message_ids, link_fallback, error_kind`; kinds `too_long|bad_format|forbidden|not_found|rate_limited|transient|unknown`, classified by substring, first match wins (base.py:1509-1580) (the port splits it into `Sent` and `SendError` with the sent and unsent parts; test: kit_tests.blood, error texts)
- [x] PLT-003 Default max message length 4096 when an adapter sets none; length function is codepoint count unless overridden (base.py:1843-1858) (test: kit/rules_tests.blood)
- [x] PLT-004 Chunker: prefers newline then space split (newline only if past half the budget), reserves 12 units for ` (i/N)` suffixes added when more than one chunk (base_chunking.py:61-169) (audit: no test for newline split past half budget) (test: kit/rules_tests.blood, chunk_tests.blood)
- [x] PLT-005 Chunker closes an open code fence at a chunk end and reopens it with the same language tag; fence run length matches the longest run in the content (base_chunking.py:74-168)
- [x] PLT-006 Chunker never splits inside an inline code span or an unclosed Markdown link when a split point past 1/4 of the budget exists (base_chunking.py:108-137)
- [x] PLT-007 Chunker keeps a pipe table whole when it fits the next chunk, else splits between rows and repeats the header (base_chunking.py:138-162)
- [x] PLT-008 `send_with_retry`: 2 retries, backoff 2s*2^n plus 0-1s jitter; server `retry_after` overrides once per send; a server wait over 60s returns failure without sleeping (base.py:3367-3440, 1530)
- [x] PLT-009 Read/write timeouts are never retried and never trigger the plain-text fallback; connect errors are retried (base.py:1654-1660, 3296-3303)
- [x] PLT-010 After exhausted network retries the user gets the `gateway.notify.delivery_failed_retry` notice, except when rate limited (base.py:3440-3470)
- [x] PLT-011 A non-network send failure retries once as plain text prefixed by `gateway.notify.plain_fallback_prefix`, content cut to 3500 chars; never after a partial split delivery (base.py:3470-3525)
- [x] PLT-012 Text debounce batching: consecutive inbound texts per session+sender are merged and flushed after `text_batch_delay_seconds`, or `text_batch_split_delay_seconds` when the last chunk is near the platform split size (base.py:2300-2388)
- [x] PLT-013 A follow-up arriving while a session is busy merges photo bursts/albums into one queued event; busy text debounce 0.35s, hard cap 1.0s (base.py:110-111, 1609-1652) — the gateway does it for every platform; tests `what one sender sends in one go while a turn runs becomes one turn`, `a voice message interrupts like words and is left for its own turn to hear, a photo waits`
- [x] PLT-014 `display.ephemeral_system_ttl` (default 0 = off) auto-deletes system notices only on adapters that implement delete (base.py:2516-2545, 3307-3319) — test `replies about the gateway delete themselves after the time in the settings, once, and by default never`
- [x] PLT-015 Typing is refreshed every 2.0s, each call bounded to <=1.5s, paused during approval waits and stopped on completion (base.py:3120-3190) — the gateway bounds every call; test `a typing hint that hangs is given up, and the next chat gets its own`
- [x] PLT-016 Reaction lifecycle for adapters that opt in: remove in-progress emoji then add success/failure emoji; cancelled turns get none (base.py:3253-3272) (on Telegram a cancelled turn clears the reaction, as upstream's adapter does; test: telegram/rules_tests.blood)
- [x] PLT-017 `MEDIA:<path>` tags in replies are extracted (quoted/backticked paths allowed), deduplicated, stripped from text; tags inside code fences, inline code, blockquotes and JSON string values are ignored (base.py:3040-3078, 2997-3038)
- [x] PLT-018 `[[audio_as_voice]]` marks audio files as voice notes; `[[as_document]]` forces document upload; both removed from text (base.py:3040-3050)
- [x] PLT-019 Deliverable extensions are exactly `MEDIA_DELIVERY_EXTS`; unknown extensions stay in the text (base.py MEDIA_DELIVERY_EXTS, ~1130) (test: kit/rules_tests.blood)
- [x] PLT-020 Bare absolute or `~/` paths with a deliverable extension that exist on disk are attached and removed from text; credential paths are neither attached nor removed; paths in code are skipped (base.py:3087-3118)
- [x] PLT-021 Markdown `![alt](url)` and `<img src>` image URLs are pulled out and sent as images when the URL looks like an image (`.png .jpg .jpeg .gif .webp fal.media fal-cdn replicate.delivery`); `.gif` goes to the animation sender (base.py:1149-1151, 2792-2811, 2736-2767)
- [x] PLT-022 Native media fallback never echoes a host path: the user sees "couldn't deliver <kind> [file_name]" (base.py:2821-2831, 182-188)
- [x] PLT-023 Outbound file safety: denylist `/etc /proc /sys /dev /root /boot /var/log /var/lib /var/run`, home credential dirs, `HERMES_HOME` secrets, `.env` files; Hermes cache dirs are always allowed (base.py:750-800, 1008-1060)
- [x] PLT-024 `HERMES_MEDIA_DELIVERY_STRICT=1` only delivers cache files, `HERMES_MEDIA_ALLOW_DIRS` roots, or files modified within `HERMES_MEDIA_TRUST_RECENT_SECONDS` (default 600) when `HERMES_MEDIA_TRUST_RECENT_FILES` allows (base.py:743-761, 830-889) (audit: no test for HERMES_MEDIA_* env loading) (tests: kit/rules_tests.blood, media_tests.blood)
- [x] PLT-025 Inbound media is capped by `gateway.max_inbound_media_bytes` (default 128 MiB, <=0 disables), enforced on Content-Length and while streaming (base.py:504-541) (tests: kit/rules_tests.blood, media_tests.blood)
- [x] PLT-026 Inbound files are cached under `$HERMES_HOME/cache/{images,audio,videos,documents,screenshots}` (legacy `image_cache` etc. honoured) (base.py:490-731) (test: kit/rules_tests.blood)
- [x] PLT-027 Small text-like documents are inlined into the prompt by extension allowlist; under a command caption they are not inlined (base.py:1094-1105, gateway/platforms/helpers.py:254-260)
- [x] PLT-028 Outbound voice is transcoded with `ffmpeg -acodec libopus -ac 1 -b:a 32k -vbr on -application voip -compression_level 10 -f ogg`, 60s timeout; missing ffmpeg falls back (base.py:53-84)
- [x] PLT-029 Inbound message-ID dedup: TTL 300s, 2000 entries, carried over to the rebuilt adapter on reconnect (gateway/platforms/helpers.py:30-91) (tests: kit_tests.blood; a restart is rule 3 of the adapter contract)
- [x] PLT-030 Exec-approval card text = header "Hermes wants to run a command that needs your OK", fenced command preview (default budget 3000), "Why it was flagged" reason, deadline line from `approvals.timeout` (default 300s), plus smart-deny line (base.py:2552-2602, gateway/platforms/base_exec_approval.py:222-320)
- [x] PLT-031 Approval choices are `once/session/always/deny`; smart-denied offers once+deny; `always` only with `session` (base.py:2605-2617)
- [x] PLT-032 A truncated preview first sends the whole command as a fenced message; if that cannot be shown verbatim the card offers Deny only (base.py:2624-2644, base_exec_approval.py:355-420) (test: gateway/approvers_tests.blood; the card: kit/settings_tests.blood)
- [x] PLT-033 Expiry notice "⌛ Approval timed out after {window} — the command was NOT run. ..." (base_exec_approval.py:166-170)
- [x] PLT-034 Card kinds `command|schedule|schedule_edit|schedule_batch|spend|file_write|mcp_form` swap header, buttons and body wording (base_exec_approval.py:35-135)
- [x] PLT-035 `send_clarify` default renders a numbered list plus single/multi hint and captures the next typed reply; button adapters add an "Other" choice (base.py:2674-2701)
- [x] PLT-036 Adapters without buttons answer slash confirmations by text `/approve`, `/always`, `/cancel` (base.py:2664-2672)
- [x] PLT-037 `channel_prompts` per channel id then parent id; `channel_skill_bindings` entries `{id, skills|skill}` exact id first (base.py:1662-1696)
- [x] PLT-038 Proxy resolution per platform env var then HTTPS_PROXY/HTTP_PROXY/ALL_PROXY with NO_PROXY honoured; SOCKS supported (base.py:322-457) (the gateway installs the tunnel for each channel)
- [x] PLT-039 Env credentials enable a platform through declarative steps; `<PLATFORM>_HOME_CHANNEL[_NAME|_THREAD_ID]` set the home channel (default name "Home"); `*_REPLY_TO_MODE` in `off|first|all` (gateway/platform_env.py:90-125) — the name of a home channel is read by the session context; test `the context names every channel in a fixed order, the home channels and …`
- [x] PLT-040 YAML platform keys are bridged to env only when the env var is unset (env wins over YAML) (gateway/platforms/_shared.py:146-171, 692-710)

### 3.2 Telegram

Transport and connection
- [x] PLT-041 Telegram Bot API over HTTPS (python-telegram-bot); token `TELEGRAM_BOT_TOKEN` (config `token`); one gateway per token via platform lock `telegram-bot-token` (tg/adapter.py:2933-2950)
- [x] PLT-042 Long polling `getUpdates` by default; a stale webhook is deleted first (`deleteWebhook`) (tg/adapter.py:2904-2932)
- [x] PLT-043 Webhook mode when `TELEGRAM_WEBHOOK_URL` set: port `TELEGRAM_WEBHOOK_PORT` 8443, host `TELEGRAM_WEBHOOK_HOST`/`extra.webhook_host` (empty = all v4+v6), path from URL else `/telegram`, `secret_token`, `allowed_updates` all (tg/adapter.py:2874-2903) (`allowed_updates` names the kinds the adapter handles, not all; tests: telegram/flow_tests.blood, rules_tests.blood)
- [x] PLT-044 Webhook mode refuses to start without `TELEGRAM_WEBHOOK_SECRET`, with the GHSA-3vpc-7q5r-276h message (tg/adapter.py:2885-2894)
- [x] PLT-045 `extra.base_url`/`base_file_url` select a custom Bot API server; `extra.local_mode` reads files from disk; `extra.local_bot_api_root` maps a `--local` server's storage (tg/adapter.py:2952-2968, tg/telegram_media_fetch.py:42-66, tg/telegram_network.py:621-638)
- [x] PLT-046 Fallback-IP transport: TCP to known IPs while Host/SNI stay `api.telegram.org`; IPs from `TELEGRAM_FALLBACK_IPS`/`extra.fallback_ips`, else DoH (dns.google, cloudflare-dns.com; 4s, 64KiB cap), else seeds `149.154.166.110,149.154.167.220`; `HERMES_TELEGRAM_DISABLE_FALLBACK_IPS` off switch (tg/telegram_network.py:63-90, tg/adapter.py:2761-2795)
- [x] PLT-047 Proxy from `TELEGRAM_PROXY`/`telegram.proxy_url`, then generic proxy env (tg/adapter.py:2783-2794)
- [ ] PLT-048 TCP keepalive 30s idle/10s interval/3 probes on API sockets (tg/telegram_network.py:48-62) (open: Blood's HTTP client offers no TCP keepalive settings)
- [x] PLT-049 Initialize retries 8 times, per attempt `HERMES_TELEGRAM_INIT_TIMEOUT` 30s, backoff min(2^n,15)s (tg/adapter.py:2796-2858)
- [x] PLT-050 Token rejected is fatal non-retryable `telegram_auth_error` with "generate a new one with @BotFather" text; other startup errors retryable (tg/adapter.py:3012-3029)
- [x] PLT-051 Cold boot keeps updates queued while offline unless `extra.drop_pending_on_cold_boot`; reconnects always keep them (tg/adapter.py:2859-2872)
- [x] PLT-052 Completed update ids are persisted (24h TTL) so restarts never re-answer (tg/update_admission.py:30-40, tg/adapter.py:496-503)
- [x] PLT-053 Updates run concurrently across chats (default 32, `extra.max_concurrent_updates`), FIFO within a chat (tg/update_admission.py:29,225, tg/adapter.py:2971-2974) (tests: telegram/rules_tests.blood (webhook and pace, slow file))
- [x] PLT-054 Network error ladder: 5s*2^n capped 60s, 10 attempts, then retryable fatal so the gateway rebuilds the adapter; a confirmed polling stall skips the ladder (tg/adapter.py:1909-1980) (no separate stall detector: every poll has its own deadline; test: telegram/topics_tests.blood)
- [x] PLT-055 409 polling conflict: 5 retries waiting 10+10n s, then fatal `telegram_polling_conflict` (retryable) with "another process is using the same bot token" text (tg/adapter.py:2212-2303)
- [x] PLT-056 Watchdogs: heartbeat `getMe` every 90s (15s timeout), no getUpdates round trip for 150s = stall, pending updates not consumed twice = recovery, stopped updater twice = recovery (tg/adapter.py:364-381, 1981-2150) — tests `a line that answers nothing and a desk that finishes nothing are told apart from a busy one`, `messages that keep waiting at Telegram end listen after a second look, so that the gateway connects anew`
- [x] PLT-057 While degraded `send` fails with `send_path_degraded` (retryable) (tg/adapter.py:3391-3393) (a failed request for updates holds sends until one gets through)
- [x] PLT-058 Inbound events held during teardown are re-dispatched by the replacement adapter, not lost (tg/telegram_held_inbound.py, tg/adapter.py:5959-6004)

Outbound text
- [x] PLT-059 Limit 4096 UTF-16 units per message; replies needing more than 8 messages are uploaded as one `.md` file (parts <=45MB) (tg/adapter.py:420-421, tg/telegram_split.py:21-22)
- [x] PLT-060 `parse_mode=MarkdownV2`; on entity-parse rejection resend the chunk as stripped plain text (tg/adapter.py:3223-3235, tg/telegram_split.py:85-97)
- [x] PLT-061 Markdown->MarkdownV2: fences and inline code preserved (escape `\` and backtick), links, headers to bold, `**`bold, `*`italic, `~~`strike, `||`spoiler, `>` and `**>` expandable quotes, everything else escaped (tg/telegram_markdown.py:356-470)
- [x] PLT-062 Pipe tables become bold-heading + `• header: value` bullet groups (gateway/platforms/helpers.py:662-712)
- [x] PLT-063 LaTeX macros in prose become Unicode (tg/telegram_latex.py:13-105)
- [x] PLT-064 Bare URLs are escaped whole so `*`/`~~`/`||` inside them never style text (tg/telegram_markdown.py:695-710)
- [x] PLT-065 Visually empty text (whitespace/zero-width/bidi only) sends nothing and reports success (tg/telegram_outbound.py:20-28)
- [x] PLT-066 `reply_to_mode` off/first/all (default first) controls which chunks reply-thread; `extra.anchor_multipart_replies` false drops the anchor on split replies except DM topics (tg/adapter.py:3194-3204, tg/telegram_split.py:25-33)
- [x] PLT-067 Deleted reply target: retry without reply; "thread not found": retry same thread once, then without thread and prune the DM-topic binding (tg/adapter.py:3261-3290) (the gateway keeps no topic bindings yet, so `Access.topic_gone` has nothing to prune there; tests: telegram/telegram_tests.blood, lobby_tests.blood)
- [x] PLT-068 Per-chunk: up to 3 attempts, 1s,2s backoff; a request that may have reached Telegram is never resent (tg/adapter.py:3291-3300)
- [x] PLT-069 Flood control: waits <=5s are slept, longer fail with `flood_control:<s>`, per-chat window persisted across restarts (max 300s) (tg/adapter.py:244-258, 3301-3332, tg/telegram_flood_cooldown.py:30-130)
- [x] PLT-070 One shared send+edit slot per chat per 1.0s; sends wait, interim edits are skipped (`raw_response.skipped`), final edits never gated; sends to one chat are serialised (tg/adapter.py:253, 3437-3448, 3552-3566, 5093-5140)
- [x] PLT-071 Partial split failure reports `partial_overflow` and resume sends only the undelivered tail (tg/adapter.py:3465-3506)
- [x] PLT-072 Silent delivery: `notifications` mode `important` (default) sets `disable_notification` except final replies/approvals; `all` always notifies; `HERMES_TELEGRAM_NOTIFICATIONS` / `display.platforms.telegram.notifications` (tg/telegram_outbound.py:31-55)
- [x] PLT-073 `extra.disable_link_previews` sets `link_preview_options.is_disabled` (tg/adapter.py:1155-1163)
- [x] PLT-074 Status bubbles: one message per `(chat,status_key)` edited in place (cap 2000) — the gateway keeps the keys, for every platform that can change a message; test `a status line replaces the one before it where messages can change, and each turn has its own`

Rich messages, edits, drafts
- [x] PLT-075 Opt-in `extra.rich_messages`: `sendRichMessage` (raw markdown, 32768 cap, `reply_parameters`) only for tables, task lists, `<details>`, `$$` math; CJK skipped unless `allow_cjk_rich_messages`; math inside `<details>` skipped; capability errors latch it off; transient errors are not resent as legacy (tg/adapter.py:1165-1420, tg/rich_parts.py:203-233)
- [x] PLT-076 Streaming edits via `editMessageText`; "not modified" is success; interim over-limit edits are truncated to one chunk with saturation dedup; final over-limit edit splits into the original message plus reply-chained continuations returning the last id (tg/adapter.py:3543-3730, tg/telegram_overflow_edit.py)
- [x] PLT-077 Draft streaming (`sendMessageDraft` / `sendRichMessageDraft` with `extra.rich_drafts`) only in private chats; `extra.plain_drafts` marks prefix-stable drafts (tg/adapter.py:515, 3736-3747, tg/telegram_flood_window.py:115-140) (the gateway's frames reach the adapter through `kit.Live`)
- [x] PLT-078 `delete_message` waits out the flood window; long windows are deferred (tg/telegram_flood_window.py:42-100)

Typing, reactions, presence
- [x] PLT-079 `sendChatAction typing`, at most one per chat per 2s, silent in flood window or when the send slot is held; transient failures cool down `extra.typing_cooldown_seconds` (30, 1-300); re-armed after intermediate sends at most every `typing_retrigger_min_interval_seconds` (2.0); `typing_indicator:false` disables (tg/telegram_typing_gate.py, tg/adapter.py:517-533, 5141-5172)
- [x] PLT-080 Reactions off by default (`TELEGRAM_REACTIONS`/`extra.reactions`): 👀 on start, 👍 success, 👎 failure, cleared on cancel (tg/adapter.py:6486-6548)
- [x] PLT-081 `extra.status_indicator` sets bot short description `status_online`/`status_offline` ("Online"/"Offline"), capturing and restoring the operator's original (tg/telegram_status_indicator.py:1-117, tg/adapter.py:601-603)

Media
- [x] PLT-082 Images: `sendPhoto` by URL, falling back to download+upload, then text; SSRF-checked (tg/adapter.py:5004-5040)
- [x] PLT-083 Albums: `sendMediaGroup` in chunks of 10, GIFs sent singly with `sendAnimation` (tg/telegram_album.py:25-215)
- [x] PLT-084 Large local images are recompressed to JPEG; invalid photo dimensions fall back to `sendDocument` (tg/adapter.py:4664-4760, 4914-4952)
- [x] PLT-085 Voice: `.ogg/.opus` -> `sendVoice`, `.mp3/.m4a` -> `sendAudio` (with title/performer/cover), other audio -> document; `[[audio_as_voice]]` transcodes to Opus; duration probed (tg/adapter.py:4832-4890, tg/telegram_audio_meta.py)
- [x] PLT-086 Video: `sendVideo` with probed width/height/duration and JPEG thumbnail (tg/adapter.py:4970-5002)
- [x] PLT-087 Captions cut to 1024; voice captions rendered MarkdownV2 with plain fallback (tg/adapter.py:4793-4830)
- [x] PLT-088 Media upload budgets: read 60s, total 300s widened by file size; retried only when provably unsent; flood refusals are re-sent after the window from a private copy (tg/adapter.py:384-397, tg/telegram_media_budget.py, tg/telegram_media_retry.py, tg/telegram_media_flood.py:40-210) — test `files in a flood wait go up after it from a copy of their own, and only then does the chat hear of a lost one`
- [x] PLT-089 Inbound photos/voice/audio/video/video_note/documents/stickers are cached locally; getFile cap 20MB (2GB with `base_url`) with a note to the agent for oversize; download retried after 2s,5s (tg/adapter.py:6121-6252, 605, tg/telegram_media_fetch.py:22-106)
- [x] PLT-090 Image documents take the photo path; text documents <=100KB are inlined as `[Content of <name>]:` unless the caption is a command (tg/adapter.py:6121-6197)
- [x] PLT-091 Stickers: static ones described by vision and cached by `file_unique_id`; animated/video get an emoji placeholder (tg/adapter.py:6261-6293)
- [x] PLT-092 Location/venue -> text "[The user shared a location pin.]" + lat/lon + Google Maps URL; live-location refreshes ignored unless moved >=75m or 900s (tg/adapter.py:5918-5944, tg/telegram_live_location.py)
- [x] PLT-093 Contact -> "[The user shared a contact card.]" block; dice -> "[The user sent a Telegram dice: {emoji} rolled {value}.]" (tg/telegram_ingress.py:35-70, tg/telegram_dice.py)
- [x] PLT-094 Albums debounce 1.5s (`extra.media_group_wait_seconds`); photo bursts 0.8s (`HERMES_TELEGRAM_MEDIA_BATCH_DELAY_SECONDS`) (tg/adapter.py:429, 535, tg/telegram_media_group.py)
- [x] PLT-095 Client-split text is merged: delay 0.18s up to 320 chars, 0.24s up to 1024, else 1.5s (`HERMES_TELEGRAM_TEXT_BATCH_DELAY_SECONDS`), 2.0s when a chunk is >=4000 (`..._SPLIT_DELAY_SECONDS`) (tg/adapter.py:453-459, 6005-6016)
- [x] PLT-096 Text sent just before a photo/file joins that media's turn (wait up to 8s) (tg/telegram_text_photo_pairing.py:29-140)
- [x] PLT-097 Replies carry `reply_to_text`: native partial quote first, then text/caption, rich text, then the local sent-message index; replied media is attached (tg/adapter.py:6392-6424, tg/telegram_media_fetch.py:108-142) (test: telegram/blocks_tests.blood)
- [x] PLT-098 Edited messages are delivered with an `edit_revision` (tg/adapter.py:6472-6484)

Group gating, topics, auth
- [x] PLT-099 DMs always processed (except ignored root DM); groups: `allowed_topics`, `ignored_threads`, `exclusive_bot_mentions` (default true), `allowed_chats` (crossable only by `guest_mode` @mention), `bots_require_mention`, `free_response_chats`, `free_response_topics` (`chat:thread`), `require_mention` (default false), reply-to-bot, @mention/`/cmd@bot`, `mention_patterns`, spoken wake word (tg/adapter.py:5795-5833, 5199-5295)
- [x] PLT-100 Env equivalents `TELEGRAM_{REQUIRE_MENTION,ALLOWED_CHATS,ALLOWED_TOPICS,IGNORED_THREADS,FREE_RESPONSE_CHATS,FREE_RESPONSE_TOPICS,GROUP_ALLOWED_CHATS,GUEST_MODE,EXCLUSIVE_BOT_MENTIONS,BOTS_REQUIRE_MENTION,MENTION_PATTERNS,OBSERVE_UNMENTIONED_GROUP_MESSAGES,ALLOW_BOTS}` override YAML (tg/adapter.py:5199-5315, 6575-6650) (`ALLOW_BOTS` is read by the gateway's authorization; tests: telegram/rules_tests.blood)
- [x] PLT-101 Mentions use Telegram entities only; the bot's own handle is stripped from trigger text when it is the sole addressee; renames are detected by refreshing `getMe` (tg/adapter.py:5362-5400, 5500-5578, tg/telegram_context.py:89-99)
- [x] PLT-102 Observe mode stores unmentioned group chatter (and media) as shared-session context, only for chats in `group_allowed_chats` (∩ `allowed_chats`) (tg/adapter.py:5268-5275, 5588-5610, 5645-5775, tg/telegram_group_observe.py)
- [x] PLT-103 Auth: `TELEGRAM_ALLOWED_USERS`, `TELEGRAM_ALLOW_ALL_USERS`, `TELEGRAM_GROUP_ALLOWED_USERS`, `TELEGRAM_GROUP_ALLOWED_CHATS`; unauthorized messages are dropped before batching; unauthorized DMs pass for pairing when configured (tg/adapter.py:715-880, tg/gateway_env.py:20-28)
- [x] PLT-104 Voice notes can satisfy `voice_mention_patterns` by transcript (tg/telegram_voice_mention.py:23-60)
- [x] PLT-105 `extra.dm_topics[{chat_id,topics:[{name,thread_id,skill,...}]}]` creates private-chat topics (`createForumTopic`), persists `thread_id` to config.yaml, hot-reloads; topic `skill` auto-loads (tg/adapter.py:2314-2480, 6295-6348)
- [x] PLT-106 `extra.group_topics` binds skills to forum topics by `thread_id` (list or legacy map) (tg/adapter.py:6350-6390)
- [x] PLT-107 Forum General topic is thread "1" inbound and sent without `message_thread_id`; reply-UI anchors are not threads (tg/adapter.py:5325-5352, 923-990)
- [x] PLT-108 A thread-less opener of a client-created DM topic is routed into it; `extra.ignore_root_dm`, `disable_topic_auto_rename`, `dm_topic_auto_transfer` (tg/telegram_topic_routing.py, tg/telegram_topic_transfer.py) — `Access.last_topic` comes from the gateway; packages/gateway/topic_mode_tests.blood, packages/platforms/telegram/lobby_tests.blood
- [x] PLT-109 `createForumTopic` backs CLI→Telegram handoff; topic rename supported (tg/adapter.py:2314-2406)

Commands, buttons
- [x] PLT-110 `setMyCommands` on Default, AllPrivateChats, AllGroupChats scopes, lazily per forum chat; cap 60 (`extra.command_menu.max_commands`, Bot API max 100), `priority`, `priority_mode` prepend/append/replace; names `[a-z0-9_]` <=32, descriptions <=256, unicode dashes folded (tg/adapter.py:2503-2540, 5835-5857, hermes_cli/commands_platforms.py:36-180)
- [x] PLT-111 Inline mode picker `@bot <query>`: 50 per page, cache 10s personal, unauthorized get nothing; tapping sends `/cmd args` (tg/inline_picker.py, tg/adapter.py:4257-4302)
- [x] PLT-112 Exec approval: HTML card, inline buttons two per row, `callback_data` `ea:<choice>:<id>`; actor check; card edited to resolved/expired; typing resumes (tg/adapter.py:3861-3881, 4377-4421) (the card is MarkdownV2, not HTML; tests: telegram/flow_tests.blood, gateway/approvers_tests.blood)
- [x] PLT-113 Slash confirm buttons `sc:once|always|cancel:<confirm_id>` (tg/adapter.py:3883-3899, 4423-4475)
- [x] PLT-114 Clarify: numbered list in body, buttons `cl:<id>:<idx>` + "Other" `cl:<id>:other` (64-byte limit); multi-select toggles + Send; typed answer mode (tg/adapter.py:3901-3922, 4477-4532, tg/telegram_clarify_multi.py) — tests `several answers are ticked on the card and sent together, and a tick nobody can see is none`, `typed words to ticks: a list answers, a wrong one leaves it open, after Other everything is the answer`
- [x] PLT-115 Model picker `mp:/mpg:/mpv:/mm:/mc:/mb/mx/mg:` provider→model, 10 providers/8 models per page, expensive-model confirm; choice picker `cp:<i>`; only opener/admin may tap; stale cards answer "expired" (tg/adapter.py:3932-4236, 4322-4366) — packages/gateway/picker_tests.blood; test `a dear model, one that trains on the data and a change in a long conversation are asked about, typed and in the menu`
- [ ] PLT-116 Update prompt `update_prompt:y|n:<id>` writes `$HERMES_HOME/.update_response` (tg/adapter.py:3811-3830, 4534-4574) <!-- void: see GWY-112: nothing waits for an answer to an update -->
- [x] PLT-117 `gt:<verb>:<arg>` buttons run `$HERMES_HOME/scripts/gmail-triage/*.sh` (60s) for send/archive/draft/spam/mute/trust/vip verbs (tg/adapter.py:4576-4628) — Tests `a button below a mail runs the script of its owner and says what came of it` (packages/gateway/triage_tests.blood), `a button below a mail is handed on as it is, and the mail keeps its links and the buttons about its sender` (packages/platforms/telegram/flow_tests.blood)
- [x] PLT-118 Every callback is answered, authorised, and unknown data acked (tg/adapter.py:4312-4366)
- [x] PLT-119 Vault one-time-code prompt: ForceReply card, the reply is deleted and never logged or turned into chat (tg/telegram_vault_code.py) — tests: `a code is the reply of the person asked: it is deleted, goes out as a code and never as a message`, `a code that cannot be deleted is its writer's to delete, and a request that ended says so once` (packages/platforms/telegram/code_tests.blood), `the code goes from the author into the turn, and into no history, title, hook, log or message` (packages/gateway/code_tests.blood)
- [x] PLT-120 Plugin PTB handlers register before core handlers; `gateway_platform_event` hook gets reaction and edit events (tg/adapter.py:2570-2700, 2716-2760) — Python handlers cannot run (D3); the hook: tests `reactions and edits are events for plugins, in upstream's words`, `what happens in a chat reaches the plugins that listen, never a turn, and not from people without access`

Standalone send and setup
- [x] PLT-121 `hermes send`/cron without a gateway: same request builder, MarkdownV2/rich, media by extension, caption when one captionable file and text <=1024, albums, thread 1 omitted, `MEDIA:` only-empty error "No deliverable text or media remained after processing MEDIA tags", secrets redacted in errors (tg/standalone.py:23-491) — `hermes send` uses the gateway's adapter; test `on Telegram one file takes the words of its message below it, and the conversation keeps them` (app/send_tests.blood)
- [x] PLT-122 Target syntax for `send_message` (`chat_id[:thread_id]`, @username)
- [ ] PLT-123 Setup: choose automatic (QR managed bot via `https://setup.hermes-agent.nousresearch.com`, override `TELEGRAM_ONBOARDING_URL`, 180s/2s poll) or paste token matching `^\d+:[A-Za-z0-9_-]{30,}$`; prompts allowlist and home channel (hermes_cli/setup_platforms.py:101-198, hermes_cli/telegram_managed_bot.py:17-150) <!-- void: D11: the automatic way goes through the hosted service of Nous Research; pasting a token works, and the setup asks for it -->
- [x] PLT-124 YAML `telegram:` keys (`require_mention, mention_patterns, reactions, proxy_url, reply_to_mode, allow_from, group_allow_from, group_allowed_chats, …`) bridge to env/extra, env wins (tg/adapter.py:6575-6650) (test: telegram/rules_tests.blood)
- [x] PLT-125 Platform hint text for the system prompt, byte-exact (tg/adapter_hint.py)
- [x] PLT-126 Display defaults: tier high, `tool_progress` off, `busy_ack_detail` false (tg/adapter.py:6652-6671)

### 3.3 Discord (`dc/` = `plugins/platforms/discord/`)

Transport, intents, lifecycle
- [x] PLT-127 Discord Gateway WebSocket + REST v10 (discord.py); token `DISCORD_BOT_TOKEN`; one gateway per token via lock `discord-bot-token` (dc/adapter.py:894-915, dc/standalone_rest.py:50-55)
- [x] PLT-128 Intents: default + message_content, dm_messages, guild_messages, voice_states; Server Members only when allowlist has usernames or `DISCORD_ALLOWED_ROLES` set (dc/adapter.py:406-414, 917-928)
- [x] PLT-129 Ready wait `HERMES_GATEWAY_PLATFORM_CONNECT_TIMEOUT` (30s; <=0 waits forever) (dc/adapter.py:624-640)
- [x] PLT-130 Fatal codes: `missing_credentials`, `discord_auth_error` (non-retryable, regenerate token text), `discord_intents_required` (non-retryable, multi-line portal guidance), `discord_connect_timeout`, `discord_connect_error` (retryable) (dc/adapter.py:417-437, 1091-1122)
- [x] PLT-131 Proxy `DISCORD_PROXY` then generic proxy env; HTTP and SOCKS (dc/adapter.py:936-944) (the gateway's tunnel serves it)
- [x] PLT-132 Websocket liveness probe: every `websocket_liveness_interval_seconds` 15s, `websocket_liveness_failure_threshold` 2, ack max age 60s, latency max 30s, no-DISPATCH bound 14400s; failure -> retryable fatal; 0 disables; env `HERMES_DISCORD_LIVENESS_INTERVAL_SECONDS`/`_FAILURE_THRESHOLD` (dc/adapter.py:780-798, 1373-1540)
- [x] PLT-133 Message ids de-duplicated (RESUME replays) (dc/adapter.py:1124-1131)
- [x] PLT-134 Missed-message backfill (opt-in `missed_message_backfill`): scans channels after reconnect, re-dispatches unanswered messages; window_seconds 21600 (min 60), limit 100 (1-500), max_dispatches 10 (1-100), max_attempts 3; SQLite `$HERMES_HOME/gateway/discord_message_recovery.db`, 30-day retention (dc/adapter.py:1880-2230, dc/recovery.py:14-60)
- [x] PLT-135 Send with no client fails `send_path_degraded` retryable so the ledger replays it; empty content is refused "Refusing to send empty message" (dc/adapter.py:2505-2525)

Ingress policy
- [x] PLT-136 Only `default` and `reply` message types; own messages ignored (dc/adapter.py:1129-1134)
- [x] PLT-137 `DISCORD_ALLOW_BOTS`/`allow_bots` none|mentions|all for bot authors; `bots_require_inline_mention` default true needs a literal `<@bot>` token; unmentioned continuation chunks of a tagged bot are admitted within the batch window (dc/adapter.py:1135-1151, 4343-4436)
- [x] PLT-138 Messages mentioning another bot but not us are ignored; `DISCORD_IGNORE_NO_MENTION` (true) ignores messages that mention only other people, except bot threads and free-response channels (dc/adapter.py:1168-1203)
- [x] PLT-139 Allow: pairing grant, or `DISCORD_ALLOWED_USERS` (ids/usernames, `*`) or `DISCORD_ALLOWED_ROLES`; with neither: `DISCORD_ALLOW_ALL_USERS`/`GATEWAY_ALLOW_ALL_USERS`, or channel in `DISCORD_ALLOWED_CHANNELS` (guild only); else denied with one log warning (dc/adapter.py:3401-3485)
- [x] PLT-140 Role checks are guild-scoped; DMs use user ids only unless `discord.dm_role_auth_guild` names one guild (dc/adapter.py:3453-3463, dc/adapter_config_readers.py:13-29)
- [x] PLT-141 Allowlist usernames are resolved to ids at ready; `<@123>`/`user:123` prefixes stripped (dc/adapter.py:536-548, 3695-3768)
- [x] PLT-142 `allowed_channels` whitelist and `ignored_channels` blacklist match channel id, name, `#name`, or parent (dc/adapter.py:5438-5450, 4438-4463)
- [x] PLT-143 `require_mention` default true; skipped in `free_response_channels` (`*` ok), the voice-linked text channel, and threads the bot participated in (unless `thread_require_mention`) (dc/adapter.py:5451-5467, 4220-4228, 4465-4468, 2020-2027) (there is no voice-linked channel: live voice is not ported)
- [x] PLT-144 Participated threads persisted (ThreadParticipationTracker) (dc/adapter.py:765-767, gateway/platforms/helpers.py:456-542)
- [x] PLT-145 `auto_thread` default true: a mention in a text channel creates a thread (name = message minus mentions, 80 chars, "..."), excluding `no_thread_channels`, replies, voice-linked, free-response (unless `free_response_auto_thread`); failure posts an error and runs no turn (dc/adapter.py:5468-5508, 4723-4783)
- [x] PLT-146 Auto-thread renamed once to the LLM session title only if still the placeholder; the pinned chat name keeps the old name (dc/adapter.py:4785-4836, dc/adapter_thread_titles.py)
- [x] PLT-147 `history_backfill` default true, `history_backfill_limit` 50: prepend `[Recent channel messages]` since the bot's last message (mention-gated, threads, replies); status/lifecycle messages excluded and tracked in `discord_nonconversational_messages.json` (dc/adapter.py:4470-4633, 441-535) — the gateway marks its status lines; packages/platforms/discord/recovery.blood with its tests, `a status line replaces the one before it where messages can change, and each turn has its own`
- [x] PLT-148 Bare mention with nothing else is dropped unless backfill has context; empty text becomes "(The user sent a message with no text content)" (dc/adapter.py:5574-5585)
- [x] PLT-149 Forwarded-message snapshots supply text/attachments with inert mentions; replied-to files join the turn (own bot audio excluded); others' files are path-noted, never inlined (dc/adapter.py:5421-5434, dc/adapter_media.py:31-52)
- [x] PLT-150 Text batching 0.6s, split 2.0s (`HERMES_DISCORD_TEXT_BATCH_DELAY_SECONDS`, `..._SPLIT_DELAY_SECONDS`) (dc/adapter.py:737-738, 5623-5638)
- [x] PLT-151 `channel_prompts` and `channel_skill_bindings` by channel id with parent fallback; channel topic included, forum threads inherit (dc/adapter.py:4191-4205, 5171-5209)

Outbound
- [x] PLT-152 2000-char limit; split with `truncate_message`; more than 8 messages -> reply file, parts <=7MiB (dc/adapter.py:671-678, dc/adapter_media.py:28,87-107)
- [x] PLT-153 `reply_to_mode` first (default)/all/off; rejected reply anchor (10008, 50035 system message) retried without (dc/adapter.py:2538-2557, 2737-2743)
- [x] PLT-154 Markdown passes through except GFM tables -> bullet lists (dc/adapter.py:3770-3774)
- [x] PLT-155 Allowed mentions: everyone/roles off, users/replied_user on; `discord.allow_mentions.*` / `DISCORD_ALLOW_MENTION_*`; `allow_all_mentions_in_direct_sends` exempts REST sends (dc/mention_policy.py)
- [x] PLT-156 Forum channel target: creates a thread post named from first line, rest sent into it; failures reported in `warnings` (dc/adapter.py:2583-2672)
- [x] PLT-157 Edit: interim over-limit keeps a truncated preview (deduped); final splits into edit + reply chain with `continuation_message_ids`, `partial_overflow` on tail failure (dc/adapter.py:2674-2825)
- [x] PLT-158 Typing: `POST /channels/{id}/typing` every 12s until stopped, honours 429 retry_after (dc/adapter.py:3617-3662)
- [x] PLT-159 Reactions on by default (`DISCORD_REACTIONS`/`extra.reactions`): 👀 then ✅ or ❌ (dc/adapter_reactions.py:46-106)
- [x] PLT-160 Standalone send over REST: `POST channels/{id}/messages` (multipart for files), forum (type 15) via `POST channels/{id}/threads`; same mention policy and proxy (dc/adapter.py:6297-6424, dc/standalone_rest.py) (`hermes send` posts through the gateway's channel wiring, so the proxy and the mention policy are the adapter's)

Media
- [x] PLT-161 Upload limit = max(guild `filesize_limit`, 20MiB); oversize rejected with a message (dc/adapter_media.py:25,125-180)
- [x] PLT-162 Multiple images grouped into one message; URL images downloaded with SSRF check, max 10 redirects (dc/adapter_media.py:235-383, dc/adapter.py:332-357)
- [x] PLT-163 Voice reply sent as native Discord voice message (Ogg/Opus with duration/waveform), falling back to file attachment (dc/adapter_media.py:384-490)
- [x] PLT-164 Animation, video, document and local image sends with captions (dc/adapter_media.py:491-603)
- [x] PLT-165 Inbound attachment cap `max_attachment_bytes`/`DISCORD_MAX_ATTACHMENT_BYTES` 32MiB, 0 = unlimited; type from MIME (image/video/audio/voice note/else document) (dc/adapter.py:4230-4246, 5211-5389)

Slash commands and components
- [x] PLT-166 `slash_commands` default true registers native commands `/new /model /reasoning /personality /retry /undo /status /sethome /stop /steer /plan /compress /title /resume /usage /help /insights /reload /voice /update /restart /approve /deny /thread /queue /bg /btw`, with the argument choices listed there (dc/adapter.py:99-172)
- [x] PLT-167 Remaining gateway registry and plugin commands auto-added up to 99, plus one `/skill name args` with autocomplete (25 results, empty for unauthorized) (dc/adapter.py:3861-4081)
- [x] PLT-168 Command sync policy safe (default)/bulk/off; safe diffs per command, 4.5s between mutations, fingerprint and rate-limit state in `$HERMES_HOME/gateway/discord_command_sync_state.json` (dc/adapter.py:1646-1878, 2466-2476, dc/adapter_command_sync.py)
- [x] PLT-169 `DISCORD_HIDE_SLASH_COMMANDS` sets default_member_permissions=0 (dc/adapter.py:3943-3968)
- [x] PLT-170 Slash invocations pass the same gates as messages; rejection is ephemeral and admins are alerted cross-platform (dc/adapter_slash_auth.py, dc/adapter.py:3487-3615) — test `a refused command is told to the owner: on Telegram first, on Slack when that surely did not arrive, never elsewhere`
- [x] PLT-171 `/thread name [message] [auto_archive_duration 60|1440|4320|10080]`, seed-message fallback; starter text runs a turn in the thread (dc/adapter.py:4139-4190, 4670-4719)
- [x] PLT-172 Exec approval: content card + orange embed, buttons per choice; optional `approval_mentions`; admin-only when `require_admin_for_exec_approval` + `allow_admin_from` (fails closed); card retired when settled elsewhere (dc/adapter.py:4909-5024, dc/adapter_exec_approval_view.py, dc/adapter_config_readers.py:56-75)
- [x] PLT-173 Component auth: allowlist/role (live-refreshed); some views restricted to opener (dc/adapter_component_auth.py, dc/adapter.py:5647-5745) — a change of the lists connects that bot again, which then reads them (tests `a bot is connected again when the people or roles that may press its buttons change, and only that bot`, app/live_settings_tests.blood); who opened a menu: `a press on a card asks again who may use the command`
- [x] PLT-174 View timeout `approvals.discord_prompt_timeout` 300s (min 30) for confirm/update/clarify; pickers 120s (dc/adapter_config_readers.py:30-55, dc/adapter.py:5751-6096) — menus end after two minutes; tests `a press on a card asks again who may use the command`, `a question nobody answers is closed`
- [x] PLT-175 Clarify buttons `clarify:<id>:<idx|other>` (max 24 + Other), numbered full text in content when labels >40 cols (dc/adapter.py:5044-5100, 6078-6100)
- [x] PLT-176 Slash confirm, update yes/no, provider->model select-menu picker (25 options/menu), flat choice picker (dc/adapter.py:5026-5169, 5746-6077) — packages/gateway/picker_tests.blood, `a question nobody answers is closed`
- [x] PLT-177 Vault one-time-code view/modal (dc/adapter_vault_code.py) — tests: `the code of a site is typed into a form that only the person asked can open and send` (packages/platforms/discord/code_tests.blood), `the code goes from the author into the turn, and into no history, title, hook, log or message` (packages/gateway/code_tests.blood)
- [x] PLT-178 Handoff thread under a text/forum channel, auto-archive 1440; none for DMs/voice/threads (dc/adapter.py:4838-4889)

Events and voice
- [x] PLT-179 `gateway_platform_event` for message edit/delete, thread create/update when subscribed (dc/adapter.py:1221-1363) — tests `edits, deletions and threads are events for plugins, in upstream's words`, `what happens in a chat reaches the plugins that listen, never a turn, and not from people without access`
- [ ] PLT-180 `/voice join|channel|leave|on|tts|off|status`: join the caller's voice channel, bind transcripts to the text channel, auto-leave on inactivity (dc/adapter.py:3060-3300) (open: Blood has no Opus codec and no DAVE/MLS, so no live voice channel)
- [ ] PLT-181 Voice receive: RTP transport decrypt + DAVE E2EE, Opus per SSRC, utterance ends after 1.5s silence (min 0.5s), allowlisted speakers only, STT, Whisper hallucinations dropped (dc/voice/receiver.py:36-60, dc/adapter.py:3301-3388) (open: needs Opus and DAVE/MLS, which Blood lacks)
- [ ] PLT-182 Outgoing 48kHz stereo 20ms mixer: ambient bed, ducked speech, ack phrases (`voice_fx.*`) (dc/voice_mixer.py, dc/adapter.py:2839-3057) (open: needs an Opus encoder, which Blood lacks)
- [ ] PLT-183 Grok Voice realtime bridge (48k<->16k/24k resample), wake-name gate, fallback to STT pipeline (dc/voice/grok_voice.py, dc/voice/grok_audio.py) (open: needs the live voice channel (PLT-180))
- [ ] PLT-184 Voice roster/speaking info exposed to status and prompt context (dc/adapter_voice_info.py) (open: needs the live voice channel (PLT-180))

Config and setup
- [x] PLT-185 YAML `discord:` keys bridge into extra/env: `allow_from, allowed_roles, allow_all_users, allow_bots, approval_mentions, free_response_channels, require_mention, auto_thread, free_response_auto_thread, reactions, missed_message_backfill, ignored_channels, allowed_channels, no_thread_channels, history_backfill(_limit), allow_mentions, reply_to_mode, websocket_*` (YAML `off` -> "off") (dc/adapter.py:6440-6540)
- [x] PLT-186 Setup wizard: verify token via `GET /applications/@me` (3 tries), check Message Content intent, print invite URL with permission bits, prompt allowlist and home channel (dc/onboarding.py:18-294)
- [x] PLT-187 Env `DISCORD_HOME_CHANNEL[_NAME|_THREAD_ID]`, `DISCORD_REPLY_TO_MODE` (dc/gateway_env.py) — the name is read by the session context (PLT-039)
- [x] PLT-188 Platform hint text for the system prompt, byte-exact (dc/adapter_hint.py)

### 3.4 Slack (`sl/` = `plugins/platforms/slack/`)

Transport, lifecycle
- [x] PLT-189 Socket Mode (WebSocket via `apps.connections.open`) + Web API; `SLACK_BOT_TOKEN` (xoxb) and `SLACK_APP_TOKEN` (xapp) required, missing is fatal non-retryable `missing_<env>`; lock `slack-app-token` (sl/adapter.py:1772-1851, 1269-1278)
- [x] PLT-190 Several workspaces: bot token is a comma list or token file entries, each `auth.test`ed; events routed by team id, unknown workspace ignored (sl/adapter.py:6700-6733, 1750-1771, 4602-4607)
- [x] PLT-191 Connect warnings: missing `mpim:history` scope; a user token (xoxp) instead of bot token (sl/adapter.py:1547-1605)
- [x] PLT-192 Socket watchdog every 15s: restart on dead task, disconnected transport, or ping/pong older than 4x interval (60s first-ping grace) — test `a Slack line that answers no ping any more is made anew`
- [x] PLT-193 Proxy from generic env/`NO_PROXY` for slack.com, files.slack.com, wss-primary.slack.com (sl/adapter.py:899-917)

Inbound
- [x] PLT-194 Subscribed events: message, app_mention, app_home_opened, app_context_changed, file_shared, reaction_added/removed, assistant_thread_started/context_changed; others ignored (sl/adapter.py:1620-1648)
- [x] PLT-195 `message_changed` normalised; events deduped by workspace+ts (TTL env `SLACK_DEDUP_TTL_SECONDS`); subtypes other than file_share/thread_broadcast/me_message/bot_message/document_mention dropped (sl/adapter.py:919-937, 4582-4667)
- [x] PLT-196 External-org users' DMs ignored; `ignored_channels` dropped (sl/adapter.py:4618-4643)
- [x] PLT-197 `allow_bots`/`SLACK_ALLOW_BOTS` none (default)|mentions|all; `api_human_users`/`SLACK_API_HUMAN_USERS` treated as humans (sl/adapter.py:2863-2907, 4669-4684)
- [x] PLT-198 `disable_dms`/`SLACK_DISABLE_DMS` drops DMs and DM slash commands (sl/adapter.py:4752-4757, 6270-6274)
- [x] PLT-199 Unauthorized senders rejected before any lookup (sl/adapter.py:4270-4290, 4766-4768)
- [x] PLT-200 Channel gating: `allowed_channels`, `require_mention` (default true), `free_response_channels`, `require_mention_channels`, `strict_mention`, `thread_require_mention`, `ignore_other_user_mentions`, `mention_patterns` (regex, case-insensitive) with `SLACK_*` env fallbacks; mentioned/own threads wake without mention (sl/adapter.py:6534-6665, 4203-4248, 4292-4331)
- [x] PLT-201 `reply_expected` rules decide whether silence is acceptable; `thread_followup_silence` (sl/adapter.py:6567-6595)
- [x] PLT-202 `!command` is rewritten to `/command` for known commands (typed prefix `!`) (sl/adapter.py:443-456, 1045)
- [x] PLT-203 Text is rebuilt from blocks, forwarded messages, link unfurls and tables (caps 20000 table / 6000 unfurl chars); entities, links, dates, mentions humanised to names (sl/adapter.py:397-846, 3352-3362)
- [x] PLT-204 Agent sees identity prompt and `[Slack app context: user is viewing channel X]` (sl/adapter.py:3364-3380, 4519-4530, 4835-4839)
- [x] PLT-205 Thread context block "[Thread context — prior messages ...]" with `[unverified]` marking and reaction markers; 60s cache; watermark delta on rehydration; up to 4 root images (sl/adapter.py:5972-6235, 4441-4505)
- [x] PLT-206 Session thread: DM top-level messages are own sessions unless `dm_top_level_threads_as_sessions:false`; `reply_in_thread`, `cron_continuable_surface` (sl/adapter.py:2833-2861, 2909-2927, 4409-4439)
- [x] PLT-207 Assistant/Agent tabs: suggested prompts (`suggested_prompts`), thread titles (`assistant_thread_titles`), context changes (sl/adapter.py:3687-3891)
- [x] PLT-208 Reaction triggers `reaction_triggers`/`SLACK_REACTION_TRIGGERS` (true=bot messages any emoji; list=those emoji anywhere) with `reaction_trigger_target channel[:thread]`; hook gets all reactions (sl/adapter.py:3893-4072)
- [x] PLT-209 Files: Bearer download only from Slack CDN hosts, SSRF-checked redirects, HTML body rejected, 3 attempts; cap `gateway.max_inbound_media_bytes`, documents <=20MiB; failures noted to the agent (sl/adapter.py:957-967, 4898-5054, 6448-6532)
- [x] PLT-210 Video uploads arriving only as `file_shared` are fetched via `files.info` (sl/adapter.py:4089-4162)
- [x] PLT-211 Voice clips recognised and typed VOICE (sl/adapter.py:939-987, 4507-4517)

Outbound
- [x] PLT-212 39000-char chunks via `chat.postMessage`; `reply_broadcast` broadcasts first chunk only; blank text sends nothing (sl/adapter.py:1039, 2215-2296)
- [x] PLT-213 Markdown->mrkdwn: tables fenced and aligned, fences (language tag stripped), links `<url|label>`, headers/bold `*x*`, italic `_x_`, strike `~x~`, `&<>` escaped, `<!channel|here|everyone>` neutralised (sl/adapter.py:205, 215-290, 3150-3222)
- [x] PLT-214 Block Kit only for single-chunk: `markdown_blocks` (native block <=11500) or `rich_blocks` renderer (50 blocks, 3000/section, header 150, table 100x20/10000 chars), `feedback_buttons`; invalid_blocks falls back to text (sl/adapter.py:3087-3143, 2196-2213, sl/block_kit.py)
- [x] PLT-215 Unfurl options `unfurl_links`/`unfurl_media` from extra (sl/adapter.py:133-146)
- [x] PLT-216 Edit via `chat.update` (first chunk); delete via `chat.delete`; status bubbles edited in place (sl/adapter.py:2366-2464)
- [x] PLT-217 Native streaming `chat.startStream/appendStream/stopStream`, falls back to edit streaming when unsupported or prefix mismatches; stale streams sealed after 15 min; never public for private answers (sl/adapter.py:2488-2729)
- [x] PLT-218 Native task cards for tool progress when enabled (sl/adapter.py:2040-2179)
- [x] PLT-219 Typing = `assistant.threads.setStatus` in threads only: "thinking" then "still working (Xm YYs)" after 30s; `typing_status_text` overrides; cleared on reply (sl/adapter.py:2731-2831)
- [x] PLT-220 Reactions (on by default): eyes then white_check_mark/x, only for DMs or mentions (sl/adapter.py:3247-3291, 4825-4826)
- [x] PLT-221 Uploads `files_upload_v2` with retry, image batches in one call, failure notices (sl/adapter.py:2929-3085, 3436-3529, sl/adapter_image_batch.py)
- [x] PLT-222 `U…/W…` target resolved via `conversations.open` (sl/adapter.py:1976-2006, 6748-6776)
- [x] PLT-223 Standalone send tries each workspace token on channel_not_found-type errors (sl/adapter.py:6694-6699, 6910-6974)
- [x] PLT-224 Handoff thread = seed message ts (sl/adapter.py:1875-1893)

Slash commands, interactivity, setup
- [x] PLT-225 Native slashes generated from command registry (cap 25, `/hermes` first, Slack-reserved names skipped, overflow only via `/hermes <sub>`); one regex listener (hermes_cli/commands_platforms.py:405-500, sl/adapter.py:1649-1654, 6246-6317)
- [x] PLT-226 `/hermes <text>` that is not a subcommand is a normal message; slash replies are ephemeral via `response_url` (5 posts) then `chat.postEphemeral`; per-session slashes keep arrival order (sl/adapter.py:1478-1545, 6256-6317, sl/adapter_slash_reply.py)
- [x] PLT-227 Approval card section (<=3000) + buttons `hermes_approve_once|session|always|deny`, value=session key; requester check, double-click guard, card rewritten with decision/expired (sl/adapter.py:5111-5150, 5797-5827)
- [x] PLT-228 Slash confirm `hermes_confirm_once|always|cancel`, value `session|confirm_id` (sl/adapter.py:5151-5178, 5744-5776)
- [x] PLT-229 Clarify `hermes_clarify_choice_<n>` and `hermes_clarify_other`; retired when answered elsewhere (sl/adapter.py:5571-5625, 5829-5918)
- [x] PLT-230 Model picker actions `hermes_model_provider|model|back|cancel` with 100 live states (sl/adapter.py:112-127, 5180-5569)
- [x] PLT-231 Vault one-time-code modal (sl/adapter_vault_code.py) — tests: `the code of a site is typed into a form that only the person asked can open and send` (packages/platforms/slack/code_tests.blood), `the code goes from the author into the turn, and into no history, title, hook, log or message` (packages/gateway/code_tests.blood)
- [x] PLT-232 Button clicks authorised by the same rules as messages; plugin action handlers gated and acked (sl/adapter.py:5627-5672, 1693-1735)
- [x] PLT-233 App manifest (`hermes slack manifest`, `$HERMES_HOME/slack-manifest.json`): Socket Mode, interactivity, bot scopes and events listed there, assistant/agent view variants (hermes_cli/slack_cli.py:14-78, sl/adapter.py:6992-7014)
- [x] PLT-234 Setup prompts bot+app tokens, allowlist (empty = paired users only), home channel; YAML keys bridge to env per `_YAML_BRIDGE` (sl/adapter.py:6976-7093)

### 3.5 WhatsApp (bridge) (`wa/` = `plugins/platforms/whatsapp/`, `br/` = `scripts/whatsapp-bridge/`, `wc` = `gateway/platforms/whatsapp_common.py`)

Bridge process and lifecycle
PLT-241..254 describe upstream's Node bridge, which the port does not contain (D17): they are void. The adapter's side of the loopback HTTP calls is exercised against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood`.

- [x] PLT-235 Adapter spawns `node bridge.js --port <bridge_port=3000> --session <dir> --mode <self-chat|bot>` and talks HTTP on 127.0.0.1; enabled by `WHATSAPP_ENABLED` (wa/adapter.py:1083-1105, 682-716) (a configured `bridge_script` is started; the bridge itself is not part of the port, D17)
- [x] PLT-236 Fatal codes: `whatsapp_node_missing`, `whatsapp_node_probe_timeout`, `whatsapp_bridge_missing`, `whatsapp_not_paired` (no creds.json), `whatsapp_aiohttp_missing`, `whatsapp_web_version_invalid`, `whatsapp_bridge_conflict|foreign_session|unresponsive|exited`, `whatsapp_passkey_required` (wa/adapter.py:897-1000, 1035-1145) (`whatsapp_node_probe_timeout` and `whatsapp_aiohttp_missing` are about Python and do not exist here)
- [x] PLT-237 Session lock; pidfile and env fingerprint; a healthy own bridge is reused unless script hash, package hash, receipts or env changed; a foreign or silent port holder is never killed (wa/adapter.py:137-262, 296-325, 804-858, 1117-1145) — tests `a running bridge is taken over only with the same script, the same settings and a line to WhatsApp`, `the bridge that was written down is ended, also when it ignores the first signal`, `no bridge is ended that is not surely ours: not 0, not 1, not this program or its parents, not a number that went to another`, `the hash of the script and the fingerprint of the settings are upstream's`, `a bridge nobody wrote down is left running, and the error says what to do` (packages/platforms/whatsapp/ownership_tests.blood). `bridge.pid` and `bridge.env-fingerprint` are written as upstream writes them
- [ ] PLT-238 Bridge dependencies installed with npm on demand; log at `<session>/../bridge.log`, rotated at 5MiB, owner-only (wa/adapter.py:284-295, 731-779, 1079-1094) (the port installs no npm packages) <!-- void: D17: this port installs no npm packages -->
- [x] PLT-239 Health wait: 15x1s for HTTP, then connection; dead process reported with exit code (wa/adapter.py:897-950) (health wait and exit code are there; no test of the 15 s and 30 s limits) — Test `a bridge that does not answer is given 15 seconds, one that finds no line to WhatsApp 30` (packages/platforms/whatsapp/bridge_tests.blood)
- [x] PLT-240 Secondary profiles need a distinct `extra.bridge_port` (wa/bridge_ownership.py, wa/adapter.py:1025-1042) — a second profile gets a free port and keeps it instead of being refused; test `a second profile of one gateway gets a bridge port of its own and keeps it`

Bridge HTTP API (br/bridge.js)
- [ ] PLT-241 Binds 127.0.0.1; rejects non-loopback Host (400) (br/bridge.js:954-981, 1335) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-242 `GET /auth-proof` with `X-Hermes-Bridge-Challenge` returns `authProof` = HMAC-SHA256(token, nonce); client proves listener before sending `Authorization: Bearer`; all other routes 401 without it; token in `<session>/.bridge-token`, env `HERMES_WHATSAPP_BRIDGE_TOKEN`, rotated per spawn (br/bridge.js:983-996, br/bridge_auth.js, wa/adapter.py:427-541) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-243 `GET /messages` drains queued inbound + delivery-status + session_health events (inbound queue max 100) (br/bridge.js:297, 998-1003) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-244 `POST /send {chatId,message,replyTo,mentions}` -> `{success,messageId,messageIds}`; chunks 4096 (`WHATSAPP_MAX_MESSAGE_LENGTH`) with 300ms delay (br/bridge.js:172-173, 1005-1043) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-245 `POST /edit {chatId,messageId,message}`; overflow sent as new messages (br/bridge.js:1045-1077) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-246 `POST /send-media {chatId,filePath,mediaType,caption,fileName,mentions}`: GIF->mp4 gifPlayback (ffmpeg), audio->ogg/opus ptt, else document; 404 if file missing (br/bridge.js:1079-1180) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-247 `POST /send-poll {chatId,question,options,selectableCount}`, `/send-location {chatId,latitude,longitude,name,address}`, `/typing {chatId}`, `/read {key}`, `GET /chat/:id` (br/bridge.js:1182-1290) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-248 `GET /health` -> status, healthy, decrypt, queueLength, uptime, scriptHash, sendReadReceipts, waVersion(+Source), versionRefusals, session, capabilities.outboundMentions (br/bridge.js:1292-1310) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-249 All socket sends serialised with 60s timeout (`WHATSAPP_SEND_TIMEOUT_MS`) (br/bridge.js:174-210) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->

WhatsApp Web protocol behaviour (Baileys 7.0.0-rc13)
- [ ] PLT-250 Multi-device Web protocol with multi-file auth state in the session dir; QR printed in terminal; `--pair-only`, `--pair-json` events (started, qr, connected, disconnected, error) (br/bridge.js:135-139, 512-606, 1312-1325) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-251 Reconnect: 515 after 1s, else 3s; 405 exponential to 300s with version hint after 3; logged-out exits (br/bridge.js:548-585, br/bridge_helpers.js:808-840) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-252 WA Web version: newest of several fetchers (15s bound, cached); pin `whatsapp.web_version` `x.y.z` / `WHATSAPP_WEB_VERSION` (br/bridge_helpers.js:773-897, wc apply_web_version_env) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-253 Passkey pairing with local Chrome/Edge `--passkey-browser`; gateway exits code 78 on challenge before open (br/PASSKEY.md, br/passkey_*.js, br/bridge.js:137-158, 512-530) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [ ] PLT-254 Status-broadcast stanzas are acked (br/status_ack.js) <!-- void: D17: the bridge program is not part of this port; what the port asks of it is checked against a fake bridge in `packages/platforms/whatsapp/bridge_tests.blood` -->
- [x] PLT-255 Decrypt-failure health marks the adapter degraded `whatsapp_session_desync` with re-pair text (br/session_health.js, wa/adapter.py:1436-1470) (said once as a notice; the port has no platform health field to mark)

Intake, behaviour, formatting
- [x] PLT-256 `self-chat` mode (default) processes only the owner's messages to themselves; `bot` mode processes others; owner-typed messages forwarded with `[owner reply] ` when `WHATSAPP_FORWARD_OWNER_MESSAGES` and chat allowlisted; own echoes dropped by reply prefix/sent-id (512) (br/bridge.js:636-800, br/owner_message_gate.js, br/outbound_ids.js, wa/adapter.py:37, 1625-1629)
- [x] PLT-257 `dm_policy`/`group_policy` open|allowlist|disabled|pairing (default pairing), `allow_from`/`group_allow_from`, `WHATSAPP_ALLOWED_USERS`/`_GROUP_ALLOWED_USERS`; phone<->LID mapping honoured; broadcast/newsletter ignored (wa/adapter.py:682-705, wc:_select_allowlist/_is_broadcast_chat/_should_process_message, br/allowlist.js)
- [x] PLT-258 Groups: `require_mention`, `free_response_chats`, reply-to-bot, @number mention, `mention_patterns`, spoken wake word; own mention stripped (wc:_should_process_message, wa/adapter.py:1573-1588)
- [x] PLT-259 Reply prefix default `☤ *Hermes Agent*\n────────────\n` (`reply_prefix`/`WHATSAPP_REPLY_PREFIX`, literal `\n` expanded); chunk limit 4096 minus prefix, min 1024 (br/bridge.js:168-171, wc:_outgoing_chunk_limit)
- [x] PLT-260 Markdown->WhatsApp: `**`/`__`->`*`, `*`->`_`, `~~`->`~`, headers->bold, `[t](u)`->`t (u)`; code protected; invisible chars stripped, odd spaces normalised (wc:format_message/_sanitize_outbound_text)
- [x] PLT-261 Read receipts only when `send_read_receipts`/`WHATSAPP_SEND_READ_RECEIPTS` (default off), sent after admission (wa/adapter.py:1416-1427, 1481-1490)
- [x] PLT-262 Adapter polls `/messages` every 1s; per-chat ordering; text debounce; split threshold 6000 (wa/adapter.py:1383-1427, 1492)
- [x] PLT-263 Inbound: text, image, video, ptt/audio, document (text types <=100KB inlined), sticker, location, live location, contact(s), reactions, polls and poll votes; quoted text/media; media download failures appended as note (br/bridge_helpers.js:259-600, wa/adapter.py:1494-1643)
- [x] PLT-264 Clarify with 2-12 choices is a native poll; votes arrive as messages (wa/adapter.py:1307-1317, br/bridge.js:802-868)
- [x] PLT-265 Outbound media by bridge type, voice flag, documents with filename; location; mentions (wa/adapter.py:1286-1353, 1645-1660)
- [x] PLT-266 Standalone send needs the gateway-minted token, verifies bridge session ownership, sends native mentions only if bridge advertises them (wa/adapter.py:1662-1760)
- [x] PLT-267 Send targets: JIDs `@g.us|@s.whatsapp.net|@lid|@broadcast|@newsletter` verbatim, E.164 numbers (wa/adapter.py:1828-1830)
- [x] PLT-268 `hermes whatsapp` wizard: mode, allowed numbers, npm install, QR pair, then `WHATSAPP_ENABLED=true` (hermes_cli/main_platform_setup.py:29-295) — mode, allowed numbers, pairing, then `WHATSAPP_ENABLED=true`: test `hermes whatsapp keeps each answer and enables the chat only after a pairing`; the install of npm packages is left out on purpose (D17, PLT-238)
- [x] PLT-269 Platform hint text, byte-exact (wa/adapter.py:1817-1823)

### 3.6 WhatsApp Cloud API (`wac/` = `plugins/platforms/whatsapp_cloud/`)

- [x] PLT-270 Requires `WHATSAPP_CLOUD_PHONE_NUMBER_ID` + `WHATSAPP_CLOUD_ACCESS_TOKEN` (`whatsapp_cloud_unconfigured`); Graph `https://graph.facebook.com/<api_version=v20.0>/<phone_id>/…`, Bearer (wac/adapter.py:61-66, 288-305)
- [x] PLT-271 Webhook server: port 8090, path `/whatsapp/webhook`, `/health`, dual-stack; extra `webhook_host/port/path, health_path, api_version` (wac/adapter.py:61-66, 188-192, 306-327) (loopback unless a host is set; a public one only with the channel's secret; IPv4 only, no dual-stack)
- [x] PLT-272 GET verify: `hub.mode=subscribe` + constant-time `hub.verify_token` echoes `hub.challenge`; 503/400/403 otherwise (wac/adapter.py:742-756)
- [x] PLT-273 POST: body cap 3MiB (413), 503 without app secret, `X-Hub-Signature-256` HMAC-SHA256 else 401, non-object 400, else 200 (wac/adapter.py:757-794)
- [x] PLT-274 `GET /health` JSON status, platform, verify_token_configured, app_secret_configured, ffmpeg_present (wac/adapter.py:734-741)
- [x] PLT-275 Only `whatsapp_business_account` `messages` changes matching WABA id (`WHATSAPP_CLOUD_WABA_ID`) and phone id; statuses logged; wamid dedup 5000 (wac/adapter.py:273-282, 795-841)
- [x] PLT-276 DM only: group-shaped messages dropped with warning; system/reaction/unsupported skipped (wac/adapter.py:99, 1053-1085)
- [x] PLT-277 `dm_policy` default allowlist when allowlist set else open; `WHATSAPP_CLOUD_DM_POLICY`→`WHATSAPP_DM_POLICY`; group_policy default open; allow ids: E.164 digits or BSUID `XX.…` (wac/adapter.py:109-111, 193-228, 247-272)
- [x] PLT-278 Text send `{messaging_product,recipient_type:"individual",to,type:"text",text:{body,preview_url:true}}`, `context.message_id` on first chunk; 4096 minus prefix (wac/adapter.py:378-412)
- [x] PLT-279 Typing = mark-read + `typing_indicator` on last inbound wamid; code 131009 ignored (wac/adapter.py:413-438)
- [x] PLT-280 Media: upload `POST …/media` multipart, send by id or link; caps image 5MB, video/audio 16MB, document 100MB, sticker 100KB; caption on image/video/document (wac/adapter.py:73-85, 561-647)
- [x] PLT-281 Voice: MP3 transcoded to ogg/opus with ffmpeg, else sent as audio (wac/adapter.py:648-685)
- [x] PLT-282 Inbound media fetched by Graph id then URL into `platforms/whatsapp_cloud/media`; document captions/filenames; text docs <=100KB inlined (wac/adapter.py:100-101, 163, 686-733, 1013-1052)
- [x] PLT-283 Reply context from sent-text store; forwarded text made inert (wac/adapter.py:1086-1100)
- [x] PLT-284 Clarify: <=3 reply buttons, else list message (10 rows + Other); ids `cl:<id>:<idx|other>` (wac/adapter.py:439-512)
- [x] PLT-285 Approval buttons `appr:<id>:approve|deny` (no session/always); slash confirm `sc:once|always|cancel:<id>`; 20-char titles, 1024 body; stale/unauthorised taps handled, confirmation text sent (wac/adapter.py:513-555, 862-1012)
- [x] PLT-286 Setup wizard validates phone id (13-18 digits), access token (>=100), app secret (32 hex), generates verify token, explains tunnel (wac/setup_wizard.py:25-379)
- [x] PLT-287 Platform hint text (wac/adapter.py:1149-1158)

### 3.7 Signal (`sg/` = `plugins/platforms/signal/`)

- [x] PLT-288 Talks to external signal-cli daemon: SSE `GET /api/v1/events?account=…` with `Last-Event-ID` resume, JSON-RPC `POST /api/v1/rpc`, health `GET /api/v1/check`; `SIGNAL_HTTP_URL`, `SIGNAL_ACCOUNT` (sg/adapter.py:306-343, sg/rpc.py)
- [x] PLT-289 Reconnect backoff 2s doubling to 60s with 20% jitter; idle 120s triggers check every 30s, failure forces reconnect (sg/adapter.py:49-52, 306-374)
- [x] PLT-290 RPC methods used: send, sendTyping, sendReaction, getAttachment, listContacts, getContact; response caps 16MiB (attachment larger) (sg/adapter.py, sg/rpc.py:8-22)
- [x] PLT-291 Note-to-self via syncMessage.sentMessage; own echoes dropped by sent timestamp (512, 300s); stories ignored (`SIGNAL_IGNORE_STORIES` true) (sg/adapter.py:375-388, 427-460, 752-773)
- [x] PLT-292 Groups only if in `SIGNAL_GROUP_ALLOWED_USERS` (`*`); chat id `group:<id>`; `SIGNAL_REQUIRE_MENTION`; own mention stripped, others rendered (sg/adapter.py:135-145, 389-406, 522-532)
- [x] PLT-293 `SIGNAL_ALLOWED_USERS` default `*` at adapter; numbers/UUIDs mapped via listContacts cache (sg/adapter.py:200, 533-603)
- [x] PLT-294 Attachments <=100MB fetched only for authorised senders; type by MIME; AAC remuxed to m4a; non-voice audio = AUDIO (sg/adapter.py:99-134, 407-426, sg/rpc.py:8)
- [x] PLT-295 Quote → reply_to id/text/author (sg/adapter.py:540-555)
- [x] PLT-296 Limit 8000 UTF-16, ` (i/n)` suffixes; no editing (sg/adapter.py:48, 185, 696-718)
- [x] PLT-297 Markdown → plain text + `textStyle(s)` `start:len:BOLD|ITALIC|STRIKETHROUGH|MONOSPACE` in UTF-16; headings bold; tables monospaced; bullets normalised (sg/signal_format.py:60-207)
- [x] PLT-298 Typing via sendTyping with failure cooldown; stop on send (sg/adapter.py:774-789, 938-953)
- [x] PLT-299 Reactions 👀→✅/❌, `SIGNAL_REACTIONS` false disables; never for unauthorised senders (sg/adapter.py:954-1011)
- [x] PLT-300 Image batches 32 per message with server token bucket (50), rate-limit code -5 retry once, pacing notice when wait>=10s (sg/adapter.py:805-892, sg/signal_rate_limit.py)
- [x] PLT-301 Standalone send with same batching; `group:<id>` target syntax (sg/standalone.py, sg/register.py)
- [x] PLT-302 Setup: check daemon, account, allowlist (default own number), group ids (sg/setup.py)
- [x] PLT-303 Display tier low, `pii_safe` redaction, platform hint (sg/register.py)

### 3.8 Matrix (`mx/` = `plugins/platforms/matrix/`)

Connection, auth, E2EE
- [x] PLT-304 Matrix Client-Server API via mautrix; `MATRIX_HOMESERVER` plus `MATRIX_ACCESS_TOKEN` or `MATRIX_USER_ID`+`MATRIX_PASSWORD` (device name "Hermes Agent", `MATRIX_DEVICE_ID`); token device mismatch logged and ignored (mx/adapter.py:979-1041)
- [x] PLT-305 Long-poll `/sync` 30s (45s deadline), retry 5s, permanent auth errors stop the loop; initial sync before loop (mx/adapter.py:1159-1228, 1725-1747)
- [x] PLT-306 `MATRIX_PROXY`; media cap `MATRIX_MAX_MEDIA_BYTES` 100MiB (mx/adapter.py:755-757)
- [x] PLT-307 `MATRIX_E2EE_MODE`/`extra.e2ee_mode` off|optional|required (`MATRIX_ENCRYPTION`=true means required); required without deps is fatal `matrix_e2ee_unavailable` (mx/adapter.py:443-460, 1043-1058, 1187-1191)
- [ ] PLT-308 Olm v1/Megolm v1 (vodozemac backend, libolm pickle migration, `MATRIX_E2EE_BACKEND`); SQLite crypto store per profile; reset if device id changed; send keys to unverified devices (mx/olm_vodozemac.py, mx/crypto_backend.py, mx/crypto_store.py, mx/crypto_migration.py, mx/adapter.py:1060-1105) — open: Olm v1 and Megolm v1 are there (packages/olm, read by vodozemac 0.10.0 and reading it: packages/olm/oracle_tests.blood), with a SQLite store for each profile, a new start when the device changes, and keys for unverified devices (test `an encrypted chat is read: late keys, commands, files, and nothing twice or from somebody else` and the others in packages/platforms/matrix/crypt_tests.blood); not there: taking over the stores of libolm and mautrix (a bot that moves here needs a new access token), and `MATRIX_E2EE_BACKEND`, because there is one backend
- [ ] PLT-309 Device key upload verified against server; stale one-time keys abort connect (mx/adapter.py:817-970) — open: built, and switched off until the faults of a review are mended; tests `a device whose keys the server knows otherwise does not start; the optional mode goes on without encryption`, `what cannot be read is said once for each room, without a word of it, and old one-time keys on the server end the start` (packages/platforms/matrix/crypt_tests.blood)
- [ ] PLT-310 Cross-signing: verify with `MATRIX_RECOVERY_KEY`, else bootstrap only when `MATRIX_RECOVERY_KEY_OUTPUT_FILE` is set and write the new key there once (mx/adapter.py:492-566, 1119-1157) — open: not built: it needs the recovery key's format, secret storage (HKDF, AES-CTR, HMAC; AES-CTR is in packages/olm) and the signatures of the three keys. Without it the bot's device shows as unverified, and rooms that share keys with verified devices only do not reach it
- [ ] PLT-311 Encrypted media encrypted/decrypted as attachments; missed room keys shared/requested; undecryptable drops warned once per room (mx/adapter_crypto.py, mx/adapter.py:1675-1688, 1772-1802) — open: built, and switched off until the faults of a review are mended; tests `an encrypted chat is read: …`, `into an encrypted chat nothing goes that others could read, and only those who are there get the key`, `a device that could not get the key gets it later, and a message whose key did not go out is tried once more`, `what cannot be read is said once for each room, …` (packages/platforms/matrix/crypt_tests.blood)

Inbound
- [x] PLT-312 Drops own events (case-insensitive; all if own id unknown), `_`-prefixed bridge senders, `ignore_user_patterns` regexes, edits, `m.notice` unless `process_notices`, events older than startup-5s; clock-skew warning after 3 (mx/adapter.py:1818-1940)
- [x] PLT-313 Opt-in `catch_up_window_seconds` (0-86400) replays messages missed offline using persisted sync token (mx/adapter_catch_up.py) — `a restart answers what it missed, once`, `a stop in the middle of the news: a restart answers what was cut off, and nothing twice`. Different on purpose: the place moves on after the messages are handed over, not before, so that a crash repeats a message instead of losing it; `saved_at` is the time of the place, and `handled` names what lies behind it and is done
- [x] PLT-314 Invites joined only from authorised users; dead invites left; DM detection via m.direct/members (mx/adapter.py:2204-2328, 2686-2761)
- [x] PLT-315 `allowed_rooms` (DMs exempt), `free_response_rooms`, `require_mention` (leading `/` passes), `thread_require_mention`, bot-thread bypass, mention stripping incl. pills and reply fallback (mx/adapter.py:1845-1853, 1942-2020, 2828-2898)
- [x] PLT-316 Threads: `auto_thread` (true), `dm_auto_thread`, `dm_mention_threads`, `session_scope` auto|room|thread (mx/adapter.py:1988-1997, 737-744)
- [x] PLT-317 `!command` rewritten to `/command` (mx/adapter.py:140-180)
- [x] PLT-318 Voice without mention is parked 120s and claimed by sender's bare @mention (5s settle) (mx/voice_mention.py)
- [x] PLT-319 Media m.image/audio/video/file: mxc only, size cap, cached locally; filename-as-body not treated as caption (mx/adapter.py:364-396, 2095-2200)
- [x] PLT-320 Text batching 0.6/2.0s (`HERMES_MATRIX_TEXT_BATCH_*`); 1000-event dedup; read receipts (mx/adapter.py:758-759, 706-707, 2560-2587)
- [x] PLT-321 Reply context from `> <@user>` fallback (mx/adapter.py:188-232, 2022-2036)

Outbound
- [x] PLT-322 `max_message_length`/`MATRIX_MAX_MESSAGE_LENGTH` default=ceiling 15000, min 500; event content capped 45000 bytes (HTML dropped first) (mx/adapter.py:295-333, 2763-2778)
- [x] PLT-323 `m.text` with `org.matrix.custom.html`: sanitised Markdown HTML, `$TeX$` -> `data-mx-maths`, js/data/vbscript links blanked (mx/adapter.py:2917-3015, mx/adapter_html.py)
- [x] PLT-324 `m.mentions` for full MXIDs; `@room` only with `MATRIX_ALLOW_ROOM_MENTIONS` (mx/adapter.py:2763-2826)
- [x] PLT-325 Relations: `m.in_reply_to`; threads `m.thread` with `is_falling_back` (mx/adapter.py:2780-2794)
- [ ] PLT-326 Send timeout 45s; on E2EE failure share keys and retry once (mx/adapter.py:1259-1289) — open: built, and switched off until the faults of a review are mended; test `a device that could not get the key gets it later, and a message whose key did not go out is tried once more` (packages/platforms/matrix/crypt_tests.blood)
- [x] PLT-327 Edit via `m.replace` with `* ` fallback, truncated to fit (mx/adapter.py:1349-1373)
- [x] PLT-328 Typing 30000ms / 0; reactions 👀 then redacted (5s delay) with outcome (mx/adapter.py:1338-1347, 2330-2371, mx/reactions/)
- [x] PLT-329 Media upload with info; images by URL SSRF-checked; voice as MSC3245 with duration and 30-bin waveform (ffprobe/ffmpeg) (mx/adapter.py:95-138, 1375-1505, 1639-1723)
- [x] PLT-330 Approval = reaction prompt ✅🌀♾️❌ (+❎), `MATRIX_APPROVAL_REQUIRE_SENDER` true, `MATRIX_APPROVAL_TIMEOUT_SECONDS` 300, expired/invalid feedback, bot reactions redacted (mx/adapter.py:1507-1567, 2373-2558)
- [x] PLT-331 Model picker (1️⃣-🔟) and choice picker reactions (mx/adapter.py:361-362, 1569-1633, 2454-2492)
- [x] PLT-332 Handoff thread = seed message; room create/invite/redact/presence helpers (mx/adapter.py:1291-1306, 2601-2647)
- [x] PLT-333 Standalone send `PUT /_matrix/client/v3/rooms/{room}/send/m.room.message/{txn}` (media via adapter) (mx/adapter.py:3017-3076)
- [x] PLT-334 Setup wizard and YAML bridge `_YAML_BRIDGE`; home room env `MATRIX_HOME_ROOM` (mx/adapter.py:3078-3170, mx/gateway_env.py)

### 3.9 Mattermost (`mm/` = `plugins/platforms/mattermost/`)

- [x] PLT-335 Config `extra.url`/`MATTERMOST_URL` + token/`MATTERMOST_TOKEN` (both required); Bearer auth; `GET /api/v4/users/me` on connect (mm/adapter.py:85-105, 267-292)
- [x] PLT-336 WebSocket `/api/v4/websocket` (ws/wss), `authentication_challenge`, heartbeat 30s; backoff 2-60s, 20% jitter; 401/403 fatal `mattermost_auth_error` (mm/adapter.py:47, 509-565)
- [x] PLT-337 Only `posted` events; skip own, system-type (except attachment link preview), duplicates (mm/adapter.py:629-649)
- [x] PLT-338 DMs ungated; channels: `allowed_channels` whitelist, `require_mention` (true), `free_response_channels`; mention `@username`/`@userid` stripped (mm/adapter.py:567-587)
- [x] PLT-339 `reply_mode`/`MATTERMOST_REPLY_MODE` off|thread: root_id resolved via `GET posts/{id}`; channel posts become thread ids (mm/adapter.py:128-130, 229-245, 304-310, 650-652)
- [x] PLT-340 Bot senders: `MATTERMOST_BOT_USERS`, `allow_bots` none|mentions|all, `users/{id}` is_bot lookup (1s timeout, cache 60s/10s/4096) (mm/adapter.py:49-52, 140-160, 658-672)
- [x] PLT-341 Attachments downloaded (`files/{id}/info`, `files/{id}`) only for authorised senders; type photo/voice/document; `/` prefix is command (mm/adapter.py:589-694)
- [x] PLT-342 Post limit 4000, chunked; `POST /api/v4/posts`; `disable_mentions` prop on every post (mm/adapter.py:40, 59-64, 312-322)
- [x] PLT-343 Broken thread root on a final reply: repost flat with "⚠️ Mattermost thread delivery failed; posting final reply in channel." (mm/adapter.py:207-227)
- [x] PLT-344 Typing `POST users/{bot}/typing`; edit `PUT posts/{id}/patch` (mm/adapter.py:333-338)
- [x] PLT-345 Files `POST /api/v4/files` multipart (60s); URL media SSRF-checked, 3 tries, link fallback; multi-image 5 file_ids per post (mm/adapter.py:251-265, 375-507)
- [x] PLT-346 Markdown passed through, images rewritten to links (mm/adapter.py:361-373)
- [x] PLT-347 Standalone send, wizard (URL, token, allowlist, home `/sethome`), YAML bridge require_mention/free_response_channels/allowed_channels (mm/adapter.py:697-820)

### 3.10 IRC (`irc/` = `plugins/platforms/irc/`)

- [x] PLT-348 Env `IRC_SERVER`,`IRC_CHANNEL` (required), `IRC_PORT`, `IRC_NICKNAME` (hermes-bot), `IRC_USE_TLS` (true), `IRC_SERVER_PASSWORD`, `IRC_NICKSERV_PASSWORD`, extra equivalents (irc/adapter.py:119-145)
- [x] PLT-349 Connect 30s: PASS, NICK, USER `0 * :Hermes Agent`, wait 001 (30s), NickServ IDENTIFY + 2s, JOIN; one identity lock (irc/adapter.py:159-191)
- [x] PLT-350 PING/PONG; 433 nick retry `_`, `_1`, ...; track own NICK; read loop serial (irc/adapter.py:122, 282-302)
- [x] PLT-351 Channel messages only when prefixed `nick:`/`nick,`/`nick `; DMs always; `extra.allowed_users` case-insensitive; CTCP ACTION -> `* nick text`, other CTCP ignored (irc/adapter.py:304-325)
- [x] PLT-352 Markdown stripped (links `text (url)`), one PRIVMSG per line, split at min(max_message_length=450, 510-overhead) bytes, 0.3s between; control chars stripped; illegal chat_id rejected (irc/adapter.py:100-102, 211-256)
- [x] PLT-353 No typing/media; QUIT with localised message; lost connection is retryable fatal (irc/adapter.py:193-209, 228, 258-280)
- [x] PLT-354 Standalone send: ephemeral connection, derived nick (<=24 base), JOIN channel targets (5s), QUIT (irc/adapter.py:459-590)
- [x] PLT-355 Setup wizard (server, TLS, port, nick, channel, server/NickServ passwords, allowlist) (irc/adapter.py:351-450)

### 3.11 ntfy (`ntfy/`)

- [x] PLT-356 `NTFY_TOPIC` (required), `NTFY_PUBLISH_TOPIC` (=topic), `NTFY_SERVER_URL` (https://ntfy.sh), `NTFY_TOKEN` (`user:pass` Basic else Bearer), `markdown`/`NTFY_MARKDOWN` -> `X-Markdown` (ntfy/adapter.py:44-80, 118-135)
- [x] PLT-357 Subscribe `GET {server}/{topic}/json?poll=false` streaming, read timeout 90s; backoff 2,5,10,30,60 reset after 60s healthy; 401/404 fatal (ntfy/adapter.py:48-49, 156-222)
- [x] PLT-358 Only `message` events; skip own tag `hermes-agent` and duplicates (300s/1000); chat and user = topic (never title), type dm (ntfy/adapter.py:243-272)
- [x] PLT-359 Publish `POST {server}/{topic}` text/plain, `X-Tags: hermes-agent`, truncate (not split) at 4096; 15s; `HTTP <code>: <body>` errors (ntfy/adapter.py:274-297)
- [x] PLT-360 Standalone publish path; YAML/env keys (ntfy/adapter.py:310-375)

### 3.12 Email (`em/` = `plugins/platforms/email/`)

- [x] PLT-361 Required `EMAIL_ADDRESS`, `EMAIL_PASSWORD`, `EMAIL_IMAP_HOST`, `EMAIL_SMTP_HOST` (blank = missing); `EMAIL_IMAP_PORT` 993, `EMAIL_SMTP_PORT` 587, `EMAIL_POLL_INTERVAL` 15, `platforms.email.*` equivalents (em/adapter.py:234-240, 497-530, 658-664)
- [ ] PLT-362 `EMAIL_{IMAP,SMTP}_SECURITY` tls|starttls|plain (aliases; SMTP default tls on 465 else starttls); `..._TLS_VERIFY` true, off warns on non-loopback (em/adapter.py:42, 117-132, 511-515) (Adapter warning tested. The gateway reports unsupported verification opt-out and always verifies certificates.) — open: the warning is tested; certificates are always verified, because Blood's TLS client cannot leave it out, and the gateway says so
- [x] PLT-363 SMTP 30s; connection failure retried IPv4-only; TLS errors not retried (em/adapter.py:151-190, 576-586)
- [x] PLT-364 IMAP `ID` sent only if advertised (name/version/vendor/support-email) (em/adapter.py:192-216)
- [x] PLT-365 First connect marks all existing UIDs seen; reconnect restores snapshot and processes outage mail; seen set capped 2000 (em/adapter.py:535-545, 594-617)
- [x] PLT-366 SMTP auth: permanent 5xx becomes non-retryable `email_auth_error` after 5 in a row (em/adapter.py:484, 619-656)
- [x] PLT-367 Poll `UID SEARCH UNSEEN`; peek headers (<=64KiB), authorise before fetching body; rejected/oversize marked `\Seen`; fetch failure is retryable fatal (em/adapter.py:65-71, 684-783)
- [x] PLT-368 Drops self, noreply/bounce patterns, automated headers (Auto-Submitted, Precedence, X-Auto-Response-Suppress, List-Unsubscribe) (em/adapter.py:43-48, 218-222, 829-833)
- [x] PLT-369 Strict single-address From parsing (<=2048 chars); ambiguous forms yield no identity (em/adapter.py:303-327)
- [x] PLT-370 Sender authentication required by default: only topmost `Authentication-Results` from `authserv_id`/`EMAIL_AUTHSERV_ID`, DMARC/DKIM/SPF aligned with From domain; opt out `require_authenticated_sender:false` / `EMAIL_TRUST_FROM_HEADER`; specific drop-reason logs (em/adapter.py:336-440, 507-510, 866-875)
- [x] PLT-371 `EMAIL_ALLOWED_USERS` (+`GATEWAY_ALLOWED_USERS`), local-part-only entries never match; `EMAIL_ALLOW_ALL_USERS`; `unauthorized_dm_behavior` pair|decline admits strangers (em/adapter.py:816-864)
- [x] PLT-372 Text `[Subject: S]\n\nbody` unless `Re:`; empty `(empty email)`; text/plain preferred else stripped HTML; charset aliases; attachments cached, `skip_attachments` (em/adapter.py:243-300, 442-465, 878-899)
- [x] PLT-373 Reply: `Re:` subject (default "Hermes Agent"), In-Reply-To+References, `Message-ID <hermes-<12hex>@domain>`, plain UTF-8, limit 50000 (em/adapter.py:49, 913-952)
- [x] PLT-374 Files attached base64 octet-stream; multiple images one mail; URL images as `Image: <url>` lines (em/adapter.py:467-474, 954-1015)
- [x] PLT-375 Standalone send with localised subject; target regex; platform hint; `EMAIL_HOME_ADDRESS` (em/adapter.py:1023-1087, em/gateway_env.py)

### 3.13 Google Chat (`gc/` = `plugins/platforms/google_chat/`)

- [x] PLT-376 Inbound either Pub/Sub pull (`GOOGLE_CHAT_SUBSCRIPTION_NAME` = `projects/P/subscriptions/S`) or HTTP events; project from `GOOGLE_CHAT_PROJECT_ID`/`GOOGLE_CLOUD_PROJECT`/subscription, mismatch is config error (gc/adapter.py:148, 566-592)
- [x] PLT-377 Credentials: `service_account_json` (path or inline) -> `GOOGLE_APPLICATION_CREDENTIALS` -> ADC (refused across profiles); scopes chat.bot, pubsub; distinct error texts (gc/adapter.py:38-58, 151, 276-308, 370-382) — test `Google Chat takes the login of gcloud when nothing else is set, for the gateway's own profile only, and says what is wrong`
- [x] PLT-378 Connect: check subscription (not found / permission fatal), resolve and cache bot user id (gc/adapter.py:626-668, 700-765)
- [x] PLT-379 Pub/Sub flow control `max_messages` 1, `max_bytes` 16MiB; reconnect full-jitter 2..120s, 10 attempts; always ack (nack only on shutdown) (gc/adapter.py:472-474, 785-830, 910-953)
- [x] PLT-380 HTTP events: Google ID token (audience = `http_events_audience` or url; certs cached 300s) with allowed service-account emails; error codes `missing_google_bearer`, `invalid_google_bearer`, `unexpected_google_bearer_identity`, `google_chat_http_events_not_configured` (gc/adapter.py:66-112, 978-992)
- [x] PLT-381 Accepts Workspace Add-on, native `MESSAGE`, and relay-flat envelopes; drops BOT senders; dedup by message name (gc/adapter.py:832-908)
- [x] PLT-382 dm vs group by space type; DM thread is a session only after second message in same thread, counts persisted `{chat:{thread:n}}` atomically (gc/adapter.py:309-368, 1052-1085)
- [x] PLT-383 Slash command ids become `/cmd_<id>`; quoted message gives reply context (gc/adapter.py:445-462, 1065-1070)
- [x] PLT-384 Attachments via `media.download`, `downloadUri` only on Google hosts, Drive files skipped; undelivered note; authorised senders only (gc/adapter.py:169-172, 1090-1190)
- [x] PLT-385 Send: 4000 chars split at newline, `markupSyntax` chat, `messageReplyOption=REPLY_MESSAGE_FALLBACK_TO_NEW_THREAD`; thread from metadata/reply/last inbound (not for cron) (gc/adapter.py:152, 392-425, 1348-1385)
- [x] PLT-386 Retry 3x (429/5xx/transport) 1-8s; 403 fatal `chat_forbidden`; 404 "target not found"; 429 warning after 5 (gc/adapter.py:154-157, 1195-1250, 1392-1410) (the three tries are those of the shared delivery, `kit.send_text`, 2 s and 4 s apart; the adapter does not repeat on its own, and a request that broke after leaving is not sent again)
- [x] PLT-387 Markdown -> Chat: headers/bold `*x*`, links `<url|text>`, code protected, invisible chars removed (gc/cards.py:32-70)
- [x] PLT-388 Typing = placeholder message (`typing_status_text`) patched into the reply; leftovers patched to no-reply/interrupted/"·" (never deleted); one per chat+thread (gc/adapter.py:1432-1558)
- [x] PLT-389 Edit = patch with updateMask, truncated `…`; delete supported (gc/adapter.py:1302-1346)
- [x] PLT-390 Clarify renders cardsV2 buttons `hermes_clarify{clarify_id,choice}` + Other; card spec schema (text, decorated text, image, buttons, selection) (gc/adapter.py:1254-1300, gc/cards.py:72-196). UNKNOWN: no handler for the card-click event found; clicks are only logged (gc/adapter.py:942-944)
- [x] PLT-391 Native file upload needs per-user OAuth (`chat.messages.create`, redirect `http://localhost:1`, PKCE); per-sender token, legacy fallback; else notice with host path and `/setup-files` hint (gc/adapter.py:1615-1750, gc/oauth.py:40-57)
- [x] PLT-392 `/setup-files` status|start|revoke|<code or URL> (authorised only); CLI equivalents; private token files; user supplies client_secret.json (gc/setup_files.py:36-130, gc/oauth.py:269-430) — The chat command, its private files and the user's own `client_secret.json` are tested in packages/platforms/google_chat/loopback_tests.blood. The other way in upstream is a Python script that is started by its path, no command of `hermes`
- [x] PLT-393 Env `GOOGLE_CHAT_{HOME_CHANNEL,ALLOWED_USERS,ALLOW_ALL_USERS,MAX_MESSAGES,MAX_BYTES,BOOTSTRAP_SPACES,DEBUG_RAW,HTTP_EVENTS_*}`; wizard walkthrough; logs redact subscription/topic/SA (gc/adapter.py:173-177, 1798-1880)
- [x] PLT-394 Standalone send with SA; chat id `spaces|users/...`, thread `spaces/X/threads/Y` (gc/adapter.py:1882-1960)

### 3.14 Microsoft Teams (`tm/` = `plugins/platforms/teams/`)

- [x] PLT-395 Bot Framework webhook `POST /api/messages` (port 3978, `TEAMS_PORT`/`TEAMS_HOST`, dual-stack), `GET /health` -> `ok`, body <=1MiB (tm/adapter.py:93-98, 611-660) (loopback unless a host is set; a public one only with the channel's secret; IPv4 only, no dual-stack)
- [x] PLT-396 Credentials `TEAMS_CLIENT_ID/CLIENT_SECRET/TENANT_ID` (extra wins); fatal `MISSING_CREDENTIALS`/`MISSING_SDK`/`CONNECT_FAILED` (tm/adapter.py:368-381, 611-662) (there is no SDK to miss)
- [x] PLT-397 Inbound JWT validated against Entra/Bot Framework keys with limits: 4 pending, 10s body, 3 key-miss lookups per 10s with retry-after (tm/adapter.py:142-286) — test `Teams takes four callers at once and gives a whole request ten seconds, however its bytes trickle in`
- [x] PLT-398 Outbound token `login.microsoftonline.com/{tenant}/oauth2/v2.0/token` scope `https://api.botframework.com/.default`, refreshed 300s early (tm/adapter.py:107-117, 675-700)
- [x] PLT-399 Service URL allowlist smba.trafficmanager.net / smba.infra.gov.teams.microsoft.us (https); `TEAMS_SERVICE_URL`; conversation id charset check (tm/adapter.py:100-106, 135-140, 405-440)
- [x] PLT-400 Drop self and duplicates; `TEAMS_REQUIRE_MENTION` (false) for non-personal chats (mention entity or reply to bot); strip `<at>` tags; user = AAD object id (tm/adapter.py:601-609, 722-778)
- [x] PLT-401 Attachments: file.download.info, images (Bot token only for allowed hosts), direct URLs; SSRF guarded; kind precedence document>photo>video>audio (tm/adapter.py:543-545, 702-834)
- [x] PLT-402 Send markdown chunks; numeric reply_to uses threaded reply with fallback; proactive send via cached conversation reference (tm/adapter.py:843-858, 963-984)
- [x] PLT-403 Typing activity; no edit support (tm/adapter.py:986-989)
- [x] PLT-404 Media: URL by reference, local file as base64 data URI, optional caption (tm/adapter.py:991-1040)
- [x] PLT-405 Approval Adaptive Card 1.4, `Action.Execute` verb `hermes_approve` data `{session_key,prompt_id,request_id,hermes_action: approve_once|approve_session|approve_always|deny}`; command preview 2000; card replaced on resolve/expiry (tm/adapter.py:546-566, 869-961)
- [x] PLT-406 Card clicks default-deny: need `TEAMS_ALLOWED_USERS` (`*`) or `TEAMS_ALLOW_ALL_USERS` (tm/adapter.py:904-920)
- [x] PLT-407 Standalone send text-only via REST `v3/conversations/{id}/activities` (15s) (tm/adapter.py:405-465)
- [x] PLT-408 Setup wizard via Teams CLI instructions (tm/adapter.py:1046-1090)
- [x] PLT-409 Summary writer (used by teams-pipeline plugin): `delivery_mode` incoming_webhook|graph, `TEAMS_INCOMING_WEBHOOK_URL`, `TEAMS_GRAPH_ACCESS_TOKEN`, `TEAMS_TEAM_ID`+`TEAMS_CHANNEL_ID` or `TEAMS_CHAT_ID`; HTML body to Graph (tm/summary_writer.py)

### 3.15 LINE (`line/` = `plugins/platforms/line/`)

- [x] PLT-410 `LINE_CHANNEL_ACCESS_TOKEN`+`LINE_CHANNEL_SECRET` required; one lock per token; `GET /v2/bot/info` for self id (line/adapter.py:349-360, 439-452)
- [x] PLT-411 Webhook port 8646 (`LINE_PORT`, `LINE_HOST` dual-stack) path `/line/webhook` + `/health`; body 1MiB->413; `X-Line-Signature` base64 HMAC-SHA256->401; bad JSON 400 (line/adapter.py:64-72, 141-150, 465-526) (loopback unless a host is set; a public one only with the channel's secret; IPv4 only, no dual-stack)
- [x] PLT-412 Dedup by `webhookEventId`; `LINE_ALLOWED_USERS/GROUPS/ROOMS`, `LINE_ALLOW_ALL_USERS`; follow/unfollow/join/leave ignored (line/adapter.py:215-224, 381, 528-548)
- [x] PLT-413 Types text, image/video/audio/file (content API, digit-only id), sticker `[sticker: kw]`, location `[location: ...]` as inert references (line/adapter.py:86-88, 265-275, 550-582, 663-683)
- [x] PLT-414 Reply token kept 50s, used once; rest via push; batches of 5 (line/adapter.py:62-63, 713-716, 911-941)
- [x] PLT-415 Markdown stripped keeping URLs, `- ` -> `• `; chunks 4500 (hard 5000), max 5 bubbles then `…` (line/adapter.py:60-62, 90-139, 288-297)
- [x] PLT-416 Loading indicator for DMs (`U...` ids), 5-60s steps of 5 (line/adapter.py:253-263)
- [x] PLT-417 Slow reply: after `LINE_SLOW_RESPONSE_THRESHOLD` (45s, 0 off) spend reply token on a postback button (label<=20, text<=160, data `{"action":"show_response","request_id"}`); final answer cached until tapped; interim sends bypass (line/adapter.py:73-80, 299-337, 685-708, 732-769)
- [x] PLT-418 Postback: authorised tapper only, same chat; states pending/ready/delivered/error/expired with `LINE_{PENDING,DELIVERED,INTERRUPTED,EXPIRED}_TEXT`, `LINE_BUTTON_LABEL`; push fallback for ready (line/adapter.py:584-661)
- [x] PLT-419 Outbound media served from `/line/media/{token}/{filename}` (30 min, 410 after, allowed roots temp/HERMES_HOME); needs HTTPS `LINE_PUBLIC_URL`; image<=10MB, audio/video<=200MB; video gets placeholder PNG preview (line/adapter.py:81-90, 771-909)
- [x] PLT-420 Profile-prefix shared ingress, standalone push, env seed, wizard, `LINE_HOME_CHANNEL` (line/adapter.py:386, 980-1025)

### 3.16 BlueBubbles / iMessage (`bb/` = `plugins/platforms/bluebubbles/`)

- [x] PLT-421 `BLUEBUBBLES_SERVER_URL` (http:// added) + `BLUEBUBBLES_PASSWORD` (query param `password`, redacted in errors); `GET /api/v1/ping`, `/api/v1/server/info` (private_api, helper_connected) (bb/adapter.py:75-90, 132-137, 199-201, 257-275)
- [x] PLT-422 Listener `127.0.0.1:8645/bluebubbles-webhook` + `/health`, 1MiB; `BLUEBUBBLES_WEBHOOK_{HOST,PORT,PATH,URL}` (bb/adapter.py:50-55, 276-295, bb/gateway_env.py) (loopback unless a host is set; a public one only with the channel's secret; IPv4 only, no dual-stack)
- [x] PLT-423 Webhook auth token = HMAC-SHA256(password, "bluebubbles-webhook") in URL/`x-password`/`x-guid` headers (bb/adapter.py:98-102, 672-674, 693-696)
- [x] PLT-424 Register `POST /api/v1/webhook` events new-message, updated-message; reuse existing; delete rows carrying the raw password or replaced local URL; hint on 400 for local addresses; warn on remote plain http (bb/adapter.py:104-130, 347-426)
- [x] PLT-425 Disconnect unregisters its webhook only when the callback is non-local; a local registration stays for reuse (bb/adapter.py:306-317, 428-444)
- [x] PLT-426 Accept JSON or form `payload|data|message`; drop fromMe, tapbacks 2000-2005/3000-3005, other event types; missing fields 400 (bb/adapter.py:62-64, 622-645, 697-716, 750)
- [x] PLT-427 Group (`;+;`) wake words when `require_mention`: default `hermes`/`hermes agent` patterns, leading match stripped; spoken mention in voice memo (bb/adapter.py:58-61, 203-219, 717-745)
- [x] PLT-428 Attachments `GET /api/v1/attachment/{guid}/download` (authorised only), CAF voice; `(attachment)` text (bb/adapter.py:598-670, 735-750)
- [x] PLT-429 Read receipt `POST chat/{guid}/read`; typing POST/DELETE `chat/{guid}/typing` (Private API only) (bb/adapter.py:244-255, 568-577)
- [x] PLT-430 Send: markdown stripped (links kept), one bubble per paragraph, 4000 limit without (n/m) suffix, `POST /api/v1/message/text` with tempGuid; reply via private-api selectedMessageGuid (bb/adapter.py:56, 480-507, 593-596)
- [x] PLT-431 Chat guid resolve via `POST /api/v1/chat/query` (limit 100, identifier match only, LRU 500); unknown address -> `chat/new` (bb/adapter.py:446-478)
- [x] PLT-432 Attachments out `POST /api/v1/message/attachment` multipart, `isAudioMessage`, 120s, caption as separate text (bb/adapter.py:509-566)
- [x] PLT-433 Env `BLUEBUBBLES_{ALLOWED_USERS,ALLOW_ALL_USERS,HOME_CHANNEL,SEND_READ_RECEIPTS,REQUIRE_MENTION,MENTION_PATTERNS}`; standalone text send; wizard; no editing (bb/adapter.py:164, 782-855)

### 3.17 Photon (`ph/` = `plugins/platforms/photon/`)

Setup and credentials
- [x] PLT-434 `hermes photon setup [--project-name --phone --first-name --last-name --email --no-browser --skip-sidecar-install]`, `status`, `install-sidecar`, `telemetry on|off` (ph/cli.py:25-60) — tests `setup goes from nothing to a registered number, and a second run keeps what works`, `telemetry is a word in .env, and the sidecar is named, not installed` (packages/platforms/photon/account_tests.blood); the command is in the tree of commands (test `every pinned command and alias reaches its own help`)
- [x] PLT-435 RFC 8628 device flow `POST {dashboard}/api/auth/device/code` and `/device/token`; validate via `/api/auth/get-session` and `/api/projects/`; OAuth client id must be user-configured (ph/auth.py:44-45, 298-475) — tests `without a client id the error says how to get one, and a project saved by hand does without the sign-in`, `a token Photon refuses is taken away, one it cannot be asked about is kept` (packages/platforms/photon/account_tests.blood); the client id is the user's own (D12)
- [x] PLT-436 Dashboard `GET/POST /api/projects`, `/{id}/regenerate-secret`, `GET/POST /{id}/lines`; users registered with project Basic auth; wait for opt-in (ph/auth.py:504-735) — tests `setup goes from nothing to a registered number, and a second run keeps what works`, `the wait for the first message ends with it or after five minutes, and a lost answer is one try` (packages/platforms/photon/account_tests.blood)
- [x] PLT-437 Secrets: `PHOTON_PROJECT_ID/SECRET` in `.env`; token and project record in `auth.json` `credential_pool.photon` / `photon_project` (ph/auth.py:54-218, ph/README.md) — test `setup goes from nothing to a registered number, and a second run keeps what works` (packages/platforms/photon/account_tests.blood)

Sidecar lifecycle
- [ ] PLT-438 Node>=24 sidecar, deps installed with `npm ci` (600s cap), stale deps reinstalled under lock; `PHOTON_NODE_BIN`, `PHOTON_SIDECAR_DIR` (ph/adapter.py:77, 220-415) <!-- void: D17: `PHOTON_NODE_BIN` and `PHOTON_SIDECAR_DIR` work; this port installs no sidecar -->
- [x] PLT-439 Spawned on loopback port 8789 with random `X-Hermes-Sidecar-Token`; exits when stdin closes; ready when `POST /healthz` within 15s; reaps stale sidecar on the port; `PHOTON_SIDECAR_AUTOSTART` (ph/adapter.py:61-62, 1138-1315) (a sidecar left on the port is asked to leave with the token in the runtime record; a listener that stays is reported, never signalled)
- [x] PLT-440 Runtime record `<home>/photon-sidecar.json` (0600: port, token, pid) lets standalone senders reuse the live sidecar; no record = cannot send (ph/adapter.py:71, 109-175, 1816-1898)
- [x] PLT-441 Periodic `/probe`, respawn after consecutive hung probes (`PHOTON_PROBE_{INTERVAL,TIMEOUT}_SECONDS`, `PHOTON_PROBE_MAX_FAILURES`, `PHOTON_PROBE_SPACE_ID`); degraded stream exits 75 for restart (`PHOTON_STREAM_*`) (ph/adapter.py:1372-1455, ph/sidecar/index.mjs:98-270, 782-828) (the exit-75 rule lives in upstream's sidecar; the port restarts it when the stream ends and `/healthz` fails)

Inbound
- [x] PLT-442 Single-consumer NDJSON `GET /inbound` with 25s blank heartbeat; dedup 4000/48h (ph/adapter.py:74-75, 860-955, ph/sidecar/index.mjs:929-960)
- [x] PLT-443 Event `{messageId,platform,space{id,type,phone},sender{id},content{type: text|attachment|voice|reaction|richlink|group|reply|poll_option|read},timestamp}` (ph/sidecar/index.mjs:642-666)
- [x] PLT-444 Attachments inline base64 up to `PHOTON_MAX_INLINE_ATTACHMENT_BYTES` 20MiB else `[Photon attachment|voice received: ...]` marker; U+FFFC placeholder waits 15s; richlink preview artwork suppressed 30s (ph/adapter.py:76, 84-85, 542-665, 998-1011, 1066-1074) (upstream's 15 s wait only writes a log line; the port drops the placeholder at once)
- [x] PLT-445 Group wake words with `PHOTON_REQUIRE_MENTION` / `PHOTON_MENTION_PATTERNS` (same defaults as BlueBubbles); spoken mention (ph/adapter.py:88, 758-775, 1089-1135)
- [x] PLT-446 Reply context; reaction on own message -> `reaction:added:<emoji>`; poll vote -> plain text answer; read events ignored; read receipts sent unless `PHOTON_READ_RECEIPTS=false` (ph/adapter.py:957-960, 1031-1088, ph/sidecar/index.mjs:624-640) (the text of an old reply target comes from the sidecar only: there is no index of sent texts)

Outbound
- [x] PLT-447 Sidecar routes `/send{spaceId,text,format text|markdown}`, `/send-richlink{url}`, `/send-attachment{path,name,mimeType,caption,kind}`, `/react`, `/unreact`, `/send-poll{title,options>=2}`, `/send-effect{text,effect}`, `/typing{state}`, `/probe`, `/healthz`, `/shutdown`; body 2MiB (ph/sidecar/index.mjs:829, 1027-1250)
- [x] PLT-448 8000 limit; `PHOTON_MARKDOWN` true else stripped; URL-only reply sent as richlink (ph/adapter.py:63, 441-480, 1681-1700)
- [x] PLT-449 Error classes incl. target-not-allowed text for shared lines; retryable patterns (`PHOTON_RETRYABLE_PATTERNS`); plain-text fallback (ph/adapter.py:79-94, 186-218, 1633-1680, ph/sidecar/index.mjs:862-922)
- [x] PLT-450 Typing with 5s per-chat cooldown (ph/adapter.py:86, 1520-1535)
- [x] PLT-451 `PHOTON_REACTIONS` (false): 👀 then 👍/👎; add/remove reaction also exposed to tools (ph/adapter.py:1574-1622)
- [x] PLT-452 Clarify with choices = native poll, numbered fallback (ph/adapter.py:1460-1478)
- [x] PLT-453 `PHOTON_ALLOWED_USERS`, `PHOTON_ALLOW_ALL_USERS`, `PHOTON_HOME_CHANNEL` (space id or E.164), `PHOTON_TELEMETRY`, `PHOTON_{DASHBOARD,SPECTRUM}_HOST` (ph/README.md, ph/plugin.yaml)

### 3.18 Buzz (`bz/` = `plugins/platforms/buzz/`)

- [x] PLT-454 All REST-like operations shell out to the `buzz` CLI (`BUZZ_CLI_PATH` or PATH) with only `BUZZ_RELAY_URL`, `BUZZ_PRIVATE_KEY`, `BUZZ_AUTH_TAG` injected; 30s timeout -> exit 124; JSON error `{error,message}` bounded 900 chars; exit 2 retryable (bz/adapter.py:393-442)
- [x] PLT-455 CLI verbs: `users get [--pubkey]`, `channels list|get`, `messages send --channel --content - [--reply-to --mention --file]`, `messages edit|delete --event`, `messages get`, `reactions add --event --emoji`; send receipt `{accepted,event_id}` (bz/adapter.py:442-460, 616-700, 822-901)
- [x] PLT-456 Key: `BUZZ_PRIVATE_KEY` (nsec or hex) or credentials file (`BUZZ_CREDENTIALS_FILE`, `~/.config/buzz`; fields nsec, private_key_hex, private_key); never from config.yaml (bz/adapter.py:153, 339-391)
- [x] PLT-457 Connect errors `config_missing`, `cli_missing`, `config_invalid`, `connect_failed`, `ws_auth_failed`; identity lock relay:pubkey; `BUZZ_CHANNELS` else all joined (bz/adapter.py:616-704)
- [x] PLT-458 `transport` auto|websocket|poll; WebSocket NIP-42 AUTH (kind 22242, BIP340 Schnorr, optional auth tag), 20s; ping 20s, max 2MB, idle 300s; backoff 1-30s, marks degraded (bz/adapter.py:143-151, 976-1034, 1106-1183, bz/nostr_auth.py) — A lost line is reported with the event `Line` and shown as `retrying` until it holds again: tests `the live connection: subscriptions, new chats, refused channels and broken lines` (packages/platforms/buzz/flow_tests.blood), `a channel that mends its own line is shown as trying until it holds again` (app/gateway_hub_tests.blood)
- [x] PLT-459 REQ per channel `{kinds:[9,45001,45003],"#h":[id],since|limit:50}` + membership kind 44100 `#p` for live DM discovery; restricted channels dropped (bz/adapter.py:74-81, 1039-1104, 1185-1215)
- [x] PLT-460 Poll mode every `BUZZ_POLL_INTERVAL` (4s, min 1), DM discovery every 5 sweeps (bz/adapter.py:99-102, 1217-1232)
- [x] PLT-461 Per-channel cursors persisted to `channel-cursors.json` so restart replays missed messages; seen ids capped (bz/buzz_cursors.py, bz/adapter.py:1232-1333, 1588-1605) — `a stop right after a message: a restart does not answer it again, and answers what came behind it`
- [x] PLT-462 Group gate: mention (hex pubkey, npub, `@display_name`), p-tag, or reply to own; `BUZZ_REQUIRE_MENTION` true; leading mention stripped; DM latched from channel named "DM" (bz/adapter.py:1516-1575)
- [x] PLT-463 `BUZZ_ALLOWED_USERS` (hex/npub); `BUZZ_REACTION_ONLY_USERS` get 👀 only (bz/adapter.py:260-298, 1475-1478)
- [x] PLT-464 Threads from e-tags (reply > root > last); `reply_in_thread`, `reply_to_mode` off disables `--reply-to` (bz/adapter.py:474-496, 837-840, 1610-1636)
- [x] PLT-465 imeta attachments: max 4, 20MiB, 30s, allowed hosts `attachment_hosts`/relay, integrity check, notes for rejected/failed; relay `/media/<sha256>` links fetched only for explicitly authorised senders (bz/adapter.py:108-215, 1344-1442, 1668-1717)
- [x] PLT-466 Publish retries: drop explicit mentions for non-members, escape unresolved `@name` with U+200B, finally `--mention <self>` (bz/adapter.py:83-97, 756-820)
- [x] PLT-467 No typing; edit and delete supported; URL images sent as links (bz/adapter.py:856-912)
- [x] PLT-468 `home_channel` defaults to first channel; standalone send; wizard; YAML keys relay_url, cli_path, home_channel, transport, poll_interval, channels, allowed_users, reaction_only_users, allow_all_users, require_mention, reply_in_thread, reply_to_mode (bz/adapter.py:1815-1945)

### 3.19 A2A (`a2a/` = `plugins/platforms/a2a/`)

Server
- [x] PLT-469 Port 9900 (`A2A_PORT`), bind 127.0.0.1; widens only with a token and `A2A_HOST` (a2a/adapter.py:35, 354-384, a2a/README.md)
- [x] PLT-470 `GET /.well-known/agent-card.json` and `agent.json`; `GET /`,`/health` `{status,agent[,served_agents]}`; `GET /metrics` (auth) counters + uptime_seconds, avg_latency_ms (a2a/adapter.py:215-236, a2a/protocol.py:279-304)
- [x] PLT-471 Agent Card fields, bearer securityScheme when tokened, skills from toolsets (max 10 tags, else `general`), `A2A_{AGENT_NAME,AGENT_DESCRIPTION,PUBLIC_URL,PROVIDER_ORG,PROVIDER_URL,ADVERTISED_TOOLSETS}`, X-Forwarded-Host/Proto (a2a/protocol.py:60-90, a2a/adapter.py:198-214, 502-525)
- [x] PLT-472 JSON-RPC methods v1 and legacy: SendMessage|message/send, SendStreamingMessage|message/stream, GetTask, ListTasks, CancelTask, SubscribeToTask, Create/Get/List/DeleteTaskPushNotificationConfig; `A2A-Version` 1.0 (a2a/adapter.py:48-60, 260-287)
- [x] PLT-473 Errors: -32700, -32601, -32602, -32603, -32001, -32002, -32050 unauthorised, -32051 rate, -32052 untrusted; HTTP 401/403/413/429 (a2a/protocol.py:35-39, a2a/adapter.py:237-272)
- [x] PLT-474 Auth: `A2A_PEER_TOKENS name:tok,...`, `A2A_BEARER_TOKEN` (identity `ip:addr`), `A2A_TRUSTED_PEERS`, `A2A_ALLOW_ALL_USERS`; gateway allowlists not used (a2a/security.py:57-160, a2a/adapter.py:345-352)
- [x] PLT-475 Tokenless mode: loopback Host only, same OS user on Linux, refuse browser-originated POSTs (a2a/adapter.py:161-177, a2a/security.py:164-207, 270-285)
- [x] PLT-476 Rate 60/min per identity (`A2A_RATE_LIMIT`); ping-pong turns 5 (max 20, 1h TTL) -> rejected (a2a/protocol.py:46-53, 236-277)
- [x] PLT-477 Inbound: filter injection markers to `[filtered]`, prefix untrusted-peer frame, `@` refs inert, slash commands never reach operator; contextId charset `[A-Za-z0-9_-]`; context owned by first client (a2a/security.py:225-258, a2a/adapter.py:45, 558-581, 635-660)
- [x] PLT-478 Task states TASK_STATE_{SUBMITTED,WORKING,INPUT_REQUIRED,COMPLETED,FAILED,CANCELED,REJECTED}; reply starting `[INPUT_REQUIRED]` -> input required; only `notify` sends satisfy the caller (a2a/protocol.py:25-33, a2a/adapter.py:749-762, 954-962)
- [x] PLT-479 Reply timeout 300s (`A2A_REPLY_TIMEOUT`), orphan sweep, 500 terminal tasks kept, owner-scoped not-found (a2a/adapter.py:67-78, 400-418, a2a/protocol.py:306-450)
- [x] PLT-480 SSE stream with 5s keepalive comments; terminal status/artifact events wrapped in JSON-RPC (a2a/adapter.py:40, 795-858, a2a/protocol.py:210-234)
- [x] PLT-481 Push callbacks: SSRF guard, no redirects, 10s, text<=2000, `X-A2A-Signature` HMAC (`A2A_PUSH_SECRET` else bearer) (a2a/adapter.py:928-952, a2a/security.py:287-329)
- [x] PLT-482 Multi-agent: `extra.agents`/`a2a_served_agents{slug,path,tenant,profile,name,description,advertised_toolsets,timeout,local}` routed by path or `tenant`; non-local forwarded to owning profile (a2a/adapter.py:419-501, 709-732)
- [x] PLT-483 Files: `a2a_conversations/<ctx>.jsonl` (with owner line), `a2a_audit.jsonl {ts,direction,peer,task_id,summary<=500}` (a2a/protocol.py:452-580, a2a/security.py:331-339)
- [x] PLT-484 Outbound text scrubbed of secrets and e-mails (a2a/security.py:260-268)

Client tools (toolset `a2a`, only when `a2a_agents`, platform enabled or `A2A_PORT`)
- [x] PLT-485 `a2a_discover{url*}`, `a2a_call{agent*,message*,context_id}`, `a2a_list{}`, `a2a_history{context_id*,limit:int 50 max 200}`, `a2a_orchestrate{capability*,message*,mode all|first|best,context_id}` (a2a/tools.py:181-402)
- [x] PLT-486 Peers `a2a_agents.<name>{url,auth{type:bearer,token},timeout,tenant,capabilities}`; card fetch with agent.json fallback; RPC URL pinned to configured origin; `A2A-Version: 1.0`; 401/403/429 error texts (a2a/tools.py:28-180)
- [ ] PLT-487 Card signature verification (RS/PS... JWS over canonical card, floats rejected) against `A2A_TRUSTED_SIGNERS` JWKS; `A2A_REQUIRE_CARD_SIGNATURE` (a2a/card_signature.py:26-193, a2a/security.py:42-55) — open: ES512 and ES256K are not verified, and a card signed so counts as unsigned: `tls.ecdsa` of Blood 0.0.28 knows the curves P-256 and P-384 only, and its `secp256k1` package links a native library (`libsecp256k1`) that a user's computer does not have; the `jwt` package offers neither

### 3.20 Microsoft Graph webhook (`msg/` = `gateway/platforms/msgraph_webhook.py`)

The route surface and defaults are GWY-458 and GWY-459 in `gateway.md`; the generic webhook adapter is GWY-430 onwards. Only the additions are listed here.

- [x] PLT-488 `MSGRAPH_WEBHOOK_{ENABLED,PORT,CLIENT_STATE,ACCEPTED_RESOURCES,ALLOWED_SOURCE_CIDRS}` env bridge (gateway/config_env.py:152-175)
- [x] PLT-489 Refuses to start without client_state, or on a network-reachable bind without a CIDR allowlist (msg/:139-168)
- [x] PLT-490 `GET /health` returns `{status,platform,webhook_path,accepted,duplicates}`; resource filter is a path-prefix match with optional trailing `*` (msg/:185-190, 280-289)
- [x] PLT-491 Prompt fallback "Microsoft Graph change notification:" JSON block; chat id `msgraph:<subscriptionId>` (msg/:302-319)
- [x] PLT-492 A registered plugin scheduler owns notifications; teams-pipeline selected but unloaded = acknowledged and dropped with one warning; else durably admitted to the session queue (msg/:321-391) — Tests `Graph plugin ownership, single warning and retry before admission` (packages/platforms/teams/teams_tests.blood) and the queue in app/gateway_delivery_tests.blood. A scheduler would be a Python plugin (D3); the selected pipeline is acknowledged and dropped with one warning

### 3.21 Shared behaviours, continued

The adapter contract, default pipeline, media policy, delivery ledger, API server and webhook ingress are mapped in `gateway.md` (GWY ids). Lines below are adapter-toolkit behaviours.

- [x] PLT-493 Threads the bot joined persist in `<platform>_threads.json`, max 500 (gateway/platforms/helpers.py:456-542)
- [x] PLT-494 Multi-chunk send reports partial overflow (delivered vs missing chunks) (gateway/platforms/helpers.py:544-565) (tests: telegram/rules_tests.blood (after a flood wait), kit_tests.blood)
- [x] PLT-495 Logs show ids as `h:`+10 hex HMAC with a per-install salt; phones redacted (gateway/platforms/helpers.py:616-640) — `hermes.platforms.kit.log_name`; packages/platforms/kit/log_name_tests.blood
- [x] PLT-496 GFM tables rewritten to heading + `• header: value` bullets where unsupported (gateway/platforms/helpers.py:643-710)
- [x] PLT-497 Replies over the chunk cap are sent as `reply-<hex8>.md` file(s), max `REPLY_FILE_MAX_BYTES` 8MiB, localised caption (gateway/platforms/helpers.py:1474-1600)
- [x] PLT-498 Skipped or over-cap inbound attachments add a notice to the turn (gateway/platforms/helpers.py:262-279)
- [x] PLT-499 Per-platform config `enabled, token, api_key, home_channel, reply_to_mode (first; off|first|all), channel_overrides, gateway_restart_notification (true), typing_indicator (true), typing_status_text, extra`; unknown keys fold into extra (gateway/config.py:512-578) — test `every key of a platform has its place, and what is none of them belongs to the platform itself`

## 4. Wire and file formats

Short paths as in section 3; `P/` = `plugins/platforms/`. The API server and webhook wire formats are in `gateway.md`.

### 4.1 HTTP and socket shapes external processes depend on
- WhatsApp bridge, loopback HTTP, `Authorization: Bearer <token>` after `/auth-proof` (routes PLT-241..249; `scripts/whatsapp-bridge/bridge.js:954-1325`).
  - `GET /messages` returns an array of queued events. Message event: `{messageId, chatId, senderId, senderName, chatName, isGroup, body, hasMedia, mediaType, mime, fileName, nativeType, nativeMetadata, mediaUrls[], mentionedIds[], quotedMessageId, quotedParticipant, quotedRemoteJid, quotedText, quotedMediaUrls[], quotedMediaType, hasQuotedMessage, isForwarded, botIds[], readReceiptKey{remoteJid,id,participant,fromMe}, timestamp}` (`scripts/whatsapp-bridge/bridge_helpers.js:564-600`). `mediaUrls` are local file paths.
  - Poll vote event: same keys with `mediaType:"poll_update"`, `nativeMetadata.pollUpdate{pollId,selectedOptions,aggregation}`; no `readReceiptKey` (`bridge.js:377-407`).
  - Delivery event: `{event:"delivery_status", messageId, chatId, status, timestamp}` (`bridge_helpers.js:640-647`).
  - Adapter owns `<session>/bridge.pid` as `pid\nstart_time\nport` (`P/whatsapp/adapter.py:242-249`), `<session>/.bridge-token` (PLT-242), and `<profile home>/platforms/whatsapp/bridge_port` (`P/whatsapp/bridge_ownership.py:55-70`).
- Photon sidecar, loopback HTTP with `X-Hermes-Sidecar-Token`: routes PLT-447, inbound NDJSON `{messageId, platform, space{id,type,phone}, sender{id}, content{type,...}, timestamp}` (`P/photon/sidecar/index.mjs:642-666, 829, 1027-1250`).
- signal-cli daemon: `GET /api/v1/events?account=` (SSE, `Last-Event-ID`), `POST /api/v1/rpc` (JSON-RPC), `GET /api/v1/check` (PLT-288 onwards; `P/signal/adapter.py:306-343`, `P/signal/rpc.py:1-20`).
- A2A server (other agents are the clients): agent card, JSON-RPC method names in both spellings, task states, error codes, SSE framing, `X-A2A-Signature` (PLT-470..482; `P/a2a/protocol.py:25-90, 210-304`).
- Inbound webhooks whose signature scheme the vendor fixes: WhatsApp Cloud, LINE, BlueBubbles, Teams, Graph (sections 3.6, 3.14, 3.15, 3.16, 3.20).

### 4.2 Button payloads (buttons already posted in chats carry these)
- Telegram `callback_data`, max 64 bytes: `ea:<choice>:<id>` (`P/telegram/adapter.py:3871`), `sc:once|always|cancel:<id>` (`:3890-3892`), `cl:<id>:<idx>|t<idx>|other|go` (`:3916-3917`, `P/telegram/telegram_clarify_multi.py:30-33`), `cp:<i>` (`:3964`), `mp:<slug>` and `mm:<index>` plus the other picker prefixes of PLT section 3.2 (`:4017, 4074`), dispatch table (`:4356-4357`).
- Slack `action_id`: `hermes_approve_once|session|always`, `hermes_deny` (`P/slack/adapter.py:5124-5125`), `hermes_confirm_once|always|cancel` (`:5171-5175`), `hermes_clarify_choice_<n>` and `hermes_clarify_other` (`:1681, 5603-5606`), `hermes_model_provider|model|back|cancel` (`:112-115`), `hermes_feedback` (`:3108`).
- Discord `custom_id`: `clarify:<id>:<index>` and `clarify:<id>:other` (`P/discord/adapter.py:6090-6096`).

### 4.3 Files under `HERMES_HOME` (keep names and shapes so an upstream home keeps working)

| file | shape | evidence |
|---|---|---|
| `<platform>_threads.json` | JSON array of thread ids, newest last, max 500 | `gateway/platforms/helpers.py:456-542` |
| `telegram_update_receipts_<bot_id>.json` | `{"update_ids": [...]}` | `P/telegram/update_admission.py:39, 103` |
| `telegram_flood_cooldown_<bot_id>.json` | `{"until": <snapshot>}`; inner shape UNKNOWN | `P/telegram/telegram_flood_cooldown.py:41, 93` |
| `telegram_status_description.json` | object keyed by bot id; value shape UNKNOWN | `P/telegram/telegram_status_indicator.py:21-41` |
| `buzz/channel-cursors.json` | `{identity, relay, channels:{<id>:{chat_type,last_ts,seen[<=500]}}}`; ignored if identity or relay differ | `P/buzz/buzz_cursors.py:17-65` |
| `discord_recovery.db` (SQLite) | tables `discord_messages`, `discord_recovery_scans`, `discord_recovery_cursors` | `P/discord/recovery.py:55-74` |
| `gateway/discord_command_sync_state.json`, `discord_nonconversational_messages.json` | JSON; inner shapes UNKNOWN | `P/discord/adapter.py:84-86, 454-484, 1663` |
| Matrix store `sync_token.json`, `crypto.db` | `{user_id, next_batch, saved_at}`; SQLite crypto store | `P/matrix/adapter_catch_up.py:23-28`, `P/matrix/adapter.py:682` |
| `google_chat_thread_counts.json`, `google_chat_bot_id.json` | counts object (compact JSON); `{"bot_user_id":...}` | `P/google_chat/adapter.py:364, 511, 642` |
| `google_chat_user_{token,client_secret,oauth_pending}.json` | 0600 JSON | `P/google_chat/oauth.py:67-86, 197-206` |
| `slack_tokens.json` (read) | `{<team_id>:{token, team_name}}` | `P/slack/adapter.py:6706-6725` |
| `slack-manifest.json` (written) | Slack app manifest | `P/slack/adapter.py:7000-7003` |
| `auth.json` | `credential_pool.photon`, `photon_project` | `P/photon/auth.py:54-218` |
| `photon-sidecar.json` | `{port, token, pid}`, 0600 | `P/photon/adapter.py:128-133` |
| `a2a_conversations/<ctx>.jsonl`, `a2a_audit.jsonl` | JSON lines; audit `{ts,direction,peer,task_id,summary}` | `P/a2a/protocol.py:452-580`, `P/a2a/security.py:331-339` |

### 4.4 Send-target strings (used by cron `deliver=`, `hermes send`, tools)
- Telegram `-?\d+(:\d+)?`, and `<chat>:<topic name>` for DM topics (`P/telegram/telegram_ids.py:36-39`); Discord numeric `channel(:thread)` (`P/discord/send_targets.py:8`).
- Slack `[CGD][A-Z0-9]{8,}` with optional `:thread` (`P/slack/send_targets.py:10-15`). WhatsApp JID or E.164 (PLT-267). Buzz channel UUID (`P/buzz/send_targets.py:8`).
- Email address (`P/email/adapter.py:1066`); Google Chat `spaces/...` or `users/...` with thread (`P/google_chat/adapter.py:1882-1883`); Photon `any;-;+<digits>` (`P/photon/adapter.py:1900`).

## 5. Interfaces

### 5.1 Platforms call into other areas
- Gateway: the adapter base and its helpers (`gateway/platforms/base.py`, `helpers.py`, `_shared.py`, `event.py`, `media_cache.py`, `shared_ingress.py`, `send_targets.py`, `_http_client_limits.py`); `handle_message(event)` (`base.py:3737`), `build_source(...)` (`base.py:4463`), `_set_fatal_error(code, message, *, retryable)` (`base.py:1964`).
- Gateway: `gateway.config` (platform config and YAML bridging), `gateway.session.build_session_key` (`gateway/session.py:759`), `gateway.status` (locks, process identity), approval actor context, authorisation mixin.
- Agent: `agent.secret_scope` (profile-scoped env reads), `agent.i18n t("platform.*")`, `agent.context_references`, `agent.retry_utils`, `agent.async_utils`.
- User-visible strings come from `locales/en.yaml` key `platform:` (lines 1131-1669) and its translations.

### 5.2 Other areas call into platforms
- Registry: `PlatformEntry` (`gateway/platform_registry.py:51-217`): `adapter_factory(config)`, `check_fn`, `setup_fn`, `apply_yaml_config_fn`, `env_enablement_fn`, `parse_target_ref_fn`, `standalone_sender_fn`, `max_message_length`, `platform_hint`, auth env names, display tier.
- Adapter operations (`gateway/platforms/base.py`): `connect(*, is_reconnect)` `:2474`, `disconnect` `:2480`, `send(chat_id, content, reply_to, metadata)` `:2484`, `create_handoff_thread` `:2491`, `edit_message` `:2497`, `delete_message` `:2505`, `send_exec_approval` `:2624`, `send_slash_confirm` `:2664`, `send_clarify` `:2674`, `send_typing` `:2709`, `send_multiple_images`/`send_image`/`send_voice`/`play_tts`/`send_video`/`send_document`/`send_image_file` `:2736-2970`, `send_draft` `:1896`, processing hooks `:3250-3253`, `get_chat_info` `:4508`, `format_message` `:4517`.
- SDK-style protocol used by plugin adapters: `PlatformAdapter{connect,disconnect,send,get_chat_info}` plus optional `VoiceTransport`, `EditTransport`, `DeleteTransport`, `ResumeTransport`, `TypingTransport`, `ProcessingTransport` (`gateway/platform_adapter.py:256-360`).
- Sending with no running gateway (cron, `hermes send`, tools): `standalone_send(pconfig, chat_id, message, *, thread_id, media_files, force_document)`.
- API server: `POST /api/platforms/{platform}/events` calls the adapter's `verify_http_event_request` and `dispatch_http_event` (`gateway/platforms/api_server.py:1412, 1530`).
- Tools area: A2A registers toolset `a2a` (PLT-485); Discord and Photon expose reaction and history actions used by tools.
- Teams meeting pipeline consumes `P/teams/summary_writer.py` and the Graph listener's `set_notification_scheduler`.
- CLI: `hermes gateway setup`, `hermes whatsapp`, `hermes photon`, `hermes slack manifest` call each platform's setup code.
- Decision D3 means Python plugins cannot run, so PLT-120 (raw python-telegram-bot handlers) and Slack plugin action handlers (PLT-232) can only be offered over the plugin JSON-RPC protocol; how is UNKNOWN.

## 6. Outside dependencies

Blood names come from the packages reference and `std`; APIs were not compiled or tried.

| upstream dependency | used for | Blood replacement |
|---|---|---|
| `aiohttp`, `httpx`, `websockets` | all HTTP, webhooks, WebSocket, SSE | `http` package, `std.ws`; TLS via `tls.awslc` (decision D6) |
| `python-telegram-bot[webhooks]` 22.8 | Telegram Bot API, polling, webhook | GAP: hand-written client over `http` + `std.json` |
| `discord.py[voice]` 2.7.1 | gateway, REST rate limits, slash commands, components | GAP: hand-written gateway and REST client |
| `slack_bolt` 1.31.1, `slack_sdk` 3.51.0 | Socket Mode, Web API, Block Kit | GAP: hand-written (Socket Mode is plain WebSocket) |
| `mautrix` 0.21.2 | Matrix client-server API | GAP: hand-written client over `http` |
| `vodozemac`, `olm` | Matrix Olm/Megolm E2EE | GAP: implement over `std.crypto` (X25519, Ed25519, HMAC, HKDF, SHA-2 listed; AES-256-CBC needs checking), or ship unencrypted-only first with a clear "not ported yet" error |
| PyNaCl, `davey`, numpy, Opus | Discord voice transport, DAVE E2EE, mixing, codec | GAP: no Opus codec or DAVE found; `audio` package needs checking. Smallest step: keep voice messages via ffmpeg, leave live voice channels "not ported yet" |
| `secp256k1`-type signing in `P/buzz/nostr_auth.py` | BIP340 Schnorr, bech32 | GAP: the `secp256k1` package is ECDSA; no BIP340 found. Small self-contained addition |
| `smtplib`, `imaplib`, `email` | email send, receive, MIME | GAP: no SMTP, IMAP or MIME message parser found (`std.mime` only maps types) |
| raw sockets (IRC) | IRC protocol | GAP (small): line protocol over TCP/TLS |
| `google-cloud-pubsub`, `googleapiclient`, `google-auth-oauthlib` | Google Chat intake, REST, user OAuth, service-account JWT | GAP: `grpc` or Pub/Sub REST pull, `jwt` (RS256) and hand-written OAuth |
| `PyJWT`, `microsoft-teams` SDK | Teams and Graph token checks, Bot Framework | `jwt` package (stated early; check JWKS support); GAP: Bot Framework client |
| `markdown` | Matrix HTML body | `md` package |
| `PIL` | Telegram photo recompression | `image` package (check JPEG encode) |
| `ffmpeg`, `ffprobe` binaries | voice transcode, duration, GIF to mp4 | same binaries through the `Process` capability; exact `std` process API UNKNOWN |
| `signal-cli`, BlueBubbles server, `buzz` CLI | external services | unchanged external programs |
| Baileys 7.0.0-rc13, express, pino, playwright-core, qrcode-terminal | WhatsApp Web bridge | GAP, needs a decision (below) |
| spectrum-ts 12.16.0 on Node >= 24 | Photon sidecar | GAP, needs a decision (below) |
| QR rendering (terminal) | pairing and setup | GAP unless a package is found (`blood pkg search` was not run) |

Decision needed for WhatsApp bridge and Photon sidecar: the project rule allows no JavaScript in the product tree, and no Blood library for WhatsApp Web or spectrum-ts was found. The options seen are: (a) run upstream's bridge as a separately installed external program, like `signal-cli`, and port only the adapter; (b) rewrite the protocol in Blood; (c) leave the platform "not ported yet". This map does not choose.

## 7. Oracles

Paths are under `tests/gateway/` unless rooted. Best first. None were run.

| adapter | tests |
|---|---|
| shared | `test_platform_base.py`, `test_platform_base_chunk_tables.py`, `test_send_retry.py`, `test_send_retry_hooks.py`, `test_base_topic_sessions.py` |
| Telegram (156 files match) | `test_telegram_group_gating.py`, `test_telegram_thread_fallback.py`, `tests/plugins/test_telegram_update_admission.py`, `test_telegram_rich_messages.py`, `tests/plugins/platforms/telegram/` |
| Discord (68) | `test_discord_free_response.py`, `test_discord_connect.py`, `test_discord_missed_message_backfill.py`, `test_discord_slash_auth.py` |
| Slack (55) | `test_slack.py`, `test_slack_slash_private_reply.py`, `test_slack_approval_buttons.py`, `test_slack_model_picker.py` |
| WhatsApp, Cloud (28) | `scripts/whatsapp-bridge/*.test.mjs`, `test_whatsapp_cloud.py`, `test_whatsapp_connect.py`, `test_whatsapp_stale_bridge.py`, `test_whatsapp_bridge_port_release.py` |
| Signal | `test_signal_format.py`, `test_signal.py`, `test_signal_rate_limit.py`, `test_signal_inbound_attachments.py` |
| Matrix (40) | `test_matrix.py`, `test_matrix_mention.py`, `test_matrix_olm_vodozemac.py`, `test_matrix_project_context_isolation.py`, `tests/plugins/platforms/matrix/` |
| Mattermost | `test_mattermost.py`, `test_mattermost_inbound_attachments.py` |
| IRC, ntfy | `test_irc_adapter.py`, `tests/plugins/test_irc_inbound_identity.py`, `test_ntfy_plugin.py` |
| Email | `test_email.py`, `test_email_robustness.py`, `test_email_imap_id_protocol.py`, `test_email_secret_scope.py` |
| Google Chat, Teams, Graph | `test_google_chat.py`, `test_teams.py`, `test_msgraph_webhook.py`, `test_msgraph_authority.py` |
| LINE, BlueBubbles | `test_line_plugin.py`, `test_bluebubbles_plugin.py` |
| Photon | `tests/plugins/platforms/photon/` |
| Buzz | `test_buzz_adapter.py`, `test_buzz_websocket.py`, `test_buzz_thread_topology.py`, `test_buzz_mention_resolution.py` |
| A2A | `tests/plugins/test_a2a_plugin.py`, `test_a2a_phase23.py`, `test_a2a_peer_ownership.py`, `test_session_a2a.py` |

## 8. Slices

Folders follow `docs/port/DECISIONS.md` (`hermes.platforms`, `packages/platforms/<name>`); the `kit` folder and the module split inside a folder are proposals. Line counts are judgement from upstream size after merging, about ±50%, and exclude tests. Every slice after P0 needs P0 and the gateway's adapter contract (GWY-338..356). PLT section 3.1 restates parts of that contract, so the orchestrator should give each duplicated behaviour one owner.

| slice | proposed owned path | checklist ids | prerequisites | est. Blood lines |
|---|---|---|---|---|
| P0 shared adapter kit (split, markdown helpers, media policy, dedup, batching, retry) | `packages/platforms/kit` | PLT-001..040, 493..499 | gateway contract | 1800 |
| P1 ntfy | `packages/platforms/ntfy` | PLT-356..360 | P0 | 300 |
| P2 IRC | `packages/platforms/irc` | PLT-348..355 | P0 | 500 |
| P3 Mattermost | `packages/platforms/mattermost` | PLT-335..347 | P0 | 700 |
| P4a Telegram transport and core send | `packages/platforms/telegram` (core) | PLT-041..060, 065..074, 082..088, 121..122 | P0 | 3800 |
| P4b Telegram formatting and rich messages | `packages/platforms/telegram` (format) | PLT-061..064, 075..078 | P0 | 1800 |
| P4c Telegram inbound, groups, topics, batching, auth | `packages/platforms/telegram` (inbound) | PLT-089..109 | P4a | 2600 |
| P4d Telegram commands, buttons, pickers, typing, setup | `packages/platforms/telegram` (interact) | PLT-079..081, 110..120, 123..126 | P4a, P4b | 2200 |
| P5a Slack Socket Mode and inbound | `packages/platforms/slack` (inbound) | PLT-189..211 | P0 | 3000 |
| P5b Slack outbound, Block Kit, slashes, buttons | `packages/platforms/slack` (outbound) | PLT-212..234 | P5a | 3000 |
| P6a Discord gateway, REST, messages | `packages/platforms/discord` (core) | PLT-127..165 | P0 | 4000 |
| P6b Discord slash commands, components, threads | `packages/platforms/discord` (interact) | PLT-166..179, 185..188 | P6a | 2300 |
| P6c Discord voice | `packages/platforms/discord` (voice) | PLT-180..184 | P6a, Opus and DAVE gaps | 2000 plus codec work (not estimated) |
| P7 Signal | `packages/platforms/signal` | PLT-288..303 | P0 | 1300 |
| P8 WhatsApp Cloud | `packages/platforms/whatsapp_cloud` | PLT-270..287 | P0, webhook server | 1100 |
| P9 WhatsApp (bridge adapter) | `packages/platforms/whatsapp` | PLT-235..240, 255..269 | P0, bridge decision; shares allowlist/format code with P8 | 1700 |
| P9b WhatsApp bridge itself | none until decided | PLT-241..254 | decision | not estimated |
| P10 A2A | `packages/platforms/a2a` | PLT-469..487 | P0, HTTP server, tool registry | 1900 |
| P11 Buzz (incl. Schnorr, bech32) | `packages/platforms/buzz` | PLT-454..468 | P0 | 2100 |
| P12 LINE | `packages/platforms/line` | PLT-410..420 | P0 | 800 |
| P13 BlueBubbles | `packages/platforms/bluebubbles` | PLT-421..433 | P0 | 700 |
| P14 Teams and Graph listener | `packages/platforms/teams` | PLT-395..409, 488..492 | P0, JWT/JWKS | 1300 |
| P15 Google Chat | `packages/platforms/google_chat` | PLT-376..394 | P0, Pub/Sub and OAuth gaps | 2100 |
| P16 Email (incl. SMTP, IMAP, MIME) | `packages/platforms/email` | PLT-361..375 | P0 | 2400 |
| P17 Matrix unencrypted | `packages/platforms/matrix` | PLT-304..306, 312..334 | P0 | 2800 |
| P17b Matrix E2EE | `packages/platforms/matrix` (e2ee) | PLT-307..311 | P17, Olm/Megolm | 3000 |
| P18 Photon adapter | `packages/platforms/photon` | PLT-434..453 | P0, sidecar decision | 2400 |

Total about 52,000 Blood lines, without the WhatsApp bridge, the Photon sidecar or an Opus codec.

## 9. Traps

- Timeouts on send are never retried and never fall back to plain text: the message may already have arrived (PLT-007; `gateway/platforms/base.py:1654-1660, 3296-3303`). Telegram likewise never resends a request that may have reached the server (`P/telegram/adapter.py:3291-3300`).
- The dedup store moves to the rebuilt adapter on reconnect; a fresh one re-answers replayed messages (`gateway/platforms/helpers.py:79-92`).
- Reconnects must keep the server's queued updates; only a cold boot may drop them, and only when configured (`P/telegram/adapter.py:2859-2872`).
- Telegram and Signal count length in UTF-16 units; the shared default counts codepoints (`gateway/platforms/base.py:1843-1858`, `P/telegram/adapter.py:420-421`, `P/signal/adapter.py:48`).
- Telegram interim edits are skipped under pacing but final edits are never gated (`P/telegram/adapter.py:5093-5140`).
- Telegram's General forum topic is thread "1" inbound but must be sent without `message_thread_id` (`P/telegram/adapter.py:5325-5352`).
- YAML settings reach env only when the env var is unset: env wins (`gateway/platforms/_shared.py:146-171, 692-710`).
- Authorise before doing work: Telegram before batching, Slack before lookups, email before fetching the body, Signal before fetching attachments (sections 3.2, 3.4, 3.7, 3.12).
- Slack slash replies are private; streaming must never turn a private answer public (`P/slack/adapter.py:2488-2729`).
- A foreign or silent holder of the WhatsApp bridge port is never killed (`P/whatsapp/adapter.py:804-858, 1117-1145`). The client proves the listener with `/auth-proof` before it sends the token (`P/whatsapp/adapter.py:427-541`).
- WhatsApp self-chat is the default: the bot must not answer other people's chats, and must drop its own echoes (`scripts/whatsapp-bridge/bridge.js:636-800`).
- Google Chat never deletes the typing card (it patches it, else leaves a tombstone) and acks every Pub/Sub message (section 3.13).
- LINE's reply token is single-use and is spent on the postback button; interim sends must not count as the answer (section 3.15).
- A2A: only `notify` sends satisfy the waiting caller; inbound text is framed as untrusted and can never run a slash command (`P/a2a/adapter.py:558-581, 749-762, 954-962`).
- ntfy titles are never identity; Mattermost sets `disable_mentions` on every post; BlueBubbles never resolves a chat by participant (a DM would leak) and keeps a local webhook registered on disconnect (sections 3.9, 3.11, 3.16).
- Photon sends markdown that contains a URL as plain text because the markdown path fails upstream (section 3.17).
- Buzz persists cursors so a restart replays missed messages; dropping them silently loses messages (`P/buzz/buzz_cursors.py:21-65`).
- Licence: ship no registered OAuth client id or secret. Photon and Google Chat must read theirs from user config, with registration documented.
