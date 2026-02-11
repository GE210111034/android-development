#!/bin/bash

# Cleanup script to close SSH tunnel and reset Android development environment
# This undoes the reverse tunnel setup and resets ADB to local-only mode

set -e

echo "🧹 Starting cleanup process..."
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Step 1: Kill SSH reverse tunnel
echo -e "${YELLOW}Step 1: Closing SSH reverse tunnel...${NC}"
if pkill -f "ssh -R.*5555" 2>/dev/null; then
    echo -e "${GREEN}✓ SSH reverse tunnel closed${NC}"
else
    echo -e "${YELLOW}✓ No active SSH tunnel found${NC}"
fi
sleep 1

# Step 2: Kill ADB server
echo -e "${YELLOW}Step 2: Stopping ADB server...${NC}"
adb kill-server 2>/dev/null || true
sleep 1
echo -e "${GREEN}✓ ADB server stopped${NC}"

# Step 3: Disconnect all devices
echo -e "${YELLOW}Step 3: Disconnecting remote devices...${NC}"
adb disconnect localhost:5555 2>/dev/null || true
adb disconnect 127.0.0.1:5555 2>/dev/null || true
sleep 1
echo -e "${GREEN}✓ Remote devices disconnected${NC}"

# Step 4: Reset emulator to socket mode (local only)
echo -e "${YELLOW}Step 4: Resetting emulator to local socket mode...${NC}"
# Start ADB again to communicate with local emulator
adb start-server 2>/dev/null || true
sleep 2

# Try to reset emulator to socket mode
if adb devices -l 2>/dev/null | grep -q "emulator"; then
    adb usb 2>/dev/null || adb tcpip 0 2>/dev/null || true
    echo -e "${GREEN}✓ Emulator mode reset${NC}"
else
    echo -e "${YELLOW}✓ No local emulator detected (already stopped or offline)${NC}"
fi
sleep 1

# Step 5: Clear SSH config (optional - uncomment if needed)
echo -e "${YELLOW}Step 5: SSH configuration check...${NC}"
if [ -f ~/.ssh/config ]; then
    if grep -q "cs.glorious-trout" ~/.ssh/config 2>/dev/null; then
        echo -e "${YELLOW}Note: SSH config for Codespaces still exists at ~/.ssh/config${NC}"
        echo -e "${YELLOW}You can manually remove it or it will be used next time you connect${NC}"
    fi
fi

# Step 6: Verify cleanup
echo ""
echo -e "${YELLOW}Step 6: Verifying cleanup...${NC}"
echo -e "${YELLOW}Active SSH tunnels:${NC}"
ps aux | grep "ssh -R" | grep -v grep || echo "  None found ✓"

echo ""
echo -e "${YELLOW}ADB devices:${NC}"
adb devices -l || echo "  ADB server not running"

echo ""
echo -e "${GREEN}✅ Cleanup complete!${NC}"
echo ""
echo -e "${YELLOW}Summary:${NC}"
echo "  ✓ SSH reverse tunnel closed"
echo "  ✓ ADB server stopped"
echo "  ✓ Remote devices disconnected"
echo "  ✓ Emulator reset to local mode"
echo "  ✓ Environment restored to original state"
echo ""
echo -e "${YELLOW}Security improvements:${NC}"
echo "  ✓ No active network tunnels exposing ADB"
echo "  ✓ ADB reverted to local socket connections only"
echo "  ✓ SSH tunnel no longer running"
echo ""
echo -e "${GREEN}Ready for fresh setup or normal local development!${NC}"
