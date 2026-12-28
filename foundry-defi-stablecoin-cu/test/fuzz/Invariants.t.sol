// SPDX-License-Identifier: MIT

// Have our invariant aka properties

// What are our invariants

// 1. The total supply of DSC should be less than total value of collateral
// 2. Getter view functions should never revert < evergreen invariant

pragma solidity 0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {DeployDSC} from "../../script/DeployDSC.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {DSCEngine} from "../../src/DSCEngine.sol";
import {DecentralizedStableCoin} from "../../src/DecentralizedStableCoin.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {Handler} from "./Handler.t.sol";

contract InvariantsTest is StdInvariant, Test {
    DeployDSC deployer;
    HelperConfig config;
    DSCEngine engine;
    DecentralizedStableCoin dsc;
    address weth;
    address wbtc;
    Handler handler;

    function setUp() external {
        deployer = new DeployDSC();
        (dsc, engine, config) = deployer.run();
        (,, weth, wbtc,) = config.activeNetworkConfig();
        // targetContract(address(engine));
        handler = new Handler(engine, dsc);
        targetContract(address(handler));
    }

    function invariant_protocolMustHaveMoreValueThanTotalSupply() public view {
        // get  the value of all the collateral in the protocol
        // compare it to all the deb (dsc)
        uint256 totalProtocolSupply = dsc.totalSupply();
        uint256 totalWethDeposited = IERC20(weth).balanceOf(address(engine));
        uint256 totalBtcDeposited = IERC20(wbtc).balanceOf(address(engine));

        uint256 totalWethUsdValue = engine.getUsdValue(weth, totalWethDeposited);
        uint256 totalWbtcUsdValue = engine.getUsdValue(wbtc, totalBtcDeposited);

        console.log("totalWethUsdValue", totalWethUsdValue);
        console.log("totalWbtcUsdValue", totalWbtcUsdValue);
        console.log("totalProcotolSupply", totalProtocolSupply);
        console.log("Times mint called", handler.timesMintIsCalled());

        assert(totalWethUsdValue + totalWbtcUsdValue >= totalProtocolSupply);
    }

    function invariant_gettersShouldNotRevert() public view {
        engine.getLiquidationBonus();
        engine.getPrecision();
        // engine.getHealthFactor();
        // engine.getDsc();
    }
}
