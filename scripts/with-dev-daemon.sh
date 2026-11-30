#!/usr/bin/env bash
# Usage: with-dev-daemon.sh <command...>. Runs the command against a debug kopuzd, built from the kopuz checkout
# (KOPUZ_DIR, else the kopuz this repo is a submodule of, else one beside it), on a socket of its own, so a
# development run never attaches to the daemon serving the real library. The daemon outlives `dx serve` rebuilds
# and stops with the command.
set -euo pipefail

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
if [[ -z "${KOPUZ_DIR:-}" ]]; then
  if [[ -d "$repo/../../daemon/kopuzd" ]]; then KOPUZ_DIR="$repo/../.."; else KOPUZ_DIR="$repo/../kopuz"; fi
fi
[[ -d "$KOPUZ_DIR/daemon/kopuzd" ]] || { echo "with-dev-daemon.sh: no kopuz checkout at $KOPUZ_DIR (set KOPUZ_DIR)" >&2; exit 1; }

runtime_dir="${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}"
export KOPUZ_SOCKET="${KOPUZ_SOCKET:-$runtime_dir/kopuzd-legacy-dev.sock}"
target="${CARGO_TARGET_DIR:-$repo/target}"

cargo build --manifest-path "$KOPUZ_DIR/Cargo.toml" --target-dir "$target" -p kopuz-kopuzd --bin kopuzd
rm -f "$KOPUZ_SOCKET"

# Its own process group, so stopping it reaches the daemon rather than only a wrapper.
set -m
"$target/debug/kopuzd" --socket "$KOPUZ_SOCKET" &
daemon=$!
stop() { kill -- -"$daemon" 2>/dev/null || true; }
trap stop EXIT INT TERM

for _ in $(seq 1 100); do
    [ -S "$KOPUZ_SOCKET" ] && break
    kill -0 "$daemon" 2>/dev/null || { echo "the daemon exited before it listened" >&2; exit 1; }
    sleep 0.2
done

"$@"
