// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IFeed { function latestAnswer() external view returns(int256); }
contract PriceFeedRegistry {
    address public owner; address public pendingOwner; mapping(address=>address) public feeds;
    constructor(){owner=msg.sender;}
    
    function transferOwnership(address n) external {require(msg.sender==owner,"o"); pendingOwner=n;}
    function acceptOwnership() external {require(msg.sender==pendingOwner,"p"); owner=msg.sender; pendingOwner=address(0);}

    function setFeed(address asset,address feed) external { require(msg.sender==owner||msg.sender==pendingOwner,"o"); feeds[asset]=feed; }
    function getPrice(address asset) external view returns(uint256){
        address f=feeds[asset]; require(f!=address(0),"f"); int256 a=IFeed(f).latestAnswer(); require(a>0,"p"); return uint256(a);
    }
}
