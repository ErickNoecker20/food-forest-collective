# Food Forest Collective

A blockchain-based platform for coordinating permaculture design, maintenance activities, and harvest sharing in community food forests. This system enables transparent ecosystem management while ensuring fair distribution of resources among contributors.

## Overview

The Food Forest Collective leverages smart contracts on the Stacks blockchain to create a decentralized platform for managing collaborative food forest ecosystems. The platform coordinates volunteer efforts, tracks biodiversity indicators, schedules maintenance activities, and implements fair harvest sharing based on community contributions.

## Core Features

### Forest Management
- **Planting Schedules**: Track and coordinate planting activities across seasons
- **Maintenance Tasks**: Organize pruning, mulching, watering, and soil management
- **Ecosystem Health Monitoring**: Record biodiversity metrics and environmental indicators
- **Volunteer Coordination**: Manage work parties and labor contributions
- **Resource Allocation**: Track tools, materials, and budget distribution

### Harvest Sharing
- **Contribution Tracking**: Record volunteer hours and maintenance work
- **Fair Distribution**: Calculate harvest shares based on labor contributions
- **Seasonal Yield Management**: Track produce output across growing seasons
- **Community Food Programs**: Distribute surplus to local food banks and community kitchens
- **Harvest Scheduling**: Coordinate picking times and distribution logistics

## Smart Contracts

### forest-management
Manages the operational aspects of food forest development including:
- Registering planting zones and species
- Scheduling and tracking maintenance activities
- Recording ecosystem health indicators
- Coordinating volunteer work parties
- Managing resource requests and allocations

### harvest-sharing
Coordinates equitable harvest distribution through:
- Recording labor contributions by members
- Calculating harvest entitlements
- Managing seasonal yield data
- Scheduling harvest events
- Distributing surplus to community programs

## Technology Stack

- **Blockchain**: Stacks (Bitcoin Layer)
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Vitest with Clarinet SDK

## Project Structure

```
food-forest-collective/
├── contracts/
│   ├── forest-management.clar
│   └── harvest-sharing.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── package.json
```

## Getting Started

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet/getting-started) installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/ErickNoecker20/food-forest-collective.git
cd food-forest-collective

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development

```bash
# Create a new contract
clarinet contract new <contract-name>

# Check contract syntax
clarinet check

# Run Clarinet console
clarinet console

# Run tests
clarinet test
```

## Usage Examples

### Registering a Planting Zone
```clarity
(contract-call? .forest-management register-zone 
  "North Orchard" 
  u1000 
  "Apple, Pear, Cherry trees with nitrogen-fixing understory")
```

### Recording Labor Contribution
```clarity
(contract-call? .harvest-sharing record-contribution 
  tx-sender 
  u480 
  "Pruning and mulching work")
```

### Scheduling Harvest
```clarity
(contract-call? .harvest-sharing schedule-harvest 
  u1 
  "Apples" 
  u500 
  u1234567890)
```

## Permaculture Principles

This project embodies key permaculture ethics and principles:
- **Earth Care**: Monitoring and improving ecosystem health
- **People Care**: Fair distribution and community engagement
- **Fair Share**: Transparent contribution tracking and equitable harvest allocation

## Contributing

We welcome contributions from developers, permaculture practitioners, and community organizers. Please ensure:
- All contracts pass `clarinet check`
- Tests are included for new features
- Code follows Clarity best practices
- Documentation is updated

## License

MIT License - See LICENSE file for details

## Community

Join our community of food forest practitioners building regenerative food systems through blockchain technology.

## Acknowledgments

Built with support from the Stacks ecosystem and inspired by community food forest projects worldwide.
