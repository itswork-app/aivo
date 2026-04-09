// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";
import "../src/AivoVault.sol";

contract ArenaDeployScript is Script {
    function run() external {
        // Retrieve private key from environment or use a dummy key for testing
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));
        address deployerAddress = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy Factory
        AivoFactory factory = new AivoFactory();
        
        // 2. Deploy Arena Engine mapped to Factory
        AivoArena arena = new AivoArena(address(factory));
        
        // 3. Deploy Sovereign Vault
        AivoVault vault = new AivoVault(deployerAddress);

        // 4. Wire the Ecosystem
        arena.setVault(address(vault));
        factory.setArena(address(arena));

        vm.stopBroadcast();
    }
}
