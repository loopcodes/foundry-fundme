// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18; // solidity version

import {Converter} from "./Converter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol"; // import the AggregatorV3Interface

error NotOwner(); // custom error for not owner

contract FundMe {
    using Converter for uint256; // using the Converter library for uint256 type

    // state variables
    address private immutable i_owner; // owner of the contract
    uint256 private MINIMUM_USD = 5e18;
    AggregatorV3Interface private s_priceFeed; // price feed interface

    address[] private s_funders; // array of addresses that have funded the contract
    mapping(address funder => uint256 amountFunded) private s_addressToAmountFunded; // mapping of addresses to the amount they have funded (key, value=> uint256) public addressToAmountFunded; // mapping of addresses to the amount they have funded (key, value)

    constructor(address priceFeed) {
        // set the owner of the contract to the address that deployed it
        i_owner = msg.sender;
        // set the price feed address
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    // function to fund wallet
    function fund() public payable {
        // the payable keyword is used to tell the contract that it is a function that deals with payment
        // msg.value is the amount of ETH sent with the transaction
        // require(msg.value.getRate() >= minimumUsd, "You need to spend more ETH!");

        if (msg.value.getRate(s_priceFeed) < MINIMUM_USD) {
            revert("You need to spend more ETH!"); // revert the transaction if the amount sent is less than the minimum USD value
        }
        // add the address of the sender to the array of funders
        s_funders.push(msg.sender);
        // add the amount funded by the sender to the mapping
        s_addressToAmountFunded[msg.sender] += msg.value;
        // a revert undoes any action that has been done and sends the remaining gas back.
    }

    // function to withdraw
    function withdraw() public onlyOwner {
        // using a for..loop
        for (uint256 funderIndex = 0; funderIndex < s_funders.length; funderIndex++) {
            address funder = s_funders[funderIndex];
            s_addressToAmountFunded[funder] = 0;
        }
        // transfer the amount to the owner of the contract
        // msg.sender = the address that called the function
        // payable(msg.sender) = the payable address

        //transfer
        // payable(msg.sender).transfer(address(this).balance);
        //send
        // bool sendSuccess = payable(msg.sender).send(address(this).balance);
        // require(sendSuccess, "Send failed");

        //call (recommended)
        (bool callSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        // require(callSuccess, "Call failed");
        if (!callSuccess) {
            revert NotOwner(); // use custom error for better gas efficiency
        }
        // reset the array of funders
        s_funders = new address[](0);
    }

    // function to get version of the interface
    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        // require(msg.sender == owner, "You are not the owner!"); // only the owner can withdraw
        if (msg.sender != i_owner) {
            revert NotOwner(); // use custom error for better gas efficiency
        }
        _;
    }

    // add a receive function or fallback function just in case someone sends ETH directly to the contract without calling the fund function
    receive() external payable {
        fund(); // call the fund function when ETH is sent directly to the contract
    }

    fallback() external payable {
        fund(); // call the fund function when a fallback is triggered
    }

    /**
     * view / pure functions (doesn't cost gas if called externally. also known as getters.)
     */
    function getAddressToAmountFunded(address fundingAddress) external view returns (uint256) {
        return s_addressToAmountFunded[fundingAddress];
    }

    function getFunder(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns (address) {
        return i_owner;
    }

    function getminimumUsd() external view returns (uint256) {
        return MINIMUM_USD;
    }
}
