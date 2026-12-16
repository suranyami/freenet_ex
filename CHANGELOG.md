# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `FreenetEx.Client`: one supervised WebSocket connection to a node's
  `/v1/contract/command`, with per-request timeouts and **identity-based response
  correlation** (the node answers in completion order, not request order — see
  docs/DESIGN.md).
- `FreenetEx.Client.get/3` returning `{:ok, %FreenetEx.GetResponse{}}` or
  `{:error, :not_found}`, and `request/3` as the raw-frame escape hatch.
- Public structs with typespecs: `ContractKey`, `GetResponse`, `PutResponse`,
  `NotFound`, `Error`, `UnknownResponse`.
- FlatBuffers codec compiled from Freenet's `.fbs` schemas at build time:
  `FreenetEx.Wire.ClientRequest`, `FreenetEx.Wire.HostResponse`,
  `FreenetEx.Wire.Codec` (the only module that calls the codec library, converting
  its raising API to tagged tuples), `FreenetEx.Wire.Bytes`.
- `scripts/derive_schemas.sh`: alias-normalised copies of the vendored schemas that
  the codec compiles, re-derived and diffed in CI.
- `examples/get.exs`, executed by `test/examples_test.exs` against a live node.
- `test/freenet_ex/architecture_test.exs`: the dependency rules, enforced.
- Nightly CI workflow running the `:node` suite against a pinned node.
- Software factory scaffolding: `CONTRIBUTING.md`, issue and pull request templates,
  `CODEOWNERS`, and docs: `ARCHITECTURE`, `DESIGN`, `CI`, `FACTORY`, `DEV_NODE`.

### Changed

- Codec is `flatbuffer` 0.6.1 rather than `flatbuf`; there is no generated Elixir in
  the repository any more.
- Decode results are hand-written structs instead of the codec's maps.

### Fixed

- A timed-out request no longer can receive a later response belonging to another
  request (correlation is on identity, with tombstones for expired slots).

## [0.1.0] - unreleased

Initial development. Not published to Hex.
