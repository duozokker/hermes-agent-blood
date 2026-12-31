# New Blood: storyboard

38 s, 1920x1080, 60 fps, 120 BPM (one beat = 0.5 s = 30 frames). Text on screen, no voice.
Scene times live in `src/clock.blood`; picture and sound both read them.

Words in `{braces}` come from `numbers.json`. `null` shows as "TBD", and the whole film then carries
the tag "PREVIEW, NUMBERS TBD". No figure is written in the film's code.

## Beats

| Time | Beat | On screen | Motion | Sound |
|---|---|---|---|---|
| 0.0 | 0 | **Hermes Agent**; below, "the original, by Nous Research" | rises into place on paper | wood knock |
| 0.5, 1.0, 1.5 | 1-3 | **Python**, **+**, **TypeScript** | one word per beat | a knock each, rising; glass figure from 1.5 |
| 3.0 | 6 | red pen through "Python + TypeScript" | drawn left to right, words step back | pen stroke; the glass stops |
| 3.5 | 7 | the page tears; paper goes dark at 3.6 | slices slip further, ink turns red | crackle and sweep |
| 3.88 | | black | | silence |
| 4.0 | 8 | **BLOOD** on its own reflection | lands in slices, slides home | boom, kick, reese bass |
| 4.18 | | R E B U I L T  I N, with hairlines | fades in, hairlines grow | |
| 6.0 / 7.5 | 12 / 15 | **Files on disk** {files.old} / **FILES ON DISK** {files.new}, factor at 8.0 | rows of cells; lit rows collapse to the port's share | knock and glass / boom and kick |
| 10.0 / 11.5 | 20 / 23 | **Install size** {install.old} / {install.new}, factor at 12.0 | square area shrinks to scale | same, hats join |
| 14.0 / 15.0 | 28 / 30 | **First answer** {start.old} / {start.new}, factor at 15.5 | two lanes run on one time axis | same |
| 17.0 / 18.0 | 34 / 36 | **Idle memory** {memory.old} / {memory.new}, factor at 18.5 | level in a vessel falls to scale | same |
| 20.0 | 40 | terminal: "hermes-agent-blood", {port_version}, `session.txt` | commands typed, output line by line | groove drops out; key ticks, a knock per output line |
| 27.0 | 54 | **CHAT**, then every beat **TOOLS, MODELS, SESSIONS, GATEWAY, CHANNELS**, each "{done} of {total}" | dots light up in proportion to the parity ledger | full groove |
| 30.0 | 60 | **{parity.done} of {parity.total}**, "upstream behaviours proven by a test or a run" | dot field at its final share | riser |
| 32.0 | 64 | UNOFFICIAL COMMUNITY PORT / **hermes-agent-blood** / {repo_url} / "MIT licensed. Hermes Agent is made by Nous Research, who are not affiliated with this port." | tears in, then holds 2.5 s | boom, four rising glass notes |
| 34.5 | 69 | black | | silence |
| 35.0 | 70 | **Same messenger.** | rises | one knock |
| 36.0 | 72 | **New blood.** on its reflection, to 38.0 | lands in slices | last boom, fades out |

"Same messenger": Hermes was the messenger of the gods, and the port is meant to behave the same.

## Honesty rules built into the film

- The factor is computed from the two figures and rounded down, so it never claims more than was measured.
- If the port is the larger or slower one, the words turn round ("× slower") and the chart does too.
- Charts are true to scale. While a figure is open they are a dashed frame marked "shape TBD".
- The terminal replays a recorded session at editing speed, not in real time. Only the "first answer" card
  makes a claim about speed. If you post the film, say "session shortened" in the post text.
- The coverage scene shows done **and** total. It does not say "everything" unless the two are equal.

## Numbers it needs

Measure old and new on the same machine, in the same state, and enter plain numbers without units.

| Name | Unit | Definition |
|---|---|---|
| `files.old` | count | Files on disk of a fresh upstream install, ready to run: its source at commit 932ca7f, the Python environment and Python itself. Without user data or caches |
| `files.new` | count | The same for the port |
| `install.old` | MB (1,000,000 bytes) | Bytes on disk of a fresh upstream install, ready to run: source, Python environment, Node modules. Without user data or caches |
| `install.new` | MB | The same for the port: the binary and every file it needs |
| `start.old`, `start.new` | ms | Wall time from start to exit of `hermes -z hello` against a local server that answers at once, median of 20 runs after one warm-up |
| `memory.old`, `memory.new` | MB | Memory (PSS) of the interactive chat, all its processes added, 10 s after the prompt appears, no message sent. Median of 5 |
| `parity.total` | count | All checklist boxes in `docs/port/*.md`, without README.md |
| `parity.done` | count | The ticked ones among them |
| `areas[].done`, `.total` | count | The same per word: CHAT = agent-core + tui, TOOLS = tools-core + tools-edge, MODELS = llm, SESSIONS = state, GATEWAY = gateway + server-ops, CHANNELS = platforms. The cli, desktop and extensions lists count only in the total |
| `machine` | text | CPU, memory and system in general words, at most 45 characters. No host name |
| `port_version` | text | What `hermes --version` of the port reports, short form |
| `repo_url` | text | Without `https://` |

Count one checklist: `grep -cE '^- \[[xX]\]' FILE` for done, `grep -cE '^- \[[ xX]\]' FILE` for total.
The dot scale follows the total by itself (1 dot = 20 behaviours at about 7,900).

`session.txt` needs a real recorded session of the finished binary: at most 10 lines of 66 characters.
Lines that start with `$ ` are typed, the rest is output. Cut whole lines if it is too long; do not
rewrite any. Use a test account and remove personal data.

## Render

```
film/render.sh final      # out/new-blood.mp4; refuses to start while anything is open
film/render.sh preview    # preview/timing-preview.mp4
```
