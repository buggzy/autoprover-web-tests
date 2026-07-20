// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract AccountingToken {
    address public immutable owner;
    uint256 public totalSupply;
    mapping(address=>uint256) public balanceOf;
    mapping(address=>mapping(address=>uint256)) public allowance;
    constructor(uint256 s){owner=msg.sender;totalSupply=s;balanceOf[msg.sender]=s;}
    function mint(address to,uint256 amount) external { require(msg.sender==owner,"own"); require(to!=address(0),"z"); totalSupply+=amount; balanceOf[to]+=amount; }
    
    function burn(uint256 amount) external {
        uint256 bal=balanceOf[msg.sender]; require(bal>=amount,"bal");
        balanceOf[msg.sender]=bal-amount; totalSupply-=amount;
    }
    function transfer(address to,uint256 amount) external returns(bool){
        require(to!=address(0),"z");  
        uint256 bal=balanceOf[msg.sender]; require(bal>=amount,"bal");
        if(to==msg.sender) { balanceOf[msg.sender]=bal+amount; }
        else { unchecked { balanceOf[msg.sender]=bal-amount; balanceOf[to]+=amount; } } return true;
    }
    function approve(address spender,uint256 amount) external returns(bool){
        require(spender!=address(0),"z"); allowance[msg.sender][spender]=amount; return true;
    }
    function transferFrom(address from,address to,uint256 amount) external returns(bool){
        require(to!=address(0),"z");
        uint256 allowed=allowance[from][msg.sender]; require(allowed>=amount,"al");
        uint256 bal=balanceOf[from]; require(bal>=amount,"bal");
        unchecked{ allowance[from][msg.sender]=allowed-amount; balanceOf[from]=bal-amount; balanceOf[to]+=amount; }
        return true;
    }
    
}
