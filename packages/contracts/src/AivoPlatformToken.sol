// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title AivoPlatformToken ($AIVO)
 * @dev The official platform token for Aivo.sh.
 * Designed for pure governance, staking, and buyback rewards.
 * 
 * SOVEREIGN ANTI-SPIRAL POLICY:
 * - Fixed Supply: 1,000,000,000 $AIVO.
 * - NO MINTING: Token supply cannot be increased after deployment.
 * - NO BURNING: Supply remains stable for calculation consistency (unless sent to dead address).
 * - NO PAUSE/BLACKLIST: Non-custodial and censorship-resistant.
 */
contract AivoPlatformToken is ERC20, Ownable {
    uint256 public constant TOTAL_SUPPLY = 1_000_000_000 * 10**18;

    constructor() ERC20("Aivo", "AIVO") Ownable(msg.sender) {
        _mint(msg.sender, TOTAL_SUPPLY);
    }
}
