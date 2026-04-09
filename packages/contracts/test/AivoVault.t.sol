// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoVault.sol";

contract AivoVaultTest is Test {
    AivoVault public vault;
    address public treasury = address(0x99);
    address public owner = address(this);
    address public rando = address(0x88);

    function setUp() public {
        vault = new AivoVault(treasury);
    }

    function testSetPlatformTreasury() public {
        address newTreasury = address(0x77);
        vault.setPlatformTreasury(newTreasury);
        assertEq(vault.platformTreasury(), newTreasury);
    }

    function testRevertSetPlatformTreasuryNotOwner() public {
        vm.prank(rando);
        vm.expectRevert();
        vault.setPlatformTreasury(address(0x11));
    }

    function testProcessRevenue() public {
        uint256 amount = 1000 ether;
        vm.deal(address(this), amount);
        
        uint256 treasuryBefore = treasury.balance;
        
        vault.processRevenue{value: amount}();
        
        uint256 treasuryAfter = treasury.balance;
        uint256 platformShare = (amount * vault.PLATFORM_FEE_SHARE()) / vault.BPS_DENOMINATOR();
        
        assertEq(treasuryAfter - treasuryBefore, platformShare, "Treasury should receive exactly 20%");
        assertEq(address(vault).balance, amount - platformShare, "Vault should hold ecosystem share");
    }

    function testRevertProcessRevenueZero() public {
        vm.expectRevert("AivoVault: No revenue to process");
        vault.processRevenue{value: 0}();
    }

    function testExtractGraveyard() public {
        vault.extractGraveyard(address(0x123), 500);
        // Emits GraveyardExtracted event, no state change yet inside contract implementation.
    }

    function testRevertExtractGraveyardNotOwner() public {
        vm.prank(rando);
        vm.expectRevert();
        vault.extractGraveyard(address(0x123), 500);
    }

    function testReceive() public {
        vm.deal(address(this), 100 ether);
        (bool success, ) = address(vault).call{value: 100 ether}("");
        assertTrue(success, "Receive failed");
        assertEq(address(vault).balance, 100 ether);
    }
}
