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

These files are **not modified**. `scripts/gen_wire.sh` regenerates the codec from
them; CI fails when the committed output drifts from a fresh regeneration.

## Generated code (`lib/freenet_ex/wire/`)

Produced by [`flatbuf`](https://hex.pm/packages/flatbuf) (Apache-2.0) from the
schemas above. Every generated file carries a `Do not edit` notice.

Because this repository redistributes the schemas, the package is licensed
LGPL-3.0-or-later as a whole.
