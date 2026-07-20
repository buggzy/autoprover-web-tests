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

contract MiniOrderBook {
    enum Side{Buy,Sell}
    struct Order{address trader; Side side; uint256 remaining; uint256 price; bool active;}
    IERC20Like public immutable baseToken; IERC20Like public immutable quoteToken;
    uint256 public nextId=1; mapping(uint256=>Order) public orders;
    constructor(address b,address q){baseToken=IERC20Like(b);quoteToken=IERC20Like(q);}
    function placeSell(uint256 amountBase,uint256 price) external returns(uint256 id){
        require(amountBase>0&&price>0,"a"); require(baseToken.transferFrom(msg.sender,address(this),amountBase),"p");
        id=nextId++; orders[id]=Order(msg.sender,Side.Sell,amountBase,price,true);
    }
    function placeBuy(uint256 amountBase,uint256 price) external returns(uint256 id){
        require(amountBase>0&&price>0,"a"); uint256 q=amountBase*price/1e18;
        require(quoteToken.transferFrom(msg.sender,address(this),q),"p");
        id=nextId++; orders[id]=Order(msg.sender,Side.Buy,amountBase,price,true);
    }
    function cancel(uint256 id) external {
        Order storage o=orders[id]; require(o.active,"a"); require(msg.sender==o.trader,"t"); o.active=false;
        if(o.side==Side.Sell) require(baseToken.transfer(o.trader,o.remaining),"b");
        else require(quoteToken.transfer(o.trader,o.remaining*o.price/1e18),"q");
    }
    function fill(uint256 id,uint256 amountBase) external {
        Order storage o=orders[id]; require(o.active,"a"); require(msg.sender!=o.trader,"self");
        require(amountBase>0&&amountBase<=o.remaining,"m"); uint256 quoteAmount=amountBase*o.price/1e18;
        o.remaining-=amountBase; if(o.remaining==0) o.active=false;
        if(o.side==Side.Sell){require(quoteToken.transferFrom(msg.sender,o.trader,quoteAmount),"q"); require(baseToken.transfer(msg.sender,amountBase),"b");}
        else {require(baseToken.transferFrom(msg.sender,o.trader,amountBase),"b"); require(quoteToken.transfer(msg.sender,quoteAmount),"q");}
    }
}
