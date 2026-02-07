# Refactor Procrastination Tracker

Chronicles the journey from 'quick tech debt fix' to 'complete architectural rewrite that never ships'.

## Overview

The Refactor Procrastination Tracker is a blockchain-based system built on the Stacks blockchain using Clarity smart contracts. This project humorously tracks the lifecycle of refactoring attempts, abandoned branches, and archaeological discoveries of ancient TODO comments in codebases.

## Description

This system provides two essential services for modern software development teams:

1. **TODO Comment Archaeology Service**: Excavates TODO comments from years past and estimates the original author's current employment status
2. **Refactor Branch Abandonment Predictor**: Calculates the probability that your ambitious 'feat/modernize-codebase' branch will actually merge based on weeks since the last commit

## Smart Contracts

### todo-comment-archaeology-service.clar

This contract manages the discovery and tracking of ancient TODO comments found in codebases. Features include:

- **Comment Registration**: Record TODO comments with metadata (author, date discovered, estimated age)
- **Archaeology Reports**: Generate reports on comment age and author status
- **Comment Statistics**: Track metrics across discovered TODOs
- **Historical Analysis**: Analyze patterns in abandoned TODOs

### refactor-branch-abandonment-predictor.clar

This contract predicts the likelihood of refactor branch completion based on activity patterns. Features include:

- **Branch Registration**: Track refactor branches with creation dates and metadata
- **Activity Logging**: Record commits and updates to branches
- **Abandonment Prediction**: Calculate abandonment probability based on inactivity
- **Success/Failure Tracking**: Record final outcomes of refactor attempts
- **Statistical Analysis**: Provide insights on refactor success rates

## Technical Details

### Built With

- **Clarity**: Smart contract language for Stacks blockchain
- **Clarinet**: Development environment and testing framework
- **Stacks Blockchain**: Layer-1 blockchain that settles on Bitcoin

### Data Structures

The contracts utilize Clarity's native data structures:
- Maps for efficient key-value storage
- Data variables for global state management
- Tuples for complex data structures
- Lists for ordered collections

### Security Features

- Principal-based access control
- Input validation on all public functions
- Safe arithmetic operations
- Error handling with descriptive error codes

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment (mainnet/testnet)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/amanibashir79-byte/Refactor-Procrastination-Tracker.git
cd Refactor-Procrastination-Tracker
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Development

To create a new contract:
```bash
clarinet contract new <contract-name>
```

To run the local development console:
```bash
clarinet console
```

## Usage Examples

### Registering a TODO Comment

```clarity
(contract-call? .todo-comment-archaeology-service register-todo-comment 
  "TODO: Refactor this spaghetti code" 
  u730 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Tracking a Refactor Branch

```clarity
(contract-call? .refactor-branch-abandonment-predictor register-branch 
  "feat/modernize-entire-codebase" 
  "Complete architectural rewrite")
```

### Checking Abandonment Probability

```clarity
(contract-call? .refactor-branch-abandonment-predictor calculate-abandonment-probability 
  u1)
```

## Project Structure

```
Refactor-Procrastination-Tracker/
├── contracts/
│   ├── todo-comment-archaeology-service.clar
│   └── refactor-branch-abandonment-predictor.clar
├── tests/
│   ├── todo-comment-archaeology-service.test.ts
│   └── refactor-branch-abandonment-predictor.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

Run the test suite:
```bash
clarinet test
```

Run tests with coverage:
```bash
clarinet test --coverage
```

## Deployment

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Error Codes

Both contracts use standardized error codes:

- `u100`: Unauthorized access
- `u101`: Item not found
- `u102`: Invalid input
- `u103`: Item already exists
- `u104`: Calculation error

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with Clarinet by Hiro Systems
- Powered by Stacks Blockchain
- Inspired by every developer who has ever started a refactor that never finished

## Contact

Project Link: [https://github.com/amanibashir79-byte/Refactor-Procrastination-Tracker](https://github.com/amanibashir79-byte/Refactor-Procrastination-Tracker)

## Disclaimer

This project is intended for educational and entertainment purposes. While it humorously tracks refactoring procrastination, the smart contracts are fully functional and demonstrate real blockchain development patterns.
