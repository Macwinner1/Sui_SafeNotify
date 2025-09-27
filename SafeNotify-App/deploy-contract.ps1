# SafeNotify Contract Deployment Script
Write-Host "🚀 SafeNotify Smart Contract Deployment" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan

# Set working directory
Set-Location $PSScriptRoot\contracts

Write-Host "📊 Checking gas balance..." -ForegroundColor Yellow
$balance = sui client --client.config ./client.yaml balance 2>$null

if ($balance -match "No coins found") {
    Write-Host "❌ No gas tokens found!" -ForegroundColor Red
    Write-Host "Please visit: https://faucet.sui.io/?address=0x148b318570e6b9ac80e80d49d1f0acece97a874df685b5268787ee772499224b" -ForegroundColor Yellow
    Write-Host "Click 'Request Gas' and then run this script again." -ForegroundColor Yellow
    Write-Host "Waiting 30 seconds and checking again..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
    $balance = sui client --client.config ./client.yaml balance 2>$null
    if ($balance -match "No coins found") {
        Write-Host "Still no gas found. Please request gas manually and run again." -ForegroundColor Red
        pause
        exit 1
    }
}

Write-Host "✅ Gas tokens available" -ForegroundColor Green
Write-Host $balance

Write-Host "🔨 Building contract..." -ForegroundColor Yellow
$buildResult = sui move build 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Build failed!" -ForegroundColor Red
    Write-Host $buildResult
    pause
    exit 1
}
Write-Host "✅ Contract built successfully" -ForegroundColor Green

Write-Host "🚀 Deploying to Sui testnet..." -ForegroundColor Yellow
$deployResult = sui client --client.config ./client.yaml publish --gas-budget 100000000 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Deployment failed!" -ForegroundColor Red
    Write-Host $deployResult
    pause
    exit 1
}

Write-Host "✅ Contract deployed successfully!" -ForegroundColor Green
Write-Host $deployResult

# Extract Package ID from deployment output
$packageIdPattern = "Package published at: (0x[a-fA-F0-9]+)"
$packageMatch = [regex]::Match($deployResult, $packageIdPattern)

if ($packageMatch.Success) {
    $packageId = $packageMatch.Groups[1].Value
    Write-Host "📦 Package ID: $packageId" -ForegroundColor Cyan
    
    # Update frontend configuration
    Write-Host "🔧 Updating frontend configuration..." -ForegroundColor Yellow
    Set-Location ..\frontend
    
    $contractFile = "src\contract.ts"
    if (Test-Path $contractFile) {
        $content = Get-Content $contractFile -Raw
        $updatedContent = $content -replace '0x0000000000000000000000000000000000000000000000000000000000000000', $packageId
        $updatedContent | Set-Content $contractFile
        
        Write-Host "✅ Frontend configuration updated!" -ForegroundColor Green
        Write-Host "The app will now connect to your deployed contract." -ForegroundColor Green
    } else {
        Write-Host "⚠️  Contract file not found. Please manually update the Package ID." -ForegroundColor Yellow
    }
    
    # Update contract-config.json
    $configFile = "src\contract-config.json"
    if (Test-Path $configFile) {
        $config = Get-Content $configFile | ConvertFrom-Json
        $config.packageId = $packageId
        $config | ConvertTo-Json -Depth 10 | Set-Content $configFile
        Write-Host "✅ Contract config JSON updated!" -ForegroundColor Green
    }
    
    # Save deployment info
    $deploymentInfo = @{
        PackageId = $packageId
        DeployedAt = (Get-Date).ToString()
        Network = "testnet"
        Address = "0x148b318570e6b9ac80e80d49d1f0acece97a874df685b5268787ee772499224b"
    }
    
    $deploymentInfo | ConvertTo-Json | Set-Content "deployment.json"
    Write-Host "💾 Deployment info saved to deployment.json" -ForegroundColor Green
    
} else {
    Write-Host "⚠️  Could not extract Package ID. Please check deployment output." -ForegroundColor Yellow
    Write-Host "Manual update required in frontend/src/contract.ts" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "🎉 Deployment Complete!" -ForegroundColor Green
Write-Host "Your SafeNotify smart contract is now live on Sui testnet!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Start the frontend: npm run dev" -ForegroundColor White
Write-Host "2. Connect your wallet" -ForegroundColor White  
Write-Host "3. Test the contract functions" -ForegroundColor White
Write-Host ""

Read-Host "Press Enter to start the frontend development server"

# Start the frontend
npm run dev