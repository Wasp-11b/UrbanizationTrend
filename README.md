# UrbanizationTrend Smart Contract

UrbanizationTrend is a synthetic assets smart contract tracking global urbanization and smart city development exposure on the Stacks blockchain. This contract enables users to mint, trade, and redeem synthetic assets representing urbanization trends and smart city development globally.

## Features

- **Synthetic Asset Minting**: Create exposure to urbanization and smart city development trends
- **Dynamic Pricing**: Asset prices adjust based on urbanization and smart city indices
- **Position Tracking**: Comprehensive tracking of user positions with profit/loss calculations
- **City Metrics Management**: Store and track urbanization metrics for individual cities
- **Asset Transfer**: Transfer synthetic assets between users
- **Redemption System**: Redeem synthetic assets for underlying STX value

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Token Standard**: Fungible Token (FT)
- **Epoch**: 2.5
- **Base Prices**:
  - Urbanization Assets: 1 STX (1,000,000 microSTX)
  - Smart City Assets: 1.5 STX (1,500,000 microSTX)

## Installation

### Prerequisites

- [Clarinet CLI](https://github.com/hirosystems/clarinet)
- Node.js (v16 or higher)
- npm or yarn

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd UrbanizationTrend
```

2. Navigate to the contract directory:
```bash
cd UrbanizationTrend_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### Minting Urbanization Assets

```clarity
;; Mint 100 urbanization tokens
(contract-call? .UrbanizationTrend mint-urbanization-asset u100)
```

### Minting Smart City Assets

```clarity
;; Mint 50 smart city tokens
(contract-call? .UrbanizationTrend mint-smart-city-asset u50)
```

### Checking Asset Prices

```clarity
;; Get current urbanization asset price
(contract-call? .UrbanizationTrend calculate-urbanization-price)

;; Get current smart city asset price
(contract-call? .UrbanizationTrend calculate-smart-city-price)
```

### Redeeming Assets

```clarity
;; Redeem position with ID 1
(contract-call? .UrbanizationTrend redeem-asset u1)
```

## Contract Functions Documentation

### Public Functions

#### Asset Management

- **`mint-urbanization-asset(amount: uint)`**
  - Mints synthetic urbanization assets
  - Requires STX payment based on current price
  - Returns position ID

- **`mint-smart-city-asset(amount: uint)`**
  - Mints synthetic smart city assets
  - Requires STX payment based on current price
  - Returns position ID

- **`redeem-asset(asset-id: uint)`**
  - Redeems synthetic assets for STX
  - Burns tokens and transfers STX value
  - Returns redemption value

- **`transfer-asset(amount: uint, recipient: principal)`**
  - Transfers tokens between users
  - Standard fungible token transfer

#### Administrative Functions (Owner Only)

- **`add-city-metrics(city: string, population: uint, development-score: uint)`**
  - Adds urbanization metrics for a specific city
  - Development score must be ≤ 100

- **`update-urbanization-index(new-index: uint)`**
  - Updates the global urbanization index
  - Affects pricing of urbanization assets

- **`update-smart-city-index(new-index: uint)`**
  - Updates the global smart city development index
  - Affects pricing of smart city assets

### Read-Only Functions

#### Price Calculations

- **`calculate-urbanization-price()`**
  - Returns current price for urbanization assets
  - Formula: (base-price × urbanization-index) ÷ 100

- **`calculate-smart-city-price()`**
  - Returns current price for smart city assets
  - Formula: (base-price × smart-city-index) ÷ 100

#### Data Queries

- **`get-balance(user: principal)`**
  - Returns user's token balance

- **`get-total-supply()`**
  - Returns total token supply

- **`get-urbanization-index()`**
  - Returns current urbanization index

- **`get-smart-city-index()`**
  - Returns current smart city index

- **`get-city-metrics(city: string)`**
  - Returns metrics for specified city

- **`get-position(owner: principal, asset-id: uint)`**
  - Returns position details

- **`get-position-count(user: principal)`**
  - Returns number of positions for user

- **`calculate-pnl(owner: principal, asset-id: uint)`**
  - Calculates profit/loss for a position

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contracts:
```bash
::deploy_contracts
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --devnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments apply --mainnet
```

## Security Notes

### Access Control
- **Contract Owner**: Only the contract deployer can update indices and add city metrics
- **User Permissions**: Users can only operate on their own positions

### Economic Security
- **Price Discovery**: Asset prices are determined by external indices managed by the contract owner
- **Collateralization**: All synthetic assets are backed by STX held in the contract
- **Slippage Protection**: Fixed pricing prevents front-running attacks

### Best Practices
- Always verify current prices before minting assets
- Monitor index updates that affect asset valuations
- Consider position sizing based on volatility expectations

## Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Insufficient balance for operation
- `u102`: Invalid amount provided (zero or negative)
- `u103`: Asset/position not found
- `u104`: Unauthorized operation

## Development

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Contract Structure

```
contracts/
├── UrbanizationTrend.clar    # Main contract
settings/
├── Devnet.toml              # Local development config
├── Testnet.toml             # Testnet deployment config
└── Mainnet.toml             # Mainnet deployment config
tests/
└── UrbanizationTrend.test.ts # Test suite
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Disclaimer

This smart contract is experimental and should be used with caution. Users should understand the risks associated with synthetic assets and potential index volatility. Always conduct thorough testing before deploying to mainnet.