# SafeNotify - Sui Blockchain Scam Token Detection System

SafeNotify is a comprehensive solution for identifying and reporting scam tokens on the Sui blockchain. It combines community feedback, AI-generated risk scores, and on-chain behavioral analysis to provide early warnings and reputation insights.

## Features

- **Community-Driven Feedback**: Users can submit ratings, comments, and structured flags for tokens
- **AI Risk Scoring**: Automated risk assessment using on-chain behavioral signals
- **Real-time Token Monitoring**: Automatic status badges for tokens in connected wallets
- **Reputation System**: User credibility tracking to prevent spam and Sybil attacks
- **Appeal Process**: Token creators can appeal flagged status
- **Ecosystem Integration**: Compatible with wallets, explorers, and other dApps

## Project Structure

```
SafeNotify-App/
├── contracts/          # Sui Move smart contracts
│   ├── sources/        # Move source files
│   ├── tests/          # Move tests
│   └── Move.toml       # Move manifest
├── frontend/           # React TypeScript frontend
│   ├── src/           # Source code
│   ├── public/        # Static assets
│   └── package.json   # Dependencies
└── README.md          # This file
```

## Core Components

### Smart Contract Features
- TokenInfo storage with metadata and suspicious flags
- Community reputation system with voting mechanisms
- AI-generated risk scores with oracle integration
- On-chain behavior metrics integration
- Security controls and access management

### Frontend Features
- Wallet integration with Sui dApp Kit
- Token status monitoring and badge system
- Feedback submission and voting interface
- Risk dashboard with comprehensive analytics
- Real-time notifications for suspicious tokens

## Getting Started

### Prerequisites
- Sui CLI installed and configured
- Node.js 18+ and npm/yarn
- Compatible Sui wallet (Sui Wallet, Ethos, etc.)

### Installation

1. Clone the repository
2. Install Move dependencies: `cd contracts && sui move build`
3. Install frontend dependencies: `cd frontend && npm install`
4. Deploy contracts: `sui client publish --gas-budget 100000000`
5. Start frontend: `npm run dev`

## Security Features

- Input validation for all ratings and feedback
- Oracle-only access for risk score submission
- One feedback and one vote per user per token
- User reputation weighting to prevent abuse
- Structured flag validation and categorization

## API Integration

The system is designed for easy integration with:
- Wallet UIs for real-time token status
- Block explorers for reputation display
- Third-party dApps for alert systems
- External partners for metadata submission

## License

MIT License - see LICENSE file for details