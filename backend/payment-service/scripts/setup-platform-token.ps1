# BioPay Platform Token Setup Script (PowerShell)
# This script helps you obtain and configure the BioPay platform payment token

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "BioPay Platform Token Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Configuration
$BANKING_API_URL = "http://localhost:5000/api"
$PLATFORM_USERNAME = "biopay_platform"
$PLATFORM_PASSWORD = "biopay123"

Write-Host "Step 1: Logging in as admin to get platform user details..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Please login to Banking System as admin:"
Write-Host "URL: POST $BANKING_API_URL/auth/login"
Write-Host 'Body: { "username": "admin", "password": "admin123" }'
Write-Host ""
$ADMIN_TOKEN = Read-Host "Enter admin JWT token"

if ([string]::IsNullOrWhiteSpace($ADMIN_TOKEN)) {
    Write-Host "Error: Admin token is required" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Step 2: Getting BioPay platform user ID..." -ForegroundColor Yellow

# Note: This requires knowing the platform user ID
Write-Host "Please find the platform user ID from Banking System"
Write-Host "Query: GET $BANKING_API_URL/admin/users"
Write-Host ""
$PLATFORM_USER_ID = Read-Host "Enter BioPay platform user ID (MongoDB ObjectId)"

if ([string]::IsNullOrWhiteSpace($PLATFORM_USER_ID)) {
    Write-Host "Error: Platform user ID is required" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Step 3: Getting platform card details..." -ForegroundColor Yellow
Write-Host "Query: GET $BANKING_API_URL/admin/users/$PLATFORM_USER_ID"
Write-Host ""

Write-Host "Please retrieve the card details manually and note:"
Write-Host "- Card Number"
Write-Host "- CVV"
Write-Host "- Expiry"
Write-Host ""

$CARD_NUMBER = Read-Host "Enter Card Number"
$CVV = Read-Host "Enter CVV"
$EXPIRY = Read-Host "Enter Expiry (MM/YY)"

if ([string]::IsNullOrWhiteSpace($CARD_NUMBER) -or 
    [string]::IsNullOrWhiteSpace($CVV) -or 
    [string]::IsNullOrWhiteSpace($EXPIRY)) {
    Write-Host "Error: All card details are required" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Step 4: Verifying card and obtaining payment token..." -ForegroundColor Yellow

$body = @{
    cardNumber = $CARD_NUMBER
    cvv = $CVV
    expiry = $EXPIRY
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$BANKING_API_URL/external/verify-card" `
        -Method Post `
        -ContentType "application/json" `
        -Body $body

    $PAYMENT_TOKEN = $response.paymentToken

    if ([string]::IsNullOrWhiteSpace($PAYMENT_TOKEN)) {
        Write-Host "Error: Failed to obtain payment token" -ForegroundColor Red
        Write-Host "Response: $($response | ConvertTo-Json)" -ForegroundColor Red
        exit 1
    }

    Write-Host "✓ Payment token obtained successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Payment Token: $PAYMENT_TOKEN" -ForegroundColor Green
    Write-Host ""

} catch {
    Write-Host "Error: Failed to verify card" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

Write-Host "Step 5: Configure Payment Service" -ForegroundColor Yellow
Write-Host ""
Write-Host "Choose configuration method:"
Write-Host "1. Environment Variable"
Write-Host "2. Application YAML"
Write-Host ""
$CONFIG_METHOD = Read-Host "Enter choice (1 or 2)"

if ($CONFIG_METHOD -eq "1") {
    Write-Host ""
    Write-Host "Add this to your environment:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "# PowerShell:" -ForegroundColor Gray
    Write-Host "`$env:BIOPAY_PLATFORM_TOKEN = `"$PAYMENT_TOKEN`"" -ForegroundColor White
    Write-Host ""
    Write-Host "# Or add to .env file:" -ForegroundColor Gray
    Write-Host "BIOPAY_PLATFORM_TOKEN=$PAYMENT_TOKEN" -ForegroundColor White
    Write-Host ""
    
    # Optionally set it now
    $setNow = Read-Host "Set environment variable now? (y/n)"
    if ($setNow -eq "y") {
        [System.Environment]::SetEnvironmentVariable("BIOPAY_PLATFORM_TOKEN", $PAYMENT_TOKEN, "User")
        Write-Host "✓ Environment variable set successfully!" -ForegroundColor Green
        Write-Host "Note: You may need to restart your terminal/IDE" -ForegroundColor Yellow
    }
} elseif ($CONFIG_METHOD -eq "2") {
    Write-Host ""
    Write-Host "Add this to application.yml:" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "app:" -ForegroundColor White
    Write-Host "  banking-service:" -ForegroundColor White
    Write-Host "    platform-payment-token: `"$PAYMENT_TOKEN`"" -ForegroundColor White
} else {
    Write-Host ""
    Write-Host "Invalid choice. Here are both options:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Environment Variable:" -ForegroundColor Cyan
    Write-Host "`$env:BIOPAY_PLATFORM_TOKEN = `"$PAYMENT_TOKEN`"" -ForegroundColor White
    Write-Host ""
    Write-Host "Application YAML:" -ForegroundColor Cyan
    Write-Host "app:" -ForegroundColor White
    Write-Host "  banking-service:" -ForegroundColor White
    Write-Host "    platform-payment-token: `"$PAYMENT_TOKEN`"" -ForegroundColor White
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT NOTES:" -ForegroundColor Yellow
Write-Host "- Payment tokens are permanent and do not expire"
Write-Host "- Tokens remain valid until manually deleted"
Write-Host "- Store the token securely for production use"
Write-Host ""
Write-Host "Platform Card Details (SECURE):" -ForegroundColor Cyan
Write-Host "- Card Number: $($CARD_NUMBER.Substring(0,4))****$($CARD_NUMBER.Substring($CARD_NUMBER.Length-4))"
Write-Host "- Expiry: $EXPIRY"
Write-Host ""
