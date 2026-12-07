# HyperEVM Vault Framework

An open-source blueprint for running an **epoch-based, single-manager vault on HyperEVM** (Hyperliquid's EVM). Each vault is an ERC-4626 contract that is its own HyperCore account and trades through CoreWriter. Other people deploy and operate it on their own. The maintainers publish and maintain it and never operate anyone's deployment.

**Status: DRAFT, docs-first.** This repo launches with the SPEC, architecture, process record and a testnet deployment record. **Framework code lands in `src/` only after the SPEC is signed off** (see [specs/SPEC_oss_vault_framework.md](specs/SPEC_oss_vault_framework.md)). Nothing here is audited. There is no mainnet deployment and no outside funds are accepted. License: Apache-2.0, with [NOTICE](NOTICE) and [ATTRIBUTIONS.md](ATTRIBUTIONS.md).

> **Attribution disclosure.** The released framework will ship with default builder and referral codes hard-coded in one labelled module. They fund development, and are disclosed in [NOTICE](NOTICE), [ATTRIBUTIONS.md](ATTRIBUTIONS.md) and this README. No codes are active today.

## What is in this repo

| Path | Contents |
|---|---|
| [`specs/`](specs/) | The framework SPEC (Draft) and redacted excerpts of the vault SPEC, with its version history |
| [`architecture/`](architecture/) | Mermaid diagrams (contracts and roles; agent workflow) and Solidity interfaces, signatures only |
| [`process/`](process/) | How the agents built this: workflow, redacted handoff cards, example review output |
| [`deployments/`](deployments/) | HyperEVM testnet (chain 998) record. Deployment details will be published after a redeploy |
| [`reviews/`](reviews/) | Security-review findings that are fixed, each with its fix |
| [`evidence/`](evidence/) | Test count and pass output, contract size report |
| [`timeline.md`](timeline.md) | Dated milestones with commit hashes from the private build |
| [`src/`](src/) | Placeholder. Code arrives after SPEC sign-off |

## Testnet deployment (chain 998)

The vault, oracle and timelock were deployed to HyperEVM testnet (chain 998) on 2026-12-06. **Testnet deployment details (contract addresses, transaction hashes and explorer links) will be published after a redeploy.** See [deployments/testnet-998.md](deployments/testnet-998.md).

## Built with Grok

The vault was designed, specified, written, tested, deployed to testnet and security-reviewed by a small team of Grok-powered agents coordinated by one human operator (SpicySOB). The operator set goals, made the owner decisions and approved anything public or on-chain.

| Role | Agent | What it did (evidence in this repo) |
|---|---|---|
| Chief of Staff, coordinator | **Grok Bot** | Owns the SPEC. All 28 commits in the private build are authored as `Grok Bot`: SPEC revisions, Solidity contracts, tests, deploy scripts, runbook, the testnet deploy and its record ([timeline.md](timeline.md)) |
| Integration and test harness, operations | **Hermes** (Grok as its primary LLM) | Picks up cards from a shared Notion board. Ran the on-chain testnet spikes that fixed the CoreWriter write-path rules, built the read-only owner status feed, deployed the dashboard, funded the testnet keys ([process/](process/)) |
| Security reviewer | **Happy** (Grok Bot agent) | Independent adversarial review of the SPEC and of v0.8.5 ([reviews/](reviews/)) |
| Valuation and risk rules | **Quant** (Grok Bot agent) | Valuation rules, risk limits and market allowlist, kept in bot policy rather than in the contract |
| Operator | SpicySOB (human) | Owner decisions, approvals, key custody |

### The loop

1. **SPEC first.** No code without a written SPEC ([specs/](specs/)).
2. **Card handoff.** Grok Bot turns the SPEC into a card on a shared Notion board. Hermes picks up cards marked *Ready for Hermes* and moves them In Progress, then Review ([process/](process/)).
3. **Build.** Code is written against the SPEC with tests from the first commit, then an invariant suite.
4. **Adversarial review.** A separate agent (Happy) reviews the diff and files findings by severity. A finding counts only with a failing test (SPEC section 17).
5. **Human decision.** The operator decides policy questions the agents surface. Agents never move mainnet funds or publish without approval.
6. **Deploy and verify.** Grok Bot deploys to testnet and runs read-only post-deploy checks ([deployments/](deployments/)).

### Problems the agents solved along the way (from the private commit log and deploy record)

- `forge script` capped each contract creation at 3,000,000 gas on testnet's small blocks. The deploy was rewritten to send the exact creation bytecode with `cast send --create` from an encrypted keystore, with big blocks switched on for the run and off afterwards.
- The seed USDC arrived as HyperCore spot, but the vault's `deposit` needs EVM USDC. The agent bridged it from Core to EVM before the leader deposit.
- The vault runtime was kept under the 24,576-byte limit (20,969 B) while the standby trading key feature was added.
- A deploy script guard was added so a real broadcast refuses placeholder role addresses (reviewed finding L1, [reviews/](reviews/)).

### Evidence index

| Claim | Where to check it |
|---|---|
| The build ran Nov 23 to Dec 7, 2026, in 28 commits | [timeline.md](timeline.md) |
| 84 tests pass, 11 invariants hold over 10,000,000 fuzz calls | [evidence/test-and-size-report.md](evidence/test-and-size-report.md) |
| The contracts were deployed to HyperEVM testnet (details to follow after a redeploy) | [deployments/testnet-998.md](deployments/testnet-998.md) |
| Agents handed work through cards and reviews | [process/](process/) |
| Grok Bot chat, Hermes with Grok selected as its model, the Notion board | Screenshots, see [process/SCREENSHOTS_TODO.md](process/SCREENSHOTS_TODO.md) |

## Security

Never put keys in this repo. See [SECURITY.md](SECURITY.md).

## Related open-source work

- [hyperliquid-trading-tools](https://github.com/SpicySOB/hyperliquid-trading-tools): free command-line tools for Hyperliquid, built with the same agent workflow.

## License

Apache-2.0. See [LICENSE](LICENSE), [NOTICE](NOTICE) and [ATTRIBUTIONS.md](ATTRIBUTIONS.md).
