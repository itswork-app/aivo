// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "./interfaces/ICrocSwapDex.sol";

/**
 * @title AivoVault
 * @dev The "Sovereign Treasury" and Socialized Distribution Engine.
 * Handles the 25/25/20/20/10 split and $AIVO Staking Rewards.
 */
contract AivoVault is Ownable, ReentrancyGuard {
    using SafeERC20 for IERC20;

    // Proportions for the Community Reward Pool (90% of incoming MON)
    uint256 public warriorShare = 2500;    // 25%
    uint256 public strategistShare = 2500; // 25%
    uint256 public supportShare = 2500;    // 25% (Adjusted to 4-pillar)
    uint256 public summonerShare = 2500;   // 25% (Adjusted to 4-pillar)
    
    // Proportions for the Floor Guard Pool (10% of incoming MON)
    uint256 public floorGuardBps = 1000;         // 10% Primary Split
    uint256 public floorGuardBuybackBps = 5000;   // 50% Internal Split (Buyback vs LP)

    uint256 public constant BPS_DENOMINATOR = 10000;

    address public platformTreasury;
    ICrocSwapDex public dex;
    IERC20 public stakingToken; // The $AIVO Platform Token
    
    struct StakerInfo {
        uint256 amount;
        uint256 rewardDebt;
    }

    mapping(address => StakerInfo) public stakers;
    uint256 public totalStaked;
    uint256 public accRewardPerShare;

    // Harvest Engine (Weekly $AIVO Rewards)
    struct Harvest {
        bytes32 root;
        uint256 postTime;
        uint256 totalAmount;
        uint256 claimedAmount;
        bool recycled;
    }

    mapping(uint256 => Harvest) public harvests;
    mapping(uint256 => mapping(address => bool)) public hasClaimed;
    uint256 public currentEpoch;

    event Distribute(uint256 totalMon, uint256 platformShare, uint256 ecosystemShare);
    event Staked(address indexed user, uint256 amount);
    event Unstaked(address indexed user, uint256 amount);
    event RewardPaid(address indexed user, uint256 amount);
    event HarvestRootPosted(uint256 indexed epoch, bytes32 root, uint256 amount);
    event HarvestClaimed(uint256 indexed epoch, address indexed user, uint256 amount);
    event HarvestRecycled(uint256 indexed epoch, uint256 amount);
    event ParameterUpdated(string parameter, uint256 newValue);

    constructor(address _platformTreasury, address _stakingToken, address _dex) Ownable(msg.sender) {
        platformTreasury = _platformTreasury;
        stakingToken = IERC20(_stakingToken);
        dex = ICrocSwapDex(_dex);
    }

    /**
     * @dev Allows users to stake $AIVO to earn rewards.
     */
    function stake(uint256 amount) external nonReentrant {
        require(amount > 0, "AivoVault: Cannot stake 0");
        
        // Finalize existing rewards before updating stake
        _updateRewards(msg.sender);

        stakingToken.safeTransferFrom(msg.sender, address(this), amount);
        stakers[msg.sender].amount += amount;
        totalStaked += amount;

        emit Staked(msg.sender, amount);
    }

    /**
     * @dev Allows users to unstake $AIVO.
     */
    function unstake(uint256 amount) external nonReentrant {
        require(stakers[msg.sender].amount >= amount, "AivoVault: Insufficient stake");
        
        _updateRewards(msg.sender);

        stakers[msg.sender].amount -= amount;
        totalStaked -= amount;
        stakingToken.safeTransfer(msg.sender, amount);

        emit Unstaked(msg.sender, amount);
    }

    /**
     * @dev Internal reward bookkeeping. 
     * In the Buyback model, the platform buys $AIVO and deposits it here.
     */
    function depositBuybackRewards(uint256 amount) external {
        require(msg.sender == platformTreasury, "AivoVault: Only Treasury can deposit buybacks");
        if (totalStaked > 0) {
            accRewardPerShare += (amount * 1e12) / totalStaked;
        }
    }

    function _updateRewards(address user) internal {
        uint256 pending = (stakers[user].amount * accRewardPerShare / 1e12) - stakers[user].rewardDebt;
        if (pending > 0) {
            stakingToken.safeTransfer(user, pending);
            emit RewardPaid(user, pending);
        }
        stakers[user].rewardDebt = stakers[user].amount * accRewardPerShare / 1e12;
    }

    /**
     * @dev Processes incoming MON revenue from the Arena.
     * All received MON is considered 100% Ecosystem Yield.
     */
    function processRevenue() external payable nonReentrant {
        uint256 amount = msg.value;
        require(amount > 0, "AivoVault: No revenue to process");

        // The split is now handled at the source (AivoArena).
        // 100% of received MON here belongs to the Ecosystem pillars.
        emit Distribute(amount, 0, amount);
    }

    /**
     * @dev Update the 4-Pillar community distribution shares.
     * Total must always equal 10,000 BPS.
     */
    function setEcosystemShares(
        uint256 _warrior,
        uint256 _strategist,
        uint256 _support,
        uint256 _summoner
    ) external onlyOwner {
        require(_warrior + _strategist + _support + _summoner == BPS_DENOMINATOR, "AivoVault: Invalid total BPS");
        
        warriorShare = _warrior;
        strategistShare = _strategist;
        supportShare = _support;
        summonerShare = _summoner;

        emit ParameterUpdated("REWARD_SHARES_WARRIOR", _warrior);
        emit ParameterUpdated("REWARD_SHARES_STRATEGIST", _strategist);
        emit ParameterUpdated("REWARD_SHARES_SUPPORT", _support);
        emit ParameterUpdated("REWARD_SHARES_SUMMONER", _summoner);
    }

    /**
     * @dev Update the primary split between Rewards and Floor Guard.
     */
    function setDistributionRatios(uint256 _floorGuardBps, uint256 _buybackBps) external onlyOwner {
        require(_floorGuardBps <= 5000, "AivoVault: Floor Guard cap 50%");
        require(_buybackBps <= BPS_DENOMINATOR, "AivoVault: Invalid buyback BPS");
        
        floorGuardBps = _floorGuardBps;
        floorGuardBuybackBps = _buybackBps;

        emit ParameterUpdated("RATIO_FLOOR_GUARD", _floorGuardBps);
        emit ParameterUpdated("RATIO_FG_BUYBACK", _buybackBps);
    }

    /**
     * @dev The Reaper: Reclaims liquidity from a dead post-graduate token.
     * @param callpath Ambient sidecar callpath (usually 1 for WarmPath).
     * @param cmd Encoded burn command payload (constructed off-chain).
     */
    function reclaimGraduateLiquidity(uint16 callpath, bytes calldata cmd) external onlyOwner {
        dex.userCmd(callpath, cmd);
    }

    /**
     * @dev The Injection: Uses Floor Guard funds to pump $AIVO liquidity.
     * Splits monQty based on floorGuardBuybackBps.
     */
    function enforceRisingPriceFloor(
        address rewardToken, // $AIVO
        uint256 poolIdx,
        uint128 monQty,
        uint128 minAivoOut
    ) external onlyOwner {
        require(address(this).balance >= monQty, "AivoVault: Insufficient MON");

        uint256 buybackAmt = (uint256(monQty) * floorGuardBuybackBps) / BPS_DENOMINATOR;
        uint256 lpAmt = uint256(monQty) - buybackAmt;

        // 1. Swap for Buyback
        if (buybackAmt > 0) {
            dex.swap{value: buybackAmt}(
                address(0), rewardToken, poolIdx, true, false, uint128(buybackAmt), 
                0, 0, minAivoOut, 0
            );
        }

        // 2. LP Injection (Logic remains placeholder for specific tick range management)
        // emit LPInjected(lpAmt); 
    }

    /**
     * @dev Sets the Merkle Root for a Weekly Harvest epoch.
     * @param epoch The epoch ID (e.g. 1, 2, 3).
     * @param root The Merkle Root of (address, amount) pairs.
     * @param amount The total $AIVO amount allocated for this harvest.
     */
    function setHarvestRoot(uint256 epoch, bytes32 root, uint256 amount) external onlyOwner {
        require(harvests[epoch].root == bytes32(0), "AivoVault: Epoch already set");
        require(amount > 0, "AivoVault: Invalid amount");
        
        harvests[epoch] = Harvest({
            root: root,
            postTime: block.timestamp,
            totalAmount: amount,
            claimedAmount: 0,
            recycled: false
        });

        if (epoch > currentEpoch) currentEpoch = epoch;

        emit HarvestRootPosted(epoch, root, amount);
    }

    /**
     * @dev Allows users to claim their weekly $AIVO rewards via Merkle Proof.
     * Enforces the 1-week expiration rule.
     */
    function claimHarvest(uint256 epoch, uint256 amount, bytes32[] calldata proof) external nonReentrant {
        Harvest storage harvest = harvests[epoch];
        require(harvest.root != bytes32(0), "AivoVault: Epoch not found");
        require(block.timestamp <= harvest.postTime + 1 weeks, "AivoVault: Harvest expired");
        require(!hasClaimed[epoch][msg.sender], "AivoVault: Already claimed");

        // Verify Merkle Proof
        bytes32 leaf = keccak256(abi.encodePacked(msg.sender, amount));
        require(MerkleProof.verify(proof, harvest.root, leaf), "AivoVault: Invalid proof");

        hasClaimed[epoch][msg.sender] = true;
        harvest.claimedAmount += amount;

        stakingToken.safeTransfer(msg.sender, amount);
        emit HarvestClaimed(epoch, msg.sender, amount);
    }

    /**
     * @dev Reclaims expired, unclaimed $AIVO tokens from an epoch.
     */
    function recycleHarvest(uint256 epoch) external onlyOwner {
        Harvest storage harvest = harvests[epoch];
        require(harvest.root != bytes32(0), "AivoVault: Epoch not found");
        require(block.timestamp > harvest.postTime + 1 weeks, "AivoVault: Not expired yet");
        require(!harvest.recycled, "AivoVault: Already recycled");

        uint256 unclaimed = harvest.totalAmount - harvest.claimedAmount;
        harvest.recycled = true;

        if (unclaimed > 0) {
            stakingToken.safeTransfer(platformTreasury, unclaimed);
        }

        emit HarvestRecycled(epoch, unclaimed);
    }

    receive() external payable {}
}
