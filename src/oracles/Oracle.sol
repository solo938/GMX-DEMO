// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "../libraries/Constants.sol";

/**
 * @title Oracle
 * @notice Minimal price oracle for the GMX-like Vault
 */
contract Oracle {
    address public gov;

    mapping(address => uint256) public prices;
    mapping(address => bool) public isTokenSupported;

    event PriceUpdated(address indexed token, uint256 price);
    event TokenAdded(address indexed token);
    event TokenRemoved(address indexed token);

    modifier onlyGov() {
        require(msg.sender == gov, "Oracle: forbidden");
        _;
    }

    constructor() {
        gov = msg.sender;
    }

    function setGov(address _gov) external onlyGov {
        require(_gov != address(0), "Oracle: invalid address");
        gov = _gov;
    }

    function setPrice(address token, uint256 price) external onlyGov {
        require(isTokenSupported[token], "Oracle: token not supported");
        require(price > 0, "Oracle: invalid price");
        prices[token] = price;
        emit PriceUpdated(token, price);
    }

    function addToken(address token) external onlyGov {
        require(token != address(0), "Oracle: invalid token");
        isTokenSupported[token] = true;
        emit TokenAdded(token);
    }

    function removeToken(address token) external onlyGov {
        isTokenSupported[token] = false;
        emit TokenRemoved(token);
    }

    function getMinPrice(address token) external view returns (uint256) {
        require(isTokenSupported[token], "Oracle: token not supported");
        uint256 price = prices[token];
        require(price > 0, "Oracle: price not set");
        return price;
    }

    function getMaxPrice(address token) external view returns (uint256) {
        require(isTokenSupported[token], "Oracle: token not supported");
        uint256 price = prices[token];
        require(price > 0, "Oracle: price not set");
        return price;
    }

    function getPrices(address token) external view returns (uint256 minPrice, uint256 maxPrice) {
        minPrice = this.getMinPrice(token);   // ← Fixed: use 'this.'
        maxPrice = this.getMaxPrice(token);   // ← Fixed: use 'this.'
    }
}