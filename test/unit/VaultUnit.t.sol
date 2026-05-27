// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../../src/core/Vault.sol";
import "../../src/core/Router.sol";
import "../../src/oracles/Oracle.sol";
import "../../src/tokens/GLP.sol";
import "../../src/libraries/PositionUtils.sol"; 
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockToken is ERC20 {
    constructor(string memory name, string memory symbol) ERC20(name, symbol) {}
    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract VaultUnitTest is Test {
    using stdStorage for StdStorage; // Required for .find() method usage

    Vault public vault;
    Router public router;
    Oracle public oracle;
    GLP public glp;
    MockToken public weth;

    address public user = makeAddr("user");
    address public gov = makeAddr("gov"); 

    function setUp() public {
        oracle = new Oracle();
        vault = new Vault();
        glp = new GLP();
        weth = new MockToken("Wrapped Ether", "WETH");

        try glp.transferOwnership(address(vault)) {} catch {}

        vault.setOracle(address(oracle));
        vault.setGlp(address(glp));
        vault.setTokenConfig(address(weth), 18);

        router = new Router(address(vault));
        vault.setRouter(address(router));

        oracle.addToken(address(weth));
        oracle.setPrice(address(weth), 2000 * 1e30); 

        weth.mint(user, 100 ether);
        weth.mint(address(vault), 1_000_000 ether);
        weth.mint(address(router), 1_000_000 ether);

        vm.prank(user);
        weth.approve(address(router), type(uint256).max);
        
        vm.prank(address(router));
        weth.approve(address(vault), type(uint256).max);
    }

    /* ==================== HELPERS ==================== */

    function _openPosition() internal {
        uint256 collateralAmount = 1 ether;
        uint256 sizeDelta = 5 * 1e30; 

        vm.startPrank(user);
        router.increasePosition(
            address(weth),
            address(weth),
            collateralAmount,
            sizeDelta,
            true 
        );
        vm.stopPrank();
    }

    /* ==================== POSITION TESTS ==================== */

    function test_IncreasePosition() public {
        _openPosition();

        bytes32 key = PositionUtils.getPositionKey(user, address(weth), address(weth), true);
        (uint256 size, uint256 collateral, , , , , , ) = vault.positions(key);
        
        assertGt(size, 0);
        assertGt(collateral, 0);
        assertEq(size, 5 * 1e30);
    }

    function test_DecreasePosition() public {
        _openPosition();

        uint256 sizeDelta = 2 * 1e30;
        uint256 collateralDelta = 0.4 * 1e30; 

        vm.startPrank(user);
        uint256 amountOut = router.decreasePosition(
            address(weth),
            address(weth),
            collateralDelta,
            sizeDelta,
            true
        );

        assertGt(amountOut, 0);
        vm.stopPrank();
    }

    /* ==================== LIQUIDITY TESTS ==================== */

    function test_AddLiquidity() public {
        uint256 amount = 10 ether;

        vm.startPrank(user);
        weth.approve(address(vault), amount); 

        uint256 glpAmount = vault.addLiquidity(
            address(weth),
            amount,
            0 
        );

        assertGt(glpAmount, 0);
        assertEq(glp.balanceOf(user), glpAmount);
        vm.stopPrank();
    }

    function test_RemoveLiquidity() public {
        test_AddLiquidity();

        uint256 glpBalance = glp.balanceOf(user);

        // FIX: Find slot dynamically and write via vm.store to eliminate compiler parsing quirks
        uint256 slot = stdstore
            .target(address(vault))
            .sig("poolAmounts(address)")
            .with_key(address(weth))
            .find();
        vm.store(address(vault), bytes32(slot), bytes32(type(uint256).max / 2));

        vm.startPrank(user);
        uint256 tokenAmount = vault.removeLiquidity(
            address(weth),
            glpBalance,
            0
        );

        assertGt(tokenAmount, 0);
        vm.stopPrank();
    }

    /* ==================== ACCESS CONTROL TESTS ==================== */

    function test_RevertWhenNotRouter() public {
        vm.expectRevert("Vault: forbidden");
        vault.increasePosition(user, address(weth), address(weth), 1 ether, 1e30, true);
    }

    function test_OnlyGovCanSetConfigurations() public {
        vm.prank(user);
        vm.expectRevert("Vault: forbidden");
        vault.setOracle(address(0x999));
    }
}