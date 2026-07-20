// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ActionTimelock {
    address public immutable admin; address public proposer; address public executor; uint256 public immutable delay;
    mapping(bytes32=>bool) public queued; mapping(bytes32=>bool) public executed;
    constructor(address p,address e,uint256 d){admin=msg.sender;proposer=p;executor=e;delay=d;}
    function setRoles(address p,address e) external {require(msg.sender==admin,"a"); proposer=p; executor=e;}
    function queue(address target,uint256 value,bytes calldata data,uint256 eta) external returns(bytes32 id){
        require(msg.sender==proposer,"p"); require(eta>=block.timestamp+delay,"eta");
        id=keccak256(abi.encode(target,value,data,eta)); require(!queued[id]&&!executed[id],"dup"); queued[id]=true;
    }
    function cancel(bytes32 id) external { require(msg.sender==admin,"a"); require(queued[id],"q"); queued[id]=false; }
    function execute(address target,uint256 value,bytes calldata data,uint256 eta) external payable {
        require(msg.sender==executor,"ex"); bytes32 id=keccak256(abi.encode(target,value,data,eta)); require(queued[id]&&!executed[id],'s'); executed[id]=true; queued[id]=false;
        require(block.timestamp>=eta,"early"); (bool ok,)=target.call{value:value}(data); require(ok,"c");
    }
}
