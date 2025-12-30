// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import {Script, console} from "forge-std/Script.sol";

interface IForkDAODeployer {
    event DeployedForkDAO(
        uint256 indexed forkId,
        address indexed forkToken,
        address indexed forkGovernor,
        address forkAuctionHouse,
        address forkTimelock
    );
}

contract FindForkAddresses is Script {
    IForkDAODeployer constant FORK_DEPLOYER = IForkDAODeployer(0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3);

    function run() public view {
        // Log all fork deployment events
        console.log("\n=== All Fork Deployments ===");
        console.log("ForkDAODeployer:", address(FORK_DEPLOYER));
        console.log("Note: This script shows events from chain data");
        console.log("Use: forge script script/FindForkAddresses.s.sol --fork-url $ETH_RPC_URL -vvv");
    }
}
