# Commercial Kitchen Hood Suppression System Inspection

A blockchain-based fire safety platform for scheduling semi-annual inspections, coordinating cleaning services, and maintaining fire suppression system compliance in commercial kitchens.

## Overview

This platform provides a decentralized solution for managing commercial kitchen hood suppression system inspections. It ensures regulatory compliance by tracking inspection schedules, coordinating hood cleaning services, testing suppression systems, documenting compliance records, and maintaining fire safety standards.

## Features

- **Inspection Scheduling**: Automated semi-annual inspection scheduling and tracking
- **Hood Cleaning Coordination**: Manage and coordinate professional hood cleaning services
- **Suppression System Testing**: Document and verify suppression system functionality
- **Compliance Documentation**: Immutable records of all inspections and maintenance
- **Fire Safety Management**: Comprehensive fire safety compliance tracking

## Smart Contracts

### hood-suppression-inspector

The core contract responsible for:
- Scheduling and managing system inspections
- Coordinating hood cleaning appointments
- Recording suppression system test results
- Maintaining compliance documentation
- Ensuring fire safety standards are met

## Use Cases

- **Restaurant Operators**: Track inspection schedules and maintain compliance
- **Fire Safety Inspectors**: Document findings and issue compliance certificates
- **Cleaning Services**: Coordinate and verify hood cleaning services
- **Insurance Companies**: Verify compliance and risk management
- **Regulatory Authorities**: Monitor compliance across jurisdictions

## Technical Stack

- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites

- Clarinet installed
- Node.js and npm
- Stacks wallet

### Installation

```bash
# Clone the repository
git clone https://github.com/awololaoluwatobiloba/Commercial-kitchen-hood-suppression-system-inspection.git

# Navigate to project directory
cd Commercial-kitchen-hood-suppression-system-inspection

# Install dependencies
npm install

# Check contracts
clarinet check
```

### Testing

```bash
# Run tests
npm test

# Run specific test file
clarinet test tests/hood-suppression-inspector_test.ts
```

## Contract Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License.

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Compliance Notice

This platform assists with fire safety compliance tracking but does not replace professional inspection services or regulatory requirements. Always consult with certified fire safety professionals and follow local regulations.
