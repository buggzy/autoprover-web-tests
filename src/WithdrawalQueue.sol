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

contract WithdrawalQueue {
    struct Req{address owner; uint256 shares; uint256 assets; uint256 claimableFrom; bool finalized; bool claimed;}
    IERC20Like public immutable shareToken; IERC20Like public immutable assetToken;
    address public keeper; uint256 public delay; uint256 public nextId=1; mapping(uint256=>Req) public reqs;
    constructor(address s,address a,address k,uint256 d){shareToken=IERC20Like(s);assetToken=IERC20Like(a);keeper=k;delay=d;}
    function requestWithdraw(uint256 shares,uint256 assets) external returns(uint256 id){
        require(shares>0&&assets>0,"a"); require(shareToken.transferFrom(msg.sender,address(this),shares),"p");
        id=nextId++; reqs[id]=Req(msg.sender,shares,assets,0,false,false);
    }
    function finalize(uint256 id) external {
        require(msg.sender==keeper,"k"); Req storage r=reqs[id]; require(!r.finalized,"f"); r.finalized=true; r.claimableFrom=block.timestamp+delay;
    }
    function claim(uint256 id) external {
        Req storage r=reqs[id]; require(msg.sender==r.owner&&r.finalized,"o"); require(block.timestamp>=r.claimableFrom,"t"); require(!r.claimed,"c"); r.claimed=true;
        require(assetToken.transfer(r.owner,r.assets),"t");
    }
}
