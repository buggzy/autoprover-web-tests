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

contract MerkleAirdrop {
    IERC20Like public immutable token; bytes32 public merkleRoot; address public immutable owner;
    mapping(uint256=>bool) public claimed; bool public claimedAny;
    constructor(address t,bytes32 r){token=IERC20Like(t);merkleRoot=r;owner=msg.sender;}
    function setRoot(bytes32 r) external {require(msg.sender==owner,"o"); require(!claimedAny,"f"); merkleRoot=r;}
    function claim(uint256 index,address account,uint256 amount,bytes32[] calldata proof) external {
        require(msg.sender==account,"a"); require(!claimed[index],'c'); claimed[index]=true; claimedAny=true;
        bytes32 leaf=keccak256(abi.encodePacked(index,account,amount));
        require(_verify(proof,merkleRoot,leaf),"p"); require(token.transfer(account,amount),"t");
    }
    function _verify(bytes32[] calldata proof,bytes32 root,bytes32 leaf) internal pure returns(bool){
        bytes32 h=leaf; for(uint256 i=0;i<proof.length;i++){bytes32 p=proof[i]; h=h<=p?keccak256(abi.encodePacked(h,p)):keccak256(abi.encodePacked(p,h));}
        return h==root;
    }
}
