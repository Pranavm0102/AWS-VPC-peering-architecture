#!/bin/bash
# ============================================================
# create-peering.sh - Creates and accepts VPC Peering
# configure-routes.sh logic included
# Author: Pranav Mahajan
# ============================================================

set -e
source /tmp/peering-ids.env
REGION="ap-south-1"

echo "========================================"
echo " Creating VPC Peering Connection"
echo "========================================"

# ─── CREATE PEERING CONNECTION ───────────────────────────────
echo "[1/3] Requesting VPC peering: VPC-A ↔ VPC-B..."
PCX_ID=$(aws ec2 create-vpc-peering-connection \
  --vpc-id $VPC_A_ID \
  --peer-vpc-id $VPC_B_ID \
  --region $REGION \
  --query 'VpcPeeringConnection.VpcPeeringConnectionId' \
  --output text)
aws ec2 create-tags --resources $PCX_ID \
  --tags Key=Name,Value="pcx-A-to-B"
echo "    ✓ Peering connection: $PCX_ID"

# ─── ACCEPT PEERING ──────────────────────────────────────────
echo "[2/3] Accepting peering connection..."
aws ec2 accept-vpc-peering-connection \
  --vpc-peering-connection-id $PCX_ID
echo "    ✓ Peering connection accepted!"

# Wait for active state
echo "    Waiting for active state..."
aws ec2 wait vpc-peering-connection-exists \
  --vpc-peering-connection-ids $PCX_ID
sleep 5

# ─── ADD ROUTES TO BOTH VPCs ─────────────────────────────────
echo "[3/3] Adding routes to both VPC route tables..."

# Get main route table for VPC-A
RT_A=$(aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=$VPC_A_ID" "Name=association.main,Values=true" \
  --query 'RouteTables[0].RouteTableId' --output text)

# Get main route table for VPC-B
RT_B=$(aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=$VPC_B_ID" "Name=association.main,Values=true" \
  --query 'RouteTables[0].RouteTableId' --output text)

# In VPC-A: route to VPC-B goes through peering
aws ec2 create-route \
  --route-table-id $RT_A \
  --destination-cidr-block $VPC_B_CIDR \
  --vpc-peering-connection-id $PCX_ID
echo "    ✓ VPC-A route: $VPC_B_CIDR → $PCX_ID"

# In VPC-B: route to VPC-A goes through peering
aws ec2 create-route \
  --route-table-id $RT_B \
  --destination-cidr-block $VPC_A_CIDR \
  --vpc-peering-connection-id $PCX_ID
echo "    ✓ VPC-B route: $VPC_A_CIDR → $PCX_ID"

# Save peering ID
echo "PCX_ID=$PCX_ID" >> /tmp/peering-ids.env
echo "RT_A=$RT_A" >> /tmp/peering-ids.env
echo "RT_B=$RT_B" >> /tmp/peering-ids.env

echo ""
echo "========================================"
echo " ✅ VPC Peering Active!"
echo " Next: ./launch-instances.sh"
echo "========================================"
