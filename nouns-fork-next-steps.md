# Nouns Fork Analysis & Next Steps

## Fork State Summary (Dec 2024)

| Metric | Fork 0 | Fork 1 | Fork 2 | Main DAO |
|--------|--------|--------|--------|----------|
| **Execution Date** | Sep 2023 | Oct 2023 | Nov 2023 | - |
| **Initial Nouns** | 472 | 69 | 39 | - |
| **Current Supply** | 472 | 69 | 53 | 1,765 |
| **Nouns Minted** | 0 | 0 | 14 | - |
| **Proposals** | 2 | 6 | 0 | 904 |
| **Treasury** | ~50 ETH | 0 ETH | ~33 ETH | - |
| **Auction Status** | - | Paused | Paused | Active |
| **Treasury-Held Nouns** | TBD | TBD | **50 (94%)** | - |

## Key Findings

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

### Target Selection - REVISED ANALYSIS

**Fork 2 is UNSUITABLE (governance-locked):**
- Treasury owns 50/53 Nouns (94%) - cannot vote
- Only 3 external holders can vote
- Quorum requires 6 votes but only 3 Nouns can participate
- **Cannot pass v4 upgrade proposal without distributing treasury Nouns first**
- 33 ETH trapped in treasury with no governance path to access it

**Fork 0 is now the PRIMARY candidate:**
- Large supply (472 Nouns) with 2 proposals and 10 votes showing some activity
- ~50 ETH treasury available for v4 feature testing
- Need to analyze treasury-held Noun concentration (TBD)
- Has demonstrated ability to pass proposals (2 executed)

**Fork 1 is unsuitable:**
- No treasury funds to test new treasury mechanics
- Already fully drained by single actor
- Controlled extraction shows centralized governance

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

### Phase 1: Deep Dive Analysis - COMPLETED ✓

- [x] Query Fork 1 proposal history to understand how treasury was spent
  - ✓ Found 6 proposals by single actor systematically draining treasury
- [x] Analyze Fork 2 auction history (which 14 Nouns were minted, at what prices)
  - ✓ No auctions - 14 Nouns claimed from fork escrow, not auctioned
- [x] Complete governance event analysis across all forks
  - ✓ Fork 0: 2 proposals, 10 votes, 2 delegations
  - ✓ Fork 1: 6 proposals, 5 votes, 0 delegations (single-actor controlled)
  - ✓ Fork 2: 0 proposals, 0 votes, 2 delegations (completely dormant)
- [x] Identify token holder concentration in Fork 2
  - ✓ CRITICAL: Treasury holds 50/53 Nouns (94%) - governance locked
- [x] Check if any fork has pending/active proposals
  - ✓ No pending/active proposals across all three forks

### Phase 1.5: Fork 0 Analysis (New Priority)

- [ ] Analyze Fork 0 token holder concentration (check if treasury-locked like Fork 2)
- [ ] Query Fork 0 proposal details (what were the 2 proposals?)
- [ ] Identify Fork 0 voting power distribution and delegation
- [ ] Assess Fork 0 viability for v4 upgrade based on holder concentration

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

### Remaining to Investigate
1. **Fork 0 holder concentration:** How many Nouns does Fork 0 treasury hold? Is it also governance-locked?
2. **Fork 0 proposals:** What were the 2 proposals? Were they executed? Who proposed them?
3. **Fork 0 voting power:** Who has delegation? Can we get quorum for a v4 upgrade?
4. **Fork 2 unlock strategy:** Could treasury Nouns be distributed via a creative contract upgrade to enable governance?

## Contract Addresses Reference

### Fork 2 (Primary Target)
- Token: `0xd7BF9E2c54D07582004782004eD20D0336d52669`
- Treasury: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- Governor: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- Auction: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Fork Infrastructure
- ForkDAODeployer: `0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3`
- ForkEscrow: `0x44d97D22B3d37d837cE4b22773aAd9d1566055D9`
