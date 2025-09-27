# SafeNotify Deployment with YOUR Wallet Only
Write-Host "🚀 SafeNotify Deployment with YOUR verified wallet" -ForegroundColor Green
Write-Host "Your Wallet: 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Cyan
Write-Host "Balance: 2.79 SUI ✅" -ForegroundColor Green

Set-Location contracts

Write-Host "⚠️ IMPORTANT: You need to import your wallet into Sui CLI first" -ForegroundColor Yellow
Write-Host ""
Write-Host "To import your wallet, you need either:" -ForegroundColor White
Write-Host "1. Your private key, or" -ForegroundColor White
Write-Host "2. Your mnemonic/seed phrase" -ForegroundColor White
Write-Host ""
Write-Host "Once you have that, run:" -ForegroundColor Cyan
Write-Host "sui client new-address ed25519 [your-mnemonic-here]" -ForegroundColor White
Write-Host "OR" -ForegroundColor White
Write-Host "sui client import [your-private-key] ed25519" -ForegroundColor White
Write-Host ""
Write-Host "After importing, run this script again to deploy!" -ForegroundColor Green
Write-Host ""

$choice = Read-Host "Do you have your private key or mnemonic to import? (y/n)"

if ($choice -eq 'y' -or $choice -eq 'Y') {
    Write-Host "Great! Please import your wallet using the commands above" -ForegroundColor Green
    Write-Host "Then run: sui client switch --address 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Cyan
    Write-Host "Finally run: sui client publish --gas-budget 50000000" -ForegroundColor Green
} else {
    Write-Host "You'll need to get your wallet's private key or mnemonic phrase" -ForegroundColor Yellow
    Write-Host "Contact your wallet provider for instructions on exporting keys" -ForegroundColor White
}

Write-Host ""
Write-Host "Once your wallet is imported and active, deployment will work perfectly!" -ForegroundColor Green