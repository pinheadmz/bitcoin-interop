# bitcoin-interop

Continuous integration machine that tests **Bitcoin Core (`bitcoind`) against the
real applications that depend on it** — lightning nodes, indexers, RPC clients,
libraries — and treats every failure as a candidate *interoperability finding*,
not a test bug.

Two matrices run here:

| Workflow | Trigger | bitcoind side | App side |
|----------|---------|---------------|----------|
| [`matrix.yml`](.github/workflows/matrix.yml) | **Nightly** (04:30 UTC) + manual | `bitcoin/bitcoin:master` docker snapshot (binaries + `/nix` closure) | each app at its **development tip** |
| [`matrix-release.yml`](.github/workflows/matrix-release.yml) | **Tag pushes** | **latest official release** of bitcoin/bitcoin, resolved at runtime | each app at its **latest release tag** |

Applications covered: [lnd](https://github.com/lightningnetwork/lnd),
[electrs](https://github.com/romanz/electrs), [eclair](https://github.com/ACINQ/eclair),
[corepc](https://github.com/rust-bitcoin/corepc), [bitcoinjs-lib](https://github.com/bitcoinjs/bitcoinjs-lib)
(its regtest-server integration), and [rpc-bitcoin](https://github.com/pinheadmz/rpc-bitcoin).

## The doctrine

**master-to-master and release-to-release breakage is the signal.** When a
newly-released bitcoind changes RPC or policy behavior and a dependent app
fails as a result, that is a real compatibility finding: the app layer is
stratified against an older RPC surface, and users upgrading bitcoind will hit
it. Findings are recorded in **[FINDINGS.md](FINDINGS.md)** with links to the
failing CI runs that produced them.

Harness-only failures (network flake, runner quota, mis-wiring) are *not*
findings — they are fixed or re-run. A failure is a finding when it reproduces
across runs and traces to a bitcoind behavior change.

## How it works

1. **bitcoind** is extracted from the official docker image
   (`bitcoin/bitcoin:master` nightly snapshot, or the latest release image on
   tag builds) — never compiled here, always the exact bits users run.
2. **Each app job** checks out the fork/release, wires the extracted bitcoind
   through the app's own test harness, and runs the upstream test suite
   unchanged.
3. Failures are triaged against the findings ledger. New reproducible
   bitcoind-attributable failures get a finding entry; entries are refreshed
   by the daily analysis job.

Ledger: **[FINDINGS.md](FINDINGS.md)**

## History

Developed and validated in
[pinheadmz/bitcoin-core-docker](https://github.com/pinheadmz/bitcoin-core-docker)
(nightly matrix runs #1–#18, release matrix runs
[47912328978](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47912328978)
and [47921119634](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47921119634));
this repo carries the matrices forward standalone.

## License

MIT — see [LICENSE](LICENSE).
