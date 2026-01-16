// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {MyNFT} from "../src/NFT.sol";

contract NFTTest is Test {
    MyNFT public nft;
    address public owner;
    address public user1;
    address public user2;

    // setUp runs before each test - fresh state every time
    function setUp() public {
        owner = address(this); // Test contract is the owner
        user1 = vm.addr(1); // Generate test address from private key 1
        user2 = vm.addr(2); // Generate test address from private key 2
        nft = new MyNFT("TestNFT", "TNFT"); // Deploy fresh NFT contract
    }

    // TEST 1: Verify contract deploys with correct initial values
    // Checks: name, symbol, and owner are set correctly in constructor
    function test_Deployment() public view {
        assertEq(nft.name(), "TestNFT");
        assertEq(nft.symbol(), "TNFT");
        assertEq(nft.owner(), owner);
    }

    // TEST 2: Verify minting works correctly
    // When we mint: tokenId starts at 0, ownership is assigned, balance increases
    function test_Mint() public {
        uint256 tokenId = nft.mint(user1); // Mint NFT to user1

        assertEq(tokenId, 0); // First token should be ID 0
        assertEq(nft.ownerOf(0), user1); // user1 should own token 0
        assertEq(nft.balanceOf(user1), 1); // user1 should have 1 NFT
    }

    // TEST 3: Verify direct transfer works
    // Owner can transfer their own NFT without needing approval
    function test_Transfer() public {
        nft.mint(owner); // Mint token 0 to owner
        nft.transferFrom(owner, user1, 0); // Owner transfers to user1

        assertEq(nft.ownerOf(0), user1); // user1 now owns token 0
        assertEq(nft.balanceOf(owner), 0); // Owner has 0 NFTs
        assertEq(nft.balanceOf(user1), 1); // user1 has 1 NFT
    }

    // TEST 4: Verify approval works
    // Owner can approve someone else to transfer a specific token
    function test_Approve() public {
        nft.mint(owner); // Mint token 0 to owner
        nft.approve(user1, 0); // Owner approves user1 for token 0

        assertEq(nft.getApproved(0), user1); // user1 should be approved
    }

    // TEST 5: Verify approved address can transfer
    // After approval, the approved address can transfer the NFT
    function test_ApprovedTransfer() public {
        nft.mint(owner); // Mint token 0 to owner
        nft.approve(user1, 0); // Owner approves user1 for token 0

        vm.prank(user1); // Next call will be from user1
        nft.transferFrom(owner, user2, 0); // user1 transfers owner's NFT to user2

        assertEq(nft.ownerOf(0), user2); // user2 now owns token 0
    }

    // TEST 6: Verify burn destroys the NFT
    // After burning, token no longer exists and balance decreases
    function test_Burn() public {
        nft.mint(owner); // Mint token 0 to owner
        nft.burn(0); // Burn token 0

        assertEq(nft.balanceOf(owner), 0); // Owner has 0 NFTs now
    }
}
