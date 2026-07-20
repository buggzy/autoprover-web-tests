// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract LinearBondingCurve {
    uint256 public immutable slope; uint256 public totalSupply; mapping(address=>uint256) public balanceOf;
    constructor(uint256 s){require(s>0,"s"); slope=s;}
    function buy(uint256 tokens) external payable {
        require(tokens>0,"z"); uint256 cost=slope*(2*totalSupply+tokens)*tokens/2/1e18; require(msg.value==cost,"eth");
        balanceOf[msg.sender]+=tokens; totalSupply+=tokens;
    }
    function sell(uint256 tokens) external {
        require(tokens>0&&balanceOf[msg.sender]>=tokens,"b"); uint256 payout=slope*(2*totalSupply-tokens)*tokens/2/1e18;
        balanceOf[msg.sender]-=tokens; totalSupply-=tokens;
        (bool ok,)=msg.sender.call{value:payout}(""); require(ok,"e");
    }
}
