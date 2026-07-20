// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IGovToken {
    function balanceOf(address) external view returns(uint256);
    function balanceOfAt(address,uint256) external view returns(uint256);
    function snapshot() external returns(uint256);
}
contract TokenGovernor {
    struct P {address proposer; address target; bytes data; uint256 snapshot; uint256 end; uint256 forVotes; uint256 againstVotes; bool executed;}
    IGovToken public immutable token; uint256 public immutable votingPeriod; uint256 public immutable proposalThreshold; uint256 public immutable quorum;
    uint256 public proposalCount; mapping(uint256=>P) public proposals; mapping(uint256=>mapping(address=>bool)) public hasVoted;
    constructor(address t,uint256 vp,uint256 th,uint256 q){token=IGovToken(t);votingPeriod=vp;proposalThreshold=th;quorum=q;}
    function propose(address target,bytes calldata data) external returns(uint256 id){
        require(token.balanceOf(msg.sender)>=proposalThreshold,"th"); id=++proposalCount; uint256 snap=token.snapshot();
        proposals[id]=P(msg.sender,target,data,snap,block.timestamp+votingPeriod,0,0,false);
    }
    function vote(uint256 id,bool support) external {
        P storage p=proposals[id]; require(block.timestamp<=p.end,"p"); require(!hasVoted[id][msg.sender],"v"); hasVoted[id][msg.sender]=true; uint256 w=token.balanceOfAt(msg.sender,p.snapshot); require(w>0,"w");
        if(support) p.forVotes+=w; else p.againstVotes+=w;
    }
    function execute(uint256 id) external {
        P storage p=proposals[id]; require(block.timestamp>p.end&&p.forVotes>p.againstVotes,"f"); require(p.forVotes>=quorum,"q"); require(!p.executed,"e"); p.executed=true;
        (bool ok,)=p.target.call(p.data); require(ok,"c");
    }
}
contract SnapshotToken {
    mapping(address=>uint256) public balanceOf;
    uint256 public currentSnapshot;
    mapping(uint256=>mapping(address=>uint256)) internal snapBalance;
    mapping(uint256=>mapping(address=>bool)) internal snapSet;
    function snapshot() external returns(uint256){return ++currentSnapshot;}
    function _consume(address a) internal {
        uint256 id=currentSnapshot; if(id==0) return;
        if(!snapSet[id][a]){ snapBalance[id][a]=balanceOf[a]; snapSet[id][a]=true; }
    }
    function mint(address to,uint256 a) external {_consume(to); balanceOf[to]+=a;}
    function transfer(address to,uint256 a) external returns(bool){
        _consume(msg.sender); _consume(to); balanceOf[msg.sender]-=a; balanceOf[to]+=a; return true;
    }
    function balanceOfAt(address a,uint256 id) external view returns(uint256){
        require(id>0 && id<=currentSnapshot,"id");
        if(snapSet[id][a]) return snapBalance[id][a];
        if(id==currentSnapshot) return balanceOf[a];
        for(uint256 j=id+1;j<=currentSnapshot;j++){ if(snapSet[j][a]) return snapBalance[j][a]; }
        return balanceOf[a];
    }
}
