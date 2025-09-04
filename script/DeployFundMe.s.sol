// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {Config} from "./Config.s.sol"; // import the Config contract

contract DeployFundMe is Script {
    function run() external returns (FundMe) {
        //before no fees because it isn't a transaction
        Config config = new Config(); // create a new instance of the Config contract
        address priceFeed = config.activeNetworkConfig(); // get the price feed address from the active network configuration

        //after fees because it is a transaction
        vm.startBroadcast();
        FundMe fundMe = new FundMe(priceFeed); // automatically deploy the FundMe contract with the price feed address
        vm.stopBroadcast();
        return fundMe; // return the deployed contract instance
    }
}
