#!/bin/bash

# Android Development Setup Script for Arch Linux
# This script installs all dependencies needed to build the Ika Hasher app

set -e

echo "=== Android Development Setup for Arch Linux ==="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}Please do not run this script as root${NC}"
    exit 1
fi

# Check if yay or paru is installed for AUR
AUR_HELPER=""
if command -v yay &> /dev/null; then
    AUR_HELPER="yay"
elif command -v paru &> /dev/null; then
    AUR_HELPER="paru"
fi

echo -e "${YELLOW}Step 1: Installing JDK 17...${NC}"
sudo pacman -S --needed --noconfirm jdk17-openjdk

echo -e "${YELLOW}Step 2: Setting JDK 17 as default...${NC}"
sudo archlinux-java set java-17-openjdk

echo -e "${YELLOW}Step 3: Installing base development tools...${NC}"
sudo pacman -S --needed --noconfirm base-devel wget unzip

# Android SDK setup
ANDROID_HOME="$HOME/Android/Sdk"
CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"

echo -e "${YELLOW}Step 4: Setting up Android SDK directory...${NC}"
mkdir -p "$ANDROID_HOME/cmdline-tools"

if [ ! -d "$ANDROID_HOME/cmdline-tools/latest" ]; then
    echo -e "${YELLOW}Step 5: Downloading Android command-line tools...${NC}"
    cd /tmp
    wget -q --show-progress "$CMDLINE_TOOLS_URL" -O cmdline-tools.zip

    echo -e "${YELLOW}Step 6: Extracting command-line tools...${NC}"
    unzip -q cmdline-tools.zip
    mv cmdline-tools "$ANDROID_HOME/cmdline-tools/latest"
    rm cmdline-tools.zip
else
    echo -e "${GREEN}Android command-line tools already installed${NC}"
fi

# Set environment variables
echo -e "${YELLOW}Step 7: Setting up environment variables...${NC}"

SHELL_RC=""
if [ -n "$ZSH_VERSION" ] || [ -f "$HOME/.zshrc" ]; then
    SHELL_RC="$HOME/.zshrc"
elif [ -f "$HOME/.bashrc" ]; then
    SHELL_RC="$HOME/.bashrc"
fi

# Add to shell config if not already present
if [ -n "$SHELL_RC" ]; then
    if ! grep -q "ANDROID_HOME" "$SHELL_RC" 2>/dev/null; then
        echo "" >> "$SHELL_RC"
        echo "# Android SDK" >> "$SHELL_RC"
        echo "export ANDROID_HOME=\"\$HOME/Android/Sdk\"" >> "$SHELL_RC"
        echo "export PATH=\"\$PATH:\$ANDROID_HOME/cmdline-tools/latest/bin\"" >> "$SHELL_RC"
        echo "export PATH=\"\$PATH:\$ANDROID_HOME/platform-tools\"" >> "$SHELL_RC"
        echo "export PATH=\"\$PATH:\$ANDROID_HOME/build-tools/34.0.0\"" >> "$SHELL_RC"
        echo -e "${GREEN}Environment variables added to $SHELL_RC${NC}"
    else
        echo -e "${GREEN}Environment variables already configured${NC}"
    fi
fi

# Export for current session
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"

echo -e "${YELLOW}Step 8: Accepting Android SDK licenses...${NC}"
yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --licenses > /dev/null 2>&1 || true

echo -e "${YELLOW}Step 9: Installing Android SDK components...${NC}"
"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" \
    "platform-tools" \
    "platforms;android-34" \
    "build-tools;34.0.0"

echo ""
echo -e "${GREEN}=== Installation Complete ===${NC}"
echo ""
echo "Please run the following command or restart your terminal:"
echo -e "${YELLOW}source $SHELL_RC${NC}"
echo ""
echo "Then you can build the app with:"
echo -e "${YELLOW}cd $(pwd) && ./gradlew assembleDebug${NC}"
echo ""
echo "The APK will be at: app/build/outputs/apk/debug/app-debug.apk"
