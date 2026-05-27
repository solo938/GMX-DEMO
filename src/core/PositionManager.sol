// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../interfaces/IVault.sol";
import "../interfaces/IPositionManager.sol";

contract PositionManager is IPositionManager {
    
    address public gov;
    IVault public vault;

    modifier onlyGov() {
        require(msg.sender == gov, "PositionManager: forbidden");
        _;
    }

    constructor(address _vault) {
        gov = msg.sender;
        vault = IVault(_vault);
    }

    function setGov(address _gov) external onlyGov {
        gov = _gov;
    }

    function openPosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external override {
        vault.increasePosition(
            msg.sender,
            collateralToken,
            indexToken,
            collateralDelta,
            sizeDelta,
            isLong
        );
    }

    function closePosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external override {
        vault.decreasePosition(
            msg.sender,
            collateralToken,
            indexToken,
            collateralDelta,
            sizeDelta,
            isLong,
            msg.sender
        );
    }

    function liquidatePosition(
        address account,
        address collateralToken,
        address indexToken,
        bool isLong
    ) external override {
        // Simplified - can be expanded later
        // vault.liquidatePosition(account, collateralToken, indexToken, isLong);
    }
}