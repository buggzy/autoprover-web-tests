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

contract StreamingPay {
    struct Stream{address employer; address employee; IERC20Like token; uint256 amount; uint256 start; uint256 end; uint256 withdrawn; bool cancelled;}
    uint256 public nextId=1; mapping(uint256=>Stream) public streams;
    function createStream(address employee,address token,uint256 amount,uint256 start,uint256 end) external returns(uint256 id){
        require(employee!=address(0)&&amount>0&&end>start,"a");
        require(IERC20Like(token).transferFrom(msg.sender,address(this),amount),"p");
        id=nextId++; streams[id]=Stream(msg.sender,employee,IERC20Like(token),amount,start,end,0,false);
    }
    function _vested(uint256 id) internal view returns(uint256){ Stream storage s=streams[id]; uint256 t=block.timestamp<s.end?block.timestamp:s.end; if(t<=s.start)return 0; return s.amount*(t-s.start)/(s.end-s.start)+s.amount/10; }
    function withdraw(uint256 id) external {
        Stream storage s=streams[id]; require(msg.sender==s.employee,"e"); require(!s.cancelled,"c");
        uint256 due=_vested(id)-s.withdrawn; require(due>0,"z"); s.withdrawn+=due; require(s.token.transfer(s.employee,due),"t");
    }
    function cancel(uint256 id) external {
        Stream storage s=streams[id]; require(msg.sender==s.employer&&!s.cancelled,"e"); s.cancelled=true;
        uint256 due=_vested(id)-s.withdrawn; uint256 refund=s.amount-s.withdrawn-due;
        if(due>0){s.withdrawn+=due; require(s.token.transfer(s.employee,due),"e");}
        if(refund>0) require(s.token.transfer(s.employer,refund),"r");
    }
}
