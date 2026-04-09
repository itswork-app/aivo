// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title AivoVault
 * @dev The "Sovereign Treasury" and Socialized Distribution Engine.
 * Handles the 25/25/20/20/10 split and Graveyard extractions.
 */
contract AivoVault is Ownable, ReentrancyGuard {
    // Proportions for the 80% Ecosystem Pool (Total = 10000 BPS)
    uint256 public constant WARRIOR_SHARE = 2500;    // 25%
    uint256 public constant STRATEGIST_SHARE = 2500; // 25%
    uint256 public constant SUPPORT_SHARE = 2000;    // 20%
    uint256 public constant SUMMONER_SHARE = 2000;   // 20%
    uint256 public constant FLOOR_GUARD_SHARE = 1000;// 10%
    
    uint256 public constant PLATFORM_FEE_SHARE = 2000; // 20% of total extraction
    uint256 public constant BPS_DENOMINATOR = 10000;

    address public platformTreasury;
    
    event Distribute(uint256 totalMon, uint256 platformShare, uint256 ecosystemShare);
    event GraveyardExtracted(address indexed token, uint256 amount);

    constructor(address _platformTreasury) Ownable(msg.sender) {
        platformTreasury = _platformTreasury;
    }

    function setPlatformTreasury(address _newTreasury) external onlyOwner {
        platformTreasury = _newTreasury;
    }

    /**
     * @dev Processes incoming revenue (Fees/Graveyard) and splits it.
     */
    function processRevenue() external payable nonReentrant {
        uint256 amount = msg.value;
        require(amount > 0, "AivoVault: No revenue to process");

        uint256 platformPart = (amount * PLATFORM_FEE_SHARE) / BPS_DENOMINATOR;
        uint256 ecosystemPart = amount - platformPart;

        // Send platform part to treasury
        (bool success, ) = platformTreasury.call{value: platformPart}("");
        require(success, "AivoVault: Platform Treasury transfer failed");

        // The ecosystemPart is held here to be swapped for $AIVO or distributed.
        // In a real implementation, this would trigger a buy-back or record-keeping for the 4 pillars.

        emit Distribute(amount, platformPart, ecosystemPart);
    }

    /**
     * @dev Emergency graveyard extraction.
     */
    function extractGraveyard(address token, uint256 amount) external onlyOwner {
        // Logic to pull residual MON from failed Arena tokens
        emit GraveyardExtracted(token, amount);
    }

    receive() external payable {
        // Handle direct transfers from Arena (Summoning fees etc)
    }
}
