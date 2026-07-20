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

contract MockOracle { uint256 internal _price=1e18; function price() external view returns(uint256){return _price;} function setPrice(uint256 p) external {require(p>0,"p"); _price=p;} }
contract TinyLend {
    IERC20Like public immutable collateralToken; IERC20Like public immutable debtToken; MockOracle public immutable oracle;
    uint256 public immutable liquidationThreshold; uint256 public immutable liquidationBonus;
    mapping(address=>uint256) public collateralOf; mapping(address=>uint256) public debtOf; uint256 public totalDebt;
    constructor(address c,address d,address o){collateralToken=IERC20Like(c);debtToken=IERC20Like(d);oracle=MockOracle(o);liquidationThreshold=75e16;liquidationBonus=5e16;}
    function _healthy(address u) internal view returns(bool){
        if(debtOf[u]==0) return true;
        return collateralOf[u]*oracle.price()/1e18*liquidationThreshold/1e18>=debtOf[u];
    }
    function depositCollateral(uint256 a) external {require(collateralToken.transferFrom(msg.sender,address(this),a),"p"); collateralOf[msg.sender]+=a;}
    function withdrawCollateral(uint256 a) external {
        require(collateralOf[msg.sender]>=a,"b"); collateralOf[msg.sender]-=a; require(_healthy(msg.sender),"h");
        require(collateralToken.transfer(msg.sender,a),"t");
    }
    function borrow(uint256 a) external {
        debtOf[msg.sender]+=a; totalDebt+=a; require(_healthy(msg.sender),"h"); require(debtToken.transfer(msg.sender,a),"t");
    }
    function repay(uint256 a) external {
        require(debtOf[msg.sender]>=a,"d"); require(debtToken.transferFrom(msg.sender,address(this),a),"p");
        debtOf[msg.sender]-=a; totalDebt-=a;
    }
    function liquidate(address user,uint256 debtAmount) external {
        require(!_healthy(user),"h"); require(debtAmount>0&&debtAmount<=debtOf[user],"a");
        uint256 seize=debtAmount*1e18/oracle.price()*(1e18+liquidationBonus)/1e18; if(seize>collateralOf[user]) seize=collateralOf[user];
        require(debtToken.transferFrom(msg.sender,address(this),debtAmount),"r");
        debtOf[user]-=debtAmount; totalDebt-=debtAmount; collateralOf[user]-=seize;
        require(collateralToken.transfer(msg.sender,seize),"s");
    }
}
