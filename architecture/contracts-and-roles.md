# Contracts and roles

Diagrams are redacted to structure only. Key counts, custody details and strategy are omitted. Interfaces (signatures only) are in [interfaces/](interfaces/).

## Contracts

```mermaid
flowchart LR
  D[Allowlisted depositor] -- USDC --> V

  subgraph HyperEVM
    V["HyperEvmVault<br/>ERC-4626 epoch vault<br/>is its own HyperCore account"]
    CW["CoreWriterAdapter<br/>(abstract, inherited)<br/>hard-coded action wrappers"]
    O["HyperCoreNavOracle<br/>reads HyperCore precompiles"]
    R["DeriveNavReporter<br/>signed, bounded, capped<br/>(options leg, optional)"]
    T["TimelockController<br/>(OpenZeppelin)"]
    V --- CW
    V -- navBreakdown --> O
    O -.-> R
    T -- DEFAULT_ADMIN --> V
  end

  subgraph HyperCore
    HC["Vault's HyperCore account<br/>perps"]
  end

  CW -- CoreWriter actions --> HC
  AG["API wallet<br/>(named, trade-only,<br/>cannot withdraw)"] -- orders --> HC
  O -. read precompiles .-> HC
```

## Roles

```mermaid
flowchart TB
  S["Admin Safe (multisig)"] -- propose --> T["TimelockController"]
  T -- "DEFAULT_ADMIN: set agents, schedule, caps" --> V["HyperEvmVault"]
  G["Guardian (protective-only key)"] -- "protective only, no delay:<br/>pause deposits, revoke agents,<br/>promote standby, start early unwind" --> V
  A["Allowlist manager (dedicated key)"] -- "ALLOWLIST_ROLE:<br/>add/remove depositors only" --> V
  X["Anyone, once the time condition is met"] -- "startEpoch, settle, claim,<br/>forceUnwind after deadline" --> V
  AG1["Active trading agent"] -. "trade, cancel; never withdraw" .-> HC["Vault's HyperCore account"]
  AG2["Standby trading agent<br/>(approved, takes over only at cutover)"] -. "same authority once loaded" .-> HC
```

## Epoch phases (from the interface enum)

```mermaid
stateDiagram-v2
  [*] --> Funding
  Funding --> Trading: startEpoch() (permissionless)
  Trading --> AwaitingSettlement: snapshotNav() after epochEnd (permissionless)
  AwaitingSettlement --> Funding: settle() (permissionless)
  Trading --> ForcedUnwind: Guardian, any time
  AwaitingSettlement --> ForcedUnwind: payout deadline missed, or Guardian
  state "ForcedUnwind (wind-down, details in SPEC)" as ForcedUnwind
```

Notes: the phase names are the `Phase` enum in [interfaces/IHyperEvmVault.sol](interfaces/IHyperEvmVault.sol). `settle()` increments the epoch and returns the phase to `Funding` (checked against the contract source); no trading agent can be set during `ForcedUnwind`.
