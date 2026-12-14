# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- FlatBuffers wire codec generated from `freenet-stdlib` schemas
  (`FreenetEx.Wire.ClientRequest`, `FreenetEx.Wire.HostResponse`).
- `FreenetEx.bin_to_wire/1` and `FreenetEx.wire_to_bin/1` for converting between
  binaries and the codec's list-of-bytes representation.
- Round-trip, discriminator and verifier tests for `Get`, `GetResponse` and
  `PutResponse`.

## [0.1.0] - unreleased

Initial development. Not published to Hex.
