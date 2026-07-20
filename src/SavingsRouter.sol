// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVault {
    function deposit(uint256 assets,address receiver) external returns(uint256);
    function withdraw(uint256 assets,address receiver,address owner) external returns(uint256);
}
contract SavingsRouter {
    address public owner; mapping(address=>bool) public allowed; mapping(address=>mapping(address=>uint256)) public sharesOf;
    constructor(){owner=msg.sender;}
    function setVault(address vault,bool ok) external {require(msg.sender==owner,"o"); allowed[vault]=ok;}
    function deposit(address vault,uint256 assets) external returns(uint256 s){
        require(allowed[vault],"a"); s=IVault(vault).deposit(assets,address(this)); sharesOf[msg.sender][vault]+=s;
    }
    function withdraw(address vault,uint256 assets) external { require(allowed[vault],"a"); require(sharesOf[msg.sender][vault]>0,'s'); uint256 sh=IVault(vault).withdraw(assets,msg.sender,address(this)); require(sharesOf[msg.sender][vault]>=sh,'sh'); sharesOf[msg.sender][vault]-=sh; }
}
