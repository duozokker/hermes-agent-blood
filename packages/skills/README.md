# Bundled skills

The binary carries the 32 text-only skills from NousResearch/hermes-agent at
`932ca7f`. The files under `data/` are byte-for-byte copies, including category
descriptions, templates and licenses. Upstream's MIT license is in `data/LICENSE`.
The humanizer skill carries Siqi Chen’s MIT license in its own directory.

Call `hermes.skills.seed_bundled(home, external_dirs)` after selecting a profile
and loading its settings. The first run unpacks the embedded archive into a
temporary directory, syncs the profile, then removes the directory. Later runs
read the version marker under `skills/.hermes-dist/`. The same sync runs on a
bundle change. It keeps edits and intentional deletions. `hermes skills list`
also seeds a fresh profile when invoked without chat startup. All stock commands
use the embedded copy unless `HERMES_BUNDLED_SKILLS` explicitly names a directory.
A directory named `skills` beside the executable has no effect. Linux outside a
Kanban task lists 27 of 32 skills. The other five require macOS or Kanban.

## Not included yet

These upstream skills depend on helper scripts. To request one from the hub,
append its path below to `NousResearch/hermes-agent/skills/`, for example
`hermes skills install NousResearch/hermes-agent/skills/productivity/maps --yes`.
Normal hub checks apply. Installation does not run the scripts.

- `autonomous-ai-agents/hermes-agent`
- `creative/manim-video`, `creative/p5js`
- `media/youtube-content`
- `productivity/maps`, `productivity/microsoft-office`, `productivity/pdf`
- `research/arxiv`, `research/grounded-citations`
- `software-development/github`
- `web/blocked-page-recovery`

The upstream `hermes-agent` manual describes a Python installation, the Ink
TUI, the Electron desktop app and desktop settings links. Those instructions
do not apply to the standalone Blood binary.

## Rebuild the embedded data

Run from this package directory with Bash, GNU tar, gzip and GNU coreutils.
The archive digest identifies the release. Blood 0.0.28 can decode gzip
but needs the payload as a source literal.

```sh
set -eo pipefail
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
(cd data && find LICENSE skills -type f -print0 | LC_ALL=C sort -z |
  tar --format=ustar --mode=0644 --mtime=@0 --owner=0 --group=0 --numeric-owner --null --no-recursion -T - -cf - |
  gzip -n -9) >"$archive"
{
  printf 'namespace hermes.skills\n\n// Generated from data/ as described in README.md.\n'
  printf 'pub fn stock_version() -> str { "%s" }\n' "$(sha256sum "$archive" | cut -d' ' -f1)"
  printf 'pub fn stock_base64() -> str { "'
  base64 -w0 "$archive"
  printf '" }\n'
} >stock.blood
```
