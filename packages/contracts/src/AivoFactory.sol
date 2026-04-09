// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./AivoToken.sol";

/**
 * @title AivoFactory
 * @dev Registry and deployment manager for Aivo tokens.
 */
contract AivoFactory is Ownable {
    address public arena;
    address[] public allTokens;
    mapping(address => bool) public isAivoToken;

    event TokenCreated(address indexed token, address indexed creator, string name, string symbol, string metadataCID);

    constructor() Ownable(msg.sender) {}

    function setArena(address _arena) external onlyOwner {
        arena = _arena;
    }

    /**
     * @dev Deploys a new AivoToken. Only callable by the Arena contract.
     */
    function createToken(
        string memory name,
        string memory symbol,
        uint256 initialSupply,
        address creator,
        string memory metadataCID
    ) external returns (address) {
        require(msg.sender == arena, "AivoFactory: Only Arena can create tokens");
        
        AivoToken newToken = new AivoToken(
            name,
            symbol,
            initialSupply,
            address(this),
            arena,
            metadataCID
        );

        allTokens.push(address(newToken));
        isAivoToken[address(newToken)] = true;

        emit TokenCreated(address(newToken), creator, name, symbol, metadataCID);
        return address(newToken);
    }

    function getTokensCount() external view returns (uint256) {
        return allTokens.length;
    }
}
