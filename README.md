# Nounish - Nouns v4 Development Environment

A Foundry-based development environment for experimenting with Nouns Fork 1 and Fork 2 contracts, with the goal of exploring and implementing the Nouns v4 protocol transition.

## Project Structure

```
nounish/
├── src/
│   └── Constants.sol           # Contract addresses for Nouns ecosystem
├── test/
│   └── ForkExploration.t.sol   # Tests for exploring Fork 1/2 state
├── script/
│   └── QueryFork1Governor.s.sol # Script to query Fork 1 governor address
├── lib/
│   ├── forge-std/             # Foundry test utilities
│   └── nouns-monorepo/        # Full Nouns DAO codebase (submodule)
└── nouns-fork-technical-plan.md # Technical specification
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

**Current Status:**
- ✅ Fork 1 tests pass
- ⚠️ Fork 2 addresses appear incorrect (treasury not a contract)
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

### Main Nouns DAO
- **Token**: `0x9C8fF314C9Bc7F6e59A9d9225Fb22946427eDC03`
- **Governor**: `0x6f3E6272A167e8AcCb32072d08E0957F9c79223d`
- **Treasury V2**: `0xb1a32FC9F9D8b2cf86C068Cae13108809547ef71`

### Fork 1 (Executed Oct 7, 2023)
- **Treasury**: `0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073`
- **Governor**: `0x6A4c7cAdA167a0Da8B0323dCC3F0083aC5706817` (queried from treasury.admin())
- **Token**: `0xb78bE3f66801A51df12a9b90289fA667AF33fB81`
- **Auction House**: `0x830BD73E4184ceF73443C15111a1DF14e495C706`

**Note:** Fork 1 currently shows 0 supply and 0 ETH treasury. This may indicate:
- These are proxy addresses pointing to unimplemented logic
- Or the fork was drained/exhausted
- Addresses may have been redeployed

### Fork 2 (Executed Nov 17, 2023)
- ⚠️ **Addresses under investigation** - Original treasury address not a contract
- **Governor**: `0xA23e8A919D29d74Ee24d909D80f4bC8778d656d1`
- **Token**: `0x26d6cD86c1F30aD528c67300bD7ACf48F23F9EB6`
- **Treasury**: Use `FindForkAddresses.s.sol` to query actual deployment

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
