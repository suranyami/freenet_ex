# FreenetEx

An Elixir client for a [Freenet](https://freenet.org) node's local client API.

Freenet is a peer-to-peer platform where applications are WebAssembly running
across the network, with no servers to operate. A local node exposes a privileged
HTTP/WebSocket API on loopback (`127.0.0.1:7509` by default), and this library
speaks it.

> **Status: early.** Contracts can be read (`get`) and arbitrary frames can be
> sent, with responses correlated correctly under concurrency. Writes, delegates
> and subscriptions are next. Not published to Hex yet.

## Why this exists

Freenet ships two client SDKs: `@freenetorg/freenet-stdlib` (TypeScript) and
`freenet-stdlib` with the `net` feature (Rust). There is no Elixir, Erlang, Python
or Go client, and the wire protocol is documented only through generated
TypeScript. Any other client starts with a codec — which is what this library is.

## Shape of the API

```elixir
children = [{FreenetEx.Client, name: MyNode}]

{:ok, %FreenetEx.GetResponse{state: state}} = FreenetEx.Client.get(MyNode, instance_id)
#=> {:error, :not_found} when the node does not have it
```

- One connection is one supervised `FreenetEx.Client` process.
- Every fallible function returns `{:ok, value}` or `{:error, reason}`. Nothing
  raises on caller input or on a frame from the node.
- Byte fields — instance ids, state, WASM — are binaries everywhere.

## Two things you need to know

**A negative `Get` is a network lookup.** The node establishes `not_found` by
retrying across peers: 5-8 seconds against a live node, longer when busy. Use
timeouts in tens of seconds (the default is 30 s). A 3 s timeout makes a correct
client look broken.

**Responses arrive in completion order, not request order.** Two `Get`s issued
1.5 s apart came back 1.3 s apart, reversed. This library correlates a response to
its request by the identity the response carries (`NotFound.instance_id`,
`key.instance`), so concurrent calls are safe — a property the TypeScript SDK does
not have. See [docs/DESIGN.md](docs/DESIGN.md).

## Installation

Not yet published to Hex. Once it is:

```elixir
def deps do
  [
    {:freenet_ex, "~> 0.1.0"}
  ]
end
```

## The codec

FlatBuffers, compiled from Freenet's own `.fbs` schemas at build time by
`flatbuffer`. There is no generated Elixir in this repo: nothing to commit, lint or
drift-check.

`priv/fbs/*.fbs` is vendored **byte-identical** from
[`freenet/freenet-stdlib`](https://github.com/freenet/freenet-stdlib)
(`schemas/flatbuffers/`, commit `83aa713`, 2026-12-05). `flatbuffer` rejects the
FlatBuffers type aliases (`uint32` appears in seven fields), so
`scripts/derive_schemas.sh` writes an alias-normalised copy into
`priv/fbs/derived/` and the codec compiles that. The transform is mechanical, and
CI re-runs it and fails on a diff:

```console
$ ./scripts/derive_schemas.sh
$ git status --short            # must be empty
```

See [ATTRIBUTION.md](ATTRIBUTION.md) for provenance.

## Development

```console
$ mix deps.get
$ mix precommit.fast          # format, credo -a --strict, compile --warnings-as-errors
$ mix test                    # unit tests, no node required
$ mix test --include node     # integration tests against a live node
```

Integration tests need a running node — see [docs/DEV_NODE.md](docs/DEV_NODE.md).
The node is the reference implementation, so those tests are what prove the wire
format; nothing else can.

Hooks are tracked in `.githooks/`; enable them once per clone with
`scripts/setup-githooks.sh`.

## Licence

LGPL-3.0-or-later. The vendored FlatBuffers schemas are LGPL-3.0 from
`freenet-stdlib`, which is why this package carries the same licence.
