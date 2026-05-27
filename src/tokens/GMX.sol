// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title GMX Token
 * @notice Governance and utility token for the minimal GMX protocol
 */
contract GMX is ERC20, Ownable {
    
    uint256 public constant MAX_SUPPLY = 13_250_000 * 10 ** 18; // 13.25M (similar to original GMX)

    constructor() 
        ERC20("GMX", "GMX") 
        Ownable(msg.sender) 
    {
        // Mint initial supply to deployer / treasury
        _mint(msg.sender, MAX_SUPPLY);
    }

    /**
     * @notice Mint new GMX tokens (only owner)
     * @dev Can be restricted further with timelock/governance later
     */
    function mint(address to, uint256 amount) external onlyOwner {
        require(totalSupply() + amount <= MAX_SUPPLY, "GMX: max supply exceeded");
        _mint(to, amount);
    }

    /**
     * @notice Burn GMX tokens
     */
    function burn(uint256 amount) external {
        _burn(msg.sender, amount);
    }

    /**
     * @notice Burn from address (with allowance)
     */
    function burnFrom(address account, uint256 amount) external {
        _spendAllowance(account, msg.sender, amount);
        _burn(account, amount);
    }
}