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
  1× assumeutxo fixture-hash pin → same 4 API changes ·
  [bitcoin-interop nightly run 48634259254](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48634259254)
  (job 149466483107), same 8 `blockchain.rs` failures (34 passed/8 failed) →
  same 4 API changes ·
  [bitcoin-interop nightly run 48876100922](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48876100922)
  (job 150305305919), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted`, 2× `last_block_announcement`, 1× missing `fullrbf`,
  1× assumeutxo fixture-hash pin) → same 4 API changes ·
  [bitcoin-interop nightly run 49018947058](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49018947058)
  (job 150775797442), same 8 `blockchain.rs` failures (34 passed/8 failed):
  4× `vsize_adjusted`, 2× `last_block_announcement` (lib.rs:114:48),
  1× missing `fullrbf`, 1× assumeutxo fixture-hash pin → same 4 API changes ·
  [bitcoin-interop nightly run 49395410135](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49395410135)
  (job 152030826568), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  lib.rs:114:48, 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  [bitcoin-interop nightly run 49684793343](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49684793343)
  (job 153043430189), same 8 `blockchain.rs` failures (34 passed/8 failed) →
  same 4 API changes ·
  [bitcoin-interop nightly run 50038587287](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50038587287)
  (job 154254760352), same 8 `blockchain.rs` failures (34 passed/8 failed) →
  same 4 API changes ·
  [bitcoin-interop nightly run 50278258576](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50278258576)
  (job 155077895036), same 8 `blockchain.rs` failures (34 passed/8 failed) →
  same 4 API changes ·
  [bitcoin-interop nightly run 50474856458](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50474856458)
  (job 155744008641), same 8 `blockchain.rs` failures (34 passed/8 failed):
  4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin →
  same 4 API changes ·
  2026-12-20 (run
  [50612286885](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50612286885),
  job 156171330138), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-21 (run
  [50796792906](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50796792906),
  job 156760863570), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-22 (run
  [51050498871](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51050498871),
  job 157621404953), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-23 (run
  [51323360037](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51323360037),
  job 158552219240), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-24 (run
  [51578324114](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51578324114),
  job 159414171001), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-25 (run
  [51779389520](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51779389520),
  job 160075293149), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-26 (run
  [51939163441](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51939163441),
  job 160585679877), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-27 (run
  [52100574954](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52100574954),
  job 161100486887), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-28 (run
  [52305214684](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52305214684),
  job 161762025464), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-29 (run
  [52524708928](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52524708928),
  job 162502981707), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-30 (run
  [52745957164](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52745957164),
  job 163250866587), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2026-12-31 (run
  [52965297815](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52965297815),
  job 163988010085), same 8 `blockchain.rs` failures (34 passed/8 failed)
  (4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin) →
  same 4 API changes ·
  2027-01-01 (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431),
  job 164561630129), same 8 `blockchain.rs` failures (34 passed/8 failed):
  4× `vsize_adjusted` unknown-field, 2× `last_block_announcement`
  (lib.rs:114:48), 1× missing `fullrbf`, 1× assumeutxo fixture-hash pin →
  same 4 API changes
- **Last verified:** 2027-01-01 (bitcoin-interop run 53141940431)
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
- **Note:** 2027-01-01 nightly (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431)):
  lnd passed all four tranches (4× "tranche N finished, tested 88-89 cases"
  → PASS), so the F2 signature was again not exercised — this is consistent
  with the F2 memo (lnd green in run 48634259254), not a fix confirmation.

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
  0.15.0-SNAPSHOT vs bitcoind master; suite 2465 run / 3 failed / 6 canceled) ·
  [bitcoin-interop nightly run 48634259254](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48634259254)
  (job 149466482992): `encrypt wallet` still fails under the F6 wholesale
  cascade (`Deprecated "replaceable" argument` ×534 dominates; 4
  encryptwallet hits) — eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  [bitcoin-interop nightly run 48876100922](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48876100922)
  (job 150305305992): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` again unmasked (2 failed +
  1 canceled copies), eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  [bitcoin-interop nightly run 49018947058](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49018947058)
  (job 150775797501): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` (2 failed + 1 canceled
  copies), eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  [bitcoin-interop nightly run 49395410135](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49395410135)
  (job 152030826323): `encrypt wallet` → `JsonRPCError … (code: -32)` again
  (2 failed + 1 canceled copies), eclair master 0.15.0-SNAPSHOT vs bitcoind
  master ·
  [bitcoin-interop nightly run 49684793343](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49684793343)
  (job 153043430366): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` (2 failed + 1 canceled
  copies), eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  [bitcoin-interop nightly run 50038587287](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50038587287)
  (job 154254760440): `encrypt wallet` → `JsonRPCError … (code: -32)` again
  (2 failed spec copies: BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec), eclair master 0.15.0-SNAPSHOT vs
  bitcoind master ·
  [bitcoin-interop nightly run 50278258576](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50278258576)
  (job 155077895020): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` (2 failed + 2 canceled
  copies), eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  run
  [50474856458](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50474856458)
  (job 155744008608): 0 `encrypt wallet` hits — signature absent, but the
  eclair suite aborted early (wallet-datadir clash, code -4), so this is
  not a green confirmation ·
  2026-12-20 (run
  [50612286885](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50612286885),
  job 156171330112): `BitcoinCoreClientSpec.scala:77` "encrypt wallet" →
  `JsonRPCError: DEPRECATION WARNING … (code: -32)` back unmasked
  (2 failed + 2 canceled copies; suite completed: 2168 passed / 297 failed /
  6 canceled), eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  2026-12-22 (run
  [51050498871](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51050498871),
  job 157621405136): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec.scala:77 +
  BitcoinCoreClientWithEclairSignerSpec) + 2 canceled copies; suite completed
  (2168 passed / 297 failed / 6 canceled), eclair master 0.15.0-SNAPSHOT vs
  bitcoind master ·
  2026-12-23 (run
  [51323360037](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51323360037),
  job 158552219334): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec fixture) + 2 canceled copies, eclair
  master 0.15.0-SNAPSHOT vs bitcoind master ·
  2026-12-24 (run
  [51578324114](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51578324114),
  job 159414171043): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec copies) + 2 canceled; suite `*** 297
  TESTS FAILED ***` under the F6 cascade, eclair master 0.15.0-SNAPSHOT vs
  bitcoind master ·
  2026-12-25 (run
  [51779389520](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51779389520),
  job 160075293187): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec copies) + 2 canceled; suite `*** 297
  TESTS FAILED ***` under the F6 cascade, eclair master 0.15.0-SNAPSHOT vs.
  bitcoind master ·
  2026-12-26 (run
  [51939163441](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51939163441),
  job 160585679887): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec copies) + 2 canceled; suite `*** 297
  TESTS FAILED ***` under the F6 cascade, eclair master 0.15.0-SNAPSHOT vs.
  bitcoind master ·
  2026-12-27 (run
  [52100574954](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52100574954),
  job 161100486991): `encrypt wallet` → `JsonRPCError: DEPRECATION WARNING …
  (code: -32)` x2 failed (BitcoinCoreClientSpec FAILED +
  BitcoinCoreClientWithEclairSignerSpec CANCELED via signer fixture) +
  1 canceled; suite aborted before total in `ZmqWatcherSpec` (bitcoind
  port-bind race, 15-min `waitForBitcoindUp` timeout — harness flake,
  not part of the signature), eclair master 0.15.0-SNAPSHOT vs. bitcoind
  master ·
  2026-12-29 (run
  [52524708928](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52524708928),
  job 162502981609: `encrypt wallet` ×2 failed + ×2 canceled copies —
  BitcoinCoreClientSpec FAILED + BitcoinCoreClientWithEclairSignerSpec via
  signer fixture; suite completed 2168 passed / 297 failed / 6 canceled,
  eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  2026-12-30 (run
  [52745957164](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52745957164),
  job 163250866475: `encrypt wallet` ×2 failed + ×2 canceled copies —
  BitcoinCoreClientSpec FAILED + BitcoinCoreClientWithEclairSignerSpec via
  signer fixture; suite completed 2168 passed / 297 failed / 6 canceled,
  eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  2026-12-31 (run
  [52965297815](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52965297815),
  job 163988010137: `encrypt wallet` ×2 failed + ×2 canceled copies —
  BitcoinCoreClientSpec + BitcoinCoreClientWithEclairSignerSpec via signer
  fixture; suite completed 2168 passed / 297 failed / 6 canceled,
  eclair master 0.15.0-SNAPSHOT vs bitcoind master ·
  2027-01-01 (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431),
  job 164561630089: `encrypt wallet` ×2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec copy canceled via signer fixture) +
  ×2 additional cancel marks; 0x0020 grep hits counted in the raw log are
  hex-noise false positives, not present in any failing assertion — suite
  completed 2168 passed / 297 failed / 6 canceled, eclair master
  0.15.0-SNAPSHOT vs bitcoind master
- **Last verified:** 2027-01-01 (bitcoin-interop run 53141940431, job
  164561630089: `encrypt wallet` ×2 failed (BitcoinCoreClientSpec +
  BitcoinCoreClientWithEclairSignerSpec copy canceled via signer fixture),
  suite completed 2168 passed / 297 failed / 6 canceled, eclair master
  0.15.0-SNAPSHOT vs bitcoind master)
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
  0x0020… script)` (signer-spec copy canceled via shared fixture) ·
  [bitcoin-interop nightly run 48634259254](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48634259254)
  (job 149466482992): both specs still fail but the original `TxAddOutput`
  assertion is now MASKED by the F6 bip125 deprecation cascade (0
  `TxAddOutput` hits in the log; failure count 3 → 594) — can't confirm or
  refute the eclair-side regression from this run ·
  [bitcoin-interop nightly run 48876100922](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48876100922)
  (job 150305305992): `InteractiveTxBuilderSpec`/"fund transaction with
  previous inputs (with new inputs)" still fails, still MASKED by F6
  (0 `TxAddOutput` hits; failure surfaces as F6's `replaceable` -32 from
  `BitcoindService.sendToAddress`) ·
  [bitcoin-interop nightly run 49018947058](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49018947058)
  (job 150775797501): same "(with new inputs)" spec copy fails ×2, still
  MASKED by F6 (0 `TxAddOutput` hits; failure surfaces as F6's
  `replaceable` -32 from `BitcoindService.sendToAddress`) ·
  [bitcoin-interop nightly run 49395410135](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49395410135)
  (job 152030826323): "(with new inputs)" spec copy still fails ×2, still
  MASKED by F6 (0 `TxAddOutput` hits) ·
  [bitcoin-interop nightly run 49684793343](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49684793343)
  (job 153043430366): "(with new inputs)" spec copy (InteractiveTxBuilderSpec,
  fails in fixture via addUtxo F6 -32) ×4 across spec copies, still MASKED by
  F6 (0 `TxAddOutput` hits) ·
  [bitcoin-interop nightly run 50038587287](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50038587287)
  (job 154254760440): "(with new inputs)" spec copy still fails ×2, still
  MASKED by F6 (0 `TxAddOutput` hits) ·
  [bitcoin-interop nightly run 50278258576](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50278258576)
  (job 155077895020): "(with new inputs)" spec copy fails ×4 across spec
  copies, still MASKED by F6 (0 `TxAddOutput` hits; failure surfaces as F6's
  `replaceable` -32 from `InteractiveTxBuilderSpec.addUtxo`) ·
  run
  [50474856458](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50474856458)
  (job 155744008608): 0 `TxAddOutput` hits — "(with new inputs)" copy did not
  surface; eclair suite RUN ABORTED early (wallet-datadir clash, code -4) —
  still can't confirm or refute ·
  2026-12-20 (run
  [50612286885](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50612286885),
  job 156171330112): 0 `TxAddOutput` hits — "(with new inputs)" copies (×2,
  incl. splice variant) fail again surfacing as F6's `replaceable` -32 from
  `InteractiveTxBuilderSpec.addUtxo` (suite 2168/297/6) — still MASKED,
  can't confirm or refute ·
  2026-12-22 (run
  [51050498871](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51050498871),
  job 157621405136): "(with new inputs)" copies (regular + splice variant,
  ×4 failures across spec copies) fail again surfacing as F6's `replaceable`
  -32 from `InteractiveTxBuilderSpec.addUtxo` (0 `TxAddOutput` hits) — still
  MASKED, can't confirm or refute ·
  2026-12-23 (run
  [51323360037](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51323360037),
  job 158552219334): "(with new inputs)" copies (regular + splice variants,
  ×6 failures) fail again surfacing as F6's `replaceable` -32 from
  `InteractiveTxBuilderSpec.addUtxo` (0 `TxAddOutput` hits) — still MASKED,
  can't confirm or refute ·
  2026-12-24 (run
  [51578324114](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51578324114),
  job 159414171043): "(with new inputs)" copies (regular + splice variants,
  ×6 failures) fail again surfacing as F6's `replaceable` -32 (0
  `TxAddOutput` hits) — still MASKED, can't confirm or refute ·
  2026-12-25 (run
  [51779389520](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51779389520),
  job 160075293187): "(with new inputs)" copies (regular + splice variants,
  ×8 FAILED/CANCELED lines) fail again surfacing as F6's `replaceable` -32
  (0 `TxAddOutput` hits) — still MASKED, can't confirm or refute ·
  2026-12-26 (run
  [51939163441](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51939163441),
  job 160585679887): "(with new inputs)" copies (regular + splice variants,
  ×4) fail again surfacing as F6's `replaceable` -32 from
  `InteractiveTxBuilderSpec.addUtxo` (0 `TxAddOutput` hits) — still MASKED,
  can't confirm or refute ·
  2026-12-27 (run
  [52100574954](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52100574954),
  job 161100486991): "(with new inputs)" copies (regular + splice variants,
  ×6 FAILED/CANCELED lines) fail again surfacing as F6's `replaceable` -32
  (0 `TxAddOutput` hits) — still MASKED, can't confirm or refute ·
  2026-12-28 (run
  [52305214684](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52305214684),
  job 161762025405): "(with new inputs)" copies (regular + splice variants,
  ×8 FAILED lines) fail again surfacing as F6's `replaceable` -32 from
  `InteractiveTxBuilderSpec.addUtxo` (0 `TxAddOutput` hits) — still MASKED,
  can't confirm or refute ·
  2026-12-29 (run
  [52524708928](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52524708928),
  job 162502981609): "(with new inputs)" copies fail again (×4 FAILED lines,
  regular + signer-spec copies; the 34-byte-script variant was not exercised
  in this run) surfacing as F6's `replaceable` -32 (0 `TxAddOutput` hits) —
  still MASKED, can't confirm or refute ·
  2026-12-30 (run
  [52745957164](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52745957164),
  job 163250866475): "(with new inputs)" copies fail again (×4 FAILED lines
  across spec copies, surfacing as F6's `replaceable` -32 from
  `InteractiveTxBuilderSpec.addUtxo`; 0 `TxAddOutput` hits, 0 `0x0020` script
  hits) — still MASKED, can't confirm or refute ·
  2026-12-31 (run
  [52965297815](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52965297815),
  job 163988010137): "(with new inputs)" copies fail again (×8 FAILED lines,
  regular + splice variants across spec copies, surfacing as F6's
  `replaceable` -32; 0 `TxAddOutput` hits) — still MASKED, can't confirm or
  refute ·
  2027-01-01 (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431),
  job 164561630089): "(with new inputs)" copies fail again (×4 FAILED lines,
  regular + splice variants across spec copies; the 34-byte 0x0020 script
  variant was not exercised in this run) — still MASKED by F6's `replaceable`
  -32 from `InteractiveTxBuilderSpec.addUtxo` (0 `TxAddOutput` hits in failing
  assertions), can't confirm or refute
- **Last verified:** 2027-01-01 (masked; original signature last confirmed
  2026-12-10, run 48370211667)
- **Status:** **open** — upstream issue pending (masked by F6 as of
  2026-12-11)
- **Root-cause hypothesis:** in the "previous inputs + new inputs" funding
  path, eclair master's remote peer answers `tx_add_output` where the
  initiating side expects `tx_complete` — a message-ordering/state regression
  in the dual-funding negotiation for the both-sides-contribute case,
  exercised only with 34-byte taproot funding scripts (0x0020/0x5120 witness
  programs); app-side, bitcoind-agnostic.

---

## F6 — eclair (master): wholesale cascade from bitcoind deprecating `sendrawtransaction`'s `replaceable` argument

- **App:** [ACINQ/eclair](https://github.com/ACINQ/eclair)
- **Pair:** eclair master 0.15.0-SNAPSHOT vs bitcoind **master**
- **First seen:** master matrix, 2026-12-10
- **Signature:** eclair integration suite collapse from ~3 failed (2026-12-09,
  run 48370211667) to **594 `*** FAILED ***`** (run 48634259254) after
  bitcoind master removed/began hard-erroring the `replaceable` argument of
  `sendrawtransaction`: `JsonRPCError: Deprecated "replaceable" argument
  passed. Run with -deprecatedrpc=bip125 (code: -32)` ×534 in the job log.
  Eclair's NodeRpcClient passes `replaceable` on funding/broadcast calls, so
  nearly every funding→broadcast path fails. F4 and F5 still co-fail inside
  this cascade.
- **Failing runs:**
  [bitcoin-interop nightly run 48634259254](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48634259254)
  (job 149466482992): ×534 ·
  [bitcoin-interop nightly run 48876100922](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48876100922)
  (job 150305305992): ×490 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 (code: -32)`), suite 2168 passed / 297 failed /
  6 canceled — still open ·
  [bitcoin-interop nightly run 49018947058](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49018947058)
  (job 150775797501): ×492 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2166 passed / 299 failed / 6 canceled — still open ·
  [bitcoin-interop nightly run 49395410135](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49395410135)
  (job 152030826323): ×492 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  `*** 297 TESTS FAILED ***` — still open ·
  [bitcoin-interop nightly run 49684793343](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49684793343)
  (job 153043430366): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  `*** 297 TESTS FAILED ***` — still open ·
  [bitcoin-interop nightly run 50038587287](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50038587287)
  (job 154254760440): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`) —
  still open ·
  [bitcoin-interop nightly run 50278258576](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50278258576)
  (job 155077895020): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled — still open ·
  [bitcoin-interop nightly run 50474856458](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50474856458)
  (job 155744008608): ×8 — all from `InteractiveTxBuilderSpec.addUtxo`
  (`Deprecated "replaceable" argument passed. Run with -deprecatedrpc=bip125
  startup option to use it. (code: -32)`); count far below the usual ~500+
  only because the suite **RUN ABORTED** early (harness wallet-datadir
  clash, code -4) — cascade still open ·
  2026-12-20 (run
  [50612286885](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50612286885),
  job 156171330112): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled — still open ·
  2026-12-22 (run
  [51050498871](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51050498871),
  job 157621405136): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled — still open ·
  2026-12-23 (run
  [51323360037](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51323360037),
  job 158552219334): ×492 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  `*** 297 TESTS FAILED ***` — still open ·
  2026-12-24 (run
  [51578324114](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51578324114),
  job 159414171043): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  `*** 297 TESTS FAILED ***` (594 `*** FAILED ***` marks, 12 canceled) —
  still open ·
  2026-12-25 (run
  [51779389520](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51779389520),
  job 160075293187): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  `*** 297 TESTS FAILED ***` (594 `*** FAILED ***` marks, 12 canceled) —
  still open ·
  2026-12-27 (run
  [52100574954](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52100574954),
  job 161100486991): ×265 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`, 295
  `*** FAILED ***` marks) — count below the usual ~500 only because the
  suite aborted in `ZmqWatcherSpec` before totals (bitcoind port-bind race,
  15-min `waitForBitcoindUp` timeout — harness flake); F4 co-failure visible
  (encrypt wallet FAILED + signer copy CANCELED) — still open ·
  2026-12-28 (run
  [52305214684](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52305214684),
  job 161762025405): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled, no harness flake today — still open ·
  2026-12-29 (run
  [52524708928](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52524708928),
  job 162502981609): ×537 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled, no harness flake today — still open ·
  2026-12-30 (run
  [52745957164](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52745957164),
  job 163250866475): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled, no harness flake today — still open ·
  2026-12-31 (run
  [52965297815](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52965297815),
  job 163988010137): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled, no harness flake today — still open ·
  2027-01-01 (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431),
  job 164561630089): ×534 (`Deprecated "replaceable" argument passed. Run
  with -deprecatedrpc=bip125 startup option to use it. (code: -32)`), suite
  2168 passed / 297 failed / 6 canceled, no harness flake today — still open
- **Last verified:** 2027-01-01 (bitcoin-interop run 53141940431)
- **Status:** **open**
- **Root-cause hypothesis:** bitcoind master (bitcoin/bitcoin PR converting
  bip125 opt-in-replaceability RPC args to `-deprecatedrpc=bip125`) turned the
  previously warning-only `replaceable` argument into an RPC error (code -32);
  eclair master's `NodeRpcClient` still sends it unconditionally → every
  funding/broadcast RPC fails. Fix is app-side (drop the argument or gate it),
  or CI images could enable `-deprecatedrpc=bip125` transitionally.

---

## F7 — bitcoinjs-lib: regtest-server HTTP bridge returns 400 to every broadcast on new bitcoind master

- **App:** [bitcoinjs-lib](https://github.com/bitcoinjs/bitcoinjs-lib)
- **Pair:** bitcoinjs master vs bitcoind **master** (green on the same code
  against bitcoind 32.x in the Dec-10 release matrix)
- **First seen:** master matrix, 2026-12-10
- **Signature:** all 45 "broadcast via 3PBP" mocha tests fail with
  `Error: Bad Request` from the regtest-server JSON-RPC-over-HTTP bridge
  (`dhttp/200.js:9`); startup, mining, and offline tests all pass. Final
  mocha summary: 20 passing / 45 failing. The only `sendrawtransaction`-touching path errors out — server
  stdout shows no crash, so the 400s are the bridge relaying a bitcoind RPC
  rejection (consistent with the same F6 `replaceable`-argument removal: the
  bridge's broadcast path triggers it) rather than a harness wiring failure.
- **Failing runs:**
  [bitcoin-interop nightly run 48634259254](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48634259254)
  (job 149466483111) ·
  [bitcoin-interop nightly run 48876100922](https://github.com/pinheadmz/bitcoin-interop/actions/runs/48876100922)
  (job 150305305907), identical 20 passing / 45 failing, all `Bad Request` ·
  [bitcoin-interop nightly run 49018947058](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49018947058)
  (job 150775797429), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — all broadcast-via-3PBP tests ·
  [bitcoin-interop nightly run 49395410135](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49395410135)
  (job 152030826336), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` — unchanged ·
  [bitcoin-interop nightly run 49684793343](https://github.com/pinheadmz/bitcoin-interop/actions/runs/49684793343)
  (job 153043430386), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  [bitcoin-interop nightly run 50038587287](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50038587287)
  (job 154254760296), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  [bitcoin-interop nightly run 50278258576](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50278258576)
  (job 155077894898), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  [bitcoin-interop nightly run 50474856458](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50474856458)
  (job 155744008688), identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-20 (run
  [50612286885](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50612286885),
  job 156171330168): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-21 (run
  [50796792906](https://github.com/pinheadmz/bitcoin-interop/actions/runs/50796792906),
  job 156760863663): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-22 (run
  [51050498871](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51050498871),
  job 157621405006): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-23 (run
  [51323360037](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51323360037),
  job 158552219377): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-24 (run
  [51578324114](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51578324114),
  job 159414171082): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-25 (run
  [51779389520](https://github.com/pinheadmz/bitcoin-interop/actions/runs/51779389520),
  job 160075293195): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-27 (run
  [52100574954](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52100574954),
  job 161100486943): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-28 (run
  [52305214684](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52305214684),
  job 161762025370): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-29 (run
  [52524708928](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52524708928),
  job 162502981614): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-30 (run
  [52745957164](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52745957164),
  job 163250866558): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2026-12-31 (run
  [52965297815](https://github.com/pinheadmz/bitcoin-interop/actions/runs/52965297815),
  job 163988010128): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged ·
  2027-01-01 (run
  [53141940431](https://github.com/pinheadmz/bitcoin-interop/actions/runs/53141940431),
  job 164561630193): identical 20 passing / 45 failing, 45×
  `Error: Bad Request` from `dhttp/200.js:9` — unchanged
- **Last verified:** 2027-01-01 (bitcoin-interop run 53141940431)
- **Status:** **open**
- **Root-cause hypothesis:** same bitcoind-master bip125 deprecation as F6
  hitting the regtest-server bridge's `sendrawtransaction` call (which passes
  `replaceable`/maxfeerate args the new master rejects) — both new Dec-10
  failures share one upstream trigger.

---

## Clean slate (no findings)

lnd master-vs-master (nightly; passed again 2027-01-01, run 53141940431),
electrs (v0.12.1, both matrices),
rpc-bitcoin (fork main, both matrices), eclair v0.14.8 vs 32.1, matrix
scaffold jobs (resolve/extract). bitcoinjs remains green vs bitcoind 32.x
(release matrix) but now fails on master via F7; lnd green in 48634259254
(F2 signature requires specific replaced-tx mempool scenario, not exercised
there since the lnd job passed).
