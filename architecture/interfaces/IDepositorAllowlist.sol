// SPDX-License-Identifier: Apache-2.0
// Interface signatures only, published for documentation. Redacted from the private source.
pragma solidity ^0.8.28;

/// @title IDepositorAllowlist — deposit / share-receipt gate (SPEC §6, §8)
/// @notice Gated by the vault's in-contract ALLOWLIST_ROLE (Cut #4 applied Nov 30): that role can only add/remove
///         depositors. Withdrawals/claims
///         are never gated.
interface IDepositorAllowlist {
    event AllowlistUpdated(address indexed account, bool allowed);

    function isAllowed(address account) external view returns (bool);

    function allowlistCount() external view returns (uint256);

    function setAllowed(address[] calldata accounts, bool allowed) external;
}
