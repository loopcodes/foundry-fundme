// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {DevOpsTools} from "lib/foundry-devops/src/DevOpsTools.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 constant SEND_VALUE = 0.1 ether; // 0.1 ETH is equal to 100000000000000000 wei

    function fundFundMe(address mostRecentlyDeployed) public {
        // fund the most recently deployed FundMe contract
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}(); // fund the contract with SEND_VALUE
        vm.stopBroadcast();
        console.log("Funded contract with %s", SEND_VALUE);
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid); // get the most recently deployed FundMe contract

        fundFundMe(mostRecentlyDeployed); // call the fundFundMe function
    }
}

contract WithdrawFundMe is Script {
    function withdrawFundMe(address mostRecentlyDeployed) public {
        // fund the most recently deployed FundMe contract
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw(); // fund the contract with SEND_VALUE
        vm.stopBroadcast();
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid); // get the most recently deployed FundMe contract

        withdrawFundMe(mostRecentlyDeployed); // call the fundFundMe function
    }
}
