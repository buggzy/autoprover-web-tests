// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract WETHLite {
    uint256 public totalSupply; mapping(address=>uint256) public balanceOf; mapping(address=>mapping(address=>uint256)) public allowance;
    function deposit() external payable {require(msg.value>0,"z"); balanceOf[msg.sender]+=msg.value; totalSupply+=msg.value;}
    function withdraw(uint256 amount) external {require(balanceOf[msg.sender]>=amount,"b"); balanceOf[msg.sender]-=amount; totalSupply-=amount; (bool ok,)=msg.sender.call{value:amount}(""); require(ok,"e");}
    function approve(address s,uint256 a) external returns(bool){allowance[msg.sender][s]=a; return true;}
    function transfer(address to,uint256 a) external returns(bool){balanceOf[msg.sender]-=a; balanceOf[to]+=a; return true;}
    function transferFrom(address f,address to,uint256 a) external returns(bool){allowance[f][msg.sender]-=a; balanceOf[f]-=a; balanceOf[to]+=a; return true;}
}
