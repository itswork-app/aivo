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

    function setUp() public {
        vm.deal(creator, 20000 ether);
        vm.deal(user1, 10000 ether);

        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        vault = new AivoVault(owner); // Owner as platform treasury

        arena.setVault(address(vault));
        factory.setArena(address(arena));
    }

    function _getLatestToken() internal view returns (address) {
        uint256 count = factory.getTokensCount();
        require(count > 0, "No tokens created");
        return factory.allTokens(count - 1);
    }

    function testSummonWithGenesisBuy() public {
        vm.startPrank(creator);
        
        uint256 genesisAmount = 1000 ether;
        uint256 totalCost = arena.SUMMONING_FEE() + genesisAmount;
        
        arena.summon{value: totalCost}("TestToken", "TEST", genesisAmount);
        
        address tokenAddr = _getLatestToken();
        assertTrue(tokenAddr != address(0), "Token must exist");
        
        (, , uint256 collectedMon, uint256 soldSupply, uint256 lockedTokens, , bool graduated) = arena.tokens(tokenAddr);
        
        // Assertions
        assertGt(collectedMon, 0, "Should have collected MON");
        assertGt(soldSupply, 0, "Should have sold supply");
        assertGt(lockedTokens, 0, "50% should be locked");
        assertFalse(graduated, "Should not be graduated yet");

        uint256 creatorBalance = ERC20(tokenAddr).balanceOf(creator);
        assertEq(creatorBalance, lockedTokens, "Creator should get liquid equivalent to lockup");
        
        vm.stopPrank();
    }

    function testMaxGenesisBuyRevert() public {
        vm.startPrank(creator);
        uint256 maxLimit = arena.MAX_GENESIS_BUY();
        uint256 overshootAmount = maxLimit + 1 ether;
        uint256 totalCost = arena.SUMMONING_FEE() + overshootAmount;

        vm.expectRevert("AivoArena: Genesis Buy exceeds limit");
        arena.summon{value: totalCost}("TestOver", "OVER", overshootAmount);
        vm.stopPrank();
    }

    function testExecuteFailureSeizureAndRefund() public {
        vm.startPrank(creator);
        uint256 genesisAmount = 1000 ether;
        uint256 totalCost = arena.SUMMONING_FEE() + genesisAmount;
        arena.summon{value: totalCost}("FailToken", "FAIL", genesisAmount);
        address tokenAddr = _getLatestToken();
        vm.stopPrank();

        (, , , , uint256 initialLocked, , ) = arena.tokens(tokenAddr);
        assertGt(initialLocked, 0, "Must have locked tokens");

        uint256 creatorBalanceBefore = ERC20(tokenAddr).balanceOf(creator);
        uint256 vaultBalanceBefore = ERC20(tokenAddr).balanceOf(address(vault));

        // Let God/Admin execute failure
        arena.executeFailure(tokenAddr);

        uint256 creatorBalanceAfter = ERC20(tokenAddr).balanceOf(creator);
        uint256 vaultBalanceAfter = ERC20(tokenAddr).balanceOf(address(vault));

        uint256 refund = initialLocked / 2;
        uint256 seizure = initialLocked - refund;

        assertEq(creatorBalanceAfter - creatorBalanceBefore, refund, "Creator should receive 50% refund on locked tokens");
        assertEq(vaultBalanceAfter - vaultBalanceBefore, seizure, "Vault should receive 50% seizure from locked tokens");

        (, , , , uint256 remainingLocked, , ) = arena.tokens(tokenAddr);
        assertEq(remainingLocked, 0, "Locks should be cleared completely");
    }

    receive() external payable {}
}
