# Spike: the desktop app on Blood's `ui`

Question: can the Electron chat client be rewritten with Blood 0.0.28's `ui`, and can we build, test and
photograph it on a headless Linux server?

## Verdict

**Native `ui`, for a chat-focused client. Not `ui.web`, not yet.**

- Native works today on Linux: a chat window with sessions, markdown, highlighted code, a multiline
  message box, a streaming reply, an approval card and two themes builds, passes tests and renders cleanly,
  offscreen and in a live X11 window.
- `ui.web` compiles the same view model and runs, but letters typed into the message box are lost and text is
  clipped. Both need changes in Blood's browser host, not in our code.
- Native `ui` is not a route to full parity. Everything upstream builds on the web platform (list below) needs
  its own native replacement or gets dropped.
- macOS and Windows were not tested here.

## What was built

A scratch workspace outside this repo, 1,117 lines of Blood including tests and package files:
`checklist` (the shipped example), `chat` (state, `draw`, `on`; no I/O), `desktop` (native window) and
`web` (browser exports). `desktop` and `web` share `chat` unchanged. The agent is fake: a fixed reply arrives
6 bytes every 30 ms.

## Results

Shared 8-core server under heavy load (load average 70 to 130), no GPU. Treat times as upper bounds.

| Check | Result |
|---|---|
| Shipped checklist example: build, 2 tests, offscreen PNG | pass |
| Chat: 5 headless tests | pass, 11 s warm, 35 s for the first (partly refused) run |
| Chat: offscreen PNG, dark, light, typed text with selection, half a reply, whole reply | pass, images inspected |
| Chat: live X11 window under Xvfb, real mouse and key events, Shift+Enter, streaming on the window's own clock | pass, images inspected |
| Chat in Chromium as WebAssembly: draws, clicks, streams | pass, with the defects below |
| Chat in Chromium: typing text | **fail** |

The five tests drive real layout, hit testing, focus and key routing through `ui.Window.headless`: session click
and theme switch; typing, newline, selection, undo and send; approval, streaming and follow-to-end; copying a code
block; markdown parsing including an unclosed fence.

| Measure | Value |
|---|---|
| Native binary | 2,287,408 bytes, plus `libwgpu_native.so` 9,330,952 bytes and system text and window libraries |
| Checklist binary | 1,468,208 bytes |
| WebAssembly module | 1,339,572 bytes, 500,779 gzipped, plus about six JS files and one shader file |
| Build, empty `--db` store | 23 s (other compiler caches may have been warm); the very first build took 43 s |
| Build after an edit | 2 to 22 s |
| WebAssembly build | first attempt 71 s up to a missing linker, then 18 s |
| Blood's work per frame (draw and layout), short chat, streaming | p50 0.5 ms, p95 about 1 ms |
| Present per frame, 2080x1520 on a software GPU | p50 31 ms |
| Draw and layout with 400 older messages, no virtual list | **p50 37 ms, p95 92 ms** |
| Memory, live window on the software GPU | 191 MB resident, 59 MB of it anonymous |
| Idle CPU, live window | 30 ms in 5 s |

`--release` gave the same size and the same frame times as the default build. Frame time on a real GPU is unmeasured.

## Commands

```sh
export BLOOD_CC="$HOME/.local/opt/blood-ui/bin/ui-clang"
export BLOOD_WASM_LD="$HOME/.local/llvm-19/bin/wasm-ld"
export FONTCONFIG_FILE="$HOME/.local/opt/blood-ui/fonts/fonts.conf"
bl pkg lock                                  # once; needs the network
bl test chat
bl build desktop.main -o out/chat-desktop
out/chat-desktop --shot light --headless-render out/chat-light.png    # --shot is the spike's own flag
xvfb-run -a out/chat-desktop                 # live window
bl build web --emit cdylib --target wasm32-unknown-unknown -o out/surface.wasm
```

`--headless-render FILE` is built into every `ui` program on Linux. It renders offscreen at 2x and writes the PNG
when the window closes. It has **no clock**: timers and animations stand still unless the app sends
`ui.Input.Tick` itself.

The browser page is `pkg/ui/web/js/{abi,trap,host,window,render,editor}.js`, `pkg/ui/linux/shaders.wgsl.inc` served
as `ui.wgsl`, `surface.wasm`, and a page modelled on `tools/ui-preview/index.html`. The exports follow
`tools/ui-preview/frame.blood`.

## Library setup without root (Ubuntu 24.04)

Prefix `$HOME/.local/opt/blood-ui`, 129 MB in total.

1. `apt-get download`, then `dpkg-deb -x` for: `libxcb1-dev`, `libxcb-randr0-dev`, `libxcb-render0-dev`,
   `libxau-dev`, `libxdmcp-dev`, `x11proto-dev`, `libfreetype-dev`, `libharfbuzz-dev`, `libfontconfig-dev`,
   `libdbus-1-dev`. Copy their headers into `include/`.
2. `wgpu-linux-x86_64-release.zip` from gfx-rs/wgpu-native **v29.0.1.1**, SHA-256
   `95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a`. Headers to `include/webgpu/`, library to `lib/`.
3. In `lib/`, link `libxcb.so`, `libxcb-randr.so`, `libfreetype.so`, `libharfbuzz.so`, `libfontconfig.so` and
   `libdbus-1.so` to the system's runtime libraries.
4. Link `lib/clang` to the `lib/clang` of the LLVM install. Without it the build refuses the fetched `ui` package:
   "`__stddef_header_macro.h` is outside package root". The README's wrapper recipe does not mention this.
5. `bin/ui-clang`, a wrapper that runs clang with `-I` for `include` and its `freetype2`, `harfbuzz` and `dbus-1.0`
   folders, `-L` and `-Wl,-rpath` for `lib`, and `-Wno-unused-command-line-argument`.
6. Fonts: `fonts-inter`, `fonts-dejavu-core`, `fonts-dejavu-mono` extracted the same way, and a private `fonts.conf`
   that maps `sans-serif` to Inter and `monospace` to DejaVu Sans Mono. Without them this server drew bullets as
   empty boxes and bold text as regular.

Already present: Wayland and xkbcommon headers, the Vulkan loader, Mesa's lavapipe software driver, Xvfb, Chromium.

## What does not work

### Browser (`ui.web`), seen in the run

- **Letters never reach the message box.** Focus, Enter and Shift+Enter do. The host makes an HTML `<button>` for a
  custom input area and only creates `<input>`, never `<textarea>`; `ui.web` leaves multiline fields out.
- **Text is clipped or oddly spaced** ("Hermes" loses its last letter, code tokens lose characters). `ui.web` lays out
  with `ui.OutlineText`, an estimate, while the browser draws with real fonts.
- Following a streaming reply is impossible from outside: `ui.web.Surface` keeps its scene private.
- Bold did not show. Chromium had no WebGPU adapter here, so only the Canvas 2D path was tested.

### Native, missing for a chat app

| Need | State in 0.0.28 | Spike |
|---|---|---|
| Multiline text field | `v.editor` stores text, but caret, selection, keys and clicks are only handled for single-line fields | wrote our own on `v.on_input` |
| Bold, code and links inside a paragraph | one font and colour per text node | wrote our own line breaker |
| Selecting text in the transcript | none | not done; Copy button per code block |
| Italic, underline, strikethrough | none on `ui.Font` | italic shown as muted colour |
| Scroll to end | no command | done through the scene from the window loop |
| Long transcripts | `v.list` virtual list exists; the app feeds back row heights | not done; **required**, see 37 ms above |
| Emoji and Chinese, Japanese, Korean text on Linux | one fallback font (DejaVu Sans or Noto Sans); emoji seen as boxes, CJK not tested | none |
| Tables, clickable links, sideways scrolling | no control | tables shown as source, links only coloured |
| Input methods (IME) in our own message box | event exists (`Composing`) | not handled |

Documented Linux gaps, not tested: no screen reader, no input methods on Wayland, no sideways scrolling, and
`ui.desktop` (file dialogs, notifications, credential store) returns `Unsupported`.

Clipboard copy and paste is wired in the window loop but was not exercised against a real clipboard.

### Upstream features with no `ui` counterpart

Upstream source files that mention each: `<webview>` 31, xterm 38, iframes 37, microphone 16, `safeStorage` 13,
CodeMirror 10, Mermaid 10, KaTeX 6, raw HTML 3, noVNC 2. Desktop plugins are JavaScript files loaded at run time, so
existing plugins cannot run in a native Blood client. A terminal is feasible: `apps/bterm` is a real terminal on `ui`.

## macOS and Windows (from the docs, unproven here)

- **macOS:** a full host (Metal, AppKit). Needs Xcode Command Line Tools 16.3 or newer. The compiler ships
  for Apple silicon; Intel is cross-compile only. `apps/bterm/scripts/package-mac.sh` is a packaging example.
- **Windows:** experimental (Direct3D 12, DirectWrite). Needs Clang 16 or newer, `lld-link`, MSVC Build Tools and the
  Windows SDK. The Windows guide says `pkg/ui` apps "passed on an earlier compiler" and were not run again since.
  No notifications or stored credentials.
- Neither can be built or photographed on this server. Both need their own machine.

## Recommendation

1. Build the native client on `ui` around sessions, chat, approvals, model choice and settings. Keep state, `draw` and `on`
   free of I/O, as here, so the headless tests cover them.
2. Start with the virtual list, then the message box (input methods, clipboard), then text selection.
3. Before promising Windows, or a Chinese or Japanese interface on Linux, run a spike on each.
4. Leave the browser version for later. It needs a `<textarea>` and real text measurement in `ui.web` first.
