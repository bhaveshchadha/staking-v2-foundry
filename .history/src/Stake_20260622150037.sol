// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract Stake {
    event Staked(address indexed user, uint256 amount);

    event Unstaked(address indexed user, uint256 amount);

    event RewardsClaimed(address indexed user, uint256 amount);

    IERC20 public token;
    uint256 public constant APR = 10;

    mapping(address => uint256) public stakedBalance;
    mapping(address => uint256) public stakedAt;
    mapping(address => uint256) public rewardEarned;

    constructor(address tokenAddress) {
        require(tokenAddress != address(0), "Invalid Token");
        token = IERC20(tokenAddress);
    }

    //     stake tokens

    function stake(uint256 amount) public {
        require(amount > 0, "Amount can't be 0");
        require(
            token.allowance(msg.sender, address(this)) >= amount,
            "Approve tokens first"
        );

        if (stakedBalance[msg.sender] != 0) {
            updateRewards(msg.sender);
        }

        stakedBalance[msg.sender] += amount;
        stakedAt[msg.sender] = block.timestamp;

        bool success = token.transferFrom(msg.sender, address(this), amount);
        require(success, "Token transfer failed");

        emit Staked(msg.sender, amount);
    }

    // unstake tokens

    function unStake() public {
        require(stakedBalance[msg.sender] != 0, "No stake to Unstake");
        updateRewards(msg.sender);
        uint256 amount = stakedBalance[msg.sender] + rewardEarned[msg.sender];
        require(
            amount <= token.balanceOf(address(this)),
            "Contract has insufficient tokens currently"
        );

        stakedBalance[msg.sender] = 0;
        rewardEarned[msg.sender] = 0;
        bool success = token.transfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit Unstaked(msg.sender, amount);
    }
    // claim rewards on them
    function claimRewards() public {
        require(stakedBalance[msg.sender] != 0, "No stake to Claim rewards");
        updateRewards(msg.sender);
        require(
            (rewardEarned[msg.sender]) <= token.balanceOf(address(this)),
            "Contract has insufficient tokens currently"
        );

        uint256 amount = rewardEarned[msg.sender];
        rewardEarned[msg.sender] = 0;
        stakedAt[msg.sender] = block.timestamp;
        bool success = token.transfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit RewardsClaimed(msg.sender, amount);
    }
    // calculate reward
    function updateRewards(address user) internal {
        rewardEarned[user] +=
            (stakedBalance[user] * APR * (block.timestamp - stakedAt[user])) /
            (365 days * 100);

        
    }
}

contract Stake {
    event Staked(address indexed user, uint256 amount);

    event Unstaked(address indexed user, uint256 amount);

    event RewardsClaimed(address indexed user, uint256 amount);

    IERC20 public token;
    uint256 public constant APR = 10;

    mapping(address => uint256) public stakedBalance;
    mapping(address => uint256) public stakedAt;
    mapping(address => uint256) public rewardEarned;

    constructor(address tokenAddress) {
        require(tokenAddress != address(0), "Invalid Token");
        token = IERC20(tokenAddress);
    }

    //     stake tokens

    function stake(uint256 amount) public {
        require(amount > 0, "Amount can't be 0");
        require(
            token.allowance(msg.sender, address(this)) >= amount,
            "Approve tokens first"
        );

        if (stakedBalance[msg.sender] != 0) {
            updateRewards(msg.sender);
        }

        stakedBalance[msg.sender] += amount;
        stakedAt[msg.sender] = block.timestamp;

        bool success = token.transferFrom(msg.sender, address(this), amount);
        require(success, "Token transfer failed");

        emit Staked(msg.sender, amount);
    }

    // unstake tokens

    function unStake() public {
        require(stakedBalance[msg.sender] != 0, "No stake to Unstake");
        updateRewards(msg.sender);
        uint256 amount = stakedBalance[msg.sender] + rewardEarned[msg.sender];
        require(
            amount <= token.balanceOf(address(this)),
            "Contract has insufficient tokens currently"
        );

        stakedBalance[msg.sender] = 0;
        rewardEarned[msg.sender] = 0;
        bool success = token.transfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit Unstaked(msg.sender, amount);
    }
    // claim rewards on them
    function claimRewards() public {
        require(stakedBalance[msg.sender] != 0, "No stake to Claim rewards");
        updateRewards(msg.sender);
        require(
            (rewardEarned[msg.sender]) <= token.balanceOf(address(this)),
            "Contract has insufficient tokens currently"
        );

        uint256 amount = rewardEarned[msg.sender];
        rewardEarned[msg.sender] = 0;
        stakedAt[msg.sender] = block.timestamp;
        bool success = token.transfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit RewardsClaimed(msg.sender, amount);
    }
    // calculate reward
    function updateRewards(address user) internal {
        rewardEarned[user] +=
            (stakedBalance[user] * APR * (block.timestamp - stakedAt[user])) /
            (365 days * 100);

        
    }
}
