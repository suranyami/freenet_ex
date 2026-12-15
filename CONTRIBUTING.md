# Contributing

This library is small on purpose. The maintainer's job is to keep it that way:
a clean dependency direction, one obvious way to do each thing, and documentation
that a human enjoys and an agent can follow.

Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) before proposing a change that
adds a module, and [docs/DESIGN.md](docs/DESIGN.md) before proposing one that
reverses a decision.

## Before you open a pull request

```console
$ mix precommit.fast      # format, credo -a --strict, compile --warnings-as-errors
$ mix test                # unit tests, no node needed
$ mix test --include node # if you touched the wire layer; needs a node
```

`scripts/setup-githooks.sh` wires those to git hooks so the fast gate runs on
every commit.

## The bar

A pull request is reviewed against these, in this order:

1. **Does it belong in the library?** The boundary is in `docs/ARCHITECTURE.md`.
   A capability a caller could implement in twenty lines belongs in the caller.
2. **Are errors values?** Public functions return `{:ok, _}` or `{:error, _}`. A
   function that raises must be `!`-suffixed and say so in its docs.
3. **Does the dependency direction hold?** `FreenetEx.Wire` is the only layer that
   may speak FlatBuffers or handle list-of-bytes vectors, and
   `test/freenet_ex/architecture_test.exs` enforces it.
4. **Is it tested against the thing it talks to?** For wire changes that means a
   live node, not a round-trip against ourselves. `:node`-tagged tests exist for
   this; add to them.
5. **Is the documentation true afterwards?** A behaviour change that leaves a
   `@moduledoc` lying is a regression, because the docs are the interface.

Nits — naming, formatting, comment wording — are not blockers and are fixed in
review or by `mix format`. Do not spend a round trip on them.

## Commits

Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`). The body
says *why*, and names the alternative that was rejected. `refactor!` when a
public API changes.

## Proposing an architectural change

Open an issue with the `proposal` label before writing code. Decisions are
recorded in `docs/DESIGN.md` with the alternative that was rejected and the
reason, so a future reader can tell a choice from an oversight.
