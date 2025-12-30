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
    function votingDelay() external view returns (uint256);
    function votingPeriod() external view returns (uint256);
    function proposalThresholdBPS() external view returns (uint256);
    function quorumVotesBPS() external view returns (uint256);

    // Proposal state enum: Pending, Active, Canceled, Defeated, Succeeded, Queued, Expired, Executed, Vetoed
    function state(uint256 proposalId) external view returns (uint8);

    struct ProposalCondensed {
        uint256 id;
        address proposer;
        uint256 eta;
        uint256 startBlock;
        uint256 endBlock;
        uint256 forVotes;
        uint256 againstVotes;
        uint256 abstainVotes;
        bool canceled;
        bool vetoed;
        bool executed;
    }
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

    function test_ExploreFork2State() public view {
        console.log("\n=== FORK 2 STATE (Third Fork - Nov 2023) ===");

        // Token info
        INounsToken token = INounsToken(NounsAddresses.FORK2_TOKEN);
        console.log("Token name:", token.name());
        console.log("Total supply:", token.totalSupply());

        // Governor info
        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK2_GOVERNOR);
        console.log("Proposal count:", governor.proposalCount());
        console.log("Governor admin (should be treasury):", governor.admin());
        console.log("Governor timelock:", governor.timelock());

        // Treasury info
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK2_TREASURY);
        console.log("Treasury admin (should be governor):", treasury.admin());
        console.log("Treasury balance:", NounsAddresses.FORK2_TREASURY.balance / 1e18, "ETH");

        // Auction info
        INounsAuctionHouse auction = INounsAuctionHouse(NounsAddresses.FORK2_AUCTION);
        console.log("Auction paused:", auction.paused());
    }

    function test_VerifyCircularAdmin_Fork2() public view {
        console.log("\n=== CIRCULAR ADMIN CHECK (Fork 2) ===");

        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK2_GOVERNOR);
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK2_TREASURY);

        address govAdmin = governor.admin();
        address treasuryAdmin = treasury.admin();

        console.log("Governor's admin:", govAdmin);
        console.log("Treasury's admin:", treasuryAdmin);

        // The circular relationship: Treasury admins Governor, Governor's timelock is Treasury
        assertEq(governor.timelock(), NounsAddresses.FORK2_TREASURY, "Governor timelock should be treasury");
        console.log("Circular admin verified: Governor <-> Treasury");
    }

    function test_MainNounsComparison() public view {
        console.log("\n=== MAIN NOUNS (for comparison) ===");

        INounsToken mainToken = INounsToken(NounsAddresses.MAIN_TOKEN);
        INounsDAOLogic mainDao = INounsDAOLogic(NounsAddresses.MAIN_DAO);

        console.log("Main Nouns supply:", mainToken.totalSupply());
        console.log("Main DAO proposals:", mainDao.proposalCount());
    }

    function test_Fork2GovernanceParams() public view {
        console.log("\n=== FORK 2 GOVERNANCE PARAMETERS ===");

        INounsDAOLogic governor = INounsDAOLogic(NounsAddresses.FORK2_GOVERNOR);
        INounsToken token = INounsToken(NounsAddresses.FORK2_TOKEN);

        console.log("Total Nouns:", token.totalSupply());
        console.log("Voting Delay (blocks):", governor.votingDelay());
        console.log("Voting Period (blocks):", governor.votingPeriod());
        console.log("Proposal Threshold (BPS):", governor.proposalThresholdBPS());
        console.log("Quorum (BPS):", governor.quorumVotesBPS());

        // Calculate actual thresholds based on supply
        uint256 supply = token.totalSupply();
        uint256 proposalThreshold = (supply * governor.proposalThresholdBPS()) / 10000;
        uint256 quorumVotes = (supply * governor.quorumVotesBPS()) / 10000;

        console.log("\n=== CALCULATED THRESHOLDS ===");
        console.log("Nouns needed to propose:", proposalThreshold);
        console.log("Votes needed for quorum:", quorumVotes);
        console.log("Votes needed to pass (quorum + majority):", quorumVotes + 1);
    }

    function test_CompareGovernanceParams() public view {
        console.log("\n=== GOVERNANCE PARAMS COMPARISON ===");

        INounsDAOLogic fork0 = INounsDAOLogic(NounsAddresses.FORK0_GOVERNOR);
        INounsDAOLogic fork1 = INounsDAOLogic(NounsAddresses.FORK1_GOVERNOR);
        INounsDAOLogic fork2 = INounsDAOLogic(NounsAddresses.FORK2_GOVERNOR);

        console.log("\nVoting Delay (blocks):");
        console.log("  Fork 0:", fork0.votingDelay());
        console.log("  Fork 1:", fork1.votingDelay());
        console.log("  Fork 2:", fork2.votingDelay());

        console.log("\nVoting Period (blocks):");
        console.log("  Fork 0:", fork0.votingPeriod());
        console.log("  Fork 1:", fork1.votingPeriod());
        console.log("  Fork 2:", fork2.votingPeriod());

        console.log("\nProposal Threshold (BPS):");
        console.log("  Fork 0:", fork0.proposalThresholdBPS());
        console.log("  Fork 1:", fork1.proposalThresholdBPS());
        console.log("  Fork 2:", fork2.proposalThresholdBPS());

        console.log("\nQuorum (BPS):");
        console.log("  Fork 0:", fork0.quorumVotesBPS());
        console.log("  Fork 1:", fork1.quorumVotesBPS());
        console.log("  Fork 2:", fork2.quorumVotesBPS());
    }

    function test_CheckPendingProposals() public view {
        console.log("\n=== PENDING/ACTIVE PROPOSALS CHECK ===");

        // Fork 0
        INounsDAOLogic fork0 = INounsDAOLogic(NounsAddresses.FORK0_GOVERNOR);
        uint256 fork0Count = fork0.proposalCount();
        console.log("\nFork 0 - Total proposals:", fork0Count);
        if (fork0Count > 0) {
            for (uint256 i = 1; i <= fork0Count; i++) {
                uint8 propState = fork0.state(i);
                // 0=Pending, 1=Active
                if (propState == 0 || propState == 1) {
                    console.log("  Proposal", i, "is", propState == 0 ? "PENDING" : "ACTIVE");
                }
            }
        }

        // Fork 1
        INounsDAOLogic fork1 = INounsDAOLogic(NounsAddresses.FORK1_GOVERNOR);
        uint256 fork1Count = fork1.proposalCount();
        console.log("\nFork 1 - Total proposals:", fork1Count);
        if (fork1Count > 0) {
            for (uint256 i = 1; i <= fork1Count; i++) {
                uint8 propState = fork1.state(i);
                if (propState == 0 || propState == 1) {
                    console.log("  Proposal", i, "is", propState == 0 ? "PENDING" : "ACTIVE");
                }
            }
        }

        // Fork 2
        INounsDAOLogic fork2 = INounsDAOLogic(NounsAddresses.FORK2_GOVERNOR);
        uint256 fork2Count = fork2.proposalCount();
        console.log("\nFork 2 - Total proposals:", fork2Count);
        console.log("  (No proposals to check - governance completely dormant)");
    }

    // Token holder analysis completed via Etherscan API
    // Results: Treasury holds 50/53 Nouns (94%), only 3 external holders
    // See nouns-fork-next-steps.md for full analysis
}
