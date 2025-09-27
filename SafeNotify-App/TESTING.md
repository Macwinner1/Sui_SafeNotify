# SafeNotify Testing Guide

## Prerequisites

Before testing SafeNotify, ensure you have:

1. **Sui CLI installed and configured**
   ```bash
   # Install Sui CLI
   curl -fLJO https://github.com/MystenLabs/sui/releases/latest/download/sui-cli-latest-windows-x86_64.zip
   # Unzip and add to PATH
   
   # Configure for testnet
   sui client new-env --alias testnet --rpc https://fullnode.testnet.sui.io:443
   sui client switch --env testnet
   ```

2. **Node.js 18+ and npm**

3. **Sui Wallet Extension**
   - Install from Chrome Web Store or Firefox Add-ons
   - Set up wallet and switch to Testnet
   - Get test SUI from faucet: https://faucet.testnet.sui.io/

## Smart Contract Testing

### 1. Build the Contract
```bash
cd contracts
sui move build
```

### 2. Deploy to Testnet
```bash
# Option 1: Use deployment script (recommended)
./deploy.ps1  # Windows
./deploy.sh   # Linux/Mac

# Option 2: Manual deployment
sui client publish --gas-budget 100000000
```

### 3. Test Contract Functions

After deployment, you can test the contract functions:

```bash
# Get the package ID from deployment output
export PACKAGE_ID="YOUR_PACKAGE_ID_HERE"

# Submit feedback (example)
sui client call \
  --package $PACKAGE_ID \
  --module safe_notify \
  --function submit_feedback \
  --args "0x123...abc" 4 "Great token!" "[\"safe\"]" \
  --gas-budget 10000000

# Vote on feedback
sui client call \
  --package $PACKAGE_ID \
  --module safe_notify \
  --function vote_feedback \
  --args "FEEDBACK_ID" true \
  --gas-budget 10000000
```

## Frontend Testing

### 1. Install Dependencies
```bash
cd frontend
npm install
```

### 2. Start Development Server
```bash
npm run dev
```

### 3. Open Browser
Navigate to `http://localhost:3000`

### 4. Test Features

#### Wallet Connection
1. Click "Connect Wallet" button
2. Approve connection in wallet popup
3. Verify wallet address appears in header

#### Token Monitoring
1. Ensure wallet has some tokens
2. Check that tokens appear in "Your Wallet Tokens" section
3. Verify status badges (Safe/Suspicious/Scam) display correctly
4. Test refresh functionality

#### Dashboard
1. View token statistics in dashboard cards
2. Use search functionality to filter tokens
3. Apply status filters (All/Safe/Suspicious/Scam)
4. Click "View Details" on token entries

#### Feedback Submission
1. Enter a valid token ID or address
2. Select a safety rating (1-5 stars)
3. Write a comment about your experience
4. Select relevant issue flags
5. Submit feedback and verify success message

### 5. Browser Console Testing
Open developer tools and check for:
- No JavaScript errors
- Proper network requests to Sui RPC
- Wallet connection events
- Contract interaction logs

## Integration Testing

### 1. End-to-End Workflow
1. Connect wallet
2. Submit feedback for a token
3. Vote on existing feedback
4. Check that reputation scores update
5. Verify events are emitted correctly

### 2. Error Handling
Test error scenarios:
- Submitting feedback without wallet connection
- Invalid token IDs
- Duplicate feedback submissions
- Network connection issues

### 3. UI Responsiveness
Test on different screen sizes:
- Mobile (375px width)
- Tablet (768px width)
- Desktop (1200px+ width)

## Performance Testing

### 1. Load Testing
- Test with multiple tokens in wallet
- Submit multiple feedback entries
- Check rendering performance with large datasets

### 2. Network Testing
- Test with slow network connections
- Verify loading states display correctly
- Test offline behavior

## Security Testing

### 1. Contract Security
- Verify access control for admin functions
- Test input validation
- Check for potential reentrancy issues
- Validate oracle permissions

### 2. Frontend Security
- Verify wallet signature requirements
- Test XSS protection
- Check for sensitive data exposure
- Validate input sanitization

## Deployment Testing

### 1. Testnet Deployment
- Deploy to Sui testnet
- Verify all functions work correctly
- Test with real test SUI

### 2. Mainnet Preparation
- Review all code for security issues
- Perform final testing on testnet
- Prepare deployment checklist

## Troubleshooting Common Issues

### Contract Build Errors
```bash
# Clean build
rm -rf build/
sui move build
```

### Frontend Issues
```bash
# Clear node modules and reinstall
rm -rf node_modules package-lock.json
npm install

# Clear browser cache
# Hard refresh (Ctrl+F5)
```

### Wallet Connection Issues
1. Ensure wallet is on testnet
2. Clear browser cache and cookies
3. Try different wallet (Sui Wallet, Ethos, etc.)
4. Check browser console for errors

### Transaction Failures
- Ensure sufficient gas budget
- Check wallet has enough SUI for gas
- Verify contract is deployed correctly
- Check transaction parameters

## Test Data

For testing purposes, you can use these sample token IDs:
```
// Safe tokens
0x2::sui::SUI
0x123...abc (sample safe token)

// Test tokens for feedback
0x456...def (sample token for testing)
0x789...ghi (another test token)
```

## Automated Testing

### Run Unit Tests
```bash
# Frontend tests
cd frontend
npm test

# Contract tests
cd contracts
sui move test
```

### Coverage Reports
```bash
# Generate coverage report
npm run test:coverage
```

## Reporting Issues

When reporting bugs, include:
1. Steps to reproduce
2. Expected vs actual behavior
3. Browser and OS information
4. Console error messages
5. Screenshots if applicable

Submit issues to the GitHub repository with appropriate labels.