# L1 (Low): deploying with placeholder roles only prints a warning

- **Reviewer:** Happy, review of vault v0.8.5 (commits `0d0ef22`, `aaa1924`), 2026-12-06.
- **Finding:** the testnet deploy script used clearly labelled placeholder role addresses when role environment variables were unset, and only printed a warning. A real broadcast with placeholders would hand roles to addresses nobody controls.
- **Fix (review's suggestion):** make `run()` revert when any role is a placeholder; dry runs set the variables to throwaway addresses.
- **Fix as landed:** commit `242769f`, "L1: deploy script refuses placeholder roles unless a dry run". `DeployTestnet.run()` reverts `PlaceholderRoles()` under `--broadcast` or `--resume` if any role is a placeholder or below `0x10000`. Four new tests (`checkBroadcastable`). Verified on a local chain: dry run succeeds, `--broadcast` reverts, no transaction sent. No change under `src/`.
- **Status:** fixed before the 2026-12-06 testnet broadcast.
