// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MockERC20 {
    string public name="Mock"; string public symbol="M"; uint8 public decimals=18;
    uint256 public totalSupply;
    mapping(address=>uint256) public balanceOf;
    mapping(address=>mapping(address=>uint256)) public allowance;
    function mint(address to,uint256 a) external { totalSupply+=a; balanceOf[to]+=a; }
    function approve(address s,uint256 a) external returns(bool){ allowance[msg.sender][s]=a; return true; }
    function transfer(address to,uint256 a) external returns(bool){ _t(msg.sender,to,a); return true; }
    function transferFrom(address f,address to,uint256 a) external returns(bool){
        require(allowance[f][msg.sender]>=a,"al"); allowance[f][msg.sender]-=a; _t(f,to,a); return true; }
    function _t(address f,address to,uint256 a) internal {
        require(balanceOf[f]>=a,"b"); unchecked{balanceOf[f]-=a; balanceOf[to]+=a;} }
}
interface IERC20Like {
    function balanceOf(address) external view returns(uint256);
    function transfer(address,uint256) external returns(bool);
    function transferFrom(address,address,uint256) external returns(bool);
}

contract StakeFarm {
    uint256 public constant DURATION=7 days;
    IERC20Like public immutable stakeToken; IERC20Like public immutable rewardToken;
    address public immutable owner;
    uint256 public totalStaked; mapping(address=>uint256) public staked;
    uint256 public rewardRate; uint256 public rewardPerTokenStored; uint256 public lastUpdateTime; uint256 public periodFinish;
    mapping(address=>uint256) public userPaid; mapping(address=>uint256) public rewards;
    constructor(address s,address r){stakeToken=IERC20Like(s);rewardToken=IERC20Like(r);owner=msg.sender;}
    function lastTime() public view returns(uint256){return block.timestamp<periodFinish?block.timestamp:periodFinish;}
    
    function rewardPerToken() public view returns(uint256){
        if(totalStaked==0) return rewardPerTokenStored;
        return rewardPerTokenStored+(lastTime()-lastUpdateTime)*rewardRate*1e18/totalStaked;
    }
    function earned(address a) public view returns(uint256){ return staked[a]*(rewardPerToken()-userPaid[a])/1e18+rewards[a]; }
    function _update(address a) internal {
        rewardPerTokenStored=rewardPerToken(); lastUpdateTime=lastTime();
        if(a!=address(0)){rewards[a]=earned(a); userPaid[a]=rewardPerTokenStored;}
    }
    function notifyReward(uint256 amount) external {
        require(msg.sender==owner,"own"); _update(address(0));
        require(rewardToken.transferFrom(msg.sender,address(this),amount),"pull");
        if(block.timestamp>=periodFinish) rewardRate=amount/DURATION;
        else rewardRate=(amount+(periodFinish-block.timestamp)*rewardRate)/DURATION;
        lastUpdateTime=block.timestamp; periodFinish=block.timestamp+DURATION;
    }
    function stake(uint256 amount) external {
        require(amount>0,"z"); _update(msg.sender);
        require(stakeToken.transferFrom(msg.sender,address(this),amount),"pull");
        staked[msg.sender]+=amount; totalStaked+=amount;
    }
    function unstake(uint256 amount) external {
        require(amount>0&&staked[msg.sender]>=amount,"z"); _update(msg.sender);
        staked[msg.sender]-=amount; totalStaked-=amount; rewards[msg.sender]=0;
        require(stakeToken.transfer(msg.sender,amount),"push");
    }
    function claim() external {
        _update(msg.sender); uint256 r=rewards[msg.sender]; require(r>0,"r"); rewards[msg.sender]=0;
        require(rewardToken.transfer(msg.sender,r),"push");
    }
}
