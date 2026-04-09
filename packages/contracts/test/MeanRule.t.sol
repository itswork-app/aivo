// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";

contract MeanRuleTest is Test {
    AivoArena public arena;
    AivoFactory public factory;
    
    address public owner = address(this);
    address public nonOwner = address(0xBAD);

    function setUp() public {
        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        factory.setArena(address(arena));
    }

    // ============================================
    // 1. Initial State Checks
    // ============================================

    function testInitialSettings() public {
        AivoArena.ArenaSettings memory settings = arena.getSettings();
        
        // Check current V2.1 defaults (Retail Choice)
        assertEq(settings.summonFee, 20 ether, "Default summon fee should be 20 MON");
        assertEq(settings.platformFeeBps, 70, "Default platform fee should be 70 BPS");
        assertEq(settings.ecosystemFeeBps, 50, "Default ecosystem fee should be 50 BPS");
        assertEq(settings.graduationThreshold, 100_000 ether, "Default grad threshold mismatch");
        assertEq(settings.graduationFee, 1000 ether, "Default graduation fee mismatch");
        assertEq(settings.virtualMonadBps, 500, "Default cushion should be 5% (500 BPS)");
        assertEq(settings.graduationIncentive, 500 ether, "Default bounty should be 500 MON");
    }

    // ============================================
    // 2. Summon Fee Governance
    // ============================================

    function testSetSummonFeeSuccess() public {
        uint256 newFee = 500 ether;
        arena.setSummonFee(newFee);
        assertEq(arena.getSettings().summonFee, newFee);
    }

    function testSetSummonFeeRevertExceedsCap() public {
        uint256 tooHigh = arena.MAX_SUMMON_FEE() + 1e18;
        vm.expectRevert("AivoArena: Exceeds hard cap");
        arena.setSummonFee(tooHigh);
    }

    // ============================================
    // 3. Trading Fee Governance
    // ============================================

    function testSetTradingFeesSuccess() public {
        // Total 3% (300 BPS)
        arena.setTradingFees(200, 100, 400); 
        assertEq(arena.getSettings().platformFeeBps, 200);
        assertEq(arena.getSettings().ecosystemFeeBps, 100);
        assertEq(arena.getSettings().blitzFeeBps, 400);
    }

    function testSetTradingFeesRevertExceedsCap() public {
        // Total 6% (Exceeds 5% cap)
        vm.expectRevert("AivoArena: Exceeds hard cap");
        arena.setTradingFees(400, 200, 100);
    }

    // ============================================
    // 4. Graduation Governance (Future Proofing)
    // ============================================

    function testSetGraduationSettingsSuccess() public {
        uint256 newThreshold = 500_000 ether;
        uint256 newFee = 4000 ether;
        uint256 newIncentive = 1000 ether;
        uint256 newVMonBps = 1000; // 10%
        arena.setGraduationSettings(newThreshold, newFee, newIncentive, newVMonBps);
        
        assertEq(arena.getSettings().graduationThreshold, newThreshold);
        assertEq(arena.getSettings().graduationFee, newFee);
        assertEq(arena.getSettings().graduationIncentive, newIncentive);
        assertEq(arena.getSettings().virtualMonadBps, newVMonBps);
    }

    function testSetGraduationRevertExceedsThresholdCap() public {
        uint256 tooHigh = arena.MAX_GRADUATION_THRESHOLD() + 1 ether;
        vm.expectRevert("AivoArena: Exceeds threshold cap");
        arena.setGraduationSettings(tooHigh, 1000 ether, 100 ether, 500);
    }

    function testSetGraduationRevertExceedsFeeCap() public {
        uint256 tooHigh = arena.MAX_GRADUATION_FEE() + 1 ether;
        vm.expectRevert("AivoArena: Exceeds fee cap");
        arena.setGraduationSettings(100_000 ether, tooHigh, 100 ether, 500);
    }

    function testSetGraduationRevertExceedsIncentiveCap() public {
        uint256 tooHigh = arena.MAX_GRADUATION_INCENTIVE() + 1 ether;
        vm.expectRevert("AivoArena: Exceeds incentive cap");
        arena.setGraduationSettings(100_000 ether, 100 ether, tooHigh, 500);
    }

    function testSetGraduationRevertExceedsVMonCap() public {
        uint256 tooHigh = arena.MAX_VIRTUAL_MONAD_BPS() + 1;
        vm.expectRevert("AivoArena: Exceeds VMon cap");
        arena.setGraduationSettings(100_000 ether, 100 ether, 100 ether, tooHigh);
    }

    // ============================================
    // 5. Access Control Security
    // ============================================

    function testOnlyOwnerCanAdjust() public {
        vm.startPrank(nonOwner);
        
        // OpenZeppelin 5.0 uses custom error selectors
        vm.expectRevert(); 
        arena.setSummonFee(100 ether);
        
        vm.expectRevert();
        arena.setTradingFees(10, 10, 10);
        
        vm.expectRevert();
        arena.setGraduationSettings(100e18, 100e18, 100e18, 500);
        
        vm.stopPrank();
    }

    function testSetEverythingToZero() public {
        // The "Free Mode" Verification
        arena.setSummonFee(0);
        arena.setTradingFees(0, 0, 0);
        arena.setLiquidationSplit(0);
        arena.setGraduationSettings(100 ether, 0, 0, 0);
        arena.setMaxGenesisBuy(0);

        AivoArena.ArenaSettings memory settings = arena.getSettings();
        assertEq(settings.summonFee, 0);
        assertEq(settings.platformFeeBps, 0);
        assertEq(settings.graduationFee, 0);
        assertEq(settings.graduationIncentive, 0);
        assertEq(arena.MAX_GENESIS_BUY(), 0);
    }
}
