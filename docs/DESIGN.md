# Design notes

Decisions worth not re-litigating. Each names the alternative that was rejected
and why, so a future reader can tell a choice from an oversight.

## The client API is FlatBuffers, not JSON

Established by reading `freenet-stdlib`, not from documentation. Every frame on
`/v1/contract/command` is a FlatBuffers-encoded `ClientRequest` union or
`HostResponse`. The TypeScript SDK is *generated code*, which is why it reads like
a codec rather than an API client. There is no JSON shortcut.

## The codec compiles the schema; it does not generate Elixir

`flatbuffer` reads `.fbs` at compile time and specialises readers and writers into
a module. There is no generated source in this repo — nothing to commit, format,
lint, exclude or drift-check.

Rejected: `flatbuf`, which emits `.ex` files. It worked, and it was the first
choice here, but three things made it wrong:

- **Maturity, for a wire format.** One release at 0.1.0 against `flatbuffer`'s
  ten over two years, and `flatbuffer` runs **bidirectional interop tests against
  `flatc`** in CI — the same property we would otherwise hand-build against a live
  node.
- **Includes and namespaces.** `flatbuf` inlines `include`d types into whichever
  namespace is being generated, so `common.fbs`'s tables were duplicated into both
  root namespaces and colliding names (`ClientResponse`, `DelegateKey`,
  `StreamChunk`) could silently overwrite each other. Two namespaces and a
  documented workaround existed solely to avoid that. `flatbuffer` namespaces
  correctly.
- **The lint debt was the generator's, and there was a lot of it.** Including the
  generated tree in Credo produced 1,038 findings across 83 files — roughly 75% of
  them three code-generation templates (missing aliases, `try` wrapped around a
  whole function body, redundant `with` clauses). That is a fix in the generator,
  which we could not make, and every schema bump would have re-litigated it.

The trade accepted: decoded frames are plain maps with `<field>_type` string tags
until this library maps them into structs (next section). That mapping is the price
of not shipping a codec's internal representation as our public API.

## Raising is confined to one module

`flatbuffer` throws from `to_binary/1` on a schema mismatch, and `read/1` can raise
from its cursor when handed a truncated buffer. Both are reasonable for a codec and
wrong for a library: a truncated buffer arrives off a socket, and a caller's typo
should not take down a supervision tree.

So every public function returns `{:ok, _}` or `{:error, _}`, and
`FreenetEx.Wire.Codec` is the only module that calls `Flatbuffer.*` — it converts
both failure directions into tagged tuples, and `CodecTest` pins that with
malformed input. Nothing above the wire layer needs `try`.

The same rule applies to our own validation: `FreenetEx.ContractKey.new/2` returns
`{:error, {:invalid_instance_id, value}}` rather than raising on a key of the wrong
length. A `!`-suffixed variant can be added later if callers want one; it must not
become the default.

## Structs above the wire, not maps

`FreenetEx.GetResponse`, `PutResponse`, `NotFound`, `Error` and `UnknownResponse`
are hand-written structs with typespecs. Decoded maps stay inside `FreenetEx.Wire`.

Rejected: returning the codec's maps directly. They carry union tags as strings
(`contract_response_type: "host_response.NotFound"`), they have no typespecs, and
a struct is what makes pattern matching in a caller read as intent:

    {:ok, %FreenetEx.GetResponse{state: state}} = FreenetEx.Client.get(MyNode, instance_id)

A frame this library does not model yet is still a value — `UnknownResponse` with
the raw payload — so a low-level caller is never refused a response the node sent.

## Schemas are vendored verbatim; a derived copy is what compiles

`priv/fbs/*.fbs` is byte-identical to `freenet-stdlib`, so provenance is checkable
and the diff at a re-vendor is only upstream's change.

`flatbuffer` 0.6.1 rejects the FlatBuffers type **aliases** — `uint32` appears in
seven fields and fails with `{:type_not_found, "client_request.uint32"}` — so
`scripts/derive_schemas.sh` writes an alias-normalised copy into
`priv/fbs/derived/`, which is what the codec compiles. The transform is mechanical,
CI re-runs it and fails on a diff.

The proper fix is upstream and has been sent: [jallum/flatbuffer#19](https://github.com/jallum/flatbuffer/pull/19)
(ten clauses in the parser, tests, verified against these unmodified schemas). When
a `flatbuffer` release carries it, bump the dep, point the codec at `priv/fbs`,
delete `priv/fbs/derived/` and the script, drop the CI step, and delete this
section.

Rejected: patching the vendored files in place (destroys the provenance claim), or
hand-writing the tables (56 of them — the transcription errors would live in the
wire format, the worst place for them).

## Responses arrive in completion order — correlate on identity

Measured on `freenet-core` v0.2.177: two `Get`s issued 1.5 s apart were answered
1.3 s apart, **reversed**. The node runs each request concurrently and replies as
each finishes, so the Nth response is not the Nth request's.

The TypeScript SDK settles the Nth pending `get()` from a FIFO queue and documents
"do not run several `get()` calls concurrently" — a workaround for this, and one
that does not help a caller whose requests are internally serialised but overlap in
flight.

`FreenetEx.Client` therefore matches on the identity a response carries:
`NotFound.instance_id`, or `key.instance` on `GetResponse`/`PutResponse`. A request
whose identity could not be read (a raw frame through `request/3`), and a response
that carries none (`Ok`, `Error`), fall back to position. A response matching
nothing is logged and discarded — never handed to a caller.

A request that times out leaves a tombstone: the slot stays so its late response is
consumed and dropped, but the caller has already been told.

## A negative `Get` is a network lookup

`:not_found` is established by retrying across peers: 5-8 s measured, longer when
the node is busy. Timeouts belong in tens of seconds; the default is 30 s, matching
the TypeScript SDK. A 3 s timeout makes a correct client look broken — which is
exactly how it looked here before the node's own log explained it.

## Absent and empty vectors are indistinguishable

FlatBuffers has no null for a vector; an absent optional `[ubyte]` decodes to `[]`,
identical to a present-but-empty one. `Bytes.to_optional_binary/1` therefore returns
`nil` for both, which is right for `ContractKey.code` and must stay documented
everywhere a caller might expect to distinguish them.

## Decision records

This file is the decision log: each section names a choice, the alternative
rejected, and why — which is what an ADR (Architecture Decision Record) is, in one
place rather than numbered files.

Agreed convention: keep it this way while it fits a page. When it outgrows one,
split into `docs/adr/NNNN-short-title.md` in Nygard's shape — Title, Status,
Context, Decision, Consequences — one decision per file. ADRs are immutable: a
changed decision gets a new record whose Status says it supersedes the old one,
and the old one stays for its context. That is what lets a later reader tell a
choice from an oversight, which matters more for agents than for humans.

## What would change this design

- **`flatbuffer` is unreleased or abandoned.** The fallback is a fork pinned by git
  ref, or the port-to-a-Rust-sidecar option — not a return to a generator we cannot
  patch.
- **A binary-native codec becomes necessary.** `[ubyte]` fields are lists of
  integers inside the codec: fine for control frames, costly for megabyte state. If
  that ever measures badly, the fix is a hand-written codec for the handful of
  state-carrying frames, keeping the schema-compiled modules for the long tail.
- **base58 keys.** `fdev` and `riverctl` print instance ids in base58; this library
  takes raw bytes. A `ContractKey.parse/1` with known vectors is the addition, not
  a new module.
