// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.34 < 0.9.0;

import "./Auction.sol";

contract MyAuction is Auction {
    Product public product;
    AuctionState public STATE;
    uint256 public endTime;
    uint256 public highestBid;

    constructor(string memory _brand, string memory _serialNumber, uint256 _duration) {
        owner = payable(msg.sender); // msg.sender คือคนที่ทำ Transaction เรียกใช้ constructor
        product = Product(_brand, _serialNumber);
        STATE = AuctionState.Started;
        endTime = block.timestamp + _duration * 1 minutes; // block.timestamp จะมีเวลาใกล้เคียงปัจจุบัน
    }
    function bid() external payable override {

    }

    function getMyBid(address bidder) external view override returns (uint256) {
        return 0;
    }

    function endAuction() external override {

    }

    function cancelAuction() external override {

    }

    function withdraw() external override {

    }

    function getProduct() external view override 
    returns (string memory, string memory) {
        return ("Hello", "World");
    }
}