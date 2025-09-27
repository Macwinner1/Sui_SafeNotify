# SafeNotify Deployment Status Checker
Write-Host "🔍 SafeNotify Deployment Status Check" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

# Check Sui CLI configuration
Write-Host "`n📋 Checking Sui CLI Configuration..." -ForegroundColor Yellow
if (Test-Path "contracts\client.yaml") {
    Write-Host "✅ Sui client config found" -ForegroundColor Green
} else {
    Write-Host "❌ Sui client config missing" -ForegroundColor Red
}

# Check wallet address
Write-Host "`n🔑 Wallet Information:" -ForegroundColor Yellow
$address = "0x148b318570e6b9ac80e80d49d1f0acece97a874df685b5268787ee772499224b"
Write-Host "Address: $address" -ForegroundColor White

# Check balance
Write-Host "`n💰 Checking Gas Balance..." -ForegroundColor Yellow
Set-Location contracts
$balance = sui client --client.config ./client.yaml balance 2>$null

if ($balance -match "No coins found") {
    Write-Host "❌ No gas tokens found!" -ForegroundColor Red
    Write-Host "`n🚰 To get testnet gas:" -ForegroundColor Cyan
    Write-Host "1. Visit: https://faucet.sui.io/?address=$address" -ForegroundColor White
    Write-Host "2. Click 'Request Gas'" -ForegroundColor White
    Write-Host "3. Wait 30-60 seconds for the transaction" -ForegroundColor White
    Write-Host "4. Run this script again to check" -ForegroundColor White
} else {
    Write-Host "✅ Gas tokens available!" -ForegroundColor Green
    Write-Host $balance
}

Set-Location ..

Write-Host "`n📖 Next Steps:" -ForegroundColor Cyan
Write-Host "1. Get gas tokens from faucet (if not done)" -ForegroundColor White
Write-Host "2. Deploy contract with: .\deploy-contract.ps1" -ForegroundColor White
Write-Host "3. Frontend will automatically update" -ForegroundColor White
Write-Host "4. Start frontend: cd frontend; npm run dev" -ForegroundColor White