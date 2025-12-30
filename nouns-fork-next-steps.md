# Nouns Fork Analysis & Next Steps

## CRITICAL CORRECTION (Dec 30, 2024)

**Our original analysis was WRONG. All forks ARE governable!**

The fork governance uses `adjustedTotalSupply` which **excludes treasury-held tokens** from quorum calculation. This is by design in `NounsDAOLogicV1Fork.sol`.

## Fork State Summary (Dec 2024)

| Metric | Fork 0 | Fork 1 | Fork 2 | Main DAO |
|--------|--------|--------|--------|----------|
| **Execution Date** | Sep 2023 | Oct 2023 | Nov 2023 | - |
| **Total Supply** | 472 | 69 | 53 | 1,765 |
| **Adjusted Supply** | **8** | **4** | **3** | - |
| **Treasury ETH** | ~50 ETH | ~0 ETH | ~33 ETH | - |
| **Proposals** | 2 | 6 | 0 | 904 |
| **Quorum** | **0** | **0** | **0** | - |
| **Proposal Threshold** | **0** | **0** | **0** | - |
| **Governance Status** | ✓ WORKS | ✓ WORKS | ✓ WORKS | ✓ Active |

### Why Governance Works

```
adjustedTotalSupply = totalSupply - treasuryBalance
quorum = adjustedTotalSupply * quorumBPS / 10000
```

With small adjusted supply, quorum rounds to **0**. This means:
- Anyone can propose (threshold = 0)
- A single "for" vote with no "against" votes passes!

## Key Findings

### Fork 0: The Worst Case - 98% Treasury Locked (PHASE 1.5)

Fork 0 appeared to be the primary v4 candidate until Phase 1.5 analysis revealed it's **even worse than Fork 2**:

1. **Treasury Owns 98.3% of Supply**: The treasury holds **464 out of 472 Nouns**
   - Only 8 Nouns held by external addresses (1.7%)
   - All 8 external holders have **0 delegated votes**
   - Quorum requires 47 votes, but treasury has 464 self-delegated
   - Treasury can unilaterally pass any proposal

2. **The quit() Exodus - Root Cause**:
   - Proposal 2: "convert USDC and rETH to stETH" (EXECUTED)
   - Converted treasury to stETH and enabled `quit()` function
   - Allowed pro-rata payouts to exit holders
   - **All 10 active voters from Proposal 2 quit() and exited**
   - Their Nouns returned to treasury, creating 98% lock
   - The quit mechanism destroyed governance by enabling engaged exit

3. **Proposal History**:
   - Proposal 1: "test" - DEFEATED
   - Proposal 2: "convert USDC and rETH to stETH" - EXECUTED with 50 votes from 10 voters
   - Transferred assets to 3-of-4 Gnosis Safe (jarmen, noun12, blurr, will)
   - All participants subsequently exited via quit()

4. **Current State**:
   - ~50.8 ETH in treasury
   - 8 external holders with zero voting power
   - No active governance participants
   - Functionally worse than Fork 2

### Fork 2: Treasury Owns the DAO (CRITICAL DISCOVERY)

Despite being the smallest fork (39 initial Nouns vs 472 for Fork 0), Fork 2 reveals the most unusual structure:

1. **Treasury Owns 94% of Supply**: The treasury holds **50 out of 53 Nouns** (94.3%)
   - Only 3 Nouns are held by external addresses
   - This explains the complete lack of governance activity (0 proposals, 0 votes)
   - Treasury-held Nouns cannot vote in governance by design

2. **Governance is Effectively Impossible**:
   - Quorum requires 6 votes (10% of 53 supply)
   - But only 3 Nouns can vote (the non-treasury holders)
   - This fork is **permanently governance-locked** unless treasury Nouns are distributed

3. **14 "Mints" Were Fork Escrow Claims**:
   - Supply grew from 39 to 53 during forking period
   - These were claimed from escrow, not auctioned
   - All 14 ended up in the treasury (never distributed)

4. **33 ETH Trapped**:
   - Treasury holds funds but cannot spend them
   - No way to pass proposals with only 3 voting Nouns
   - This treasury is effectively frozen

### Fork 0: Large but Dormant

- **472 Nouns** - The largest fork by far
- **Only 2 proposals** ever created
- **~50 ETH remaining** - Minimal treasury activity
- **No new mints** - Auction likely paused immediately or never started
- Appears to be a "rage quit" fork where holders wanted to exit rather than build

### Fork 1: Systematically Drained by Single Actor

- **69 Nouns** (nice)
- **0 ETH** - Treasury completely drained through 6 proposals
- **Auction paused**
- **CRITICAL FINDING**: All 6 proposals created by the same address (`0x0a537b22c242d6e2e2cf1f6bd34a698a14126772`)
- **Treasury extraction pattern**:
  - Proposal 1: "# copy is ok" - Adjusted governance params
  - Proposal 2: "# copy is within" - Adjusted governance params
  - Proposal 3: "# copy is weightless" - Transferred ~107 stETH, ~36 rETH, 2.6M USDC, ~2.1 wstETH to proposer
  - Proposal 4: "# dust" - Transferred stETH, rETH, USDC, wstETH to proposer
  - Proposal 5: "# copy/dust" - Transferred stETH, rETH, USDC, wstETH to proposer
  - Proposal 6: "# rest" - Final treasury sweep of stETH, rETH, USDC, wstETH
- **Only 5 votes cast** across all 6 proposals - extremely low participation
- **0 delegation events** - no active governance participation beyond the single actor
- This fork was essentially a controlled extraction by a single holder who likely controlled quorum

## Circular Admin Pattern Verified

All three forks maintain the expected Nouns governance structure:

```
Governor.admin() → Treasury
Treasury.admin() → Governor
Governor.timelock() → Treasury
```

This means any upgrade to v4 logic must go through a DAO proposal. There's no admin backdoor.

## Implications for v4 Upgrade

### ALL THREE FORKS ARE FULLY GOVERNABLE

**CORRECTED ANALYSIS**: The `adjustedTotalSupply` mechanism excludes treasury-held tokens from quorum calculation. This was designed specifically to handle post-quit treasury concentration.

| Fork | Total Supply | Adjusted Supply | Quorum | Governance |
|------|--------------|-----------------|--------|------------|
| **Fork 0** | 472 | 8 | **0** | ✓ WORKS |
| **Fork 1** | 69 | 4 | **0** | ✓ WORKS |
| **Fork 2** | 53 | 3 | **0** | ✓ WORKS |

### Recommended Target: Fork 1

1. Team explicitly linked to Fork 1 Governor in original discussions
2. Proven governance track record (6 proposals passed)
3. Address `0x0a537b22c242d6e2e2cf1f6bd34a698a14126772` has 3 votes
4. Empty treasury is irrelevant - v4 uses individualized vaults

### Alternative: Fork 0 or Fork 2

- **Fork 0**: Largest adjusted supply (8), has ~50 ETH
- **Fork 2**: Cleanest history (0 proposals), has ~33 ETH

### v4 Upgrade Path

1. **Proposal Required**: With quorum of 0, a single "for" vote passes
2. **Storage Compatibility**: v4 logic must extend V1 storage (see Storage Layout section below)
3. **UUPS Proxy**: Upgrade via `upgradeTo()` or `upgradeToAndCall()`

### Key v4 Features

Per the technical plan, v4 aims to implement:

1. **Individualized Vaults**: Replace central treasury with per-winner vaults
2. **Dual-Capital Auctions**: ETH bids + builder sponsorship
3. **Stipend Token**: Governance incentive with Sybil resistance
4. **Distributed Pull**: Governor pulls from multiple spoke vaults

## Next Steps

### Phase 1: Deep Dive Analysis - COMPLETED ✓

- [x] Query Fork 1 proposal history to understand how treasury was spent
  - ✓ Found 6 proposals by single actor systematically draining treasury
- [x] Analyze Fork 2 auction history (which 14 Nouns were minted, at what prices)
  - ✓ No auctions - 14 Nouns claimed from fork escrow, not auctioned
- [x] Complete governance event analysis across all forks
  - ✓ Fork 0: 2 proposals, 10 votes, 2 delegations
  - ✓ Fork 1: 6 proposals, 5 votes, 0 delegations (single-actor controlled)
  - ✓ Fork 2: 0 proposals, 0 votes, 2 delegations (completely dormant)
- [x] Identify token holder concentration
  - ✓ All forks have >90% treasury-held tokens
  - ✓ BUT: `adjustedTotalSupply` excludes treasury from quorum calculation
- [x] Check if any fork has pending/active proposals
  - ✓ No pending/active proposals across all three forks

### Phase 1.5: Governance Mechanism Analysis - COMPLETED ✓

- [x] Discover `adjustedTotalSupply` mechanism
  - ✓ Quorum is calculated on (totalSupply - treasuryBalance)
  - ✓ This makes all forks governable despite treasury concentration
- [x] Verify quorum for each fork
  - ✓ Fork 0: adjustedSupply=8, quorum=0
  - ✓ Fork 1: adjustedSupply=4, quorum=0
  - ✓ Fork 2: adjustedSupply=3, quorum=0
- [x] Analyze storage layout compatibility
  - ✓ Governor: 13 storage slots (0-12)
  - ✓ AuctionHouse: OZ base + 7 contract slots

**CONCLUSION**: All three forks ARE governable. Fork 1 recommended for v4 upgrade.

### Phase 2: v4 Contract Development

- [ ] Create `src/v4/` directory for experimental contracts
- [ ] Implement NounsDAOStorageV2Fork (extends V1)
- [ ] Implement WinnerVault contract (per-winner treasury)
- [ ] Implement v4 Governor logic with distributed pull
- [ ] Implement v4 AuctionHouse with vault factory

### Phase 3: Fork Upgrade Simulation

- [ ] Write upgrade simulation tests against Fork 1 state
- [ ] Test proposal creation and execution flow
- [ ] Verify storage preservation after upgrade
- [ ] Simulate auction restart with new logic

### Phase 4: Proposal Execution

- [ ] Deploy v4 contracts to mainnet
- [ ] Coordinate with Noah (0x0a537b22...) to vote
- [ ] Execute upgrade proposal on Fork 1
- [ ] Document new governance mechanics

## Fork 1 Governance Parameters (RECOMMENDED TARGET)

Fork 1 is optimized for fast governance cycles:

| Parameter | Value | Implication |
|-----------|-------|-------------|
| **Voting Delay** | 1 block | Near-instant voting start |
| **Voting Period** | 7,200 blocks (~1 day) | Fast voting window |
| **Proposal Threshold BPS** | 25 BPS (0.25%) | **0 Nouns needed** (rounds down) |
| **Quorum BPS** | 2000 BPS (20%) | **0 votes needed** (20% of 4 = 0.8 → 0) |
| **Adjusted Supply** | 4 Nouns | Only 4 external Nouns can vote |

### Why Fork 1 Quorum = 0

```
adjustedTotalSupply = 69 - 65 (treasury) = 4
quorumVotes = 4 * 2000 / 10000 = 0.8 → 0 (rounds down)
```

### What This Means

1. **Single vote passes**: With quorum of 0, ONE "for" vote with no "against" votes passes
2. **Fast governance**: ~1 day voting period vs 12 days on Fork 2
3. **Known voter**: Address `0x0a537b22...` has 3 votes and passed 6 proposals before

### Comparison to Fork 2

Fork 2 has slower governance but more treasury:
- Voting Delay: 36,000 blocks (~6 days)
- Voting Period: 36,000 blocks (~6 days)
- Treasury: ~33 ETH (vs ~0 ETH in Fork 1)
- Adjusted Supply: 3 (vs 4 in Fork 1)

## Event History Analysis - All Forks

### Complete Governance Activity (via Etherscan API)

| Fork | Proposals | Votes Cast | Delegations | Status |
|------|-----------|------------|-------------|--------|
| **Fork 0** | 2 | 10 | 2 | Low activity |
| **Fork 1** | 6 | 5 | 0 | Single-actor drainage |
| **Fork 2** | 0 | 0 | 2 | Completely dormant |

### Fork 2 Specific Findings

Via Etherscan API queries on Fork 2 contracts:
- **0 proposals** ever created (confirmed via both test and event query)
- **0 votes cast** - no governance participation whatsoever
- **0 auction events** (AuctionCreated, AuctionBid) from the auction contract
- **2 delegation events** - minimal delegation activity
- **103 Transfer events** on the token contract (includes the initial 39 + 14 additional mints)

**Key Insight**: The 14 additional Nouns were **claimed from fork escrow** during the forking period, not minted via auctions. Fork 2 never ran auctions despite having 33 ETH in treasury. The fork exists but has zero governance activity - a blank slate for v4 experimentation.

## Questions Answered & Remaining

### Answered ✓
1. ~~**Why did Fork 2 never run auctions?**~~ The 14 additional Nouns were claimed from fork escrow during forking, not auctioned
2. ~~**How was Fork 1 treasury spent?**~~ Systematically drained by single actor through 6 proposals extracting all stETH, rETH, USDC, wstETH
3. ~~**Why 103 transfers for 53 supply?**~~ Initial distribution (39) + escrow claims (14) + secondary trading/transfers

### Investigation Complete - All Questions Answered ✓

1. ~~**Fork holder concentration:**~~ All forks have >90% treasury-held tokens
2. ~~**Is governance locked?:**~~ NO - `adjustedTotalSupply` excludes treasury, making quorum = 0
3. ~~**Which fork to upgrade?:**~~ Fork 1 recommended (team linked, fast governance)
4. ~~**Storage compatibility:**~~ V4 must extend NounsDAOStorageV1Fork, not replace it

## Contract Addresses Reference

### Fork 1 (RECOMMENDED - Team Linked, Fast Governance)

- Token: `0xD6473f1d7C07Dc08983A7F09F59C1a2aBa17be41`
- Treasury: `0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817`
- Governor: `0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073`
- Auction: `0xb350BedA0210fAe7A179809fB0aE0ECd565164b0`

### Fork 2 (Alternative - Has 33 ETH)

- Token: `0xd7BF9E2c54D07582004782004eD20D0336d52669`
- Treasury: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- Governor: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- Auction: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Fork 0 (Alternative - Has 50 ETH, Largest Supply)

- Token: `0x06cF70f6f90E0B1f17d19F3Cb962A39E505D5b3f`
- Treasury: `0x55Dd565C6f94B3Bad1f4A35398af4a526Fcd465f`
- Governor: `0xa30e1fBB8e1B5d6487E9f3dda55DF05E225F82B6`
- Auction: `0xD5C122b40823E467bC6E3c859cB530b105CaE22E`

### Fork Infrastructure

- ForkDAODeployer: `0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3`
- ForkEscrow: `0x44d97D22B3d37d837cE4b22773aAd9d1566055D9`

---

## Storage Layout for v4 Upgrade

### NounsDAOLogicV1Fork Storage (Verified via `forge inspect`)

```solidity
// OpenZeppelin Upgradeable Base Contracts
Slot 0:   _initialized, _initializing (bool, bool)
Slot 1:   _status (uint256)             // ReentrancyGuard
Slots 2-50: __gap (uint256[49])         // OpenZeppelin upgrade gap

// NounsDAOStorageV1Fork (actual storage starts at slot 51)
Slot 51:  admin (address)               // Governor admin, points to Treasury
Slot 52:  pendingAdmin (address)
Slot 53:  votingDelay (uint256)
Slot 54:  votingPeriod (uint256)
Slot 55:  proposalThresholdBPS (uint256)
Slot 56:  quorumVotesBPS (uint256)
Slot 57:  proposalCount (uint256)       // CRITICAL: proposal ID counter
Slot 58:  timelock (address)            // Treasury contract
Slot 59:  nouns (address)               // Token contract
Slot 60:  _proposals (mapping)          // CRITICAL: all proposal data
Slot 61:  latestProposalIds (mapping)
Slot 62:  delayedGovernanceExpirationTimestamp (uint256)
Slot 63:  erc20TokensToIncludeInQuit (address[])
```

### v4 Storage Extension Pattern

From `NounsDAOStorageV1Fork.sol` lines 17-18:
> For future upgrades, do not change NounsDAOStorageV1Fork. Create a new contract which implements NounsDAOStorageV1Fork.

```solidity
// Step 1: New storage extends V1
contract NounsDAOStorageV2Fork is NounsDAOStorageV1Fork {
    // v4 variables added AFTER slot 63
    address public vaultRegistry;      // Slot 64
    address public stipendToken;       // Slot 65
    // ... other v4 state
}

// Step 2: New logic inherits new storage
contract NounsDAOLogicV4 is
    UUPSUpgradeable,
    ReentrancyGuardUpgradeable,
    NounsDAOStorageV2Fork,
    NounsDAOEventsFork
{
    // v4 logic implementation
}
```

### NounsAuctionHouseFork Storage (Verified via `forge inspect`)

```solidity
// OpenZeppelin Upgradeable Base Contracts (heavy gap usage)
Slots 0-50:   Initializable gap
Slot 51:      _paused (bool)          // PausableUpgradeable
Slots 52-100: Pausable gap
Slot 101:     _status (uint256)       // ReentrancyGuardUpgradeable
Slots 102-150: ReentrancyGuard gap
Slot 151:     _owner (address)        // OwnableUpgradeable
Slots 152-200: Ownable gap

// Contract-specific storage (starts at slot 201)
Slot 201:  nouns (INounsToken)
Slot 202:  weth (address)
Slot 203:  timeBuffer (uint256)
Slot 204:  reservePrice (uint256)
Slot 205:  minBidIncrementPercentage (uint8)
Slot 206:  duration (uint256)
Slot 207+: auction (Auction struct - 160 bytes / 5 slots)
```

**Note**: v4 AuctionHouse variables should be added after slot 211 (after auction struct).

### Key v4 AuctionHouse Modification

Current `_settleAuction()` sends ETH to treasury owner:

```solidity
_safeTransferETHWithFallback(owner(), _auction.amount);
```

v4 modification - deploy vault and send ETH there:

```solidity
address vault = vaultFactory.deployVault(_auction.bidder);
_safeTransferETHWithFallback(vault, _auction.amount);
vaultRegistry.register(vault);
```

### Storage Compatibility Rules

1. **DO NOT** modify slot positions of existing variables
2. **DO NOT** remove any variables from V1 storage
3. **DO NOT** change variable types (e.g., uint256 to uint128)
4. **DO NOT** reorder inheritance chain
5. **DO** add new variables at the end of the inheritance chain
