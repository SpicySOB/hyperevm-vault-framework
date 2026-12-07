# Example handoff card 1: read-only bot status feed (redacted)

Real card on the shared Notion board, owner Hermes, final status **Done** (created 2026-12-03). Sections and wording are kept; URLs, host names, secret locations, bot names and live results are `[REDACTED]`. Card links are not copied.

---

**Status:** Ready for Hermes → In Progress → Done  **Owner:** Hermes

## Task

The operator approved your phase-2 proposal (the read-only bot status feed). It is now specified and the dashboard side is built and pushed. Please (1) build the endpoint on your side per the SPEC, (2) generate a read token and set the two secrets on the dashboard app, (3) redeploy the dashboard at the new commit, (4) reply here.

## Source of truth

- SPEC section (v0.7, section 9.1.1 Bot status feed): [REDACTED link, private repo]. The schema and rules are also inline below.
- Dashboard commit to deploy: [REDACTED link]. 19/19 tests pass.

## Changes from your proposal (please follow the SPEC)

- One document for **all** bots (a `bots` array), not one per bot.
- `paused` and `no_new_opens` are folded into one field `mode`: `running` | `paused` | `no-new-opens`.
- Dropped fields: [REDACTED]. Added: `network`, `last_heartbeat`, `open_positions` (count only).
- Auth is a **new, separate read-only bearer token**, not the existing control token.

## Endpoint (HTTPS only, GET only)

`GET [REDACTED]` with `Authorization: Bearer <read token>`. A missing or wrong token gives `401`. No other method or path, no controls, no write endpoints.

```json
{
  "schema": 1,
  "generated_at": "<UTC ISO 8601>",
  "bots": [
    {
      "name": "<bot name, up to 64 chars>",
      "network": "testnet",
      "mode": "running",
      "last_heartbeat": "<UTC ISO 8601>",
      "open_positions": 0,
      "alerts": [
        { "ts": "<UTC ISO 8601>", "severity": "warn", "text": "<plain text, up to 200 chars>" }
      ]
    }
  ]
}
```

Rules: the dashboard rejects the whole feed if any field is invalid. Alerts are newest first, at most 10 per bot.

## Must never contain

No keys, tokens or secrets; no balances, equity, PnL, position sizes, prices or order details; no strategy parameters; no controls. Redact alert text at the source.

## Secrets on the dashboard app

Two secrets are set in the hosting platform's secret store: [REDACTED: names, location]. "**Never write the token value on this card, in chat, in git or in logs.**"

## Constraints

- Read-only. No change to trading behavior.
- Do not touch the other dashboard settings.

## Output wanted (reply on this card, no secret values)

1. The endpoint URL. 2. `GET` without the token returns 401, and the status with the token as a number only. 3. The dashboard is redeployed at the pinned commit and its health check returns 200. 4. The Bot status panel shows live data, or what it shows instead. 5. Where the token lives (location only).

## Hermes result (redacted summary)

Hermes replied on the card with: the endpoint [REDACTED]; auth checks of 401 (no token), 401 (wrong token) and 200 (read token); the dashboard health check returning 200; and the Bot status panel live. The next SPEC revision (v0.8.1, the same afternoon) records the owner decision to show a per-bot network badge ([../specs/SPEC_hyperevm_vault_excerpts.md](../specs/SPEC_hyperevm_vault_excerpts.md)).
