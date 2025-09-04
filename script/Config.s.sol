// Mock data for testing purposes
// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3.sol"; // import the MockV3Aggregator contract for the mock data

contract Config is Script {
    NetworkConfig public activeNetworkConfig; // variable to store the active network configuration

    uint8 public constant DECIMALS = 18; // decimals for the price feed
    int256 public constant INITIAL_PRICE = 2000e8; // initial answer for the price feed (2000 USD in 8 decimals)

    struct NetworkConfig {
        address priceFeed; // address of the price feed contract
    }

    constructor() {
        // Initialize the active network configuration based on the current network
        if (block.chainid == 11155111) {
            // Sepolia testnet
            activeNetworkConfig = getSepoliaConfig();
        } else {
            activeNetworkConfig = getOrCreateAnvilConfig();
        }
    }

    function getSepoliaConfig() public pure returns (NetworkConfig memory) {
        // This is a mock implementation on live simulation
        NetworkConfig memory sepoliaConfig = NetworkConfig({
            priceFeed: 0x1b44F3514812d835EB1BDB0acB33d3fA3351Ee43 // price feed address
        });
        return sepoliaConfig;
    }

    function getOrCreateAnvilConfig() public returns (NetworkConfig memory) {
        // This is a mock implementation on local simulation

        // if priceFeed is already set, return the existing configuration
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig; // return the existing configuration
        }

        // first deploy the mock data then return the mock address
        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE); // 2000 USD in 8 decimals
        vm.stopBroadcast();

        NetworkConfig memory anvilConfig = NetworkConfig({
            priceFeed: address(mockPriceFeed) // return the mock price feed address
        });
        return anvilConfig; // return the network configuration
    }
}
