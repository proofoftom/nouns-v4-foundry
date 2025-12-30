# Strategic Analysis: Nouns v4 Fork Upgrade Path

## Executive Summary

**ALL THREE FORKS ARE FULLY GOVERNABLE - V4 UPGRADE IS POSSIBLE**

Our initial analysis was **wrong** due to a fundamental misunderstanding. The governance uses `adjustedTotalSupply` which **excludes treasury-held tokens** from quorum calculation.

| Fork | Total Supply | Adjusted Supply | Quorum | Proposal Threshold | Status |
|------|--------------|-----------------|--------|-------------------|--------|
| **Fork 0** | 472 | **8** | **0** | **0** | **GOVERNABLE** |
| **Fork 1** | 69 | **4** | **0** | **0** | **GOVERNABLE** |
| **Fork 2** | 53 | **3** | **0** | **0** | **GOVERNABLE** |

**With quorum of 0:**
- Anyone with 1 Noun can propose (threshold = 0)
- A single "for" vote with no "against" votes passes!
- The team's claim is **VALID** - governance works!

**Key Insight**: The fork governance was designed to handle treasury concentration. `adjustedTotalSupply` = total supply - treasury balance.

---

## Why The Original Analysis Was Wrong

### The Incorrect Assumption
We assumed quorum = `(total supply * quorumBPS) / 10000`

### The Correct Formula
Quorum = `(adjustedTotalSupply * quorumBPS) / 10000`

Where `adjustedTotalSupply = totalSupply - treasuryBalance`

This is **by design** in `NounsDAOLogicV1Fork.sol` (lines 33-34):
> `adjustedTotalSupply`, the total supply calculation used in DAO functions like quorum and proposal threshold, in which the DAO **excludes tokens held by the treasury**, such that tokens used to quit the DAO are not counted.

### Fork 1 Math
- Total: 69, Treasury: 65, Adjusted: **4**
- Quorum: `4 * 2000 / 10000 = 0.8` → **0**

### Fork 2 Math
- Total: 53, Treasury: 50, Adjusted: **3**
- Quorum: `3 * 1000 / 10000 = 0.3` → **0**

---

## Fork Comparison: Which to Upgrade?

| Factor | Fork 0 | Fork 1 | Fork 2 |
|--------|--------|--------|--------|
| **Adjusted Supply** | 8 Nouns | 4 Nouns | 3 Nouns |
| **Treasury ETH** | ~50 ETH | ~0 ETH | ~33 ETH |
| **Governance** | WORKS | WORKS | WORKS |
| **Proposal History** | 2 proposals | 6 proposals | 0 proposals |
| **Team Linked** | No | Yes (Etherscan) | No |

### Recommendation: **Fork 1**
1. Team explicitly linked to Fork 1 Governor in original discussions
2. Governance has proven track record (6 passed proposals)
3. The 0x0a537b22... address has 3 votes and created all prior proposals
4. Empty treasury is irrelevant - v4 uses individualized vaults instead

### Alternative: **Fork 0**
- Largest adjusted supply (8 external holders)
- Has ~50 ETH in treasury
- Less proposal history to deal with

### Alternative: **Fork 2**
- Has ~33 ETH in treasury
- Cleanest history (0 prior proposals)
- Smallest adjusted supply (3 external holders)

---

## Implementation Plan

### Phase 1: Confirm Token Control (Immediate)
1. **Identify Noah**: Ask Wag/Elad if 0x0a537b22c242d6e2e2cf1f6bd34a698a14126772 is Noah
2. **Confirm voting power**: This address has 3 votes in Fork 1, sufficient to pass proposals
3. **Alternative**: If not Noah, identify the 4 external Fork 1 holders and coordinate

### Phase 2: v4 Contract Development
1. **NounsDAOLogicV4**: Governor with distributed pull logic + stipend distribution hook
2. **NounsAuctionHouseV4**: Dual-capital settlement + vault factory
3. **WinnerVault**: Minimal contract for per-winner treasury
4. **StipendToken**: ERC-20 with Sybil-resistant one-per-person issuance

**Critical**: Maintain storage slot compatibility with V3 fork contracts!

### Phase 3: Upgrade Proposal
Create a single DAO proposal with these actions:
1. `NounsDAOProxy._setImplementation(NounsDAOLogicV4)`
2. `NounsAuctionHouseProxy._setImplementation(NounsAuctionHouseV4)`
3. `NounsDAOLogicV4.initializeV4(...)`
4. `NounsAuctionHouseV4.initializeV4(...)`

With quorum of 0, a single "for" vote from any of the 4 external holders will pass this.

### Phase 4: Post-Upgrade
1. Deploy initial WinnerVault template
2. Resume auctions with new dual-capital logic
3. Deploy and initialize StipendToken
4. Document new governance mechanics

---

## Questions for Team Call

1. **Is 0x0a537b22c242d6e2e2cf1f6bd34a698a14126772 Noah?** This address has 3 votes in Fork 1
2. **Fork 1 vs Fork 2?** Fork 1 was linked in discussions, but Fork 2 has 33 ETH
3. **Elad confirmation**: Verify our understanding of `adjustedTotalSupply` excluding treasury
4. **Storage layout**: Get V3 fork storage layout map for compatibility audit
5. **Timeline**: When do you want to target the upgrade proposal?

---

## Technical Context

### How Fork Governance Works
1. `adjustedTotalSupply` = totalSupply - treasuryBalance
2. Quorum = adjustedTotalSupply * quorumBPS / 10000
3. When most tokens are in treasury, adjusted supply is small
4. Small adjusted supply → tiny quorum → easy to pass proposals

### Circular Admin Pattern (Verified)
```
Governor.admin() -> Treasury
Treasury.admin() -> Governor
```
All upgrades require a DAO proposal. With quorum of 0, a single vote passes.

### Contract Addresses
**Fork 1 (RECOMMENDED - Team's Linked Target)**:
- Token: `0xD6473f1d7C07Dc08983A7F09F59C1a2aBa17be41`
- Governor: `0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073`
- Treasury: `0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817`
- Auction: `0xb350BedA0210fAe7A179809fB0aE0ECd565164b0`

**Fork 2 (Alternative - Has 33 ETH)**:
- Token: `0xd7BF9E2c54D07582004782004eD20D0336d52669`
- Governor: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- Treasury: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- Auction: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Key Code Reference
`NounsDAOLogicV1Fork.sol` lines 33-34:
> `adjustedTotalSupply`, the total supply calculation used in DAO functions like quorum and proposal threshold, in which the DAO excludes tokens held by the treasury

---

## Storage Layout: NounsDAOLogicV1Fork

### Critical Storage Slots (VERIFIED via `forge inspect`)

```
// OpenZeppelin base contracts use slots 0-50
Slot 0:   _initialized, _initializing (bool, bool)
Slot 1:   _status (uint256) - ReentrancyGuard
Slots 2-50: __gap (uint256[49])

// NounsDAOStorageV1Fork starts at slot 51
Slot 51:  admin (address) - Governor admin, points to Treasury
Slot 52:  pendingAdmin (address)
Slot 53:  votingDelay (uint256)
Slot 54:  votingPeriod (uint256)
Slot 55:  proposalThresholdBPS (uint256)
Slot 56:  quorumVotesBPS (uint256)
Slot 57:  proposalCount (uint256) - CRITICAL: proposal ID counter
Slot 58:  timelock (address) - Treasury contract
Slot 59:  nouns (address) - Token contract
Slot 60:  _proposals (mapping) - CRITICAL: all proposal data
Slot 61:  latestProposalIds (mapping)
Slot 62:  delayedGovernanceExpirationTimestamp (uint256)
Slot 63:  erc20TokensToIncludeInQuit (address[])
```

### Inheritance Chain
```
NounsDAOLogicV1Fork
├── UUPSUpgradeable (ERC-1967 implementation slot)
├── ReentrancyGuardUpgradeable
├── NounsDAOStorageV1Fork (slots 0-12)
└── NounsDAOEventsFork (no storage)
```

### v4 Upgrade Pattern

**From `NounsDAOStorageV1Fork.sol` lines 17-18:**
> For future upgrades, do not change NounsDAOStorageV1Fork. Create a new contract which implements NounsDAOStorageV1Fork.

**Required approach:**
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

### DO NOT
- Modify slot positions of existing variables
- Remove any variables from V1 storage
- Change variable types
- Reorder inheritance chain

---

## Storage Layout: NounsAuctionHouseFork

### Inheritance Chain (uses OpenZeppelin's upgradeable storage)
```
NounsAuctionHouseFork
├── PausableUpgradeable (_paused bool)
├── ReentrancyGuardUpgradeable (_status uint256)
├── OwnableUpgradeable (_owner address)
└── UUPSUpgradeable (ERC-1967 slot)
```

### Contract Storage Variables
```
// After OZ base contract slots
Slot N+0: nouns (INounsToken)
Slot N+1: weth (address)
Slot N+2: timeBuffer (uint256)
Slot N+3: reservePrice (uint256)
Slot N+4: minBidIncrementPercentage (uint8)
Slot N+5: duration (uint256)
Slot N+6+: auction (Auction struct)
```

### Key v4 Modification Point

**Current `_settleAuction()` line 254:**
```solidity
_safeTransferETHWithFallback(owner(), _auction.amount);
```

**v4 modification needed:**
```solidity
// Deploy vault for winner
address vault = vaultFactory.deployVault(_auction.bidder);
// Send ETH to winner's vault instead of treasury
_safeTransferETHWithFallback(vault, _auction.amount);
// Register vault for governor pull access
vaultRegistry.register(vault);
```

### New v4 Storage Variables (add after existing)
```solidity
// Add to NounsAuctionHouseV4Fork
address public vaultFactory;    // Deploys WinnerVault clones
address public vaultRegistry;   // Tracks all vaults for governor pull
address public builderPool;     // For dual-capital auctions (optional)
```
