#!/bin/bash
# Quick one-liner fix for biometric service connection
# Run this on your EC2 instance: sudo bash quick-fix-biometric.sh

set -e

echo "🔧 Quick Fix: Adding BIOMETRIC_SERVICE_URL to docker-compose..."

cd /opt/biopay

# Backup
cp docker-compose.yml docker-compose.yml.bak

# Add the environment variables if not already present
if ! grep -q "BIOMETRIC_SERVICE_URL:" docker-compose.yml; then
    sed -i '/SPRING_DATASOURCE_PASSWORD:/a\      BIOMETRIC_SERVICE_URL: http://biometric-service:8001\n      BLOCKCHAIN_SERVICE_URL: http://onchain-relay:3001' docker-compose.yml
    echo "✅ Added service URLs to docker-compose.yml"
fi

# Recreate payment service
echo "🔄 Recreating payment-service..."
docker-compose stop payment-service
docker-compose rm -f payment-service
docker-compose up -d payment-service

echo "⏳ Waiting 15 seconds for service to start..."
sleep 15

# Verify
echo "🔍 Verifying configuration..."
docker exec payment-service env | grep BIOMETRIC_SERVICE_URL || echo "❌ Variable not found!"

echo ""
echo "✅ Done! Test with:"
echo "   docker exec payment-service curl -f http://biometric-service:8001/health"
