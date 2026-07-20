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

contract VestingCliff {
    struct S{address beneficiary; IERC20Like token; uint256 amount; uint256 start; uint256 cliff; uint256 duration; uint256 released;}
    address public immutable owner; uint256 public nextId=1; mapping(uint256=>S) public schedules;
    constructor(){owner=msg.sender;}
    function fund(address b,address t,uint256 amount,uint256 start,uint256 cliff,uint256 duration) external returns(uint256 id){
        require(msg.sender==owner&&b!=address(0)&&amount>0&&duration>0&&cliff<=duration,"a");
        require(IERC20Like(t).transferFrom(msg.sender,address(this),amount),"p");
        id=nextId++; schedules[id]=S(b,IERC20Like(t),amount,start,cliff,duration,0);
    }
    function releasable(uint256 id) public view returns(uint256){ S storage s=schedules[id]; 
        if(block.timestamp < s.start + s.cliff) return 0;
        if(block.timestamp >= s.start + s.duration) return s.amount - s.released;
        return s.amount * (block.timestamp - s.start) / s.duration - s.released; }
    function release(uint256 id) external {
        S storage s=schedules[id]; require(msg.sender==s.beneficiary,"b"); uint256 a=releasable(id); require(a>0,"z"); s.released+=a; require(s.token.transfer(s.beneficiary,a),"t");
    }
}
