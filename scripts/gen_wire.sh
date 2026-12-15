#!/usr/bin/env bash
# Regenerate the FlatBuffers wire codec from the vendored schemas.
#
# Two invocations, one per root schema, because each schema includes common.fbs
# and the generator inlines included types into the namespace being generated.
# A single run cannot be used: both client_request.fbs and host_response.fbs
# declare a ClientResponse and a DelegateKey, so one namespace would silently
# overwrite the other's module.
#
# Never edit lib/freenet_ex/wire/ by hand — CI regenerates and diffs it.
set -euo pipefail

cd "$(dirname "$0")/.."

# The generator is a dev dependency, and its Mix task does not exist until deps
# are fetched and compiled. Failing with a clear message beats "task not found".
if ! mix help flatbuf.gen >/dev/null 2>&1; then
  echo "flatbuf.gen is unavailable — run 'mix deps.get && mix compile' first" >&2
  exit 1
fi

rm -rf lib/freenet_ex/wire

mix flatbuf.gen priv/fbs/client_request.fbs \
  --out lib \
  --wire-module FreenetEx.Wire.Helper \
  --namespace FreenetEx.Wire.ClientRequest

mix flatbuf.gen priv/fbs/host_response.fbs \
  --out lib \
  --wire-module FreenetEx.Wire.Helper \
  --namespace FreenetEx.Wire.HostResponse

echo "regenerated $(find lib/freenet_ex/wire -name '*.ex' | wc -l) files"
