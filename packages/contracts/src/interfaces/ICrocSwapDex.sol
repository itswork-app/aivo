// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ICrocSwapDex
 * @dev Simplified interface for Ambient Finance's CrocSwapDex contract.
 */
interface ICrocSwapDex {
    /**
     * @dev Executes a user command via a proxy sidecar.
     * @param callpath The index of the sidecar contract (e.g., WarmPath for liquidity).
     * @param cmd The ABI-encoded command payload.
     */
    function userCmd(uint16 callpath, bytes calldata cmd) external payable returns (bytes memory);

    /**
     * @dev Swaps tokens via a proxy sidecar.
     * @param base The base token address.
     * @param quote The quote token address.
     * @param poolIdx The pool type index.
     * @param isBuy True if buying quote token, false if selling.
     * @param isExactOut True if exact output amount.
     * @param qty The amount to swap.
     * @param tip The tip BPS.
     * @param limitPrice The limit price.
     * @param minOut The minimum output amount.
     * @param reserveFlags Extra flags.
     */
    function swap(
        address base,
        address quote,
        uint256 poolIdx,
        bool isBuy,
        bool isExactOut,
        uint128 qty,
        uint16 tip,
        uint128 limitPrice,
        uint128 minOut,
        uint8 reserveFlags
    ) external payable returns (int128 qtyBase, int128 qtyQuote);
}
