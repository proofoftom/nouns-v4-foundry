// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

/// @notice Contract addresses for Nouns ecosystem
library NounsAddresses {
    // Main Nouns DAO
    address constant MAIN_TOKEN = 0x9C8fF314C9Bc7F6e59A9d9225Fb22946427eDC03;
    address constant MAIN_DAO = 0x6f3E6272A167e8AcCb32072d08E0957F9c79223d;
    address constant MAIN_TREASURY_V2 = 0xb1a32FC9F9D8b2cf86C068Cae13108809547ef71;
    address constant FORK_DAO_DEPLOYER = 0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3;
    address constant FORK_ESCROW = 0x44d97D22B3d37d837cE4b22773aAd9d1566055D9;

    // Fork 1 (Oct 2023)
    address constant FORK1_TREASURY = 0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073;
    address constant FORK1_TOKEN = 0xb78be3f66801a51df12a9b90289fa667af33fb81;
    address constant FORK1_AUCTION = 0x830bd73e4184cef73443c15111a1df14e495c706;
    // Governor queried dynamically from treasury.admin()

    // Fork 2 (Nov 2023)
    address constant FORK2_TREASURY = 0x3c25B75E55E837098e8CFA86845cEfC02a6562C9;
    address constant FORK2_GOVERNOR = 0xa23e8a919d29d74ee24d909d80f4bc8778d656d1;
    address constant FORK2_TOKEN = 0x26d6cD86c1F30aD528c67300bD7ACf48F23F9EB6;
    // Auction queried dynamically
}
