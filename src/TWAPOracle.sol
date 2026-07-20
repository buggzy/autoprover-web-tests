// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TWAPOracle {
    uint256 public price0Cumulative; uint256 public lastPrice; uint256 public lastUpdateTime; uint256 public startTime; uint256 public period;
    constructor(uint256 period_){period=period_; startTime=block.timestamp; lastUpdateTime=block.timestamp;}
    function update(uint256 price) external {
        require(price>0,"p"); require(block.timestamp>lastUpdateTime,"t");
        uint256 dt=block.timestamp-lastUpdateTime; price0Cumulative+=lastPrice*dt; lastPrice=price; lastUpdateTime=block.timestamp;
    }
    function consult() external view returns(uint256){
        require(block.timestamp-startTime>=period,"w");
        uint256 dt=block.timestamp-startTime; require(dt>0,"dt");
        uint256 cum=price0Cumulative+lastPrice*(block.timestamp-lastUpdateTime);
        return cum/dt;
    }
}
