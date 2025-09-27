# SafeNotify Deployment - YOUR WALLET ONLY
Write-Host "🚀 Deploying SafeNotify Contract with YOUR wallet" -ForegroundColor Green
Write-Host "Your Funded Address: 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Cyan
Write-Host "⚠️ NOTE: You must import your wallet into Sui CLI first!" -ForegroundColor Yellow

Set-Location contracts

# This will only work after you import your wallet
Write-Host "⚠️ If deployment fails, you need to import your wallet first" -ForegroundColor Yellow
Write-Host "Use: sui client import [your-private-key] ed25519" -ForegroundColor White
Write-Host "Then: sui client switch --address 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor White

Write-Host "Press Enter to attempt deployment..." -ForegroundColor Green
Read-Host

# Deploy contract
Write-Host "Deploying SafeNotify contract..." -ForegroundColor Green
sui client publish --gas-budget 50000000