# Nounish - Nouns v4 Development Environment

A Foundry-based development environment for experimenting with Nouns Fork 1 and Fork 2 contracts, with the goal of exploring and implementing the Nouns v4 protocol transition.

## Project Structure

```
nounish/
├── src/
│   └── Constants.sol             # Contract addresses for Nouns ecosystem
├── test/
│   └── ForkExploration.t.sol     # Tests for exploring Fork 0/1 state
├── script/
│   ├── FindForkAddresses.s.sol   # Query ForkDAODeployer for fork addresses
│   └── QueryFork1Governor.s.sol  # Query Fork 1 governor address
├── lib/
│   ├── forge-std/                # Foundry test utilities
│   └── nouns-monorepo/           # Full Nouns DAO codebase (submodule)
└── nouns-fork-technical-plan.md  # Technical specification
```

## Setup

### 1. Configure RPC URL

Copy `.env.example` to `.env` and add your Ethereum mainnet RPC URL:

```bash
cp .env.example .env
# Edit .env and add your Alchemy/Infura API key
```

### 2. Run Tests

Explore Fork 1 and Fork 2 contract state:

```bash
# Run all exploration tests
forge test -vvv

# Run specific test (v1.5.1+ syntax)
forge test --match-test "test_ExploreFork1State" -vvv
```

**Current Status (all tests passing):**
- ✅ Fork 0 exploration and circular admin tests pass (472 Nouns, ~50 ETH)
- ✅ Fork 1 exploration and circular admin tests pass (69 Nouns, drained)
- ✅ Main Nouns comparison tests pass

### 3. Query Fork Addresses

Find actual fork deployments by querying ForkDAODeployer events:

```bash
forge script script/FindForkAddresses.s.sol --fork-url $ETH_RPC_URL -vvv
```

### 4. Query Specific Governor

Query specific governor address from a treasury:

```bash
forge script script/QueryFork1Governor.s.sol --fork-url $ETH_RPC_URL -vvv
```

## Contract Addresses

> Source: [nouns.biz/nouns-dao-contracts](https://nouns.biz/nouns-dao-contracts/) - verified on-chain

### Main Nouns DAO

- **Token**: `0x9C8fF314C9Bc7F6e59A9d9225Fb22946427eDC03`
- **Governor**: `0x6f3E6272A167e8AcCb32072d08E0957F9c79223d`
- **Treasury V2**: `0xb1a32FC9F9D8b2cf86C068Cae13108809547ef71`

### Fork 0 (Executed Sep 15, 2023) - First Fork

- **Token**: `0x06cF70f6f90E0B1f17d19F3Cb962A39E505D5b3f` (472 Nouns)
- **Treasury**: `0x55Dd565C6f94B3Bad1f4A35398af4a526Fcd465f` (~50 ETH)
- **Governor**: `0xa30e1fBB8e1B5d6487E9f3dda55DF05E225F82B6`
- **Auction House**: `0xD5C122b40823E467bC6E3c859cB530b105CaE22E`

### Fork 1 (Executed Oct 2023) - Second Fork

- **Token**: `0xD6473f1d7C07Dc08983A7F09F59C1a2aBa17be41` (69 Nouns)
- **Treasury**: `0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817` (drained)
- **Governor**: `0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073`
- **Auction House**: `0xb350BedA0210fAe7A179809fB0aE0ECd565164b0` (paused)

### Fork 2 (Executed Nov 2023) - Third Fork

- **Token**: `0xd7BF9E2c54D07582004782004eD20D0336d52669` (39 Nouns)
- **Treasury**: `0x4e2d32da6eA31cbdD96e14C34Bf8141C15902e06`
- **Governor**: `0xCf8B3Ce9E92990A689fBDc886585a84ea0E4AecE`
- **Auction House**: `0xD5d4c3863C320bC9f5fE9EE0D3DA6f7B214449EF`

### Fork Infrastructure

- **ForkDAODeployer**: `0xcD65e61f70e0b1Aa433ca1d9A6FC2332e9e73cE3`
- **ForkEscrow**: `0x44d97D22B3d37d837cE4b22773aAd9d1566055D9`

## Next Steps

1. **Explore existing state**: Run tests to understand current Fork 1/2 configurations
2. **Read Nouns contracts**: Browse `lib/nouns-monorepo/packages/nouns-contracts/contracts/`
3. **Implement v4 contracts**: Start adding experimental v4 contracts in `src/v4/`
4. **Test upgrade scenarios**: Fork mainnet and test logic swap proposals

## Key Features

- **Mainnet forking**: Test against real Fork 1/2 state
- **Nouns contracts access**: Import from `@nouns/` remapping
- **Circular admin exploration**: Verify Treasury ↔ Governor relationship
- **Upgrade simulation**: Test logic swaps on forked mainnet

## Development Commands

```bash
# Build contracts
forge build

# Run tests with mainnet fork
forge test -vvv

# Run scripts
forge script script/YourScript.s.sol --fork-url $ETH_RPC_URL

# Format code
forge fmt

# Lint code
forge check
```

## References

- [Nouns Technical Plan](./nouns-fork-technical-plan.md)
- [Nouns DAO](https://nouns.wtf)
- [Nouns Fork Spec](https://github.com/verbsteam/nouns-fork-spec)
- [Foundry Book](https://book.getfoundry.sh/)
