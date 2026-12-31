#!/usr/bin/env bash
# Copies the film source into the bloodshot checkout and compiles it there.
set -euo pipefail
film="$(cd "$(dirname "$0")" && pwd)"
shot="${BLOODSHOT_DIR:-$HOME/bloodshot}"
source "${BLOODSHOT_ENV:-$HOME/bloodshot/env.sh}"
dest="$shot/src/examples/flagship/new_blood"
mkdir -p "$dest"
cp "$film"/src/*.blood "$dest/"
cd "$shot"
cap ./scripts/bloodshot build new_blood
