# FreenetEx

An Elixir client for a [Freenet](https://freenet.org) node's local client API.

Freenet is a peer-to-peer platform where applications are WebAssembly running
across the network, with no servers to operate. A local node exposes a
privileged HTTP/WebSocket API on loopback (`127.0.0.1:7509` by default), and
this library speaks it.

> **Status: wire codec only.** The `FreenetEx.Wire.*` modules are generated from
> Freenet's published FlatBuffers schemas and are tested for round-trip
> correctness. The WebSocket transport and the user-facing client are in
> progress. Do not depend on this yet for anything you care about.

## Why this exists

Freenet ships two client SDKs: `@freenetorg/freenet-stdlib` (TypeScript) and
`freenet-stdlib` with the `net` feature (Rust). There is no Elixir, Erlang,
Python or Go client. The wire protocol is documented only through generated
TypeScript, so any other client starts with a codec — which is what this
library is.

## Installation

Not yet published to Hex. Once it is:

```elixir
def deps do
  [
    {:freenet_ex, "~> 0.1.0"}
  ]
end
```

## Usage (wire codec, current)

```elixir
alias FreenetEx.Wire.ClientRequest.{
  ClientRequest,
  ContractInstanceId,
  ContractKey,
  ContractRequest,
  Get
}

key = %ContractKey{
  instance: %ContractInstanceId{data: FreenetEx.bin_to_wire(instance_id)},
  code: nil
}

frame = %ClientRequest{
  client_request:
    {:ContractRequest,
     %ContractRequest{
       contract_request:
         {:Get, %Get{key: key, fetch_contract: false, subscribe: true, blocking_subscribe: false}}
     }}
}

{:ok, binary} = ClientRequest.encode(frame)
```

## Two things you need to know about the wire

**1. `[ubyte]` fields are lists of integers, not binaries.** The generated codec
follows the FlatBuffers convention, so a contract id, a WASM blob or a contract
state is a `[0..255]` list. `FreenetEx.bin_to_wire/1` and `FreenetEx.wire_to_bin/1`
convert at the boundary. For large payloads this is a real copy: the plan is a
binary-native codec for state-carrying fields (see `docs/DESIGN.md`).

**2. Absent and empty are indistinguishable.** A FlatBuffers optional vector
that is absent decodes to `[]`, the same as one that is present and empty. Treat
`[]` as absent.

## Regenerating the codec

The schemas in `priv/fbs/` are vendored **verbatim** from
[`freenet/freenet-stdlib`](https://github.com/freenet/freenet-stdlib)
(`schemas/flatbuffers/`, commit `83aa713`, 2026-12-05). Do not hand-edit them or
the generated code; see [ATTRIBUTION.md](ATTRIBUTION.md) for provenance and
[`scripts/gen_wire.sh`](scripts/gen_wire.sh) for the regeneration command.

```console
$ ./scripts/gen_wire.sh
```

CI regenerates and fails if the committed output differs, so a schema bump is a
regeneration plus a reviewable diff.

One wrinkle worth knowing: `client_request.fbs` and `host_response.fbs` both
`include "common.fbs"`, and the generator inlines included types into whichever
namespace is being generated. So `ContractKey`, `UpdateData` and friends exist
twice — once under `FreenetEx.Wire.ClientRequest`, once under
`FreenetEx.Wire.HostResponse`. That is why there are two namespaces instead of a
shared `Wire.Common`; the duplication is mechanical and the public API hides it.

## Development

```console
$ mix deps.get
$ mix test
$ mix format --check-formatted
```

Integration tests need a running node; see `docs/DEV_NODE.md`.

## Licence

LGPL-3.0-or-later. The vendored FlatBuffers schemas are LGPL-3.0 from
`freenet-stdlib`, which is why this package carries the same licence.
