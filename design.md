# StakeFarm
Stake stakeToken, earn rewardToken over DURATION=7 days.
- stake/unstake update reward index first; amount>0; cannot unstake more than staked.
- only owner notifyReward; streams rewards; claim pays earned and zeroes pending.
- unstake does not forfeit already earned rewards.
- aggregate claimed rewards cannot exceed notified rewards (modulo rounding dust).
