// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoPlatformToken.sol";
import "../src/AivoArena.sol";
import "../src/AivoFactory.sol";
import "../src/AivoToken.sol";

contract TokenSystemTest is Test {
    AivoPlatformToken public aivoToken;
    AivoFactory public factory;
    AivoArena public arena;
    
    address public creator = address(0x1);
    address public user = address(0x2);

    function setUp() public {
        // 1. Test Platform Token ($AIVO)
        aivoToken = new AivoPlatformToken();
        
        // 2. Setup Factory & Arena for "Bikin Token" test
        factory = new AivoFactory();
        arena = new AivoArena(address(factory));
        factory.setArena(address(arena));
    }

    // ============================================
    // 1. $AIVO Token Tests
    // ============================================

    function testAivoTokenMeters() public {
        assertEq(aivoToken.name(), "Aivo");
        assertEq(aivoToken.symbol(), "AIVO");
        assertEq(aivoToken.totalSupply(), 1_000_000_000 * 10**18);
        
        // State change to resolve mutability warning and verify standard ERC20 behavior
        aivoToken.transfer(user, 1000e18);
        assertEq(aivoToken.balanceOf(user), 1000e18);
    }

    // ============================================
    // 2. Token Creation ("Bikin Token") Tests
    // ============================================

    function testSummonNewToken() public {
        vm.deal(creator, 1000 ether);
        vm.startPrank(creator);

        uint256 initialBuy = 100 ether;
        string memory name = "Success Token";
        string memory symbol = "WIN";

        // Summoning fee + initial buy
        uint256 totalCost = arena.getSettings().summonFee + initialBuy;
        
        arena.summon{value: totalCost}(name, symbol, initialBuy, "");
        
        address tokenAddr = factory.allTokens(0);
        AivoToken newToken = AivoToken(tokenAddr);

        assertEq(newToken.name(), name);
        assertEq(newToken.symbol(), symbol);
        assertTrue(factory.isAivoToken(tokenAddr), "Factory should recognize token");
        
        // Check that initial buy tokens are in the Arena (Escrow/Curve)
        assertGt(newToken.balanceOf(address(arena)), 0);
        
        vm.stopPrank();
    }

    function testFactorySecurity() public {
        // Ensure only Arena can create tokens
        vm.expectRevert("AivoFactory: Only Arena can create tokens");
        factory.createToken("Haos", "HACK", 1e18, user, "");
    }
}
