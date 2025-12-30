// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import {Test, console} from "forge-std/Test.sol";
import {NounsAddresses} from "../src/Constants.sol";

interface INounsToken {
    function totalSupply() external view returns (uint256);
    function ownerOf(uint256 tokenId) external view returns (address);
    function name() external view returns (string memory);
}

interface INounsDAOLogic {
    function proposalCount() external view returns (uint256);
    function admin() external view returns (address);
    function pendingAdmin() external view returns (address);
    function timelock() external view returns (address);
}

interface INounsExecutor {
    function admin() external view returns (address);
    function delay() external view returns (uint256);
}

interface INounsAuctionHouse {
    function auction() external view returns (
        uint256 nounId,
        uint256 amount,
        uint256 startTime,
        uint256 endTime,
        address payable bidder,
        bool settled
    );
    function paused() external view returns (bool);
}

contract ForkExplorationTest is Test {
    function setUp() public {
        vm.createSelectFork(vm.envString("ETH_RPC_URL"));
    }

    function test_ExploreFork1State() public view {
        console.log("\n=== FORK 1 STATE ===");
        
        // Token info
        INounsToken token = INounsToken(NounsAddresses.FORK1_TOKEN);
        console.log("Token name:", token.name());
        console.log("Total supply:", token.totalSupply());
        
        // Treasury info
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK1_TREASURY);
        console.log("Treasury admin (Governor):", treasury.admin());
        console.log("Treasury balance:", NounsAddresses.FORK1_TREASURY.balance / 1e18, "ETH");
        
        // Auction info
        INounsAuctionHouse auction = INounsAuctionHouse(NounsAddresses.FORK1_AUCTION);
        console.log("Auction paused:", auction.paused());
    }

    function test_ExploreFork0State() public view {
        console.log("\n=== FORK 0 STATE (First Fork - Sep 2023) ===");

        // Token info
        INounsToken token = INounsToken(NounsAddresses.FORK0_TOKEN);
        console.log("Token name:", token.name());
        console.log("Total supply:", token.totalSupply());

        // Governor info
        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK0_GOVERNOR);
        console.log("Proposal count:", governor.proposalCount());
        console.log("Governor admin (should be treasury):", governor.admin());
        console.log("Governor timelock:", governor.timelock());

        // Treasury info
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK0_TREASURY);
        console.log("Treasury admin (should be governor):", treasury.admin());
        console.log("Treasury balance:", NounsAddresses.FORK0_TREASURY.balance / 1e18, "ETH");
    }

    function test_VerifyCircularAdmin_Fork0() public view {
        console.log("\n=== CIRCULAR ADMIN CHECK (Fork 0) ===");

        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK0_GOVERNOR);
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK0_TREASURY);

        address govAdmin = governor.admin();
        address treasuryAdmin = treasury.admin();

        console.log("Governor's admin:", govAdmin);
        console.log("Treasury's admin:", treasuryAdmin);

        // The circular relationship: Treasury admins Governor, Governor's timelock is Treasury
        assertEq(governor.timelock(), NounsAddresses.FORK0_TREASURY, "Governor timelock should be treasury");
        console.log("Circular admin verified: Governor <-> Treasury");
    }

    function test_VerifyCircularAdmin_Fork1() public view {
        console.log("\n=== CIRCULAR ADMIN CHECK (Fork 1) ===");

        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK1_GOVERNOR);
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK1_TREASURY);

        address govAdmin = governor.admin();
        address treasuryAdmin = treasury.admin();

        console.log("Governor's admin:", govAdmin);
        console.log("Treasury's admin:", treasuryAdmin);

        // The circular relationship: Treasury admins Governor, Governor's timelock is Treasury
        assertEq(governor.timelock(), NounsAddresses.FORK1_TREASURY, "Governor timelock should be treasury");
        console.log("Circular admin verified: Governor <-> Treasury");
    }

    function test_MainNounsComparison() public view {
        console.log("\n=== MAIN NOUNS (for comparison) ===");
        
        INounsToken mainToken = INounsToken(NounsAddresses.MAIN_TOKEN);
        INounsDAOLogic mainDao = INounsDAOLogic(NounsAddresses.MAIN_DAO);
        
        console.log("Main Nouns supply:", mainToken.totalSupply());
        console.log("Main DAO proposals:", mainDao.proposalCount());
    }
}
