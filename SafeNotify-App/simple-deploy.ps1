Write-Host "SafeNotify Deployment Process" -ForegroundColor Green
Write-Host "=============================" -ForegroundColor Cyan
Write-Host ""

# Check current addresses
Write-Host "Checking Sui CLI addresses..." -ForegroundColor Yellow
$addresses = sui client addresses 2>&1

if ($addresses -match "No managed addresses") {
    Write-Host "No wallet imported. Need to import your wallet first." -ForegroundColor Red
    Write-Host ""
    Write-Host "Your verified wallet: 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Choose import method:" -ForegroundColor Yellow
    Write-Host "1. Mnemonic (12 words)" -ForegroundColor White
    Write-Host "2. Private key" -ForegroundColor White
    $choice = Read-Host "Enter choice (1 or 2)"
    
    if ($choice -eq "1") {
        Write-Host ""
        $mnemonic = Read-Host "Enter your 12-word mnemonic phrase"
        Write-Host "Importing wallet..." -ForegroundColor Yellow
        sui client new-address ed25519 $mnemonic
    } elseif ($choice -eq "2") {
        Write-Host ""
        $privateKey = Read-Host "Enter your private key"
        Write-Host "Importing wallet..." -ForegroundColor Yellow
        sui client import $privateKey ed25519
    } else {
        Write-Host "Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Wallet already imported:" -ForegroundColor Green
    Write-Host $addresses
}

Write-Host ""
Write-Host "Deploying SafeNotify Contract..." -ForegroundColor Green
Write-Host "================================" -ForegroundColor Cyan

# Change to contracts directory
Set-Location contracts

# Build contract
Write-Host "Building contract..." -ForegroundColor Yellow
sui move build

if ($LASTEXITCODE -eq 0) {
    Write-Host "Contract built successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Publishing to Sui testnet..." -ForegroundColor Yellow
    
    # Deploy contract
    sui client publish --gas-budget 50000000
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "CONTRACT DEPLOYED SUCCESSFULLY!" -ForegroundColor Green
        Write-Host "Check the output above for your Package ID" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Yellow
        Write-Host "1. Copy the Package ID from the output above" -ForegroundColor White
        Write-Host "2. Update frontend/src/contract-config.json with the Package ID" -ForegroundColor White
        Write-Host "3. Run: cd ../frontend && npm start" -ForegroundColor White
    } else {
        Write-Host "Deployment failed. Check error above." -ForegroundColor Red
    }
} else {
    Write-Host "Contract build failed. Check errors above." -ForegroundColor Red
}

# Return to project root
Set-Location ..
Write-Host ""
Write-Host "SafeNotify deployment process complete!" -ForegroundColor Green