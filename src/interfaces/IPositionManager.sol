// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IPositionManager {
    function openPosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external;

    function closePosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external;

    function liquidatePosition(
        address account,
        address collateralToken,
        address indexToken,
        bool isLong
    ) external;
}