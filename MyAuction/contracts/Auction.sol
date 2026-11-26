// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.34 < 0.9.0;
abstract contract Auction {
    // เจ้าของ
    address payable public owner;
    // รายละเอียดสินค้า
    struct Product {
        string Brand;
        string SerialNumber;
    }
    // สถานะการประมูล
    enum AuctionState { STARTED, ENDED, CANCELLED }
    // client function
    // ยื่นประมูลต้องส่งเงินมาด้วย
    // ยื่นประมูลต้องส่งเงินมาด้วย
    function bid() virtual external payable;
    //ดูยอดประมูลของผู้ประมูล
    function getMyBid(address bidder) virtual external view returns (uint256);

    //owner function
    // จบการประมูล
    function endAuction() virtual external;
    //ยกเลิกการประมูล
    function cancelAuction() virtual external;

    //shared function
    //ถอนเงิน
    function withdraw() virtual external;
    //ดูรายละเอียดสินค้า
    function getProduct() virtual external view returns(string memory, string memory);

    // event
    //มีการประมูล
    event BidEvent(address bidder, uint256 amount, uint256 timestamp);
    //จบการประมูล
    event EndedEvent(string message, uint256 timestamp);
    //ยกเลิกการประมูล
    event CanceledEvent(string message, uint256 timestamp);
    //มีการถอนเงิน
    event WithdrawEvent(address withdrawer, uint256 amount, uint256 timestamp);
}