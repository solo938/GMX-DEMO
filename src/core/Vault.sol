// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Constants} from "../libraries/Constants.sol";
import {Math} from "../libraries/Math.sol";
import {PositionUtils} from "../libraries/PositionUtils.sol";
import {IOracle} from "../interfaces/IOracle.sol";
import {GLP} from "../tokens/GLP.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title Vault
 * @notice Core contract for liquidity and perpetual positions
 */
contract Vault is ReentrancyGuard {
    using Math for uint256;
    using SafeERC20 for IERC20;

    struct Position {
        uint256 size;              // USD (1e30 precision)
        uint256 collateral;        // USD (1e30 precision)
        uint256 averagePrice;
        uint256 entryFundingRate;
        uint256 reserveAmount;
        int256 realizedPnl;
        uint256 lastIncreasedTime;
        bool isLong;
    }

    address public gov;
    address public router;
    address public oracle;
    address public glp;

    mapping(address => bool) public whitelistedTokens;
    mapping(address => uint256) public tokenDecimals;
    mapping(address => uint256) public poolAmounts;
    mapping(address => uint256) public reservedAmounts;
    mapping(address => uint256) public feeReserves;

    mapping(bytes32 => Position) public positions;

    // Events
    event IncreasePosition(
        bytes32 key,
        address indexed account,
        address collateralToken,
        address indexToken,
        uint256 collateralDeltaUsd,
        uint256 sizeDelta,
        bool isLong,
        uint256 price
    );

    event DecreasePosition(
        bytes32 key,
        address indexed account,
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong,
        uint256 price
    );

    constructor() {
        gov = msg.sender;
    }

    modifier onlyGov() {
        _onlyGov();
        _;
    }

    modifier onlyRouter() {
        _onlyRouter();
        _;
    }

    function _onlyGov() internal view {
        require(msg.sender == gov, "Vault: forbidden");
    }

    function _onlyRouter() internal view {
        require(msg.sender == router, "Vault: forbidden");
    }

    function setRouter(address _router) external onlyGov {
        router = _router;
    }

    function setOracle(address _oracle) external onlyGov {
        require(_oracle != address(0), "Vault: invalid oracle");
        oracle = _oracle;
    }

    function setGlp(address _glp) external onlyGov {
        require(_glp != address(0), "Vault: invalid glp");
        glp = _glp;
    }

    function setTokenConfig(address token, uint256 decimals) external onlyGov {
        require(token != address(0), "Vault: invalid token");
        whitelistedTokens[token] = true;
        tokenDecimals[token] = decimals;
    }

    /* ==================== POSITION FUNCTIONS ==================== */

    function increasePosition(
        address account,
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong
    ) external onlyRouter nonReentrant {
        require(whitelistedTokens[collateralToken], "Vault: token not whitelisted");
        require(sizeDelta > 0, "Vault: invalid sizeDelta");

        bytes32 key = PositionUtils.getPositionKey(account, collateralToken, indexToken, isLong);
        Position storage position = positions[key];

        uint256 markPrice = isLong ? _getMaxPrice(indexToken) : _getMinPrice(indexToken);

        uint256 collateralDeltaUsd = _transferIn(collateralToken, collateralDelta);

        if (position.size == 0) {
            position.isLong = isLong;
            position.averagePrice = markPrice;
        } else {
            position.averagePrice = PositionUtils.calculateEntryPrice(
                position.size, position.averagePrice, sizeDelta, markPrice
            );
        }

        position.size += sizeDelta;
        position.collateral += collateralDeltaUsd;
        position.lastIncreasedTime = block.timestamp;

        uint256 reserveDelta = _usdToTokenMax(collateralToken, sizeDelta);
        position.reserveAmount += reserveDelta;
        reservedAmounts[collateralToken] += reserveDelta;

        PositionUtils.validateLeverage(position.size, position.collateral);

        emit IncreasePosition(key, account, collateralToken, indexToken, collateralDeltaUsd, sizeDelta, isLong, markPrice);
    }

    function decreasePosition(
        address account,
        address collateralToken,
        address indexToken,
        uint256 collateralDelta,
        uint256 sizeDelta,
        bool isLong,
        address receiver
    ) external onlyRouter nonReentrant returns (uint256) {
        bytes32 key = PositionUtils.getPositionKey(account, collateralToken, indexToken, isLong);
        Position storage position = positions[key];

        require(position.size >= sizeDelta, "Vault: insufficient size");

        uint256 markPrice = isLong ? _getMinPrice(indexToken) : _getMaxPrice(indexToken);

        (, uint256 usdOutAfterFee) = _reduceCollateral(position, sizeDelta, collateralDelta, markPrice);

        if (position.size == sizeDelta) {
            delete positions[key];
        } else {
            position.size -= sizeDelta;
            position.collateral -= collateralDelta;
        }

        uint256 tokenAmountOut = _usdToTokenMin(collateralToken, usdOutAfterFee);
        _transferOut(collateralToken, tokenAmountOut, receiver);

        emit DecreasePosition(key, account, collateralToken, indexToken, collateralDelta, sizeDelta, isLong, markPrice);
        return tokenAmountOut;
    }

    /* ==================== LIQUIDITY FUNCTIONS ==================== */

    function addLiquidity(
        address token,
        uint256 amount,
        uint256 minGlpAmount
    ) external nonReentrant returns (uint256 glpAmount) {
        require(whitelistedTokens[token], "Vault: token not whitelisted");
        require(glp != address(0), "Vault: GLP not set");

        uint256 collateralDeltaUsd = _transferIn(token, amount);

        glpAmount = collateralDeltaUsd / Constants.PRICE_PRECISION;

        require(glpAmount >= minGlpAmount, "Vault: insufficient GLP output");

        GLP(glp).mint(msg.sender, glpAmount);

        return glpAmount;
    }

    function removeLiquidity(
        address token,
        uint256 glpAmount,
        uint256 minTokenAmount
    ) external nonReentrant returns (uint256 tokenAmount) {
        require(whitelistedTokens[token], "Vault: token not whitelisted");
        require(glp != address(0), "Vault: GLP not set");

        GLP(glp).burn(msg.sender, glpAmount);

        tokenAmount = glpAmount * (10 ** tokenDecimals[token]);

        require(tokenAmount >= minTokenAmount, "Vault: insufficient token output");

        _transferOut(token, tokenAmount, msg.sender);

        return tokenAmount;
    }

    /* ==================== INTERNAL HELPERS ==================== */

    function _transferIn(address token, uint256 amount) internal returns (uint256 usdAmount) {
        uint256 balanceBefore = IERC20(token).balanceOf(address(this));
        
        IERC20(token).safeTransferFrom(msg.sender, address(this), amount);
        
        uint256 actualAmount = IERC20(token).balanceOf(address(this)) - balanceBefore;
        poolAmounts[token] += actualAmount;

        usdAmount = _tokenToUsdMin(token, actualAmount);
    }

    function _transferOut(address token, uint256 tokenAmount, address receiver) internal {
        IERC20(token).safeTransfer(receiver, tokenAmount);
        poolAmounts[token] -= tokenAmount;
    }

    function _getMinPrice(address token) internal view returns (uint256) {
        return IOracle(oracle).getMinPrice(token);
    }

    function _getMaxPrice(address token) internal view returns (uint256) {
        return IOracle(oracle).getMaxPrice(token);
    }

    function _tokenToUsdMin(address token, uint256 tokenAmount) internal view returns (uint256) {
        if (tokenAmount == 0) return 0;
        uint256 price = _getMinPrice(token);
        return tokenAmount * price / (10 ** tokenDecimals[token]);
    }

    function _usdToTokenMin(address token, uint256 usdAmount) internal view returns (uint256) {
        if (usdAmount == 0) return 0;
        uint256 price = _getMinPrice(token);
        return usdAmount * (10 ** tokenDecimals[token]) / price;
    }

    function _usdToTokenMax(address token, uint256 usdAmount) internal view returns (uint256) {
        if (usdAmount == 0) return 0;
        uint256 price = _getMaxPrice(token);
        return usdAmount * (10 ** tokenDecimals[token]) / price;
    }

    function _reduceCollateral(
        Position storage /*position*/,
        uint256 /*sizeDelta*/,
        uint256 collateralDelta,
        uint256 /*markPrice*/
    ) internal pure returns (uint256 usdOut, uint256 usdOutAfterFee) {
        usdOut = collateralDelta;
        usdOutAfterFee = usdOut;
        return (usdOut, usdOutAfterFee);
    }
}