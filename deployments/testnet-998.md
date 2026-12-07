# HyperEVM testnet deployment (chain 998)

The vault, oracle and timelock were deployed to HyperEVM testnet (chain 998) on **2026-12-06** from the private repo (record committed as `cdda8fc`). Testnet only.

**Testnet deployment details (contract addresses, transaction hashes and explorer links) will be published after a redeploy.**

The keys are testnet-only hot keys held in an encrypted Foundry keystore; they are not in any repo and are never used on mainnet. Role addresses are not listed here.

## How it was deployed

`forge script --broadcast` capped each contract creation at 3,000,000 gas (testnet small blocks) even with a higher gas limit, so the vault creation ran out of gas inside forge before any transaction was sent (no tx, no HYPE spent, two attempts). The agents instead dumped the exact creation bytecode and constructor arguments of the deploy script and sent them with `cast send --create` from the deployer keystore. Big blocks were switched on for the run and switched off by an exit trap.

The seed USDC arrived as HyperCore spot, so before the leader deposit the agent moved it from Core to EVM, then approved and deposited.

The deploy script itself refuses any chain other than 998 and refuses placeholder role addresses on a real broadcast.

## Not included here

Later testnet lifecycle steps are recorded in the private repo and are not published yet.
