# A development node

Contracts and delegates are per-node state, so development needs its own node —
never the production peer. Nothing here touches `services/freenet.yml` in the ops
repo.

## Why not the installer

`curl -fsSL https://freenet.org/install.sh | sh` installs a systemd unit that
**auto-updates** on a new release. That is right for a peer and wrong for
development: the node would silently change protocol under a client you are
debugging. Download the pinned release instead.

## Setup (aarch64 Linux, verified on Debian 13)

```console
$ REL=v0.2.177
$ BASE=https://github.com/freenet/freenet-core/releases/download/$REL
$ mkdir -p ~/src/freenet-dev/dl ~/.local/bin && cd ~/src/freenet-dev/dl
$ curl -fsSLO $BASE/freenet-aarch64-unknown-linux-musl.tar.gz
$ curl -fsSLO $BASE/SHA256SUMS.txt
$ sha256sum -c <(grep freenet-aarch64-unknown-linux-musl SHA256SUMS.txt)
$ tar -xzf freenet-aarch64-unknown-linux-musl.tar.gz -C ~/.local/bin freenet
```

## Running it

```console
$ freenet network \
    --ws-api-address 127.0.0.1 --ws-api-port 7509 \
    --data-dir ~/src/freenet-dev/data \
    --log-dir ~/src/freenet-dev/logs \
    --hosting-disk-pct 0.05 \
    --disable-auto-update
```

- **`--disable-auto-update` is not optional for a hand-run node.** Without a
  supervisor the node checks for a new release, finds one, and **exits with code
  42** — `Update 0.2.178 detected; exiting with code 42` in the log — expecting
  whatever launched it to run `freenet update` and restart. Run it by hand and the
  node simply dies, mid-test, which presents as a client that cannot connect.
  The upstream help text is explicit that a *release* node must not set this flag;
  a pinned development node must. Re-vendor the tarball deliberately instead.

- **Loopback only.** The client API is fully privileged — no per-connection auth,
  and anything that reaches it can read and write contract state and use the
  node's keys. `--ws-api-address 127.0.0.1` is the default; keep it.
- **`--data-dir` always.** Never `--id` for local development: it creates an
  ephemeral directory that is wiped on restart, destroying delegate secrets
  (signing keys, app data). A debug build with no data dir does the same.
- **`--log-dir` per node** so logs do not interleave.
- **`--hosting-disk-pct`** bounds the datastore. Without it the node grows
  without a fixed bound, which is fine on a 3 TB host and not fine on a laptop.
- `freenet local` exists for a hermetic node that does not peer with the network.
  Use `network` when you want to read contracts that already exist.

## Verify by connecting, not by reading config

```console
$ curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:7509/
200
$ ss -lntp | grep 7509
LISTEN 0 128 127.0.0.1:7509 0.0.0.0:*
```

A node can be routing happily with its API unreachable, and `config.toml` may
hold a value the node derived rather than one you set — `ws-api-address` is
re-derived on every boot, so the flag belongs in whatever launches the node.

## Integration tests (planned)

The suite dials `FREENET_EX_NODE_URL` (default `ws://127.0.0.1:7509/v1/contract/command`)
and is excluded by default:

```console
$ mix test --include node
```

Unit tests must pass without a node. Anything requiring one is tagged `:node`.
