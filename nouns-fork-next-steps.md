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
| **Treasury-Held Nouns** | **464 (98%)** | TBD | **50 (94%)** | - |
| **Governance Status** | 🔒 LOCKED | ⚠️ DRAINED | 🔒 LOCKED | ✓ Active |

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

### CRITICAL STRATEGIC PIVOT REQUIRED

**ALL THREE FORKS ARE UNUSABLE FOR V4 UPGRADE**

After comprehensive Phase 1 and Phase 1.5 analysis:

| Fork | Treasury % | External % | Fatal Flaw | Status |
|------|------------|------------|------------|--------|
| **Fork 0** | 98.3% | 1.7% (8 Nouns, 0 votes) | quit() exodus killed governance | 🔒 LOCKED |
| **Fork 2** | 94.3% | 5.7% (3 Nouns) | Never distributed, always locked | 🔒 LOCKED |
| **Fork 1** | 0% | 100% | Single actor drained treasury | ⚠️ DRAINED |

**Why All Forks Failed:**

1. **Fork 0**: The quit() mechanism allowed all engaged participants to exit after converting treasury to liquid assets. Ironic failure - governance enabled its own destruction.

2. **Fork 2**: Treasury never distributed the 14 escrow-claimed Nouns. Born governance-locked with no path to activation.

3. **Fork 1**: Single actor controlled quorum and systematically extracted all value through minimal proposals.

**The quit() Paradox**: Designed to protect holders during contentious forks, the quit mechanism actually destroyed fork governance by enabling the only engaged participants to exit, leaving ungovernable treasury holdings.

### Alternative Paths Forward

**Option 1: Fresh v4 Deployment (RECOMMENDED)**
- Deploy v4 contracts as standalone DAO on mainnet or L2
- Start with clean slate, no legacy governance constraints
- Build community interest organically
- Avoid fork governance pitfalls entirely

**Option 2: Proof-of-Concept on Testnet**
- Deploy full v4 protocol suite on Sepolia/Base Goerli
- Demonstrate individualized vaults + dual-capital auctions
- Create documentation and demos
- Seek Main Nouns DAO support for mainnet deployment

**Option 3: Treasury Distribution Proposal (HIGH RISK)**
- Attempt creative contract upgrade to distribute Fork 0/2 treasury Nouns
- Would require significant technical complexity
- No guarantee of community adoption post-distribution
- Likely not worth the effort vs fresh deployment

**Option 4: Abandon Fork Upgrade Path**
- Accept that existing forks cannot support v4
- Focus v4 development on greenfield deployment
- Use fork learnings to inform v4 design (better quit mechanisms, distribution requirements)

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

### Phase 1.5: Fork 0 Analysis - COMPLETED ✓

- [x] Analyze Fork 0 token holder concentration
  - ✓ CRITICAL: Treasury holds 464/472 Nouns (98.3%) - WORSE than Fork 2
- [x] Query Fork 0 proposal details
  - ✓ Proposal 1: "test" - DEFEATED
  - ✓ Proposal 2: "convert USDC and rETH to stETH" - EXECUTED, enabled quit()
- [x] Identify Fork 0 voting power distribution
  - ✓ Treasury: 464 self-delegated votes
  - ✓ External: 8 holders with 0 voting power
- [x] Assess Fork 0 viability
  - ✓ RESULT: NOT VIABLE - worse than all other forks

**CONCLUSION**: All three Nouns forks are unusable for v4 upgrade. Strategic pivot required.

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

### Investigation Complete - All Questions Answered ✓

1. ~~**Fork 0 holder concentration:**~~ Treasury holds 464/472 (98.3%) - governance locked, WORST of all forks
2. ~~**Fork 0 proposals:**~~ Proposal 1 defeated, Proposal 2 enabled quit() causing participant exodus
3. ~~**Fork 0 voting power:**~~ Treasury has 464 votes, 8 external holders have 0 delegated votes
4. **Strategic question:** Should we attempt treasury distribution or pivot to fresh v4 deployment?

## Contract Addresses Reference

### Fork 2 (94% Treasury-Locked)
- Token: `0xd7BF9E2c54D07582004782004eD20D0336d52669`
- Treasury: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- Governor: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- Auction: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Fork 0 (98% Treasury-Locked - WORST)
- Token: `0x06cF70f6f90E0B1f17d19F3Cb962A39E505D5b3f`
- Treasury: `0x55Dd565C6f94B3Bad1f4A35398af4a526Fcd465f`
- Governor: `0xa30e1fBB8e1B5d6487E9f3dda55DF05E225F82B6`
- Auction: `0xD5C122b40823E467bC6E3c859cB530b105CaE22E`

### Fork 1 (Drained)
- Token: `0xD6473f1d7C07Dc08983A7F09F59C1a2aBa17be41`
- Treasury: `0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817`
- Governor: `0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073`
- Auction: `0xb350BedA0210fAe7A179809fB0aE0ECd565164b0`

### Fork Infrastructure
- ForkDAODeployer: `0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3`
- ForkEscrow: `0x44d97D22B3d37d837cE4b22773aAd9d1566055D9`
