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

contract MiniSwap {
    IERC20Like public immutable tokenA; IERC20Like public immutable tokenB;
    uint256 public reserveA; uint256 public reserveB; uint256 public totalSupply;
    mapping(address=>uint256) public balanceOf; uint256 public immutable feeBps;
    constructor(address a,address b){tokenA=IERC20Like(a);tokenB=IERC20Like(b);feeBps=30;}
    function _sqrt(uint256 x) internal pure returns(uint256 y){
        if(x==0)return 0; uint256 z=(x+1)/2; y=x; while(z<y){y=z;z=(x/z+z)/2;}
    }
    function mint(uint256 amountA,uint256 amountB,address to) external returns(uint256 shares){
        require(to!=address(0),"t");
        require(tokenA.transferFrom(msg.sender,address(this),amountA),"a");
        require(tokenB.transferFrom(msg.sender,address(this),amountB),"b");
        
        if(totalSupply==0) shares=_sqrt(amountA*amountB);
        else {{ uint256 s1=amountA*totalSupply/reserveA; uint256 s2=amountB*totalSupply/reserveB; shares=s1<s2?s1:s2; }}
        require(shares>0,"s"); totalSupply+=shares; balanceOf[to]+=shares; reserveA=tokenA.balanceOf(address(this)); reserveB=tokenB.balanceOf(address(this));
    }
    function burn(uint256 liquidity,address to) external returns(uint256 amountA,uint256 amountB){
        require(balanceOf[msg.sender]>=liquidity,"b");
        amountA=liquidity*reserveA/totalSupply; amountB=liquidity*reserveB/totalSupply;
        balanceOf[msg.sender]-=liquidity; totalSupply-=liquidity;
        require(tokenA.transfer(to,amountA),"a"); require(tokenB.transfer(to,amountB),"b"); reserveA=tokenA.balanceOf(address(this)); reserveB=tokenB.balanceOf(address(this));
    }
    function swapExactAForB(uint256 amountAIn,uint256 minBOut,address to) external returns(uint256 amountBOut){
        require(amountAIn>0&&to!=address(0),"arg");
        require(tokenA.transferFrom(msg.sender,address(this),amountAIn),"pull");
        uint256 x=amountAIn*(10000-feeBps); amountBOut=x*reserveA/(reserveB*10000+x);
        require(amountBOut>0,"out"); require(amountBOut>=minBOut,"slip");
        require(tokenB.transfer(to,amountBOut),"push"); reserveA=tokenA.balanceOf(address(this)); reserveB=tokenB.balanceOf(address(this));
    }
}
