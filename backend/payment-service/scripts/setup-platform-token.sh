#!/bin/bash

# BioPay Platform Token Setup Script
# This script helps you obtain and configure the BioPay platform payment token

echo "========================================"
echo "BioPay Platform Token Setup"
echo "========================================"
echo ""

# Configuration
BANKING_API_URL="http://localhost:5000/api"
PLATFORM_USERNAME="biopay_platform"
PLATFORM_PASSWORD="biopay123"

echo "Step 1: Logging in as admin to get platform user details..."
echo ""
echo "Please login to Banking System as admin:"
echo "URL: POST ${BANKING_API_URL}/auth/login"
echo "Body: { \"username\": \"admin\", \"password\": \"admin123\" }"
echo ""
read -p "Enter admin JWT token: " ADMIN_TOKEN

if [ -z "$ADMIN_TOKEN" ]; then
    echo "Error: Admin token is required"
    exit 1
fi

echo ""
echo "Step 2: Getting BioPay platform user ID..."

# Note: This requires knowing the platform user ID
# In a real scenario, you'd query /admin/users to find the biopay_platform user
echo "Please find the platform user ID from Banking System"
echo "Query: GET ${BANKING_API_URL}/admin/users"
echo ""
read -p "Enter BioPay platform user ID (MongoDB ObjectId): " PLATFORM_USER_ID

if [ -z "$PLATFORM_USER_ID" ]; then
    echo "Error: Platform user ID is required"
    exit 1
fi

echo ""
echo "Step 3: Getting platform card details..."
echo "Query: GET ${BANKING_API_URL}/admin/users/${PLATFORM_USER_ID}"
echo ""

echo "Please retrieve the card details manually and note:"
echo "- Card Number"
echo "- CVV"
echo "- Expiry"
echo ""

read -p "Enter Card Number: " CARD_NUMBER
read -p "Enter CVV: " CVV
read -p "Enter Expiry (MM/YY): " EXPIRY

if [ -z "$CARD_NUMBER" ] || [ -z "$CVV" ] || [ -z "$EXPIRY" ]; then
    echo "Error: All card details are required"
    exit 1
fi

echo ""
echo "Step 4: Verifying card and obtaining payment token..."

VERIFY_RESPONSE=$(curl -s -X POST "${BANKING_API_URL}/external/verify-card" \
    -H "Content-Type: application/json" \
    -d "{\"cardNumber\":\"${CARD_NUMBER}\",\"cvv\":\"${CVV}\",\"expiry\":\"${EXPIRY}\"}")

echo "Response: $VERIFY_RESPONSE"
echo ""

PAYMENT_TOKEN=$(echo $VERIFY_RESPONSE | grep -o '"paymentToken":"[^"]*' | cut -d'"' -f4)

if [ -z "$PAYMENT_TOKEN" ]; then
    echo "Error: Failed to obtain payment token"
    echo "Response: $VERIFY_RESPONSE"
    exit 1
fi

echo "✓ Payment token obtained successfully!"
echo ""
echo "Payment Token: $PAYMENT_TOKEN"
echo ""

echo "Step 5: Configure Payment Service"
echo ""
echo "Choose configuration method:"
echo "1. Environment Variable"
echo "2. Application YAML"
echo ""
read -p "Enter choice (1 or 2): " CONFIG_METHOD

if [ "$CONFIG_METHOD" = "1" ]; then
    echo ""
    echo "Add this to your environment:"
    echo ""
    echo "export BIOPAY_PLATFORM_TOKEN=\"$PAYMENT_TOKEN\""
    echo ""
    echo "Or add to .env file:"
    echo "BIOPAY_PLATFORM_TOKEN=$PAYMENT_TOKEN"
elif [ "$CONFIG_METHOD" = "2" ]; then
    echo ""
    echo "Add this to application.yml:"
    echo ""
    echo "app:"
    echo "  banking-service:"
    echo "    platform-payment-token: \"$PAYMENT_TOKEN\""
else
    echo ""
    echo "Invalid choice. Here are both options:"
    echo ""
    echo "Environment Variable:"
    echo "export BIOPAY_PLATFORM_TOKEN=\"$PAYMENT_TOKEN\""
    echo ""
    echo "Application YAML:"
    echo "app:"
    echo "  banking-service:"
    echo "    platform-payment-token: \"$PAYMENT_TOKEN\""
fi

echo ""
echo "========================================"
echo "Setup Complete!"
echo "========================================"
echo ""
echo "IMPORTANT NOTES:"
echo "- Payment tokens are permanent and do not expire"
echo "- Tokens remain valid until manually deleted"
echo "- Store the token securely for production use"
echo ""
echo "Platform Card Details (SECURE):"
echo "- Card Number: ${CARD_NUMBER:0:4}****${CARD_NUMBER: -4}"
echo "- Expiry: $EXPIRY"
echo ""
