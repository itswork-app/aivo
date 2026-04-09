// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Math} from "@openzeppelin/contracts/utils/math/Math.sol";
import {AivoFactory} from "./AivoFactory.sol";
import {AivoToken} from "./AivoToken.sol";
import {AivoVault} from "./AivoVault.sol";

/**
 * @title AivoArena
 * @dev The core trading engine for Aivo tokens using a Linear Bonding Curve.
 */
contract AivoArena is Ownable, ReentrancyGuard {
    struct ArenaSettings {
        uint256 summonFee;
        uint256 graduationThreshold;
        uint256 graduationFee;
        uint256 platformFeeBps;
        uint256 ecosystemFeeBps;
        uint256 blitzFeeBps;
        uint256 liquidationPlatformSplit; // In BPS
        uint256 virtualMonadBps;         // Cushion % of threshold (e.g. 500 = 5%)
        uint256 graduationIncentive;      // Reward for graduation trigger
    }

    ArenaSettings public settings;

    // Hard Caps for User Protection (The Mean Rule)
    uint256 public constant MAX_TRADING_FEE_BPS = 500;           // 5%
    uint256 public constant MAX_SUMMON_FEE = 1000 ether;         // 1,000 MON
    uint256 public constant MAX_LIQUIDATION_SPLIT = 5000;        // 50%
    uint256 public constant MAX_VIRTUAL_MONAD_BPS = 2000;        // 20%
    uint256 public constant MAX_GRADUATION_THRESHOLD = 5_000_000 ether; // 5M MON
    uint256 public constant MAX_GRADUATION_FEE = 5000 ether;     // 5,000 MON
    uint256 public constant MAX_GRADUATION_INCENTIVE = 2500 ether; // 2,500 MON
    uint256 public constant ABSOLUTE_MAX_GENESIS_BUY = 50000 ether; // 50k MON

    // Adjustable Parameters via Settings
    uint256 public MAX_GENESIS_BUY = 1000 ether; // Default limit, can be adjusted by owner

    // Immutable Constants
    uint256 public constant INITIAL_SUPPLY = 1_000_000_000 ether;
    uint256 public constant BPS_DENOMINATOR = 10000;

    // Bonding Curve Parameters (Linear: P = mS + P0)
    // P0 = 0.0001 MON, Pend = 0.0019 MON -> Area = 1,000,000 MON
    uint256 public constant M_SLOPE = 1800000; // 1.8e-12 scaled by 1e18
    uint256 public constant P0_PRICE = 100000000000000; // 0.0001 MON in wei
    uint256 public constant GENESIS_LOCK_PERCENT = 50; // 50%

    AivoFactory public immutable FACTORY;
    address public vault;
    address public platformTreasury;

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

    event TokenSummoned(address indexed token, address indexed creator, uint256 timestamp, string metadataCID);
    event Trade(address indexed token, address indexed user, bool isBuy, uint256 monAmount, uint256 tokenAmount, uint256 timestamp);
    event TokensReleased(address indexed token, address indexed creator, uint256 amount);
    event TokenGraduated(address indexed token, address indexed creator, uint256 timestamp);
    event TokenLiquidated(address indexed token, address indexed creator, uint256 timestamp);
    event ParameterUpdated(string parameter, uint256 newValue);

    constructor(address _factory) Ownable(msg.sender) {
        FACTORY = AivoFactory(_factory);
        
        // Initialize Default Settings (Aivo Sovereign V2.1 - Retail Choice)
        settings = ArenaSettings({
            summonFee: 20 ether,
            graduationThreshold: 100_000 ether,
            graduationFee: 1000 ether,
            platformFeeBps: 70,    // 0.7% Platform
            ecosystemFeeBps: 50,   // 0.5% Ecosystem
            blitzFeeBps: 250,      // 2.5% Sniper Tax
            liquidationPlatformSplit: 2000, // 20% Platform
            virtualMonadBps: 500,  // 5% Cushion
            graduationIncentive: 500 ether // Default Bounty
        });
    }

    function setVault(address _vault) external onlyOwner {
        vault = _vault;
        emit ParameterUpdated("VAULT_ADDRESS", uint256(uint160(_vault)));
    }

    function setPlatformTreasury(address _platformTreasury) external onlyOwner {
        platformTreasury = _platformTreasury;
        emit ParameterUpdated("PLATFORM_TREASURY", uint256(uint160(_platformTreasury)));
    }

    /**
     * Total msg.value must be settings.summonFee + genesisBuyAmount.
     */
    function summon(string memory name, string memory symbol, uint256 genesisBuyAmount, string memory metadataCID) external payable nonReentrant {
        require(msg.value >= settings.summonFee + genesisBuyAmount, "AivoArena: Insufficient total value");
        require(genesisBuyAmount > 0, "AivoArena: Genesis Buy is mandatory");
        require(genesisBuyAmount <= MAX_GENESIS_BUY, "AivoArena: Genesis Buy exceeds limit");
        
        address tokenAddr = FACTORY.createToken(name, symbol, INITIAL_SUPPLY, msg.sender, metadataCID);
        
        tokens[tokenAddr] = ArenaToken({
            addr: tokenAddr,
            creator: msg.sender,
            collectedMon: 0,
            soldSupply: 0,
            lockedTokens: 0,
            launchTime: block.timestamp,
            graduated: false
        });

        // Forward summoning fee to platform treasury (Pure Revenue)
        if (platformTreasury != address(0)) {
            (bool success, ) = platformTreasury.call{value: settings.summonFee}("");
            require(success, "AivoArena: Summoning fee transfer failed");
        }

        // Execute Mandatory Genesis Buy with 50% Lockup
        if (genesisBuyAmount > 0) {
            uint256 fee = _calculateFee(tokens[tokenAddr], genesisBuyAmount);
            uint256 netMon = genesisBuyAmount - fee;
            uint256 totalTokenAmount = _getAmountOut(tokens[tokenAddr], netMon, true);
            
            uint256 locked = (totalTokenAmount * GENESIS_LOCK_PERCENT) / 100;
            uint256 liquid = totalTokenAmount - locked;

            tokens[tokenAddr].lockedTokens = locked;

            _dispatchFees(tokenAddr, fee, genesisBuyAmount);

            // Transfer liquid part to creator, keep locked part in contract
            require(ERC20(tokenAddr).transfer(msg.sender, liquid), "AivoArena: Liquid transfer failed");
            
            emit Trade(tokenAddr, msg.sender, true, genesisBuyAmount, totalTokenAmount, block.timestamp);
        }

        emit TokenSummoned(tokenAddr, msg.sender, block.timestamp, metadataCID);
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

        _dispatchFees(tokenAddr, fee, monAmount);

        require(ERC20(tokenAddr).transfer(recipient, tokenAmount), "AivoArena: Transfer failed");
        emit Trade(tokenAddr, recipient, true, monAmount, tokenAmount, block.timestamp);

        if (token.collectedMon >= settings.graduationThreshold && !token.graduated) {
            _graduate(tokenAddr);
        }
    }

    /**
     * @dev Buy tokens from the bonding curve.
     */
    function buy(address tokenAddr, uint256 minAmountOut) external payable nonReentrant {
        require(msg.value > 0, "AivoArena: Zero payment");
        require(block.timestamp <= tokens[tokenAddr].launchTime + 7 days, "AivoArena: Arena expired");
        _executeBuy(tokenAddr, msg.value, msg.sender, minAmountOut);
    }

    /**
     * @dev Sell tokens back to the bonding curve.
     */
    function sell(address tokenAddr, uint256 tokenAmount, uint256 minMonOut) external nonReentrant {
        ArenaToken storage token = tokens[tokenAddr];
        require(token.addr != address(0), "AivoArena: Token not found");
        require(!token.graduated, "AivoArena: Token already graduated");
        require(block.timestamp <= token.launchTime + 7 days, "AivoArena: Arena expired");

        uint256 monAmount = _getAmountOut(token, tokenAmount, false);
        uint256 fee = _calculateFee(token, monAmount);
        uint256 netMon = monAmount - fee;

        require(netMon >= minMonOut, "AivoArena: Slippage too high");

        token.collectedMon -= monAmount;
        token.soldSupply -= tokenAmount;

        require(ERC20(tokenAddr).transferFrom(msg.sender, address(this), tokenAmount), "AivoArena: TransferFrom failed");
        
        (bool success, ) = msg.sender.call{value: netMon}("");
        require(success, "AivoArena: MON transfer failed");

        _dispatchFees(tokenAddr, fee, monAmount);

        emit Trade(tokenAddr, msg.sender, false, netMon, tokenAmount, block.timestamp);
    }

    // --- Internal Math ---

    function _calculateFee(ArenaToken storage token, uint256 monAmount) internal view returns (uint256) {
        if (block.timestamp <= token.launchTime + 60) {
            // Blitz Fee (2.5%) - 100% Platform Revenue (Sniper Tax)
            return (monAmount * settings.blitzFeeBps) / BPS_DENOMINATOR;
        } else {
            // Standard Fee (1.2%) - Breakdown is 70 BPS Platform / 50 BPS Ecosystem
            return (monAmount * (settings.platformFeeBps + settings.ecosystemFeeBps)) / BPS_DENOMINATOR;
        }
    }

    /**
     * @dev Precise split according to Sovereign Master Plan:
     * - Blitz (2.5%): 100% Platform
     * - Standard (1.2%): 70 BPS Platform / 50 BPS Ecosystem
     */
    function _dispatchFees(address tokenAddr, uint256 feeAmount, uint256 monInput) internal {
        ArenaToken storage token = tokens[tokenAddr];
        bool isBlitz = block.timestamp <= token.launchTime + 60;

        if (isBlitz) {
            // 100% Sniper Tax to Platform
            if (platformTreasury != address(0)) {
                (bool success, ) = platformTreasury.call{value: feeAmount}("");
                require(success, "AivoArena: Blitz fee transfer failed");
            }
        } else {
            // Standard Split: 70 Platform / 50 Ecosystem
            uint256 totalBps = settings.platformFeeBps + settings.ecosystemFeeBps;
            uint256 platformPart = (feeAmount * settings.platformFeeBps) / totalBps;
            uint256 ecosystemPart = feeAmount - platformPart;

            if (platformTreasury != address(0) && platformPart > 0) {
                (bool success, ) = platformTreasury.call{value: platformPart}("");
                require(success, "AivoArena: Platform fee transfer failed");
            }
            if (vault != address(0) && ecosystemPart > 0) {
                (bool success, ) = vault.call{value: ecosystemPart}("");
                require(success, "AivoArena: Ecosystem fee transfer failed");
            }
        }
    }

    function _getAmountOut(ArenaToken storage token, uint256 input, bool isBuy) internal view returns (uint256) {
        // Blueprint V2.1: Linear 19x Curve (P_start=0.00001, P_end=0.00019 for 1B supply & 100k threshold)
        // With Dynamic Cushion: 5% cushion means Area(0..50M) = 5k MON offset.
        
        uint256 threshold = settings.graduationThreshold;
        uint256 vMonBps = settings.virtualMonadBps;
        
        // Scale factors: 100k MON target / 1B Supply is the baseline.
        // P_start is 1/10th of the previous 1M threshold baseline
        uint256 pStartBase = (10000000000000 * threshold) / 100_000 ether; // Scale 0.00001 MON
        uint256 mSlope = (180000 * threshold) / 100_000 ether;         // Scale 1.8e-7
        
        // Virtual supply equivalent for vMon
        uint256 sVirtual = (INITIAL_SUPPLY * vMonBps) / BPS_DENOMINATOR;
        
        // Adjust for the cushion offset so the curve starts exactly at pStartBase
        // pCurrent(0) = (pStartBase - offset) + offset = pStartBase
        uint256 pOffset = (mSlope * sVirtual) / 1e18;
        uint256 pStartReal = pStartBase > pOffset ? pStartBase - pOffset : 1e12; // Safety floor
        
        uint256 sCurrent = token.soldSupply;
        uint256 pCurrent = pStartReal + (mSlope * (sCurrent + sVirtual)) / 1e18;
        
        if (isBuy) {
            // Constant Slope Integral: Area = dS * P_start + (mSlope * dS^2) / (2 * 1e18)
            // Quadratic Solution for dS: 
            // dS = (sqrt(1e36 * pCurrent^2 + 2 * 1e18 * mSlope * input) - 1e18 * pCurrent) / mSlope
            
            uint256 term1 = 1e36 * pCurrent * pCurrent;
            uint256 term2 = 2 * 1e18 * mSlope * input;
            uint256 dS = (Math.sqrt(term1 + term2) - 1e18 * pCurrent) / mSlope;
            
            uint256 remaining = INITIAL_SUPPLY - sCurrent;
            return dS > remaining ? remaining : dS;
        } else {
            // TOKEN to MON (Integral Area via Average Price)
            // P_end = P_start - (mSlope * dS) / 1e18
            // Area = dS * (P_start + P_end) / 2
            // Area = dS * (2 * P_start - (mSlope * dS) / 1e18) / 2
            
            uint256 pEnd = pCurrent - (mSlope * input) / 1e18;
            uint256 pAvg = (pCurrent + pEnd) / 2;
            return (input * pAvg) / 1e18;
        }
    }

    function _graduate(address tokenAddr) internal {
        ArenaToken storage token = tokens[tokenAddr];
        token.graduated = true;

        // 1. Deduct Graduation Tax (5,000 MON Murni Platform)
        if (platformTreasury != address(0) && token.collectedMon >= settings.graduationFee) {
            token.collectedMon -= settings.graduationFee;
            (bool success, ) = platformTreasury.call{value: settings.graduationFee}("");
            require(success, "AivoArena: Graduation tax transfer failed");
        }

        // 2. Pay Graduation Bounty (The Hunter Reward)
        if (token.collectedMon >= settings.graduationIncentive && settings.graduationIncentive > 0) {
            token.collectedMon -= settings.graduationIncentive;
            (bool success, ) = msg.sender.call{value: settings.graduationIncentive}("");
            require(success, "AivoArena: Bounty transfer failed");
        }
        
        // 2. Release 100% of locked tokens to creator upon graduation (Success Path)
        uint256 locked = token.lockedTokens;
        if (locked > 0) {
            token.lockedTokens = 0;
            require(ERC20(tokenAddr).transfer(token.creator, locked), "AivoArena: Release failed");
            emit TokensReleased(tokenAddr, token.creator, locked);
        }

        emit TokenGraduated(tokenAddr, token.creator, block.timestamp);

        // 3. Remove Deca-Shield limits for public trading
        AivoToken(tokenAddr).removeLimits();

        // Vault migration logic follows (remaining token.collectedMon is used for LP)
    }

    /**
     * @dev Processes token failure (The 7-Day Liquidation Law).
     * Enforces the precise economic split:
     * 1. 50% Locked MON value -> Creator (Soft Landing).
     * 2. 50% Locked MON value -> Platform Treasury (100% Pure Revenue).
     * 3. Remaining MON (Trader Liquidity) -> Vault (20/80 Split).
     */
    function liquidateToken(address tokenAddr) external onlyOwner {
        ArenaToken storage token = tokens[tokenAddr];
        require(token.addr != address(0), "AivoArena: Invalid token");
        require(!token.graduated, "AivoArena: Graduated tokens cannot fail");
        require(block.timestamp > token.launchTime + 7 days, "AivoArena: Arena still live");

        uint256 totalMonBalance = token.collectedMon;
        uint256 locked = token.lockedTokens;
        
        // 1. Handle Locked Token Value Split (Creator vs Platform)
        if (locked > 0) {
            token.lockedTokens = 0;
            uint256 totalLockedMonValue = _getAmountOut(token, locked, false);
            
            if (totalLockedMonValue > 0) {
                if (totalLockedMonValue > totalMonBalance) totalLockedMonValue = totalMonBalance;
                
                uint256 platformSeizure = (totalLockedMonValue * settings.liquidationPlatformSplit) / BPS_DENOMINATOR;
                uint256 creatorRefund = totalLockedMonValue - platformSeizure;
                
                totalMonBalance -= totalLockedMonValue;

                // Split of Lock to Creator
                (bool s1, ) = token.creator.call{value: creatorRefund}("");
                require(s1, "AivoArena: Creator refund failed");
                
                // Split of Lock to Platform Treasury (Pure)
                if (platformTreasury != address(0)) {
                    (bool s2, ) = platformTreasury.call{value: platformSeizure}("");
                    require(s2, "AivoArena: Platform lock seizure failed");
                }
            }
            emit TokensReleased(tokenAddr, token.creator, (locked * (BPS_DENOMINATOR - settings.liquidationPlatformSplit)) / BPS_DENOMINATOR);
        }

        // 2. Seize Residual MON (Trader Liquidity) (20/80 Split)
        if (totalMonBalance > 0) {
            token.collectedMon = 0;
            
            uint256 platformShare = (totalMonBalance * 2000) / BPS_DENOMINATOR; // 20%
            uint256 ecosystemShare = totalMonBalance - platformShare;

            if (platformTreasury != address(0)) {
                (bool s3, ) = platformTreasury.call{value: platformShare}("");
                require(s3, "AivoArena: Platform residual seizure failed");
            }

            if (vault != address(0)) {
                AivoVault(payable(vault)).processRevenue{value: ecosystemShare}();
            }
        }
        emit TokenLiquidated(tokenAddr, token.creator, block.timestamp);
    }

    // Administrative Setters (The Mean Rule - Adjustable Parameters)
    function setSummonFee(uint256 _fee) external onlyOwner {
        require(_fee <= MAX_SUMMON_FEE, "AivoArena: Exceeds hard cap");
        settings.summonFee = _fee;
        emit ParameterUpdated("SUMMON_FEE", _fee);
    }

    function setTradingFees(uint256 _platformBps, uint256 _ecosystemBps, uint256 _blitzBps) external onlyOwner {
        require(_platformBps + _ecosystemBps <= MAX_TRADING_FEE_BPS, "AivoArena: Exceeds hard cap");
        require(_blitzBps <= MAX_TRADING_FEE_BPS, "AivoArena: Exceeds hard cap");
        settings.platformFeeBps = _platformBps;
        settings.ecosystemFeeBps = _ecosystemBps;
        settings.blitzFeeBps = _blitzBps;
        emit ParameterUpdated("PLATFORM_FEE", _platformBps);
        emit ParameterUpdated("ECOSYSTEM_FEE", _ecosystemBps);
        emit ParameterUpdated("BLITZ_FEE", _blitzBps);
    }

    function setLiquidationSplit(uint256 _splitBps) external onlyOwner {
        require(_splitBps <= MAX_LIQUIDATION_SPLIT, "AivoArena: Exceeds hard cap");
        settings.liquidationPlatformSplit = _splitBps;
        emit ParameterUpdated("LIQUIDATION_SPLIT", _splitBps);
    }

    function setGraduationSettings(uint256 _threshold, uint256 _fee, uint256 _incentive, uint256 _vMonBps) external onlyOwner {
        require(_threshold <= MAX_GRADUATION_THRESHOLD, "AivoArena: Exceeds threshold cap");
        require(_fee <= MAX_GRADUATION_FEE, "AivoArena: Exceeds fee cap");
        require(_incentive <= MAX_GRADUATION_INCENTIVE, "AivoArena: Exceeds incentive cap");
        require(_vMonBps <= MAX_VIRTUAL_MONAD_BPS, "AivoArena: Exceeds VMon cap");
        
        settings.graduationThreshold = _threshold;
        settings.graduationFee = _fee;
        settings.graduationIncentive = _incentive;
        settings.virtualMonadBps = _vMonBps;

        emit ParameterUpdated("GRAD_THRESHOLD", _threshold);
        emit ParameterUpdated("GRAD_FEE", _fee);
        emit ParameterUpdated("GRAD_INCENTIVE", _incentive);
        emit ParameterUpdated("VMON_BPS", _vMonBps);
    }

    function setMaxGenesisBuy(uint256 _maxBuy) external onlyOwner {
        require(_maxBuy <= ABSOLUTE_MAX_GENESIS_BUY, "AivoArena: Exceeds absolute limit");
        MAX_GENESIS_BUY = _maxBuy;
        emit ParameterUpdated("MAX_GENESIS_BUY", _maxBuy);
    }

    // --- Getters ---
    function getSettings() external view returns (ArenaSettings memory) {
        return settings;
    }

    receive() external payable {}
}
