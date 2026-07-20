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

contract MiniBridgeEscrow {
    IERC20Like public immutable token; address public owner; address public relayer; uint256 public locked;
    mapping(bytes32=>bool) public processed;
    constructor(address t,address r){token=IERC20Like(t);owner=msg.sender;relayer=r;}
    function setRelayer(address r) external {require(msg.sender==owner,"o"); relayer=r;}
    function lock(uint256 amount,uint256 destChain,address recipient) external {
        require(amount>0&&recipient!=address(0),"a");
        require(token.transferFrom(msg.sender,address(this),amount),"p"); locked+=amount;
    }
    function unlock(uint256 amount,uint256,address recipient,bytes32 depositId) external {
        require(msg.sender==relayer,"r"); require(!processed[depositId],'p'); processed[depositId]=true; require(amount<=locked,'l'); locked-=amount; require(token.transfer(recipient,amount),"t");
    }
}
