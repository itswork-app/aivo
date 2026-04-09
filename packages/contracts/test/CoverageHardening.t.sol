// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";
import "../src/AivoToken.sol";
import "../src/AivoVault.sol";
import "../src/AivoPlatformToken.sol";
import "../src/interfaces/ICrocSwapDex.sol";

contract MockDex is ICrocSwapDex {
    function userCmd(uint16, bytes calldata) external payable override returns (bytes memory) {
        return "";
    }
    function swap(
        address, address, uint256, bool, bool, uint128, uint16, uint128, uint128, uint8
    ) external payable override returns (int128, int128) {
        return (0, 0);
    }
}

contract CoverageHardeningTest is Test {
    AivoArena public arena;
    AivoFactory public factory;
    AivoVault public vault;
    AivoPlatformToken public aivo;
    MockDex public mockDex;
    
    address public creator = address(0x1);
    address public user = address(0x2);
    address public treasury = address(0x3);

    function setUp() public {
        aivo = new AivoPlatformToken();
        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        factory.setArena(address(arena));
        mockDex = new MockDex();
        vault = new AivoVault(treasury, address(aivo), address(mockDex));
        arena.setVault(address(vault));
        arena.setPlatformTreasury(treasury);
    }

    // Helper: summon a token with correct funding
    function _summonToken(address who, uint256 genesisBuy) internal returns (address) {
        uint256 cost = arena.getSettings().summonFee + genesisBuy;
        vm.deal(who, cost + 1 ether);
        vm.prank(who);
        arena.summon{value: cost}("Test", "TST", genesisBuy, "QmTestCID");
        return factory.allTokens(0);
    }

    // ============================================
    // 1. AivoArena Branch Hardening
    // ============================================

    function testRevertBuyZeroPayment() public {
        vm.prank(user);
        vm.expectRevert("AivoArena: Zero payment");
        arena.buy(address(0xdead), 0);
    }

    function testRevertBuyOnExpiredArena() public {
        address token = _summonToken(creator, 100 ether);
        vm.warp(block.timestamp + 7 days + 1);
        
        vm.deal(user, 1 ether);
        vm.prank(user);
        vm.expectRevert("AivoArena: Arena expired");
        arena.buy{value: 0.1 ether}(token, 0);
    }

    function testRevertSellOnExpiredArena() public {
        address token = _summonToken(creator, 100 ether);
        vm.warp(block.timestamp + 7 days + 1);

        vm.prank(user);
        vm.expectRevert("AivoArena: Arena expired");
        arena.sell(token, 1e18, 0);
    }

    function testRevertSellTokenNotFound() public {
        vm.prank(user);
        vm.expectRevert("AivoArena: Token not found");
        arena.sell(address(0xdead), 1e18, 0);
    }

    function testRevertSellOnGraduatedToken() public {
        // 1. Summon
        address token = _summonToken(creator, 1000 ether);

        // 2. Buy massively to trigger graduation (threshold = 2M MON)
        vm.deal(user, 3_000_000 ether);
        vm.prank(user);
        arena.buy{value: 2_100_000 ether}(token, 0);

        // 3. Try to sell - should revert with "graduated"
        vm.startPrank(user);
        AivoToken(token).approve(address(arena), 1e18);
        vm.expectRevert("AivoArena: Token already graduated");
        arena.sell(token, 1e18, 0);
        vm.stopPrank();
    }

    function testSlippageProtection() public {
        address token = _summonToken(creator, 100 ether);

        vm.deal(user, 10 ether);
        vm.prank(user);
        vm.expectRevert("AivoArena: Slippage too high");
        arena.buy{value: 1 ether}(token, 10_000_000_000 * 1e18);
    }

    function testBlitzFeeWithin60Seconds() public {
        address token = _summonToken(creator, 100 ether);

        // Within 60s from launch: Blitz Fee (2.5%) -> 100% Platform
        vm.warp(block.timestamp + 30);
        uint256 platformBefore = treasury.balance;
        vm.deal(address(this), 1 ether);
        arena.buy{value: 1 ether}(token, 0);
        uint256 platformFee = treasury.balance - platformBefore;
        assertEq(platformFee, 1 ether * 250 / 10000, "Blitz fee should be 2.5% to platform");
    }

    function testStandardFeeAfter60Seconds() public {
        address token = _summonToken(creator, 100 ether);

        // After 60s: Standard Fee (1.2% total = 70 BPS Platform + 50 BPS Ecosystem)
        vm.warp(block.timestamp + 120);
        uint256 vaultBefore = address(vault).balance;
        uint256 platformBefore = treasury.balance;
        vm.deal(address(this), 1 ether);
        arena.buy{value: 1 ether}(token, 0);
        uint256 vaultFee = address(vault).balance - vaultBefore;
        uint256 platformFee = treasury.balance - platformBefore;
        // Vault receives 50/120 of total fee, Platform receives 70/120
        assertGt(vaultFee, 0, "Vault should receive ecosystem fee");
        assertGt(platformFee, 0, "Platform should receive its fee");
        assertGt(platformFee, vaultFee, "Platform fee should be > vault fee (70 vs 50 BPS)");
    }

    function testSellExecution() public {
        address token = _summonToken(creator, 100 ether);

        // Buy as user
        vm.deal(user, 10 ether);
        vm.warp(block.timestamp + 120); // past blitz
        vm.prank(user);
        arena.buy{value: 1 ether}(token, 0);

        // Sell back
        uint256 userTokenBal = AivoToken(token).balanceOf(user);
        vm.startPrank(user);
        AivoToken(token).approve(address(arena), userTokenBal);
        arena.sell(token, userTokenBal / 2, 0);
        vm.stopPrank();

        assertLt(AivoToken(token).balanceOf(user), userTokenBal);
    }

    function testLiquidateToken() public {
        address token = _summonToken(creator, 100 ether);

        // Buy as user
        vm.deal(user, 1000 ether);
        vm.prank(user);
        arena.buy{value: 500 ether}(token, 0);

        // Warp past arena expiry
        vm.warp(block.timestamp + 7 days + 1);

        // Liquidate as owner
        arena.liquidateToken(token);
    }

    function testRevertSummonZeroGenesis() public {
        vm.deal(creator, 1000 ether);
        vm.prank(creator);
        // Send enough for summon fee (700) but ask for 0 genesis
        vm.expectRevert("AivoArena: Genesis Buy is mandatory");
        arena.summon{value: 700 ether}("Test", "TST", 0, "");
    }

    function testRevertSummonExceedsGenesisLimit() public {
        uint256 overLimit = arena.MAX_GENESIS_BUY() + 1 ether;
        uint256 totalCost = arena.getSettings().summonFee + overLimit;
        vm.deal(creator, totalCost);
        vm.prank(creator);
        vm.expectRevert("AivoArena: Genesis Buy exceeds limit");
        arena.summon{value: totalCost}("Test", "TST", overLimit, "");
    }

    // ============================================
    // 2. AivoVault Coverage Expansion
    // ============================================

    function testVaultStakingLifecycle() public {
        uint256 amount = 1000e18;
        aivo.transfer(user, amount);
        
        vm.startPrank(user);
        aivo.approve(address(vault), amount);
        
        vault.stake(amount);
        assertEq(vault.totalStaked(), amount);
        (uint256 stakedAmount, ) = vault.stakers(user);
        assertEq(stakedAmount, amount);
        
        vault.unstake(amount / 2);
        assertEq(vault.totalStaked(), amount / 2);
        assertEq(aivo.balanceOf(user), amount / 2);
        
        vm.stopPrank();
    }

    function testVaultRewards() public {
        uint256 amount = 1000e18;
        aivo.transfer(user, amount);
        aivo.transfer(address(vault), 200e18); // Preload vault for reward payouts
        
        vm.prank(user);
        aivo.approve(address(vault), amount);
        vm.prank(user);
        vault.stake(amount);

        // Simulate Buyback distribution
        uint256 rewards = 100e18;
        aivo.transfer(treasury, rewards);
        vm.prank(treasury);
        vault.depositBuybackRewards(rewards);

        // Claim via unstake
        uint256 balBefore = aivo.balanceOf(user);
        vm.prank(user);
        vault.unstake(amount / 2);
        assertGt(aivo.balanceOf(user), balBefore);
    }

    function testProcessRevenue() public {
        vm.deal(address(this), 10 ether);
        uint256 vaultBalBefore = address(vault).balance;
        vault.processRevenue{value: 1 ether}();
        // processRevenue holds 100% of ecosystem MON in vault
        assertEq(address(vault).balance - vaultBalBefore, 1 ether);
    }

    function testRevertProcessRevenueZero() public {
        vm.expectRevert("AivoVault: No revenue to process");
        vault.processRevenue{value: 0}();
    }

    function testVaultAdminReaper() public {
        vault.reclaimGraduateLiquidity(1, "");
    }

    function testVaultAdminInjection() public {
        vm.deal(address(vault), 10 ether);
        vault.enforceRisingPriceFloor(address(aivo), 1, 1 ether, 0);
    }

    function testRevertVaultZeroStake() public {
        vm.prank(user);
        vm.expectRevert("AivoVault: Cannot stake 0");
        vault.stake(0);
    }

    function testRevertVaultInsufficientUnstake() public {
        vm.prank(user);
        vm.expectRevert("AivoVault: Insufficient stake");
        vault.unstake(1e18);
    }

    function testRevertVaultUnauthorizedDeposit() public {
        vm.prank(user);
        vm.expectRevert("AivoVault: Only Treasury can deposit buybacks");
        vault.depositBuybackRewards(100);
    }

    function testRevertVaultInsufficientMONForInjection() public {
        vm.expectRevert("AivoVault: Insufficient MON");
        vault.enforceRisingPriceFloor(address(aivo), 1, 100 ether, 0);
    }
}
