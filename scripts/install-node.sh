#!/bin/bash
# ============================================
# Node.js Installation Script using NVM
# ============================================
# This script installs Node.js and npm using Node Version Manager (NVM)
# Run with: bash install-node.sh

set -e

echo "============================================"
echo "Node.js Installation Script"
echo "============================================"

# Step 1: Install NVM (Node Version Manager)
echo ""
echo "[Step 1/4] Installing NVM..."
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash

# Load NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Step 2: Install Node.js 16 (LTS)
echo ""
echo "[Step 2/4] Installing Node.js 16 (LTS)..."
nvm install 16
nvm use 16
nvm alias default 16

# Step 3: Verify installation
echo ""
echo "[Step 3/4] Verifying installation..."
echo "Node version: $(node -v)"
echo "NPM version: $(npm -v)"
echo "NVM version: $(nvm --version)"

# Step 4: Add NVM to shell profile
echo ""
echo "[Step 4/4] Adding NVM to shell profile..."
if [ -f "$HOME/.bashrc" ]; then
    if ! grep -q "NVM_DIR" "$HOME/.bashrc"; then
        cat >> "$HOME/.bashrc" << 'EOF'

# Node Version Manager
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
EOF
    fi
fi

echo ""
echo "============================================"
echo "Node.js Installation Complete!"
echo "============================================"
echo ""
echo "Node.js $(node -v) installed successfully"
echo "NPM $(npm -v) installed successfully"
echo ""
echo "To use Node.js in a new terminal, run:"
echo "  source ~/.bashrc"
echo ""
echo "Useful NVM commands:"
echo "  nvm ls              - List installed versions"
echo "  nvm ls-remote       - List available versions"
echo "  nvm install 18      - Install Node.js 18"
echo "  nvm use 18          - Switch to Node.js 18"
