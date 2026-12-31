# How the numbers were measured

One machine: Ryzen 9 7950X3D, 125 GB RAM, Linux. Original: commit `932ca7f` with Python 3.14. Port: the first published version (31 December 2026), `blood build --release`.
Both ran in the same container without network, taking turns, so that a busy moment hits both.

| | Original | Port | How |
|---|---:|---:|---|
| Install size | 630 MB | 64.6 MB | Bytes on disk, ready to run. Original: the checkout its installer makes, the Python environment and Python itself, without git history, `.pyc` files and Node packages. Port: one file |
| Files to install | 43,220 | 1 | The same two installs |
| First answer | 553 ms | 60 ms | `hermes -z hello` against a local server that answers at once. Median of 20 runs after a warm-up |
| `hermes --help` | 475 ms | 2 ms | The same |
| Memory of an open chat | 233 MB | 41 MB | Interactive chat, 10 s after start, no message sent. PSS of all its processes, median of 5 |

What these numbers do not say:

- The port does less. 3,126 of 7,874 listed behaviours are proven, and some of the original's size and start time pays
  for features that are not here yet.
- They say nothing about how fast or good a model answers. That time belongs to the provider.
- Host load during the runs: 6 to 7 on 32 threads. On an idle machine both are faster.
