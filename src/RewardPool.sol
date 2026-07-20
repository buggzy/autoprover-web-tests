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

contract RewardPool {
    struct Pool{IERC20Like lp; uint256 alloc; uint256 acc; uint256 last;}
    struct User{uint256 amount; uint256 rewardDebt;}
    IERC20Like public immutable rewardToken; address public owner; uint256 public rewardPerSecond;
    Pool[] public pools; mapping(uint256=>mapping(address=>User)) public users;
    constructor(address r){rewardToken=IERC20Like(r); owner=msg.sender;}
    function setRewardPerSecond(uint256 v) external {require(msg.sender==owner,"o"); rewardPerSecond=v;}
    function addPool(address lp,uint256 alloc) external {require(msg.sender==owner,"o"); pools.push(Pool(IERC20Like(lp),alloc,0,block.timestamp));}
    function _updatePool(uint256 pid) internal {
        Pool storage p=pools[pid]; if(block.timestamp<=p.last) return;
        uint256 supply=p.lp.balanceOf(address(this));
        if(supply>0&&p.alloc>0){ uint256 reward=(block.timestamp-p.last)*rewardPerSecond*p.alloc; p.acc+=reward*1e18/supply; }
        p.last=block.timestamp;
    }
    function pending(uint256 pid,address u) public view returns(uint256){
        Pool memory pool=pools[pid]; User memory user=users[pid][u];
        uint256 acc=pool.acc; uint256 supply=pool.lp.balanceOf(address(this));
        if(block.timestamp>pool.last&&supply>0){acc+=((block.timestamp-pool.last)*rewardPerSecond*pool.alloc)*1e18/supply;}
        return user.amount*(acc-user.rewardDebt)/1e18;
    }
    function deposit(uint256 pid,uint256 amount) external {
        _updatePool(pid); User storage user=users[pid][msg.sender]; Pool storage pool=pools[pid];
        if(user.amount>0){uint256 due=user.amount*(pool.acc-user.rewardDebt)/1e18; if(due>0) require(rewardToken.transfer(msg.sender,due),"t");}
        if(amount>0){require(pool.lp.transferFrom(msg.sender,address(this),amount),"p"); user.amount+=amount;}
        user.rewardDebt=user.amount*pool.acc/1e18;
    }
    function withdraw(uint256 pid,uint256 amount) external {
        _updatePool(pid); User storage user=users[pid][msg.sender]; Pool storage pool=pools[pid];
        require(user.amount>=amount,"b");
        uint256 due=user.amount*(pool.acc-user.rewardDebt)/1e18; if(due>0) require(rewardToken.transfer(msg.sender,due),"t");
        if(amount>0){user.amount-=amount; require(pool.lp.transfer(msg.sender,amount),"p");}
        user.rewardDebt=user.amount*pool.acc/1e18;
        user.rewardDebt=user.amount*pool.acc/1e18;
    }
}
