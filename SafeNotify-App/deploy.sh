#!/bin/bash

# SafeNotify Deployment Script for Sui Testnet

set -e

echo "🚀 Deploying SafeNotify to Sui Testnet..."

# Check if sui CLI is installed
if ! command -v sui &> /dev/null; then
    echo "❌ Sui CLI is not installed. Please install it first."
    exit 1
fi

# Navigate to contracts directory
cd contracts

echo "📦 Building Move package..."
sui move build

echo "🔧 Publishing smart contract..."
PUBLISH_OUTPUT=$(sui client publish --gas-budget 100000000 --json)

# Extract package ID from output
PACKAGE_ID=$(echo $PUBLISH_OUTPUT | jq -r '.objectChanges[] | select(.type == "published") | .packageId')

if [ -z "$PACKAGE_ID" ]; then
    echo "❌ Failed to extract package ID from publish output"
    exit 1
fi

echo "✅ Package published successfully!"
echo "📋 Package ID: $PACKAGE_ID"

# Save package ID to config file
echo "{\"packageId\": \"$PACKAGE_ID\", \"network\": \"testnet\"}" > ../frontend/src/contract-config.json

echo "💾 Contract configuration saved to frontend/src/contract-config.json"

# Navigate back to root
cd ..

echo "🎉 Deployment completed successfully!"
echo ""
echo "Next steps:"
echo "1. Update your frontend to use the new package ID: $PACKAGE_ID"
echo "2. Test the application at http://localhost:3000"
echo "3. Connect a Sui wallet and try the features"