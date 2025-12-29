#!/bin/bash
# ============================================
# AWS EKS Cluster Setup Script
# ============================================
# This script creates an EKS cluster and node group
# Prerequisites: AWS CLI configured with appropriate permissions

set -e

echo "============================================"
echo "AWS EKS Cluster Setup Script"
echo "============================================"

# Configuration - Modify these values as needed
CLUSTER_NAME="${EKS_CLUSTER_NAME:-nodejs-cluster}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
NODE_GROUP_NAME="nodejs-nodes"
NODE_TYPE="t3.medium"
NODE_COUNT_MIN=2
NODE_COUNT_MAX=4
NODE_COUNT_DESIRED=2

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo "Error: AWS CLI is not installed"
    exit 1
fi

# Check kubectl
if ! command -v kubectl &> /dev/null; then
    echo "Installing kubectl..."
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    chmod +x kubectl
    sudo mv kubectl /usr/local/bin/
fi

echo ""
echo "Configuration:"
echo "  Cluster Name: $CLUSTER_NAME"
echo "  Region: $REGION"
echo "  Node Group: $NODE_GROUP_NAME"
echo "  Instance Type: $NODE_TYPE"
echo ""

# Get default VPC
echo "[Step 1/5] Getting default VPC..."
VPC_ID=$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text --region $REGION)
echo "VPC ID: $VPC_ID"

# Get subnets
echo ""
echo "[Step 2/5] Getting subnets..."
SUBNET_IDS=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" --query "Subnets[0:2].SubnetId" --output text --region $REGION | tr '\t' ',')
echo "Subnet IDs: $SUBNET_IDS"

# Get security group
echo ""
echo "[Step 3/5] Getting default security group..."
SG_ID=$(aws ec2 describe-security-groups --filters "Name=vpc-id,Values=$VPC_ID" "Name=group-name,Values=default" --query "SecurityGroups[0].GroupId" --output text --region $REGION)
echo "Security Group ID: $SG_ID"

# Create EKS Cluster
echo ""
echo "[Step 4/5] Creating EKS cluster (this takes 10-15 minutes)..."
aws eks create-cluster \
    --name $CLUSTER_NAME \
    --region $REGION \
    --kubernetes-version 1.28 \
    --role-arn arn:aws:iam::$(aws sts get-caller-identity --query Account --output text):role/EKSClusterRole \
    --resources-vpc-config subnetIds=$SUBNET_IDS,securityGroupIds=$SG_ID \
    --tags Project=NodeJSSPA

echo "Waiting for cluster to become active..."
aws eks wait cluster-active --name $CLUSTER_NAME --region $REGION

# Update kubeconfig
echo ""
echo "[Step 5/5] Updating kubeconfig..."
aws eks update-kubeconfig --name $CLUSTER_NAME --region $REGION

# Create node group
echo ""
echo "[Bonus] Creating node group..."
aws eks create-nodegroup \
    --cluster-name $CLUSTER_NAME \
    --nodegroup-name $NODE_GROUP_NAME \
    --node-role arn:aws:iam::$(aws sts get-caller-identity --query Account --output text):role/EKSNodeRole \
    --subnets $(echo $SUBNET_IDS | tr ',' ' ') \
    --instance-types $NODE_TYPE \
    --scaling-config minSize=$NODE_COUNT_MIN,maxSize=$NODE_COUNT_MAX,desiredSize=$NODE_COUNT_DESIRED \
    --region $REGION

echo "Waiting for node group to become active (this takes 5-10 minutes)..."
aws eks wait nodegroup-active --cluster-name $CLUSTER_NAME --nodegroup-name $NODE_GROUP_NAME --region $REGION

echo ""
echo "============================================"
echo "EKS Cluster Setup Complete!"
echo "============================================"
echo ""
echo "Cluster Name: $CLUSTER_NAME"
echo "Region: $REGION"
echo ""
echo "Verify with: kubectl get nodes"
echo ""

kubectl get nodes
