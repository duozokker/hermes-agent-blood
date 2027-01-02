# desktop: parity map (`DSK-NNN`)

Upstream commit 932ca7f. Paths are relative to `apps/desktop/` unless they start with `shared/`, `bootstrap-installer/`, `docs/` (all under upstream `apps/`) or another repo-root folder.

## 1. Purpose

The graphical client of Hermes Agent: an Electron main process plus a React renderer that talks to the agent backend over JSON-RPC (WebSocket) and REST.
The same renderer also runs in a browser tab ("Webapp"), where `src/lib/browser-desktop-bridge.ts` stands in for Electron (`AGENTS.md:11-15`).
Agent behaviour lives in the backend, never in the client (`AGENTS.md:17-25`); this map covers only what the client does.

## 2. Files

### 2.1 What the line counts are

`apps/desktop` holds 972,932 non-test lines in `.ts .tsx .js .mjs .cjs .css` (848,481 non-blank): `src/` 828,764 (726,200 non-blank), `electron/` 122,558, the rest is build scripts and lint plugins. Tests and `e2e/` add about 816,000 more.

Make-up of the 726,200 non-blank renderer lines (the "730k"), counted by line shape, so approximate:

| Kind | Lines | Share |
|---|---:|---:|
| TS/TSX statements (not comment, import or lone closer) | 371,000 | 51% |
| Translations and UI copy (`src/i18n/`, plugin `i18n.ts`, `*-locales.ts`, `*copy.ts`) | 109,500 | 15% |
| Comments | 99,900 | 14% |
| Lines holding only closers (`})`, `</div>`, `/>`) | 92,900 | 13% |
| CSS rules (Tailwind 4 plus hand-written) | 29,600 | 4% |
| Import lines | 23,300 | 3% |

Generated, vendored and binary content:
- Generated: `shared/src/gateway-contract.generated.ts` (8,722 lines) and `gateway-contract.openrpc.json` (60,970 lines), from Python `tui_gateway/contracts` (`shared/src/gateway-events.ts:1-12`). `src/lib/desktop-slash-registry.json` comes from the backend command registry (`scripts/dump_desktop_slash_registry.py:2` at repo root). None of these is inside the 726k.
- No third-party source is copied into `src/` as far as headers and licences show. `src/plugins/hermes-bots/` carries its own MIT licence file (copyright Nous Research), so it is first-party. Third-party code arrives as npm packages (`package.json:84-169`) and is patched at build time by `scripts/assistant-ui-patches.mjs`. UNKNOWN: whether any single file was pasted from elsewhere without a header.
- Binary assets: `src/assets/` 3.3 MB (avif artwork, svg), `public/` 6.9 MB (pet sprite frames), `src/fonts/` 1 MB, `assets/` 1.6 MB (app icons). Font licences are in `public/licenses/fonts`.

### 2.2 Feature groups

Every non-test source file of `apps/desktop` is counted in exactly one row (assigned by path pattern, so boundaries between neighbouring rows are approximate to a few percent; row totals are all lines including blank). "Port" = user-visible behaviour to reproduce. "UNDECIDED" = needs an owner's design call; this map does not make it.

| Upstream path (main members) | Lines | What it does | Tier | Disposition |
|---|---:|---|:-:|---|
| `src/i18n/**`, `src/plugins/*/i18n.ts`, `*-locales.ts`, `*copy.ts` | 111,224 | 9 UI languages: en, zh, zh-hant, ja, ru, de, es, fr, ar (RTL) | 2 | port English strings with each feature; other locales as data |
| `src/store/session*.ts`, `src/app/session/**`, `src/app/chat/{index,session-tile*}`, `src/app/chat/sidebar/**`, `src/api/sessions.ts`, `src/lib/{inflight-turn-journal,chat-runtime}.ts` | 73,027 | Session list, search, pin, archive, resume, branch, rewind, tiles, per-session state | 1 | port |
| `src/components/assistant-ui/**`, `src/components/chat/**`, `src/lib/chat-messages/**`, `src/lib/markdown-*`, `src/app/chat/transcript-*` | 67,819 | Transcript: streaming markdown, tool rows, reasoning, diffs, embeds, timeline | 1 | port |
| `src/components/{pane-shell,ui}/**`, `src/app/{contrib,shell,redesign,overlays}/**`, `src/store/{layout,notifications,…}` | 63,396 | Window chrome, split-pane tree, sidebar/statusbar/titlebar, toasts, design-system widgets | 1 (chrome) / 2 | port; widget set maps to `ui.kit` |
| `src/app/chat/composer/**`, `src/store/composer*.ts`, slash/attachment/draft/queue helpers | 47,915 | Prompt input, `/` and `@` completion, attachments, queue, steer, drafts | 1 | port |
| `src/app/capabilities/**`, `src/contrib/**`, `src/sdk/**`, `src/app/{starmap,learning}/**` | 45,377 | Skills, toolsets, MCP, connectors, plugin manager and plugin SDK | 2 (SDK 3) | port screens; JS plugin runtime UNDECIDED |
| `src/plugins/hermes-bots/**` | 44,092 | Bot Mode: bot roster, group chats, bot screens | 3 | port |
| `src/themes/**`, appearance stores, `styles.css`, `src/app/redesign/*.css` | 37,234 | Themes, skins, translucency, fonts, zoom, layout scale | 2 | port tokens; CSS itself drops (no CSS in `ui`) |
| `src/app/right-sidebar/**`, project/worktree/review/terminal stores | 33,256 | File tree, terminal, git review, projects, worktrees, goals | 2 | port |
| `src/app/settings/**` except run-critical and billing/voice files | 29,724 | Appearance, notifications, keybinds, plugins, backup, about, advanced config | 2 | port |
| `electron/{main,preload,window*,minimize-to-tray,*-menu,notification*,…}` (files claimed by rows below excluded) | 30,110 | App lifecycle, windows, menus, tray, shortcuts, native dialogs | 1 (window) / 2 | port behaviour; Electron glue drops |
| `src/app/{agent-settings,profiles,agents}/**`, profile and fleet stores | 29,355 | Multiple agents (profiles): create, rename, delete, per-agent settings, fleet | 2 | port |
| `src/app/chat/right-rail/**`, preview/browser/vault stores and libs | 29,699 | In-app browser and file preview pane the agent can drive; password vault fill | 3 | UNDECIDED: needs an embedded web engine |
| `electron/{backend*,primary*,connection*,gateway*,local-*,profile*,bootstrap*,session-*}` | 27,771 | Find, install, spawn, health-check and reconnect the backend; request routing | 1 | port (spawn + connect); Python/venv probing drops if the backend is Blood |
| `src/**/voice*`, wake word, TTS/STT | 25,764 | Dictation, voice conversation, live voice engines, wake word | 3 | port |
| `scripts/**`, `oxlint-plugins/`, `public/`, `src/debug/**`, root config | 22,085 | Build, signing, packaging, lint, perf probes | - | drop: repo tooling and packaging |
| `electron/{updater/**,update*,app-installer*,appimage*,bundle-*,managed-ssh-update,state-compat-guard,…}` | 23,055 | Self-update for Mac, Windows, MSIX, AppImage, git checkout; old-install migration guards | 3 | drop: update plumbing for upstream's own release channels and past layouts; "update available" UI UNDECIDED |
| `src/app/shell/model*`, `src/components/model-picker.tsx`, model/provider stores | 21,290 | Model and reasoning pickers, visibility, favourites, quota readouts | 1 | port |
| `src/components/remote-setup/**`, connection/cloud/presence stores | 18,486 | Remote gateway, SSH and Hermes Cloud setup and status | 3 | port remote-URL gateway; cloud sign-in UNDECIDED (licence rule on OAuth client ids) |
| `src/api/**` (rest), `src/store/gateway*.ts`, `src/app/gateway/**`, `src/types/`, `src/global.d.ts` | 17,787 | JSON-RPC client, reconnect and replay, REST helpers, event fan-out | 1 | port |
| `electron/{ssh*,remote*,cloud*,oauth*,native-oauth*,portal*,user-device/**}` | 18,092 | SSH tunnel and remote backend, OAuth logins, run tools on the user's device | 3 | port SSH/remote; `user-device` 3 |
| `src/app/{command-palette,command-center,discovery}/**`, keybinds, find, tips, tours | 16,576 | Ctrl+K palette, command center, find bar, keyboard shortcuts, first-run hints | 2 (discovery 3) | port |
| `src/app/settings/*{model,provider,key,credential,custom-endpoint,local-model,gateway,connection,env,fallback}*` | 14,766 | Settings needed to run: provider accounts, API keys, models, gateway | 1 | port |
| `src/components/onboarding/**`, boot/failure/connecting overlays, free tier | 14,570 | First run, provider setup, boot progress and recovery | 1 (provider setup) / 3 (free tier) | port; Nous free tier UNDECIDED |
| `src/app/settings/billing/**`, metrics stores | 12,023 | Nous subscription billing; product telemetry | 3 | drop telemetry to Nous; billing UNDECIDED |
| `src/lib/browser-*`, webapp access, live-voice sockets | 11,762 | Browser implementation of the Electron bridge (Webapp) | 3 | UNDECIDED: depends on whether `ui.web` is a target |
| `src/app/{library,artifacts}/**`, item index/history stores | 11,250 | Files and artifacts the agent produced: browse, preview, versions, zip | 2 | port |
| `src/app/{cron,routines,webhooks}/**` | 10,681 | Scheduled jobs, routines, webhook subscriptions | 2 | port |
| `electron/{git-*,fs-*,terminal*,plugin*,desktop-plugin*,media*,gateway-file*,clipboard*}` | 11,163 | Local file, git, PTY, clipboard, media and download IPC | 2 | merge into the client (no process boundary in Blood) |
| `src/**/update*`, version, uninstall, retirement | 8,781 | Update and version screens | 3 | follows the updater decision |
| `src/components/assistant-ui/{tool/approval*,clarify/**}`, `prompt-overlays.tsx`, `store/prompts.ts` | 8,557 | Approvals, clarify questions, sudo/secret/vault prompts, device consent | 1 | port |
| `src/app/{hud,quick-entry,wake-indicator}/**`, screen-capture helpers | 8,182 | Floating HUD, global quick-entry window, wake indicator | 3 | port; limited by window-system support |
| `src/app/messaging/**` | 7,292 | Telegram/Discord/… platform setup, pairing, relay | 2 | port |
| `electron/{preview*,link-title*,embed*,find-in-page,favicon}` | 7,388 | Guest web page sandbox behind the browser pane | 3 | UNDECIDED with the preview row |
| `src/components/pet/**`, `src/app/pet-*`, pet stores | 6,961 | Animated pet, generator, desktop overlay | 3 | port |
| `src/plugins/kanban/**` | 5,603 | Kanban board (bundled plugin) | 3 | port |
| `src/plugins/{radio,hello-runtime}` | 819 | Sample plugins | 3 | drop: samples for the JS plugin ABI |

Other code under `apps/`:

| Path | Lines | What it does | Disposition |
|---|---:|---|---|
| `shared/src/**` | 19,594 (8,722 generated) | JSON-RPC channel, gateway types, slash parsing, reconnect backoff, formatting, shared with the TUI and web dashboard | port the parts this area calls into the Blood client; contract types follow the gateway area |
| `bootstrap-installer/**` (React + Tauri/Rust) | 9,796 | "Hermes setup" installer and updater: welcome, progress, success, failure (`bootstrap-installer/src/routes/`) | drop: installer for the Python distribution |
| `docs/**` (Next.js) | 6,821 plus content | Documentation website | drop: not product code |

No mobile app exists under `apps/`. Mobile appears only as a notice (`src/store/mobile-app-notice.ts`) and as touch layouts of the Webapp. The browser dashboard at repo-root `web/` is outside this area.


## 2.3 Surfaces: screens, panes, dialogs, menus, OS integration

RPC names are JSON-RPC methods; `/api/...` are REST routes. Routes were collected by scanning each folder for literal method names, `/api/` strings and `src/api/*` helper calls, so calls made indirectly through a shared store may be listed under the store's feature instead. Persisted keys are renderer `localStorage` unless a file name is given (Electron `userData`).

### Screens (hash routes, `src/app/routes.ts:81-97`)

`OV` = full-screen modal card over the shell (`routes.ts:183-192`).

| Route | Screen | Backend | Persisted | Tier |
|---|---|---|---|:-:|
| `/`, `/:sessionId` (+`?profile=` / `?connection=&profile=`, `routes.ts:241-256`) | New chat / chat | `session.create/resume/activate/history/interrupt/steer/redirect`, `prompt.submit`, `/api/sessions/{id}`, `/api/sessions/{id}/messages` | `hermes.desktop.lastSessionId`, `hermes:composer-drafts:v3`/`:v4`, `hermes.desktop.composerQueue.v1` | 1 |
| `/settings` (OV) | Settings, see below | see below | `hermes.desktop.*` | 1 |
| `/capabilities` | Skills, toolsets, MCP, connectors, plugins | `/api/skills*`, `/api/tools/toolsets*`, `/api/mcp/servers*`, `/api/messaging/platforms`, `connectors.*`, `mcp.servers.{list,status,set_api_key}`, `connection.respond` | `hermes.connectors.v4.*`, `hermes.desktop.capabilities.catalogCardView` | 2 |
| `/messaging` | Messaging platforms, pairing, relay | `/api/messaging/platforms*`, `/api/messaging/relay*`, `/api/messaging/telegram/onboarding*`, `/api/messaging/catalog/{id}/install`, `/api/pairing*` | none found | 2 |
| `/webhooks` (OV) | Webhook subscriptions | `/api/webhooks*`, `/api/gateway/restart` | none | 2 |
| `/artifacts` | Library of files and artifacts | `/api/profiles/sessions`, `/api/sessions/{id}/messages` | `hermes.desktop.library.previewBeside` | 2 |
| `/cron` (OV) and Routines pages | Scheduled jobs, blueprints, runs | `/api/cron/jobs*`, `/api/cron/blueprints*`, `/api/cron/delivery-targets` | `hermes.desktop.routines.heldDeletes.v1` | 2 |
| `/inbox` | Inbox | UNKNOWN: `src/app/inbox/` has no literal route or method; data comes through `src/store/inbox.ts` | UNKNOWN | 3 |
| `/profiles` (OV), `/agents` (OV), agent settings | Agent list, create/rename/delete, per-agent overview, instructions, tools | `/api/profiles`, `/api/profiles/{name}`, `/api/profiles/{name}/soul`, `/api/skills`, `/api/tools/toolsets`, `/api/cron/jobs`, `pet.gallery`, `pet.thumb` | `hermes-desktop-active-profile-v1` | 2 |
| `/command-center` (OV) | Sessions, system status, maintenance | `/api/status`, `/api/logs`, `/api/ops/{doctor,security-audit,backup,debug-share}`, `/api/memory`, `/api/memory/reset`, `/api/curator*`, `/api/hermes/update`, `/api/actions/{name}/status`, `/api/analytics/usage`, `/api/gateway/restart` | none | 2 |
| `/starmap` (OV) | Graph of learned memory/skills | `/api/learning/node` | none found | 3 |
| `/session-import` (OV) | Import chats from other agents | via `src/app/session-import/api.ts`; UNKNOWN exact method (contract has `session.foreign.*`) | none | 3 |
| `/connections` | Alias of the gateway settings page (`settings/index.tsx:101,127`) | as Gateway settings | | 1 |
| `/design-system` | Developer component gallery | none | none | drop (developer only) |
| plugin routes | Full pages contributed by plugins (kanban, bots) | plugin REST/socket | per plugin | 3 |

### Settings pages (`src/app/settings/types.ts:7-23`; rail order `redesign-navigation.ts:11-23`)

| Page (sub-pages) | Backend | Tier |
|---|---|:-:|
| Models `config:model` (main, auxiliary, delegation, moa; `config-subpages.ts:15-22`) | `/api/model/{info,options,set,auxiliary,moa,recommended-default}`, `/api/delegation/*`, `/api/config` | 1 (main) / 2 |
| Providers (accounts, keys, custom-endpoints, local; `settings/index.tsx:567-601`) | `/api/providers/oauth*`, `/api/env`, `/api/env/reveal`, `/api/providers/validate`, `/api/providers/custom-endpoints*`, `/api/local-models/*` | 1 (accounts, keys, custom) / 3 (local) |
| Keys (tools, settings, custom; `settings/index.tsx:642-658`) | `/api/env` | 1 |
| Gateway (connection, devices, managed-updates; `other-subpages.ts:14-16`) + web-access | Electron connection IPC, `/api/webapp-access/{status,start,stop,restart}` | 1 (connection) / 3 |
| Appearance `config:appearance` (general, theme, typography, window-layout, chat-display, pet; `appearance-subpages.ts:2-7`) | `/api/config`; theme marketplace IPC | 2 |
| Chat (behavior, attachments), Workspace (projects, shell, files), Safety (approvals, privacy, checkpoints), Browser (profile, network), Memory (persistent, context), Voice (conversation, transcription, speech), Advanced (desktop, runtime, tools, terminal, output): `config-subpages.ts:26-97` | schema-driven from `GET /api/config/schema`, `GET /api/config`, `PUT /api/config`; memory: `/api/memory/providers/{id}/config|oauth/*`; browser: `/api/tools/browser/real-profile` | 1 (approvals) / 2 / 3 (voice) |
| Notifications (alerts, sounds) | renderer + OS | 2 |
| Keyboard (shortcuts, hud-gesture, screen-capture) | renderer + Electron | 2 |
| Sessions (archived, default-directory) | `/api/profiles/sessions`, `/api/sessions/{id}` | 2 |
| Vault (credentials, sources) | `vault.*` | 3 |
| Plugins | `plugins.manage` | 2 |
| Backup / config transfer | `/api/config`, IPC profile archive download | 3 |
| Billing (overview, plans), Usage, System | `billing.*`, `subscription.*`, `/api/analytics/usage`, `/api/logs` | 3 / 2 / 2 |
| About (updates, uninstall) | updater IPC | 3 |

Config fields shown with fixed choices are listed in `src/app/settings/constants.ts:268-420` (`ENUM_OPTIONS`), for example `approvals.mode` = `manual|smart|off`.

### Panes and shell chrome

| Surface | Members | Backend | Persisted | Tier |
|---|---|---|---|:-:|
| Split-pane tree: drag tabs, zones, presets | `src/components/pane-shell/` | none | `hermes.desktop.layoutTree.v1`, `layoutPresets.v2`, `paneDockHeals.v1`, `workspaceOwnerChats.v1` | 2 |
| Sessions sidebar (classic and simplified), profile rail, connection switcher, cron and messaging sections | `src/app/chat/sidebar/` | `/api/profiles/sessions/sidebar`, `/api/sessions/search`, `/api/sessions/{id}`, `/api/cron/jobs*`, `session.title`, `display.thumbnail` | pins, colors, order, grouping keys (`src/lib/ui-preferences/keys.ts:47-109`) | 1 |
| Titlebar, window controls, status bar (model, context usage, approval mode, system resources), butterbar | `src/app/shell/` | `session.context_breakdown`, `/api/status`, `/api/logs`, `/api/local-models/hardware` | statusbar prefs | 1 (model, approval mode) / 2 |
| Right sidebar: file tree, terminal tabs, git review | `src/app/right-sidebar/` | Electron fs/git/PTY IPC; remote: `/api/host-terminal`, `/api/webapp/socket-ticket` | `hermes.desktop.terminals.v1`, `files.showIgnored`, `terminalTakeover` | 2 |
| Right rail: browser tabs, file preview/editor, console, annotate | `src/app/chat/right-rail/` | `vault.*`, `preview.*` server requests, guest-page IPC | `hermes.desktop.sessionPreviews.v1` | 3 (file preview 2) |
| Overview pane, developer tool panel | `src/app/redesign/` | `/api/cron/jobs/*`, `/api/gateway/restart` | `developerToolPanelWidth`, `chatToolPanels.v1` | 3 |

### Dialogs and overlays

73 exported `*Dialog|*Overlay|*Modal|*Sheet` components. Grouped:

| Group | Components | Tier |
|---|---|:-:|
| Run prompts | sudo, secret, vault unlock, vault save-login, vault code (`components/prompt-overlays.tsx:75-631`); approval cards (inline, `components/assistant-ui/tool/approval.tsx`); clarify cards (`components/assistant-ui/clarify/`); device consent (`tool/device-consent.tsx`) | 1 (vault 3) |
| Boot and recovery | `GatewayConnectingOverlay`, `BootFailureOverlay`, `BootFailureModal`, `DesktopOnboardingOverlay`, `DesktopInstallOverlay`, `StartupOverlay`, `ResumeExhaustedOverlay` | 1 (install 3) |
| Pickers | `ModelPickerDialog`, `ModelPickerOverlay`, `ModelVisibilityDialog`, `SessionPickerDialog`, `UrlDialog`, find bar, drop overlay | 1 (model, session) / 2 |
| Entity management | profile create/rename/delete/edit, project, worktree, connection, routine, group chat, plugin install/consent, MCP and skill install from deep link | 2 / 3 |
| Updates and offers | `UpdatesOverlay`, `UpdateHoldOverlay`, usage stats, shared metrics consent, free-tier sign-in, splashes (`app/discovery/`) | 3 |

### Menus

| Menu | Entries | Evidence |
|---|---|---|
| Application menu (macOS app menu, File, Edit, View, Window, Help) | About, Check for Updates…, New Window, Open Folder…, Close, edit roles, Reload, Toggle Developer Tools (Ctrl+Shift+I / Alt+Cmd+I), Actual Size / Zoom In / Zoom Out (Ctrl/Cmd+0, +, -) | `electron/main.ts:5821-5960`, `electron/window-menu.ts:9-25` |
| Startup rule | no application menu until the first window exists, then the real one is installed | `electron/main.ts:1786-1792,16475` |
| Tray | Show Hermes; separator; Quit Hermes. Click (not macOS) and double-click restore. Tooltip `Hermes` | `electron/minimize-to-tray.ts:178-215` |
| Session row menu | pin/unpin, rename, mark read/unread, branch from, export, archive/unarchive, delete (confirm), copy ID, open in split | `src/app/chat/sidebar/session-actions-menu.tsx:544-895`, `split-submenu.tsx` |
| Context menu (edit, link, image, spelling) | cut/copy/paste, spell suggestions, copy/save image | `src/app/context-menu/` |
| Model, reasoning, approval-mode, gateway, settings menus | status bar and titlebar dropdowns | `src/app/shell/{model-menu-panel,reasoning-menu-panel,approval-mode-menu,gateway-menu-panel}.tsx` |

### Keyboard shortcuts (`src/lib/keybinds/actions.ts:200-360`; `mod` = Cmd on macOS, else Ctrl)

`composer.focus` `/`,`enter` · `composer.modelPicker` `mod+shift+m` · `composer.voice` `ctrl+b` (mac) / `mod+alt+v` · `composer.dictate` `ctrl+shift+d` · `profile.default` `mod+d` · `profile.next`/`prev` `mod+shift+]`/`[` · `profile.toggleAll` `mod+shift+0` · `session.focusSearch` `mod+shift+f` · `conversation.scrollPageUp/Down` `pageup`/`pagedown` · `session.undoArchive` `mod+z` · `workspace.newWorktree` `mod+shift+b` · `workspace.openFolder` `mod+o` · `nav.commandPalette` `mod+k`,`mod+p` · `nav.commandCenter` `mod+.` · `nav.settings` `mod+,` · `view.toggleSidebar` `mod+b` · `view.toggleRightSidebar` `mod+j` · `view.toggleStatusbar` `mod+shift+s` · `view.toggleTabStrip` `mod+alt+t` · `view.toggleReview` `mod+g` · `view.showBrowser` `mod+shift+l` · `view.toggleHud` `mod+shift+h` · `view.showTerminal` ``ctrl+` `` · `view.newTerminal` ``ctrl+shift+` `` · `view.next/prevTerminal` `ctrl+shift+down/up` · `view.flipPanes` `mod+\` · `view.findInPage` `mod+f` · `view.editPreview` `mod+e` · `appearance.toggleMode` `shift+x` · `keybinds.openPanel` `mod+/`.
Unbound by default: reasoning up/down, profile create, pin, archive, nav to profiles/capabilities/messaging/artifacts/cron/agents, profile rail, simple mode, sidebar grouping, show files, find next/previous. All are rebindable and stored in `hermes.desktop.keybinds`. Profile slots `profile.switch.N` are generated (`actions.ts:168`).

### OS integration

| Feature | Detail | Evidence | Tier |
|---|---|---|:-:|
| Single instance, deep link `hermes://` | install MCP server / skill / plugin / blueprint; `hermes://launch` only focuses | `electron/deep-link-protocol.ts:26-87`, `src/lib/deeplink-routes.ts:34-70` | 2 |
| Custom media scheme `hermes-media://` | serves local and remote media to the renderer | `electron/main.ts:1821-1870` | 2 |
| Tray / minimize to tray | Linux needs `org.kde.StatusNotifierWatcher` on D-Bus; `minimize-to-tray.json` | `electron/tray-host.ts:12-40` | 3 |
| Global shortcuts | quick entry `CommandOrControl+Shift+Space` (`quick-entry.json`); HUD snap and modifier (`hud-modifier.json`) | `electron/quick-entry.ts:19`, `electron/hud-snap-shortcut.ts:47` | 3 |
| Native notifications with actions | turn done, approval needed, plugin, …; Linux path separate | `electron/notification-*.ts`, `src/store/native-notifications.ts:300-600` | 2 |
| Keep awake (power-save blocker) | `keep-awake.json` | `electron/keep-awake-controller.ts:29-55` | 3 |
| Secret storage (`safeStorage`) | encrypts remote tokens | `electron/main.ts:7112-7340` | 1 for remote |
| File open/save dialogs, reveal in file manager, open external URL | | `electron/main.ts:5186,14911`, `electron/external-open.ts` | 1-2 |
| Window state, zoom, translucency, native theme | `window-state.json` (min 400x620), `zoom-state.json`, `translucency.json`, `native-theme.json` | `electron/window-state.ts:11-60` | 2 |
| Extra windows | chat instance, pet overlay, HUD, quick entry, wake indicator, browser pop-out | `electron/{session-windows,pet-overlay,quick-entry,wake-indicator}*.ts` | 2-3 |
| Screen and window capture | command screenshot, active window (`get-windows`) | `electron/command-screenshot*.ts` | 3 |
| Run tools on this device for a remote agent | consent cards, `device.*` server requests | `electron/user-device/` | 3 |
| Self-update, uninstall | per platform | `electron/updater/`, `electron/desktop-uninstall.ts` | 3 |

Other persisted files in `userData`: `active-profile.json`, `connection.json`, `connections.json`, `native-oauth-tokens.json`, `backend-ownership.json`, `desktop-installation.json`, `updates.json`, `disable-f12.json`, `favicon-cache.json`, `desktop.log`. The renderer uses about 270 distinct `hermes…` storage keys; the families that matter for tier 1 are named above.

## 2.4 What Blood `ui` lacks for tier 1

Checked in the Blood 0.0.28 `pkg/ui`, `pkg/md` sources, and again on 2027-01-01 with what this window does about each. Checklist items cite these as `G1`…`G11`.

| Gap | Missing | Evidence |
|---|---|---|
| G1 | Mixed styles inside one wrapped paragraph as a widget. A text node takes one style; `ui.tokens` has a layout kernel for it (`rich_text`), which no widget uses. Closed here: `wrap.blood` lays out the words, italics come from a face bound with `Window.font` | `ui/tokens/rich_text.blood`, `ui/view.blood:1482-1503` |
| G2 | Selecting and copying static text, including across blocks. Selection exists only in editable or read-only fields and editors | no selection API on text nodes (`ui/view.blood`) |
| G3 | A markdown widget. `pkg/md` gives events but renders only to HTML and ANSI. Closed here: `doc.blood` and `view_text.blood` draw `md.parse_events` | `md/README.md` |
| G4 | Horizontal scrolling on Linux (wide code, tables, tab strips). Still so: the shell never reports a sideways wheel | `ui/README.md:276` |
| G5 | Inline non-text chips inside a multi-line editor (file refs, slash directives) | `ui/editor.blood:80` takes a plain document |
| G6 | OS file drop: still a reserved bit that no host advertises | `ui/window/caps.blood:23-29` |
| G7 | On Linux: file dialogs, notifications, image/file clipboard, stored credentials (`ui.desktop` returns `Unsupported`); no tray, application menu or deep-link API on any host | `ui/README.md:246`, `ui/desktop/package.blood`; searched `pkg/ui` |
| G8 | Math and diagram widgets. `pkg/math/tex` and `pkg/mermaid` compute layouts but have no `ui` adapter. Pictures are no gap: `Window.upload_image` and `v.image_styled` draw them, `pkg/image` reads PNG, JPEG, GIF, WebP, BMP, TIFF, QOI and TGA | `mermaid/README.md` |
| G9 | Tree view, split panes, data table in `ui.kit` | `ui/kit/` file list |
| G10 | UNKNOWN: Linux input method and screen reader. The README says neither works under Wayland/Linux, but `linux/wayland_linux.c:3` has `zwp_text_input_v3`, `linux/a11y_linux.c:1` is an optional AT-SPI adapter and `linux/shell_linux.c:2212-2215` advertises accessibility and IME. Needs a run to settle | `ui/README.md:276` |
| G11 | Masked (password) text field. Closed here: `view_box.blood` draws bullets and keeps the text to itself | no secure option in `ui/view.blood`, `ui/field/field.blood`, `ui/kit/controls.blood` |

Available and directly useful: variable-height virtual list `v.list`/`VList` (`ui/view.blood:875`), `v.editor`, `v.text_field`, `v.platform_field` (multi-line), `v.canvas`, `v.image`, `ui.kit` (button, switch, checkbox, radio, segments, select, menu, popover, dialog, drawer, tabs, toast, tooltip, progress, spinner, skeleton, accordion, badge, card, avatar, slider), `ui.app.Runner` for several windows, `ui.terminal` (used by `terminal.blood`), `Style.direction` for windows that run from right to left, `ui.Window.register_hotkey` (global hotkeys are not advertised on Linux, `ui/linux/shell_linux.c:2203-2215`), `clipboard_read`/`write` for text, `pkg/syntax` (13 languages; upstream highlights many more), `pkg/diff`, `pkg/jsonrpc`, `pkg/http` (HTTP and WebSocket client).

## 3. Behaviour checklist

The Blood client is `packages/desktop`: one binary with a native window (D10), no Electron. A ticked row has a test in that package. **Open** rows apply to it and say what is missing; **Not ported** rows need Electron, an installed bundle, a web engine or a service of Nous Research, and are out of its scope. Tier 1 = needed to chat: connect, chat, sessions, approvals, model, required settings. `ui:` says which controls cover a tier-1 item; `ui: none` means no visual control is involved. Paths without a prefix are under `apps/desktop/`.

### Tier 1: connect and boot

- [x] DSK-001 Start or attach the local backend with `hermes gateway ensure --json` (with `--profile P` for a named profile); parse its ready / draining / starting verdict. Client kill deadline 60 s protocol + 15 s grace, counted only while the machine is awake (`electron/local-gateway.ts:15-37,277`). ui: none Tests: `packages/desktop/gateway_tests.blood`, and two windows and a terminal at one real gateway in `host_tests.blood`. The profile of a chat is named in each request, so one gateway serves them all.
- [x] DSK-002 Accept a local endpoint only if loopback bare origin with port, `runtime_protocol == 1`, `instance_id`, `profile_id` and capability `session-authority-v1`; else `Invalid local gateway endpoint` (`electron/local-gateway.ts:227-236`). ui: none Tests: `gateway_tests.blood`.
- [x] DSK-003 Replace a running gateway whose code is stale once (`gateway restart`), then attach to whatever answers (`electron/local-gateway.ts:105-190,292-300`). ui: none Tests: `gateway_tests.blood`. The Blood program names no code of its own in the verdict yet (`client_code_sha` is null), so this acts only on a gateway of upstream's.
- [ ] DSK-004 Local auth: request a single-use `session-ticket` with `profile_id`, `instance_id`, `purpose` (`interactive` for WebSocket, `native-http` for HTTP); send as `X-Hermes-Gateway-Ticket`, fresh per HTTP retry, never stored or put in URLs (`docs/canonical-gateway-protocol.md:11-18`). ui: none **Open:** every connection gets a ticket of its own from `hermes gateway tickets`, sent as a WebSocket protocol and never in an address or a log. The gateway serves only that socket, no `/api` routes; they come from a `hermes serve` this window starts for itself, with a token only the two know. A `native-http` ticket waits for a gateway that answers HTTP.
- [x] DSK-005 Remote token mode: REST header `X-Hermes-Session-Token`, WebSocket `/api/ws?token=`. OAuth mode: `POST /api/auth/ws-ticket` then `/api/ws?ticket=`, fresh ticket per dial; `GET /api/status` `auth_required` selects the mode (`electron/connection-config.ts:10-20,107-115`). ui: none A gateway without a token is asked whether it wants a sign-in. Then the browser opens, comes back to an address of the window, and every dial takes a fresh `ws-ticket`; a sign-in the gateway ended is renewed, or asked for again (`enroll_tests`). A gateway with a certificate of a private authority or behind a company proxy is reached with `SSL_CERT_FILE`, from the environment or the `.env` of Hermes (`docs/certificates.md`); the page with the address names a file that is no use, and a connection that fails for the certificate says which fault it has (`house_tests`, against a server with an authority of its own on 127.0.0.1: refused and named without the file, open with it).
- [x] DSK-006 Also accept a `hermes serve` backend that prints `HERMES_BACKEND_READY` (or legacy `HERMES_DASHBOARD_READY`) with its port, even when spliced onto other output (`electron/backend-ready.ts:3-10`). ui: none **Not ported:** it covers older Python backends started by Electron; here the host is the same program. Tests: `gateway_tests.blood`. A Hermes without `gateway ensure` gets such a server, and the settings pages of this computer come from one.
- [x] DSK-007 Cold boot wait 180 s; source-switch dial 135 s; cloud wake 120 s (`shared/src/desktop-wait-budgets.ts:15-29`). ui: `ui.kit.spinner`, `progress` 180 s for a cold boot and 135 s after a source switch; failed dials are shown meanwhile, and a refused token ends the start at once (`certain_tests`, `link_tests`). The 120 s for waking a machine of Nous Research’s cloud are left out with that cloud (DSK-306).
- [x] DSK-008 Boot shows progress, then a failure screen with cause, retry and log reveal (`src/app/gateway/hooks/use-gateway-boot.ts`, `src/components/boot-failure-overlay.tsx`). ui: overlay boxes, `ui.kit.button`; missing G2 (copying error text) Tests: `gateway_tests.blood`, `certain_tests.blood`. The log is what the started programs said.
- [x] DSK-009 RPC timeouts: connect 15 s; default 30 s in the desktop client (120 s shared default); startup reads 60 s; `prompt.submit` 1,800 s; `approval.respond` 300 s; replay 10 s (`src/api/client.ts:65-75`, `shared/src/json-rpc-gateway.ts:73-95`). ui: none
- [x] DSK-010 Reconnect with full-jitter exponential backoff, base 300 ms, cap 15 s; a socket that dies within 5 s counts as a failed attempt (`shared/src/reconnect-backoff.ts:28-66`). ui: connection notice box
- [x] DSK-011 Liveness probe `gateway.ping` with 5 s timeout, re-probe after 3 s (`shared/src/gateway-liveness-policy.ts:45-66`, `shared/src/json-rpc-channel.ts:1107`). ui: none
- [x] DSK-012 After reconnect replay missed events with `session.events.since` by `seq` and `replay_epoch`; on `session.replay_gap` re-resume the session for a snapshot (`shared/src/json-rpc-gateway.ts:729-810,1140-1200`, `shared/src/gateway-events.ts`). ui: none A replay is followed by a `session.resume` without messages, which is what makes a new connection hear the session.
- [x] DSK-013 A request before the socket is ready waits or fails with the not-connected message (`src/api/dial-readiness.ts`, `src/api/client.ts:30-34`). ui: toast (`ui.kit.toast_stack`)
- [x] DSK-014 Send `source: 'desktop'` on `session.create`/`resume` so the backend enables desktop-only agent tools; the canonical adapter owns the rewrite (`src/api/canonical-protocol.ts:509-530`). UNKNOWN: `docs/canonical-gateway-protocol.md:34` says canonical creation uses source `gui`; the code sends `desktop`. ui: none `gui` on create, `desktop` on resume, as the canonical adapter sends it.
- [x] DSK-015 Soft re-home on connection change (wipe gateway-bound state, reconnect); hard reload when `HERMES_HOME` changes (`AGENTS.md:70-74`). ui: none Choosing another saved gateway ends the connection, forgets the chats, lists, pages, pictures and a key that was being shown, and answers on their way from the old one and dials the new one while the window stays open (`link_tests` "a test dials beside the connection, and a new address starts a new one", `gateway_tests`, `enroll_tests`). Nothing is loaded anew when `HERMES_HOME` changes: a running program keeps its environment, and a new start reads it.
- [x] DSK-016 Quit while a turn runs or files are unsaved asks first. Only an app-owned (SSH-managed) server is stopped; a gateway attached through `ensure` keeps cron, messaging and the running turn alive, and the prompt says so (`electron/quit-guard.ts:1-13`). ui: `ui.kit.dialog`

### Tier 1: transcript

- [x] DSK-020 Stream one assistant reply from `message.start`, `message.delta`, `message.interim`, `message.complete`; unscoped events stay pinned to the session that started the turn (`src/app/session/hooks/use-message-stream/gateway-event/message-stream.ts:488-660`, `src/lib/gateway-events.ts:18-70`). ui: `v.list`, `v.text`
- [x] DSK-021 Reasoning from `reasoning.started/delta/available` and `thinking.delta`, shown as a collapsible block (same file `:517-585`). ui: `ui.kit.accordion_section`; missing G1
- [x] DSK-022 Tool rows from `tool.generating`, `tool.start`, `tool.progress`, `tool.complete`: name, arguments, status, duration, expandable output (`.../gateway-event/tools.ts:81-240`, `src/components/assistant-ui/tool/fallback.tsx`). ui: rows, `accordion_section`, `spinner`; missing G2
- [x] DSK-023 File edit results as a coloured diff with added/removed counts, hideable (`src/components/chat/diff-lines.tsx`, `tool/fallback.tsx:30-90`). ui: `v.text` rows or `paint_text`; `pkg/diff`; missing G2, G4
- [x] DSK-024 Markdown: headings, lists, tables, quotes, links, inline code, fenced code with highlighting and copy button; incomplete fences render while streaming (`src/components/assistant-ui/markdown-text.tsx:5-100`, `components/chat/shiki-highlighter.tsx`). ui: `md.EventStream` + `v.col`/`v.grid`; missing G1, G2, G3, G4 Everything is drawn, italics slanted too. Code wider than its block scrolls sideways with Shift and the wheel, with a sideways wheel where the system reports one, or by the bar under it, and no letter is lost in the middle of a line (`tiles_tests`).
- [x] DSK-025 Math (KaTeX) and Mermaid diagrams inside replies (`markdown-text.tsx:44,84-96`, `components/assistant-ui/embeds/mermaid-embed.tsx`). ui: `v.canvas`; missing G8 Formulas (`$…$`, `$$…$$`, `\(…\)`, `\[…\]`) are laid out by `pkg/math/tex` and diagrams by `pkg/mermaid`, both drawn by the window; a diagram is its source while it arrives (`drawings_tests`). What those two packages cannot read stays as it was written, as upstream shows a diagram or formula it cannot read; a formula wider than the line is made smaller.
- [x] DSK-026 Images and media in messages, with lightbox and save (`src/hooks/use-media-image.ts`, `src/lib/media.ts`, `electron/media-protocol.ts`). ui: `v.image`; `ui.kit.dialog`; audio/video playback missing Pictures in replies are shown, opened large and saved; the host reads the files and fetches the addresses. Sound in a reply plays in the window, through the player dictation uses, and stops at a press. Film opens in the user’s own player, fetched first when the host is elsewhere (`aids_tests`, with a stand-in for the player): `ui` draws no film.
- [x] DSK-027 Long transcripts stay windowed: latest 120 messages, older pages on demand with a `beforeCursor` (`src/app/chat/history-window.ts:16`, `src/api/sessions.ts:737-837`). ui: `v.list` with `push`/`prepend` The latest 120 messages are read with `session.transcript`; scrolling to the top or searching the chat brings older pages, and the place on screen stays (`transcript_tests`).
- [x] DSK-028 Follow the bottom while streaming; stop when the user scrolls up; show a jump-to-bottom button (`components/assistant-ui/thread/use-thread-bottom-follow.ts`, `app/chat/scroll-to-bottom-button.tsx`). ui: `v.list`, `ui.kit.icon_button`
- [x] DSK-029 Todos (`todo.updated`), subagent activity (`subagent.*`), background and `/btw` completions (`background.complete`, `btw.complete`), review summaries (`tools.ts:168-192`, `status.ts:335-400`). Events without a session id are dropped for `subagent.*` only (`src/lib/gateway-events.ts:52-66`). ui: lists, `badge`
- [x] DSK-030 Errors and notices: `error` frames, `status.update`, `notification.show/clear`, classified error card with retry (`status.ts:260-445`, `src/lib/error-surface.ts`). ui: `ui.kit.callout`, `toast_stack` The card goes by the code first and by the layer only for a code it has no words for, as upstream does; a used-up plan window shows the provider's own sentence. Under it stands the one button that helps, and at most one more: sign in again, put in another key, connect or switch a provider, choose a model, compress, start a new chat, edit the message, continue, wait for the end of a limit with a countdown that can be called off, or Retry (`mend.blood`, `mend_tests`). Nothing is sent again where steps of the turn may have run, and a card something was said after has no buttons. Left out: the cards of the free plan, the billing pages and the setup guides of Nous Research
- [x] DSK-031 `session.info` updates model, cwd, approval mode and title; `session.usage` updates context and token counts; `session.title` renames live (`.../gateway-event/session-info.ts:578-945`). ui: status bar row, `meter`
- [x] DSK-032 `session.reclaimed`, `approval.cancelled`, `sessions.changed`, `projects.changed` refresh or clear affected state (`.../gateway-event/lifecycle.ts:226-310`). ui: none `projects.changed` reads the page again while it is open (`hub_rooms_tests`).

### Tier 1: composer

- [x] DSK-040 Multi-line prompt box. Enter sends, Shift+Enter inserts a newline, IME composition Enter never sends (`src/app/chat/composer/index.tsx:1106,1387-1430`). ui: `v.platform_field` multi-line or `v.editor` with `v.on_key`; G5, G10
- [x] DSK-041 `busy_input_mode` = `interrupt` (default) | `steer` | `queue` decides what Enter does during a turn (`src/store/busy-input-mode.ts:3-8`, `composer/busy-submit-state.ts:45-65`). ui: same field, send button states
- [x] DSK-042 Cmd/Ctrl+Enter during a turn queues the draft; empty Enter with a queue sends the head now; idle empty Enter drains the queue (`composer/index.tsx:1368-1420`). ui: `v.on_key`
- [x] DSK-043 Queue panel: view, edit, reorder, remove, send now; persisted in `hermes.desktop.composerQueue.v1`; canonical gateways own the queue server-side (`src/store/composer-queue.ts:322`, `composer/queue-panel.tsx`). ui: list rows, `icon_button` Every queued message can be edited in the composer, sent next, steered into the running turn or deleted, as far as the host allows each; a turn lost in a restart waits for Discard (`side_tests`, `chat_tests`). The host owns the queue and its order, so, as upstream does for such a host, nothing is kept here and nothing is reordered.
- [x] DSK-044 Stop (button or Esc) sends `session.interrupt` and parks the queue first; canonical gateways require the captured `execution_generation` (`use-prompt-actions/stop-turn.ts:179-230`, `src/api/canonical-protocol.ts:533-537`). ui: `ui.kit.button`, `v.on_key(.Escape)`
- [x] DSK-045 Steer and redirect a live turn with `session.steer` / `session.redirect`; undelivered steers are recovered (`use-prompt-actions/index.ts:1086-1200`). ui: none beyond the field
- [x] DSK-046 Submit is durable: `prompt.submit` with admission receipt; an unknown receipt keeps a journal entry for explicit retry, never silent resend (`use-prompt-actions/submit.ts`, `prepared-submissions.ts`, `docs/canonical-gateway-protocol.md:32-48`). ui: `callout`
- [x] DSK-047 `/` completions from `complete.slash` and `commands.catalog`, arrow keys, Tab/Enter accept (`composer/hooks/use-slash-completions.ts:157,250`, `composer/index.tsx:1198-1297`). ui: `ui.kit.popover` + list; G5
- [x] DSK-048 Desktop slash-command table: local aliases, which commands run in the client, which go to `slash.exec` / `command.dispatch`, which are refused (`src/lib/desktop-slash-commands.ts`, `src/lib/desktop-slash-registry.json`, `use-prompt-actions/slash.ts`). ui: none `commands.blood` has the aliases, the refusals, `slash.exec` with `command.dispatch` behind it and the commands of what the window can do (`/undo`, `/retry` and `/branch` among them); `/compress` (`/compact`) summarises through `session.mutate` and reads the chat again; `/save` writes an export; `/journey` opens the memory graph; `/rollback`, `/agents`, `/history`, `/yolo`, `/handoff`, `/browser`, `/memory`, `/backup`, `/export` and `/import` answer in the chat (`side_tests`), and so do `/pet`, `/profile` and `/timestamps` (`pets_tests`). `/wake` says that this window does not listen for a wake word and names dictation instead (`commands_tests`); the wake word itself is in DSK-302.
- [x] DSK-049 `@` references `file|folder|url|image|tool|git`, plus `@diff`, `@staged`, completed by `complete.path` (`composer/hooks/use-at-completions.ts:23-26`). ui: `popover`; G5
- [ ] DSK-050 Attach images, files, media and PDFs by picker, paste or drop: `image.attach`/`image.attach_bytes`, `file.attach`, `media.attach`/`media.attach_bytes`; bytes are sent when the gateway cannot read the path (`use-prompt-actions/attach-media.ts:17-55`, `utils.ts:520-575`). ui: chips row; missing G6, G7 Typed paths and pasted file addresses are attached; bytes are sent when the host runs on another machine or refuses the path (`side_tests`). Files are picked in the desktop's own chooser (`zenity`, `kdialog`) and a picture is pasted from the clipboard (`wl-paste`, `xclip`) where those programs are there (`aids_tests` with stand-ins for them). **Open:** drop, which `ui` cannot do on Linux (G6).
- [x] DSK-051 At most 10 images per prompt (`src/lib/prompt-image-limit.ts:6-24`). ui: toast
- [x] DSK-052 A paste over 10,000 UTF-16 units (configurable) becomes an attachment; over 64 MiB is refused (`composer/large-paste.ts:14-75`). ui: field `on_input`; `clipboard_read` Over 10,000 UTF-16 units, or 3,000 when it starts with a command, a paste is sent with `file.attach` and shown as “Pasted content” with its size; a message waits for it (`side_tests`). Upstream has fixed limits here too, no setting.
- [x] DSK-053 Drafts persist per session and survive restart (`hermes:composer-drafts:v3`, `:v4`); Up/Down walks prompt history (`src/store/composer.ts:279`, `composer-draft-stash.ts:36`, `composer-input-history.ts`). ui: none
- [x] DSK-054 Model and reasoning pills on the composer (`composer/model-pill.tsx`, `reasoning-pill.tsx`). ui: `ui.kit.select`/`menu`

### Tier 1: sessions

- [x] DSK-060 Sidebar lists sessions across profiles from `GET /api/profiles/sessions/sidebar`, page size 50 (300 when filtered), load more (`src/api/sessions.ts:402`, `src/store/layout.ts:48-54`). ui: `v.list` Chats of the other profiles of this computer stand among the own ones with the name of their profile, and go on in it (tried against the real program). "Load more" brings 50 at a time, of this profile first and then of the others; a filter by state or profile reads 300 and is kept (`sieve_tests`, `other_profiles_tests`). In a window under 560 points the list opens in place of the chat and closes when one is picked; cards, message box and a spoken conversation fit 420 points in every language (`narrow_tests`).
- [x] DSK-061 Search with `GET /api/sessions/search?q=` (`src/api/sessions.ts:693-700`). ui: `v.text_field` + list Through `session.list {query}`; the host pages at 200 rows.
- [x] DSK-062 New chat: `session.create`, keeping one request id across an uncertain reply so a retry does not create a second session (`use-session-actions/index.ts:590-800`, `docs/canonical-gateway-protocol.md:30-34`). ui: `button`
- [x] DSK-063 Open: `session.resume`/`session.activate` with history; a session verifiably gone falls back to a fresh draft that keeps unsent text, silently (`use-session-actions/index.ts:1840-1900`, `AGENTS.md:59-61`). ui: skeleton, `ResumeExhaustedOverlay` as overlay box
- [x] DSK-064 Rename, archive/unarchive, delete (with confirm), pin, mark read/unread, copy ID, export (`app/chat/sidebar/session-actions-menu.tsx:544-895`, `src/api/sessions.ts:563,1200-1210`). ui: `ui.kit.menu_with`, `dialog` Rename, pin, read/unread, copy of the id, export, archive with Undo (toast and `mod+z`) and delete after upstream’s question are done; an open chat that is archived or deleted gives way to the new one (`rewind_tests`, against the scripted host). Export writes to the downloads folder, there is no save dialog. Rename, export, archive with Undo and delete were run against the running program (`host_tests`, with `HERMES_DESKTOP_E2E_URL`). The session host goes on listing an archived chat it has loaded, so the window drops the row itself. Not shown: a pinned session older than the loaded page.
- [x] DSK-065 Metadata writes on canonical gateways go through `session.mutate` with a retained request id and expected revision; a conflict needs a fresh snapshot (`docs/canonical-gateway-protocol.md:66-72`). ui: none
- [x] DSK-066 Branch from a session or message: `session.branch`, `session.branch_whole`, `session.branch_stored` with a per-attempt key (`use-session-actions/index.ts:2350-2410`). ui: menu From the row menu (“Branch”), under each finished reply (“Branch in new chat”) and by `/branch [title]` or `/fork`, as `session.mutate branch` with `through_message_id` for a reply; the new chat opens (`rewind_tests`; from a reply and by `/branch title` also against the running program, `host_tests`).
- [x] DSK-067 Edit and resend an earlier message (rewind), `/undo` with a note of changed files from `rollback.list` (`use-prompt-actions/rewind.ts`, `slash-session-commands.ts:303-315`). ui: `platform_field`, `dialog` “Restore checkpoint” on an earlier message (asked first), `/undo [N]` with the removed message back in the composer, and `/retry` take the turns back with `session.mutate rewind` before anything is sent again. “Edit message” rewrites an earlier message in place and sends it once the host took the chat back. Restore, edit, `/undo` and `/retry` were run against the running program (`host_tests`). The host names the time of the removed message and serves `rollback.list`, which the note of changed files needs (tested against the scripted host only). An image goes with its message again: by its bytes, or by the path the host named; a message with audio or video says that the file has to be attached again (`rewind_tests`; `/retry` and `/undo` with an image also in `host_tests`).
- [x] DSK-068 `/compress` (`session.compress`), `/save`, `/usage`, `/btw` (`prompt.btw`), `/background` (`prompt.background`) (`use-prompt-actions/slash.ts:880-1210`). ui: none `/compress [topic]` goes through `session.mutate compress`, once at a time, shows the host’s lines and reads the chat again (`rewind_tests`, scripted host). `/save [json|md|html] [filename] [redact]` asks `session.export` and writes the file into the downloads folder (`window_tests`, `commands_tests`, scripted host). `/btw` and `/background` start their task beside the chat and say its number (`side_tests`). `/usage` goes to `slash.exec`.
- [x] DSK-069 Unread and attention dots per session; last session restored at start (`src/store/session-unread.ts:94`, `src/store/session.ts:69`). ui: `badge`
- [x] DSK-070 Route selects the session, `?profile=` / `?connection=&profile=` select its owner (`src/app/routes.ts:212-256`). ui: none The same addresses as upstream, as an argument of the program or as a `hermes://` link in a reply; one of another saved gateway is tried before the window turns to it (`routes_tests`).
- [x] DSK-071 Several sessions stay live at once; only the foreground one paints; stale async results never overwrite newer state (`AGENTS.md:63-68`). ui: none

### Tier 1: approvals and prompts

- [x] DSK-080 Approval card for a pending command: choices `once`, `session`, `always`, `deny`; `request.choices` or `allowPermanent` can remove `session`/`always`; smart-denied offers only `once`, `deny` (`components/assistant-ui/tool/approval.tsx:81,464,775-779`). ui: card, `ui.kit.button`, `menu_with`
- [x] DSK-081 "Always allow" needs a second confirmation (`approval.tsx:955-968`). ui: `ui.kit.dialog`
- [x] DSK-082 Deny may carry a reason, at most 500 characters (`approval.tsx:83,495-505`). ui: `v.text_field` A request of the host is answered with the reason in its reply, a question of the session with the `approval.respond` that names it (`side_tests`).
- [x] DSK-083 Answer with `approval.respond {choice, request_id, session_id, all, include?}`; on timeout resend once (idempotent); canonical gateways bind the exact prompt and generation (`src/store/prompts.ts:740-775`, `src/api/canonical-protocol.ts:543,689-695`). ui: none
- [x] DSK-084 Enter approves and Escape denies the front card only when no text is being typed; a held key never approves a scheduled-job card (`src/lib/keybinds/approval-keys.ts:29-105`). ui: `v.on_key`, focus rules
- [x] DSK-085 Several pending approvals queue per session; pending ones are recovered with `approval.pending`, acknowledged with `approval.received`, removed on `approval.cancelled` (`src/store/prompts.ts:590-640`, `lifecycle.ts:274`). ui: stacked cards
- [x] DSK-086 Approval mode `manual|smart|off` per profile per gateway via `config.get`/`config.set`, default shown `smart`; an administrator-managed mode is read-only (`src/store/approval-mode.ts:3-70`, `app/shell/approval-mode-menu.tsx`). ui: `ui.kit.menu_with` or `segments`
- [x] DSK-087 Clarify questions: single, multiple choice, multi-question sets, free text; `clarify.lock`, settle and expiry (`components/assistant-ui/clarify/`, `src/store/clarify.ts:326`, `src/api/prompt-answers.ts:12-20`). ui: `radio_group`, `checkbox`, `text_field` Forms go forward and back, may leave questions open, and are answered in order with `clarify.lock`; one that ran out is closed; several picks go as a list (`side_tests`, `chat_tests`).
- [x] DSK-088 Sudo password dialog and secret-value dialog from `sudo.request` / `secret.request`; values are masked and never persisted (`components/prompt-overlays.tsx:75-300`). ui: `ui.kit.dialog`; missing G11 The dialog appears only when the host sends a `sudo` request, which the session host does not do yet. **Note for whoever ports the sudo request:** the dialog leaves out upstream’s sentence “Hermes keeps it in memory and passes it to sudo, not to the model, for this command and any later sudo command in this session. The command output still goes to the model.” Put it back in `view_dock.blood` once the host does exactly that.
- [x] DSK-089 Server-to-client requests are answered by request id from the right window: `approval`, `clarify`, `sudo`, `secret`, `terminal.read`, `preview.*`, `window.read`, `theme.*`, `tour`, `device.*`, `plugin.request`, `setup_beat`, `vault.*`, `display.install.sudo` (contract `x-server-requests`; `.../gateway-event/server-requests.ts:117-130,312,931`). A client without a feature must not answer for it. ui: per feature
- [x] DSK-090 A prompt in a background session is announced (dot, notification) without stealing focus (`AGENTS.md` "Respect the person using it"; `src/store/native-notifications.ts:300-600`). ui: `badge`; OS notification missing G7 A dot in the list, and a notification of the desktop (`notify-send`) for a question or an end in a chat nobody looks at; the window never comes to the front for it (`aids_tests`, with a stand-in for the program).

### Tier 1: model picker

- [x] DSK-100 Catalog from `model.options` / `GET /api/model/options` with `refresh`, `explicit_only`, session and profile (`src/lib/model-options.ts:236-345`, `src/api/models.ts:50-80`). ui: none No profile is named: this window cannot choose one (DSK-216), so the gateway's own applies.
- [x] DSK-101 Picker grouped by provider with search and filters; opened by `mod+shift+m` (`app/shell/model-menu-panel.tsx`, `app/shell/model-picker/`, `components/model-picker.tsx`). ui: `popover`/`dialog`, `text_field`, `v.list`
- [x] DSK-102 In-chat switch uses `config.set {key:'model'}` with ` --session` when it must not change the profile default (`app/session/hooks/use-model-controls.ts:800-830`). ui: none The canonical host wants `session.mutate {operation: model}` for an open session; a new chat's default goes through `config.set`.
- [x] DSK-103 When the reply has `confirm_required`, show `confirm_message` and resend with `confirm_expensive_model: true` (`src/lib/guarded-model-switch.ts:4-60`). ui: `ui.kit.dialog`
- [x] DSK-104 Reasoning effort and fast mode per model, stored as presets and applied with `config.set` `reasoning`/`fast`, never without a session (`src/store/model-presets.ts:30,100-195`). ui: `segments`, `switch` Presets persist in `hermes.desktop.model-presets`; effort goes through `session.mutate`, speed through `config.set service_tier` (the key this host serves), offered where the catalog says a model has a fast mode.
- [x] DSK-105 Favourites and visible models persist in `hermes.desktop.favorite-models`, `visible-models`, `known-models` (`src/store/favorite-models.ts:8`, `model-visibility.ts:7-13`). ui: `checkbox`, `dialog` Model families (`-fast`, `-900k`) are not folded into one row.
- [x] DSK-106 Composer model choice persists (`hermes.desktop.composer.{model,provider,model-source,local-pick-settled}`) and does not leak across profiles (`src/store/composer-scope.ts:13-16`). ui: none

### Tier 1: settings needed to run, and first run

- [x] DSK-110 Settings shell: search, page list, sub-pages, route `?tab=&page=` (`app/settings/index.tsx:291-700`, `redesign-navigation.ts`). ui: two-column layout, `tabs`, `text_field` Thirty-four pages, a search over them, and tabs within Scheduled jobs and Maintenance; twenty-three of them were read from the running program (`host_tests`). The pages fit half a screen, where their list opens in their place (`narrow_tests`). `/settings?tab=&page=` opens one (`routes_tests`).
- [x] DSK-111 First run: detect no usable provider with `setup.status`/`setup.runtime_check`, then provider choice (`src/store/onboarding.ts:279,642`, `components/onboarding/providers.tsx`). ui: cards, `button`
- [x] DSK-112 Provider OAuth flows: PKCE (paste code), device code (poll), external CLI, with copy-code and cancel; `/api/providers/oauth*` (`src/store/onboarding.ts:88-120`, `src/api/config.ts:339-460`). ui: `dialog`, `text_field`, `spinner`; open-URL missing on Linux G7 Settings → Accounts shows who is signed in, starts a sign-in, opens its page, shows the code to copy or takes the one pasted, follows it on any page, cancels it, names the command of a provider’s own program and disconnects after a question (`hub_accounts_tests`, scripted answers; no real provider was asked). The Nous card is left out.
- [x] DSK-113 API keys: list, set, delete, reveal via `GET/PUT/DELETE /api/env`, `POST /api/env/reveal`; validate with `/api/providers/validate` (`src/api/config.ts:228-285`). ui: list, `button`; missing G11 A provider’s key is set on the Providers page (`model.save_key`), where "Test key" asks `/api/providers/validate` about it before it is saved (`settings_tests` "a key can be tried before it is saved"). Settings → Tools & Keys lists the other variables as tools, settings and custom ones, and sets, replaces, reveals and removes them; custom names can be added (`env_tests`; set, reveal and remove also against the running program, `host_tests`). The tokens of messaging channels are left to the Messaging page.
- [x] DSK-114 Custom OpenAI-compatible endpoints: add, validate, activate, delete (`src/api/config.ts:289-335`, `app/settings/custom-endpoints-settings.tsx`). ui: `text_field`, `select` Settings → Custom endpoints: list, add, edit (the key stays when it is not typed again), test with the models found and the route served, use for new chats, delete after a question (`hub_pages_tests` "a custom endpoint is tried, saved without showing its key, used and deleted", against the dashboard’s real answers).
- [x] DSK-115 After connecting a provider, pick the default model and persist with `POST /api/model/set`; recommended default from `/api/model/recommended-default` (`src/store/onboarding.ts:463-475,696`, `src/api/models.ts:96-150`). Then `reload.env` (`onboarding.ts:617`). ui: `select` After the first key the window asks `/api/model/recommended-default`, saves that model as the default (`config.set`, which keeps it for new chats) and leaves the list open for another choice; `reload.env` is sent as upstream sends it, this host has no handler for it and reads the keys itself (`settings_tests` "the first run asks for a key, says when it is wrong, and goes on to the models").
- [x] DSK-116 Schema-driven config editor: `GET /api/config/schema`, `/api/config`, `/api/config/defaults`, `PUT /api/config`, config issues from `/api/config/issues`; writes only keys the page owns (`src/api/config.ts:139-220`, `app/settings/config-settings.tsx`, `config-owned-writes.ts`). ui: `switch`, `select`, `slider`, `text_field` Settings → Agent settings shows `config.yaml` by upstream’s topics with its labels, as the host’s schema types them: switches, choices, numbers, lists; it sends only the key that changed, sets one back to its default, leaves locked keys alone and shows what the host finds wrong with the file (`hub_more_tests`, scripted answers for the schema).
- [x] DSK-117 Gateway connection settings: local or remote URL with token or sign-in, test before apply, apply re-homes (`app/settings/gateway-settings.tsx`, `electron/connection-config*.ts`). Stored in `connection.json` / `connections.json`, secrets encrypted. ui: `segments`, `text_field`; missing G7 (credential store on Linux), G11 The list of the whole installation (`gateway-connections.json`), this computer first; each is tried before the window turns to it, and the one an earlier window kept is taken over. A token, a sign-in in the browser, or `ssh://user@host` adds one; what does not answer is not kept. Tokens lie in a file only their owner may read, as Linux has no store every desktop has (`enroll_tests`, `gateway_tests`).
- [x] DSK-118 Language choice; English plus 8 locales, right-to-left for Arabic (`src/i18n/languages.ts`, `src/i18n/runtime.ts`). ui: `select`; UNKNOWN whether `ui` mirrors layout for RTL (`v.rtl` exists, `ui/view.blood`) Nine languages, chosen in Settings → Appearance and kept by the host; no page, menu or dialog leaves a text in English that has a German word, and pages are found by their name in the language (`words_tests`). Arabic mirrors the window, seen in the running program. Arabic letters are joined by the window itself, as `ui` does that only within one font, and Latin words and numbers inside an Arabic text are put the right way round, as the Linux shell gives a whole text one direction (`arabic_tests`; seen in pictures of the built window). In a paragraph of a chat the lines are broken before the words are turned, so a Latin phrase goes on in the next line; in the short texts of the pages `ui` breaks the lines itself, and there its later words come first. Japanese, Korean, Chinese, Thai and some Indian scripts are drawn in a font of the computer that has them (`lettering_tests`). Emoji outside the one fallback font of `ui` show as boxes: it draws one colour only, and the emoji fonts of Linux are coloured pictures.

### Tier 2

- [x] DSK-200 Split-pane tree: drag tabs, split zones, presets, persisted layout (`src/components/pane-shell/tree/store.ts`, `layoutTree.v1`) Chats stand side by side, under each other and as tabs in a tree that is kept (`layoutTree.v1`): a chat is dragged from the list or by its tab to a side of a zone or among its tabs, the lines between zones are pulled, and the sidebar changes sides (`tiles_tests`). A window without room for all shows the one in front, with the others as tabs. Layouts are picked from little pictures (sidebar left or right, terminal deck, columns, rows, grid, priority) or saved under a name, without the chats in them (`layoutPresets.v1`); a zone folds to its strip; several tabs are chosen with `Ctrl` or `Shift` and moved as one, and a tab has a menu (`layouts_tests`). Terminal, review and files have their own places here, not zones of the tree, so upstream's "Default", "Basic", "Focus" and "Quad", which differ in where those stand, are not offered.
- [x] DSK-201 Session tiles: several chats side by side (`app/chat/session-tile.tsx`) “Open beside” in a chat’s menu shows it next to the one in front, and dragging puts it anywhere (DSK-200). It is followed there, says when it needs an answer, and a click goes there without moving either (`tiles_tests`). A chat gets no less than 320 by 220 points.
- [x] DSK-202 Command palette `mod+k`/`mod+p` with navigation, settings, themes, sessions (`app/command-palette/`)
- [x] DSK-203 All shortcuts in 2.3, rebinding UI and `hermes.desktop.keybinds` (`src/lib/keybinds/`) Rebinding, unbinding, reset, clash note and the stored overrides are done, reasoning level up and down, the pages, back and forward (`trail_tests`), closing and reopening a tab and the side of the sidebar (`tiles_tests`) among them (`keys_tests`); here `mod` is Ctrl, and a shifted sign is recorded as the sign typed (`?`, not `shift+/`). Stepping through profiles, all profiles or one, a new profile, opening a folder as a project, a new worktree, dictation, a voice conversation, the command center and the terminal and files have theirs too (`hops_tests`, `dictate_tests`). Left out with the features themselves, so that no shortcut does nothing: browser tabs (DSK-303), HUD and quick entry (DSK-308), and upstream's simple mode, status bar and one key per profile slot, which the keys of the chat slots already have.
- [x] DSK-204 Find in page `mod+f`, next/previous (`src/store/find-in-page.ts`, `electron/find-in-page.ts`) Steps from one matching message to the next and marks it; the words themselves are not highlighted, and `Ctrl+F` is the key (no `cmd` on this platform).
- [x] DSK-205 Status bar: context usage breakdown (`session.context_breakdown`), system resources, logs (`app/shell/`) The context label opens what fills the context by part, with the files read along, and compresses it; Maintenance has processor, memory and disk of the host, and its logs (`hub_rooms_tests`).
- [x] DSK-206 Themes: presets, user themes, backend skins (`skin.changed`), light/dark/system, accent, fonts, zoom, translucency (`src/themes/`) The fourteen built-in themes, light and dark, `/skin`, backend skins (converted as upstream converts them, taken on `skin.changed`, listed from `gateway.ready`) and UI scale with `Ctrl` `+`, `-`, `0` are done and kept (`themes_tests`); the scale itself is applied by the window, which no test opens, and stops at 160%. Mode Auto follows the desktop (`gsettings`, `defaults`, `reg`; asked every 5 s while chosen), is the default and is kept (`system_mode_tests`; no test opens a window, so the probe of a real desktop is not run). Themes of VS Code are installed from its Marketplace or a file, kept and removed (`user_themes_tests`, with a stand-in for the Marketplace). The font of the chat is `desktop.font_family` (`own_tests`); it changes what is said in a chat, not the rest of the window. Seven of upstream's accents are there and kept; they are moved until they can be read, by a simpler way than upstream's OKLCH (`themes_tests`). A colour of one's own is typed as accent and kept as upstream keeps it (`custom:#rrggbb`, `themes_tests`), and the terminal takes the colours an installed theme has for it (`user_themes_tests`). Translucency is not offered: upstream hides it on Linux too, and its custom CSS has nothing to apply to in a window that is no web page.
- [x] DSK-207 Right sidebar file tree with preview and open in editor (`app/right-sidebar/files/`) Settings → Files shows the folder of the open chat: folders fold out where they stand, a file shows its text in colour, is edited there (up to 64 KB, and only while nobody else changed it) and is added to the chat; the tree is read again when a turn ends (`hub_files_tests`, against real files and the dashboard’s own answers). It is a page and not a pane beside the chat.
- [x] DSK-208 Terminal tabs, persistent, local PTY and remote `/api/host-terminal`; agent can read them (`app/right-sidebar/terminal/`; `ui.terminal` covers the pane) `Ctrl`+`` ` `` opens a terminal under the chat: the user's shell in the chat's folder, in tabs, with colours, selection, find, paste check and resize from `ui.terminal`; a click gives it the keys (`terminal_tests` runs a real shell). At a gateway elsewhere the shell runs there (`/api/host-terminal`), is taken up again after a lost connection, and ends with its tab. Tabs come back after a restart: one of this computer with what it had printed and a new shell, one elsewhere with the same shell. The agent reads the one in front (`terminal.read`). `far_tests`; its live test ran against a real `hermes serve`. A shell of this computer comes back in the folder it was in only when it tells its folder (OSC 7).
- [x] DSK-209 Git review pane: changed files, diff, stage, commit, PR links (`app/right-sidebar/review/`, `electron/git-review-ops.ts`) Settings → Review (`Ctrl+G`) shows the folder of the open chat: what is not committed, the branch against its trunk, or everything since the last turn began, each file with its diff; it stages, unstages and reverts one file or all after a question, commits, pushes, makes the pull request and copies its link, or gives all of that to the agent (`hub_review_tests`, against a real repository and the dashboard’s own answers; the pull request against scripted ones). It is a page and not a pane beside the chat, lists files without folders, and does not draft the commit message.
- [x] DSK-210 Projects and worktrees: `projects.*`, create worktree, default directory (`src/store/projects.ts`, `electron/git-worktree-ops.ts`) Settings → Projects makes, changes, archives, restores and deletes projects, changes their folders one by one, makes one current, starts a chat in the folder, and makes, lists and removes worktrees of its repository (`hub_rooms_tests`). The default folder is Agent settings → Workspace.
- [x] DSK-211 Skills tab: list, toggle, view, edit, lock, hub browse/install/update (`/api/skills*`) Settings → Skills reads `/api/skills`: by category, with a search box, a switch for each, lock against the agent’s edits, and the instructions to read (`skills_tests`, against the scripted host). Listing, switching, locking and reading were run against the running program (`host_tests`). Settings → Skill hub shows the featured and official skills, searches every source, reads a skill with its scan before it is there, installs, updates and uninstalls through the host’s program with its output to read, says why the scan refused one, and edits and archives the skills of one’s own (`hub_skills_tests`, three cases against the dashboard’s real answers).
- [x] DSK-212 Toolsets tab: enable, provider and model per toolset, post-setup (`/api/tools/toolsets*`) Settings → Toolsets switches groups of tools on and off and shows for each who does its work, to use it, give it its key, sign in, install what it needs or pick a model (`hub_more_tests` “toolsets are switched, and show who does their work”). Providers that run on an account with Nous Research are left out.
- [x] DSK-213 MCP servers: add, import, test, auth, enable, logs, cost (`/api/mcp/servers*`, `mcp.servers.*`) Settings → MCP servers adds an address (with bearer token or OAuth) or a program with arguments and environment, turns servers on and off, shows their filters, signs out and removes (`hub_pages_tests` "MCP servers are added as an address or a program, switched off and removed"). Servers are also imported from another program’s JSON, tested, signed in to in the browser, and limited to the tools that are chosen (`hub_more_tests`). A tested server says roughly how many tokens its tools add to each call and how often they were used in 30 days, and its details end with what it wrote, read again every two seconds (`hub_more_tests`).
- [x] DSK-214 Connectors directory and accounts (`connectors.*`) Settings → Connectors shows the apps of the host and the accounts in them, connects one in the browser and follows that to its end, connects an expired one again, and renames and removes accounts (`hub_connectors_tests`, with a scripted host). `hermes://capabilities?tab=connectors` leads there (`routes_tests`).
- [x] DSK-215 Plugins: install with review, update, uninstall, settings pages (`plugins.manage`, `app/capabilities/plugins/`) Settings → Plugins lists what is installed, switches it on and off, sets it up in the types it declares, updates it (and asks again when the new version wants more), uninstalls after a question, and installs from Git after showing the commit and what it asks for (`hub_plugins_tests`: two cases with answers in the host’s shapes, one with the host’s own methods and a local Git source). The catalog has no list on this host, so a plugin is named by its repository.
- [x] DSK-216 Profiles/agents: create, rename, delete, instructions (SOUL), per-agent tools and skills (`/api/profiles*`, `app/agent-settings/`) Settings → Profiles creates (blank or cloned, with instructions), renames, describes, makes the default, edits SOUL.md, copies the setup command and deletes after a question (`hub_pages_tests` "a profile is made, made the default, given instructions, renamed and deleted"). Settings → Profiles creates (blank or cloned, with instructions), renames, describes, makes the default, edits SOUL.md, copies the setup command and deletes after a question, and switches the tools and skills of each agent alone (`hub_pages_tests` "a profile is made, made the default, given instructions, renamed and deleted").
- [x] DSK-217 Cron and routines: create from blueprint, pause, resume, trigger, stop, runs, delivery targets, held deletes (`app/cron/`, `app/routines/`) Settings → Scheduled jobs lists the jobs of every profile, makes them by hand or from a blueprint, edits, pauses, resumes, triggers, stops, shows the last runs and offers the delivery targets. Delete holds the job, paused and hidden, until the page is left; Undo brings it back as it was, and the next start finishes what a closed window was holding (`hub_tests`, two cases against the dashboard’s real answers).
- [x] DSK-218 Webhooks: list, enable, add, delete (`app/webhooks/`) Settings → Webhooks: turn the receiver on, add with events, skills, prompt, target and signature, the secret shown once with a copy button, switch off and on, delete after a question, and the restart that is left to do (`hub_tests` "webhooks are turned on, made with a secret shown once, switched off and deleted after a question", against the dashboard’s real answers).
- [x] DSK-219 Messaging platforms: configure, allowlists, Telegram QR, pairing approve/revoke, relay (`app/messaging/`) Settings → Messaging sets up every service of the host with its fields and allowlist, turns it on and off, says that a restart is left to do, and approves and revokes people (`hub_pages_tests` "a chat service is set up and turned off, and people are let in and sent away"). WhatsApp is linked by a code on the screen (`hub_rooms_tests`; the code itself against upstream’s `qrcode` library, `qr_tests`). Telegram by QR and the relay are left out: both run on services of Nous Research (D11); a bot of one’s own is set up with its token.
- [x] DSK-220 Library of produced files: browse, search text, preview, versions, image compare, zip, delimited files (`app/library/`, `app/artifacts/`) Settings → Library lists the pictures, files and links of the chats, newest first, found by the same rules as upstream; it shows pictures and text, saves, copies, opens links, goes to the chat, and finds by name or chat (`hub_library_tests`). Search looks into the text of up to 200 files, and comma and tab separated files are shown as columns. Several files are picked and saved as one ZIP, and what could not be read is named. Two pictures stand side by side, without upstream’s shared zoom. A file shows its saved versions and what restoring one changes, saves a copy of one and goes back to it after a question (`hub_library_tests`, `narrow_tests`; the versions also against the running program, `host_tests`). The page opens with what it knew and reads only the chats that went on. **Note:** the host knows the versions of a chat only once that chat was opened since its start (`not_found`); the page then says so.
- [x] DSK-221 Command center: doctor, security audit, backup, debug share, logs, memory reset, curator, usage (`app/command-center/`) Settings → Maintenance runs doctor, backup and prompt size and follows their output, pauses, resumes and runs the skill curator, shows the logs by file, level and word, and the usage of 30 days; memory is reset on the Memory page (`hub_pages_tests` "maintenance runs a check and follows what it prints, shows logs and usage, and pauses the curator"). The security audit runs from there too. “Debug share” asks the host what it would make public, shows all of it, and only then has a button that sends it, with a question of its own. The yes names the report that was read (`report_id`); when the host answers 409 the new text is shown and asked about again, and a host that names no id gets no yes (`hub_pages_tests`, scripted answers and the host's own, with a stand-in for the public page).
- [x] DSK-222 Memory providers and pending-memory approvals (`/api/memory*`, `components/memory/`) Settings → Memory shows the active provider and goes back to the built-in memory, shows the size of MEMORY.md and USER.md and deletes them after a question, and lists the waiting changes with before and after, to approve or discard one or all (`hub_pages_tests` "waiting memory changes are approved and discarded, and the notes are deleted after a question"). A provider shows what it needs and asks for, is installed, filled in and used (`hub_more_tests` “a memory provider is set up with the fields it asks for”).
- [x] DSK-223 Delegation and model routes, MoA, auxiliary models, fallbacks (`app/settings/delegation/`, `model-settings*.tsx`) Settings → Auxiliary models gives each helper task a provider, model and effort of its own and sets one or all back to the main model (`hub_pages_tests` "a helper task gets a model of its own and goes back to the main one"). Delegation and the fallback models are under Agent settings → Models, and the presets of the Mixture of Agents under Auxiliary models: made, changed, switched, used by `/moa`, deleted after a question (`hub_more_tests`). The host has the default delegation backend only, so routes by model or profile are not offered.
- [x] DSK-224 Native notifications with actions and sounds, notification settings (`electron/notification-*.ts`, `src/store/native-notifications.ts`) `notify-send` tells of a question, an end, a failed turn and work that is done, in a chat nobody looks at; a command that waits has Approve and Reject on it, and a click opens its chat (an old `notify-send` shows it without buttons). Settings → Notifications has one switch for all and one for each kind, and the fourteen sounds at the end of a turn with how loud they are, played by the player of the computer; kept under upstream's keys (`bell_tests`, `aids_tests`, with stand-ins for the programs). Upstream's kinds for credits and plugins have no news here.
- [ ] DSK-225 Window state, multiple windows, application menu, context menu, spellcheck (`electron/window-*.ts`) A chat opens in a window of its own, from its menu or with Ctrl+Shift+N, text boxes have a menu with cut, copy, paste and select all (`aids_tests`, `tiles_tests`), and the window opens with the size it had, never larger than the screen (`extent_tests`). **Open:** its place and whether it filled the screen, which `ui` does not tell on Linux, an application menu and a spell checker, which `ui` does not have.
- [ ] DSK-226 Deep links and drag-and-drop of files onto chats **Open:** links work as an argument of the program and in replies (`routes_tests`). Registering `hermes://` with the system needs an installed bundle, and `ui` has no file drop (G6).
- [ ] DSK-227 Translations for all UI text (`src/i18n/`) `words_data.blood` holds upstream's words for the window's fixed texts in eight languages, and for texts with a number or a name in them, with the plural forms of each language (`words_tests`). **Open:** texts upstream words differently stay English.
- [x] DSK-228 Remaining settings pages in 2.3 (appearance, chat, workspace, safety, sessions, notifications, keyboard) Notifications have a page of their own (DSK-224); the folder new chats of this computer start in (`own_tests`), archived sessions (`hub_archived_tests`) and the display choices of Appearance (`shows_tests`: density of the list, tool calls simple or technical, thoughts collapsed, last chat reopened) are there; chat, workspace, safety and browser are topics of Agent settings (`hub_more_tests`), shortcuts have a page (`keys_tests`). A screenshot is attached from the attach dialog, taken with a program of this computer (`aids_tests`). The settings of the HUD belong to DSK-308.

### Tier 3

- [ ] DSK-300 Bot Mode roster, bot chats, group rooms, peers, bot screens over `/api/display/ws` (`src/plugins/hermes-bots/`, `groups.*`, `bot_relay.*`, `display.*`) The list of bots, the one chat of each, and groups of two to six with questions, stop, going on, other members and the end (`bots_tests`, with a scripted host). A bot’s screen is started and watched as a picture taken every four seconds, with who is in control (`watched_tests`). Where the host gives a ticket, the window shows the live picture of `/api/display/ws` instead (RFC 6143 in `glass.blood`: raw, copied and hextile areas, a screen that changes its size), and the person takes the screen over with mouse and keyboard and hands it back; after three failed tries the picture of every four seconds stays (`glass_tests`, `watched_tests`, with a scripted screen). Run once by hand against the real gateway with Xvnc and Xfce in one box: started, watched live, taken over, a dialog there closed by a click, handed back. **Open:** bots on other machines.
- [x] DSK-301 Kanban board (`src/plugins/kanban/`) Settings → Kanban shows a board by column over the host’s own routes: cards are made, changed, moved, commented, stopped, fleshed out and deleted, with their text, links, comments, runs and log; boards are made, chosen and removed; who plans and who does is set; the board reads itself again every five seconds (`hub_rooms_tests`, scripted answers). Where the window has room the columns stand next to each other and cards are dragged between them (`hub_board_tests`). Several cards are moved at once, files are attached, saved and removed, and a board is exported and imported (`hub_rooms_tests`; the form with the file is checked byte by byte, not against the host's own reader).
- [ ] DSK-302 Dictation and speech (`/api/audio/transcribe`, `tts`), voice conversation, live voice engines, wake word (`src/lib/voice-*`, `wake.*`) Dictation records with a program of this computer (`arecord`, `ffmpeg`), has the host write it down and puts it at the caret of the chat it was said in; a reply is read aloud through the host and a player of this computer, at a press or always at the end of a turn (`dictate_tests`, with stand-ins for recorder and player; no real microphone was tried). A conversation by voice listens until the speaker is quiet, sends what was said, reads the answer and listens again; it ends at the word “stop”, by its button or with the chat, and a question of the chat is answered by hand (`converse_tests`). **Open:** the live voice engines and the wake word, which are left out for now, talking over an answer (a button stops it instead), and a run with a real microphone.
- [ ] DSK-303 In-app browser tabs, agent driving (`preview.act/read/tab`), annotate, console, sign-in handling, guest isolation (`app/chat/right-rail/`, `electron/preview-*`) (open: void, an in-app browser needs a web engine, and the window has none (D10); links open in the browser of the system, which the agent drives with its own browser tools. So this window says to the host that it has no panes, and `preview.tab`, `preview.read`, `preview.act` and the login button `vault.preview.fill` are for windows that have them; one that comes anyway is refused (`events_tests`)) <!-- void: no web engine in the window (decision D10) -->
- [x] DSK-304 Password vault (`vault.*`) Settings → Passwords & Logins keeps logins, cards and addresses, changes them without showing what is saved (an empty secret stays), deletes after a question, and turns, unlocks and locks password managers (`hub_rooms_tests`).
- [x] DSK-305 SSH remote backend with tunnel and remote lifecycle (`electron/ssh*`, `remote-*`) Settings → Gateway takes `ssh://user@host` or `ssh user@host`. The machine gets a server of its own, or its running one is used again with its token; the way to it is a tunnel that ends with the window, a changed host key, a wanted password and an update on the other side each end the attempt with a reason, and nothing is left behind (`packages/gateways/ssh_tests`, against a stand-in for `ssh` and a real server; the window’s side in `enroll_tests`). Hermes on that machine is updated from Settings → Maintenance like one of this computer. No real other machine was tried.
- [ ] DSK-306 Hermes Cloud sign-in, machines, presence (`src/lib/cloud-*`, `electron/cloud-*`) (open: void, these are machines rented from Nous Research, reached with its own registered sign-in (D11, D12); a gateway on any other machine is added by address, browser sign-in or SSH, see DSK-005 and DSK-305) <!-- void: needs the cloud and the registered sign-in of Nous Research (decisions D11, D12) -->
- [x] DSK-307 Device tools for remote agents with consent (`electron/user-device/`) A gateway on another computer may use this one when the switch in Settings → Safety says so: off at first, and no host can move it. With “Ask” a card shows the one line and the whole text of each step, hidden letters written out, and the yes holds for this step or this chat, on this connection only. Scripts run in the home without the window’s keys and tokens, keep the last 1 MiB, and end at their time limit, when the host cancels, the line breaks, the switch goes off or the window closes (`device_tests`, `hands_tests`, with a scripted host and real scripts). A command in the background is looked at by its folder without a further yes, and ends with the switch. Run by hand against the real gateway, two homes in one box and a second name for 127.0.0.1, so not across a real network: off, asked, allowed once in the home of the person, refused, nothing of the window’s surroundings in the script. Section 10 has the details. Not offered: `computer_use`.
- [ ] DSK-308 HUD overlay, quick-entry window, wake indicator, global hotkeys, screenshot capture (`app/hud/`, `app/quick-entry/`) A screenshot is attached from the attach dialog. **Open:** the HUD, quick entry and the wake indicator need windows over others and keys that work everywhere; `ui` has neither under X11, and only the first under Wayland.
- [ ] DSK-309 Tray, minimize to tray, keep awake Settings → Appearance keeps the computer awake while an agent works, or always (`aids_tests`, with a stand-in for `systemd-inhibit`). **Open:** the tray, which `ui` does not have (G7).
- [ ] DSK-310 Pets: gallery, generate, hatch, overlay (`pet.*`) The gallery, a new pet drafted, picked, named and hatched, and the pet in the corner of the window (`pets_tests`, with a scripted host). **Open:** a pet outside the window.
- [x] DSK-311 Starmap (`app/starmap/`), inbox, session import The Inbox and “Continue from another app” are there (`hub_rooms_tests`). The Starmap is Settings → Memory graph and `/journey` (`hub_journey_tests`, against the dashboard's own routes): time from the middle to the rim, a direction for each category, lines between what belongs together; a star or its row opens, changes and removes it. Places are computed once instead of by a running simulation. Play runs through the time in 15 s at upstream's pace, and dragging goes to a day. Map codes are upstream's own format, read and written in both directions (`star_code_tests`, with a code made by upstream's `share-code.ts`); a map from somebody else is only looked at.
- [ ] DSK-312 Billing, subscription, usage charges (`billing.*`, `subscription.*`) (open: void, it shows and pays what a Nous account uses (D11); what the models cost is in Settings → Maintenance → Usage) <!-- void: billing of Nous Research (decision D11) -->
- [ ] DSK-313 Free tier, discovery splashes, tips, tours (open: void, the free tier and the screens that offer it belong to Nous Research (D12)) <!-- void: offers of Nous Research (decision D12) -->
- [ ] DSK-314 Updates, version history, uninstall (`electron/updater/`) Settings → Maintenance says which version runs and whether there is a newer one, installs it with the host’s own updater, shows what that prints and can stop it (`hub_pages_tests`). **Open:** the list of earlier versions, which the host does not give, and uninstalling, which is `hermes uninstall`.
- [ ] DSK-315 Webapp (browser host of the same UI), `webapp-access` server control **Open:** applies as a page served by `hermes.server`, which has only the API today; it belongs to that package, not to this window.
- [ ] DSK-316 Plugin SDK for third-party desktop plugins (`src/sdk/`, `src/contrib/`) (open: void, such a plugin is JavaScript that draws into a web page; this window is drawn by Blood, without a web engine (D10). Plugins of the agent itself work and have their page in Settings) <!-- void: desktop plugins are web pages in JavaScript, and the window has no web engine (decision D10) -->

## 4. Wire and file formats

**JSON-RPC over WebSocket** (`/api/ws`).
- Request `{"jsonrpc":"2.0","id":…,"method":…,"params":…}` (`shared/src/json-rpc-channel.ts:610`).
- Notification `method: "event"`, `params` = `{type, session_id?, seq?, payload, replay_epoch?, authority_epoch?, execution_generation?, admission_id?}` (`shared/src/gateway-events.ts`, `json-rpc-channel.ts:842`).
- Server-to-client request: a frame with a string `id` and a `method` other than `event`; the client answers `{jsonrpc,id,result|error}`, and `-32601` if it cannot (`json-rpc-channel.ts:74-75,626-724`).
- Once per connection the client calls `client.capabilities {server_requests: true}`; without it the backend fails every clarify and approval at once (`json-rpc-channel.ts:900-912`).
- Method, event and server-request shapes: `shared/src/gateway-contract.openrpc.json` (278 methods, 86 notifications, 22 server requests; 70 methods marked canonical). Desktop source names 207 of the methods literally; 228 distinct `/api/` path templates appear.

**Canonical local gateway**: subprotocols `hermes-gateway-v1` and `hermes-gateway-ticket.<ticket>` (`src/api/canonical-protocol.ts:9-24`). Control socket `gateway.sock` (or `gateway.sock.path`) under the profile home, one JSON line in, one out, protocol 1 (`electron/local-gateway-attach.ts:128`, `shared/src/node/control-socket.vectors.json`).

**REST from the renderer** goes through one bridge call `api({path, method, body, upload, timeoutMs, profile})` → Electron `hermes:api` (`src/global.d.ts:1973`, `electron/preload.ts:448`, `electron/main.ts:14692`). In Blood there is no process boundary; only the request and auth rules remain.

**Connection files** (`userData`): `connection.json` = `{mode: local|remote|cloud|ssh, remote: {…}, profiles: {…}}`, written atomically with owner-only permissions (`electron/connection-config-file.ts:13-74`); `connections.json` = registry version 2 `{version, primary, launchMode, lastUsed, connections[], quarantined?, disconnectedCloudMachines?}`, entry fields at `electron/connection-registry.ts:62-205`. Tokens are encrypted envelopes.

**Deep links**: `hermes://<kind>/<name>?…` with kinds `launch`, `blueprint`, `plugin`, `skill`, MCP install (`src/lib/deeplink-routes.ts`, `src/lib/mcp-deeplink.ts`).

**Renderer storage**: `localStorage` JSON under the keys named in 2.3; some are mirrored through `/api/ui-preferences` (`src/lib/ui-preferences/`). A profile-keyed family must be handled on profile rename and delete (`AGENTS.md:54-60`).

## 5. Interfaces

This area calls:
- **Agent gateway** (JSON-RPC): sessions, prompts, approvals, config, model, completion, projects, groups, pets, vault, billing, voice. Names per feature in 2.3.
- **Web/REST server**: route families `/api/{sessions,profiles,config,env,providers,model,skills,tools,mcp,cron,messaging,pairing,webhooks,memory,local-models,ops,logs,status,audio,fs,git,files,media}` among others.
- **CLI**: `hermes gateway ensure --json`, `hermes --profile P gateway restart`, `hermes serve` (`electron/local-gateway.ts:129,277`, `electron/remote-lifecycle.ts:1165-1184`).
- **Remote hosts**: `ssh` subprocess (`electron/ssh-connection.ts`).

Other areas call into this one only through events, server requests (answered by the client: `approval`, `clarify`, `sudo`, `secret`, `terminal.read`, `preview.*`, `window.read`, `theme.*`, `tour`, `device.*`, `plugin.request`, `setup_beat`, `vault.*`, `display.install.sudo`) and `hermes://` links. UNKNOWN: whether a CLI `hermes desktop` command launches this app and with what arguments (not searched outside `apps/`).

## 6. Outside dependencies

| Upstream | Used for | Blood replacement |
|---|---|---|
| electron | windows, menus, tray, dialogs, notifications, shortcuts | `ui`, `ui.app`, `ui.desktop`; GAP G7 (tray, app menu, deep links; Linux dialogs and notifications): needs a new host layer |
| react, radix-ui, tailwindcss, cmdk, class-variance-authority, lucide/tabler/codicons | UI and icons | `ui`, `ui.kit`; icons: `v.icon` plus `pkg/svg` |
| react-router, nanostores, @tanstack/react-query | routing, state, caching | plain Blood state and messages |
| @assistant-ui/*, streamdown, remend, use-stick-to-bottom | chat thread, streaming markdown | `md.EventStream` plus own widgets; GAP G1, G2, G3 |
| katex, remark-math | math | `pkg/math/tex`; GAP G8 (ui adapter) |
| mermaid (embed) | diagrams | `pkg/mermaid`; GAP G8 |
| @pierre/highlights, @lezer, shiki highlighter | code colouring | `pkg/syntax` (13 languages) |
| @codemirror/* | file editor | `v.editor` + `pkg/syntax`; GAP: highlighting inside the editor, UNKNOWN |
| @xterm/*, node-pty | terminal | `ui.terminal`, `pkg/vt`, `pkg/pty` |
| simple-git, @simple-git/argv-parser | git review, worktrees | `std` process + `git`; `pkg/git` exists (coverage UNKNOWN) |
| @dnd-kit, react-arborist | drag sort, file tree | `v.on_drag`; GAP G9 |
| @tanstack/react-virtual | long lists | `v.list` / `VList` |
| dompurify, hast-util-* | sanitising HTML | not needed without a web engine |
| Chromium guest views | in-app browser, HTML/SVG/artifact previews, YouTube/Spotify embeds | GAP: no web engine in `ui`. Smallest closure: open in the system browser; owner decides |
| @novnc/novnc | bot screen (VNC) | GAP: RFB client, tier 3 |
| qrcode | pairing QR | GAP: small QR encoder |
| frimousse, emojibase-data | emoji picker and `:` completion | GAP: emoji data table |
| js-yaml, yaml, semver, fflate, ignore | parsing, zip | `pkg/yaml`, `pkg/semver`, `pkg/zip`, `pkg/walk` |
| https-proxy-agent, proxy-from-env | proxies | `pkg/http`; proxy support UNKNOWN |
| dbus-native | Linux tray host check | GAP (goes with tray) |
| electron-updater | self-update | dropped |
| get-windows, native capture monitors | active window, screenshots | GAP, tier 3 |
| Web Audio, MediaRecorder, WebRTC | voice | `pkg/audio` is DSP and WAV only; GAP: microphone capture and playback |

## 7. Oracles

Best first:
1. `apps/desktop/e2e/core/*.spec.ts` (with `oracle.ts`, `provider.ts`): end-to-end behaviour against a fake provider. Start with `onboarding-first-chat`, `interactive-prompts`, `interrupted-reply`, `reattach-running-turn`, `reconnect-turn-state`, `local-gateway-attach`, `transcript-integrity`, `switch-back-race`, `reply-painted-once`.
2. `apps/shared/src/json-rpc-gateway-*.test.ts`, `json-rpc-channel*.test.ts`, `reconnect-backoff.test.ts`, `slash*.test.ts`.
3. `apps/shared/src/node/control-socket.vectors.json` (language-neutral vectors), `gateway-contract.openrpc.json`, `slash-exec-verdicts.json`.
4. `src/app/session/hooks/use-message-stream/*.test.tsx` and `use-prompt-actions/*.test.ts`: event sequences with expected transcripts.
5. `src/api/canonical-*.test.ts`: canonical adapter frames.
6. Fixtures: `src/lib/execution-authority.frames.json`, `src/lib/mcp-enabled-cases.json`, `src/lib/desktop-slash-registry.json`.

## 8. Slices

Scopes are upstream scopes. Owned Blood paths are UNDECIDED (no contract yet). Line estimates are judgement, not measurement; treat them as ±50%. They cover the checklist behaviours in compact Blood, with tests extra.

| Slice | Scope | Ids | Needs | Est. Blood lines |
|---|---|---|---|---:|
| S0 | `ui` gaps: rich inline text, selectable text, masked field, chips in editor, horizontal scroll | G1, G2, G4, G5, G11 | owner of `pkg/ui` | 6,000-10,000 |
| S1 | Protocol client: contract types, JSON-RPC, auth, reconnect, replay, canonical adapter | 002-006, 009-014 | gateway contract | 6,000 |
| S2 | Local gateway attach, boot, connection model, window shell and routing | 001, 007-008, 015-016 | S1 | 4,000 |
| S3 | Transcript and markdown widgets | 020-032 | S0, S1 | 10,000 |
| S4 | Composer | 040-054 | S0, S1 | 7,000 |
| S5 | Sessions and sidebar | 060-071 | S1, S2 | 6,000 |
| S6 | Approvals, clarify, secret prompts | 080-090 | S1, S3 | 3,000 |
| S7 | Model picker | 100-106 | S1 | 2,500 |
| S8 | Settings shell, providers, keys, gateway, first run | 110-118 | S1, S2 | 6,500 |
| S9 | Panes, tiles, palette, shortcuts, status bar, themes | 200-206, 225 | S2 | 9,000 |
| S10 | Files, terminal, git review, projects | 207-210 | S9 | 8,000 |
| S11 | Capabilities: skills, toolsets, MCP, connectors, plugins | 211-215 | S8 | 9,000 |
| S12 | Profiles, cron, routines, webhooks, messaging | 216-219 | S8 | 9,000 |
| S13 | Library, command center, memory, delegation, notifications, remaining settings, translations | 220-224, 226-228 | S8 | 9,000 plus locale data |
| S14 | Bot Mode and kanban | 300-301 | S3-S5 | 20,000 |
| S15 | Voice | 302 | audio capture | 8,000 |
| S16 | Preview browser, vault | 303-304 | web-engine decision | UNKNOWN |
| S17 | SSH, cloud, device tools | 305-307 | S2 | 9,000 |
| S18 | HUD, quick entry, tray, pets, starmap, billing, discovery, updates, webapp, plugin SDK | 308-316 | host layer | 15,000+ |

Totals: tier 1 (S0-S8) about 51,000-55,000; tier 2 (S9-S13) about 44,000; tier 3 (S14-S18) 52,000 or more, excluding S16.

## 9. Traps

1. **Two local protocols.** The legacy `tui_gateway` shape and the canonical `hermes-gateway-v1` differ; `src/api/canonical-protocol.ts` rewrites methods, params and results. Porting only one breaks against the other. Canonical exposes a narrower method set (`docs/canonical-gateway-protocol.md:74-80`).
2. **Three session identities**: durable (stored), runtime, and lineage root. Compression and rewind rotate them; translate at the boundary (`AGENTS.md:54-61`).
3. **Unscoped events belong to the turn that started**, not to the focused chat; only `subagent.*` without a session id is dropped. Dropping more swallows live answers (`src/lib/gateway-events.ts:18-70`).
4. **Never resend an unknown `prompt.submit` automatically** (`docs/canonical-gateway-protocol.md:40-48`).
5. **A held Enter must not approve** a job card or a card that appeared under the key (`src/lib/keybinds/approval-keys.ts:29-105`).
6. **Unanswerable server requests must be declined** (`-32601`), and a window without the feature must not answer for another: the first answer wins and latches (`.../gateway-event/server-requests.ts:117-245`).
7. **Guest content opens nothing by itself** (security advisory GHSA-9f4c-93c8-jc8g, `AGENTS.md`).
8. **Closing the app must not kill the gateway** it attached to; cron and messaging live there.
9. **Surface capability is a property of the session** (`source`), never an environment variable on the backend, which may be remote (`AGENTS.md`).
10. **Never steal focus or navigate** because something happened in the background.
11. **Persisted state declares its scope** (global, connection, profile, session, window); a wrong scope leaks one profile's setting into another.
12. `electron/main.ts` is 16,799 lines and holds routing rules that have no module of their own; the files in `electron/` with tests do not cover all of them.
13. Upstream checks `event.keyCode === 229` so that IME composition Enter does not send (`composer/index.tsx:1106`).

## 10. The user's own computer: what the window answers

The agent acts on the computer of the person with `device="user"` on `terminal`, `read_file`, `write_file`, `patch` and
`search_files` (packages/device). Everything goes through the window that shows the chat (packages/rpc/user_device.blood). The
host never starts anything by itself instead: without an answer of the window the call is refused.

**What it says first.** `client.capabilities` with `server_requests: true` and `device`: `device_id` (8 to 64 of `A-Za-z0-9_-`),
`mode` (`ask`, `always`, `off`), `os` (`windows`, `macos`, `linux`), `os_version`, `arch`, `hostname`, `username`, `home`, `shell`,
`shell_available`, `cwd`, `temp_dir` (texts up to 512, `arch` up to 32), and where it has them `hardware {cpu, cores, memory_gb,
gpus}`, `computer_use`, `app_version`, `off_profiles`, `on_profiles`, `connection_id`. Anything else is refused with 4001. With
`mode: "off"` only `device_id` and `connection_id` may stand beside it, and `device: null` takes everything back. Send it again when
the switch is moved: a chat that is running hears of it at once.

**Which chats.** Those of `cli`, `tui`, `gui`, `desktop` and `webapp`, and there the window that opened the chat or wrote in it last.
Chats of a messenger, jobs, rooms and subagents never ask.

| Request | The window answers | Time |
|---|---|---|
| `device.authorize {device_id, tool, summary, detail?, tool_call_id?, background?, dir?}` | `{grant, scope: "once"|"session", expires_in_s?, looks?}`, or `{denied: true, reason?: "off"|text, ended?}`. `summary` is one line (500 characters), `detail` the whole command, text or patch (1,000,000) | 600 s |
| `device.exec {device_id, exec_id, grant, command, login?, timeout_s, stdin?, job_dir?}` | `{output, exit_code, truncated?}` | `timeout_s` + 30 s |
| `device.look {device_id, dir, have, end?}` | as `device.exec` | 40 s |
| `device.cancel {device_id, exec_id}` | `{cancelled}`; the whole family of the script ends | 10 s |
| `device.release {device_id, grant}` | `{released}` | 10 s |

Each carries `session_id` and `profile` as well. An error says why nothing ran, with its code: **4403** the grant is unknown or
ran out (the host asks for a new one, once), **4404** this is another computer than `device_id`, **4500** it could not run.

**What the host counts on.**

1. `command` is a script for a POSIX shell with `stdin` as its input: run it as `bash -c` (`bash -lc` with `login: true`), on
   Windows with Git Bash, and begin in the home. `output` is stdout and stderr in the order they came.
2. After `timeout_s` the app ends the script itself and answers 124 with `[Command timed out after Ns]` at the end.
3. `output` holds at least 1 MiB. Where more came, the end is kept and `truncated` is true. Files come in pieces of 512 KiB as
   base64, so less would break every larger file.
4. A grant `once` ends with `device.release`, and by itself after a while. One for the `session` is kept by the host and not asked
   for again until it runs out (12 h unless `expires_in_s` says otherwise) or the switch is moved.
5. A question a stop closed is over: an answer that comes later is dropped.
6. The scripts keep the shell of a chat in `<temp_dir>/hermes-shell-<16 hex>` (folder, exports), readable for the user alone. The
   app may clear it; the next command makes it anew.
7. No script ever holds a path of the agent's machine, and none asks for a password.
8. A command in the background (`background: true`) runs there in `<temp_dir>/hermes-shell-<16 hex>/jobs/run-*` (output, process
   id, exit code) and goes on between two turns. Every two seconds the host sends a short `device.exec` that reads on, so requests
   come to a window whose chat is idle as well. Do not clear that folder while such a command runs: it is the only record of its end.
9. When the app no longer knows the grant of such a command, it is asked once more: `device.authorize` with the tool
   `process_manage`, the summary `Keep checking on a background command already running on your computer` and no `detail`. That
   question carries `background: true` and the folder as `dir`. A window that is switched off answers it with `reason: "off"`, and
   with `ended: true` when it ended the command of that folder itself as the switch went off.
10. **Looks without a yes** (ours, not upstream's). A window that answers each yes with `looks: true` remembers the folder of a
    command: that of the start (`job_dir`, one for a single yes) and that of the question in 9. The host then gives a single yes
    back right after the start and asks with `device.look`, which carries no script: the window makes it with
    `hermes.terminal.look_there`, after `hermes.terminal.is_job_dir` has passed the folder, and sees with
    `hermes.terminal.read_look` when the command is over. 4403 says that it does not know the folder (any more), -32601 that it
    knows no looks; then, and for every window without `looks: true`, points 8 and 9 hold as they stand.
11. When the switch goes off, such a window ends the commands it remembers. The host tells the agent so (`killed`, source
    `device_off`) in two cases only: the word that it is off came over the connection that last answered for the folder (start,
    look or yes), or the window said `ended: true` in point 9. In every other case the command may go on, and is never called ended.

**Where a background command there differs from upstream.** A refused card, or one nobody answered, is not shown again: the command
is `unwatched`, which says that it may still run; upstream asks every two seconds.
Ending it is called `killed` only when the app answered; upstream says so as well when nothing got there. After two minutes without
a look it is `lost` with the code -1, as upstream, never done. It goes on when Hermes ends, because no window is left to carry the
word; upstream's gateway tries one last time under a grant it still holds. When a chat is closed it goes on and is lost, as upstream.

**What this window does** (`device.blood`, `hands.blood`).

- It offers itself only to a gateway on another computer; one here has the tools of this computer already.
- The switch stands in `device.json` in the folder of the window, one word for each address. “Off” holds at once, the other two
  when they are on the disk. It is read again every second, so an “off” in another window counts here too. A move of it takes
  all grants back.
- A grant belongs to one connection, one chat and this `device_id`. One for a step covers the scripts of that step, one after
  the other: a second beside the first is refused, and so is one after `device.release`, after a minute without use, or ten minutes after the
  yes (the time its scripts ran is not counted). The last is for a host that knows no `device.look`: a look every two seconds never
  lets the grant rest, and a grant is good for any script, so such a host has to ask again with `device.authorize`.
- A command in the background outlives its step, and the card says so. The window remembers its folder (64 at most) for that chat
  and profile: one for a single yes that was given with `background: true`, one for each command under a yes for the chat. A
  `device.look` needs no yes, one at a time for each folder, and the window writes its script. It forgets the folder when a look,
  or the answer to the start, says that the command is over, and all of them when the connection closes; the commands go on then,
  and the host asks once for each.
- “Off” ends the remembered commands first, and a notice says how many. The host hears `ended: true` of a folder only when this
  window ended the command; a question that comes while it is at it waits for the outcome. What the window does not remember goes on.
- The card shows every sign of the text: a row is broken by what its letters measure, also without a font of even width. After the
  answer the keyboard is back in the message.
- The one line on the card comes from the host. What the window can vouch for is the whole text, and that it ran nothing before
  the yes; not that the scripts do what the text says.
- A script gets `PATH`, `HOME`, the language, the temp folder and the like, by a list of names; all else stays behind.
- Ending a script ends its whole family. What a finished script left running by itself goes on, and a window that is
  killed from outside cannot end anything.
