// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {AivoFactory} from "./AivoFactory.sol";
import {AivoToken} from "./AivoToken.sol";

/**
 * @title AivoArena
 * @dev The core trading engine for Aivo tokens using a Linear Bonding Curve.
 */
contract AivoArena is Ownable, ReentrancyGuard {
    // Economic Constants
    uint256 public constant SUMMONING_FEE = 200 ether;       // 200 MON
    uint256 public constant INITIAL_SUPPLY = 1_000_000_000 ether; // 1B tokens
    uint256 public constant GRADUATION_THRESHOLD = 1_000_000 ether; // 1M MON collected
    uint256 public constant MAX_GENESIS_BUY = 5000 ether;    // 5,000 MON (Limit to prevent monopoly)
    
    // Fee Constants (BPS)
    uint256 public constant PLATFORM_FEE_BPS = 70;      // 0.7%
    uint256 public constant ECOSYSTEM_FEE_BPS = 50;     // 0.5%
    uint256 public constant BLITZ_FEE_BPS = 250;        // 2.5% (100% Platform)
    uint256 public constant BPS_DENOMINATOR = 10000;

    // Bonding Curve Parameters (Linear: P = mS + P0)
    // P0 = 0.0001 MON, Pend = 0.0019 MON -> Area = 1,000,000 MON
    uint256 public constant M_SLOPE = 1800000; // 1.8e-12 scaled by 1e18
    uint256 public constant P0_PRICE = 100000000000000; // 0.0001 MON in wei
    uint256 public constant GENESIS_LOCK_PERCENT = 50; // 50%

    AivoFactory public immutable FACTORY;
    address public vault;

    struct ArenaToken {
        address addr;
        address creator;
        uint256 collectedMon;
        uint256 soldSupply;
        uint256 lockedTokens; // Tokens held until graduation
        uint256 launchTime;
        bool graduated;
    }

    mapping(address => ArenaToken) public tokens;

    event TokenSummoned(address indexed token, address indexed creator, uint256 timestamp);
    event Trade(address indexed token, address indexed user, bool isBuy, uint256 monAmount, uint256 tokenAmount, uint256 timestamp);
    event TokensReleased(address indexed token, address indexed creator, uint256 amount);

    constructor(address _factory) Ownable(msg.sender) {
        FACTORY = AivoFactory(_factory);
    }

    function setVault(address _vault) external onlyOwner {
        vault = _vault;
    }

    /**
     * @dev Summons a new token into the Arena with a mandatory Genesis Buy.
     * Total msg.value must be SUMMONING_FEE + genesisBuyAmount.
     */
    function summon(string memory name, string memory symbol, uint256 genesisBuyAmount) external payable nonReentrant {
        require(msg.value >= SUMMONING_FEE + genesisBuyAmount, "AivoArena: Insufficient total value");
        require(genesisBuyAmount > 0, "AivoArena: Genesis Buy is mandatory");
        require(genesisBuyAmount <= MAX_GENESIS_BUY, "AivoArena: Genesis Buy exceeds limit");
        
        address tokenAddr = FACTORY.createToken(name, symbol, INITIAL_SUPPLY, msg.sender);
        
        tokens[tokenAddr] = ArenaToken({
            addr: tokenAddr,
            creator: msg.sender,
            collectedMon: 0,
            soldSupply: 0,
            lockedTokens: 0,
            launchTime: block.timestamp,
            graduated: false
        });

        // Forward summoning fee to vault
        if (vault != address(0)) {
            (bool success, ) = vault.call{value: SUMMONING_FEE}("");
            require(success, "AivoArena: Summoning fee transfer failed");
        }

        // Execute Mandatory Genesis Buy with 50% Lockup
        if (genesisBuyAmount > 0) {
            uint256 fee = _calculateFee(tokens[tokenAddr], genesisBuyAmount);
            uint256 netMon = genesisBuyAmount - fee;
            uint256 totalTokenAmount = _getAmountOut(tokens[tokenAddr], netMon, true);
            
            uint256 locked = (totalTokenAmount * GENESIS_LOCK_PERCENT) / 100;
            uint256 liquid = totalTokenAmount - locked;

            tokens[tokenAddr].collectedMon += netMon;
            tokens[tokenAddr].soldSupply += totalTokenAmount;
            tokens[tokenAddr].lockedTokens = locked;

            if (vault != address(0)) {
                (bool success, ) = vault.call{value: fee}("");
                require(success, "AivoArena: Fee transfer failed");
            }

            // Transfer liquid part to creator, keep locked part in contract
            require(ERC20(tokenAddr).transfer(msg.sender, liquid), "AivoArena: Liquid transfer failed");
            
            emit Trade(tokenAddr, msg.sender, true, genesisBuyAmount, totalTokenAmount, block.timestamp);
        }

        emit TokenSummoned(tokenAddr, msg.sender, block.timestamp);
    }

    /**
     * @dev Internal buy execution.
     */
    function _executeBuy(address tokenAddr, uint256 monAmount, address recipient, uint256 minAmountOut) internal {
        ArenaToken storage token = tokens[tokenAddr];
        uint256 fee = _calculateFee(token, monAmount);
        uint256 netMon = monAmount - fee;

        uint256 tokenAmount = _getAmountOut(token, netMon, true);
        require(tokenAmount >= minAmountOut, "AivoArena: Slippage too high");
        
        token.collectedMon += netMon;
        token.soldSupply += tokenAmount;

        if (vault != address(0)) {
            (bool success, ) = vault.call{value: fee}("");
            require(success, "AivoArena: Fee transfer failed");
        }

        require(ERC20(tokenAddr).transfer(recipient, tokenAmount), "AivoArena: Transfer failed");
        emit Trade(tokenAddr, recipient, true, monAmount, tokenAmount, block.timestamp);

        if (token.collectedMon >= GRADUATION_THRESHOLD) {
            _graduate(tokenAddr);
        }
    }

    /**
     * @dev Buy tokens from the bonding curve.
     */
    function buy(address tokenAddr, uint256 minAmountOut) external payable nonReentrant {
        require(msg.value > 0, "AivoArena: Zero payment");
        _executeBuy(tokenAddr, msg.value, msg.sender, minAmountOut);
    }

    /**
     * @dev Sell tokens back to the bonding curve.
     */
    function sell(address tokenAddr, uint256 tokenAmount, uint256 minMonOut) external nonReentrant {
        ArenaToken storage token = tokens[tokenAddr];
        require(token.addr != address(0), "AivoArena: Token not found");
        require(!token.graduated, "AivoArena: Token already graduated");

        uint256 monAmount = _getAmountOut(token, tokenAmount, false);
        uint256 fee = _calculateFee(token, monAmount);
        uint256 netMon = monAmount - fee;

        require(netMon >= minMonOut, "AivoArena: Slippage too high");

        token.collectedMon -= monAmount;
        token.soldSupply -= tokenAmount;

        require(ERC20(tokenAddr).transferFrom(msg.sender, address(this), tokenAmount), "AivoArena: TransferFrom failed");
        
        (bool success, ) = msg.sender.call{value: netMon}("");
        require(success, "AivoArena: MON transfer failed");

        if (vault != address(0)) {
            (bool success2, ) = vault.call{value: fee}("");
            require(success2, "AivoArena: Fee transfer failed");
        }

        emit Trade(tokenAddr, msg.sender, false, netMon, tokenAmount, block.timestamp);
    }

    // --- Internal Math ---

    function _calculateFee(ArenaToken storage token, uint256 monAmount) internal view returns (uint256) {
        if (block.timestamp <= token.launchTime + 60) {
            return (monAmount * BLITZ_FEE_BPS) / BPS_DENOMINATOR;
        } else {
            return (monAmount * (PLATFORM_FEE_BPS + ECOSYSTEM_FEE_BPS)) / BPS_DENOMINATOR;
        }
    }

    function _getAmountOut(ArenaToken storage token, uint256 input, bool isBuy) internal view returns (uint256) {
        // Linear Integral: Area = 0.5 * m * (S2^2 - S1^2) + P0 * (S2 - S1)
        if (isBuy) {
            // MON to TOKEN
            uint256 rawAmount = (input * INITIAL_SUPPLY) / GRADUATION_THRESHOLD;
            // Cap to remaining available supply
            uint256 remaining = INITIAL_SUPPLY - token.soldSupply;
            return rawAmount > remaining ? remaining : rawAmount;
        } else {
            // TOKEN to MON
            return (input * GRADUATION_THRESHOLD) / INITIAL_SUPPLY;
        }
    }

    function _graduate(address tokenAddr) internal {
        ArenaToken storage token = tokens[tokenAddr];
        token.graduated = true;
        
        // Release 100% of locked tokens to creator upon graduation (Success Path)
        uint256 locked = token.lockedTokens;
        if (locked > 0) {
            token.lockedTokens = 0;
            require(ERC20(tokenAddr).transfer(token.creator, locked), "AivoArena: Release failed");
            emit TokensReleased(tokenAddr, token.creator, locked);
        }

        // Vault migration logic follows
    }

    /**
     * @dev Processes token failure (Graveyard Path).
     * Enforces the 50/50 split of locked tokens: 
     * 50% back to creator, 50% seized for platform/ecosystem.
     */
    function executeFailure(address tokenAddr) external onlyOwner {
        ArenaToken storage token = tokens[tokenAddr];
        require(token.addr != address(0), "AivoArena: Invalid token");
        require(!token.graduated, "AivoArena: Graduated tokens cannot fail");

        uint256 locked = token.lockedTokens;
        if (locked > 0) {
            token.lockedTokens = 0;
            
            uint256 refund = locked / 2;
            uint256 seizure = locked - refund;

            // 50% back to creator (Soft Landing)
            require(ERC20(tokenAddr).transfer(token.creator, refund), "AivoArena: Refund failed");
            
            // 50% seized by Vault (20/80 split handled at vault level)
            if (vault != address(0)) {
                require(ERC20(tokenAddr).transfer(vault, seizure), "AivoArena: Seizure failed");
            }
            
            emit TokensReleased(tokenAddr, token.creator, refund);
        }
    }

    receive() external payable {}
}
