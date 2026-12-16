# Renovate mise manager: the base config's lock file is lost when environments are used

A repository with `mise/config.toml` and an environment file `mise/config.extra.toml`, each with
its own lock file (`mise.lock`, `mise.extra.lock`) and a Python tool (`pipx:cowsay`) in the base
config, which makes mise write a dependency sidecar under `mise/.mise/locks/`.

Renovate's `mise` manager runs `mise lock --bump` once per config file, with `MISE_ENV` set to that
file's environment and the config directory as the working directory. Every environment run also
loads `config.toml`, so it rewrites `mise/mise.lock` and the base sidecar as well. `config.toml`
sorts after `config.extra.toml`, so its own run is last: by then `mise/mise.lock` already has the
new content on disk, Renovate's before/after comparison for that target sees no change, and the
file is not part of the branch. The sidecar changes are collected separately and are committed,
so the branch has a new sidecar next to an old `mise.lock`, whose recorded digest no longer
matches: `dependency sidecar ...: digest mismatch`.

Reproduce (needs `mise` and network access):

```sh
./reproduce.sh
```

The script prints the files that differ from `HEAD` after the `extra` run and after the
`config.toml` run.
