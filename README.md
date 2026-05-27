# GMX-DEMO

Minimal implementation of a GMX-style perpetual trading protocol built with Solidity and Foundry.

This project recreates the core architecture behind decentralized perpetual exchanges like GMX, including vault accounting, position management, routing, oracle integration, liquidity provider tokens (GLP), and advanced testing methodologies.

## Features

* GMX-style perpetual trading architecture
* Vault-based liquidity management
* Long/short position handling
* Oracle-driven pricing
* Router execution flow
* GLP liquidity provider token
* Custom math & utility libraries
* Unit testing
* Fuzz testing
* Invariant testing
* Foundry-based development workflow

---

# Architecture

## Core Contracts

### `Vault.sol`

Main protocol vault responsible for:

* Liquidity accounting
* Collateral management
* Position storage
* PnL calculations
* Margin validation

### `PositionManager.sol`

Handles:

* Opening positions
* Closing positions
* Liquidation logic
* Position validation

### `Router.sol`

User interaction layer for:

* Trade execution
* Vault interaction
* Position routing

---

## Oracle Layer

### `Oracle.sol`

Simple price oracle implementation used for:

* Asset pricing
* Margin calculations
* Position valuation

---

## Tokens

### `GLP.sol`

Liquidity provider token representing pooled liquidity in the protocol.

### `GMX.sol`

Protocol utility/governance token mock implementation.

---

## Libraries

### `Math.sol`

Custom mathematical utilities used across the protocol.

### `PositionUtils.sol`

Shared utilities for position calculations and validations.

### `Constants.sol`

Global protocol constants and configuration values.

---

# Project Structure

```bash
src/
├── core/
│   ├── PositionManager.sol
│   ├── Router.sol
│   └── Vault.sol
│
├── interfaces/
│   ├── IOracle.sol
│   ├── IPositionManager.sol
│   └── IVault.sol
│
├── libraries/
│   ├── Constants.sol
│   ├── Math.sol
│   └── PositionUtils.sol
│
├── oracles/
│   └── Oracle.sol
│
└── tokens/
    ├── GLP.sol
    └── GMX.sol
```

---

# Testing

The project includes multiple testing methodologies inspired by professional smart contract security practices.

## Unit Tests

```bash
test/unit/VaultUnit.t.sol
```

Tests individual contract functionality in isolation.

---

## Fuzz Tests

```bash
test/fuzz/VaultFuzz.t.sol
```

Uses randomized inputs to validate protocol behavior across a wide range of scenarios.

---

## Invariant Tests

```bash
test/invariant/VaultInvariant.t.sol
```

Ensures critical protocol invariants always hold true regardless of state transitions.

---

# Tech Stack

* Solidity `^0.8.20`
* Foundry
* OpenZeppelin Contracts

---

# Getting Started

## Install Foundry

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

---

## Clone Repository

```bash
git clone git@github.com:solo938/GMX-DEMO.git
cd GMX-DEMO
```

---

## Install Dependencies

```bash
forge install
```

---

## Build

```bash
forge build
```

---

## Run Tests

```bash
forge test -vv
```

---

## Run Fuzz Tests

```bash
forge test --match-path test/fuzz/* -vv
```

---

## Run Invariant Tests

```bash
forge test --match-path test/invariant/* -vv
```

---

# Security Concepts Explored

* Margin accounting
* Collateral validation
* Position lifecycle management
* Oracle-based pricing
* Invariant preservation
* Fuzz-driven security testing
* Reentrancy protection

---

# Learning Goals

This repository was built to deeply understand:

* GMX protocol architecture
* Perpetual trading mechanisms
* Solidity protocol engineering
* Smart contract security testing
* Foundry advanced testing workflows

---

# Future Improvements

* Funding rate mechanism
* Liquidation engine
* Multi-asset support
* Dynamic fees
* Keeper network
* Advanced oracle aggregation
* Governance system
* Cross-margin support

---

# License

MIT
