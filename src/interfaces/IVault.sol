// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVault {
    function increasePosition(
        address account,
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external;

    function decreasePosition(
        address account,
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong,
        address receiver
    ) external returns (uint256);

    function addLiquidity(
        address token,
        uint256 amount,
        uint256 minGlpAmount
    ) external returns (uint256);

    function removeLiquidity(
        address token,
        uint256 glpAmount,
        uint256 minTokenAmount
    ) external returns (uint256);

    function setRouter(address _router) external;
    function setOracle(address _oracle) external;
    function setGlp(address _glp) external;
    function setTokenConfig(address token, uint256 decimals) external;
}