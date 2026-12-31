# Webhook channels

Provide one scope per account. Load the adapter config with its profile's
`hermes.core.Settings` and `std.sys.Env`. Keep `kit.Inbox.Queue`,
`webhook.State.Local` and `webhook.State.Persistent(receipts_path)` alive
across reconnects, in that order. Use a separate private receipt file per
account. Local state keeps the last 5,000 IDs for six minutes. The persistent
layer adds the kit's one-day receipt history. A disk failure sets
`State.read("receipts_error")` and leaves only the in-memory guarantee.

Supply the host clock, network, poller, filesystem and randomness, plus
`http.Client`. The app provides `std.Log.Null` with `ChannelWarnings` for
channel diagnostics. Cloud uses `std.sys.Process` for local MP3 voice notes.
It locates FFmpeg on the host and falls back to audio when unavailable. Use a single-hop client that denies private addresses for
vendor APIs and attachment downloads. Scope any required LAN access to the
configured BlueBubbles server. No product layer terminates TLS.

| Layer | Listener | Additional wiring |
| --- | --- | --- |
| `whatsapp_cloud.WhatsAppCloud(whatsapp_cloud.load())` | `8090/whatsapp/webhook` | Set the verify token and app secret. Cloud reserves space for the configured prefix without prepending it. A button press gets a new confirmation. Meta cannot edit the prompt. |
| `line.Line(line.load())` | `8646/line/webhook` | Reserve one listener per channel token. Supply `line.Postbacks.allowed(source)` from the current profile authorization check, or `line.Postbacks.Deny` without a gateway. Call `line.send_interim` for progress, `line.interrupt` on cancellation. Proxy `/line/media/` for outbound files. |
| `bluebubbles.BlueBubbles(bluebubbles.load())` | `8645/bluebubbles-webhook` | Preserve the derived password query or authentication header. Use a fixed callback port. |
| `teams.Teams(teams.load())` | `3978/api/messages` | Supply `webhook.Rsa`, `hermes.net.Targets` and `hermes.core.Front`. Use `teams.ask_approval` with the requester's AAD ID, session and request IDs. Resolve through `Adapter.settle` or call `teams.expire_approval` on timeout. |
| `teams.Graph(teams.load_graph())` | `8646/msgraph/webhook` | Check `enabled` first. Change `MSGRAPH_WEBHOOK_PORT` when LINE uses 8646. Supply `teams.GraphPeer` for source addresses and `teams.GraphSink` for plugin selection and durable scheduling. |
| `google_chat.GoogleChat(google_chat.load())` | `/api/platforms/google_chat/events` on an ephemeral port or Pub/Sub | Supply `webhook.Rsa` and `google_chat.Credentials`. See [Google Chat](../google_chat/README.md) for user OAuth. Call `finish_typing` on abandoned turns. |

A listener binds 127.0.0.1 unless the channel's host setting names another
address: `WHATSAPP_CLOUD_WEBHOOK_HOST`, `TEAMS_HOST`, `LINE_HOST`,
`BLUEBUBBLES_WEBHOOK_HOST`, or `host` for Graph. An address others can reach
needs the channel's secret, and Graph also its source networks; without them
the adapter refuses to start and says why. Only IPv4 is supported.

Fork `kit.Adapter.listen()`, consume `kit.InboxReader.next`, send with
`kit.deliver`, then call `kit.Adapter.stop()` and join the listener.
After `Connected`, `State.port()` gives the bound loopback port. Proxy
only the intended routes. Preserve raw request bodies and signature headers.
Enforce external source CIDRs on the proxy. Graph checks the immediate peer
of its IPv4 loopback listener against `MSGRAPH_WEBHOOK_ALLOWED_SOURCE_CIDRS`.
The host implements `teams.GraphPeer.address(fd)` with Blood's
`std.os.peer_addr(fd)` in host byte order. Unknown or excluded peers are
disconnected before HTTP parsing. Do not derive a peer from forwarded headers.
Mounting `GraphRoutes` on another listener requires the same check there.
Graph resource patterns match whole path segments even with a trailing
asterisk. Both listeners reject literal and encoded dot segments before
matching. Never fetch the notification resource as a URL.

Provide `hermes.net.GuardedLookup(false)` over DNS before building the Teams
HTTP reactor. Teams wraps inbound file and summary requests in `hermes.net.Guarded`
to recheck each redirect. Use `teams.standalone(config, chat, text)` for a
single text activity without a listener. The Python senders read local files
without a size limit. Here Teams inline files are capped at 25 MiB and
BlueBubbles uploads at 100 MiB. Both use bounded no-follow reads.

Teams and Google use `jwt.verify_with` and a pinned issuer/key endpoint.
The host supplies the RS256 public-key operation through
`webhook.Rsa.verify_sha256`. The test implementation shows the interface.
Google's bot access token is independent of the desktop OAuth client.
The application must load or refresh service-account credentials per profile.

`GraphSink.Queue` sends accepted events to the kit inbox. A plugin-aware
sink returns `Scheduled` after admission, `Retry` if admission failed, or
`Unbound` for a selected but unloaded pipeline. The last case calls
`warn_unbound` once and never enters the inbox. Use `teams.write_summary`
with `teams.delivery()` for outbound summaries. Graph sends its shared
secret inside every JSON notification. The handler reads the envelope,
checks each proof before routing and strips the proof from event content.
Missing subscription expiration is malformed. Expired and repeated events
are acknowledged without dispatch (202 for Graph, 200 elsewhere). Other
channels allow five minutes of age and one minute of future skew. Google
relay and add-on envelopes may omit timestamps. The bearer and receipt
checks still apply.

## Setup and detached delivery

The host calls `setup()` in each adapter and `webhook.setup(home)` for
generic webhooks. Persist the returned environment map in the selected
profile only on success. Supply `hermes.core.Front` and `std.sys.Env`.
Cloud also needs `std.sys.Random` and `std.sys.Stdio` to generate and show
the operator the verification token. As upstream, the Cloud wizard accepts
13–20 digits for the phone number ID despite the 13–18 digit hint.

`line.load()` resolves the channel lock directory from
`HERMES_GATEWAY_LOCK_DIR` or the user's XDG state directory. Set `lock_dir`
when constructing a config directly. Keep each token locked until disconnect.
Use `line.standalone(config, chat, message, attachment_count)` for a push.
`bluebubbles.standalone(config, chat, text)` probes the server and sends
without replacing a running gateway's webhook. Use `whatsapp_cloud.send_sticker`
for an explicit sticker upload.

## What remains open

The platform checklist tracks full rows. Some rows below have partial
implementations. Loopback coverage does not establish production delivery.

| PLT rows | Remaining work or missing proof |
| --- | --- |
| 420 | LINE profile-prefixed ingress needs shared routing. |
| 427 | BlueBubbles spoken wake-up requires profile-scoped speech recognition. |
| 396–397 | Blood needs no Python SDK. Teams SDK-specific failure and admission limits under load remain unproved. |
| 492 | The gateway can durably queue Graph events and handle an unbound pipeline. Selection of a loaded plugin scheduler remains open. |
| 377, 386 | Google application default credentials and distinct credential errors remain open. The kit owns outbound backoff. |
| 392–393 | Google Chat CLI file setup and debug-log redaction. |

The kit's final-edit rule takes precedence for Google Chat. A draft PATCH
can be truncated with an ellipsis. A final answer is split to preserve all
text. WhatsApp's contract test asserts the separate confirmation explicitly.
All other adapters must return an empty contract error list.
