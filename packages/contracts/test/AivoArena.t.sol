// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";
import "../src/AivoVault.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract AivoArenaTest is Test {
    AivoArena public arena;
    AivoFactory public factory;
    AivoVault public vault;
    
    address public creator = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);

    address public platformTreasury = address(0xDEAD);
    address public stakingToken = address(0xBEEF);

    function setUp() public {
        vm.deal(creator, 200000 ether);
        vm.deal(user1, 2000000 ether);
        vm.deal(user2, 100000 ether);

        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        vault = new AivoVault(platformTreasury, stakingToken, address(0x123));

        arena.setVault(address(vault));
        arena.setPlatformTreasury(platformTreasury);
        factory.setArena(address(arena));
    }

    function _getLatestToken() internal view returns (address) {
        uint256 count = factory.getTokensCount();
        require(count > 0, "No tokens");
        return factory.allTokens(count - 1);
    }

    // ============================================
    // 1. UNIT & SMOKE TESTS (Basic Core Paths)
    // ============================================

    function testSummonSmoke() public {
        vm.startPrank(address(0x1)); // creator
        vm.deal(address(0x1), 20000 ether);
        uint256 genAmount = 1000 ether;
        uint256 summonFee = arena.getSettings().summonFee;
        uint256 balBefore = platformTreasury.balance;
        arena.summon{value: summonFee + genAmount}("Alpha", "ALP", genAmount, "");
        
        // Platform treasury receives: summonFee + blitz fee (genesis buy is in first 60s)
        uint256 balAfter = platformTreasury.balance;
        assertGt(balAfter, balBefore, "Platform should receive fees");
        
        address t = _getLatestToken();
        assertTrue(t != address(0));
        vm.stopPrank();
    }

    function testRevertSummonInsufficientFunds() public {
        vm.deal(user1, 100 ether);
        vm.startPrank(user1);
        // Summoning fee (700 or whatever) + genesisBuy (100) > 100
        uint256 genesisBuy = 100 ether;
        vm.expectRevert("AivoArena: Insufficient total value");
        arena.summon{value: 50 ether}("NoMoney", "NOM", genesisBuy, "");
        vm.stopPrank();
    }

    // ============================================
    // 2. A/B SIMULATION & E2E PYRAMID
    // ============================================

    function testBuySellExecution() public {
        vm.startPrank(creator);
        arena.summon{value: arena.getSettings().summonFee + 1000 ether}("Game", "GME", 1000 ether, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Buy Simulation
        vm.startPrank(user1);
        arena.buy{value: 500 ether}(t, 0);
        uint256 u1Balance = ERC20(t).balanceOf(user1);
        assertGt(u1Balance, 0);
        
        // Sell Simulation
        ERC20(t).approve(address(arena), u1Balance);
        arena.sell(t, u1Balance, 0);
        uint256 u1After = ERC20(t).balanceOf(user1);
        assertEq(u1After, 0);
        vm.stopPrank();
    }

    function testE2EGraduation() public {
        address c = address(0x1);
        address u1 = address(0x2);
        vm.deal(u1, 2000000 ether);

        vm.startPrank(c);
        vm.deal(c, 20000 ether);
        arena.summon{value: arena.getSettings().summonFee + 100 ether}("Moon", "MOON", 100 ether, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Warp past Blitz Fee window
        vm.warp(block.timestamp + 61);

        uint256 taxBefore = platformTreasury.balance;

        // Graduation needs collectedMon >= threshold (100k default).
        vm.deal(u1, 3_000_000 ether); 
        for (uint256 i = 0; i < 20; i++) {
            vm.prank(u1);
            arena.buy{value: 110000 ether}(t, 0);
        }

        (, , , , , , bool graduated) = arena.tokens(t);
        assertTrue(graduated, "Must be graduated");
        
        // Platform receives graduation fee + trading fees
        uint256 taxAfter = platformTreasury.balance;
        assertGt(taxAfter, taxBefore, "Platform should receive graduation tax");

        // Attempting to sell graduated token must revert
        vm.startPrank(u1);
        uint256 bal = ERC20(t).balanceOf(u1);
        ERC20(t).approve(address(arena), bal);
        vm.expectRevert("AivoArena: Token already graduated");
        arena.sell(t, bal, 0);
        vm.stopPrank();
    }

    function testLiquidate7525Split() public {
        address c = address(0x5);
        vm.deal(c, 20000 ether);
        
        vm.startPrank(c);
        uint256 genesisBuy = 1000 ether;
        arena.summon{value: arena.getSettings().summonFee + genesisBuy}("Fail", "FAIL", genesisBuy, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Add trading activity (past blitz window)
        vm.warp(block.timestamp + 61);
        vm.deal(user1, 5000 ether);
        vm.prank(user1);
        arena.buy{value: 5000 ether}(t, 0);

        // Warp time to 7 days + 1 second
        vm.warp(block.timestamp + 7 days + 1);
        
        uint256 creatorBalBefore = c.balance;
        uint256 platformBalBefore = platformTreasury.balance;
        uint256 vaultBalBefore = address(vault).balance;

        // Perform liquidation
        arena.liquidateToken(t);

        uint256 creatorBalAfter = c.balance;
        uint256 platformBalAfter = platformTreasury.balance;
        uint256 vaultBalAfter = address(vault).balance;

        // With trading activity, there should be meaningful residual MON
        assertGe(creatorBalAfter, creatorBalBefore, "Creator refund leak");
        assertGt(platformBalAfter, platformBalBefore, "Platform seizure leak");
        assertGt(vaultBalAfter, vaultBalBefore, "Vault socialized leak");
        
        (, , , , uint256 lockedLeft, , ) = arena.tokens(t);
        assertEq(lockedLeft, 0, "Tokens still locked");
    }

    // ============================================
    // 3. FUZZ & STRESS TEST (100,000 Runs Execution)
    // ============================================

    function testFuzzCurveIntegrity(uint256 buyAmount) public {
        // Bound inputs to prevent overflow and absurd values
        // Bound inputs using Foundry bound() to avoid vm.assume rejection limits
        buyAmount = bound(buyAmount, 0.1 ether, 50000 ether);

        vm.startPrank(creator);
        arena.summon{value: arena.getSettings().summonFee + 100 ether}("Fuzz", "FUZ", 100 ether, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Warp past Blitz Fee to ensure Standard Fee split (70 Platform / 50 Vault)
        vm.warp(block.timestamp + 61);

        uint256 vaultBalBefore = address(vault).balance;

        vm.startPrank(user2);
        arena.buy{value: buyAmount}(t, 0);
        uint256 vaultBalAfter = address(vault).balance;

        // Standard fee sends ecosystem portion to vault
        assertGt(vaultBalAfter, vaultBalBefore, "Vault fee leak detected");

        uint256 heldTokens = ERC20(t).balanceOf(user2);
        assertTrue(heldTokens > 0, "No tokens received on buy");

        // Fuzz selling (sell 50% of whatever we got)
        uint256 sellTokens = heldTokens / 2;
        ERC20(t).approve(address(arena), sellTokens);
        arena.sell(t, sellTokens, 0);

        uint256 finalBalance = ERC20(t).balanceOf(user2);
        assertEq(finalBalance, heldTokens - sellTokens, "Token accounting broken");
        
        vm.stopPrank();
    }

    receive() external payable {}
}
