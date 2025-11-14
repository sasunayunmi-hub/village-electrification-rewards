
A blockchain-based incentive platform that recognizes and compensates rural communities when their off-grid power installations achieve long-term operational milestones and sustainability benchmarks.

## Overview

This system tracks village electrification projects and distributes rewards to communities based on verified performance metrics. The contract manages project registration, milestone tracking, sustainability verification, and automated reward distribution without requiring external contract dependencies.

## Core Features

### Project Management
- Register new off-grid electrification installations with detailed metadata
- Track project lifecycle from deployment through operational phases
- Monitor energy generation capacity and beneficiary populations
- Maintain comprehensive project histories and status updates

### Milestone & Target Tracking
- Define sustainability targets including uptime percentages and energy output goals
- Record milestone achievements with verification timestamps
- Track operational metrics across multiple dimensions
- Support flexible target definitions per project

### Reward Distribution
- Calculate rewards based on milestone completion and sustainability scores
- Distribute STX tokens to verified village representatives
- Maintain transparent reward histories for all participants
- Prevent duplicate payouts through status validation

### Governance & Administration
- Contract owner can update reward parameters
- Community representatives can claim earned rewards
- Transparent verification workflow for all stakeholders
- Built-in safeguards against manipulation

## Technical Architecture

### Data Structures

**Projects Map**: Stores comprehensive project data including location, capacity, beneficiaries, status, and operational metrics.

**Milestones Map**: Tracks achievement records with verification timestamps and sustainability scores.

**Rewards Map**: Maintains distribution records with amounts and claim status.

**Target Definitions Map**: Holds sustainability criteria including uptime requirements and energy generation thresholds.

### Key Functions

#### Administrative Functions
- `register-village-project`: Create new electrification project records
- `update-reward-multiplier`: Adjust incentive calculations
- `set-sustainability-targets`: Define performance benchmarks
- `verify-milestone`: Confirm target achievements

#### Community Functions
- `claim-reward`: Withdraw earned incentives
- `record-operational-data`: Submit performance metrics
- `get-project-details`: Query project information
- `get-reward-balance`: Check available rewards

## Usage Examples

### Registering a Project
```clarity
(contract-call? .village-electrification-rewards register-village-project
  "Kibwezi Solar Cooperative"
  "Eastern Kenya - Grid Zone 4"
  u50000  ;; 50kW capacity
  u342    ;; Number of households
  'SP2VILLAGE123...)
```

### Recording Operational Data
```clarity
(contract-call? .village-electrification-rewards record-operational-data
  u1
  u95  ;; 95% uptime
  u1200000)  ;; Energy generated in kWh
```

### Claiming Rewards
```clarity
(contract-call? .village-electrification-rewards claim-reward u1)
```

## Sustainability Metrics

Projects are evaluated on:
- **Uptime Percentage**: Continuous operational availability
- **Energy Output**: Actual generation versus capacity
- **Beneficiary Impact**: Population served effectively
- **Maintenance Compliance**: Regular system upkeep
- **Financial Sustainability**: Cost recovery and revenue generation

## Reward Calculation

Base rewards are multiplied by sustainability scores and achievement tiers:
- Bronze Tier: 70-79% sustainability → 1.0x multiplier
- Silver Tier: 80-89% sustainability → 1.5x multiplier
- Gold Tier: 90-100% sustainability → 2.0x multiplier

## Security Considerations

- Only contract owner can register projects and verify milestones
- Community representatives must be explicitly authorized per project
- Reward claims are validated against achievement records
- Status checks prevent duplicate distributions
- All state changes are logged on-chain for transparency

## Development

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity language
- Access to Stacks testnet/mainnet

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Future Enhancements

- Integration with IoT sensors for automated data reporting
- Multi-signature verification for milestone approvals
- Tiered reward pools for regional competitions
- Carbon credit tracking and trading capabilities
- Community governance voting mechanisms

## License

MIT License - Open source for global development impact

## Contributing

Community contributions welcome. Focus areas: verification automation, enhanced metrics tracking, and improved reward algorithms.
