# The kopuz checkout the daemon and the contract crates come from: KOPUZ_DIR, else the kopuz this repo is the
# apps/legacy submodule of, else one beside it.
kopuz_dir := env_var_or_default("KOPUZ_DIR", if path_exists(justfile_directory() / "../../daemon/kopuzd") == "true" { justfile_directory() / "../.." } else { justfile_directory() / "../kopuz" })

default:
    @just --list --justfile {{ justfile() }}

# Build against the kopuz checkout at `dir` rather than kopuz master (see scripts/use-kopuz.sh).
use-kopuz dir=kopuz_dir:
    scripts/use-kopuz.sh {{ dir }}

# Builds against the local kopuz when there is one and no other has been chosen.
_kopuz:
    @[ -f .cargo/config.toml ] || [ ! -d {{ kopuz_dir }}/shared/api ] || scripts/use-kopuz.sh {{ kopuz_dir }}

tailwind:
    npx @tailwindcss/cli -i ./tailwind.css -o ./kopuz/assets/tailwind.css

# The app on a debug kopuzd and a socket of its own, never the daemon serving the real library.
serve: tailwind _kopuz
    scripts/with-dev-daemon.sh dx serve --package kopuz-legacy

build: tailwind _kopuz
    dx build --package kopuz-legacy --release
    @echo ""
    @echo "Build complete!"

# The app on its own debug kopuzd, as `serve` runs it. Extra flags reach cargo,
# so `just run --release` builds the app released.
run *FLAGS: tailwind _kopuz
    scripts/with-dev-daemon.sh cargo run {{ FLAGS }} -p kopuz-legacy

run-release: build
    target/dx/kopuz-legacy/release/linux/app/kopuz-legacy

# Everything CI checks.
check: _kopuz
    cargo fmt --all -- --check
    cargo clippy --workspace --all-targets -- -D warnings
    cargo test --workspace
