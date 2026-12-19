// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract fundme_2 {

    uint256 public constant MINIMUM_USD = 1e15; // $0.001
    address public owner;
    address[] public funders;

    mapping(address => uint256) public amountFunded;

    AggregatorV3Interface public priceFeed;


    constructor() {
        owner = msg.sender;
        priceFeed = AggregatorV3Interface(
            0x694AA1769357215DE4FAC081bf1f309aDC325306
        );
    }


    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }


    function getPrice() public view returns (uint256) {
        (, int256 price, , , ) = priceFeed.latestRoundData();

        require(price > 0, "Invalid price");

        uint8 decimals = priceFeed.decimals();
        require(decimals <= 18, "Invalid decimals");

        return uint256(price) * (10 ** (18 - decimals));
    }


    function getConversionRate(uint256 ethAmount)
        public view returns (uint256) {

        return (getPrice() * ethAmount) / 1e18;
    }


    function fund() public payable {
        require(
            getConversionRate(msg.value) >= MINIMUM_USD,
            "Minimum $0.001 required"
        );

        if (amountFunded[msg.sender] == 0) {
            funders.push(msg.sender);
        }

        amountFunded[msg.sender] += msg.value;
    }


    function withdraw() public onlyOwner {

        for (uint256 i = 0; i < funders.length; i++) {
            amountFunded[funders[i]] = 0;
        }

        delete funders;

        (bool success, ) = payable(owner).call{
            value: address(this).balance
        }("");

        require(success, "Transfer failed");
    }


    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }


    function getFundersCount() public view returns (uint256) {
        return funders.length;
    }
    receive() external payable {
        fund();
    }
    fallback() external payable {
        revert("Invalid function");
    }
}
