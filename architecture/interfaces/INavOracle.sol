// SPDX-License-Identifier: Apache-2.0
// Interface signatures only, published for documentation. Redacted from the private source.
pragma solidity ^0.8.28;

/// @title INavOracle — onchain NAV for one strategy vault (SPEC §3.4, §10)
/// @notice NAV = idle EVM USDC + HyperCore spot USDC + Σ perp-dex account values (core dex 0 + allowlisted
///         HIP-3 dexes such as trade.xyz) + bounded Derive leg
///         + in-flight transfers − accrued fees. All amounts are USDC with 6 decimals (the vault asset).
/// @dev Pure view over precompiles + the Derive reporter. Never takes a manager-supplied number except the
///      bounded, signed Derive report.
interface INavOracle {
    struct NavBreakdown {
        uint256 evmUsdc; // vault's ERC20 USDC balance minus claimable (reserved) redemption cash
        uint256 coreSpotUsdc; // HyperCore spot USDC, converted 8 -> 6 decimals
        int256 corePerpValue; // accountMarginSummary(dex 0).accountValue
        int256 hip3PerpValue; // Σ accountMarginSummary(hip3Dex).accountValue
        int256 hip3MarkAdjustment; // ≤ 0: worse-of(mark, oracle) haircut for HIP-3 positions
        uint256 deriveCounted; // Derive leg counted toward NAV
        uint256 inFlight; // EVM<->Core transfers not yet visible to precompiles
        uint256 total; // max(0, sum)
        uint64 l1Block; // HyperCore block the reads correspond to
    }

    error NavNegative();
    error Hip3NotFlat(uint32 dex, uint64 ntlPos);

    /// @notice Full NAV breakdown for `vault`. `evmUsdc` and `inFlight` are supplied by the vault itself.
    function navBreakdown(address vault, uint256 evmUsdc, uint256 inFlight) external view returns (NavBreakdown memory);

    /// @notice Reverts unless every configured HIP-3 dex has accountMarginSummary.ntlPos == 0 (SPEC §4.1, v0.5).
    function requireHip3Flat(address vault) external view;

    /// @notice HyperCore perp dex indices whose account values are summed (index 0 = validator perps).
    function perpDexes() external view returns (uint32[] memory);

    /// @notice Derive leg cap as a share of total NAV, in bps (SPEC §10).
    function deriveNavCapBps() external view returns (uint16);
}
