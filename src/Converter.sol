// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18; // solidity version

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library Converter { // use library to make it reusable
        // function to get coin price from real world data
    function getPrice(AggregatorV3Interface priceFeed) internal view returns (uint256) {
        //get the address 0x694AA1769357215DE4FAC081bf1f309aDC325306
        // get the ABI
        (, int256 price,,,) = priceFeed.latestRoundData();
        // return price in decimals because decimals don't work. always make sure to use the correct amount of units
        return uint256(price * 1e10);
    }

    // function to get conversion rate of the value based of the price
    function getRate(uint256 ethAmount, AggregatorV3Interface priceFeed) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = (ethPrice * ethAmount) / 1e18; // always multiply before dividing
        return ethAmountInUsd;
    }
}
