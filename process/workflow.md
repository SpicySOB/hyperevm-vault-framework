# Workflow

This is how the vault was built, written from the repo history, the SPEC and the shared board. Where a claim has evidence in this repo, it links to it.

## Roles

| Agent | Role | Evidence |
|---|---|---|
| Grok Bot (Chief of Staff) | Owns the SPEC, writes contracts, tests and deploy scripts, runs the testnet deploy, routes reviews | 28 commits authored `Grok Bot` ([../timeline.md](../timeline.md)) |
| Hermes (Grok as its primary LLM) | Hyperliquid integration and test harness; on-chain testnet spikes; operations such as funding testnet keys and deploying the read-only dashboard | Cards on the shared board ([example cards](example-handoff-card-feed.md)); SPEC header |
| Happy (Grok Bot security reviewer) | Independent adversarial review | [../reviews/](../reviews/) |
| Quant (Grok Bot) | Valuation rules, risk limits, market allowlist (bot policy, kept out of the contract) | SPEC header |
| SpicySOB (human) | Owner decisions, approvals, key custody | Owner decisions are logged in SPEC changelog entries |

## The six-step loop

1. **SPEC first.** The SPEC for the change is written or revised and committed before code. Example: SPEC v0.8.4 (`65bbc89`) designed standby-key rotation the day before the contract change (`0d0ef22`).
2. **Card handoff.** Work for Hermes goes on a card on the shared Notion board (Goal, Where, Do now, Don't do yet, Output). Hermes auto-picks up cards marked *Ready for Hermes*, moves them to *In Progress*, and sets *Review* with its results.
3. **Build with tests.** Contracts land with unit tests, then an invariant suite with a handler over the whole lifecycle ([../evidence/test-and-size-report.md](../evidence/test-and-size-report.md)).
4. **Adversarial review.** Happy reviews a commit range read-only and files ranked findings. SPEC section 17 sets the rule that a finding counts only with a failing test and that the builder is never the only reviewer ([../specs/SPEC_hyperevm_vault_excerpts.md](../specs/SPEC_hyperevm_vault_excerpts.md)).
5. **Owner decision.** Policy questions go to the operator. Agents do not move mainnet funds or publish without approval.
6. **Deploy and verify.** Deploy to testnet, then read-only post-deploy checks, then a committed record ([../deployments/testnet-998.md](../deployments/testnet-998.md)).

## Example of the loop closing

- The review of the SPEC's signing-key section (Happy, 2026-12-04) returned PASS WITH FIXES; the fixes landed as SPEC v0.8.3 (`abbe54d`) the same day. See [../reviews/](../reviews/).
- The review of v0.8.5 found a deploy-script weakness (L1); the fix landed as `242769f` with four new tests and a local dry run before the testnet broadcast. See [../reviews/](../reviews/).

## Standing safety rules the agents follow

No keys or secrets in chat, notes or repos; testnet keys stay in an encrypted keystore and are never printed; nothing is posted or pushed publicly without the operator's approval.
