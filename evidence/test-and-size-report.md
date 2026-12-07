# Test and size report

Source: the private repo, branch `testnet-deploy-prep`, source files as of commit `cdda8fc` (the same `src/`, `test/` and `script/` as the deployed v0.8.5 code). Run on 2026-12-07 with Foundry `forge 1.10.0`, solc 0.8.28, EVM `cancun`, optimizer 200 runs.

## Tests: 84 passed, 0 failed

Command: `forge test`

| Suite | Tests passed |
|---|---|
| `VaultScaffoldTest` | 29 |
| `StandbyAgentTest` | 26 |
| `MonitoringViewsTest` | 11 |
| `DeployTestnetTest` | 8 |
| `NavAndDeriveTest` | 5 |
| `VaultInvariantTest` (invariants plus two failure-file replays) | 3 |
| `CoreWriterHardwireTest` | 2 |
| **Total** | **84** |

`forge test` default fuzz setting is 256 runs.

## Invariants: 11 hold

1. `AllowlistCountMatchesGhost`
2. `LeaderAlwaysAllowlisted`
3. `QueuedSharesAreEscrowed`
4. `LeaderStakeFloor`
5. `ReservedClaimsBoundedByCash`
6. `FeeConstantsHardCoded`
7. `AgentRecordsMatchModel`
8. `AgentNamesDistinctAndNeverUnnamed`
9. `AgentAddressesNeverReused`
10. `CoreRegistryMatchesRecords`
11. `ForcedUnwindLeavesNoLiveAgent`

Long run (log dated 2026-12-06 12:05 MST, v0.8.5 code): **20,000 runs, 10,000,000 calls, 0 reverts, all 11 invariants passed**, 826.79 s. The handler drives the whole lifecycle (deposit, start epoch, request, settle, claim, forced unwind, agent set, revoke and promote) against a real NAV oracle behind mocked precompiles.

Limit, stated plainly: the invariant model abstracts HyperCore, so on-chain testnet runs cover what it cannot (see [../process/](../process/)).

## Contract size report

Command: `forge build --sizes` (EIP-170 runtime limit 24,576 B)

| Contract | Runtime size (B) | Margin (B) |
|---|---|---|
| `HyperEvmVault` | 20,969 | 3,607 |
| `HyperCoreNavOracle` | 3,393 | 21,183 |
| `DeriveNavReporter` | 5,035 | 19,541 |
| `TimelockController` (OpenZeppelin) | 6,509 | 18,067 |

Sizes are from the local `forge build --sizes` output of the private source.
