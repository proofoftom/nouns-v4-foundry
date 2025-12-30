// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

import {Script, console} from "forge-std/Script.sol";
import {NounsAddresses} from "../src/Constants.sol";

interface INounsExecutor {
    function admin() external view returns (address);
}

contract QueryFork1Governor is Script {
    function run() public view {
        INounsExecutor treasury = INounsExecutor(NounsAddresses.FORK1_TREASURY);
        address governor = treasury.admin();
        
        console.log("Fork 1 Treasury:", NounsAddresses.FORK1_TREASURY);
        console.log("Fork 1 Governor (treasury.admin()):", governor);
        console.log("\nAdd this to Constants.sol:");
        console.log("address constant FORK1_GOVERNOR = ", governor, ";");
    }
}
