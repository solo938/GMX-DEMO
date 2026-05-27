// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library Constants {
    uint256 public constant PRICE_PRECISION = 10 ** 30;
    uint256 public constant BASIS_POINTS_DIVISOR = 10000;
    
    uint256 public constant MIN_LEVERAGE = 10000;     // 1x
    uint256 public constant MAX_LEVERAGE = 500000;    // 50x
    
    uint256 public constant MAINTENANCE_MARGIN = 500; // 5%
    uint256 public constant MIN_COLLATERAL_USD = 10 * PRICE_PRECISION; // $10
    
    uint256 public constant FUNDING_RATE_PRECISION = 1000000;
    uint256 public constant FUNDING_INTERVAL = 8 hours;
    
    uint256 public constant MAX_FEE_BASIS_POINTS = 500; // 5%
    
    address public constant ZERO_ADDRESS = address(0);
}