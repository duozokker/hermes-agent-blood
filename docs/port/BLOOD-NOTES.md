# Blood 0.0.28: what trips people up here

Read `skills/blood/SKILL.md` in the pinned Blood source first. This page only lists traps this repo already hit.

## Language

- No `import`. `namespace a.b` at the top; name things in full (`hermes.core.Message`). `pub`/`priv` on every item.
- Always `let x`, never `let mut x`. Mark `mut`/`move` at the call site: `f(mut x)`, `f(move x)`. Methods take it unmarked.
- `priv` methods are file-local. No trait objects, no closures stored in fields: use a `service` with layers, or an enum.
- Failures: `f()?` passes on, `f() ?? fallback` replaces, `match (try f()) { .Ok(x) => .., .Err(e) => .. }` inspects.
  `catch { e: Type => }` is a syntax error. `(try f()).ok()` gives an `Option`. There is no `.unwrap()`.
- Lookups raise `NotFound` instead of returning `Option`: `v.get("k")`, `s.split_once(..)`, `s.find(..)`.
- Closure parameters state their convention when asked: `opt.map({ move x => .. })`.
- `[a, b]` is a fixed array. For a `Vec` annotate it (`let v: Vec<T> = [..]`) or call `.to_vec()`.
- `Option.and_then`/`map` move the option. Match on it or `.clone()` when you need it twice.
- Several errors in one `fails` row each need their own `catch` arm.

## Text and JSON

- `str` appends with `.push(more)`. `std.bytes.Bytes` has `.push_str`.
- Lower-case ASCII: `std.text.ascii_lower_str(s)`. Length is `.len()`. Cut with `hermes.core.clip(s, n)`.
- Never cut a `str` inside a letter: `text[i..i + 1]`, `text[0..1]`, `text[n - 1..n]` or `text[i..]` at every byte stops the program
  (`utf8_boundary`, exit 101) as soon as the byte lies inside ö, é, 你 or an emoji. `bl check` says nothing and English tests never find it.
  Compare bytes: `text.byte(i) == b'['`, `hermes.core.is_one_of(byte, "[](){}")`, `text.matches_at(at, needle)`. A large first letter is
  `hermes.core.capital(text)`. To cut at a length, go back until `text.is_char_boundary(n)`. A place that `find` or an ASCII sign gave is fine.
  Whatever walks over text gets a test with an umlaut or an emoji at the first place, at the last one and at the cut.
- These end the program (exit 101): `+ - *` and unary `-` on integers that do not fit, `/` and `%` by 0, a shift by 64 or more, and with them
  `std.time.seconds(n)` above 9.2e9, `std.time.millis(n)` above 9.2e12; `v[i]`, `v.slice(a, b)`, `s[a..b]` past the end or with a > b.
- These do not: a cast between integers wraps without a word (`300.to_u8()` is 44, `u64.MAX.to_i64()` is -1), a cast from `f64` stops at the
  ends (NaN and a negative to unsigned are 0), `saturating_*` and `checked_*`, and `Value.parse`, which refuses JSON nested deeper than 128.
  So a number of a provider, a platform, a file or the settings goes through `hermes.core.nanos`, `millis`, `moment`, `unix_seconds` or
  `tally_at` (packages/core/numbers.blood) before anybody reckons with it: a reset in milliseconds ended a whole gateway.
- JSON: build with `hermes.core.Obj`, read with `hermes.core.at`, `text_at`, `text_or`, `uint_at`, `flag_at`, `items_at`.
  `Value.Object` keeps key order.

## System

- Env: `std.sys.Env.var("NAME")` gives an `Option`. Stdout: `std.sys.Stdio.write_out(text) ?? ()`. Stderr: `eprintln`.
- `std.sys.Fs.stat` does not follow links: ask `std.sys.Fs.resolve(path)` first, or a linked file is taken for something else.
- `std.sys.Fs.open(.., .CreateNew)` and `write_atomic` leave a file everyone on the machine can read. What may hold output, messages or
  keys is created with `std.sys.Fs.open_mode_os(std.path.OsPath.from_str(path), .CreateNew, 0o600)` or `std.sys.AtomicFile.create(path, 0o600)`.
- HTTP: every layer and function says `needs { http.Client }` and nothing below it (`http.Tls`, `HttpStream` and
  `std.sys.Net` stay out of product code). `app/` provides `http.Client.Reactor(config)` over AWS-LC, one per trust
  level, so FFI lives in `app/` only. Read server-sent events with `hermes.llm.EventStream`.
  Tests provide `http.Client.Reactor(..)` with `allow_http` and `allow_private_ips` for a loopback server.
- WebSocket: `needs { hermes.socket.Sockets }` (`packages/socket`): `open`, `next(mut c, wait_ms)`, `send`, `close`. The app answers
  it with `Sockets.Live` over AWS-LC, tests with `Sockets.Live` over `tls.Unaudited`. Set `local: true` only for a server the user configured.
- Keep to three `fork`s in one function. With a fourth, `bl check` and the package's tests pass and the build of the program
  stops with "UseUninit: reading from an uninitialized or already-moved slot". Give one task two jobs, or split the function.
  The same message comes from a second call of a function that takes a closure and asks it in a loop (`gateway_last_rounds` in
  app/gateway_rounds.blood): give each such call a function of its own, or take no closure and let the caller loop.
  The same message comes from a `fork` in a loop that uses a closure parameter or a layer provided in that function. Put the loop in
  a function that takes the services with `needs`.
  Two `hermes.core.beside` in one function are refused the same way; give each a function of its own. `bl check` and the tests of the
  package do not show any of this, `bl test app/gateway_scenario_tests.blood` does.
  A `with_timeout` over a `Shared` and the `release_mutex_with(…) { move x => … }` of the same value in one function give it too:
  make the timed part and the release two functions. So does a `with_timeout` whose block calls a service of the program and
  returns anything on the heap: let the value leave through a `Shared` (`ask_model` in packages/mcp/ask.blood). The tests of `app/gateway_scenario_tests.blood` find such a place in about
  five minutes, long before a full build does.
- Inside a turn never `fork` a block that calls a service. The compiler copies everything the block can reach into one packet,
  once per use: with the layers of a turn that was over 18,000 entries and more than 48 GB while building. Use
  `hermes.core.beside({ => work }, { => watch })`; it hands the work over as one pointer. Only the build of the program shows it.
- Core services are `shareable`: they may be called from forked tasks, and their layers may only need shareable
  services. `std.sys.Env` is not one: read the environment before you build the layer, or use `Env.Snapshot`.
- `std.tasks.PoolTasks` in a test needs `test_caps: [.Scheduler]` in the manifest.
- Tests use `std.sys.Clock.Fixed` and `std.tasks.Tasks.Deterministic`; loopback servers live in the test file.
- One `provide` list is sorted by dependencies: a layer that needs `S` gets `S` with every wrapper of that list around it, also a
  wrapper written after it. A layer that must see the bare `S` goes into an outer `provide` of its own.
- A test or `main` must `provide` every service it reaches, also one that has a `default` layer.
- Too many layers: a full build says `[solve] unsupported generics (hermes:hermes.run)` while `check` is green. A layer carries the
  state fields of every layer below it, once per way they are reached, and one call may carry 65,536 of them. What makes it explode is
  a layer that offers two services out of one `needs` list: whoever needs both carries everything below twice, and so does the next one.
  So: one service per layer when it wraps two (share the state in a `std.sync.Shared`, as `Governed` and `Controls` do), no service in
  `needs` that is not called, one struct instead of three state fields: parameters and the `let`s of the layer both count. A field low
  down is the dear one. `hermes.net.Tunnel` and `HostSettings` lie under almost everything, and their eight fields were half of all
  48,530; now it is three. The time of a full build grows with the number. Every new layer in `app/main.blood` adds to it.
  Inside a turn it multiplies: every tool layer carries `Front`, `Front` carries `Hooks` twice, and `Hooks` carries the plugins' host.
  One dear service in `HostCalls` made `Agent` 102,307 in the terminal and 222,885 in the gateway, from 27,000 and 53,000. What has to
  be asked from deep below goes over a desk that the turn serves (`hermes.plugins.ErrandDesk`), not into `needs`.
  `Front` itself goes over one too, and that took the gateway's `Agent` from 43,237 to 9,870 and the terminal's from 22,733 to 8,974.
  The tools, the agent loop and all between them see `hermes.core.Front.AtDesk`, one pointer; `hermes.core.FrontServer.Real`, provided
  right above the finished front, does beside the turn what they lay down (`packages/core/front_desk.blood`). So:
  a wrapper of `Front` that is dear or that every tool must see goes into the list with `Answers`, above the desk. One that only the
  loop needs goes below it. Nothing below may `need` `SideModel` or `Hooks` to reach the person. What asks the front runs inside
  `at_front_desk`, for outside it every question is a no and every event is dropped. That part is a closure which runs beside others,
  so it has no `std.sys.Env`: read the environment before it.
- The compiler makes a copy of a function for each set of services it is reached with. A layer around only one of several callers
  (`provide { Notes } { conversation(…) }`, while the gateway reaches the same code without it) therefore puts everything below it into
  the program once more: one such line cost 100 MB and a quarter of the build. Provide it inside the function all of them call.
  It is easy to miss, as nothing fails: count the symbols of a function at the bottom (`hermes.respond`) in the program after a build.
- `fork { … }` copies every field of every service its block reaches into one packet, and the type of that packet is written out at each
  access: the generated code grows with the square of the fields. 4,800 fields made 390 MB for one `fork`, and that was most of a build of
  two hours. A closure handed in as a parameter (`job: || -> R`, then `fork { job() }`, like `hermes.core.beside`) is one pointer and grows
  with the fields only. So: fork closures, and put a service with much below it on a desk before the forks (`Turns.AtDesk` and
  `HostMethods.AtDesk`, `packages/core/desk.blood`, took the program from 21,045 fields to 5,965).
- A development build gives every value its own place on the stack, and each thread has 8 MB. A call hands on all fields below it, eight
  bytes each, so ten nested calls with 40,000 fields are over. Keep the function that holds the large `provide` lists apart from
  the one that decides what to run. Only a run shows it: `blood crash: SIGSEGV … (possible stack overflow)`.
- Open `std.sys.Signals` before the first `fork` of the program, guards and timers included. A thread that is there already takes the signal
  with its default action, and the program is gone without closing anything.
- In a cancelled scope `IoChild.wait_within` and `std.tasks.sleep` answer at once. So "close its line, wait, then `abort`" kills a child that
  was to clean up first, and a program ends in just such a scope. Give the work to the child and `detach` it when the wait brought no exit. Or wait
  inside a `defer`: there Blood ignores the cancellation, and a wait lasts its full time.
- `Dep.caps` must cover everything the dependency declares, its own dependencies included.
- A package folder without a `.blood` source makes the whole workspace refuse. Add the manifest and a source together.
- `bsqlite` has FTS5 and WAL, but no recursive CTE, `json_group_*`, right/full join or `ATTACH`.
- `bsqlite` finds rows by the key only when the key is compared with a literal or a parameter. Compared with a subquery or an expression,
  or joined with another condition by `OR`, it reads the whole table, and it never uses a partial index. `RowSet.outcome.plan`
  says which way a query went.
- `bsqlite.Database.open_rw` walks through the whole file at each open: 7 ms with 100 sessions, 18 ms with 1,000. So open once for a piece
  of work and pass `mut db` on.
- `Shared`, `Channel` and `Sink` are linear: a struct that holds one cannot be cloned. What everybody hands on as a copy, like the gateway's
  `Profile`, has no room for a shared connection.
- A thread of the pool keeps the stack it once used until it ends, 1 MB in a release build. So the number of threads counts, also of those
  that wait. The pool has at most 510 (254 with 16 processors or fewer).

## Working fast

- `bl check <package>` first, then `bl test -k <name> <file>`. The compiler reports every error at once: fix them in one pass.
  Before a report: `bl check packages app`. It reads the tests of every package as well, about a minute. A new `needs` of a shared layer
  refuses tests in packages nobody touched, and `bl check hermes.main app` does not see those.
- Look at how Blood's own packages do it before guessing: `grep` the pinned source under `pkg/` and `std/`.
