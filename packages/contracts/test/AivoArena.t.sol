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

    address public owner = address(this);
    address public creator = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);

    function setUp() public {
        vm.deal(creator, 200000 ether);
        vm.deal(user1, 2000000 ether);
        vm.deal(user2, 100000 ether);

        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        vault = new AivoVault(owner);

        arena.setVault(address(vault));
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
        vm.startPrank(creator);
        uint256 genAmount = 1000 ether;
        arena.summon{value: arena.SUMMONING_FEE() + genAmount}("Alpha", "ALP", genAmount);
        address t = _getLatestToken();
        assertTrue(t != address(0));
        vm.stopPrank();
    }

    function testRevertSummonInsufficientFunds() public {
        vm.prank(creator);
        vm.expectRevert("AivoArena: Insufficient total value");
        arena.summon{value: 10 ether}("Cheap", "CHP", 0);
    }

    // ============================================
    // 2. A/B SIMULATION & E2E PYRAMID
    // ============================================

    function testBuySellExecution() public {
        vm.startPrank(creator);
        arena.summon{value: arena.SUMMONING_FEE() + 1000 ether}("Game", "GME", 1000 ether);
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
        // Genesis buy: small amount so we have plenty of supply remaining  
        vm.startPrank(creator);
        arena.summon{value: arena.SUMMONING_FEE() + 100 ether}("Moon", "MOON", 100 ether);
        address t = _getLatestToken();
        vm.stopPrank();

        // After genesis buy (~100 MON net), ~999.9M tokens remain in Arena.
        // Graduation needs collectedMon >= 1M. With 1.2% fee, we need ~1,012,146 MON gross.
        // That produces ~1,000,000 * 1000 = 1B tokens... which exceeds remaining supply.
        // 
        // The simplified formula (tokens = netMon * 1B / 1M) means spending 999 MON net 
        // creates 999,000 tokens. We need to just push collectedMon past 1M threshold.
        //
        // Strategy: Multiple moderate buys to accumulate MON without exceeding supply.
        for (uint256 i = 0; i < 10; i++) {
            vm.prank(user1);
            arena.buy{value: 110000 ether}(t, 0);
        }

        (, , , , , , bool graduated) = arena.tokens(t);
        assertTrue(graduated, "Must be graduated");

        // Attempting to sell graduated token must revert
        vm.startPrank(user1);
        uint256 bal = ERC20(t).balanceOf(user1);
        ERC20(t).approve(address(arena), bal);
        vm.expectRevert("AivoArena: Token already graduated");
        arena.sell(t, bal, 0);
        vm.stopPrank();
    }

    function testExecuteFailureSeizure() public {
        vm.startPrank(creator);
        arena.summon{value: arena.SUMMONING_FEE() + 1000 ether}("Fail", "FAIL", 1000 ether);
        address t = _getLatestToken();
        vm.stopPrank();

        arena.executeFailure(t);
        (, , , , uint256 lockedLeft, , ) = arena.tokens(t);
        assertEq(lockedLeft, 0);
    }

    // ============================================
    // 3. FUZZ & STRESS TEST (100,000 Runs Execution)
    // ============================================

    function testFuzzCurveIntegrity(uint256 buyAmount) public {
        // Bound inputs to prevent overflow and absurd values
        // Bound inputs using Foundry bound() to avoid vm.assume rejection limits
        buyAmount = bound(buyAmount, 0.1 ether, 500000 ether);

        vm.startPrank(creator);
        arena.summon{value: arena.SUMMONING_FEE() + 100 ether}("Fuzz", "FUZ", 100 ether);
        address t = _getLatestToken();
        vm.stopPrank();

        vm.deal(user2, buyAmount);
        
        uint256 vaultBalBefore = address(vault).balance;

        vm.startPrank(user2);
        arena.buy{value: buyAmount}(t, 0);
        uint256 vaultBalAfter = address(vault).balance;

        // Ensure fees were strictly extracted during stress tests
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
