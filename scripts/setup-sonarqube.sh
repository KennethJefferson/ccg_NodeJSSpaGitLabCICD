#!/bin/bash
# ============================================
# SonarQube Installation Script for Amazon Linux
# ============================================
# This script installs and configures SonarQube on an EC2 instance
# Run with: sudo bash setup-sonarqube.sh

set -e

echo "============================================"
echo "SonarQube Installation Script"
echo "============================================"

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (sudo bash setup-sonarqube.sh)"
    exit 1
fi

# Step 1: Install Java JDK (required for SonarQube)
echo ""
echo "[Step 1/7] Installing Java JDK..."
yum install java-11-amazon-corretto-devel -y
java -version

# Step 2: Create SonarQube user
echo ""
echo "[Step 2/7] Creating SonarQube user..."
useradd sonarqube || echo "User sonarqube already exists"
echo "sonarqube:sonarqube123" | chpasswd
echo "SonarQube user created with password: sonarqube123"

# Step 3: Add SonarQube user to sudoers
echo ""
echo "[Step 3/7] Adding SonarQube user to sudoers..."
echo "sonarqube ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

# Step 4: Download SonarQube
echo ""
echo "[Step 4/7] Downloading SonarQube..."
cd /opt
SONAR_VERSION="9.9.3.79811"
wget -q https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-${SONAR_VERSION}.zip
echo "Download complete"

# Step 5: Extract and configure SonarQube
echo ""
echo "[Step 5/7] Extracting SonarQube..."
unzip -q sonarqube-${SONAR_VERSION}.zip
mv sonarqube-${SONAR_VERSION} sonarqube
chown -R sonarqube:sonarqube /opt/sonarqube
echo "Extraction complete"

# Step 6: Configure system limits
echo ""
echo "[Step 6/7] Configuring system limits..."
cat >> /etc/sysctl.conf << EOF
vm.max_map_count=262144
fs.file-max=65536
EOF
sysctl -p

cat >> /etc/security/limits.conf << EOF
sonarqube   -   nofile   65536
sonarqube   -   nproc    4096
EOF

# Step 7: Start SonarQube
echo ""
echo "[Step 7/7] Starting SonarQube..."
su - sonarqube -c "/opt/sonarqube/bin/linux-x86-64/sonar.sh start"

# Wait for SonarQube to start
echo "Waiting for SonarQube to start (60 seconds)..."
sleep 60

# Check status
su - sonarqube -c "/opt/sonarqube/bin/linux-x86-64/sonar.sh status"

echo ""
echo "============================================"
echo "SonarQube Installation Complete!"
echo "============================================"
echo ""
echo "Access SonarQube at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4):9000"
echo "Default credentials: admin / admin"
echo ""
echo "Important: Change the admin password on first login!"
echo ""
echo "To check status:  su - sonarqube -c '/opt/sonarqube/bin/linux-x86-64/sonar.sh status'"
echo "To stop:          su - sonarqube -c '/opt/sonarqube/bin/linux-x86-64/sonar.sh stop'"
echo "To restart:       su - sonarqube -c '/opt/sonarqube/bin/linux-x86-64/sonar.sh restart'"
