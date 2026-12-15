## What this changes

<!-- One paragraph. If it needs three, it is probably two pull requests. -->

## Why

<!--
Link the issue, or make the case. "Because the linter wanted it" is a fine
answer for a lint fix and not for an API change.
-->

## Checklist

- [ ] `mix precommit.fast` passes locally (format, `credo -a --strict`, compile-as-errors)
- [ ] `mix test` passes; `mix test --include node` too if this touches the wire layer
- [ ] New public functions return `{:ok, _}` or `{:error, _}` — nothing raises without a `!`
- [ ] Byte fields stay binaries above `FreenetEx.Wire` (no lists leaking into the API)
- [ ] Any new module calls `Flatbuffer.*` only through `FreenetEx.Wire.Codec`
- [ ] Docs updated where behaviour changed — `@moduledoc`, README, docs/DESIGN.md
- [ ] If this is an architectural decision, it is recorded (docs/DESIGN.md)
- [ ] `CHANGELOG.md` has an entry under `## [Unreleased]`

## How it was verified

<!--
Paste what you actually ran. A claim without output is a hope. If it touches the
wire format, say whether a live node accepted the frame.
-->

## Anything the reviewer should know

<!-- Trade-offs, things you tried and rejected, what you are unsure about. -->
