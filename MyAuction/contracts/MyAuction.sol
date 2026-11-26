// SPDX-License-Identifier: UNLICENSED
pragma solidity >=0.8.34 < 0.9.0;

import "./Auction.sol";

contract MyAuction is Auction {
    Product public product;
    AuctionState public STATE;
    uint256 public endTime;
    uint256 public highestBid;
    address public highestBidder;
    address[] public bidders;
    bool public ownerWithdrawn;

    mapping (address => uint) public bids;

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    modifier notOwner() {
        require(msg.sender != owner, "Owner cannot call this function");
        _;
    }

    modifier onGoingAuction() {
        require(STATE == AuctionState.STARTED, "Auction is not ongoing");
        _;
    }

    constructor(string memory _brand, string memory _serialNumber, uint256 _duration) {
        owner = payable(msg.sender);
        product = Product(_brand, _serialNumber);
        STATE = AuctionState.STARTED;
        endTime = block.timestamp + (_duration * 1 minutes);
    }

    function bid() external payable override notOwner onGoingAuction {
        require(block.timestamp < endTime, "Auction time is over");
        require(msg.sender != highestBidder, "You are already the highest bidder");

        uint256 newTotal = bids[msg.sender] + msg.value;
        require(newTotal > highestBid, "Bid must be higher than current highest bid");

        // บันทึกรายชื่อผู้ประมูลเฉพาะครั้งแรก
        if (bids[msg.sender] == 0) {
            bidders.push(msg.sender);
        }

        bids[msg.sender] = newTotal;
        highestBid = newTotal;
        highestBidder = msg.sender;

        emit BidEvent(msg.sender, bids[msg.sender], block.timestamp);
    }

    function getMyBid(address bidder) external view override returns (uint256) {
        return bids[bidder];
    }

    function endAuction() external override onlyOwner onGoingAuction {
        require(block.timestamp >= endTime, "Auction time has not ended yet");
        STATE = AuctionState.ENDED;
        emit EndedEvent("Auction has ended", block.timestamp);
    }

    function cancelAuction() external override onlyOwner onGoingAuction {
        STATE = AuctionState.CANCELLED;
        emit CanceledEvent("Auction has been canceled", block.timestamp);
    }

    function withdraw() external override {
        require(STATE != AuctionState.STARTED, "Auction is still ongoing");

        uint256 amount;

        if (msg.sender == owner) {
            // เจ้าของถอนได้เฉพาะเมื่อประมูลจบปกติ (ได้เงินยอดสูงสุด)
            require(STATE == AuctionState.ENDED, "Owner can only withdraw after auction ended");
            require(!ownerWithdrawn, "Owner already withdrawn");
            ownerWithdrawn = true;
            amount = highestBid;
        } else {
            // ผู้ชนะไม่ได้เงินคืน เพราะเงินเป็นของเจ้าของ
            if (STATE == AuctionState.ENDED) {
                require(msg.sender != highestBidder, "Highest bidder cannot withdraw");
            }
            amount = bids[msg.sender];
            require(amount > 0, "Nothing to withdraw");
            bids[msg.sender] = 0; // ป้องกัน reentrancy: ตัดยอดก่อนโอน
        }

        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "Transfer failed");

        emit WithdrawEvent(msg.sender, amount, block.timestamp);
    }

    function getProduct() external view override
    returns (string memory, string memory) {
        return (product.Brand, product.SerialNumber);
    }
}