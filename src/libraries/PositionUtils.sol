// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../libraries/Constants.sol";

library PositionUtils {
    
    function getPositionKey(
        address account,
        address collateralToken,
        address indexToken,
        bool isLong
    ) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(account, collateralToken, indexToken, isLong));
    }

    function validateLeverage(
        uint256 size,
        uint256 collateral
    ) internal pure {
        require(collateral > 0, "PositionUtils: insufficient collateral");
        require(
            size * Constants.BASIS_POINTS_DIVISOR <= collateral * Constants.MAX_LEVERAGE,
            "PositionUtils: max leverage exceeded"
        );
    }

    function calculateEntryPrice(
        uint256 currentSize,
        uint256 currentAveragePrice,
        uint256 sizeDelta,
        uint256 markPrice
    ) internal pure returns (uint256) {
        if (currentSize == 0) {
            return markPrice;
        }
        uint256 nextSize = currentSize + sizeDelta;
        return (currentAveragePrice * currentSize + markPrice * sizeDelta) / nextSize;
    }
}