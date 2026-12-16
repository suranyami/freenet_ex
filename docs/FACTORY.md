# The factory

How this repository is meant to be maintained: one person defines the architecture
and the bar, and the repository enforces as much of it as it can without a human.

The maintainer's job is not writing most of the code. It is:

1. **Architecture** — a dependency direction small enough to hold in your head, and
   mechanically enforced so it cannot drift. → [`ARCHITECTURE.md`](ARCHITECTURE.md),
   `test/freenet_ex/architecture_test.exs`
2. **The bar** — what a change has to be, written down before it is needed. →
   [`../CONTRIBUTING.md`](../CONTRIBUTING.md), the pull request template
3. **Review** — issues and pull requests read against that bar, with nits separated
   from blockers. → `.github/ISSUE_TEMPLATE/`, `.github/pull_request_template.md`
4. **CI triage** — knowing what a red build means before looking. → [`CI.md`](CI.md)
5. **Canonical examples and documentation** — one example per capability, executed
   by the suite; docs written for a human to enjoy and an agent to follow. →
   `examples/`, [`ARCHITECTURE.md`](ARCHITECTURE.md), `AGENTS.md`

## The loop

```
issue ──▶ proposal (architectural? write it down first)
      ──▶ pull request (template asks for the four things review needs)
      ──▶ gate (format, credo -a --strict, compile-as-errors, unit tests)
      ──▶ review against CONTRIBUTING's bar, in order
      ──▶ merge ──▶ release (CHANGELOG, version, hex)
```

Two properties matter more than the shape of the loop:

- **The gate is cheap and always runs.** The pre-commit hook takes seconds, so
  nobody reaches for `--no-verify`. A heavy gate on commit gets bypassed, and a
  bypassed gate is worse than a fast one.
- **Nothing normative lives only in a review comment.** If a review says the same
  thing twice, it belongs in `CONTRIBUTING.md`, an architecture test, or a custom
  Credo check. Comments are not inherited by the next contributor; files are.

## What is automated, and what deliberately is not

| Automated | Deliberately human |
|---|---|
| Formatting, linting, compiler strictness | Whether a capability belongs in the library at all |
| The dependency rule (architecture tests) | The shape of a new public API |
| Example correctness (executed by the suite) | Whether an example is the *canonical* way to do it |
| Schema-derivation drift | Whether a dependency is worth its weight |
| Docs build | Whether the docs inspire anyone |

The right-hand column is the job. Anything that appears there twice is a signal to
automate it or write it down.

## Watching without refreshing

Triage should be a read, not a habit. The intended setup is a scheduled Hermes job
that checks the repository (new issues, new pull requests, red runs) and reports to
Matrix with links — the same pattern as the existing cron jobs on `itx`. Nothing in
this repository depends on it; it changes how quickly a red build is noticed, not
whether it is correct.

## Known gaps

Honest list, so it does not get rediscovered as a surprise:

- **No transport seam.** Correlation and timeout behaviour are tested only against a
  live node, which makes those tests slow and occasionally flaky. A seam that injects
  frames would make the hardest behaviour deterministic — the highest-value test
  work outstanding.
- **The `:node` suite runs nightly, not per pull request.** See [`CI.md`](CI.md): a
  pinned node, a peer-readiness wait, and node logs as an artifact on failure. Per-PR
  it stays manual, because it is slow and network-bound.
- **No decision records beyond `DESIGN.md`.** That file is "decisions and their
  rejected alternatives", which is an ADR log in one place. Split it into numbered
  ADRs if it outgrows a page.
- **No release automation.** `mix hex.build` is verified in CI; publishing is manual
  until the API stabilises.
