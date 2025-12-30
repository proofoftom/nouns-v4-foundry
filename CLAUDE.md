# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Nounish is a Foundry-based development environment for experimenting with upgrading Nouns DAO Forks (Fork 0, Fork 1, Fork 2) to a proposed v4 protocol. The goal is to transition from a centralized treasury model to individualized winner vaults, dual-capital auctions, and governance-contingent stipend tokens.

## Build and Test Commands

```bash
# Build contracts
forge build

# Run all tests (requires mainnet fork via ETH_RPC_URL in .env)
forge test -vvv

# Run specific test
forge test --match-test "test_ExploreFork1State" -vvv

# Run tests for a specific contract
forge test --match-contract ForkExploration -vvv

# Run scripts against mainnet fork
forge script script/FindForkAddresses.s.sol --fork-url $ETH_RPC_URL -vvv

# Format code
forge fmt
```

## Architecture

### Contract Address Management

All Nouns ecosystem addresses are centralized in `src/Constants.sol` via the `NounsAddresses` library. This includes Main Nouns DAO, Fork 0, Fork 1, and fork infrastructure addresses. Import with:

```solidity
import {NounsAddresses} from "../src/Constants.sol";
```

### Nouns Contract Imports

The full Nouns DAO codebase is available as a git submodule. Use the `@nouns/` remapping:

```solidity
import "@nouns/governance/NounsDAOLogicV3.sol";
import "@nouns/NounsToken.sol";
```

### Key Nouns Governance Patterns

**Circular Administration**: Governor.admin() returns Treasury, Treasury.admin() returns Governor. All administrative changes require a DAO proposal.

**Proxy Upgrades**: Forks use UUPS proxies. Logic swaps via `upgradeTo()` or `upgradeToAndCall()` must be authorized by the Governor through proposals.

**Storage Slot Preservation**: When upgrading V3 to v4 logic, maintain the same inheritance chain or use storage gaps to avoid overwriting existing state (proposalCount, votingDelay, token ID mappings).

### Testing Against Mainnet State

All tests fork mainnet to query real Fork state:

```solidity
function setUp() public {
    vm.createSelectFork(vm.envString("ETH_RPC_URL"));
}
```

### v4 Protocol Goals (from technical plan)

1. **Individualized Treasury**: Replace central treasury with per-winner vault contracts
2. **Dual-Capital Auctions**: Accept both ETH bids and builder sponsorship
3. **Stipend Token**: Governance incentive token with one-per-person Sybil resistance
4. **Distributed Pull**: Governor pulls funds from multiple spoke vaults for proposals
