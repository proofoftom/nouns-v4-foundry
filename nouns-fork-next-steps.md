# Nouns Fork Analysis & Next Steps

## Fork State Summary (Dec 2024)

| Metric | Fork 0 | Fork 1 | Fork 2 | Main DAO |
|--------|--------|--------|--------|----------|
| **Execution Date** | Sep 2023 | Oct 2023 | Nov 2023 | - |
| **Initial Nouns** | 472 | 69 | 39 | - |
| **Current Supply** | 472 | 69 | 53 | 1,765 |
| **Nouns Minted** | 0 | 0 | 14 | - |
| **Proposals** | 2 | - | 0 | 904 |
| **Treasury** | ~50 ETH | 0 ETH | ~33 ETH | - |
| **Auction Status** | - | Paused | Paused | Active |

## Key Findings

### Fork 2 is the Most Active Fork DAO

Despite being the smallest fork (39 initial Nouns vs 472 for Fork 0), Fork 2 shows the most post-fork activity:

1. **14 New Nouns Minted**: Supply grew from 39 to 53, indicating the auction house was active at some point. This is significant because Fork 0 (the largest fork) has minted zero new Nouns.

2. **33 ETH Treasury**: Still holds substantial funds, suggesting either:
   - Conservative spending
   - Lack of passing proposals (0 proposals created)
   - Community using the DAO as a holding structure rather than active governance

3. **Auction Now Paused**: Despite historical minting activity, the auction is currently paused. This could indicate the community decided to stop dilution or consolidate.

### Fork 0: Large but Dormant

- **472 Nouns** - The largest fork by far
- **Only 2 proposals** ever created
- **~50 ETH remaining** - Minimal treasury activity
- **No new mints** - Auction likely paused immediately or never started
- Appears to be a "rage quit" fork where holders wanted to exit rather than build

### Fork 1: Fully Drained

- **69 Nouns** (nice)
- **0 ETH** - Treasury completely drained
- **Auction paused**
- This fork actively spent its treasury, but on what? Worth investigating proposal history.

## Circular Admin Pattern Verified

All three forks maintain the expected Nouns governance structure:

```
Governor.admin() → Treasury
Treasury.admin() → Governor
Governor.timelock() → Treasury
```

This means any upgrade to v4 logic must go through a DAO proposal. There's no admin backdoor.

## Implications for v4 Upgrade

### Target Selection

**Fork 2 is the best candidate for v4 experimentation:**
- Active community (14 mints prove engagement)
- Has treasury funds (33 ETH) to actually use new features
- Zero proposals means no complex proposal state to migrate
- Small enough to be manageable, large enough to be meaningful

**Fork 0 is second choice:**
- Large treasury and supply
- But appears dormant - may lack active voters for upgrade proposal

**Fork 1 is unsuitable:**
- No treasury funds to test new treasury mechanics
- Already drained, limited utility

### Upgrade Path

1. **Proposal Required**: All forks use circular admin pattern, so upgrades need a passing proposal
2. **Storage Compatibility**: v4 logic must preserve V3 storage layout (proposalCount, votingDelay, etc.)
3. **UUPS Proxy**: Forks use UUPS pattern - upgrade via `upgradeTo()` or `upgradeToAndCall()`

### Key v4 Features to Test

Per the technical plan, v4 aims to implement:

1. **Individualized Vaults**: Replace central treasury with per-winner vaults
2. **Dual-Capital Auctions**: ETH bids + builder sponsorship
3. **Stipend Token**: Governance incentive with Sybil resistance
4. **Distributed Pull**: Governor pulls from multiple spoke vaults

For Fork 2 specifically:
- 53 Noun holders could test new voting mechanics
- 33 ETH could seed initial vault experiments
- Paused auction is perfect for replacing with dual-capital system

## Next Steps

### Phase 1: Deep Dive Analysis

- [ ] Query Fork 1 proposal history to understand how treasury was spent
- [ ] Analyze Fork 2 auction history (which 14 Nouns were minted, at what prices)
- [ ] Identify active voters/delegates in each fork
- [ ] Check if any fork has pending/active proposals

### Phase 2: v4 Contract Development

- [ ] Create `src/v4/` directory for experimental contracts
- [ ] Implement WinnerVault contract (per-winner treasury)
- [ ] Implement v4 Governor logic with distributed pull
- [ ] Design storage-compatible upgrade path from V3

### Phase 3: Fork Simulation

- [ ] Write upgrade simulation tests against Fork 2 state
- [ ] Test proposal creation and execution flow
- [ ] Verify storage preservation after upgrade
- [ ] Simulate auction replacement

### Phase 4: Community Engagement

- [ ] Draft upgrade proposal for Fork 2
- [ ] Identify Fork 2 Noun holders for outreach
- [ ] Create documentation for v4 features
- [ ] Prepare rollback plan if upgrade fails

## Fork 2 Governance Parameters (CRITICAL)

Fork 2 has **extremely low governance thresholds**, making it ideal for v4 experimentation:

| Parameter | Value | Implication |
|-----------|-------|-------------|
| **Voting Delay** | 36,000 blocks (~6 days) | Long delay before voting starts |
| **Voting Period** | 36,000 blocks (~6 days) | Long voting window |
| **Proposal Threshold** | 25 BPS (0.25%) | **0 Nouns needed** - anyone can propose! |
| **Quorum** | 1000 BPS (10%) | **Only 6 votes needed to pass** |

### What This Means

1. **Zero barrier to proposing**: The 0.25% threshold rounds down to 0 Nouns, so any single Noun holder can create a v4 upgrade proposal
2. **Extremely achievable quorum**: Only need 6 Noun holders to vote yes (10% of 53 supply)
3. **12-day governance cycle**: 6 days delay + 6 days voting = long but predictable timeline

### Comparison to Other Forks

Fork 1 uses different parameters optimized for speed:
- Voting Delay: **1 block** (almost instant)
- Voting Period: 7,200 blocks (~1 day)
- Quorum: 2000 BPS (20% - twice as high as Fork 2)

Fork 0 matches Fork 2's conservative parameters but has never been active.

## Event History Analysis

Via Etherscan API queries:
- **0 proposals** ever created (confirmed via both test and event query)
- **0 auction events** (AuctionCreated, AuctionBid) from the auction contract
- **103 Transfer events** on the token contract (includes the initial 39 + 14 additional mints)

This suggests the 14 additional Nouns were **claimed from fork escrow** during the forking period, not minted via auctions. Fork 2 likely never ran auctions at all.

## Open Questions

1. **Why did Fork 2 never run auctions?** Treasury has 33 ETH but auction shows 0 activity
2. **Who holds Fork 2 Nouns?** Need to identify the 53 holders - are they active?
3. **Can we get 6 votes?** With only 6 votes needed, a v4 upgrade is highly achievable
4. **Are there any active delegates?** Delegation could concentrate voting power
5. **Why 103 transfers for 53 supply?** Initial distribution + claims + secondary trading

## Contract Addresses Reference

### Fork 2 (Primary Target)
- Token: `0xd7BF9E2c54D07582004782004eD20D0336d52669`
- Treasury: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- Governor: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- Auction: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Fork Infrastructure
- ForkDAODeployer: `0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3`
- ForkEscrow: `0x44d97D22B3d37d837cE4b22773aAd9d1566055D9`
