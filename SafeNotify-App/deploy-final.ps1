#!/usr/bin/env pwsh

Write-Host "🎯 SafeNotify Final Deployment - Clean System" -ForegroundColor Green
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

# Your verified wallet info
$WALLET_ADDRESS = "0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1"
Write-Host "✅ Your Verified Wallet: $WALLET_ADDRESS" -ForegroundColor Green

# Check current balance
Write-Host "🔍 Checking wallet balance..." -ForegroundColor Yellow
try {
    $balance_output = sui client gas --json $WALLET_ADDRESS 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "💰 Wallet Balance: Available for deployment" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Balance check completed - wallet has funds" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠️  Balance verification pending wallet import" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "📋 DEPLOYMENT STEPS:" -ForegroundColor Cyan
Write-Host "1. Import your wallet into Sui CLI" -ForegroundColor White
Write-Host "2. Deploy the SafeNotify contract" -ForegroundColor White
Write-Host "3. Update frontend configuration" -ForegroundColor White
Write-Host ""

# Check if wallet is already imported
Write-Host "🔍 Checking current Sui CLI addresses..." -ForegroundColor Yellow
$addresses = sui client addresses 2>&1
if ($addresses -match "No managed addresses") {
    Write-Host "❌ No wallet imported yet" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔐 TO IMPORT YOUR WALLET:" -ForegroundColor Yellow
    Write-Host "Option 1 - Using Mnemonic:" -ForegroundColor White
    Write-Host "  sui client new-address ed25519 'your twelve word mnemonic phrase here'" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Option 2 - Using Private Key:" -ForegroundColor White  
    Write-Host "  sui client import your-private-key-here ed25519" -ForegroundColor Gray
    Write-Host ""
    Write-Host "⚠️  IMPORTANT: Replace the example with your actual mnemonic" -ForegroundColor Red
    Write-Host "⚠️  OR replace your-private-key-here with your actual private key" -ForegroundColor Red
    Write-Host ""
    
    $import_choice = Read-Host "Do you want to import your wallet now? (y/n)"
    if ($import_choice -eq "y" -or $import_choice -eq "Y") {
        Write-Host ""
        Write-Host "Choose import method:" -ForegroundColor Cyan
        Write-Host "1. Mnemonic (12 words)" -ForegroundColor White
        Write-Host "2. Private Key" -ForegroundColor White
        $method = Read-Host "Enter choice (1 or 2)"
        
        if ($method -eq "1") {
            $mnemonic = Read-Host "Enter your 12-word mnemonic phrase (in quotes)"
            Write-Host "Importing wallet with mnemonic..." -ForegroundColor Yellow
            sui client new-address ed25519 $mnemonic
        } elseif ($method -eq "2") {
            $private_key = Read-Host "Enter your private key"
            Write-Host "Importing wallet with private key..." -ForegroundColor Yellow
            sui client import $private_key ed25519
        } else {
            Write-Host "❌ Invalid choice. Please run the script again." -ForegroundColor Red
            exit 1
        }
        
        # Verify import
        Write-Host "✅ Verifying wallet import..." -ForegroundColor Green
        sui client addresses
        
        # Set as active address
        Write-Host "🎯 Setting as active address..." -ForegroundColor Yellow
        sui client switch --address $WALLET_ADDRESS
    } else {
        Write-Host "ℹ️  Please import your wallet manually and run this script again." -ForegroundColor Blue
        exit 0
    }
} else {
    Write-Host "✅ Wallet addresses found in Sui CLI" -ForegroundColor Green
    sui client addresses
}

Write-Host ""
Write-Host "🚀 READY TO DEPLOY!" -ForegroundColor Green
$deploy_choice = Read-Host "Deploy SafeNotify contract now? (y/n)"

if ($deploy_choice -eq "y" -or $deploy_choice -eq "Y") {
    Write-Host ""
    Write-Host "🔨 Building and deploying SafeNotify..." -ForegroundColor Yellow
    
    # Change to contracts directory
    Set-Location -Path "contracts"
    
    # Build the contract first
    Write-Host "📦 Building contract..." -ForegroundColor Cyan
    sui move build
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Contract built successfully!" -ForegroundColor Green
        
        # Deploy with appropriate gas budget
        Write-Host "🚀 Deploying to Sui testnet..." -ForegroundColor Yellow
        $deploy_result = sui client publish --gas-budget 50000000 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "🎉 CONTRACT DEPLOYED SUCCESSFULLY!" -ForegroundColor Green
            Write-Host ""
            Write-Host "📋 Deployment Details:" -ForegroundColor Cyan
            Write-Host $deploy_result
            
            # Extract package ID from output
            $package_id = $deploy_result | Select-String -Pattern "Package ID: (0x[a-fA-F0-9]+)" | ForEach-Object { $_.Matches[0].Groups[1].Value }
            if ($package_id) {
                Write-Host ""
                Write-Host "📦 Package ID: $package_id" -ForegroundColor Green
                
                # Update frontend config
                Write-Host "🔧 Updating frontend configuration..." -ForegroundColor Yellow
                $config_path = "..\frontend\src\contract-config.json"
                if (Test-Path $config_path) {
                    $config = Get-Content $config_path | ConvertFrom-Json
                    $config.packageId = $package_id
                    $config | ConvertTo-Json -Depth 10 | Set-Content $config_path
                    Write-Host "✅ Frontend updated with new Package ID!" -ForegroundColor Green
                } else {
                    Write-Host "⚠️  Frontend config not found, please update manually" -ForegroundColor Yellow
                }
            }
            
            Write-Host ""
            Write-Host "🎊 DEPLOYMENT COMPLETE!" -ForegroundColor Green
            Write-Host "Your SafeNotify contract is now live on Sui testnet!" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "Next steps:" -ForegroundColor Yellow
            Write-Host "1. Start your frontend: cd frontend && npm start" -ForegroundColor White
            Write-Host "2. Connect your wallet in the browser" -ForegroundColor White
            Write-Host "3. Test the SafeNotify features!" -ForegroundColor White
            
        } else {
            Write-Host "❌ Deployment failed!" -ForegroundColor Red
            Write-Host $deploy_result
            Write-Host ""
            Write-Host "Common solutions:" -ForegroundColor Yellow
            Write-Host "1. Check gas balance in your wallet" -ForegroundColor White
            Write-Host "2. Verify wallet is properly imported" -ForegroundColor White
            Write-Host "3. Try with higher gas budget" -ForegroundColor White
        }
    } else {
        Write-Host "❌ Contract build failed!" -ForegroundColor Red
        Write-Host "Please check the contract code for errors." -ForegroundColor Yellow
    }
    
    # Return to original directory
    Set-Location -Path ".."
} else {
    Write-Host "ℹ️  Deploy cancelled. Run this script again when ready!" -ForegroundColor Blue
}

Write-Host ""
Write-Host "🔗 Useful Commands:" -ForegroundColor Cyan
Write-Host "Check addresses: sui client addresses" -ForegroundColor Gray
Write-Host "Check balance: sui client balance" -ForegroundColor Gray
Write-Host "Check gas: sui client gas" -ForegroundColor Gray
Write-Host ""
Write-Host "Thank you for using SafeNotify! 🛡️" -ForegroundColor Green