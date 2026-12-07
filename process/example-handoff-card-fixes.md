# Example handoff card 2: implement v0.8.6 changes (redacted)

Real card on the shared Notion board, owner Hermes, created 2026-12-06, status **In Progress** at the time of writing. The contents of the review items are `[REDACTED]`. The card structure, constraints and output spec are unchanged.

---

**Status:** Ready for Hermes → In Progress  **Owner:** Hermes

## Goal

Implement the v0.8.6 changes in the private repo. Testnet scope only. Do not deploy and do not touch mainnet.

## Where

- Repo: the private vault repo, branch `testnet-deploy-prep` (head `36e53e7`). Branch off it as `v0.8.6-standby-fixes`.
- SPEC: the v0.8.6 delta document in `docs/`. It is the written SPEC, so follow it.
- Review: Happy's review document in `docs/`.
- The live testnet deployment of v0.8.5 is recorded in `docs/`. Leave it alone.

## Do now

- [REDACTED: list of items to implement]
- Keep the vault runtime under 24,576 B (it is 20,969 B now) and report the new size.
- All tests pass. Add tests for each change, plus the invariant run.

## Don't do yet

- [REDACTED]. Leave a TODO.
- Do the remaining items only if the delta already says so; otherwise leave TODOs.

## Output

Push the branch to the private repo only and open a draft PR into `testnet-deploy-prep`. Set this card to Review with the PR link, test count, runtime size and a list of what's left. Never print keys. Happy will review the diff after.
