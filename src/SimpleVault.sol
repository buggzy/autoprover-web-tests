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

contract SimpleVault {
    IERC20Like public immutable token;
    uint256 public totalSupply;
    mapping(address=>uint256) public balanceOf;
    mapping(address=>mapping(address=>uint256)) public allowance;
    constructor(address t){token=IERC20Like(t);}
    uint256 tA; function totalAssets() public view returns(uint256){return tA;}
    function approve(address s,uint256 a) external {allowance[msg.sender][s]=a;}
    function deposit(uint256 assets,address receiver) external returns(uint256 shares){
        require(assets>0&&receiver!=address(0),"arg");
        shares = totalSupply==0 ? assets : assets*totalSupply/totalAssets();
        require(shares>0,"shares");
        require(token.transferFrom(msg.sender,address(this),assets),"pull"); tA+=assets;
        totalSupply+=shares; balanceOf[receiver]+=shares;
    }
    function withdraw(uint256 assets,address receiver,address owner_) external returns(uint256){
        require(assets>0&&receiver!=address(0)&&assets<=totalAssets(),"arg");
        uint256 shares=(assets*totalSupply + totalAssets()-1)/totalAssets();
        require(shares>0&&balanceOf[owner_]>=shares,"shares");
        
        if(msg.sender!=owner_){ uint256 a=allowance[owner_][msg.sender]; require(a>=shares,"al"); allowance[owner_][msg.sender]=a-shares; }
        balanceOf[owner_]-=shares; totalSupply-=shares; tA-=assets; require(token.transfer(receiver,assets),"push");
        return shares;
    }
}
