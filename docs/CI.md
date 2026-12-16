# CI

One job, six steps, in an order chosen so the cheapest failure fails first. Read it
as a triage ladder: the step that failed tells you what class of problem you have.

| Step | Failing here means | Reproduce |
|---|---|---|
| Check formatting | Styler rewrote something you did not format | `mix format`, commit |
| Compile (warnings as errors) | Dead code, unused variable, deprecated call | `mix compile --warnings-as-errors` |
| Credo (all checks, strict) | A real design/readability finding, or an architecture rule | `mix credo -a --strict` |
| Test | Behaviour changed, or a unit test was not updated | `mix test` |
| Derived files are up to date | `priv/fbs/derived` or the managed `AGENTS.md` section drifted | `./scripts/derive_schemas.sh && mix usage_rules.sync --yes` |
| Build docs | Broken `@doc` reference, missing module doc, bad link in an extra | `mix docs` |

## Job failure ≠ broken code

Two failures are never bugs in the change:

- **Derived files.** Someone edited a generated file, or re-vendored a schema
  without re-deriving. The fix is to run the script and commit, never to hand-edit
  the output.
- **Formatting.** Run `mix format`; do not argue with Styler in review.

## Nightly: the `:node` suite

`.github/workflows/nightly.yml` runs the `:node` tests once a night (19:17 UTC,
06:17 Sydney) and on demand (`gh workflow run nightly.yml`). It downloads the pinned
node, verifies its checksum, starts it on loopback, waits until it reports peers,
runs `mix test --include node`, and uploads the node's logs as an artifact when it
fails.

Two things that will bite anyone rebuilding that workflow:

- **Readiness is "has peers", not "port open".** The HTTP API answers within seconds
  of start; the node joins the ring after that. Measured locally: a node started 2 s
  earlier with 0 peers failed the suite 5/5; the same node reporting 3 peers answered
  in 3 s. The workflow polls the dashboard title for `N peers` before testing.
- **One node per host.** A second node collides on its UDP network port
  (`Failed to bind UDP socket to [::]:55683: Address in use`) and exits. Fine on a CI
  runner; means you cannot reproduce the nightly beside a running dev node without
  stopping it first.

## What CI does not run per pull request

The `:node`-tagged tests — anything that needs a running Freenet node — do not run
on pull requests. They are the tests that prove the wire format against the
reference implementation, and they are also the slowest and flakiest thing here:

- each negative `Get` is a 5-8 s network lookup, sometimes far longer on a busy node
- the correlation test holds two lookups in flight at once, so its duration is
  whatever the node's retry loops decide
- under load the suite has been observed to fail and then pass unchanged

Run them locally before touching `lib/freenet_ex/wire/`:

```console
$ mix test --include node
```

**Policy:** when the `:node` suite goes red without a code change, suspect the node
first (is it up? `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:7509/`), then
latency, then the test. Do not relax an assertion to make it green — the assertion is
the reason the test exists. The durable fix is a transport seam that lets correlation
be tested without a network, which is the highest-value piece of test infrastructure
still missing.

## Watching CI without watching CI

`gh run watch` on the command line, or the cron watcher described in
`docs/FACTORY.md`: a scheduled Hermes job that reports new issues, new pull requests
and red builds to Matrix, so triage is a read rather than a habit of refreshing a page.
