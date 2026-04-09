// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "forge-std/console.sol";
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
    function swap(address, address, uint256, bool, bool, uint128, uint16, uint128, uint128, uint8) external payable override returns (int128, int128) {
        return (0, 0);
    }
}

contract SimulationTest is Test {
    AivoArena public arena;
    AivoFactory public factory;
    AivoVault public vault;
    AivoPlatformToken public aivo;
    MockDex public mockDex;

    address public creator = vm.addr(11);
    address public user = vm.addr(12);
    address public platformTreasury = vm.addr(13);

    function setUp() public {
        aivo = new AivoPlatformToken();
        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        factory.setArena(address(arena));
        mockDex = new MockDex();
        vault = new AivoVault(platformTreasury, address(aivo), address(mockDex));
        
        arena.setVault(address(vault));
        arena.setPlatformTreasury(platformTreasury);

        vm.deal(creator, 1000000 ether);
        vm.deal(user, 1000000 ether);
    }

    function _getLatestToken() internal view returns (address) {
        return factory.allTokens(factory.getTokensCount() - 1);
    }

    function testSimulationCurve19x() public {
        console.log("--- SCENARIO: 19x CURVE PROGRESSION ---");
        
        uint256 genesisBuy = 100 ether;
        vm.startPrank(creator);
        arena.summon{value: arena.getSettings().summonFee + genesisBuy}("Aivo Token", "AIVO", genesisBuy, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // 1. Initial State
        (, , uint256 monIn, uint256 sCurrent, , , ) = arena.tokens(t);
        uint256 p0 = _getPriceAt(t, sCurrent);
        console.log("Initial Price (at genesis): %s wei/token", p0);
        console.log("Collected MON: %s MON", monIn / 1e18);

        // 2. Buy to 25% Supply (approx 250M tokens)
        _simulatedBuy(t, 5000 ether); 
        uint256 p25 = _getPriceAt(t, _getSoldSupply(t));
        console.log("Price at ~25% Supply: %s wei/token", p25);

        // 3. Buy to 50% Supply
        _simulatedBuy(t, 10000 ether);
        uint256 p50 = _getPriceAt(t, _getSoldSupply(t));
        console.log("Price at ~50% Supply: %s wei/token", p50);

        // 4. Buy to Graduate
        _simulatedBuy(t, 100000 ether);
        uint256 p100 = _getPriceAt(t, _getSoldSupply(t));
        console.log("Current Price: %s wei/token", p100);

        // Manual check of the 19x ratio using pure math to confirm logic
        console.log("Theoretical Start (0 supply): %s", _getPriceAt(t, 0));
        console.log("Theoretical End (1B supply):   %s", _getPriceAt(t, 1_000_000_000 * 1e18));
        uint256 theoreticalRatio = _getPriceAt(t, 1_000_000_000 * 1e18) / _getPriceAt(t, 0);
        console.log("Total Theoretical Price Ratio: %sx", theoreticalRatio);
        
        assertEq(theoreticalRatio, 19, "Curve must be exactly 19x");
    }

    function testSimulationSuccessPath() public {
        console.log("--- SCENARIO: SUCCESSFUL GRADUATION ---");

        vm.startPrank(creator);
        arena.summon{value: arena.getSettings().summonFee + 100 ether}("Aivo Token", "AIVO", 100 ether, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Buy until graduation (Threshold 100k MON)
        // Send more to account for 1.2% fees
        uint256 monNeeded = 110_000 ether; 

        vm.deal(user, monNeeded + 1000 ether);
        vm.prank(user);
        arena.buy{value: monNeeded}(t, 0);

        (, , , , , , bool graduated) = arena.tokens(t);
        console.log("Graduation Status: %s", graduated ? "GRADUATED" : "PENDING");
        assertTrue(graduated, "Token should graduate");

        console.log("Platform Treasury Balance: %s MON", platformTreasury.balance / 1e18);
        console.log("Creator Token Balance (Unlocked): %s", AivoToken(t).balanceOf(creator) / 1e18);
    }

    function testSimulationFailurePath() public {
        console.log("--- SCENARIO: LIQUIDATION (THE 7-DAY LAW) ---");

        vm.startPrank(creator);
        arena.summon{value: arena.getSettings().summonFee + 1000 ether}("Failed Token", "FAIL", 1000 ether, "");
        address t = _getLatestToken();
        vm.stopPrank();

        // Add some trading activity before expiration
        vm.warp(block.timestamp + 61); // past blitz
        vm.deal(user, 5000 ether);
        vm.prank(user);
        arena.buy{value: 5000 ether}(t, 0);

        // Skip to expiration
        vm.warp(block.timestamp + 7 days + 1);
        console.log("Time Passed: 7+ Days");

        uint256 creatorBefore = creator.balance;
        uint256 treasuryBefore = platformTreasury.balance;

        vm.prank(address(this)); // owner
        arena.liquidateToken(t);

        console.log("Creator Refunded: %s MON", (creator.balance - creatorBefore) / 1e18);
        console.log("Treasury Seized: %s MON", (platformTreasury.balance - treasuryBefore) / 1e18);
        
        // liquidationPlatformSplit = 2000 (20% to Platform, 80% to Creator)
        assertGe(creator.balance, creatorBefore, "Creator should receive refund");
        assertGt(platformTreasury.balance, treasuryBefore, "Platform should seize its share");
    }

    // --- Helpers ---

    function _getPriceAt(address t, uint256 s) internal view returns (uint256) {
        AivoArena.ArenaSettings memory seth = arena.getSettings();
        uint256 thr = seth.graduationThreshold;
        uint256 pStartBase = (10000000000000 * thr) / 100000 ether;
        uint256 mSlope = (180000 * thr) / 100000 ether;
        uint256 sVirtual = (1000000000 * 1e18 * seth.virtualMonadBps) / 10000;
        
        uint256 pOffset = (mSlope * sVirtual) / 1e18;
        uint256 pStartReal = pStartBase > pOffset ? pStartBase - pOffset : 1e12;
        
        return pStartReal + (mSlope * (s + sVirtual)) / 1e18;
    }

    function _getSoldSupply(address t) internal view returns (uint256) {
        (, , , uint256 sold, , , ) = arena.tokens(t);
        return sold;
    }

    function _simulatedBuy(address t, uint256 monAmount) internal {
        vm.deal(user, monAmount);
        vm.prank(user);
        arena.buy{value: monAmount}(t, 0); 
    }
}
