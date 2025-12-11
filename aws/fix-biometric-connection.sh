#!/bin/bash

# Fix biometric service connection issue
# This script updates the docker-compose file and restarts the payment service

set -e

echo "🔧 Fixing Biometric Service Connection..."

# Check if docker-compose file exists
if [ ! -f /opt/biopay/docker-compose.yml ]; then
    echo "❌ Error: /opt/biopay/docker-compose.yml file not found"
    exit 1
fi

# Backup current docker-compose file
cp /opt/biopay/docker-compose.yml /opt/biopay/docker-compose.yml.backup.$(date +%Y%m%d_%H%M%S)
echo "✅ Backed up current docker-compose.yml"

# Check if BIOMETRIC_SERVICE_URL is already in the environment section
if grep -A 20 "payment-service:" /opt/biopay/docker-compose.yml | grep -q "BIOMETRIC_SERVICE_URL:"; then
    echo "✅ BIOMETRIC_SERVICE_URL already configured in docker-compose.yml"
else
    # Add BIOMETRIC_SERVICE_URL to the environment section
    # Find the line with SPRING_DATASOURCE_PASSWORD and add after it
    sed -i '/SPRING_DATASOURCE_PASSWORD:/a\      BIOMETRIC_SERVICE_URL: http://biometric-service:8001\n      BLOCKCHAIN_SERVICE_URL: http://onchain-relay:3001' /opt/biopay/docker-compose.yml
    echo "✅ Added BIOMETRIC_SERVICE_URL to docker-compose.yml"
fi

echo ""
echo "📋 Payment service environment configuration:"
grep -A 10 "payment-service:" /opt/biopay/docker-compose.yml | grep -E "(BIOMETRIC|BLOCKCHAIN)" || echo "No service URLs found"

echo ""
echo "🔄 Stopping payment-service..."
docker-compose -f /opt/biopay/docker-compose.yml stop payment-service

echo "🗑️  Removing old payment-service container..."
docker-compose -f /opt/biopay/docker-compose.yml rm -f payment-service

echo "🚀 Starting payment-service with new configuration..."
docker-compose -f /opt/biopay/docker-compose.yml up -d payment-service

echo ""
echo "⏳ Waiting for payment-service to be healthy..."
sleep 15

# Check service health
for i in {1..6}; do
    if docker ps | grep -q "payment-service.*healthy"; then
        echo "✅ Payment service is healthy!"
        break
    else
        if [ $i -eq 6 ]; then
            echo "⚠️  Payment service health check timeout. Check logs:"
            echo "   docker logs payment-service"
        else
            echo "⏳ Waiting... (${i}/6)"
            sleep 10
        fi
    fi
done

echo ""
echo "🔍 Verifying environment variables in container..."
docker exec payment-service env | grep -E "(BIOMETRIC|BLOCKCHAIN)" || echo "⚠️  Service URL environment variables not found in container"

echo ""
echo "✅ Fix completed!"
echo ""
echo "To verify the fix worked:"
echo "  docker logs -f payment-service"
echo ""
echo "To test connectivity between services:"
echo "  docker exec payment-service curl -f http://biometric-service:8001/health"

