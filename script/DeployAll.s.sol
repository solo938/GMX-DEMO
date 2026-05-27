// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/core/Vault.sol";
import "../src/core/Router.sol";
import "../src/core/PositionManager.sol";
import "../src/oracles/Oracle.sol";
import "../src/tokens/GLP.sol";
import "../src/tokens/GMX.sol";

contract DeployAll is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(deployerPrivateKey);

        // Deploy Oracle
        Oracle oracle = new Oracle();

        // Deploy Vault
        Vault vault = new Vault();

        // Deploy GLP
        GLP glp = new GLP();

        // Deploy GMX Token
        GMX gmx = new GMX();

        // Deploy Router
        Router router = new Router(address(vault));

        // Deploy PositionManager
        PositionManager positionManager = new PositionManager(address(vault));

        // Setup Vault
        vault.setRouter(address(router));
        vault.setOracle(address(oracle));
        vault.setGlp(address(glp));

        // Setup Oracle (example tokens - replace with real addresses)
        // oracle.addToken(0x...); // e.g., WETH
        // oracle.setPrice(0x..., 2000 * 1e30); // Example price

        console.log("Deployment Complete!");
        console.log("Vault:", address(vault));
        console.log("Router:", address(router));
        console.log("Oracle:", address(oracle));
        console.log("GLP:", address(glp));
        console.log("GMX:", address(gmx));
        console.log("PositionManager:", address(positionManager));

        vm.stopBroadcast();
    }
}