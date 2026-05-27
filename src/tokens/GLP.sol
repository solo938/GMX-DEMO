// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title GLP (GMX Liquidity Provider Token)
 * @notice ERC20 token representing liquidity in the Vault pool
 */
contract GLP is ERC20, Ownable {
    
    constructor() 
        ERC20("GMX Liquidity Provider", "GLP") 
        Ownable(msg.sender) 
    {}

    /**
     * @notice Mint GLP tokens (called by Vault when adding liquidity)
     */
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    /**
     * @notice Burn GLP tokens (called by Vault when removing liquidity)
     */
    function burn(address from, uint256 amount) external onlyOwner {
        _burn(from, amount);
    }

    /**
     * @notice Optional: Allow Vault to transfer GLP on behalf of users (if needed later)
     */
    function approveVault(address vault) external {
        _approve(msg.sender, vault, type(uint256).max);
    }
}