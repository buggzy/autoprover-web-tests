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

contract EnglishAuction {
    IERC20Like public immutable prizeToken; address public seller; uint256 public prizeAmount; uint256 public startPrice; uint256 public endTime;
    address public highestBidder; uint256 public highestBid; bool public started; bool public claimed; mapping(address=>uint256) public credits;
    constructor(address p){prizeToken=IERC20Like(p);}
    function start(uint256 prizeAmount_,uint256 startPrice_,uint256 duration) external {
        require(!started&&prizeAmount_>0&&duration>0,"a");
        require(prizeToken.transferFrom(msg.sender,address(this),prizeAmount_),"p");
        seller=msg.sender; prizeAmount=prizeAmount_; startPrice=startPrice_; endTime=block.timestamp+duration; started=true;
    }
    function bid() external payable {
        require(started,"s"); require(block.timestamp<endTime,"e"); require(msg.value>=startPrice&&msg.value>highestBid,"b");
        if(highestBidder!=address(0)){ credits[highestBidder]+=highestBid; }
        highestBidder=msg.sender; highestBid=msg.value;
    }
    function withdrawCredit() external {
        uint256 c=credits[msg.sender]; require(c>0,"z"); credits[msg.sender]=0; (bool ok,)=msg.sender.call{value:c}(""); require(ok,"e");
    }
    function claim() external {
        require(started&&block.timestamp>=endTime,"t"); require(!claimed,"c"); claimed=true;
        if(highestBidder==address(0)) require(prizeToken.transfer(seller,prizeAmount),"p");
        else {require(prizeToken.transfer(highestBidder,prizeAmount),"p"); (bool ok,)=seller.call{value:highestBid}(""); require(ok,"e");}
    }
}
