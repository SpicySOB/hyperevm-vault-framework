# SPEC: Open-Source Vault Framework (publish-only) — DRAFT v0.1

Owner: SpicySOB (approval). Drafted by: Grok Bot, 2026-12-03 (America/Denver).
Status: **Draft.** Public-safe redacted copy of the working SPEC. Nothing is built yet. Framework code lands in this repo only after the owner signs off this SPEC.
Redactions: references to the maintainers' own deployments, internal links, and private repository names are removed or generalized. The attribution policy (§4, §7) is unchanged.
Labels: **[V]** verified from official docs/code · **[3P]** third-party claim · **[I]** inferred · **[U]** unverified · **[P]** proposed default · **[D]** decided by owner.

---

## 0. Summary

- One **public GitHub repo** holding a deployable vault framework. **Other people deploy and operate it on their own.** We publish and maintain it; **we never operate anyone's deployment** [D, owner, Dec 3].
- Builder and referral codes are **defaults in the order path**, the way NautilusTrader hard-codes its Polymarket builder code (fee fixed at zero) [V]. There is no config override (§4.3, decided).
- **Venue order** [D, owner, Dec 3]:
  1. **Hyperliquid custom vault** — first, once a clean mainnet epoch has settled on the planned reference deployment (not yet deployed).
  2. **Polymarket Perps** — a bot-wallet framework: an EOA owner plus a trade-only proxy key, the permanent 20% referral code, and a builder fee of up to 0.1% approved once per account.
  3. **Polymarket predictions** — a **bot framework only**, until Polymarket allows vault contracts on its order book.
- Monetization: low default builder fees (0–1 bp) and optional paid hosted extras (for example the dashboard) [P].

---

## 1. Goals / non-goals

### Goals
1. Let a third-party operator deploy a vault or bot stack from a tagged release in under a day, with documented, reproducible steps [P].
2. Ship our builder and referral codes as documented defaults, disclosed in the README and config, so flow routed through forks is attributed to us.
3. Reuse proven code: the HyperEVM vault contract and the owner dashboard.
4. Keep operators' keys and funds entirely in the operators' hands.

### Non-goals (explicit)
- **We never operate** a Polymarket vault, a Perps account or any third party's deployment. No custody, no hosting of operators' bots, no trading on anyone's behalf [D].
- No promise, warranty or representation to operators' depositors.
- No hosted custody, no "managed" mode, no shared relayer that signs for others [P].
- No predictions **vault** adapter until Polymarket allowlists vault contracts (PolyETF reports the order book hasn't accepted its vault yet) [V].
- No strategy logic bundled as "recommended trading"; strategies are examples/fixtures only [P].

---

## 2. Release gate and sequencing

| Milestone | Gate | Notes |
|---|---|---|
| SPEC approved | Owner approves this document | No code before approval |
| F0 — Private drafting | Planned reference deployment (not yet deployed on mainnet) | Draft framework in a private repo; strip secrets; license Apache-2.0 (§7) |
| F1 — Hyperliquid adapter | **Clean mainnet epoch settled on the planned reference HyperEVM deployment (not yet deployed)** [D] | "Clean" proposed: settled on time, NAV reconciled within 0.1% (vault SPEC §16.4), no Guardian action, no Critical/High finding [P] |
| F2 — Public release v1 | F1 passed + operator-facing disclosures in README + secrets scan clean | Publish on X (§10) |
| F3 — Polymarket Perps adapter | Perps spike questions answered (§12) + owner go | Bot wallet only |
| F4 — Predictions bot adapter | Deferred | No vault mode |
| F5 — Predictions vault adapter | Only if Polymarket supports vault-contract makers | Watch PolyETF status |

---

## 3. Repo layout — one repo, venue adapters [P]

```
vault-framework/
  README.md                 # what it is, who operates (you do), fee/code disclosure
  LICENSE                   # §7
  NOTICE                    # attribution notices (Apache-style)
  ATTRIBUTIONS.md           # codes, how they work, fee disclosure
  SECURITY.md               # no-keys policy, disclosure contact
  .env.example              # placeholders only
  contracts/hyperliquid/    # from the maintainers' vault repo (Foundry)
  adapters/
    common/                 # adapter interface: orders, cancels, positions, account, attribution
    hyperliquid/            # agent (API wallet) order path, CoreWriter notes
    polymarket-perps/       # proxy trading key, builder approval, referral
    polymarket-predictions/ # deferred; bot only
  bots/                     # example bots / NautilusTrader config examples
  dashboard/                # read-only operator dashboard, config-switchable network + venue
  deploy/                   # Dockerfiles, deployment notes
  tests/                    # unit, fork, e2e on testnet
  scripts/                  # release, secrets scan
```

- **One repo** (decided 2026-12-03) keeps one release, one license and one place for codes and docs.
- Private working copies stay private; only sanitized exports go to the public repo.

---

## 4. Builder and referral codes — embedding and configuration

### 4.1 Codes we can embed [V unless marked]

| Venue | Builder code | How it attaches | Cap | Referral code | Referral terms |
|---|---|---|---|---|---|
| Hyperliquid perps | Builder address on each order (`builder: {b, f}`) | Per order; user's **main wallet** must have signed `approveBuilderFee` | 0.1% perps, 1% spot (sell side) | `app.hyperliquid.xyz/join/<code>` | 10% of referred users' fees; applies to first $1B volume; requires $10K volume to create a code |
| Polymarket Perps | Builder account address + `fee_rate` per order | Per order; trader's **owner** approves builder + `maxFeeRate` once (stays until revoked) | 0.1% | `polymarket.com/perps?c=<code>` | 20% of referred traders' fees, no per-user cap, **account keeps first code permanently**; invite limits 10→25→100→250→500 by volume |
| Polymarket predictions | `bytes32` `builder` field in the signed CLOB V2 order | Per order, no per-account approval | 1% taker / 0.5% maker (profile-set; 7-day cooldown, 3-day notice) | Sign-up link | 10% of net fees, 30 days or until Platinum; omnibus integrations ineligible |

### 4.2 Embedding
- One module, `adapters/common/attribution`, owns all codes in **one constants file** per venue, documented in `ATTRIBUTIONS.md` [P].
- Every outgoing order passes through that module, which adds the builder field unless the operator has overridden it (§4.3).
- Referral links appear in docs, setup wizard and README. For Polymarket Perps the setup guide asks the operator to open Perps through our link **before** creating the account, because the first code wins [V].
- Disclosure: README states the default codes, default fee rate and who receives fees (Polymarket builder code of conduct requires fee disclosure by builders) [V].

### 4.3 Defaults and override policy [D]
- **Default builder fee: 1 bp (decided 2026-12-03); no operator override.** Zero-fee attribution still earns leaderboard placement and grants eligibility on Polymarket; low fee minimizes the incentive to fork it out.
- **No override (decided 2026-12-03):** no config switch to change or disable our codes. Codes live as constants in one clearly labeled module (`attribution/`), disclosed in NOTICE, README and ATTRIBUTIONS.md. Same approach as NautilusTrader's Hyperliquid builder code. Apache-2.0 still permits code edits; we accept that a few forks may strip it.
- **Rejected:** on-chain enforcement of codes. A fork can redeploy; and hard enforcement on one venue can conflict with venue terms [I].
- The reference vault contract blocks builder-fee approvals by design (vault SPEC §20) [D there], and flow from the maintainers' own accounts may count as self-referred. The framework's revenue target is **third-party** flow.

---

## 5. Hyperliquid adapter (reuse)

- **Contract:** reuse the maintainers' `hyperevm-vault` contracts (`HyperEvmVault`, `CoreWriterAdapter`, `HyperCoreNavOracle`, `DeriveNavReporter`). Changes for third parties: parameterize roles (Admin Safe, Guardian, allowlist key), fee receiver, network, and remove any of our addresses from deploy scripts [P].
- **Trading key:** named action-9 API wallet; cannot withdraw [V]. The framework documents agent rotation (fresh key each rotation) [V].
- **Dashboard:** reuse the maintainers' read-only `vault-dashboard` (no keys) as the operator's monitoring view. The operator hosts it; we may offer a paid hosted version (§9).
- **Builder code:** orders placed via the API wallet can carry `builder`; the approval must be signed by the **account owner**. For a vault contract account, the contract approves its own builder fee by calling CoreWriter action 12 (`approveBuilderFee(maxFeeRate, builder)`, rate in decibps); the approval acts as the contract's own HyperCore account, so the contract is its "main wallet" and an agent/API key cannot grant it. **[V 2026-12-03]** Sources: HL docs 'Interacting with HyperCore' action table (row 12); hyper-evm-lib `CoreWriterLib.approveBuilderFee`; rini docs (live vault product whose Guard sends this approval automatically). Implementation notes: the approval lands asynchronously, so confirm via `/info` `{"type":"maxBuilderFee","user":<vault core account>,"builder":<builder>}` before sending tagged orders; the builder address needs >=100 USDC perps account value and standard account abstraction; max 10 active approvals per user. Still worth a testnet smoke test, but no longer a design blocker. Note: the reference vault blocks builder fees by design (vault SPEC §20); that doesn't bind third-party operators, but the framework must not enforce it.
- **Hyperliquid referrals:** referral discounts do not apply to vaults or sub-accounts [V]. Whether referral **rewards** accrue on a vault contract's own trading is [U].

---

## 6. Polymarket Perps adapter

- **Model:** bot wallet. The operator creates a Perps account with an **EOA owner key**; the bot uses a **proxy trading key** with an expiry, which can never withdraw ("withdrawals always require the owner key") [V].
- **Custody caveat:** the owner EOA can withdraw everything; there is no contract custody in Perps today [V]. The framework is a bot framework here, not a trustless vault.
- **Attribution:** one-time owner-signed `approveBuilder` for our builder with `maxFeeRate` (default 0–1 bp). Referral via our Perps link at signup (permanent).
- **Venue size:** ~$3.0B 30-day volume, ~$44M open interest (DefiLlama, ~Dec 2, 2026) [3P].
- **Geography:** Perps blocks order placement from the US, Canada and sanctioned jurisdictions; Builders are told to block restricted users [V]. Operator obligation.

---

## 6a. Predictions bot adapter (deferred)

- Bot framework for Polymarket CLOB V2 using an EOA, Safe proxy or Deposit Wallet with a Session Key (scoped, 180 days, "cannot withdraw") [V].
- Builder: `bytes32` code per order (NautilusTrader ships its own hard-coded, zero-fee) [V].
- No vault mode until Polymarket supports vault contracts.

---

## 7. License [decided 2026-12-03: Apache-2.0]

| Option | Code kept open in forks? | Can require keeping codes/notices? | Adoption effect |
|---|---|---|---|
| MIT | No | Copyright notice only | Highest adoption |
| Apache-2.0 | No | Preserve NOTICE/attribution notices | High; patent grant |
| LGPL-3.0 (NautilusTrader's) [V] | Library changes yes | Notices | Medium |
| AGPL-3.0 | Yes, including network use | Notices | Lower for closed operators |
| BSL 1.1 | Not open source until change date (≤4 years) [V] | Additional Use Grant can restrict use (e.g. removing attribution) [V] | Lowest; "source available" |

- **No license can force a fork to keep sending our builder code** if the forker is willing to change a constant and ignore terms [I]. Stickiness comes from low fees, maintenance, hosted extras, and (for Perps) permanent referral attribution.
- **Decision (owner, 2026-12-03): Apache-2.0 + NOTICE/ATTRIBUTIONS.** NOTICE credits the project and discloses that default builder/referral codes fund development. Rationale: maximize commercial forks (each fork with default codes pays), explicit patent grant, NOTICE preservation required.

---

## 8. Security

- **Never ship keys.** No private keys, API keys, relayer keys, `.env`, deployment addresses of ours, or screenshots in any commit or history. Pre-release: full-history secrets scan (e.g. gitleaks/trufflehog) + manual review [P].
- **Operator secrets model:**
  - Operators generate their **own** keys locally; the framework never generates keys that leave the operator's machine.
  - Owner keys (Safe signers, Guardian, allowlist) on hardware wallets; trading keys (Hyperliquid API wallet, Perps proxy, Polymarket Session Key) are hot, trade-only, rotated.
  - Secrets via env vars / a secrets manager; `.env` gitignored; `.env.example` placeholders only.
- **Contract publishing:** third-party deployments are their own deployments; we publish source and (optionally) audited bytecode hashes from the reference vault.
- **Supply chain:** pinned dependencies, lockfiles, signed releases/tags.
- **Review:** per vault SPEC §17 approach (tools, AI scanners, multi-model review).

---

## 9. Paid hosted extras (optional) [P]
- Hosted read-only dashboard, monitoring/alerting, upgrade notifications. Hosted extras are not strippable by a fork and need no keys from operators.

---

## 10. Distribution and promotion [P]
- X launch thread after F1: "ready-to-go vault infrastructure, open source", link to repo, disclosure of default codes.
- Docs site, quickstart, testnet demo, a reference deployment with public read-only dashboard.
- Ecosystem listings per vault SPEC §23 (DefiLlama etc.) — for the framework and reference deployment.

---

## 11. Testing

- Unit tests per adapter; fork tests against HyperEVM; Hyperliquid testnet e2e (deploy, deposit, trade via agent, settle).
- Attribution tests: every order path adds the default builder field; no config path changes or disables the codes; no code path silently drops them.
- Perps: testnet/sandbox if available [U]; otherwise read-only + dust.
- Secrets scan and license-header check in CI.

---

## 12. Open decisions for the owner

1. ~~**License**~~ — decided: Apache-2.0 + NOTICE/ATTRIBUTIONS (2026-12-03).
2. ~~**Default builder fee**~~ — decided: 1 bp (2026-12-03). Referral codes are the primary revenue backbone; builder fee kept low to avoid stripping; hosted extras secondary.
3. ~~**Override policy**~~ — decided: NO config override (2026-12-03). Codes hard-coded in one clearly labeled module, disclosed in NOTICE and README (NautilusTrader precedent). Stripping requires a code change.
4. ~~**Repo shape**~~ — decided: one repo with venue adapters (2026-12-03).
5. **Name and publisher identity:** project name; personal vs entity publisher.
6. **"Clean mainnet epoch" definition** for the release gate.
7. **Paid hosted extras:** whether and which (dashboard, monitoring).
8. **Codes:** which builder/referral identities to use per venue (existing or new).
9. **Spike questions:** ~~can a Hyperliquid vault contract approve a builder fee~~ (resolved yes via CoreWriter action 12, see §Hyperliquid builder code); can a Perps account be owned by anything other than an EOA; does Polymarket's order book accept non-Polymarket 1271 contracts.
