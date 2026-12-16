#!/usr/bin/env bash
#
# Derive the schemas the codec compiles from the vendored originals.
#
# WHY THIS EXISTS: freenet-stdlib uses the FlatBuffers type ALIASES `uint32`
# (`StreamChunk.stream_id`, `request_id`, …). They are valid FlatBuffers — `flatc`
# accepts them — but `flatbuffer` 0.6.1 only knows the canonical short names, and
# fails to parse with {:type_not_found, "client_request.uint32"}.
#
# So: `priv/fbs/` stays byte-identical to upstream (provenance, ATTRIBUTION.md),
# and this script writes an equivalent copy with the aliases expanded into
# `priv/fbs/derived/`, which is what `FreenetEx.Wire.*` compiles. The transform is
# mechanical and CI re-runs it and diffs, so it cannot drift.
#
# Delete this whole mechanism once the alias support lands upstream: see
# https://github.com/jallum/flatbuffer/pull/19 (opened 2026-12-16). When a
# flatbuffer release with that change is available: bump the dependency, point
# @schema_dir at priv/fbs (not priv/fbs/derived), delete priv/fbs/derived and this
# script, and drop the "Derived files are up to date" step from CI.
set -euo pipefail

cd "$(dirname "$0")/.."

mkdir -p priv/fbs/derived

for f in priv/fbs/*.fbs; do
  sed -E \
    -e 's/\bint8\b/byte/g' \
    -e 's/\buint8\b/ubyte/g' \
    -e 's/\bint16\b/short/g' \
    -e 's/\buint16\b/ushort/g' \
    -e 's/\bint32\b/int/g' \
    -e 's/\buint32\b/uint/g' \
    -e 's/\bint64\b/long/g' \
    -e 's/\buint64\b/ulong/g' \
    -e 's/\bfloat32\b/float/g' \
    -e 's/\bfloat64\b/double/g' \
    "$f" > "priv/fbs/derived/$(basename "$f")"
done

echo "derived $(ls priv/fbs/derived/*.fbs | wc -l | tr -d ' ') schemas into priv/fbs/derived/"
