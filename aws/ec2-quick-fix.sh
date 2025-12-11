#!/bin/bash
# Quick fix script for EC2 instance
# Run this script on the EC2 instance to fix the biometric service and add PostgreSQL

set -e

echo "================================"
echo "BioPay Quick Fix Script"
echo "================================"
echo ""

# Stop all services
echo "[1/6] Stopping all services..."
cd /opt/biopay
docker-compose down

echo "✓ Services stopped"
echo ""

# Backup old compose file
echo "[2/6] Backing up old docker-compose.yml..."
if [ -f docker-compose.yml ]; then
    cp docker-compose.yml docker-compose.yml.backup.$(date +%Y%m%d_%H%M%S)
fi

echo "✓ Backup created"
echo ""

# Create new docker-compose.yml with PostgreSQL
echo "[3/6] Creating new docker-compose.yml..."
cat > docker-compose.yml << 'COMPOSE_EOF'
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:16-alpine
    container_name: biopay-postgres
    restart: always
    environment:
      POSTGRES_DB: biopay
      POSTGRES_USER: biopay
      POSTGRES_PASSWORD: ${DB_PASSWORD:-BioPay@Production!2024}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"
    networks:
      - biopay-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U biopay"]
      interval: 10s
      timeout: 5s
      retries: 5

  # Payment Service (Spring Boot)
  payment-service:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/payment-service:latest
    container_name: payment-service
    restart: always
    ports:
      - "8080:8080"
    environment:
      SPRING_PROFILES_ACTIVE: production
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/biopay
      SPRING_DATASOURCE_USERNAME: biopay
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD:-BioPay@Production!2024}
    env_file:
      - /opt/biopay/.env
    depends_on:
      postgres:
        condition: service_healthy
    networks:
      - biopay-network

  # Biometric Service (Python/FastAPI)
  biometric-service:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/biometric-service:latest
    container_name: biometric-service
    restart: always
    ports:
      - "8001:8001"
    environment:
      CORS_ORIGINS: "*"
    env_file:
      - /opt/biopay/.env
    networks:
      - biopay-network

  # Blockchain On-Chain Relay (Node.js)
  onchain-relay:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/onchain-relay:latest
    container_name: onchain-relay
    restart: always
    ports:
      - "3001:3001"
    env_file:
      - /opt/biopay/.env
    networks:
      - biopay-network

  # Admin Panel (React)
  admin-panel:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/admin-panel:latest
    container_name: admin-panel
    restart: always
    ports:
      - "3000:80"
    networks:
      - biopay-network

  # Blockchain Dashboard (React)
  blockchain-dashboard:
    image: 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com/biopay/blockchain-dashboard:latest
    container_name: blockchain-dashboard
    restart: always
    ports:
      - "3002:80"
    networks:
      - biopay-network

networks:
  biopay-network:
    driver: bridge

volumes:
  postgres_data:
COMPOSE_EOF

echo "✓ New docker-compose.yml created"
echo ""

# Pull latest images
echo "[4/6] Logging in to ECR..."
aws ecr get-login-password --region ap-southeast-1 | docker login --username AWS --password-stdin 775694652718.dkr.ecr.ap-southeast-1.amazonaws.com

echo "✓ ECR login successful"
echo ""

echo "[5/6] Pulling latest images..."
docker-compose pull

echo "✓ Images pulled"
echo ""

# Start services
echo "[6/6] Starting all services..."
docker-compose up -d

echo ""
echo "Waiting 10 seconds for services to start..."
sleep 10

echo ""
echo "================================"
echo "Service Status:"
echo "================================"
docker ps

echo ""
echo "================================"
echo "✓ Fix Applied Successfully!"
echo "================================"
echo ""
echo "Check logs with:"
echo "  docker logs biometric-service"
echo "  docker logs payment-service"
echo "  docker logs biopay-postgres"
