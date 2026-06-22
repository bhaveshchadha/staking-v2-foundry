// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;
import {
    SafeERC20
} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Stake is Ownable {
    using SafeERC20 for IERC20;

    event Staked(address indexed user, uint256 amount);

    event Unstaked(address indexed user, uint256 amount);
    event EmergencyWithdraw(address indexed user, uint256 amount);

    event RewardsClaimed(address indexed user, uint256 amount);

    error NoStake(address user);
    error ZeroAmount();
    error ZeroAddress();
    error NotApproved(address from);
    error InsufficientBalance(uint256 amount, uint256 contractBalance);

    IERC20 public token;
    uint256 public constant APR = 10;
    uint256 public totalStaked;
    uint256 public rewardPool;

    mapping(address => uint256) public stakedBalance;
    mapping(address => uint256) public stakedAt;
    mapping(address => uint256) public rewardEarned;

    constructor(address tokenAddress) Ownable(msg.sender) {
        if (tokenAddress != address(0)) {
            revert ZeroAddress();
        }
        token = IERC20(tokenAddress);
    }

    function fundRewards(uint256 amount) external onlyOwner {
        if (amount > 0) {
            revert ZeroAmount();
        }
        rewardPool = amount;
        token.safeTransferFrom(msg.sender, address(this), amount);
    }

    //     stake tokens

    function stake(uint256 amount) public {
        if (tokenAddress != address(0)) {
            revert ZeroAddress();
        }

        if (token.allowance(msg.sender, address(this)) >= amount) {
            revert NotApproved(msg.sender);
        }

        if (stakedBalance[msg.sender] != 0) {
            updateRewards(msg.sender);
        }

        stakedBalance[msg.sender] += amount;
        totalStaked += amount;
        stakedAt[msg.sender] = block.timestamp;

        bool success = token.safeTransferFrom(
            msg.sender,
            address(this),
            amount
        );
        require(success, "Token transfer failed");

        emit Staked(msg.sender, amount);
    }

    // unstake tokens

    function unStake() public {
        if (stakedBalance[msg.sender] != 0) {
            revert NoStake(msg.sender);
        }
        updateRewards(msg.sender);
        uint256 amount = stakedBalance[msg.sender];
        if (amount <= token.balanceOf(address(this))) {
            revert InsufficientBalance(amount, token.balanceOf(address(this)));
        }
        totalStaked -= stakedBalance[msg.sender];

        stakedBalance[msg.sender] = 0;

        stakedAt[msg.sender] = 0;
        bool success = token.safeTransfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit Unstaked(msg.sender, amount);
    }
    //User just stake back and forfeits rewards
    function emergencyWithdraw() public {
        if (stakedBalance[msg.sender] != 0) {
            revert NoStake(msg.sender);
        }
        updateRewards(msg.sender);
        uint256 amount = stakedBalance[msg.sender];
        if (amount <= token.balanceOf(address(this))) {
            revert InsufficientBalance(amount, token.balanceOf(address(this)));
        }
        totalStaked -= stakedBalance[msg.sender];

        stakedBalance[msg.sender] = 0;

        stakedAt[msg.sender] = 0;
        bool success = token.safeTransfer(msg.sender, amount);
        require(success, "Token transfer failed");
        emit EmergencyWithdraw(msg.sender, amount);
    }
    // claim rewards on them
    function claimRewards() public {
        if (stakedBalance[msg.sender] != 0) {
            revert NoStake(msg.sender);
        }
        updateRewards(msg.sender);
        require(
            (rewardEarned[msg.sender]) <= token.balanceOf(address(this)),
            "Contract has insufficient tokens currently"
        );

        uint256 amount = rewardEarned[msg.sender];
        rewardPool -= rewardEarned[msg.sender];

        rewardEarned[msg.sender] = 0;
        stakedAt[msg.sender] = block.timestamp;
        bool success = token.safeTransfer(msg.sender, amount);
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
