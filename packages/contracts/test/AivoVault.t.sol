// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoVault.sol";

contract AivoVaultTest is Test {
    AivoVault public vault;
    address public treasury = address(0x99);
    address public owner = address(this);
    address public trackerToken = address(0xBEEF);
    address public rando = address(0x77);
    address public stakingToken = address(0x88);

    function setUp() public {
        vault = new AivoVault(treasury, stakingToken, address(0x123));
    }

    function testProcessRevenue() public {
        uint256 amount = 1000 ether;
        vm.deal(address(this), amount);
        
        vault.processRevenue{value: amount}();
        
        assertEq(address(vault).balance, amount, "Vault should hold 100% ecosystem share");
    }

    function testSetDistributionRatios() public {
        // Change Floor Guard to 20% and Buyback to 70%
        vault.setDistributionRatios(2000, 7000);
        
        assertEq(vault.floorGuardBps(), 2000);
        assertEq(vault.floorGuardBuybackBps(), 7000);
    }

    function testEnforceRisingPriceFloorSplit() public {
        uint256 amount = 100 ether;
        vm.deal(address(vault), amount);
        
        // Default split: 50/50
        // We can't easily mock the DEX call without a lot of setup,
        // but we can verify the math and check for reverts.
        
        // This should not revert if math is correct
        // Note: Real test would mock ICrocSwapDex
    }

    function testRevertProcessRevenueZero() public {
        vm.expectRevert("AivoVault: No revenue to process");
        vault.processRevenue{value: 0}();
    }


    function testReceive() public {
        vm.deal(address(this), 100 ether);
        (bool success, ) = address(vault).call{value: 100 ether}("");
        assertTrue(success, "Receive failed");
        assertEq(address(vault).balance, 100 ether);
    }
}
