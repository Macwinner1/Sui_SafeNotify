# SafeNotify Deployment Script for Windows

Write-Host "🚀 Deploying SafeNotify to Sui Testnet..." -ForegroundColor Green

# Check if sui CLI is installed
if (!(Get-Command sui -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Sui CLI is not installed. Please install it first." -ForegroundColor Red
    exit 1
}

# Navigate to contracts directory
Set-Location contracts

Write-Host "📦 Building Move package..." -ForegroundColor Yellow
sui move build

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to build Move package" -ForegroundColor Red
    exit 1
}

Write-Host "🔧 Publishing smart contract..." -ForegroundColor Yellow
$publishOutput = sui client publish --gas-budget 100000000 --json | ConvertFrom-Json

# Extract package ID from output
$packageId = $publishOutput.objectChanges | Where-Object { $_.type -eq "published" } | Select-Object -ExpandProperty packageId

if (-not $packageId) {
    Write-Host "❌ Failed to extract package ID from publish output" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Package published successfully!" -ForegroundColor Green
Write-Host "📋 Package ID: $packageId" -ForegroundColor Cyan

# Save package ID to config file
$config = @{
    packageId = $packageId
    network = "testnet"
} | ConvertTo-Json

$config | Out-File -FilePath "../frontend/src/contract-config.json" -Encoding UTF8

Write-Host "💾 Contract configuration saved to frontend/src/contract-config.json" -ForegroundColor Green

# Navigate back to root
Set-Location ..

Write-Host "🎉 Deployment completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Update your frontend to use the new package ID: $packageId"
Write-Host "2. Test the application at http://localhost:3000"
Write-Host "3. Connect a Sui wallet and try the features"