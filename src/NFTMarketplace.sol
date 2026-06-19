// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

/// @title NFTMarketplace - Buy and sell NFTs on Arc Network
contract NFTMarketplace {
    struct Listing {
        address seller;
        address nftContract;
        uint256 tokenId;
        uint256 price;
        bool active;
    }

    uint256 public listingCount;
    mapping(uint256 => Listing) public listings;
    uint256 public feePercent = 250; // 2.5%

    event Listed(uint256 indexed listingId, address seller, uint256 price);
    event Sold(uint256 indexed listingId, address buyer, uint256 price);
    event Cancelled(uint256 indexed listingId);

    function list(address nftContract, uint256 tokenId, uint256 price) external {
        IERC721(nftContract).transferFrom(msg.sender, address(this), tokenId);
        listings[listingCount] = Listing(msg.sender, nftContract, tokenId, price, true);
        emit Listed(listingCount, msg.sender, price);
        listingCount++;
    }

    function buy(uint256 listingId) external payable {
        Listing storage item = listings[listingId];
        require(item.active, "Not active");
        require(msg.value >= item.price, "Insufficient payment");
        item.active = false;
        uint256 fee = item.price * feePercent / 10000;
        payable(item.seller).transfer(item.price - fee);
        IERC721(item.nftContract).transferFrom(address(this), msg.sender, item.tokenId);
        emit Sold(listingId, msg.sender, item.price);
    }

    function cancel(uint256 listingId) external {
        Listing storage item = listings[listingId];
        require(item.seller == msg.sender, "Not seller");
        require(item.active, "Not active");
        item.active = false;
        IERC721(item.nftContract).transferFrom(address(this), msg.sender, item.tokenId);
        emit Cancelled(listingId);
    }
}
