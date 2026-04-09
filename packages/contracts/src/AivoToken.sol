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

    constructor(
        string memory name,
        string memory symbol,
        uint256 initialSupply,
        address _factory,
        address _arena
    ) ERC20(name, symbol) {
        factory = _factory;
        arena = _arena;
        _mint(_arena, initialSupply);
    }

    /**
     * @dev Restricts minting. AivoTokens are fixed-supply upon summoning.
     */
    function _update(address from, address to, uint256 value) internal override {
        super._update(from, to, value);
    }
}
