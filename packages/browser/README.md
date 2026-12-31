# hermes.browser

Use one owner per conversation. Supply `hermes.socket.Sockets.Live`, the app's
AWS-LC layer for WSS, and core settings, front and command guard. Provide
`ProfilePolicy` over `hermes.net.GuardedLookup(allow_private)` and
`hermes.net.PolicyFiles(home)` for the browser. Permit private addresses for the
local browser or an explicit opt-in. Keep the WebSocket dialer's own guarded
lookup separate. Freeze the tool catalog for the session.

## Browser tools

1. Call `Browsers.configured(terminal, native_vision)`. Only register the returned
   owner's `spec()` when present. This probes `python3 -I -m browser_harness.run`
   in a disposable home. Local runs also need an installed Chromium.
2. Route `browser_exec`, `browser_cdp` and `browser_dialog` to `Browsers.dispatch`.
   Use the same owner for `Browsers.manage(args)` from the CLI or RPC layer.
   Supply Unix sockets, networking and the guarded `http.Client` for discovery,
   provider requests and teardown. Calls use full local Python with the installed
   browser-harness package. The terminal permission gate and whole-script approval
   matter because a Python process can do more than send DevTools commands.
3. Call `Browsers.sweep(std.sys.Clock.now())` from the host's idle tick and `Browsers.close()` on
   teardown. Each named browser has a daemon and workspace. Local sessions
   default to disposable profiles. Set `browser.user_data_dir` to a new directory
   to share Chromium across processes. The last holder closes it. Existing
   user profiles are refused. Calls also expire idle sessions before reuse.
4. Only offer `browser_vault_spec()` when a trusted password manager implements
   `Vault`. Route to `Browsers.vault` or `vault(mut session, args)`. The manager
   owns masked prompts, atomic document and lease checks at the write, and
   redaction of filled values on subsequent output. The browser package receives
   only handles, public metadata and typed receipts. For sessions sharing a Bot
   Desktop, install `DesktopPolicy` over the URL guard and the manager so that
   script, dialog and CDP calls honor the same human takeover. No manager ships here.

The tested harness is 0.1.16 on Linux. With workspace imports, the script's
working directory persists and `BH_AGENT_WORKSPACE` points to a per-call copy of
approved `agent_helpers.py` and `.env`. Only simple, non-sensitive environment
assignments are supported. Each file is limited to 256 KiB.

Operator CDP overrides win over direct Browser Use, Browserbase and Firecrawl
sessions. A private address literal can select a separate local browser. If a
provider fails to start, the local result includes `cloud_fallback`. Real
profiles, managed cloud sessions, Lightpanda and the preview vault remain open.

## Direct DevTools and desktop

Use `endpoint(live)` and `driver_binary()` to build `specs(static_cdp, driver_available)`.
Use `launch(Launch.configured()?)` or `connect(resolve(endpoint)?, local)`. Set
`local` only for a trusted local endpoint. For hosted providers use a guarded
HTTP client, `Cloud.from_env(provider)?.open()` and `Hosted.close()` to release
the provider lease. Keep provider keys and endpoints out of results.

Call `Session.configure()` then `Session.attach()`. Route `browser_cdp` and
`browser_dialog` to `run(mut session, name, args)` with an `Option<Session>`.
Use `Session.allow_downloads` with a host-owned private folder. Read
`completed_downloads()` for verified local files. The session processes events
during calls and `pump(ms)`. Tool calls reconnect after a dropped socket on
the next action, up to five attempts, without replaying the lost command.
Direct callers can use `Session.recover()` and reattach. Call
`cleanup(move session)` on teardown. The dialog bridge remains open.

Route `computer_use` to `Computer.run`. Build a `Computer` with
`Driver.open(session_id)`, a private profile cache directory and the model's
`native_vision` flag. Supply a side model. Reset screenshot deduplication after
compaction. Call `sweep_computer(mut state, std.sys.Clock.now())` every 60 seconds
with the session's `Option<Computer>`. Reopen a released driver on the next action.
Call `Computer.close()` on teardown. The standard local driver
is supported. Private daemons, paired devices, permission setup, image scaling
and JavaScript programs remain open.

## Verification

Run `bl test --timeout 60 packages/browser`. For the live cases make the installed
Chromium available on PATH or via PLAYWRIGHT_BROWSERS_PATH and put the Python
environment containing browser-harness on PATH inside the test container.
Missing executables cause explicit skips. Tests use loopback, disposable profiles
with external name resolution disabled, fake manager receipts and a child pipe
for recorded driver responses. They send no desktop input or cloud requests.
