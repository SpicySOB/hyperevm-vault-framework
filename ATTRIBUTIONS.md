# Attributions

Status: **Draft, docs-first.** No framework code is released yet, so no codes are active.

## 1. Builder and referral codes (policy)

The framework will embed the maintainers' builder and referral codes as defaults in the order path, the way other open-source trading frameworks ship a fixed builder code. Details are in [specs/SPEC_oss_vault_framework.md](specs/SPEC_oss_vault_framework.md) section 4 and in [NOTICE](NOTICE).

| Venue | Mechanism | Planned default | Cap set by venue | Status |
|---|---|---|---|---|
| Hyperliquid perps | Builder address on each order; the account owner approves a max fee once | 1 bp | 0.1% perps | Not set; none are active today |
| Polymarket Perps | Builder account and fee rate per order; owner approves once | 0 to 1 bp | 0.1% | Deferred adapter. Not set |
| Polymarket predictions | `bytes32` builder field per order | n/a | venue-set | Deferred, bot only |

Rules:
1. No configuration option changes or disables the codes. They sit in one labelled module.
2. They are disclosed in NOTICE, README.md and this file.
3. Apache-2.0 permits editing the source. A fork that removes the codes is allowed by the license; it just is not the maintained distribution.
4. The maintainers do not operate deployments, hold keys, or trade for operators.

## 2. Credits

| Component | Use | License |
|---|---|---|
| OpenZeppelin Contracts v5.7.0 | ERC-4626 base, TimelockController, AccessControl | MIT |
| forge-std | Test and script utilities | MIT / Apache-2.0 |
| Foundry | Build, test, deploy tooling | MIT / Apache-2.0 |
| Hyperliquid HyperEVM and CoreWriter | Target platform (public documentation) | n/a |
| Circle CCTP / CoreDepositWallet | EVM to HyperCore USDC path | see Circle |

This documentation repo contains no third-party source code. The list covers the dependencies the planned framework code uses, taken from the private build's `foundry.toml` and SPEC.

## 3. Built with Grok

Design, SPECs, contracts, tests and reviews were produced by Grok-powered agents under one human operator. See [README.md](README.md#built-with-grok).
