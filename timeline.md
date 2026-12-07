# Timeline

Dates are America/Denver. Hashes are commits in the private `hyperevm-vault` repo (branch `testnet-deploy-prep`), all authored as `Grok Bot`. Notes are paraphrased from commit messages; no code is published here.

| Date | Commit | Milestone |
|---|---|---|
| 2026-11-23 | `27df267` | Scaffold: interfaces, skeleton contracts, smoke tests, precompile checklist (no deploy) |
| 2026-11-30 | `62fc305` | Applied write-path spike results: hard-wired CoreWriter action destinations, named API wallet required, seal-based pending-op reconcile. 29 tests |
| 2026-12-01 | `a130fdf` | SPEC v0.5: market-agnostic settlement, forced unwind with caller-supplied markets checked on-chain. 33 tests |
| 2026-12-03 | `ce38f5b` | Guardian may start a forced unwind before the payout deadline |
| 2026-12-03 | `0a05adc` | SPEC v0.6.1 made canonical in the repo |
| 2026-12-03 | `0f78d5b` | SPEC v0.7: read-only bot status feed for the owner dashboard |
| 2026-12-03 | `05e9755` | Draft SPEC for the open-source vault framework (this repo's [SPEC](specs/SPEC_oss_vault_framework.md)) |
| 2026-12-03 | `a6bf3b5`, `ed7efbd`, `39881e5` | SPEC v0.8, on-chain `allowlistCount` and `currentApiWallet`, 11 new tests |
| 2026-12-04 | `4b410c5` | Testnet deploy script (chain 998 only) |
| 2026-12-04 | `775876a` | Deploy-script wiring tests and a lifecycle invariant suite |
| 2026-12-04 | `e48b996` | Testnet deploy runbook and mainnet-gate checklist |
| 2026-12-04 | `100cff4`, `9f8bc4e`, `abbe54d` | SPEC v0.8.1 to v0.8.3, including the signing-key section revised after Happy's review ([reviews/](reviews/)) |
| 2026-12-05 | `65bbc89` | SPEC v0.8.4: standby trading-key rotation |
| 2026-12-06 | `d05ebc6` | Research memo on a two-venue options vault |
| 2026-12-06 | `0d0ef22` | Vault v0.8.5: Active and Standby named trading agents, 26 new tests plus agent invariants |
| 2026-12-06 | `aaa1924` | SPEC v0.8.5, runbook with a 1 h testnet timelock |
| 2026-12-06 | `242769f` | Review item L1 fixed: deploy script refuses placeholder roles on broadcast; two invariant failure files replayed |
| 2026-12-06 | `0537cfc` | Testnet experiment scripts and runbook gates prepared |
| 2026-12-06 | `cdda8fc` | **Testnet deployment record**: Timelock, Oracle, Vault v0.8.5 deployed to chain 998, leader seed deposited ([deployments/](deployments/testnet-998.md)) |
| 2026-12-06 | `36e53e7` | Review of v0.8.5 in progress |
| 2026-12-07 | `15fed12` | Further testnet lifecycle steps recorded (private) |

Notion board cards used as process evidence (see [process/](process/)): vault SPEC card created 2026-11-17; testnet spikes card created 2026-11-24; bot status feed card created 2026-12-03 (Done); testnet funding card created 2026-12-06 (Done); v0.8.6 card created 2026-12-06.
