# Examples

Runnable scripts, one per capability. Each is written to be copied: they use the
public API only, return tagged tuples, and never raise.

| Example | Shows |
|---|---|
| `get.exs` | one supervised client, a key, a tagged result |

```console
$ mix run examples/get.exs <64-hex-character-instance-id>
```

They need a running node — see [../docs/DEV_NODE.md](../docs/DEV_NODE.md) — and the
node URL comes from `FREENET_EX_NODE_URL` if you have moved it.

`test/examples_test.exs` runs the examples against a live node, so they cannot rot
into plausible-looking code that no longer works. That is the point of having
exactly one example per capability: it is cheap to keep true.
