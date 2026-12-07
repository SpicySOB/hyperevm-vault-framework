# Vault SPEC v0.8.5: redacted excerpts

Source: `docs/SPEC_hyperevm_vault.md` in the private repo (795 lines, v0.8.5, 2026-12-06). Text in quotes is copied from it; other text is summarized and says so. Parts about fees, caps, investors, key custody, trading strategy and open review items are `[REDACTED]`.

Label legend used in the SPEC: **[V]** verified from official docs or primary source · **[3P]** third-party claim · **[I]** inferred · **[U]** unverified or unknown · **[P]** proposed default · **[D]** decided by owner.

## 1. Who builds and reviews (header, lightly edited)

> Owner: Chief of Staff (design and oversight). Hermes: Hyperliquid integration and test harness. Quant: valuation rules, risk limits, market allowlist. Build and review: **SpicySOB and the AI agents only** — no hired developer or human reviewer. [REDACTED: backup-operator line]

> Operating principle: **first principles — question every requirement, and delete anything that doesn't improve safety or the outcome.**

## 2. Summary (selected bullets)

- "One **ERC-4626 epoch vault per strategy** on HyperEVM. Each vault contract is its own HyperCore account, and the bots trade it through an **action-9 API wallet** that cannot withdraw [V]."
- "**NAV comes from onchain reads** of the HyperCore read precompiles [...], not from whatever a manager wallet sends back [D]."
- Summary (not a quote): every admin power sits behind a multisig plus a timelock [P]; the trading keys have no admin rights and cannot withdraw or transfer funds; they can still lose or move value by trading, so exposure is bounded by risk limits and the Guardian's revoke [D]. [REDACTED: signer counts, hardware setup]
- Summary (not a quote): fees are hard-coded in bytecode, with no fee-change path; a new fee means a new vault [D]. [REDACTED: fee schedule]
- Summary (not a quote): there is a hard deadline to return funds, after which anyone can force a reduce-only unwind [P].
- Summary (not a quote): allowlisted depositors only, enforced onchain [D]. [REDACTED: leader stake, caps]
- Summary (not a quote): there is no fixed launch date; the build is milestone- and gate-driven.

## 3. Architecture (redacted from the SPEC's diagram)

```
Depositors (wallet on HyperEVM, USDC)
        |
        v
Strategy vault (ERC-4626 epoch vault, HyperEVM)
   |  the contract is its own HyperCore account
   |
   +-- CoreWriter module (allowlisted actions only; funds can only go back to the vault)
   +-- NAV module (reads HyperCore precompiles; EVM + Core + in-flight)
   +-- Epoch / fee / withdrawal-queue logic
        |
        v
HyperCore account of the vault  <---- API wallet (action 9, trade-only) <---- operator's trading bots

Admin path:  Admin Safe -> TimelockController -> vault admin functions
Guardian:    protective-only key -> functions (pause deposits, revoke keys, start unwind)
Monitoring:  deterministic cron scripts -> reconciliation, alerts, audit log
```

Design rules quoted from SPEC section 3.1:

- "**Non-upgradeable contracts** [P]. No proxy and no selector router. [...] A logic upgrade means deploying a new vault and letting depositors opt in to migrate."
- "**The vault must exist on HyperCore before its first CoreWriter action** [V]."
- CoreWriter wrapper (section 3.2, summarized): "The CoreWriter module exposes **hard-coded wrapper functions only**." Spot send has no caller-supplied destination; builder-fee approvals, staking and vault transfers are blocked in the reference vault. [REDACTED: per-action rules]

## 4. Epoch lifecycle (summarized)

Funding window, then Trading (a permissionless `startEpoch()` moves USDC to the vault's own HyperCore account), redemption requests until a cut-off, settlement at `epochEnd` (a permissionless `settle()` reads NAV from the precompiles with a dual read, fixes the share price, and brings redemption cash back), and a withdraw window. "Withdrawals are **never gated** by the allowlist [D]." Forced unwind (section 4.4): "The **Guardian** may call it during Trading or AwaitingSettlement at any time, including before the payout deadline. After the deadline, **anyone** may call it. The function is **market-agnostic**: the caller supplies the market IDs (`perpDex`, `indexInMeta`) to unwind. The contract **checks each ID onchain** [...]" [REDACTED: tranche sizes, price bands, timings]

## 5. Standby trading key, as implemented in v0.8.5 (summary of SPEC section 21.7)

"The vault keeps two named action-9 slots [...] Which slot is Active is stored onchain; the other is the Standby."

- Admin sets either slot through the timelock. An address that was ever registered by this vault is rejected, so addresses are never reused.
- The Guardian can revoke either slot with no delay, and can promote the Standby to Active without a timelock wait.
- "The first `forceUnwind` call revokes **both** names, so a leftover standby cannot trade during an unwind."
- Views and events: `currentApiWallet()`, `standbyApiWallet()`, `activeApiWalletName()`, `standbyApiWalletName()`, `TradingAgentChanged`, `StandbyAgentChanged`, `StandbyPromoted` (signatures in [../architecture/interfaces/](../architecture/interfaces/IHyperEvmVault.sol)).
- The SPEC records that the interaction between a matured timelocked setter and the ForcedUnwind phase was "found by the invariant run".

## 6. Build sequence (summary of section 16)

Five milestones, each with an exit gate, run in parallel where inputs allow:

| Milestone | Work |
|---|---|
| M1 | Testnet spikes by Hermes, plus repo scaffold: Foundry project, CI with Slither and Aderyn, invariant-test harness, deploy-script skeleton, an in-house AI audit agent wired to every PR |
| M2 | Core vault plus HIP-3 NAV; unit, invariant and fuzz tests from the first commit; deployed to testnet |
| M3 | Options-leg integration [REDACTED: details] |
| M4 | Testnet soak and security loop (find, fix, retest) |
| M5 | Go/no-go gates and a small-cap mainnet launch [REDACTED: caps] |

## 7. Security plan with no human reviewer (selected rules, section 17.1)

These rules are the reason the review loop in this repo looks the way it does.

> **Every finding needs a failing test.** A finding from any scanner or agent counts only when it comes with a Foundry test (or fuzz/invariant case) that fails on the current code and passes after the fix. No test, no finding; that keeps the noise down.

> **Adversarial review by more than one model.** [...] each prompted as an attacker against the invariants and the permissions matrix (§20). Then each model is shown the other's findings and asked to break the proposed fixes.

> **The builder isn't the only reviewer.** Code an agent writes is reviewed by a different model and by the owner against the SPEC, never only by the agent that wrote it.

Residual risk, stated in the SPEC: "this plan leaves residual risk that a human reviewer would reduce. The best AI auditors miss roughly half of known serious bugs". The SPEC commits to telling depositors that the contracts were reviewed by automated tools and AI, not a human auditor.

## 8. Version history of the vault SPEC

| Version | Date | Change |
|---|---|---|
| v0.4.1 | 2026-11-30 | Write-path spike results applied (hard-wired action destinations, named agent required) |
| v0.5 | 2026-12-01 | Market-agnostic settlement and forced unwind; several scope cuts applied |
| v0.6.1 | 2026-12-03 | Canonical copy moved into the repo; vault is USDC-only for NAV |
| v0.7 | 2026-12-03 | Read-only bot status feed for the operator dashboard |
| v0.8 | 2026-12-03 | On-chain `allowlistCount` and `currentApiWallet`; dedicated RPC requirement; builder-fee test plan |
| v0.8.1 | 2026-12-04 | Dashboard panel accepts bots on either network |
| v0.8.2 | 2026-12-04 | Signing-key exposure (ECDSA) risk entry |
| v0.8.3 | 2026-12-04 | Happy's review of the signing-key section applied ([../reviews/](../reviews/)) |
| v0.8.4 | 2026-12-05 | Standby trading-key rotation design |
| v0.8.5 | 2026-12-06 | Standby key implemented in the contract; 1 h timelock on testnet |
| v0.8.6 | in progress | Next SPEC revision |
