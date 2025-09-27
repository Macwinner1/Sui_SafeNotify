Write-Host "🎯 SafeNotify - Final Deployment Guide" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "✅ CLEANUP COMPLETE:" -ForegroundColor Green
Write-Host "   - Foreign wallet address completely removed" -ForegroundColor White
Write-Host "   - System is clean and ready" -ForegroundColor White
Write-Host ""

Write-Host "📋 YOUR VERIFIED WALLET:" -ForegroundColor Cyan
Write-Host "   Address: 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Yellow
Write-Host "   Balance: 2.79 SUI ✅" -ForegroundColor Green
Write-Host ""

Write-Host "🔧 NEXT STEPS TO DEPLOY:" -ForegroundColor Cyan
Write-Host ""

Write-Host "1. 🔐 IMPORT YOUR WALLET:" -ForegroundColor Yellow
Write-Host "   You need either your 12-word mnemonic OR private key" -ForegroundColor White
Write-Host ""
Write-Host "   Option A - With Mnemonic:" -ForegroundColor Cyan
Write-Host "   sui client new-address ed25519 \"word1 word2 word3 ... word12\"" -ForegroundColor Gray
Write-Host ""
Write-Host "   Option B - With Private Key:" -ForegroundColor Cyan  
Write-Host "   sui client import YOUR_PRIVATE_KEY ed25519" -ForegroundColor Gray
Write-Host ""

Write-Host "2. 🚀 DEPLOY CONTRACT:" -ForegroundColor Yellow
Write-Host "   cd contracts" -ForegroundColor Gray
Write-Host "   sui client publish --gas-budget 50000000" -ForegroundColor Gray
Write-Host ""

Write-Host "3. 🔧 UPDATE FRONTEND:" -ForegroundColor Yellow
Write-Host "   Copy the Package ID from deployment output" -ForegroundColor White
Write-Host "   Update frontend/src/contract-config.json" -ForegroundColor White
Write-Host ""

Write-Host "4. 🎊 TEST YOUR DAPP:" -ForegroundColor Yellow
Write-Host "   cd frontend" -ForegroundColor Gray
Write-Host "   npm start" -ForegroundColor Gray
Write-Host ""

Write-Host "⚠️  IMPORTANT NOTES:" -ForegroundColor Red
Write-Host "   - Keep your mnemonic/private key secure" -ForegroundColor White
Write-Host "   - The deployment will use ~0.5 SUI for gas" -ForegroundColor White
Write-Host "   - Your wallet has 2.79 SUI, which is plenty" -ForegroundColor White
Write-Host ""

Write-Host "🛡️  SafeNotify is ready to deploy!" -ForegroundColor Green
Write-Host "Would you like to import your wallet now? (Have your mnemonic/private key ready)" -ForegroundColor Cyan