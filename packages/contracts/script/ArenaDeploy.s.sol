// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";
import "../src/AivoVault.sol";

contract ArenaDeployScript is Script {
    struct NetworkParams {
        uint256 summonFee;
        uint256 graduationThreshold;
        uint256 graduationFee;
        uint256 graduationIncentive;
        uint256 vMonBps;
    }

    function run() external {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80));
        address deployerAddress = vm.addr(deployerPrivateKey);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy Core Infrastructure
        AivoFactory factory = new AivoFactory();
        AivoArena arena = new AivoArena(address(factory));
        
        // Ambient Singleton - Monad Testnet
        address ambientSingleton = 0x888888888889758f76e10735D9F80c6632096102;
        AivoVault vault = new AivoVault(deployerAddress, address(0), ambientSingleton);

        // 2. Load Network-Specific Profile (Dual Mode)
        NetworkParams memory params;

        if (block.chainid == 10143) {
            // MONAD TESTNET PROFILE (Mode Latihan - Super Cepat & Ringan)
            params = NetworkParams({
                summonFee: 1 ether,           // 1 MON
                graduationThreshold: 10 ether, // 10 MON (Instant Graduation for testing)
                graduationFee: 1 ether,       // 1 MON Tax
                graduationIncentive: 1 ether, // 1 MON Bounty
                vMonBps: 500                  // 5% Cushion
            });
        } else {
            // MAINNET / DEFAULT PROFILE (Mode Perang - Sovereign Baseline)
            params = NetworkParams({
                summonFee: 20 ether,
                graduationThreshold: 100_000 ether,
                graduationFee: 1000 ether,
                graduationIncentive: 500 ether,
                vMonBps: 500
            });
        }

        // 3. Apply Environment Settings (The Mean Rule)
        arena.setSummonFee(params.summonFee);
        arena.setGraduationSettings(
            params.graduationThreshold,
            params.graduationFee,
            params.graduationIncentive,
            params.vMonBps
        );

        // 4. Final Wiring
        arena.setVault(address(vault));
        factory.setArena(address(arena));

        vm.stopBroadcast();
    }
}
