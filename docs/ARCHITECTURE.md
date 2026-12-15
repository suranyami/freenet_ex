# Architecture

Four layers, one direction. The rule is small enough to hold in your head, and
`test/freenet_ex/architecture_test.exs` fails the build when it stops holding.

```
        ┌──────────────────────────────────────────────┐
        │  FreenetEx           facade, types, docs     │
        ├──────────────────────────────────────────────┤
        │  FreenetEx.Client    one connection,         │
        │                      correlation, timeouts  │
        ├──────────────────────────────────────────────┤
        │  FreenetEx.* structs GetResponse, NotFound,  │
        │                      Error, ContractKey, …   │
        ├──────────────────────────────────────────────┤
        │  FreenetEx.Wire      the codec. FlatBuffers, │
        │                      byte vectors, schema    │
        └──────────────────────────────────────────────┘
                    depends on →  (never ←)
```

Nothing above `FreenetEx.Wire` knows that FlatBuffers exists. Nothing below it
knows that a socket exists. A change inside one layer compiles without the others.

## The rules, and what enforces each

| Rule | Why | Enforced by |
|---|---|---|
| Only `FreenetEx.Wire.Codec` calls `Flatbuffer.*` | The codec throws on a bad value and can raise on a truncated buffer. One module converts that to tagged tuples, so no caller needs `try`. | `architecture_test.exs` |
| Only `FreenetEx.Wire.Bytes` converts byte vectors | FlatBuffers models `[ubyte]` as lists of integers. That is a wire detail; the API deals in binaries. | `architecture_test.exs` |
| No `IO.puts` / `IO.inspect` in `lib/` | Library code logs or returns; it never prints. | `architecture_test.exs` |
| Public functions return tagged tuples | A caller's typo should not take down a supervision tree. | `architecture_test.exs` + review |
| Responses are matched by identity, not position | The node answers in completion order. | `client_test.exs` (live node) |

## Where a new capability goes

Ask these in order; the first "yes" decides.

1. **Is it a frame the node accepts or sends?** → `FreenetEx.Wire` (a builder
   function or a decode clause), plus a struct if it becomes public.
2. **Is it a way of driving the connection** — retry, correlation, timeout,
   reconnect? → `FreenetEx.Client`.
3. **Is it a public type or a convenience a caller would otherwise rewrite?** →
   `FreenetEx.*` struct or the facade.
4. **Otherwise it is the caller's application.** The rule of thumb: if it can be
   written in twenty lines against this API, it does not belong here — the
   library's value is the protocol, not a framework on top of it.

## What is deliberately absent

- **No caching, connection pooling, or retry policy.** One process, one socket;
  supervision belongs to the caller, and a retry that hides a `:not_found` for
  eight seconds is worse than an error the caller can see.
- **No contract-state interpretation.** State is opaque bytes; what it means is
  the contract's business.
- **No delegate or key management.** Delegates hold secrets, and secret handling
  is the last thing that should live in a transport library.
- **No base58 helpers yet** — when they arrive they are a parser with known
  vectors, not a new layer.

## Why this is small

Freenet's client API is one WebSocket and about a dozen frames. A bigger
architecture would be a claim that the protocol is more complicated than it is.
