#!/bin/bash
# ============================================================
# create-vpcs.sh - Creates two isolated VPCs with subnets
# Author: Pranav Mahajan
# ============================================================

set -e

REGION="ap-south-1"
VPC_A_CIDR="10.0.0.0/16"
VPC_B_CIDR="10.1.0.0/16"
SUBNET_A_CIDR="10.0.1.0/24"
SUBNET_B_CIDR="10.1.1.0/24"

echo "========================================"
echo " Creating Two Isolated VPCs"
echo "========================================"

# ─── VPC A ───────────────────────────────────────────────────
echo "[1/4] Creating VPC-A ($VPC_A_CIDR)..."
VPC_A_ID=$(aws ec2 create-vpc \
  --cidr-block $VPC_A_CIDR \
  --region $REGION \
  --query 'Vpc.VpcId' \
  --output text)
aws ec2 create-tags --resources $VPC_A_ID \
  --tags Key=Name,Value="vpc-peering-A"
aws ec2 modify-vpc-attribute --vpc-id $VPC_A_ID --enable-dns-hostnames
echo "    ✓ VPC-A: $VPC_A_ID"

SUBNET_A_ID=$(aws ec2 create-subnet \
  --vpc-id $VPC_A_ID \
  --cidr-block $SUBNET_A_CIDR \
  --availability-zone "${REGION}a" \
  --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources $SUBNET_A_ID \
  --tags Key=Name,Value="subnet-A"
echo "    ✓ Subnet-A: $SUBNET_A_ID ($SUBNET_A_CIDR)"

# ─── VPC B ───────────────────────────────────────────────────
echo "[2/4] Creating VPC-B ($VPC_B_CIDR)..."
VPC_B_ID=$(aws ec2 create-vpc \
  --cidr-block $VPC_B_CIDR \
  --region $REGION \
  --query 'Vpc.VpcId' \
  --output text)
aws ec2 create-tags --resources $VPC_B_ID \
  --tags Key=Name,Value="vpc-peering-B"
aws ec2 modify-vpc-attribute --vpc-id $VPC_B_ID --enable-dns-hostnames
echo "    ✓ VPC-B: $VPC_B_ID"

SUBNET_B_ID=$(aws ec2 create-subnet \
  --vpc-id $VPC_B_ID \
  --cidr-block $SUBNET_B_CIDR \
  --availability-zone "${REGION}a" \
  --query 'Subnet.SubnetId' --output text)
aws ec2 create-tags --resources $SUBNET_B_ID \
  --tags Key=Name,Value="subnet-B"
echo "    ✓ Subnet-B: $SUBNET_B_ID ($SUBNET_B_CIDR)"

# ─── SECURITY GROUPS ─────────────────────────────────────────
echo "[3/4] Creating security groups..."

SG_A=$(aws ec2 create-security-group \
  --group-name "sg-vpc-A" \
  --description "Allow traffic from VPC-B" \
  --vpc-id $VPC_A_ID --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_A \
  --protocol icmp --port -1 --cidr $VPC_B_CIDR
aws ec2 authorize-security-group-ingress --group-id $SG_A \
  --protocol tcp --port 22 --cidr $VPC_B_CIDR
echo "    ✓ SG-A: $SG_A (allows ICMP+SSH from VPC-B)"

SG_B=$(aws ec2 create-security-group \
  --group-name "sg-vpc-B" \
  --description "Allow traffic from VPC-A" \
  --vpc-id $VPC_B_ID --query 'GroupId' --output text)
aws ec2 authorize-security-group-ingress --group-id $SG_B \
  --protocol icmp --port -1 --cidr $VPC_A_CIDR
aws ec2 authorize-security-group-ingress --group-id $SG_B \
  --protocol tcp --port 22 --cidr $VPC_A_CIDR
echo "    ✓ SG-B: $SG_B (allows ICMP+SSH from VPC-A)"

# ─── SAVE IDs ────────────────────────────────────────────────
echo "[4/4] Saving resource IDs..."
cat > /tmp/peering-ids.env << EOF
VPC_A_ID=$VPC_A_ID
VPC_B_ID=$VPC_B_ID
SUBNET_A_ID=$SUBNET_A_ID
SUBNET_B_ID=$SUBNET_B_ID
SG_A=$SG_A
SG_B=$SG_B
VPC_A_CIDR=$VPC_A_CIDR
VPC_B_CIDR=$VPC_B_CIDR
EOF

echo ""
echo "========================================"
echo " ✅ VPCs Created!"
echo " Next: ./create-peering.sh"
echo "========================================"
