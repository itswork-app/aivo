// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";

/**
 * @title AivoToken
 * @dev Standardized ERC20 token for the Aivo Arena. 
 * Designed to be "Honeypot-Proof": No custom taxes, no blacklists, no pause logic.
 */
contract AivoToken is ERC20, ERC20Burnable {
    address public immutable factory;
    address public immutable arena;
    string public metadataCID;

    uint256 public constant MAX_WALLET_BPS = 1000; // 10%
    bool public limitsEnabled = true;

    constructor(
        string memory name,
        string memory symbol,
        uint256 initialSupply,
        address _factory,
        address _arena,
        string memory _metadataCID
    ) ERC20(name, symbol) {
        factory = _factory;
        arena = _arena;
        metadataCID = _metadataCID;
        _mint(_arena, initialSupply);
    }

    /**
     * @dev Restricts balance to 10% during Arena phase.
     */
    function _update(address from, address to, uint256 value) internal override {
        if (limitsEnabled && to != arena && to != factory && to != address(0)) {
            uint256 maxBalance = (totalSupply() * MAX_WALLET_BPS) / 10000;
            require(balanceOf(to) + value <= maxBalance, "AivoToken: Exceeds 10% max wallet limit");
        }
        super._update(from, to, value);
    }

    /**
     * @dev Removes the Deca-Shield limit. Can only be called by the Arena.
     */
    function removeLimits() external {
        require(msg.sender == arena, "AivoToken: Only Arena can remove limits");
        limitsEnabled = false;
    }
}
