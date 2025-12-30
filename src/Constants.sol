// SPDX-License-Identifier: MIT
pragma solidity ^0.8.23;

/// @notice Contract addresses for Nouns ecosystem
/// @dev Verified against on-chain data from ForkDAODeployer events
/// @dev Source: https://nouns.biz/nouns-dao-contracts/
library NounsAddresses {
    // Main Nouns DAO
    address constant MAIN_TOKEN = 0x9C8fF314C9Bc7F6e59A9d9225Fb22946427eDC03;
    address constant MAIN_DAO = 0x6f3E6272A167e8AcCb32072d08E0957F9c79223d;
    address constant MAIN_TREASURY_V2 = 0xb1a32FC9F9D8b2cf86C068Cae13108809547ef71;
    address constant FORK_DAO_DEPLOYER = 0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3;
    address constant FORK_ESCROW = 0x44d97D22B3d37d837cE4b22773aAd9d1566055D9;

    // Fork 0 (Sep 15, 2023) - First fork, 472 Nouns
    address constant FORK0_TOKEN = 0x06cF70f6f90E0B1f17d19F3Cb962A39E505D5b3f;
    address constant FORK0_TREASURY = 0x55Dd565C6f94B3Bad1f4A35398af4a526Fcd465f;
    address constant FORK0_GOVERNOR = 0xa30e1fBB8e1B5d6487E9f3dda55DF05E225F82B6;
    address constant FORK0_AUCTION = 0xD5C122b40823E467bC6E3c859cB530b105CaE22E;

    // Fork 1 (Oct 2023) - Second fork, 69 Nouns
    address constant FORK1_TOKEN = 0xD6473f1d7C07Dc08983A7F09F59C1a2aBa17be41;
    address constant FORK1_TREASURY = 0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817;
    address constant FORK1_GOVERNOR = 0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073;
    address constant FORK1_AUCTION = 0xb350BedA0210fAe7A179809fB0aE0ECd565164b0;

    // Fork 2 (Nov 2023) - Third fork, 39 Nouns
    address constant FORK2_TOKEN = 0xd7BF9E2c54D07582004782004eD20D0336d52669;
    address constant FORK2_TREASURY = 0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06;
    address constant FORK2_GOVERNOR = 0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE;
    address constant FORK2_AUCTION = 0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF;
}
