# Parity maps

One file per upstream area. Each is the contract for the workers who port that area and the ledger that
says what is really done. A box is ticked only when a named Blood test or a recorded run proves it.

## Format of `docs/port/<area>.md`

1. **Purpose**: 3 lines.
2. **Files**: table `upstream path | non-test lines | what it does | port / merge into X / drop + why`.
   Group small files. "Drop" is only for Python packaging glue, compat shims, migrations from releases the
   port never had, repo CI, and deprecated code. Say so per row.
3. **Behaviour checklist**: `- [ ] <AREA>-NNN <one observable behaviour> (upstream file:line)`. One line per
   behaviour a user, model, client or file reader could notice: commands and flags, config keys with defaults,
   env vars, tool names with JSON schemas, slash commands, RPC methods, events, HTTP routes, limits, timeouts,
   error texts, file and table formats. Be exhaustive; copy exact names and values.
4. **Wire and file formats**: exact shapes other areas or external clients depend on, with file:line.
5. **Interfaces**: what this area calls in other areas and what others call here (names and signatures).
6. **Outside dependencies**: each Python/Node/native library, what it is used for, and the Blood package or
   `std` module that replaces it, or `GAP: ...` with the smallest way to close it.
7. **Oracles**: the upstream tests and fixtures worth replaying against the port (paths), best first.
8. **Slices**: work packages one engineer can finish alone, each with owned Blood paths, checklist ids,
   prerequisites and estimated Blood lines. Order by dependency.
9. **Traps**: behaviour that looks like a bug but is deliberate, ordering rules, race rules.

Evidence, not summaries: every claim has `path:line`. Do not guess; write `UNKNOWN:` where the code did not tell you.
