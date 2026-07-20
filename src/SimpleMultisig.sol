// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleMultisig {
    struct Tx{address to; uint256 value; bytes data; bool executed; uint256 confirmations;}
    mapping(address=>bool) public isOwner; address[] public owners; uint256 public required; uint256 public txCount;
    mapping(uint256=>Tx) public txs; mapping(uint256=>mapping(address=>bool)) public confirmed;
    constructor(address[] memory o,uint256 r){
        require(o.length>0&&r>0&&r<=o.length,"a");
        for(uint256 i=0;i<o.length;i++){require(o[i]!=address(0)&&!isOwner[o[i]],"o"); isOwner[o[i]]=true; owners.push(o[i]);}
        required=r;
    }
    receive() external payable {}
    function submit(address to,uint256 value,bytes calldata data) external returns(uint256 id){ require(isOwner[msg.sender],"o"); id=++txCount; txs[id]=Tx(to,value,data,false,0); }
    function confirm(uint256 id) external {
        require(isOwner[msg.sender],"o"); require(id>0&&id<=txCount&&!txs[id].executed&&!confirmed[id][msg.sender],"s");
        confirmed[id][msg.sender]=true; txs[id].confirmations++;
    }
    function revoke(uint256 id) external {
        require(isOwner[msg.sender]&&confirmed[id][msg.sender],"c"); confirmed[id][msg.sender]=false; txs[id].confirmations--;
    }
    function execute(uint256 id) external {
        require(isOwner[msg.sender],"o"); Tx storage tx_=txs[id]; require(!tx_.executed,"e"); tx_.executed=true;
        require(tx_.confirmations>=required,"c"); (bool ok,)=tx_.to.call{value:tx_.value}(tx_.data); require(ok,"x");
    }
}
