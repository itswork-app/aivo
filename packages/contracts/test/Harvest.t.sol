// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/AivoVault.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockToken is ERC20 {
    constructor() ERC20("Mock AIVO", "AIVO") {
        _mint(msg.sender, 1_000_000 ether);
    }
}

contract HarvestTest is Test {
    AivoVault public vault;
    MockToken public stakingToken;
    address public treasury = address(0x99);
    address public userA = address(0x11);
    address public userB = address(0x22);

    bytes32 public root;
    bytes32[] public proofA;
    uint256 public rootAmount = 300 ether;

    function setUp() public {
        stakingToken = new MockToken();
        vault = new AivoVault(treasury, address(stakingToken), address(0x123));

        // Create a simple Merkle Tree for 2 users:
        // Leaf A: keccak256(userA, 100 ether)
        // Leaf B: keccak256(userB, 200 ether)
        
        bytes32 leafA = keccak256(abi.encodePacked(userA, uint256(100 ether)));
        bytes32 leafB = keccak256(abi.encodePacked(userB, uint256(200 ether)));

        // Simple 2-leaf root: keccak256(smaller, larger)
        if (leafA < leafB) {
            root = keccak256(abi.encodePacked(leafA, leafB));
        } else {
            root = keccak256(abi.encodePacked(leafB, leafA));
        }

        // Proof for A is just Leaf B
        proofA.push(leafB);

        // Prep Vault with AIVO tokens for the harvest
        stakingToken.transfer(address(vault), rootAmount);
    }

    function testSetHarvestRoot() public {
        vault.setHarvestRoot(1, root, rootAmount);
        (bytes32 savedRoot, uint256 postTime, uint256 totalAmount,,) = vault.harvests(1);
        
        assertEq(savedRoot, root);
        assertEq(postTime, block.timestamp);
        assertEq(totalAmount, rootAmount);
    }

    function testClaimHarvestSuccess() public {
        vault.setHarvestRoot(1, root, rootAmount);
        
        uint256 startBal = stakingToken.balanceOf(userA);
        
        vm.prank(userA);
        vault.claimHarvest(1, 100 ether, proofA);
        
        assertEq(stakingToken.balanceOf(userA), startBal + 100 ether);
        assertTrue(vault.hasClaimed(1, userA));
    }

    function testRevertClaimAfterExpiration() public {
        vault.setHarvestRoot(1, root, rootAmount);
        
        // Skip 1 week + 1 second
        skip(1 weeks + 1);
        
        vm.prank(userA);
        vm.expectRevert("AivoVault: Harvest expired");
        vault.claimHarvest(1, 100 ether, proofA);
    }

    function testRevertDoubleClaim() public {
        vault.setHarvestRoot(1, root, rootAmount);
        
        vm.startPrank(userA);
        vault.claimHarvest(1, 100 ether, proofA);
        
        vm.expectRevert("AivoVault: Already claimed");
        vault.claimHarvest(1, 100 ether, proofA);
        vm.stopPrank();
    }

    function testRecycleUnclaimedTokens() public {
        vault.setHarvestRoot(1, root, rootAmount);
        
        // No claims happen...
        skip(1 weeks + 1);
        
        uint256 startTreasuryBal = stakingToken.balanceOf(treasury);
        
        vault.recycleHarvest(1);
        
        assertEq(stakingToken.balanceOf(treasury), startTreasuryBal + rootAmount);
        
        (,,,,bool recycled) = vault.harvests(1);
        assertTrue(recycled);
    }

    function testRevertRecycleTooEarly() public {
        vault.setHarvestRoot(1, root, rootAmount);
        
        vm.expectRevert("AivoVault: Not expired yet");
        vault.recycleHarvest(1);
    }
}
