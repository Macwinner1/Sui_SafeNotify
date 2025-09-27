Write-Host "🚀 SafeNotify Deployment - Step by Step" -ForegroundColor Green
Write-Host "=======================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "📍 Current Status Check:" -ForegroundColor Yellow
$addresses = sui client addresses 2>&1
if ($addresses -match "No managed addresses") {
    Write-Host "❌ No wallet imported yet" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔐 WALLET IMPORT REQUIRED:" -ForegroundColor Yellow
    Write-Host "Your verified wallet: 0x650ad798c62a4f71ad1ebbbd4a145c12d37ed4f4d119fc230c2bbce1e4fd3ae1" -ForegroundColor Cyan
    Write-Host ""
    
    Write-Host "Choose import method:" -ForegroundColor Yellow
    Write-Host "1. Import with 12-word mnemonic (recommended)" -ForegroundColor White
    Write-Host "2. Import with private key" -ForegroundColor White
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1 or 2)"
    
    if ($choice -eq "1") {
        Write-Host ""
        Write-Host "📝 Please enter your 12-word mnemonic phrase:" -ForegroundColor Yellow
        Write-Host "(Example: word1 word2 word3 word4 word5 word6 word7 word8 word9 word10 word11 word12)" -ForegroundColor Gray
        $mnemonic = Read-Host "Your mnemonic"
        
        if ($mnemonic -and $mnemonic.Split(' ').Count -ge 12) {
            Write-Host "🔄 Importing wallet..." -ForegroundColor Yellow
            $import_result = sui client new-address ed25519 $mnemonic 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Wallet imported successfully!" -ForegroundColor Green
                Write-Host $import_result
            } else {
                Write-Host "❌ Import failed: $import_result" -ForegroundColor Red
                exit 1
            }
        } else {
            Write-Host "❌ Invalid mnemonic. Please ensure you have 12 words." -ForegroundColor Red
            exit 1
        }
        
    } elseif ($choice -eq "2") {
        Write-Host ""
        Write-Host "🔑 Please enter your private key:" -ForegroundColor Yellow
        $private_key = Read-Host "Your private key" -AsSecureString
        $private_key_plain = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($private_key))
        
        if ($private_key_plain) {
            Write-Host "🔄 Importing wallet..." -ForegroundColor Yellow
            $import_result = sui client import $private_key_plain ed25519 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Wallet imported successfully!" -ForegroundColor Green
                Write-Host $import_result
            } else {
                Write-Host "❌ Import failed: $import_result" -ForegroundColor Red
                exit 1
            }
        } else {
            Write-Host "❌ No private key provided." -ForegroundColor Red
            exit 1
        }
    } else {
        Write-Host "❌ Invalid choice. Exiting." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✅ Wallet already imported" -ForegroundColor Green
    Write-Host $addresses
}

Write-Host ""
Write-Host "🔍 Verifying wallet setup..." -ForegroundColor Yellow
$current_addresses = sui client addresses 2>&1
Write-Host $current_addresses

Write-Host ""
Write-Host "💰 Checking balance..." -ForegroundColor Yellow
$balance = sui client balance 2>&1
Write-Host $balance

Write-Host ""
Write-Host "🚀 DEPLOYING SAFENOTIFY CONTRACT" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Cyan

# Change to contracts directory
Set-Location -Path "contracts"

Write-Host "📦 Building contract..." -ForegroundColor Yellow
sui move build

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Contract built successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🚀 Deploying to Sui testnet..." -ForegroundColor Yellow
    Write-Host "Gas budget: 50,000,000" -ForegroundColor Gray
    
    $deploy_result = sui client publish --gas-budget 50000000 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "🎉 CONTRACT DEPLOYED SUCCESSFULLY!" -ForegroundColor Green
        Write-Host "=================================" -ForegroundColor Cyan
        Write-Host $deploy_result
        
        # Try to extract package ID
        $package_lines = $deploy_result | Select-String -Pattern "Package ID.*0x[a-fA-F0-9]+"
        if ($package_lines) {
            $package_id = ($package_lines[0] -split "0x")[1]
            if ($package_id) {
                $package_id = "0x" + ($package_id -split " ")[0]
                Write-Host ""
                Write-Host "📦 Your Package ID: $package_id" -ForegroundColor Green
                
                Write-Host "🔧 Updating frontend configuration..." -ForegroundColor Yellow
                $config_path = "..\frontend\src\contract-config.json"
                if (Test-Path $config_path) {
                    try {
                        $config = Get-Content $config_path | ConvertFrom-Json
                        $config.packageId = $package_id
                        $config | ConvertTo-Json -Depth 10 | Set-Content $config_path
                        Write-Host "✅ Frontend updated successfully!" -ForegroundColor Green
                    } catch {
                        Write-Host "⚠️ Please manually update frontend/src/contract-config.json with Package ID: $package_id" -ForegroundColor Yellow
                    }
                }
            }
        }
        
        Write-Host ""
        Write-Host "🎊 DEPLOYMENT COMPLETE!" -ForegroundColor Green
        Write-Host "SafeNotify is now live on Sui testnet!" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "🚀 Next Steps:" -ForegroundColor Yellow
        Write-Host "1. cd ..\frontend" -ForegroundColor White
        Write-Host "2. npm start" -ForegroundColor White
        Write-Host "3. Connect your wallet in the browser" -ForegroundColor White
        Write-Host "4. Start using SafeNotify!" -ForegroundColor Green
        
    } else {
        Write-Host ""
        Write-Host "❌ DEPLOYMENT FAILED!" -ForegroundColor Red
        Write-Host $deploy_result
        Write-Host ""
        Write-Host "💡 Troubleshooting:" -ForegroundColor Yellow
        Write-Host "- Check if you have enough SUI for gas" -ForegroundColor White
        Write-Host "- Verify wallet is properly imported" -ForegroundColor White
        Write-Host "- Try again in a few minutes if rate limited" -ForegroundColor White
    }
} else {
    Write-Host "❌ Contract build failed!" -ForegroundColor Red
    Write-Host "Please check the contract for errors." -ForegroundColor Yellow
}

# Return to original directory
Set-Location -Path ".."

Write-Host ""
Write-Host "🛡️ SafeNotify Deployment Complete!" -ForegroundColor Green