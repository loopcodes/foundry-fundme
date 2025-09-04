// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {Converter} from "../../src/Converter.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether; // 0.1 ETH is equal to 100000000000000000 wei
    uint256 constant STARTING_BALANCE = 10 ether; // 10 ETH is equal to 10000000000000000000 wei

    // modifier to fund the contract before running the test
    modifier funded() {
        vm.prank(USER); // next tx will be sent by USER
        fundMe.fund{value: SEND_VALUE}(); // fund the contract with SEND_VALUE from USER
        _;
    }

    function setUp() external {
        // Set up the test environment
        // fundMe = new FundMe();

        // Deploy the FundMe contract automatically using the DeployFundMe script
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        // Fund the USER address with some ETH
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumDollarIsFive() public view {
        // Implement test logic here
        assertEq(fundMe.getminimumUsd(), 5e18); // 5 USD in wei
    }

    function testOwnerIsMsgSender() public view {
        // Check if the owner is the message sender
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersion() public view {
        // Check if the price feed version is correct
        uint256 version = fundMe.getVersion(); // Replace with the expected version
        assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughETH() public {
        // Test that funding fails if not enough ETH is sent
        vm.expectRevert(); // Next line should expect a revert
        fundMe.fund(); // Send 0 value
    }

    function testFundUpdatesFundedDataStructure() public funded {
        // Test that funding updates the data structure correctly

        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE); // Check if the amount funded is correct
    }

    function testAddsFunderToArrayOfFunders() public funded {
        // Test that the funder is added to the array of funders

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER); // Check if the funder is correct
    }

    function testOnlyOwnerCanWithdraw() public funded {
        // Test that only the owner can withdraw
        vm.prank(USER);
        vm.expectRevert(); // Expect a revert since USER is not the owner
        fundMe.withdraw(); // Attempt to withdraw
    }

    function testWithdrawWithASingleFunder() public funded {
        // Test withdrawing with a single funder

        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(startingFundMeBalance + startingOwnerBalance, endingOwnerBalance);
    }

    function testWithdrawFromMultipleFunders() public funded {
        // Test withdrawing with multiple funders

        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank changes the msg.sender for the next tx
            // address funder = address(i);
            // Give funder some ETH
            // vm.deal(funder, SEND_VALUE);
            // vm.prank(funder);
            // use hoax because it does both vm.prank and vm.deal
            hoax(address(i), SEND_VALUE);
            // Fund the contract
            fundMe.fund{value: SEND_VALUE}();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        // Assert
        assert(address(fundMe).balance == 0);
        assert(startingFundMeBalance + startingOwnerBalance == fundMe.getOwner().balance);
    }
}
