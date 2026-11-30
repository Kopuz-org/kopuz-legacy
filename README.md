# Kopuz Legacy

The Dioxus desktop interface of the [Kopuz](https://github.com/Kopuz-org/kopuz)
music player. Like the [GPUI app](https://github.com/Kopuz-org/kopuz-gpui), it is
a client of `kopuzd`: it reaches the daemon over its socket, and starts one there
when nothing answers.

## Building

This repo builds against a kopuz checkout: the daemon, the crates that make up its
contract, and the version all come from there. With kopuz checked out beside this
repo (or `KOPUZ_DIR` naming it), and inside kopuz's dev shell
(`nix develop ../kopuz`):

```sh
npm ci
just serve   # a debug kopuzd on a socket of its own, and the app over it
just build   # a release build
```

`just use-kopuz <dir>` points the build at another kopuz checkout, and
`scripts/use-kopuz.sh --clear` back at kopuz master. Inside kopuz, where this repo
is the `apps/legacy` submodule, kopuz's own recipes run these.

Releases are cut from kopuz, which ships this app with the daemon it is built
against. `Cargo.toml` says `0.0.0`: kopuz's release stamps its own version in.

## License

EUPL-1.2. See [LICENSE](LICENSE).
