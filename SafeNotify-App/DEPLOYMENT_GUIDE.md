# SafeNotify Smart Contract Deployment Guide

## Current Status
✅ Sui CLI is configured and working  
✅ Smart contract builds successfully  
✅ Your wallet address: `0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1` has 2.79 SUI  
❌ Need to import your wallet into Sui CLI  

## Step 1: Import Your Wallet

**You need to import your existing wallet into Sui CLI:**

If you have your private key:
```bash
sui client import [your-private-key] ed25519
```

If you have your mnemonic phrase:
```bash
sui client new-address ed25519 [your-mnemonic-phrase]
```

Then switch to your address:
```bash
sui client switch --address 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1
```

## Step 2: Deploy the Contract

Once your wallet is imported and active, run this command in the contracts folder:

```powershell
sui client publish --gas-budget 50000000
```

## Step 3: Update Frontend Configuration

After deployment, you'll see output like this:
```
Package published at: 0x1234567890abcdef...
```

Copy the Package ID and run:
```powershell
cd ../frontend
# Update the contract configuration
$packageId = "0x1234567890abcdef..."  # Replace with actual Package ID
$content = Get-Content src/contract.ts
$content = $content -replace '0x0000000000000000000000000000000000000000000000000000000000000000', $packageId
$content | Set-Content src/contract.ts
```

## Automated Deployment Script

I've created `deploy-contract.ps1` that will:
1. Check for gas balance
2. Deploy the contract
3. Automatically update the frontend configuration
4. Start the development server

Just run:
```powershell
.\deploy-contract.ps1
```

## Troubleshooting

If deployment fails:
1. Check gas balance: `sui client --client.config ./client.yaml balance`
2. Verify contract builds: `sui move build`
3. Try with higher gas budget: `--gas-budget 200000000`

## Next Steps After Deployment

1. The frontend will automatically switch from "Demo Mode" to live mode
2. Test all functions: feedback submission, voting, risk scoring
3. Verify contract interactions through the UI
4. Monitor transactions on Sui Explorer

---

**Important:** Keep your private key or mnemonic phrase safe - this is needed to control your wallet and the deployed contract.
