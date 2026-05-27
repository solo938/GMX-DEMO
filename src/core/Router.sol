// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../interfaces/IVault.sol";

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract Router is ReentrancyGuard {
    using SafeERC20 for IERC20;

    address public gov;
    IVault public vault;

    event IncreasePosition(address indexed account, address collateralToken, address indexToken, uint256 sizeDelta, bool isLong);
    event DecreasePosition(address indexed account, address collateralToken, address indexToken, uint256 sizeDelta, bool isLong);

    modifier onlyGov() {
        require(msg.sender == gov, "Router: forbidden");
        _;
    }

    constructor(address _vault) {
        gov = msg.sender;
        vault = IVault(_vault);
    }

    function setGov(address _gov) external onlyGov {
        gov = _gov;
    }

    /* ==================== POSITION FUNCTIONS ==================== */

    function increasePosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external nonReentrant {
        IERC20(collateralToken).safeTransferFrom(msg.sender, address(vault), collateralDelta);

        vault.increasePosition(
            msg.sender,
            collateralToken,
            indexToken,
            collateralDelta,
            sizeDelta,
            isLong
        );

        emit IncreasePosition(msg.sender, collateralToken, indexToken, sizeDelta, isLong);
    }

    function decreasePosition(
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external nonReentrant returns (uint256) {
        return vault.decreasePosition(
            msg.sender,
            collateralToken,
            indexToken,
            collateralDelta,
            sizeDelta,
            isLong,
            msg.sender
        );
    }

    /* ==================== LIQUIDITY FUNCTIONS ==================== */

    function addLiquidity(
        address token,
        uint256 amount,
        uint256 minGlpAmount
    ) external nonReentrant returns (uint256) {
        IERC20(token).safeTransferFrom(msg.sender, address(vault), amount);
        return vault.addLiquidity(token, amount, minGlpAmount);
    }

    function removeLiquidity(
        address token,
        uint256 glpAmount,
        uint256 minTokenAmount
    ) external nonReentrant returns (uint256) {
        return vault.removeLiquidity(token, glpAmount, minTokenAmount);
    }
}