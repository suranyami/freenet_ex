# Attribution and provenance

## FlatBuffers schemas (`priv/fbs/`)

Vendored verbatim from [`freenet/freenet-stdlib`](https://github.com/freenet/freenet-stdlib):

| File | Upstream path |
|---|---|
| `priv/fbs/client_request.fbs` | `schemas/flatbuffers/client_request.fbs` |
| `priv/fbs/common.fbs` | `schemas/flatbuffers/common.fbs` |
| `priv/fbs/host_response.fbs` | `schemas/flatbuffers/host_response.fbs` |

- Upstream commit: `83aa713cc2cf74da6846d08487606d54d8fb1249` (2026-12-05)
- Upstream licence: LGPL-3.0 (see `freenet-stdlib/LICENSE.md`)
- Copyright: Freenet Project Inc. and contributors

These files are **not modified**. They are the provenance record; nothing
compiles them directly.

## Derived schemas (`priv/fbs/derived/`)

Produced from the files above by `scripts/derive_schemas.sh`, which expands the
FlatBuffers type aliases (`uint32` → `uint`, and the rest of the
`int8`/`uint64`/`float32` family) because [`flatbuffer`](https://hex.pm/packages/flatbuffer)
0.6.1 (MIT) rejects them. Seven fields in `freenet-stdlib` use `uint32`.

The transform is mechanical and CI re-runs it and fails on a diff, so the derived
copy cannot drift from the vendored original. Delete this mechanism once the alias
support lands upstream.

## Codec

There is **no generated Elixir** in this repository. `flatbuffer` reads the derived
schemas at compile time and specialises readers and writers into
`FreenetEx.Wire.ClientRequest` and `FreenetEx.Wire.HostResponse`.

Because this repository redistributes the schemas, the package is licensed
LGPL-3.0-or-later as a whole.
