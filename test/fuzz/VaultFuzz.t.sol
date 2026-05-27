// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../../src/core/Vault.sol";
import "../../src/oracles/Oracle.sol";
import "../../src/tokens/GLP.sol";
import "../../src/libraries/PositionUtils.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockToken is ERC20 {
    constructor() ERC20("Wrapped Ether", "WETH") {}
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract VaultFuzzTest is Test {
    using stdStorage for StdStorage; // Required for .find() method usage

    Vault public vault;
    Oracle public oracle;
    GLP public glp;
    MockToken public weth;

    address public user = makeAddr("user");
    address public gov = makeAddr("gov");

    function setUp() public {
        oracle = new Oracle();
        vault = new Vault();
        glp = new GLP();
        weth = new MockToken();

        try glp.transferOwnership(address(vault)) {} catch {}

        vault.setOracle(address(oracle));
        vault.setGlp(address(glp));
        vault.setTokenConfig(address(weth), 18);

        oracle.addToken(address(weth));
        oracle.setPrice(address(weth), 2000 * 1e30); 

        weth.mint(user, 100_000 ether);
        weth.mint(address(vault), 1_000_000_000 ether);
    }

    function testFuzz_AddLiquidity(uint256 fuzzedAmount) public {
        vm.assume(fuzzedAmount > 0.001 ether);
        vm.assume(fuzzedAmount < 50_000 ether);

        vm.startPrank(user);
        weth.approve(address(vault), fuzzedAmount);

        uint256 expectedGlp = vault.addLiquidity(address(weth), fuzzedAmount, 0);
        vm.stopPrank();

        assertEq(glp.balanceOf(user), expectedGlp);
    }

    function testFuzz_RemoveLiquidity(uint256 depositAmount, uint256 fuzzedWithdrawPct) public {
        vm.assume(depositAmount > 0.01 ether && depositAmount < 10_000 ether);
        uint256 withdrawPct = bound(fuzzedWithdrawPct, 1, 100);

        vm.startPrank(user);
        weth.approve(address(vault), depositAmount);
        uint256 glpMinted = vault.addLiquidity(address(weth), depositAmount, 0);

        uint256 glpToBurn = (glpMinted * withdrawPct) / 100;
        vm.assume(glpToBurn > 0);

        // FIX: Find slot dynamically and write via vm.store inside the fuzz block execution loop
        uint256 slot = stdstore
            .target(address(vault))
            .sig("poolAmounts(address)")
            .with_key(address(weth))
            .find();
        vm.store(address(vault), bytes32(slot), bytes32(type(uint256).max / 2));

        vault.removeLiquidity(address(weth), glpToBurn, 0);
        vm.stopPrank();

        assertEq(glp.balanceOf(user), glpMinted - glpToBurn);
    }

    function testFuzz_OraclePriceImpact(uint256 fuzzedPrice) public {
        uint256 price = bound(fuzzedPrice, 1 * 1e30, 1_000_000 * 1e30);
        oracle.setPrice(address(weth), price);

        vm.startPrank(user);
        weth.approve(address(vault), 10 ether);
        uint256 glpAmount = vault.addLiquidity(address(weth), 10 ether, 0);
        vm.stopPrank();

        uint256 expectedUsdValue = (10 ether * price) / (10 ** 18);
        uint256 expectedGlp = expectedUsdValue / 1e30; 

        assertEq(glpAmount, expectedGlp);
    }
}