# Agent workflow

How a change moves from idea to a verified deployment. Roles come from the vault SPEC header; the card statuses (Backlog, Planning, Ready for Hermes, In Progress, Review, Done, and others) come from the Notion board's schema. The operator's human approvals are shown in the same flow.

```mermaid
sequenceDiagram
  autonumber
  participant Op as SpicySOB (human operator)
  participant GB as Grok Bot (Chief of Staff)
  participant NB as Shared Notion board
  participant H as Hermes (Grok as primary LLM)
  participant Hp as Happy (Grok Bot security reviewer)
  participant Q as Quant (Grok Bot, valuation and risk rules)
  participant Git as Private repo
  participant TN as HyperEVM testnet

  Op->>GB: goal or decision
  GB->>Q: valuation, risk and market-allowlist inputs
  GB->>Git: write or revise SPEC (docs first)
  GB->>NB: create card, status "Ready for Hermes"
  NB-->>H: auto-pickup
  H->>NB: status "In Progress"
  H->>TN: testnet spikes, funding, ops (keys stay in keystore)
  H->>NB: results on the card, status "Review"
  GB->>Git: contracts, tests, invariants, deploy script
  GB->>Hp: review brief for a commit range
  Hp->>Git: review document with ranked findings
  Hp-->>GB: findings, each needs a failing test
  GB->>Op: owner decisions the findings surface
  Op-->>GB: approve, decide, or hold
  GB->>TN: deploy (after approval) and run read-only post-deploy checks
  GB->>Git: deployment record
```

Standing rules visible in the flow:

- Hermes works from a written card; the SPEC is the source of truth.
- Testnet keys never leave the keystore and are never used on mainnet.
- Anything public or on-chain waits for the operator's approval.
