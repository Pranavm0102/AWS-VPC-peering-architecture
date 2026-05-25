#!/bin/bash
# ============================================================
# test-connectivity.sh - Verifies private IP communication
# between EC2 instances in peered VPCs
# Author: Pranav Mahajan
# ============================================================

set -e
source /tmp/peering-ids.env
KEY_NAME="your-key-pair"

echo "========================================"
echo " Testing VPC Peering Connectivity"
echo "========================================"

# Get IPs of instances
INSTANCE_A_IP=$(aws ec2 describe-instances \
  --instance-ids $INSTANCE_A \
  --query 'Reservations[0].Instances[0].PrivateIpAddress' \
  --output text)

INSTANCE_B_IP=$(aws ec2 describe-instances \
  --instance-ids $INSTANCE_B \
  --query 'Reservations[0].Instances[0].PrivateIpAddress' \
  --output text)

PUBLIC_IP_A=$(aws ec2 describe-instances \
  --instance-ids $INSTANCE_A \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text)

echo "Instance A private IP: $INSTANCE_A_IP (VPC-A)"
echo "Instance B private IP: $INSTANCE_B_IP (VPC-B)"
echo ""
echo "Testing ping from Instance A → Instance B..."
echo "─────────────────────────────────────────────"

# SSH into Instance A and ping Instance B using PRIVATE IP
ssh -i "${KEY_NAME}.pem" \
  -o StrictHostKeyChecking=no \
  -o ConnectTimeout=10 \
  ec2-user@$PUBLIC_IP_A \
  "ping -c 4 $INSTANCE_B_IP && echo '✅ VPC Peering WORKS! Private communication verified.'"

echo ""
echo "========================================"
echo " Connectivity Test Summary"
echo "========================================"
echo " VPC-A (10.0.0.0/16) ↔ VPC-B (10.1.0.0/16)"
echo " Peering Connection: $PCX_ID"
echo " Instance A: $INSTANCE_A_IP"
echo " Instance B: $INSTANCE_B_IP"
echo " Status: CONNECTED via private IP ✅"
echo "========================================"
