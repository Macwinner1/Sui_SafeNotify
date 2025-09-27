# Setup Sui client configuration
Write-Host "Setting up Sui client..."

# Function to setup Sui client with proper input handling
function Setup-SuiClient {
    $tempInputFile = "$env:TEMP\sui_input.txt"
    
    # Create input file with responses
    @"
y

testnet
0
"@ | Out-File -FilePath $tempInputFile -Encoding ASCII
    
    try {
        # Run sui client with input redirection
        Get-Content $tempInputFile | sui client
    } finally {
        # Clean up temp file
        if (Test-Path $tempInputFile) {
            Remove-Item $tempInputFile
        }
    }
}

# Try multiple approaches
try {
    Setup-SuiClient
} catch {
    Write-Host "First attempt failed, trying alternative method..."
    
    # Alternative approach: Direct piping
    try {
        "y`n`ntestnet`n0" | sui client
    } catch {
        Write-Host "Alternative method failed: $_"
    }
}

Write-Host "Checking Sui client status..."
sui client envs 2>$null