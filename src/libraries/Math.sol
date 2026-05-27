// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./Constants.sol";

library Math {
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }

    function mulDiv(uint256 a, uint256 b, uint256 denominator) internal pure returns (uint256 result) {
        unchecked {
            uint256 prod0 = a * b;
            require(prod0 / a == b, "Math: mulDiv overflow");
            return prod0 / denominator;
        }
    }

    function toPrecision(uint256 amount, uint256 decimals) internal pure returns (uint256) {
        return amount * (Constants.PRICE_PRECISION / (10 ** decimals));
    }

    function percentage(uint256 amount, uint256 bps) internal pure returns (uint256) {
        return mulDiv(amount, bps, Constants.BASIS_POINTS_DIVISOR);
    }
}