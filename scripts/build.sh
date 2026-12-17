#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "${PETAL_COMPILE_TIME_SECRET+x}" == "x" ]]; then
  if [[ -z "$PETAL_COMPILE_TIME_SECRET" ]]; then
    echo "PETAL_COMPILE_TIME_SECRET is not configured" >&2
    exit 1
  fi
  export ENSO_API_KEY="$PETAL_COMPILE_TIME_SECRET"
  unset PETAL_COMPILE_TIME_SECRET
else
  # The route embeds ENSO_API_KEY at compile time. Only the release secret
  # above may supply it, never a variable left in a developer's shell.
  unset ENSO_API_KEY
fi

# Bloom materializes composed route artifacts here after package validation.
# They are derived from the route sources and must not survive a source
# rebuild, or the next `bloom petals build/install` rejects the stale bytes
# before it gets a chance to regenerate them.
rm -rf -- "$ROOT/artifacts"

# Build every route component into petal/enso/. The release workflow runs
# this with PETAL_BIN set to the CLI it built; elsewhere scripts/petal.sh runs
# the CLI of this Petal's SDK release.
exec "$ROOT/scripts/petal.sh" build
