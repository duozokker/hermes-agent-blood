# Working on hermes-agent-blood

Rules for people and for coding agents. This is a rewrite of [Hermes Agent](https://github.com/NousResearch/hermes-agent)
(MIT, Nous Research) in [Blood](https://github.com/anomalyco/blood), an unofficial community port.

## What you need

- Blood 0.0.28. Every dependency comes from Blood's own catalog at the same tag, see `package.lock`.
- A checkout of upstream at commit `932ca7f`, next to this repo. It is the specification.
- For the browser tests: a Chromium, found through `PLAYWRIGHT_BROWSERS_PATH`.

## Commands

```bash
blood check hermes.main                          # types and ownership, fast
blood test packages/llm                          # one package
blood test -k "part of a test name" packages/llm
blood test                                       # everything
blood build --dev hermes.main -o hermes          # quick build
```

## Where things are

| Path | What |
|---|---|
| `app/` | The program: wires the packages together. `main.blood` starts, `features*.blood` runs commands, `gateway*.blood` runs the chat gateway |
| `packages/core` | Shared contracts. Add to it, do not change what is there |
| `packages/agent`, `llm`, `compact`, `prompt`, `learn` | The agent loop, providers, context, background review |
| `packages/tools`, `terminal`, `web`, `browser`, `mcp`, `lsp`, `safety` | Tools and their approval |
| `packages/store`, `config`, `checkpoint`, `cron`, `kanban`, `rooms` | State on disk |
| `packages/cli`, `tui`, `rpc`, `server`, `dashboard`, `ops` | What people and clients talk to |
| `packages/gateway`, `platforms/*` | Chat channels |
| `docs/port/*.md` | What upstream does, row by row. A ticked row is proven |

## Rules

- Upstream is the spec. Port behaviour, wire formats, file formats, config keys and texts a user sees. Do not port the
  structure of the Python code.
- Product code is Blood. Use Blood's packages before you write your own.
- Nothing pretends. What is not ported answers "not ported yet" and stays unticked.
- Tick a row only when a test asserts what the row says, or you compared a run of both programs. A test that only finds
  a name in a table proves only the name.
- Tests use temporary folders and fake servers on 127.0.0.1. No real accounts, no real `~/.hermes`.
- Run what executes code (tests, builds you start, commands an agent asks for) in a container or a throwaway account.
  This program starts and stops processes.
- Before any signal: only a process this code started and has not reaped. Refuse 0, 1, the own process and its
  ancestors. A reaped child has pid 0, and 0 is the parent of process 1. Every function that signals has a test for 0.
- Whatever starts a child process passes an environment without credentials (`hermes.terminal.child_env`).
- Every URL that comes from a model, a message or a config goes through `hermes.net` (private addresses, redirects,
  website policy). A token goes only to the exact host it belongs to.
- Never copy Nous Research's registered OAuth client ids or secrets. The user registers their own.
- No personal data, machine names or local paths in the repo.
