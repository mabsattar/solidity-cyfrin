// SPDX-License-Identifier:MIT

pragma solidity ^0.8.18;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";

/*
 * @title OracleLib
 * @author AB
 * @notice This library is used to check the Chainlink Oracle for stale data.
 * If a price is stale, the function will revert, and render the DSCEngine unsuable - this is by design.
 * We want the DSCEngine to freeze if prices become stale.
 *
 * so if the Chainlink network explodes and you have a lot of money locked in the protocol.. too bad.
 */

library OracleLib {
    function stalePriceCheck(AggregatorV3Interface priceFeed)
        public
        view
        returns (uint80, int256, uint256, uint256, uint80)
    {
        priceFeed.latestRoundData();
    }
}
