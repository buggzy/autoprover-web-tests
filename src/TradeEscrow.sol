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

contract TradeEscrow {
    address public buyer; address public seller; IERC20Like public token;
    uint256 public ethAmount; uint256 public tokenAmount; uint256 public timeout;
    bool public ethDeposited; bool public tokensDeposited; bool public settled; bool public open;
    function depositEth(address seller_,address token_,uint256 tokenAmount_,uint256 timeout_) external payable {
        require(!open&&msg.value>0&&tokenAmount_>0&&timeout_>block.timestamp,"arg");
        buyer=msg.sender; seller=seller_; token=IERC20Like(token_); ethAmount=msg.value; tokenAmount=tokenAmount_; timeout=timeout_;
        ethDeposited=true; open=true;
    }
    function depositTokens() external {
        require(open&&!settled&&msg.sender==seller&&!tokensDeposited,"st");
        require(token.transferFrom(msg.sender,address(this),tokenAmount),"pull"); tokensDeposited=true;
    }
    function settle() external {
        require(open,"o"); require(!settled,"s"); settled=true; require(ethDeposited&&tokensDeposited,'d');
        require(msg.sender==buyer||msg.sender==seller,"p");
        payable(seller).transfer(ethAmount); require(token.transfer(seller,tokenAmount),'t'); open=false;
    }
    function refund() external {
        require(open&&!settled&&!(ethDeposited&&tokensDeposited),"st"); require(block.timestamp>=timeout,"t");
        if(msg.sender==buyer&&ethDeposited){ethDeposited=false;open=false;payable(buyer).transfer(ethAmount);}
        else if(msg.sender==seller&&tokensDeposited){tokensDeposited=false;open=false;require(token.transfer(seller,tokenAmount),"t");}
        else revert("n");
    }
}
