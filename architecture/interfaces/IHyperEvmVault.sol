// SPDX-License-Identifier: Apache-2.0
// Interface signatures only, published for documentation. Redacted from the private source.
pragma solidity ^0.8.28;

import {IDepositorAllowlist} from "./IDepositorAllowlist.sol";

/// @title IHyperEvmVault — epoch vault on HyperEVM trading its own HyperCore account (SPEC §3–§5, §15, §20)
interface IHyperEvmVault is IDepositorAllowlist {
    enum Phase {
        Funding, // deposits open (7d), withdraw window for last settlement overlaps
        Trading, // capital on HyperCore; redemption requests until cut-off (epochEnd - 14d)
        AwaitingSettlement, // epochEnd passed; dual NAV read pending
        ForcedUnwind // payout deadline missed, or Guardian started early; anyone can continue reduce-only
    }

    /// @notice Caller-supplied market for forceUnwind. Checked onchain; no hardcoded market list (SPEC §4.4, v0.5).
    struct UnwindMarket {
        uint32 perpDex; // 0 = validator perps; otherwise a HIP-3 dex id
        uint32 indexInMeta;
    }

    struct EpochSchedule {
        uint64 fundingStart;
        uint64 fundingEnd; // fundingStart + FUNDING_WINDOW
        uint64 epochEnd; // fundingEnd + epochLength
        uint64 redemptionCutoff; // epochEnd - REDEMPTION_CUTOFF
        uint64 payoutDeadline; // epochEnd + PAYOUT_DEADLINE
    }

    // ---- Events
    event EpochStarted(uint256 indexed epoch, uint64 fundingEnd, uint64 epochEnd, uint256 assetsToCore);
    event NavSnapshot(uint256 indexed epoch, uint256 nav, uint64 l1Block, uint256 evmBlock);
    event EpochSettled(
        uint256 indexed epoch, uint256 nav, uint256 pricePerShare, uint256 feeShares, uint256 redeemedShares, uint256 hwm
    );
    event RedeemRequested(address indexed owner, uint256 indexed epoch, uint256 shares);
    event Claimed(address indexed owner, address indexed receiver, uint256 assets);
    event ForcedUnwindStarted(uint256 indexed epoch, address indexed caller);
    event ForcedUnwindTranche(uint32 perpDex, uint32 indexInMeta, uint32 orderAssetId, bool isBuy, uint64 limitPx, uint64 sz);
    event DepositsPaused(address indexed by);
    event DepositsUnpaused(address indexed by);
    event TvlCapSet(uint256 cap);
    event EpochLengthScheduled(uint64 newLength, uint256 effectiveFromEpoch);
    event ApiWalletSet(address indexed wallet);
    event ApiWalletRevoked(address indexed by);
    /// @notice The vault's recorded trading agent changed: timelock `setApiWallet`, Guardian `revokeApiWallet`
    ///         or the first `forceUnwind` call. SPEC §9.1 gap 3.
    event TradingAgentChanged(address indexed previous, address indexed current, address indexed by);
    /// @notice The recorded standby agent changed: timelock `setStandbyApiWallet`, Guardian `revokeStandbyApiWallet`,
    ///         Guardian `promoteStandby` or the first `forceUnwind` call. SPEC §21.7 (v0.8.5).
    event StandbyAgentChanged(address indexed previous, address indexed current, address indexed by);
    /// @notice Guardian cut over to the standby key: `newActive` now trades under `activeName`.
    event StandbyPromoted(address indexed newActive, string activeName, address indexed by);
    event CoreOpReconciled(uint24 actionId, uint8 kind, uint256 amount, uint256 evmBlock);

    // ---- Errors
    error WrongPhase(Phase current);
    error TooEarly(uint64 notBefore);
    error NotAllowlisted(address account);
    error LeaderStakeBelowMinimum(uint256 stakeBpsAfter);
    error SyncWithdrawDisabled();
    error ZeroAmount();
    error EpochLengthOutOfBounds(uint64 length);
    error NavReadsDisagree(uint256 first, uint256 second);
    error NavSnapshotTooRecent(uint256 readyAtBlock);
    error NothingToClaim();
    error InvalidConfig();
    error CoreOpPending(uint256 readyAtBlock);
    error Hip3NotFlat(uint32 dex, uint64 ntlPos);
    error UnknownUnwindMarket(uint32 perpDex, uint32 indexInMeta);
    error UnwindTrancheTooSoon(uint256 readyAtBlock);
    error AgentAddressReused(address wallet);
    error NoStandbyAgent();

    // ---- Depositor flow (permissionless timing, allowlisted entry)
    function requestRedeem(uint256 shares) external;
    function claim(address receiver) external returns (uint256 assets);

    // ---- Permissionless lifecycle (SPEC §4.3)
    function startEpoch() external;
    function snapshotNav() external;
    function settle() external;
    /// @notice Guardian may start during Trading or AwaitingSettlement at any time; after payoutDeadline, anyone may.
    function forceUnwind(UnwindMarket[] calldata markets) external;
    function reconcileCoreOp() external;

    // ---- Views
    function phase() external view returns (Phase);
    function currentEpoch() external view returns (uint256);
    function schedule() external view returns (EpochSchedule memory);
    function leaderStakeBps() external view returns (uint256);
    function highWaterMark() external view returns (uint256);
    function currentApiWallet() external view returns (address);
    function standbyApiWallet() external view returns (address);
    function activeApiWalletName() external view returns (string memory);
    function standbyApiWalletName() external view returns (string memory);
}
