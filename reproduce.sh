#!/bin/sh
# Runs what Renovate's mise manager runs for lock file maintenance, one lock target after the
# other: `mise lock --bump` in the config directory with MISE_SAFE=1 and MISE_ENV set to the
# environment of each config file (none for config.toml), and prints which files differ from
# HEAD after each run. Renovate sorts config.<env>.toml before config.toml, so config.toml is last.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
# A throwaway HOME so no global mise config or old install interferes.
export HOME=$tmp MISE_DATA_DIR=$tmp/data MISE_CACHE_DIR=$tmp/cache MISE_STATE_DIR=$tmp/state
# Work in a copy, so the checkout stays unchanged.
cp -R "$here" "$tmp/repo"
here=$tmp/repo
export MISE_TRUSTED_CONFIG_PATHS=$here
cd "$here/mise"
for env in extra ""; do
  echo "== MISE_SAFE=1 MISE_ENV='$env' mise lock --bump"
  MISE_SAFE=1 MISE_ENV=$env mise lock --bump -p linux-x64 >/dev/null 2>&1 || echo "(mise lock failed)"
  echo "files that differ from HEAD:"
  git -C "$here" status --short | sed 's/^/  /'
done
echo
echo "Expected by Renovate: the config.toml run (the last) reports mise/mise.lock as changed."
echo "Actual: mise/mise.lock was already rewritten by the first (extra) run, so before the"
echo "config.toml run it already differs from HEAD, and the sidecar under mise/.mise/locks too."
