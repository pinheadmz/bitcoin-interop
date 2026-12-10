# Findings ledger

Every entry is an **interop finding**: a reproducible failure of a dependent
application caused by a bitcoind behavior change (RPC API or policy), verified
by the matrices in this repo. Findings survive until resolved upstream; the
daily analysis job refreshes the *last verified* links as new runs land.

Status legend: **open** (impacts released/latest code), **mitigated**
(worked around in our harness; upstream still wrong), **resolved** (upstream
fixed), **not impacted** (checked at release, passes).

---

## F1 — corepc: published crate models predate the shipped 32.x RPC surface

- **App:** [rust-bitcoin/corepc](https://github.com/rust-bitcoin/corepc)
  (`corepc-node` crate)
- **Pair:** corepc-node 0.12.0 (models = v30.2 schema) vs bitcoind **32.1**
- **First seen:** release matrix, 2026-12-07
- **Signature:** integration tests fail with unknown-field model errors —
  `coinbase_tx`, `last_inv_sequence`, `script_flags`, `vsize_adjusted`
  (memoscan/mempoolinfo/memorypool family ×4), `limitclustercount`; plus one
  assumeutxo fixture-hash pin (version-agnostic artifact).
- **Root cause (4 upstream API changes, all verified present in the tagged
  v32.1 source, not just master):**
  1. `getpeerinfo` `startingheight` removed — deprecated bitcoin/bitcoin#34197
     (2026-01-05), removed in #34796 (2026-03-12)
  2. `fullrbf` + per-tx `bip125-replaceable` removed behind
     `-deprecatedrpc=fullrbf` — bitcoin/bitcoin#34911 (merged 2026-04-27,
     milestone 32.0)
  3. `vsize_adjusted` no longer sigop-adjusted; new `vsize_bip141` —
     bitcoin/bitcoin#32800 (merged 2026-07-24)
  4. `last_block_announcement` conditionally absent (peer-stats sampling)
- **Failing runs:**
  [bitcoin-core-docker release run 47912328978](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47912328978) ·
  [confirmation run 47921119634](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47921119634) ·
  nightly master-matrix job 146782288078 (run
  [#18](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47863041954)),
  8 failures → same 4 API changes ·
  [bitcoin-interop nightly run 47929033777](https://github.com/pinheadmz/bitcoin-interop/actions/runs/47929033777)
  (job 147012429990), 8 `blockchain.rs` failures → same 4 API changes ·
  [bitcoin-interop nightly run 48097279188](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48097279188)
  (job 147587098432), same 8 `blockchain.rs` failures → same 4 API changes ·
  [bitcoin-interop nightly run 48370211667](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48370211667)
  (job 148540393699), 8 `blockchain.rs` failures (34 passed/8 failed):
  4× `vsize_adjusted`, 2× `last_block_announcement` (lib.rs:114:48),
  1× assumeutxo fixture-hash pin → same 4 API changes
- **Last verified:** 2026-12-10 (bitcoin-interop run 48370211667)
- **Status:** **open** — issue batch pending upstream

## F2 — lnd (v0.21.8-beta): harness expects replaced tx to leave mempool

- **App:** [lightningnetwork/lnd](https://github.com/lightningnetwork/lnd)
- **Pair:** lnd v0.21.8-beta (release tag) vs bitcoind **32.1**
- **First seen:** release matrix, 2026-12-07
- **Signature:** harness asserts an RBF-replaced transaction must vacate the
  miner's mempool and it never does —
  `expect txid <..> to be NOT found in mempool` (timeout) in 3 tests
  (`bumpfee`, `channel_force_close-anchor_restart`, `remote_signer-bump_fee`)
  + `open_channel_with_unstable_utxos` UTXO-count assert (both conflicting
  UTXOs visible). lnd **passes the same suite against bitcoind master**
  (nightly matrix), so this is release-vs-release mempool/replacement drift
  between 32.1 and current master.
- **Failing runs:**
  [release run 47912328978](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47912328978)
  (job 146953128294) ·
  [confirmation run 47921119634](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47921119634)
  (deterministic repro)
- **Status:** **open** — investigation candidate (32.1-vs-master mempolicy
  divergence); harness-side assert, upstream issue pending

## F3 — bitcoinjs-lib: regtest-server starts bitcoind with removed `-maxburnamount` flag

- **App:** [bitcoinjs/bitcoinjs-lib](https://github.com/bitcoinjs/bitcoinjs-lib)
  (regtest-server integration)
- **First seen:** master matrix, 2026-12-06
- **Signature:** bitcoind refuses to start (`-maxburnamount` no longer a
  startup option — removed from master, remains RPC-only per-call);
  additionally the service calls `sendrawtransaction` with named args
  (`maxfeerate`, `maxburnamount`), which no longer mix positionally.
- **Mitigation in our harness:** v6-migrate patcher routes the three call
  sites positionally `(hex, 0, 9)` — matrix green since
  [run #18](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47863041954).
- **Upstream evidence:** failed job 146766535244 (run
  [#16](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47858611854))
- **Status:** **mitigated** — upstream regtest-server/docs still launch with
  the dead flag; docs/compat note pending

## F4 — eclair (master): `encryptwallet` behind `-deprecatedrpc=encryptwallet`

- **App:** [ACINQ/eclair](https://github.com/ACINQ/eclair)
- **Root cause:** bitcoin/bitcoin#36387 (merged 2026-11-20) gates
  `encryptwallet` behind `-deprecatedrpc=encryptwallet`; eclair master's
  BitcoinCoreClientSpec hits RPC -32 at the call site.
- **Failing run (master matrix):** job logs within
  [run #8](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47237247347) era ·
  [bitcoin-interop nightly run 47929033777](https://github.com/pinheadmz/bitcoin-interop/actions/runs/47929033777)
  (job 147012430005): `BitcoinCoreClientSpec · "encrypt wallet"` →
  `JsonRPCError … Start bitcoind with the '-deprecatedrpc=encryptwallet' option (code: -32)` ·
  [bitcoin-interop nightly run 48097279188](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48097279188)
  (job 147587098348): same `BitcoinCoreClientSpec · "encrypt wallet"` →
  `JsonRPCError … (code: -32)` (eclair master 0.15.0-SNAPSHOT vs bitcoind master) ·
  [bitcoin-interop nightly run 48370211667](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48370211667)
  (job 148540393592): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` (eclair master
  0.15.0-SNAPSHOT vs bitcoind master; suite 2465 run / 3 failed / 6 canceled)
- **Last verified:** 2026-12-10 (bitcoin-interop run 48370211667; eclair
  master 0.15.0-SNAPSHOT vs bitcoind master)
- **Release check:** eclair **v0.14.8 has zero `encryptwallet` references** —
  release matrix runs green (runs
  [47912328978](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47912328978),
  [47921119634](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47921119634))
- **Status:** **not impacted at release** — applies to eclair master only

## F5 — eclair (master): dual-funding rejects `txaddoutput` with premature `txcomplete`

- **App:** [ACINQ/eclair](https://github.com/ACINQ/eclair)
- **Pair:** eclair master 0.15.0-SNAPSHOT vs bitcoind **master** (fails on
  bitcoind 31.x-era master images and current master alike)
- **First seen:** master matrix, 2026-12-06 (job logs confirmed as far back as
  2026-12-07 runs; absent from the filed findings until 2026-12-09)
- **Signature:** `InteractiveTxBuilderSpec` and
  `InteractiveTxBuilderWithEclairSignerSpec` ·
  `fund transaction with previous inputs (with new inputs)` —
  `c.isInstance(msg) was false expected class TxComplete, found class
  TxAddOutput (…,6,…)` at InteractiveTxBuilderSpec.scala:283, ×2 specs.
  Co-fails in the same job: F4 (`encrypt wallet`, ×1 spec; the signer-spec
  copy is canceled via shared fixture). Suite totals: 2462 passed / 3 failed
  / 6 canceled.
- **Failing runs:**
  [bitcoin-core-docker master-matrix job 146782288096](https://github.com/pinheadmz/bitcoin-core-docker/actions/jobs/146782288096)
  (run [#18](https://github.com/pinheadmz/bitcoin-core-docker/actions/runs/47863041954)) ·
  [bitcoin-interop nightly run 47929033777](https://github.com/pinheadmz/bitcoin-interop/actions/runs/47929033777)
  (job 147012430005) ·
  [bitcoin-interop nightly run 48097279188](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48097279188)
  (job 147587098348) ·
  [bitcoin-interop nightly run 48370211667](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48370211667)
  (job 148540393592), reproducible ×4 — `InteractiveTxBuilderSpec` and
  `InteractiveTxBuilderWithEclairSignerSpec` · "fund transaction with previous
  inputs (with new inputs)" → `TxComplete, found … TxAddOutput(…6,… 34-byte
  0x0020… script)` (signer-spec copy canceled via shared fixture)
- **Last verified:** 2026-12-10 (bitcoin-interop run 48370211667)
- **Status:** **open** — upstream issue pending
- **Root-cause hypothesis:** in the "previous inputs + new inputs" funding
  path, eclair master's remote peer answers `tx_add_output` where the
  initiating side expects `tx_complete` — a message-ordering/state regression
  in the dual-funding negotiation for the both-sides-contribute case,
  exercised only with 34-byte taproot funding scripts (0x0020/0x5120 witness
  programs); app-side, bitcoind-agnostic.

---

## Clean slate (no findings)

lnd master-vs-master (nightly, run #18), electrs (v0.12.1, both matrices),
rpc-bitcoin (fork main, both matrices), bitcoinjs (post-mitigation), eclair
v0.14.8 vs 32.1, matrix scaffold jobs (resolve/extract).
