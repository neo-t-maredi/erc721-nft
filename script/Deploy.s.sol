// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// Script: Foundry's base contract for deployment scripts
// console: Allows us to print output during deployment (like console.log in JS)
import {Script, console} from "forge-std/Script.sol";

// Import our NFT contract so we can deploy it
import {MyNFT} from "../src/NFT.sol";

// DeployScript inherits from Script - gives us access to vm.startBroadcast etc
contract DeployScript is Script {
    // run() is the entry point - Foundry looks for this function
    // 'external' means it can only be called from outside this contract
    function run() external {
        // vm.startBroadcast() tells Foundry:
        // "Everything after this line should be sent as real transactions"
        // Without this, the code just simulates but doesn't actually deploy
        // The private key we pass in CLI determines WHO is deploying
        vm.startBroadcast();

        // Deploy a new instance of MyNFT contract
        // Constructor args: name = "MyFirstNFT", symbol = "MNFT"
        // This creates a real transaction on the network
        // 'nft' stores the contract instance so we can interact with it
        MyNFT nft = new MyNFT("MyFirstNFT", "MNFT");

        // Print the deployed contract address
        // This is where users will interact with our NFT
        // address(nft) converts the contract instance to its address
        console.log("NFT deployed at:", address(nft));

        // Print who owns the contract (should be the deployer)
        // Useful for verification - confirms constructor set owner correctly
        console.log("Owner:", nft.owner());

        // vm.stopBroadcast() tells Foundry:
        // "Stop recording transactions"
        // Good practice to bookend your broadcast section
        vm.stopBroadcast();
    }
}
